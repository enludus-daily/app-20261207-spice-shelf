import Foundation
import Testing
@testable import SpiceShelf

struct DataTests {
    @Test func shelfHasSevenFamiliesOfSeven() {
        #expect(Kitchen.seasonings.count == 49)
        for f in Family.allCases { #expect(Kitchen.shelf(f).count == 7) }
        #expect(Set(Kitchen.seasonings.map(\.id)).count == 49)
    }

    @Test func dishesHaveFiveKnownSeasoningsInOrder() {
        #expect(Kitchen.dishes.count >= 60)
        for d in Kitchen.dishes {
            #expect(d.answer.count == 5, "\(d.id)")
            #expect(Set(d.answer).count == 5, "\(d.id)")
            #expect(d.seasonings.count == 5, "\(d.id)")
            #expect(d.maxTries == 6)
        }
        #expect(Set(Kitchen.dishes.map { $0.answer }).count == Kitchen.dishes.count, "同じ答えの皿がない")
    }

    @Test func hardDishesHaveSeven() {
        #expect(Kitchen.hardDishes.count >= 10)
        for d in Kitchen.hardDishes {
            #expect(d.answer.count == 7 && Set(d.answer).count == 7 && d.seasonings.count == 7, "\(d.id)")
            #expect(d.maxTries == 7)
        }
    }

    @Test func everyJarIsUsedSomewhere() {
        let used = Set(Kitchen.allDishes.flatMap(\.answer))
        for s in Kitchen.seasonings { #expect(used.contains(s.id), "\(s.id)") }
    }

    @Test func bothLanguagesAreFilled() {
        let japanese = try! Regex("[ぁ-んァ-ヶ一-龯]")
        for d in Kitchen.allDishes {
            #expect(!d.ja.isEmpty && !d.en.isEmpty && !d.blurbJa.isEmpty && !d.blurbEn.isEmpty, "\(d.id)")
            #expect(d.en.firstMatch(of: japanese) == nil && d.blurbEn.firstMatch(of: japanese) == nil, "\(d.id)")
        }
        for s in Kitchen.seasonings {
            #expect(s.en.firstMatch(of: japanese) == nil && s.shortEn.firstMatch(of: japanese) == nil, "\(s.id)")
            #expect(s.shortEn.count <= 10, "\(s.id) の短い英語が長い")
        }
        for r in Region.allCases { #expect(!r.nameJa.isEmpty && !r.nameEn.isEmpty) }
    }
}

struct JudgeTests {
    let mapo = Kitchen.dish("mapo")!  // doubanjiang, sweetbean, garlic, sesameoil, sichuan

    @Test func greenYellowGray() {
        let tiles = Judge.grade(["doubanjiang", "garlic", "soy", "salt", "sugar"], answer: mapo.answer)
        #expect(tiles.map(\.mark) == [.hit, .near, .miss, .miss, .miss])
    }

    @Test func sameFamilyRimOnlyWhenThatPositionsAnswerIsTheSameFamily() {
        // 5 番目の答えは花椒（辛）。唐辛子（辛）を置けば、ふちが光る。2 番目の甜麺醤（甘）の位置に砂糖（甘）も光る
        let tiles = Judge.grade(["salt", "sugar", "soy", "miso", "chili"], answer: mapo.answer)
        #expect(tiles[4].mark == .miss && tiles[4].sameFamily)
        #expect(tiles[1].mark == .miss && tiles[1].sameFamily)
        #expect(!tiles[0].sameFamily && !tiles[2].sameFamily)
    }

    @Test func starsByTries() {
        #expect(Judge.stars(tries: 3, hard: false) == 3)
        #expect(Judge.stars(tries: 4, hard: false) == 2)
        #expect(Judge.stars(tries: 6, hard: false) == 1)
        #expect(Judge.stars(tries: 4, hard: true) == 3)
    }
}

struct RoundTests {
    let mapo = Kitchen.dish("mapo")!

    @Test func jarsFillLeftToRightAndToggleOff() {
        var r = Round(dish: mapo)
        r.toggle("salt"); r.toggle("soy")
        #expect(r.slots[0] == "salt" && r.slots[1] == "soy")
        r.toggle("salt")
        #expect(r.slots[0] == nil)
        r.toggle("miso")
        #expect(r.slots[0] == "miso", "空いた最初の小皿に入る")
        let erased = r.eraseLast()
        #expect(erased && r.slots[1] == nil)
    }

    @Test func cannotTasteUntilFull() {
        var r = Round(dish: mapo)
        r.toggle("salt")
        let tasted = r.taste()
        #expect(tasted == nil && r.tries == 0)
    }

    @Test func greensStayForTheNextTaste() {
        var r = Round(dish: mapo)
        for id in ["doubanjiang", "soy", "garlic", "salt", "sugar"] { r.toggle(id) }
        _ = r.taste()
        #expect(r.slots == ["doubanjiang", nil, "garlic", nil, nil])
    }

    @Test func fourMissesRevealTheMostUsedAndLockIt() {
        var r = Round(dish: mapo, guesses: Array(repeating: ["salt", "soy", "miso", "sugar", "honey"], count: 4))
        #expect(r.firstRevealed && r.status == .playing)
        #expect(r.slots[0] == "doubanjiang" && r.isLocked(0))
        r.clear(slot: 0)
        #expect(r.slots[0] == "doubanjiang", "教えた答えは外せない")
        #expect(r.jarStates["doubanjiang"] == .hit)
    }

    @Test func sixMissesLoseAndAWinStops() {
        let miss = Array(repeating: ["salt", "soy", "miso", "sugar", "honey"], count: 6)
        #expect(Round(dish: mapo, guesses: miss).status == .lost)
        let win = Round(dish: mapo, guesses: [["salt", "soy", "miso", "sugar", "honey"], mapo.answer])
        #expect(win.status == .won && win.tries == 2)
    }

    @Test func familyCountsAndRemaining() {
        let counts = mapo.familyCounts
        #expect(counts[.hot] == 2 && counts[.sweet] == 1 && counts[.aroma] == 1 && counts[.umami] == 1 && counts[.salty] == nil)
        let r = Round(dish: mapo, guesses: [["doubanjiang", "soy", "miso", "sugar", "honey"]])
        #expect(r.remaining(in: .hot) == 1)
    }

    @Test func glowingShelvesComeFromTheLastTaste() {
        let r = Round(dish: mapo, guesses: [["salt", "sugar", "soy", "miso", "chili"]])
        #expect(r.glowingFamilies == [.sweet, .hot])
    }

    @Test func shareGridHidesTheAnswer() {
        let r = Round(dish: mapo, guesses: [["doubanjiang", "garlic", "soy", "salt", "chili"], mapo.answer])
        let grid = r.shareGrid(title: "Secret Spice")
        #expect(grid.contains("2/6"))
        #expect(grid.contains("🟩🟨⬜⬜🟫"))
        for s in Kitchen.seasonings { #expect(!grid.contains(s.en) && !grid.contains(s.ja)) }
    }
}

struct DailyTests {
    @Test func sameDaySameDishForEveryone() {
        #expect(DailyDish.dish(for: "2026-12-07").id == DailyDish.dish(for: "2026-12-07").id)
    }

    @Test func eachCycleServesEveryDishOnceWithoutTheSameRegionTwiceInARow() {
        let n = Kitchen.dishes.count
        for cycle in 0..<3 {
            let ids = (0..<n).map { DailyDish.dish(for: Days.key(index: cycle * n + $0)) }
            #expect(Set(ids.map(\.id)).count == n)
            let repeats = zip(ids, ids.dropFirst()).filter { $0.region == $1.region }.count
            #expect(repeats <= 1, "となりが同じ地方 \(repeats) 回")
        }
    }

    @Test func dayIndexRoundTrips() {
        #expect(Days.index("2026-11-01") == 0)
        #expect(Days.key(index: 36) == "2026-12-07")
        #expect(Days.index(Days.key(index: 400)) == 400)
    }

    @Test func pastDaysAreBeforeToday() {
        let past = DailyDish.pastKeys(before: "2026-12-07", limit: 7)
        #expect(past.first == "2026-12-06" && past.count == 7)
        #expect(DailyDish.pastKeys(before: "2026-12-07").count == 36)
    }
}

struct SaveTests {
    let today = "2026-12-07", yesterday = "2026-12-06"

    @Test func everyTasteIsSavedAndAWinGrowsTheStreak() {
        var s = SaveData()
        s.streak = 4
        s.lastWinDay = yesterday
        let dish = DailyDish.dish(for: today)
        var r = Round(dish: dish)
        for id in ["salt", "soy", "miso", "sugar", "honey"] { r.toggle(id) }
        _ = r.taste()
        s.record(r, day: today, today: today, yesterday: yesterday)
        #expect(s.daily[today]?.guesses.count == 1 && s.daily[today]?.status == .playing)
        #expect(s.streak == 4)
        let won = Round(dish: dish, guesses: r.raw + [dish.answer])
        s.record(won, day: today, today: today, yesterday: yesterday)
        #expect(s.streak == 5 && s.bestStreak == 5 && s.wins == 1)
        #expect(s.distribution[won.tries] == 1)
        // もう一度記録しても二重に数えない
        s.record(won, day: today, today: today, yesterday: yesterday)
        #expect(s.wins == 1 && s.streak == 5)
        #expect(s.jarsFound >= 5)
    }

    @Test func aGapResetsTheStreak() {
        var s = SaveData()
        s.streak = 9
        s.lastWinDay = "2026-12-01"
        s.refreshStreak(today: today, yesterday: yesterday)
        #expect(s.streak == 0)
    }

    @Test func losingTodayResetsAndPastDaysDoNotCount() {
        var s = SaveData()
        s.streak = 3
        s.lastWinDay = yesterday
        let past = DailyDish.dish(for: "2026-12-01")
        s.record(Round(dish: past, guesses: [past.answer]), day: "2026-12-01", today: today, yesterday: yesterday)
        #expect(s.streak == 3, "過去の皿は続けた日に数えない")
        let dish = DailyDish.dish(for: today)
        let wrong = Array(Kitchen.seasonings.map(\.id).filter { !dish.answer.contains($0) }.prefix(5))
        s.record(Round(dish: dish, guesses: Array(repeating: wrong, count: 6)), day: today, today: today, yesterday: yesterday)
        #expect(s.streak == 0 && s.losses == 1)
    }

    @Test func roundTripsThroughJSON() throws {
        var s = SaveData()
        s.streak = 2
        s.found["soy"] = 3
        let data = try JSONEncoder().encode(s)
        #expect(try JSONDecoder().decode(SaveData.self, from: data) == s)
    }
}

/// うれしい・惜しい・怖いを数字で確かめる（監督の指示 #84）
struct TensionTests {
    @Test func hintsAlwaysLeadToTheAnswerWithinSix() {
        var total = 0, games = 0, late = 0
        for d in Kitchen.dishes {
            for seed in 1...3 as ClosedRange<UInt64> {
                let r = Solver.play(d, style: .smart, seed: seed &* 97 &+ stableSeed(d.id) % 1000)
                #expect(r.tries != nil, "\(d.id) をヒントを使う解き手が 6 回で当てられない")
                total += r.tries ?? 7
                games += 1
                if (r.tries ?? 7) >= 5 { late += 1 }
            }
        }
        let avg = Double(total) / Double(games)
        #expect(avg >= 3.0 && avg <= 4.6, "平均 \(avg) 回")
        // 惜しい：5〜6 回目にずれ込む皿が 2〜4 割
        let lateRate = Double(late) / Double(games)
        #expect(lateRate >= 0.15 && lateRate <= 0.4, "5 回目以降 \(lateRate)")
    }

    @Test func hardDishesAreSolvableWithinSeven() {
        for d in Kitchen.hardDishes {
            for seed in 1...3 as ClosedRange<UInt64> {
                #expect(Solver.play(d, style: .smart, seed: seed).tries != nil, "\(d.id)")
            }
        }
    }

    @Test func familyOnlyGuessingMissesSometimes() {
        var wins = 0, games = 0
        for d in Kitchen.dishes {
            for seed in 1...4 as ClosedRange<UInt64> {
                if Solver.play(d, style: .family, seed: seed &+ 500).tries != nil { wins += 1 }
                games += 1
            }
        }
        let rate = Double(wins) / Double(games)
        // 料理の知識なしで段の数とふちだけ使うと、3 皿に 1 皿ほど外れる
        #expect(rate >= 0.5 && rate <= 0.85, "系統だけの解き手 \(rate)")
    }

    @Test func randomGuessingAlmostNeverWins() {
        var wins = 0, games = 0
        for d in Kitchen.dishes {
            for seed in 1...20 as ClosedRange<UInt64> {
                if Solver.play(d, style: .random, seed: seed).tries != nil { wins += 1 }
                games += 1
            }
        }
        #expect(Double(wins) / Double(games) < 0.01)
    }
}

@MainActor
struct AccessTests {
    @Test func freePlayersGetTodayTheLastSevenAndOneHardDishToTry() {
        let model = AppModel(persists: false, now: Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 7, hour: 12))!)
        #expect(model.canPlay(day: model.today))
        #expect(model.canPlay(day: "2026-11-30"))
        #expect(!model.canPlay(day: "2026-11-29"))
        #expect(model.canPlayHard(Kitchen.hardDishes[0]))
        #expect(!model.canPlayHard(Kitchen.hardDishes[1]))
        model.forcePro = true
        #expect(model.canPlay(day: "2026-11-01") && model.canPlayHard(Kitchen.hardDishes[9]))
    }
}
