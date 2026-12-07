import Foundation

/// 小皿の判定
enum Mark: String, Codable, Sendable {
    /// 入っていて、量の順も合う（緑）
    case hit
    /// 入っているが、量の順が違う（黄）
    case near
    /// 入っていない（灰）
    case miss
}

/// 味見した 1 つの小皿の結果
struct Tile: Hashable, Codable, Sendable {
    let seasoning: String
    let mark: Mark
    /// 緑でないとき、この位置の答えと同じ系統か（小皿のふちが系統の色で光る）
    let sameFamily: Bool
}

/// 判定（画面から切り離す）
enum Judge {
    static func grade(_ guess: [String], answer: [String]) -> [Tile] {
        guess.enumerated().map { i, g in
            let target = i < answer.count ? answer[i] : ""
            if target == g { return Tile(seasoning: g, mark: .hit, sameFamily: false) }
            let same = Kitchen.family(of: target) != nil && Kitchen.family(of: target) == Kitchen.family(of: g)
            return Tile(seasoning: g, mark: answer.contains(g) ? .near : .miss, sameFamily: same)
        }
    }

    static func isSolved(_ tiles: [Tile]) -> Bool { !tiles.isEmpty && tiles.allSatisfy { $0.mark == .hit } }

    /// 何回はずれたら「いちばん多い調味料」を教えるか
    static let revealAfterMisses = 4

    /// 星：ふつうの皿は 1〜3 回で 3 つ、4 回で 2 つ、5〜6 回で 1 つ（むずかしい皿は 1 回ずつゆるい）
    static func stars(tries: Int, hard: Bool) -> Int {
        let t = hard ? tries - 1 : tries
        if t <= 3 { return 3 }
        if t == 4 { return 2 }
        return 1
    }
}

/// 棚の瓶から分かっていること
enum JarState: Int, Comparable, Sendable {
    case unknown, miss, near, hit
    static func < (a: JarState, b: JarState) -> Bool { a.rawValue < b.rawValue }
}

enum RoundStatus: String, Codable, Sendable { case playing, won, lost }

/// 1 皿の勝負。味見のたびに保存する
struct Round: Equatable, Sendable {
    let dish: Dish
    private(set) var guesses: [[Tile]] = []
    /// いま並べている小皿（nil は空き）
    private(set) var slots: [String?]

    init(dish: Dish, guesses: [[String]] = []) {
        self.dish = dish
        self.slots = Array(repeating: nil, count: dish.size)
        for g in guesses where status == .playing {
            self.guesses.append(Judge.grade(g, answer: dish.answer))
        }
        resetSlots()
    }

    var status: RoundStatus {
        if let last = guesses.last, Judge.isSolved(last) { return .won }
        return guesses.count >= dish.maxTries ? .lost : .playing
    }
    var tries: Int { guesses.count }
    var triesLeft: Int { max(0, dish.maxTries - guesses.count) }
    var misses: Int { status == .won ? guesses.count - 1 : guesses.count }
    /// 4 回はずれると、いちばん多い調味料を最初の小皿に置いて教える
    var firstRevealed: Bool { misses >= Judge.revealAfterMisses }
    var isFull: Bool { slots.allSatisfy { $0 != nil } }
    var raw: [[String]] { guesses.map { $0.map(\.seasoning) } }

    /// 最初の小皿が教えられた答えで固定されているか
    func isLocked(_ index: Int) -> Bool { index == 0 && firstRevealed && status == .playing }

    func contains(_ id: String) -> Bool { slots.contains(id) }

    /// 棚の瓶をタップ：空いている最初の小皿へ。すでに並べていれば外す。いっぱいなら何もしない（false）
    @discardableResult
    mutating func toggle(_ id: String) -> Bool {
        guard status == .playing, Kitchen.seasoning(id) != nil else { return false }
        if let i = slots.firstIndex(of: id) {
            guard !isLocked(i) else { return false }
            slots[i] = nil
            return true
        }
        guard let free = slots.indices.first(where: { slots[$0] == nil && !isLocked($0) }) else { return false }
        slots[free] = id
        return true
    }

    /// 並びを丸ごと置きかえる（解き手・デモ用。教えられた答えはそのまま）
    mutating func setSlots(_ next: [String?]) {
        guard next.count == slots.count, status == .playing else { return }
        slots = next
        if firstRevealed { slots[0] = dish.answer[0] }
    }

    /// 小皿をタップ：外す
    mutating func clear(slot index: Int) {
        guard slots.indices.contains(index), !isLocked(index) else { return }
        slots[index] = nil
    }

    /// 「消す」：最後に置いた（右端の）小皿を外す
    @discardableResult
    mutating func eraseLast() -> Bool {
        guard let i = slots.indices.last(where: { slots[$0] != nil && !isLocked($0) }) else { return false }
        slots[i] = nil
        return true
    }

    /// 味見する。並びきっていなければ nil
    mutating func taste() -> [Tile]? {
        guard status == .playing, isFull else { return nil }
        let guess = slots.compactMap { $0 }
        guard Set(guess).count == guess.count else { return nil }
        let tiles = Judge.grade(guess, answer: dish.answer)
        guesses.append(tiles)
        resetSlots()
        return tiles
    }

    /// 次の味見の並び：緑だった小皿は残す（同じ位置で当たったもの）、教えられた答えも置く
    private mutating func resetSlots() {
        var next: [String?] = Array(repeating: nil, count: dish.size)
        if let last = guesses.last, status == .playing {
            for (i, t) in last.enumerated() where t.mark == .hit { next[i] = t.seasoning }
        }
        if firstRevealed && status == .playing { next[0] = dish.answer[0] }
        slots = next
    }

    /// 瓶ごとの分かっていること（いちばん良い結果）
    var jarStates: [String: JarState] {
        var states: [String: JarState] = [:]
        for row in guesses {
            for t in row {
                let s: JarState = t.mark == .hit ? .hit : (t.mark == .near ? .near : .miss)
                states[t.seasoning] = max(states[t.seasoning] ?? .unknown, s)
            }
        }
        if firstRevealed { states[dish.answer[0]] = .hit }
        return states
    }

    /// 棚の段が光る：最後の味見で「この位置は同じ系統」が出た系統
    var glowingFamilies: Set<Family> {
        guard let last = guesses.last, status == .playing else { return [] }
        return Set(last.filter { $0.sameFamily && $0.mark != .hit }.compactMap { Kitchen.family(of: $0.seasoning) })
    }

    /// 段ごとに、まだ見つけていない答えの数（「あと 1」）
    func remaining(in family: Family) -> Int {
        let found = Set(jarStates.filter { $0.value >= .near }.map(\.key))
        return dish.answer.filter { Kitchen.family(of: $0) == family && !found.contains($0) }.count
    }

    /// 共有の格子（答えは見えない）
    func shareGrid(title: String) -> String {
        let rows = guesses.map { row in
            row.map { t in
                switch t.mark {
                case .hit: "🟩"
                case .near: "🟨"
                case .miss: t.sameFamily ? "🟫" : "⬜"
                }
            }.joined()
        }
        let score = status == .won ? "\(tries)/\(dish.maxTries)" : "X/\(dish.maxTries)"
        return ([title + " " + score] + rows).joined(separator: "\n")
    }
}
