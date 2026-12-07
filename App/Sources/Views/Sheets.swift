import StoreKit
import SwiftUI

struct SheetContent: View {
    let sheet: SheetKind
    var body: some View {
        switch sheet {
        case .result: ResultSheet()
        case .archive: ArchiveSheet()
        case .stats: StatsSheet()
        case .settings: SettingsSheet()
        case .paywall: PaywallSheet()
        case .howto: HowToSheet()
        }
    }
}

/// シートの見出しと閉じる
struct SheetHeader: View {
    @Environment(AppModel.self) private var model
    let title: String

    var body: some View {
        HStack {
            Text(title).font(Theme.dishTitle(24)).foregroundStyle(Theme.ink)
            Spacer()
            Button {
                model.activeSheet = nil
            } label: {
                Image(systemName: "xmark").font(.system(size: 15, weight: .bold))
            }
            .buttonStyle(ChipButtonStyle())
            .accessibilityLabel(tr("閉じる", "Close"))
            .accessibilityIdentifier("main.close")
        }
        .padding(.horizontal, 18)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }
}

// MARK: - 結果

struct ResultSheet: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        if let s = model.summary {
            VStack(spacing: 0) {
                SheetHeader(title: s.won ? tr("できあがり！", "Nailed it!") : tr("今日はここまで", "Out of tastes"))
                ScrollView {
                    VStack(spacing: 14) {
                        HStack(spacing: 6) {
                            ForEach(0..<3, id: \.self) { i in
                                Image(systemName: i < s.stars ? "star.fill" : "star")
                                    .font(.system(size: 30, weight: .bold))
                                    .foregroundStyle(i < s.stars ? Theme.near : Theme.grout)
                                    .scaleEffect(i < s.stars ? 1 : 0.85)
                            }
                        }
                        Text(s.won ? trf("%d 回目で当てた", "Solved on taste %d", s.tries) : tr("答えはこれ。明日の皿で取り返そう", "Here's the answer. Get the next one tomorrow"))
                            .font(Theme.body(16, .bold))
                            .foregroundStyle(Theme.ink)
                        DishArt(dish: s.dish, steaming: false).frame(height: 120)
                        Text(s.dish.name).font(Theme.dishTitle(26)).foregroundStyle(Theme.ink)
                        Text(s.dish.region.name).font(Theme.body(13, .bold)).foregroundStyle(Theme.inkSoft)
                        answerList(s.dish)
                        Text(s.dish.blurb)
                            .font(Theme.body(15, .medium))
                            .foregroundStyle(Theme.ink)
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(RoundedRectangle(cornerRadius: Theme.radiusM).fill(Theme.cream))
                            .overlay(RoundedRectangle(cornerRadius: Theme.radiusM).stroke(Theme.grout, lineWidth: 1.5))
                        if s.isToday {
                            HStack(spacing: 8) {
                                Image(systemName: "flame.fill").foregroundStyle(Theme.terracotta)
                                Text(trf("続けた日 %d", "Streak %d", s.streak)).font(Theme.heading(18)).foregroundStyle(Theme.ink)
                            }
                            NextDishCountdown()
                        }
                        Text(s.share)
                            .font(.system(size: 15, design: .monospaced))
                            .foregroundStyle(Theme.ink)
                            .padding(10)
                            .frame(maxWidth: .infinity)
                            .background(RoundedRectangle(cornerRadius: Theme.radiusM).fill(Theme.wallDeep))
                        if !model.isPro {
                            Button {
                                model.switchSheet(to: .paywall)
                            } label: {
                                Text(trf("もっと皿を：過去の %d 皿とむずかしい皿 →", "More dishes: %d past + hard ones →", model.pastDays.count))
                                    .font(Theme.body(14, .heavy))
                                    .foregroundStyle(Theme.terracottaDeep)
                                    .frame(minHeight: 44)
                            }
                            .accessibilityIdentifier("result.pro")
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 12)
                }
                HStack(spacing: 10) {
                    ShareLink(item: s.share) {
                        Label(tr("結果を送る", "Share"), systemImage: "square.and.arrow.up").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(WoodButtonStyle(wood: model.shelfWood))
                    .frame(maxWidth: .infinity)
                    .accessibilityIdentifier("main.share")
                    Button {
                        model.activeSheet = nil
                    } label: {
                        Text(tr("台所へ", "Kitchen")).frame(maxWidth: .infinity)
                    }
                    .buttonStyle(BakedButtonStyle())
                    .frame(maxWidth: .infinity)
                    .accessibilityIdentifier("main.done")
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
            }
            .background(TileWall().equatable().ignoresSafeArea())
        }
    }

    private func answerList(_ dish: Dish) -> some View {
        VStack(spacing: 6) {
            ForEach(Array(dish.seasonings.enumerated()), id: \.offset) { i, s in
                HStack(spacing: 10) {
                    Text("\(i + 1)")
                        .font(Theme.heading(15))
                        .monospacedDigit()
                        .foregroundStyle(Theme.cream)
                        .frame(width: 26, height: 26)
                        .background(Circle().fill(Theme.terracotta))
                    JarView(seasoning: s).frame(width: 34, height: 38)
                    Text(s.name).font(Theme.body(16, .bold)).foregroundStyle(Theme.ink)
                    Spacer()
                    Text(s.family.name)
                        .font(Theme.body(12, .heavy))
                        .foregroundStyle(Color.luminance(s.family.tint) > 0.6 ? Theme.ink : .white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(Color(hex: s.family.tint)))
                }
            }
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: Theme.radiusM).fill(Theme.cream))
        .overlay(RoundedRectangle(cornerRadius: Theme.radiusM).stroke(Theme.grout, lineWidth: 1.5))
    }
}

// MARK: - 皿の一覧

struct ArchiveSheet: View {
    @Environment(AppModel.self) private var model
    @State private var region: Region?

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: tr("皿の一覧", "All dishes"))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    filter(nil, tr("すべて", "All"))
                    ForEach(Region.allCases, id: \.self) { r in filter(r, r.name) }
                }
                .padding(.horizontal, 18)
            }
            .padding(.bottom, 6)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    section(tr("むずかしい皿（7 つ・7 回まで）", "Hard dishes (7 seasonings, 7 tastes)"))
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 104), spacing: 10)], spacing: 10) {
                        ForEach(Kitchen.hardDishes.filter { region == nil || $0.region == region }) { dish in
                            card(dish, sub: model.practiceStatus(dish).map(statusText) ?? (dish.id == AppModel.trialHardID && !model.isPro ? tr("無料で試せる", "Free to try") : dish.region.name), locked: !model.canPlayHard(dish)) { model.startHard(dish) }
                        }
                    }
                    section(trf("過去の皿（%d）", "Past dishes (%d)", model.pastDays.count))
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 104), spacing: 10)], spacing: 10) {
                        ForEach(model.pastDays.filter { region == nil || DailyDish.dish(for: $0).region == region }, id: \.self) { day in
                            let dish = DailyDish.dish(for: day)
                            card(dish, sub: model.status(day: day).map(statusText) ?? dateText(day), locked: !model.canPlay(day: day)) { model.startPast(day) }
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 20)
            }
        }
        .background(TileWall().equatable().ignoresSafeArea())
    }

    private func filter(_ r: Region?, _ title: String) -> some View {
        Button {
            region = r
        } label: {
            Text(title)
                .font(Theme.body(13, .bold))
                .foregroundStyle(region == r ? Theme.cream : Theme.ink)
                .padding(.horizontal, 12)
                .frame(minHeight: 36)
                .background(Capsule().fill(region == r ? Theme.terracotta : Theme.cream))
                .overlay(Capsule().stroke(Theme.grout, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func section(_ t: String) -> some View {
        Text(t).font(Theme.body(15, .heavy)).foregroundStyle(Theme.ink)
    }

    private func card(_ dish: Dish, sub: String, locked: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 3) {
                DishArt(dish: dish, steaming: false).equatable().frame(height: 58)
                Text(dish.name).font(Theme.body(12, .heavy)).foregroundStyle(Theme.ink).lineLimit(1).minimumScaleFactor(0.6)
                HStack(spacing: 3) {
                    if locked { Image(systemName: "lock.fill").font(.system(size: 10, weight: .bold)) }
                    Text(sub).lineLimit(1).minimumScaleFactor(0.7)
                }
                .font(Theme.body(11.5, .bold))
                .foregroundStyle(Theme.inkSoft)
            }
            .padding(8)
            .frame(maxWidth: .infinity)
            .background(RoundedRectangle(cornerRadius: Theme.radiusM).fill(Theme.cream))
            .overlay(RoundedRectangle(cornerRadius: Theme.radiusM).stroke(Theme.grout, lineWidth: 1.5))
        }
        .buttonStyle(.plain)
    }

    private func statusText(_ s: RoundStatus) -> String {
        switch s {
        case .won: tr("当てた", "Solved")
        case .lost: tr("外れ", "Missed")
        case .playing: tr("途中", "In progress")
        }
    }

    private func dateText(_ day: String) -> String {
        guard let d = Days.date(day, calendar: model.calendar) else { return day }
        let f = DateFormatter()
        f.locale = Lang.locale
        f.setLocalizedDateFormatFromTemplate("MMMd")
        return f.string(from: d)
    }
}

// MARK: - 記録

struct StatsSheet: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let save = model.save
        VStack(spacing: 0) {
            SheetHeader(title: tr("記録", "Stats"))
            ScrollView {
                VStack(spacing: 16) {
                    HStack(spacing: 8) {
                        big("\(save.played)", tr("遊んだ", "Played"))
                        big("\(save.winRate)%", tr("当てた割合", "Win %"))
                        big("\(save.streak)", tr("続けた日", "Streak"))
                        big("\(save.bestStreak)", tr("最長", "Best"))
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text(tr("何回目で当てたか", "Tastes to solve")).font(Theme.body(15, .heavy)).foregroundStyle(Theme.ink)
                        let maxV = max(1, save.distribution.max() ?? 1)
                        ForEach(1...6, id: \.self) { n in
                            HStack(spacing: 8) {
                                Text("\(n)").font(Theme.heading(14)).monospacedDigit().foregroundStyle(Theme.ink).frame(width: 16)
                                GeometryReader { geo in
                                    let v = save.distribution[n]
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(v > 0 ? Theme.hit : Theme.grout)
                                        .frame(width: max(24, geo.size.width * CGFloat(v) / CGFloat(maxV)))
                                        .overlay(alignment: .trailing) {
                                            Text("\(v)").font(Theme.body(12, .heavy)).monospacedDigit().foregroundStyle(v > 0 ? .white : Theme.ink).padding(.trailing, 6)
                                        }
                                }
                                .frame(height: 22)
                            }
                        }
                    }
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: Theme.radiusM).fill(Theme.cream))
                    JarsFoundPanel(save: save)
                    familyStats(save)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 20)
            }
        }
        .background(TileWall().equatable().ignoresSafeArea())
    }

    private func big(_ v: String, _ l: String) -> some View {
        VStack(spacing: 2) {
            Text(v).font(Theme.heading(24)).monospacedDigit().foregroundStyle(Theme.ink).minimumScaleFactor(0.6).lineLimit(1)
            Text(l).font(Theme.body(12, .bold)).foregroundStyle(Theme.inkSoft).lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: Theme.radiusM).fill(Theme.cream))
    }

    /// 系統の得意・苦手（Pro）
    private func familyStats(_ save: SaveData) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(tr("系統の得意・苦手", "Strong & weak families")).font(Theme.body(15, .heavy)).foregroundStyle(Theme.ink)
                Spacer()
                if !model.isPro { Label("Pro", systemImage: "lock.fill").font(Theme.body(12, .heavy)).foregroundStyle(Theme.terracottaDeep) }
            }
            Text(tr("3 回目までの味見で見つけた割合", "Found within your first 3 tastes"))
                .font(Theme.body(12.5, .semibold)).foregroundStyle(Theme.inkSoft)
            ForEach(Family.allCases, id: \.self) { f in
                let score = save.families[f.rawValue] ?? FamilyScore()
                HStack(spacing: 8) {
                    Circle().fill(Color(hex: f.tint)).frame(width: 10, height: 10)
                    Text(f.name).font(Theme.body(13, .bold)).foregroundStyle(Theme.ink).frame(width: 84, alignment: .leading)
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Theme.grout.opacity(0.6))
                            Capsule().fill(Color(hex: f.tint)).frame(width: geo.size.width * (model.isPro ? score.rate : 0))
                        }
                    }
                    .frame(height: 10)
                    Text(model.isPro ? "\(Int((score.rate * 100).rounded()))%" : "–")
                        .font(Theme.body(12.5, .heavy)).monospacedDigit().foregroundStyle(Theme.ink).frame(width: 40, alignment: .trailing)
                }
            }
            if !model.isPro {
                Button {
                    model.switchSheet(to: .paywall)
                } label: {
                    Text(tr("Pro で系統ごとの得意・苦手を見る", "See your family stats with Pro"))
                        .font(Theme.body(14, .heavy)).foregroundStyle(Theme.terracottaDeep).frame(minHeight: 44)
                }
            }
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: Theme.radiusM).fill(Theme.cream))
    }
}

// MARK: - 設定

struct SettingsSheet: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(spacing: 0) {
            SheetHeader(title: tr("設定", "Settings"))
            ScrollView {
                VStack(spacing: 12) {
                    group {
                        Toggle(tr("音", "Sound"), isOn: $model.soundOn)
                        Toggle(tr("振動", "Haptics"), isOn: $model.hapticsOn)
                    }
                    group {
                        HStack {
                            Text(tr("棚の木", "Shelf wood"))
                            Spacer()
                            if !model.isPro { Label("Pro", systemImage: "lock.fill").font(Theme.body(12, .heavy)).foregroundStyle(Theme.terracottaDeep) }
                        }
                        HStack(spacing: 8) {
                            ForEach(ShelfWood.allCases) { w in
                                Button {
                                    if model.isPro { model.wood = w } else { model.switchSheet(to: .paywall) }
                                } label: {
                                    VStack(spacing: 4) {
                                        RoundedRectangle(cornerRadius: 6).fill(Theme.wood(w).front)
                                            .overlay(alignment: .top) { RoundedRectangle(cornerRadius: 6).fill(Theme.wood(w).top).frame(height: 8) }
                                            .frame(height: 30)
                                            .overlay(RoundedRectangle(cornerRadius: 6).stroke(model.shelfWood == w ? Theme.terracotta : .clear, lineWidth: 3))
                                        Text(w.name).font(Theme.body(12.5, .bold))
                                    }
                                }
                                .buttonStyle(.plain)
                                .frame(maxWidth: .infinity)
                            }
                        }
                    }
                    group {
                        Button {
                            model.switchSheet(to: .paywall)
                        } label: {
                            row(model.isPro ? tr("Pro を使っています", "You have Pro") : tr("Pro を見る", "See Pro"), icon: "star.fill")
                        }
                        .accessibilityIdentifier("main.seePro")
                        Button {
                            Task { await model.purchases.restore() }
                        } label: {
                            row(tr("購入を復元", "Restore purchase"), icon: "arrow.clockwise")
                        }
                        Button {
                            model.switchSheet(to: .howto)
                        } label: {
                            row(tr("遊び方", "How to play"), icon: "questionmark.circle.fill")
                        }
                        .accessibilityIdentifier("main.howto")
                    }
                    Text(tr("記録はこの端末の中だけに保存します。アカウント・広告・解析はありません。", "Your records stay on this device. No account, ads or analytics."))
                        .font(Theme.body(12.5, .semibold))
                        .foregroundStyle(Theme.inkSoft)
                        .multilineTextAlignment(.center)
                        .padding(.top, 6)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 20)
                .tint(Theme.terracotta)
            }
        }
        .background(TileWall().equatable().ignoresSafeArea())
    }

    private func group<C: View>(@ViewBuilder _ c: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 12) { c() }
            .font(Theme.body(16, .bold))
            .foregroundStyle(Theme.ink)
            .padding(14)
            .background(RoundedRectangle(cornerRadius: Theme.radiusM).fill(Theme.cream))
            .overlay(RoundedRectangle(cornerRadius: Theme.radiusM).stroke(Theme.grout, lineWidth: 1.5))
    }

    private func row(_ t: String, icon: String) -> some View {
        HStack {
            Image(systemName: icon).foregroundStyle(Theme.terracotta).frame(width: 24)
            Text(t).foregroundStyle(Theme.ink)
            Spacer()
            Image(systemName: "chevron.right").foregroundStyle(Theme.inkSoft)
        }
        .frame(minHeight: 36)
        .contentShape(Rectangle())
    }
}

// MARK: - Pro

struct PaywallSheet: View {
    @Environment(AppModel.self) private var model
    @State private var busy = false
    @State private var message: String?

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: tr("かくし味 Pro", "Secret Spice Pro"))
            ScrollView {
                VStack(spacing: 14) {
                    HStack(spacing: -18) {
                        ForEach(["hotpot", "tomkha", "vindaloo"], id: \.self) { id in
                            if let d = Kitchen.dish(id) {
                                DishArt(dish: d, steaming: false).equatable().frame(width: 120, height: 88)
                            }
                        }
                    }
                    Text(tr("毎日の 1 皿のあとも、台所は続く", "The kitchen stays open after today's dish"))
                        .font(Theme.dishTitle(21))
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                    VStack(alignment: .leading, spacing: 12) {
                        feature("calendar", trf("過去の皿すべて（いま %d 皿、毎日 1 皿ずつ増える）", "Every past dish (%d now, one more each day)", model.pastDays.count))
                        feature("globe.asia.australia.fill", tr("地方ごとの特集：13 の地方で絞って続けて遊ぶ", "Regional runs: filter by 13 regions and play on"))
                        feature("flame.fill", trf("むずかしい皿 %d：調味料 7 つを 7 回で", "%d hard dishes: 7 seasonings in 7 tastes", Kitchen.hardDishes.count))
                        feature("chart.bar.xaxis", tr("系統の得意・苦手（塩・甘・酸・辛・香味・スパイス・うま味）", "Your strong & weak flavor families"))
                        feature("paintbrush.fill", tr("棚の木を 3 種類から", "3 shelf woods"))
                    }
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: Theme.radiusM).fill(Theme.cream))
                    .overlay(RoundedRectangle(cornerRadius: Theme.radiusM).stroke(Theme.grout, lineWidth: 1.5))
                    Text(tr("今日の一皿・きのうまでの 7 皿・記録・共有は、ずっと無料。むずかしい皿の「麻辣火鍋」は買う前に試せる。買い切りで、続けて払うものはありません。", "Today's dish, the last 7 dishes, stats and sharing stay free. Try the hard dish Mala Hot Pot before you buy. One-time purchase, no subscription."))
                        .font(Theme.body(13, .semibold))
                        .foregroundStyle(Theme.inkSoft)
                        .multilineTextAlignment(.center)
                    if let message {
                        Text(message).font(Theme.body(14, .bold)).foregroundStyle(Theme.ink).multilineTextAlignment(.center)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 12)
            }
            VStack(spacing: 6) {
                if model.isPro {
                    Text(tr("Pro を使っています。ありがとう！", "You have Pro. Thank you!"))
                        .font(Theme.body(16, .heavy)).foregroundStyle(Theme.hit)
                        .frame(minHeight: 50)
                } else if let product = model.purchases.products.first {
                    Button {
                        Task { await buy(product) }
                    } label: {
                        Text(trf("%@ で Pro にする（買い切り）", "Get Pro for %@ (one-time)", product.displayPrice))
                    }
                    .buttonStyle(BakedButtonStyle())
                    .disabled(busy)
                    .accessibilityIdentifier("main.buy")
                } else {
                    Text(model.purchases.loadState == .loading ? tr("読みこみ中…", "Loading…") : tr("いまは購入できません。通信を確かめて、あとでもう一度", "Purchases aren't available right now. Check your connection and try later"))
                        .font(Theme.body(14, .bold)).foregroundStyle(Theme.ink).multilineTextAlignment(.center)
                        .frame(minHeight: 50)
                }
                Button {
                    Task {
                        await model.purchases.restore()
                        message = model.isPro ? tr("購入を復元しました", "Purchase restored") : tr("復元できる購入はありませんでした", "No purchase to restore")
                    }
                } label: {
                    Text(tr("購入を復元", "Restore purchase")).font(Theme.body(14, .bold)).foregroundStyle(Theme.terracottaDeep).frame(minHeight: 40)
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
        }
        .background(TileWall().equatable().ignoresSafeArea())
    }

    private func feature(_ icon: String, _ t: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon).foregroundStyle(Theme.terracotta).frame(width: 24)
            Text(t).font(Theme.body(15, .semibold)).foregroundStyle(Theme.ink).fixedSize(horizontal: false, vertical: true)
        }
    }

    private func buy(_ product: Product) async {
        busy = true
        defer { busy = false }
        switch await model.purchases.purchase(product) {
        case .purchased:
            message = tr("Pro になりました。過去の皿とむずかしい皿をどうぞ", "You're Pro. Enjoy every dish")
            model.winTick += 1
        case .pending: message = tr("承認を待っています", "Waiting for approval")
        case .cancelled: message = nil
        case .failed: message = tr("購入できませんでした。もう一度お試しください", "Purchase failed. Please try again")
        }
    }
}

// MARK: - 遊び方

struct HowToSheet: View {
    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: tr("遊び方", "How to play"))
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    item("1", tr("毎日 0 時に新しい一皿。世界の 78 皿が日替わりで出る（全員同じ皿）。", "A new dish every midnight, from 78 world dishes (the same for everyone)."))
                    item("2", tr("棚の瓶をタップして小皿に並べる。左から、量の多い順。", "Tap jars to put them on the little dishes — left is the most used."))
                    item("3", tr("「味見する」で判定。緑＝入っていて順も合う、黄＝入っているが順が違う、灰＝入っていない。", "Taste to check. Green = in, right spot. Yellow = in, wrong spot. Gray = not in."))
                    item("4", tr("灰でもふちが光れば、その位置の答えは同じ系統。棚の板には「この段から いくつ」。", "A glowing rim means the answer there is the same family. Each shelf shows how many come from it."))
                    item("5", tr("4 回外すと、いちばん多い調味料を教える。6 回のうちに当てよう。", "Miss 4 times and you learn the most used one. Solve it within 6."))
                    item("6", tr("結果は答えの見えない格子で送れる。きのうまでの 7 皿は無料で練習できる。", "Share a spoiler-free grid. The last 7 dishes are free to practice."))
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 20)
            }
        }
        .background(TileWall().equatable().ignoresSafeArea())
    }

    private func item(_ n: String, _ t: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(n).font(Theme.heading(15)).foregroundStyle(Theme.cream)
                .frame(width: 28, height: 28).background(Circle().fill(Theme.terracotta))
            Text(t).font(Theme.body(15, .semibold)).foregroundStyle(Theme.ink).fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Theme.radiusM).fill(Theme.cream))
    }
}

/// 見つけた瓶（49 のうち、答えで見つけたもの）
struct JarsFoundPanel: View {
    let save: SaveData
    var jarHeight: CGFloat = 44

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(trf("見つけた瓶 %d / %d", "Jars found %d / %d", save.jarsFound, Kitchen.seasonings.count))
                .font(Theme.body(15, .heavy)).foregroundStyle(Theme.ink)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 6) {
                ForEach(Kitchen.seasonings) { s in
                    JarView(seasoning: s, state: save.found[s.id] != nil ? .hit : .miss, badge: save.found[s.id] != nil)
                        .frame(height: jarHeight)
                }
            }
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: Theme.radiusM).fill(Theme.cream))
    }
}
