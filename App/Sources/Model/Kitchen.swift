import Foundation

/// 入れ物の形（棚の瓶の絵）
enum JarKind: String, Sendable { case jar, bottle, tin, bag, fresh }

/// 調味料。棚の 1 つの瓶
struct Seasoning: Identifiable, Hashable, Sendable {
    let id: String
    let family: Family
    let ja: String
    let en: String
    let shortJa: String
    let shortEn: String
    let color: UInt32
    let kind: JarKind

    var name: String { Lang.isJapanese ? ja : en }
    var short: String { Lang.isJapanese ? shortJa : shortEn }
}

enum Vessel: String, Sendable { case bowl, plate, pot, skillet, flat, cup }
enum Topping: String, Sendable { case cubes, slices, leaves, dots, noodles, rice, swirl, wedge, skewer }

/// 料理の絵の決まり（写真は使わず、器・料理・たれ・飾りの色と形で描く）
struct DishLook: Hashable, Sendable {
    let vessel: Vessel
    let food: UInt32
    let sauce: UInt32
    let garnish: UInt32
    let topping: Topping
}

/// 料理。答えは量の多い順
struct Dish: Identifiable, Hashable, Sendable {
    let id: String
    let region: Region
    let ja: String
    let en: String
    let answer: [String]
    let look: DishLook
    let blurbJa: String
    let blurbEn: String
    let hard: Bool

    var name: String { Lang.isJapanese ? ja : en }
    var blurb: String { Lang.isJapanese ? blurbJa : blurbEn }
    /// 味見できる回数（ふつう 6・むずかしい皿 7）
    var maxTries: Int { hard ? 7 : 6 }
    var size: Int { answer.count }
    var seasonings: [Seasoning] { answer.compactMap { Kitchen.seasoning($0) } }

    /// 系統ごとの数（棚の段に出す「この段から 2 つ」）
    var familyCounts: [Family: Int] {
        var counts: [Family: Int] = [:]
        for s in seasonings { counts[s.family, default: 0] += 1 }
        return counts
    }
}

extension Family {
    var name: String { Lang.isJapanese ? nameJa : nameEn }
}

extension Region {
    var name: String { Lang.isJapanese ? nameJa : nameEn }
}

/// データの引き方
enum Kitchen {
    static let seasonings = KitchenData.seasonings
    static let dishes = KitchenData.dishes
    static let hardDishes = KitchenData.hardDishes
    static let allDishes = dishes + hardDishes

    private static let seasoningIndex: [String: Seasoning] = Dictionary(uniqueKeysWithValues: seasonings.map { ($0.id, $0) })
    private static let dishIndex: [String: Dish] = Dictionary(uniqueKeysWithValues: allDishes.map { ($0.id, $0) })

    static func seasoning(_ id: String) -> Seasoning? { seasoningIndex[id] }
    static func dish(_ id: String) -> Dish? { dishIndex[id] }
    static func family(of id: String) -> Family? { seasoningIndex[id]?.family }

    /// 棚の段（系統ごと、データの順）
    static func shelf(_ family: Family) -> [Seasoning] { seasonings.filter { $0.family == family } }

    /// 練習用：答えに 1 つも入っていない「見本の皿」で始めないよう、決まった最初の皿
    static let tutorialDish = dishes.first { $0.id == "teriyaki" } ?? dishes[0]
}
