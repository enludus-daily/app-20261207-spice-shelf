import Foundation

/// 1 皿の記録
struct PlayRecord: Codable, Equatable, Sendable {
    var dishId: String
    var guesses: [[String]] = []
    var status: RoundStatus = .playing
}

/// 系統ごとの得意・苦手（Pro の記録）
struct FamilyScore: Codable, Equatable, Sendable {
    /// 答えに出た数
    var seen = 0
    /// 3 回目までに見つけた数
    var quick = 0
    var rate: Double { seen == 0 ? 0 : Double(quick) / Double(seen) }
}

/// 端末の中だけに保存するもの（UserDefaults・JSON）。味見のたびに保存する
struct SaveData: Codable, Equatable, Sendable {
    /// 毎日の皿（日付 → 記録）
    var daily: [String: PlayRecord] = [:]
    /// 練習・過去の皿・むずかしい皿（皿の id → 記録）
    var practice: [String: PlayRecord] = [:]
    var streak = 0
    var bestStreak = 0
    var lastWinDay: String?
    /// 何回目で当てたか（1〜7）。毎日の皿だけ
    var distribution: [Int] = Array(repeating: 0, count: 8)
    var losses = 0
    /// 見つけた瓶（調味料 → 答えで見つけた回数）
    var found: [String: Int] = [:]
    var families: [String: FamilyScore] = [:]

    static let key = "save.v1"

    static func load() -> SaveData {
        guard let data = UserDefaults.standard.data(forKey: key),
              let save = try? JSONDecoder().decode(SaveData.self, from: data) else { return SaveData() }
        return save
    }

    func store() {
        if let data = try? JSONEncoder().encode(self) { UserDefaults.standard.set(data, forKey: Self.key) }
    }

    var played: Int { distribution.reduce(0, +) + losses }
    var wins: Int { distribution.reduce(0, +) }
    var winRate: Int { played == 0 ? 0 : Int((Double(wins) / Double(played) * 100).rounded()) }
    var jarsFound: Int { found.count }

    /// 続けた日：昨日も今日も当てていなければ 0 に戻す
    mutating func refreshStreak(today: String, yesterday: String) {
        if let last = lastWinDay, last != today, last != yesterday { streak = 0 }
    }

    /// 味見のたびに記録する。勝負がついたら、続けた日・分布・瓶・系統を更新する
    mutating func record(_ round: Round, day: String?, today: String, yesterday: String) {
        var rec = PlayRecord(dishId: round.dish.id, guesses: round.raw, status: round.status)
        rec.status = round.status
        let before: RoundStatus
        if let day {
            before = daily[day]?.status ?? .playing
            daily[day] = rec
        } else {
            before = practice[round.dish.id]?.status ?? .playing
            practice[round.dish.id] = rec
        }
        guard before == .playing, round.status != .playing else { return }
        // 勝負がついた
        for (i, id) in round.dish.answer.enumerated() {
            let first = round.guesses.firstIndex { row in row.contains { $0.seasoning == id && $0.mark != .miss } }
            let revealed = i == 0 && round.firstRevealed
            if first != nil || revealed { found[id, default: 0] += 1 }
            if let f = Kitchen.family(of: id) {
                var score = families[f.rawValue] ?? FamilyScore()
                score.seen += 1
                if let first, first < 3 { score.quick += 1 }
                families[f.rawValue] = score
            }
        }
        guard let day else { return }
        if round.status == .won {
            distribution[min(round.tries, distribution.count - 1)] += 1
            // 今日の皿を当てたときだけ続けた日が伸びる（過去の日付の皿は数えない）
            if day == today {
                streak = (lastWinDay == yesterday || lastWinDay == today) ? streak + (lastWinDay == today ? 0 : 1) : 1
                lastWinDay = today
                bestStreak = max(bestStreak, streak)
            }
        } else {
            losses += 1
            if day == today { streak = 0 }
        }
    }
}
