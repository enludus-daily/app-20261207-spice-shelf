import Foundation

/// 日付の決まり（端末の暦の 0 時で変わる。全員同じ皿）
enum Days {
    /// 皿の 1 日目（ここから毎日 1 皿。過去の皿はこの日から）
    static let epoch = DateComponents(year: 2026, month: 11, day: 1)

    static func key(_ date: Date, calendar: Calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    static func date(_ key: String, calendar: Calendar) -> Date? {
        let p = key.split(separator: "-").compactMap { Int($0) }
        guard p.count == 3 else { return nil }
        return calendar.date(from: DateComponents(year: p[0], month: p[1], day: p[2], hour: 12))
    }

    static func offset(_ date: Date, days: Int, calendar: Calendar) -> String {
        key(calendar.date(byAdding: .day, value: days, to: date) ?? date, calendar: calendar)
    }

    /// 1 日目からの日数（0 始まり）。1 日目より前は -1 以下
    static func index(_ key: String) -> Int {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC") ?? .current
        guard let d = date(key, calendar: cal),
              let start = cal.date(from: DateComponents(year: epoch.year, month: epoch.month, day: epoch.day, hour: 12)) else { return -1 }
        return cal.dateComponents([.day], from: start, to: d).day ?? -1
    }

    static func key(index: Int) -> String {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC") ?? .current
        let start = cal.date(from: DateComponents(year: epoch.year, month: epoch.month, day: epoch.day, hour: 12)) ?? Date()
        return key(cal.date(byAdding: .day, value: index, to: start) ?? start, calendar: cal)
    }
}

/// 今日の皿。78 皿を 1 周ごとに違う順に並べる（同じ地方が続かないように）
enum DailyDish {
    static func dish(for key: String) -> Dish {
        let i = max(0, Days.index(key))
        let n = Kitchen.dishes.count
        let order = cycleOrder(i / n)
        return Kitchen.dishes[order[i % n]]
    }

    /// 1 周の並び。周ごとの種で混ぜ、となりが同じ地方にならないように直す
    static func cycleOrder(_ cycle: Int) -> [Int] {
        var rng = SeededRandom(seed: UInt64(9_001 + cycle * 7_919))
        var order = Array(Kitchen.dishes.indices)
        for i in stride(from: order.count - 1, to: 0, by: -1) {
            order.swapAt(i, rng.int(i + 1))
        }
        for i in 1..<order.count where Kitchen.dishes[order[i]].region == Kitchen.dishes[order[i - 1]].region {
            if let j = ((i + 1)..<order.count).first(where: {
                Kitchen.dishes[order[$0]].region != Kitchen.dishes[order[i - 1]].region
            }) {
                order.swapAt(i, j)
            }
        }
        return order
    }

    /// 過去の皿（新しい順）。今日は含まない
    static func pastKeys(before today: String, limit: Int? = nil) -> [String] {
        let t = Days.index(today)
        guard t > 0 else { return [] }
        let all = (0..<t).reversed().map { Days.key(index: $0) }
        if let limit { return Array(all.prefix(limit)) }
        return all
    }
}

/// 決まった乱数（同じ種なら同じ並び）
struct SeededRandom: RandomNumberGenerator, Sendable {
    private var state: UInt64
    init(seed: UInt64) { state = seed &+ 0x9E37_79B9_7F4A_7C15 }
    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
    mutating func int(_ upper: Int) -> Int { upper <= 1 ? 0 : Int(next() % UInt64(upper)) }
    mutating func double() -> Double { Double(next() >> 11) / Double(1 << 53) }
}
