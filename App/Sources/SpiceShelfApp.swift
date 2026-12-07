import SwiftUI
import UIKit

@main
struct SpiceShelfApp: App {
    private let model = Launch.shared

    var body: some Scene {
        WindowGroup {
            RootView(model: model)
        }
    }
}

struct RootView: View {
    let model: AppModel
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        @Bindable var model = model
        ZStack {
            TileWall().equatable().ignoresSafeArea()
            if !model.onboarded {
                OnboardingView().transition(.opacity)
            } else if model.screen == .play {
                PlayView().transition(.opacity)
            } else {
                HomeView().transition(.opacity)
            }
        }
        // シートが出ている間は、下の画面を読み上げ・UI テストの対象から外す
        .accessibilityHidden(model.activeSheet != nil)
        .animation(Launch.isFreshUITest ? nil : .easeOut(duration: 0.25), value: model.screen)
        .animation(Launch.isFreshUITest ? nil : .spring(response: 0.3, dampingFraction: 0.8), value: model.banner)
        .transaction { t in
            if Launch.isFreshUITest {
                t.disablesAnimations = true
                t.animation = nil
            }
        }
        .environment(model)
        // 台所の壁を自前で描くので、ライトに固定する
        .preferredColorScheme(.light)
        .sheet(item: $model.activeSheet, onDismiss: {
            if model.summary != nil, model.activeSheet == nil, model.screen == .play { model.resultClosed() }
        }) { sheet in
            SheetContent(sheet: sheet)
                .environment(model)
                .environment(\.locale, Lang.locale)
                .presentationCornerRadius(Theme.radiusL)
                .presentationDetents([.large])
                .preferredColorScheme(.light)
        }
        // 手応えの表（README）：瓶を取る・戻す・当たり・順違い・外れ・勝ち・負け・ヒント・注意
        .sensoryFeedback(trigger: model.pickTick) { _, _ in model.hapticsOn ? .selection : nil }
        .sensoryFeedback(trigger: model.dropTick) { _, _ in model.hapticsOn ? .impact(flexibility: .soft, intensity: 0.4) : nil }
        .sensoryFeedback(trigger: model.hitTick) { _, _ in model.hapticsOn ? .impact(weight: .medium, intensity: 0.8) : nil }
        .sensoryFeedback(trigger: model.nearTick) { _, _ in model.hapticsOn ? .impact(weight: .light, intensity: 0.6) : nil }
        .sensoryFeedback(trigger: model.missTick) { _, _ in model.hapticsOn ? .impact(flexibility: .soft, intensity: 0.25) : nil }
        .sensoryFeedback(trigger: model.winTick) { _, _ in model.hapticsOn ? .success : nil }
        .sensoryFeedback(trigger: model.loseTick) { _, _ in model.hapticsOn ? .error : nil }
        .sensoryFeedback(trigger: model.hintTick) { _, _ in model.hapticsOn ? .impact(flexibility: .soft, intensity: 0.7) : nil }
        .sensoryFeedback(trigger: model.warnTick) { _, _ in model.hapticsOn ? .warning : nil }
        .modifier(WideOverride(on: Launch.scene == "wide" || Launch.scene == "widehome"))
        .task { await Launch.run(model) }
        .task {
            await model.purchases.load()
        }
        .onAppear { model.reduceMotion = reduceMotion }
        .onChange(of: reduceMotion) { _, v in model.reduceMotion = v }
        .onChange(of: scenePhase) { _, phase in
            guard !model.still, !Launch.isDemo, !Launch.isFreshUITest, phase == .active else { return }
            model.refreshDay()
        }
        .environment(\.locale, Lang.locale)
    }
}

/// 撮影の場面 wide だけ、広い画面の並べ方（size class regular）を強制する（Duo の内側は CI で描かれないため）
struct WideOverride: ViewModifier {
    let on: Bool
    func body(content: Content) -> some View {
        if on {
            GeometryReader { geo in
                let target: CGFloat = 900
                let scale = geo.size.width / target
                content
                    .environment(\.horizontalSizeClass, .regular)
                    .frame(width: target, height: geo.size.height / scale)
                    .scaleEffect(scale, anchor: .topLeading)
            }
            .background(TileWall().equatable().ignoresSafeArea())
        } else {
            content
        }
    }
}

/// 起動の仕方：ふつう・撮影（-screenshotScene <名前>）・デモ（-demo）・UI テスト（-uiTestFresh）。
/// 撮影とデモは見本のデータで動かし、保存されたデータを書き換えない
@MainActor
enum Launch {
    /// 撮る画面の名前。後ろに _ja を付けると日本語で撮る（CI のシミュレータは英語のため）
    static var scene: String? {
        var value = UserDefaults.standard.string(forKey: "screenshotScene") ?? ""
        if value.hasSuffix("_ja") { value = String(value.dropLast(3)) }
        return value.isEmpty || value == "launch" ? nil : value
    }

    static var forcesJapanese: Bool {
        UserDefaults.standard.string(forKey: "screenshotScene")?.hasSuffix("_ja") ?? false
    }

    static var isDemo: Bool { ProcessInfo.processInfo.arguments.contains("-demo") }
    static var isFreshUITest: Bool { ProcessInfo.processInfo.arguments.contains("-uiTestFresh") }

    static let shared: AppModel = makeModel()

    /// 撮影の日（決まった日にして、毎回同じ皿になるように）
    static func stageDate() -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 7, hour: 20, minute: 0)) ?? Date()
    }

    static func makeModel() -> AppModel {
        Lang.forcedJapanese = forcesJapanese
        if isFreshUITest {
            // シートの出入りの動きを止める（閉じかけのシートの下で、主なボタンが「押せない」と判定されないように）
            UIView.setAnimationsEnabled(false)
            let model = AppModel(persists: false, now: stageDate())
            model.still = true
            model.soundOn = false
            return model
        }
        guard isDemo || scene != nil else { return AppModel() }
        let model = AppModel(persists: false, now: stageDate())
        model.still = scene != nil
        model.freezeBanner = scene != nil
        model.soundOn = isDemo
        let name = scene ?? ""
        model.onboarded = !name.hasPrefix("onboarding")
        model.onboardingPage = name == "onboarding2" ? 1 : (name == "onboarding3" ? 2 : 0)
        if name != "empty" && !name.hasPrefix("onboarding") {
            model.save = sampleSave(model)
        }
        return model
    }

    /// 見本：遊んで 9 日目くらい。きのうまでの 7 皿のうち 5 皿を当て、1 皿は外れ
    static func sampleSave(_ model: AppModel) -> SaveData {
        var s = SaveData()
        for back in (1...9).reversed() where back != 6 {
            let day = Days.offset(model.now, days: -back, calendar: model.calendar)
            let yesterday = Days.offset(model.now, days: -back - 1, calendar: model.calendar)
            let dish = DailyDish.dish(for: day)
            let style: Solver.Style = back == 3 ? .family : .smart
            let played = Solver.play(dish, style: style, seed: UInt64(back) * 31)
            s.record(Round(dish: dish, guesses: played.guesses), day: day, today: day, yesterday: yesterday)
        }
        return s
    }

    /// 解き手の最初の n 回の味見
    static func partial(_ dish: Dish, count: Int, seed: UInt64 = 7) -> [[String]] {
        Array(Solver.play(dish, style: .smart, seed: seed).guesses.prefix(count))
    }

    /// 外れる味見（でたらめ 6 回）
    static func missing(_ dish: Dish) -> [[String]] {
        Solver.play(dish, style: .random, seed: 3).guesses
    }

    static func run(_ model: AppModel) async {
        if isDemo {
            await Demo.play(model)
            return
        }
        guard let scene else { return }
        if scene.hasPrefix("onboarding") { return }
        let today = model.todayDish
        switch scene {
        case "play", "wide":
            model.open(today, day: model.today)
            replay(model, partial(today, count: 2, seed: 11), fill: 3)
        case "hint":
            // 4 回外して、いちばん多い調味料を教えた
            let guesses = Solver.play(today, style: .family, seed: 5).guesses
            model.open(today, day: model.today)
            replay(model, Array(guesses.prefix(4)), fill: 0)
            if model.round?.firstRevealed == true {
                model.banner = trf("ヒント：いちばん多いのは「%@」", "Hint: the biggest amount is %@", Kitchen.seasoning(today.answer[0])?.name ?? "")
            }
        case "result":
            model.open(today, day: model.today)
            replay(model, Solver.play(today, style: .smart, seed: 11).guesses, fill: 0)
            model.summary = model.makeSummary()
            model.activeSheet = .result
        case "board":
            model.open(today, day: model.today)
            replay(model, Solver.play(today, style: .smart, seed: 11).guesses, fill: 0)
        case "lost":
            model.open(today, day: model.today)
            replay(model, missing(today), fill: 0)
            model.summary = model.makeSummary()
            model.activeSheet = .result
        case "hard":
            model.forcePro = true
            if let d = Kitchen.dish("hotpot") {
                model.open(d, day: nil)
                replay(model, partial(d, count: 2, seed: 2), fill: 2)
            }
        case "homedone", "widehome":
            var s = model.save
            s.record(Round(dish: today, guesses: Solver.play(today, style: .smart, seed: 11).guesses), day: model.today, today: model.today, yesterday: model.yesterday)
            model.save = s
        case "archive": model.activeSheet = .archive
        case "proarchive":
            model.forcePro = true
            model.activeSheet = .archive
        case "stats": model.activeSheet = .stats
        case "prostats":
            model.forcePro = true
            model.activeSheet = .stats
        case "settings": model.activeSheet = .settings
        case "paywall": model.activeSheet = .paywall
        case "howto": model.activeSheet = .howto
        default: break
        }
    }

    /// 味見を再現し、最後に次の小皿を n 個置く（撮影の静止画）
    static func replay(_ model: AppModel, _ guesses: [[String]], fill: Int) {
        guard let dish = model.round?.dish else { return }
        var r = Round(dish: dish, guesses: guesses)
        let next = Solver.play(dish, style: .smart, seed: 11).guesses.last ?? []
        for id in next where fill > 0 && r.slots.compactMap({ $0 }).count < fill + (r.firstRevealed ? 1 : 0) {
            if !r.contains(id) { r.toggle(id) }
        }
        model.round = r
        var s = model.save
        if let day = model.roundDay { s.record(r, day: day, today: model.today, yesterday: model.yesterday) }
        model.save = s
    }
}

/// デモの再生（YouTube の録画用。人の操作なしで約 18 秒）
/// 台所の今日の一皿 → 棚から瓶を選んで味見（色がめくれる）→ ふちの光る段を手がかりに入れかえ → 当てて結果
@MainActor
enum Demo {
    static func play(_ model: AppModel) async {
        func wait(_ s: Double) async { try? await Task.sleep(for: .milliseconds(Int(s * 1000))) }
        model.onboarded = true
        await wait(2.2)
        let dish = model.todayDish
        model.open(dish, day: model.today)
        await wait(1.0)
        let plan = Solver.play(dish, style: .smart, seed: 11).guesses
        for guess in plan {
            for id in guess where !(model.round?.contains(id) ?? false) {
                model.tapJar(id)
                await wait(0.32)
            }
            await wait(0.25)
            model.taste()
            await wait(Double(dish.size) * 0.24 + 0.9)
        }
    }
}
