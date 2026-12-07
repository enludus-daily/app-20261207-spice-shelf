import Foundation
import Observation
import SwiftUI

enum Screen: Hashable { case home, play }

enum SheetKind: String, Identifiable {
    case result, archive, stats, settings, paywall, howto
    var id: String { rawValue }
}

/// 棚の木の色（Pro で選べる）
enum ShelfWood: String, CaseIterable, Identifiable, Sendable {
    case oak, walnut, birch
    var id: String { rawValue }
    var name: String {
        switch self {
        case .oak: tr("オーク", "Oak")
        case .walnut: tr("くるみ", "Walnut")
        case .birch: tr("白樺", "Birch")
        }
    }
}

/// 1 皿の結果（結果のシート）
struct Summary: Equatable {
    var dish: Dish
    var won: Bool
    var tries: Int
    var stars: Int
    var isToday: Bool
    var share: String
    var streak: Int
}

@MainActor
@Observable
final class AppModel {
    // MARK: 保存
    let persists: Bool
    var save: SaveData
    var onboarded: Bool { didSet { if persists { UserDefaults.standard.set(onboarded, forKey: "onboarded") } } }
    var soundOn: Bool { didSet { if persists { UserDefaults.standard.set(soundOn, forKey: "soundOn") } } }
    var hapticsOn: Bool { didSet { if persists { UserDefaults.standard.set(hapticsOn, forKey: "hapticsOn") } } }
    var wood: ShelfWood { didSet { if persists { UserDefaults.standard.set(wood.rawValue, forKey: "wood") } } }

    // MARK: 画面
    var screen: Screen = .home
    var activeSheet: SheetKind?
    var onboardingPage = 0
    var now: Date
    let calendar = Calendar.current
    /// 撮影の静止画・UI テスト（湯気などの動きを止める）
    var still = false
    var reduceMotion = false
    /// 撮影の静止画では一言を消さない（UI テストでは消す。残ると上のボタンを覆う）
    var freezeBanner = false
    var banner: String?
    @ObservationIgnored private var bannerTask: Task<Void, Never>?

    // MARK: 課金
    let purchases: PurchaseStore
    var forcePro = false
    var isPro: Bool { forcePro || purchases.entitlements.isPro }
    static let bundleID = Bundle.main.bundleIdentifier ?? "com.enludus.daily.030"
    static let proID = ProductID.pro(bundleID: bundleID)
    /// 無料で遊べる過去の皿（きのうから 7 日）
    static let freePastDays = 7

    // MARK: 勝負
    var round: Round?
    /// 毎日の皿なら日付、練習なら nil
    var roundDay: String?
    /// めくっている行と、めくり終えた小皿の数
    var revealRow: Int?
    var revealed = 0
    var summary: Summary?
    /// 小皿が揺れる（並びきっていないのに味見した）
    var shakeTick = 0
    @ObservationIgnored private var revealTask: Task<Void, Never>?

    // MARK: 手応え（数が変わると振動・音）
    var pickTick = 0
    var dropTick = 0
    var hitTick = 0
    var nearTick = 0
    var missTick = 0
    var winTick = 0
    var loseTick = 0
    var hintTick = 0
    var warnTick = 0

    init(persists: Bool = true, now: Date = Date()) {
        self.persists = persists
        self.now = now
        let d = UserDefaults.standard
        save = persists ? SaveData.load() : SaveData()
        onboarded = persists ? d.bool(forKey: "onboarded") : false
        soundOn = persists ? (d.object(forKey: "soundOn") as? Bool ?? true) : true
        hapticsOn = persists ? (d.object(forKey: "hapticsOn") as? Bool ?? true) : true
        wood = persists ? (ShelfWood(rawValue: d.string(forKey: "wood") ?? "") ?? .oak) : .oak
        purchases = PurchaseStore(productIDs: [Self.proID], proProductIDs: [Self.proID])
        if persists { save.refreshStreak(today: today, yesterday: yesterday) }
    }

    var today: String { Days.key(now, calendar: calendar) }
    var yesterday: String { Days.offset(now, days: -1, calendar: calendar) }
    var todayDish: Dish { DailyDish.dish(for: today) }
    var todayRecord: PlayRecord? { save.daily[today] }
    var isRevealing: Bool { revealRow != nil }
    /// Pro でなければ棚はオーク
    var shelfWood: ShelfWood { isPro ? wood : .oak }

    func persist() { if persists { save.store() } }

    func refreshDay() {
        now = Date()
        save.refreshStreak(today: today, yesterday: yesterday)
    }

    func syncPro() {}

    // MARK: 始める

    func startToday() {
        open(todayDish, day: today)
    }

    func canPlay(day: String) -> Bool {
        if isPro { return true }
        return DailyDish.pastKeys(before: today, limit: Self.freePastDays).contains(day) || day == today
    }

    func startPast(_ day: String) {
        guard canPlay(day: day) else { switchSheet(to: .paywall); return }
        activeSheet = nil
        open(DailyDish.dish(for: day), day: day)
    }

    /// むずかしい皿の 1 つ目は、Pro を買う前に試せる
    static var trialHardID: String { Kitchen.hardDishes.first?.id ?? "" }
    func canPlayHard(_ dish: Dish) -> Bool { isPro || dish.id == Self.trialHardID }

    func startHard(_ dish: Dish) {
        guard canPlayHard(dish) else { switchSheet(to: .paywall); return }
        activeSheet = nil
        open(dish, day: nil)
    }

    func open(_ dish: Dish, day: String?) {
        pickTick += 1
        Sound.play(.tap, on: soundOn)
        let rec = day.flatMap { save.daily[$0] } ?? (day == nil ? save.practice[dish.id] : nil)
        round = Round(dish: dish, guesses: rec?.dishId == dish.id ? rec?.guesses ?? [] : [])
        roundDay = day
        revealRow = nil
        revealed = 0
        summary = nil
        screen = .play
        if round?.firstRevealed == true, round?.status == .playing { showFirstHint() }
    }

    func quit() {
        revealTask?.cancel()
        banner = nil
        revealRow = nil
        screen = .home
        Sound.play(.tap, on: soundOn)
    }

    // MARK: 操作

    func tapJar(_ id: String) {
        guard var r = round, !isRevealing, r.status == .playing else { return }
        let had = r.contains(id)
        if r.toggle(id) {
            round = r
            if had { dropTick += 1; Sound.play(.remove, on: soundOn) } else { pickTick += 1; Sound.play(.clink, on: soundOn) }
        } else {
            warnTick += 1
            flash(tr("小皿がいっぱい。外してから選ぶ", "All dishes are full. Remove one first"))
        }
    }

    func tapSlot(_ i: Int) {
        guard var r = round, !isRevealing, r.status == .playing else { return }
        if r.isLocked(i) {
            flash(trf("いちばん多いのは %@（決まり）", "The biggest amount is %@ (fixed)", Kitchen.seasoning(r.dish.answer[0])?.name ?? ""))
            return
        }
        guard r.slots[i] != nil else { return }
        r.clear(slot: i)
        round = r
        dropTick += 1
        Sound.play(.remove, on: soundOn)
    }

    func erase() {
        guard var r = round, !isRevealing else { return }
        if r.eraseLast() {
            round = r
            dropTick += 1
            Sound.play(.remove, on: soundOn)
        }
    }

    func taste() {
        guard var r = round, !isRevealing, r.status == .playing else { return }
        guard r.isFull else {
            shakeTick += 1
            warnTick += 1
            Sound.play(.bump, on: soundOn)
            flash(trf("小皿を %d つ並べてから味見する", "Fill all %d dishes, then taste", r.dish.size))
            return
        }
        let hadReveal = r.firstRevealed
        guard let tiles = r.taste() else { return }
        round = r
        save.record(r, day: roundDay, today: today, yesterday: yesterday)
        persist()
        reveal(row: r.tries - 1, tiles: tiles, hintAfter: !hadReveal && r.firstRevealed && r.status == .playing)
    }

    /// 小皿を 1 枚ずつめくる（0.24 秒ずつ）。動きを減らす設定・撮影では一度に
    private func reveal(row: Int, tiles: [Tile], hintAfter: Bool) {
        revealTask?.cancel()
        revealRow = row
        revealed = 0
        let instant = still || reduceMotion
        revealTask = Task { [weak self] in
            guard let self else { return }
            for t in tiles {
                if !instant { try? await Task.sleep(for: .milliseconds(240)) }
                if Task.isCancelled { return }
                self.revealed += 1
                switch t.mark {
                case .hit: self.hitTick += 1; Sound.play(.hit, on: self.soundOn)
                case .near: self.nearTick += 1; Sound.play(.near, on: self.soundOn)
                case .miss: self.missTick += 1; Sound.play(t.sameFamily ? .family : .miss, on: self.soundOn)
                }
            }
            if !instant { try? await Task.sleep(for: .milliseconds(260)) }
            self.revealRow = nil
            self.finishTaste(hintAfter: hintAfter)
        }
    }

    private func finishTaste(hintAfter: Bool) {
        guard let r = round else { return }
        switch r.status {
        case .won:
            winTick += 1
            Sound.play(.win, on: soundOn)
            showResult(after: still ? 0 : 0.9)
        case .lost:
            loseTick += 1
            Sound.play(.lose, on: soundOn)
            showResult(after: still ? 0 : 0.9)
        case .playing:
            if hintAfter { showFirstHint() }
        }
    }

    private func showFirstHint() {
        guard let r = round, let s = Kitchen.seasoning(r.dish.answer[0]) else { return }
        hintTick += 1
        Sound.play(.hint, on: soundOn)
        flash(trf("ヒント：いちばん多いのは「%@」", "Hint: the biggest amount is %@", s.name), seconds: 3.5)
    }

    func makeSummary() -> Summary? {
        guard let r = round, r.status != .playing else { return nil }
        let title = r.dish.hard ? tr("かくし味・むずかしい皿", "Secret Spice · Hard") : (roundDay.map { trf("かくし味 %@", "Secret Spice %@", $0) } ?? tr("かくし味", "Secret Spice"))
        return Summary(dish: r.dish, won: r.status == .won, tries: r.tries,
                       stars: r.status == .won ? Judge.stars(tries: r.tries, hard: r.dish.hard) : 0,
                       isToday: roundDay == today, share: r.shareGrid(title: title), streak: save.streak)
    }

    func showResult(after seconds: Double) {
        summary = makeSummary()
        Task { [weak self] in
            if seconds > 0 { try? await Task.sleep(for: .milliseconds(Int(seconds * 1000))) }
            guard let self, self.summary != nil, self.screen == .play else { return }
            self.activeSheet = .result
        }
    }

    func resultClosed() {
        // 結果を閉じたら台所へ戻る（今日の皿の結果はホームに残る）
        screen = .home
    }

    // MARK: シート

    func switchSheet(to sheet: SheetKind) {
        guard activeSheet != nil else { activeSheet = sheet; return }
        activeSheet = nil
        Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(450))
            self?.activeSheet = sheet
        }
    }

    func flash(_ text: String, seconds: Double = 2.2) {
        bannerTask?.cancel()
        banner = text
        guard !freezeBanner else { return }
        bannerTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(Int(seconds * 1000)))
            if !Task.isCancelled { self?.banner = nil }
        }
    }

    // MARK: 記録

    /// 過去の皿の一覧（新しい順）
    var pastDays: [String] { DailyDish.pastKeys(before: today) }

    func status(day: String) -> RoundStatus? { save.daily[day]?.status }
    func practiceStatus(_ dish: Dish) -> RoundStatus? { save.practice[dish.id]?.status }
}
