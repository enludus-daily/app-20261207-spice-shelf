import Foundation

/// 自動の解き手（決まりのテストとデモと撮影の見本に使う）。
/// - smart：料理の地方でよく使う調味料から試し、色・段の数・同じ系統のふち・教えられた答えを全部使う
/// - family：段の数と同じ系統のふちは使うが、料理の知識なし（段の中はでたらめ）
/// - random：毎回でたらめに選ぶ
enum Solver {
    enum Style: Sendable { case smart, family, random }

    /// 解く。当てた回数（はずれたら nil）と、味見の並び
    static func play(_ dish: Dish, style: Style, seed: UInt64) -> (tries: Int?, guesses: [[String]]) {
        var rng = SeededRandom(seed: seed)
        var round = Round(dish: dish)
        let weights = style == .smart ? prior(for: dish) : [:]
        while round.status == .playing {
            let guess = style == .random ? randomGuess(dish.size, &rng) : nextGuess(round, weights: weights, noisy: style == .family, rng: &rng)
            var r = round
            r.setSlots(guess.map { Optional($0) })
            if r.taste() == nil {
                // 並べられなかったとき（同じ調味料が 2 つなど）は、空きをでたらめに埋める
                r = round
                for id in Kitchen.seasonings.map(\.id).shuffled(using: &rng) where !r.isFull && !r.contains(id) { r.toggle(id) }
                _ = r.taste()
            }
            round = r
        }
        return (round.status == .won ? round.tries : nil, round.raw)
    }

    /// 料理の地方でよく使う調味料ほど重い（自分の皿は数えない）
    static func prior(for dish: Dish) -> [String: Double] {
        var w: [String: Double] = [:]
        for s in Kitchen.seasonings { w[s.id] = 0.2 }
        for d in Kitchen.allDishes where d.id != dish.id {
            for id in d.answer {
                w[id, default: 0.2] += 0.3
                if d.region == dish.region { w[id, default: 0.2] += 2.0 }
            }
        }
        return w
    }

    private static func randomGuess(_ n: Int, _ rng: inout SeededRandom) -> [String] {
        Array(Kitchen.seasonings.map(\.id).shuffled(using: &rng).prefix(n))
    }

    /// 分かっていることに合う並びを 80 通り作り、重みのいちばん大きいものを選ぶ
    static func nextGuess(_ round: Round, weights: [String: Double], noisy: Bool, rng: inout SeededRandom) -> [String] {
        let dish = round.dish
        let n = dish.size
        let all = Kitchen.seasonings
        var excluded = Set<String>()
        var green: [Int: String] = [:]
        var forbid: [String: Set<Int>] = [:]
        var notAt = Array(repeating: Set<String>(), count: n)
        var posFamilies = Array(repeating: Set(Family.allCases), count: n)
        for row in round.guesses {
            for (i, t) in row.enumerated() {
                guard let f = Kitchen.family(of: t.seasoning) else { continue }
                switch t.mark {
                case .hit:
                    green[i] = t.seasoning
                    posFamilies[i] = [f]
                    forbid[t.seasoning, default: []] = forbid[t.seasoning] ?? []
                case .near, .miss:
                    notAt[i].insert(t.seasoning)
                    if t.mark == .near { forbid[t.seasoning, default: []].insert(i) } else { excluded.insert(t.seasoning) }
                    if t.sameFamily { posFamilies[i] = posFamilies[i].intersection([f]) } else { posFamilies[i].remove(f) }
                }
            }
        }
        if round.firstRevealed {
            green[0] = dish.answer[0]
            posFamilies[0] = Kitchen.family(of: dish.answer[0]).map { [$0] } ?? posFamilies[0]
            forbid[dish.answer[0], default: []] = forbid[dish.answer[0]] ?? []
        }
        let counts = dish.familyCounts
        func fits(_ id: String, _ i: Int) -> Bool {
            guard let f = Kitchen.family(of: id) else { return false }
            return !notAt[i].contains(id) && posFamilies[i].contains(f) && !(forbid[id]?.contains(i) ?? false)
        }
        var best: [String]?
        var bestScore = -1.0
        for _ in 0..<80 {
            var slots = [String?](repeating: nil, count: n)
            var used = Set<String>()
            for (i, id) in green { slots[i] = id; used.insert(id) }
            var ok = true
            for y in forbid.keys.sorted().shuffled(using: &rng) where !used.contains(y) {
                let options = (0..<n).filter { slots[$0] == nil && fits(y, $0) }
                guard let i = options.randomElement(using: &rng) else { ok = false; break }
                slots[i] = y
                used.insert(y)
            }
            guard ok else { continue }
            var left = counts
            for id in used { if let f = Kitchen.family(of: id) { left[f, default: 0] -= 1 } }
            var score = 1.0
            for i in (0..<n).filter({ slots[$0] == nil }).shuffled(using: &rng) {
                var options = all.filter { s in
                    !used.contains(s.id) && forbid[s.id] == nil && !excluded.contains(s.id) && fits(s.id, i) && left[s.family, default: 0] > 0
                }.map(\.id)
                if options.isEmpty {
                    options = all.map(\.id).filter { !used.contains($0) }
                    score *= 0.01
                }
                let pick: String
                if noisy {
                    pick = options.randomElement(using: &rng) ?? options[0]
                } else {
                    pick = options.max { a, b in
                        (weights[a] ?? 1) * (0.75 + 0.5 * rng.double()) < (weights[b] ?? 1) * (0.75 + 0.5 * rng.double())
                    } ?? options[0]
                }
                slots[i] = pick
                used.insert(pick)
                if let f = Kitchen.family(of: pick) { left[f, default: 0] -= 1 }
                score *= weights[pick] ?? 1
            }
            if score > bestScore {
                bestScore = score
                best = slots.compactMap { $0 }
            }
        }
        return best ?? randomGuess(n, &rng)
    }
}

