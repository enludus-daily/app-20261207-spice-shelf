import SwiftUI

/// 台所（ホーム）：今日の一皿・続けた日・きのうまでの皿。「味見する」は下に固定
struct HomeView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            if sizeClass == .regular {
                HStack(alignment: .top, spacing: 24) {
                    VStack(spacing: 14) {
                        header
                        TodayCard(artHeight: 280)
                    }
                    .frame(maxWidth: 420)
                    VStack(spacing: 14) {
                        StatsRow()
                        PastStrip()
                        ProTeaser()
                        JarsFoundPanel(save: model.save, jarHeight: 52)
                    }
                    .frame(maxWidth: 420)
                }
                .padding(24)
                .frame(maxWidth: .infinity)
            } else {
                VStack(spacing: 14) {
                    header
                    TodayCard()
                    StatsRow()
                    PastStrip()
                    ProTeaser()
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 16)
            }
        }
        .overlay(alignment: .bottom) { BannerView().padding(.bottom, 10) }
        .safeAreaInset(edge: .bottom, spacing: 0) { HomeBar() }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 0) {
                Text(tr("かくし味", "Secret Spice"))
                    .font(Theme.dishTitle(30))
                    .foregroundStyle(Theme.ink)
                Text(tr("毎日 1 皿、調味料を当てる台所", "One dish a day. Name its seasonings."))
                    .font(Theme.body(13, .semibold))
                    .foregroundStyle(Theme.inkSoft)
            }
            Spacer()
        }
    }
}

/// 今日の一皿（湯気の立つ絵と、状態）
struct TodayCard: View {
    @Environment(AppModel.self) private var model
    var artHeight: CGFloat = 150

    var body: some View {
        let dish = model.todayDish
        let rec = model.todayRecord
        VStack(spacing: 6) {
            HStack {
                Text(tr("今日の一皿", "Today's dish"))
                    .font(Theme.body(13, .heavy))
                    .foregroundStyle(Theme.cream)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Theme.terracotta))
                Spacer()
                Text(dish.region.name)
                    .font(Theme.body(13, .bold))
                    .foregroundStyle(Theme.inkSoft)
            }
            DishArt(dish: dish, steaming: !model.still && model.activeSheet == nil && !model.reduceMotion)
                .frame(height: artHeight)
            Text(dish.name)
                .font(Theme.dishTitle(28))
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            statusLine(rec, dish: dish)
        }
        .padding(14)
        .background(Counter())
    }

    @ViewBuilder
    private func statusLine(_ rec: PlayRecord?, dish: Dish) -> some View {
        if let rec, rec.status != .playing {
            let round = Round(dish: dish, guesses: rec.guesses)
            VStack(spacing: 4) {
                HStack(spacing: 4) {
                    ForEach(0..<3, id: \.self) { i in
                        Image(systemName: i < (rec.status == .won ? Judge.stars(tries: round.tries, hard: false) : 0) ? "star.fill" : "star")
                            .foregroundStyle(Theme.near)
                    }
                    Text(rec.status == .won ? trf("%d 回で当てた", "Solved in %d", round.tries) : tr("今日は外れ。答えは結果で", "Missed today. See the answer"))
                        .font(Theme.body(14, .bold))
                        .foregroundStyle(Theme.ink)
                }
                NextDishCountdown()
            }
        } else if let rec, !rec.guesses.isEmpty {
            Text(trf("味見 %d / 6 回。続きから", "Tasted %d of 6. Pick up where you left off", rec.guesses.count))
                .font(Theme.body(14, .bold))
                .foregroundStyle(Theme.ink)
        } else {
            Text(trf("使った調味料 %d つを、量の多い順に当てる。6 回まで", "Name its %d seasonings, most used first. 6 tastes", dish.size))
                .font(Theme.body(14, .semibold))
                .foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.center)
        }
    }
}

/// 木の調理台（カードの台）
struct Counter: View {
    @Environment(AppModel.self) private var model
    var body: some View {
        let w = Theme.wood(model.shelfWood)
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: Theme.radiusL, style: .continuous).fill(Theme.cream)
            RoundedRectangle(cornerRadius: Theme.radiusL, style: .continuous).stroke(Theme.grout, lineWidth: 1.5)
            UnevenRoundedRectangle(bottomLeadingRadius: Theme.radiusL, bottomTrailingRadius: Theme.radiusL, style: .continuous)
                .fill(w.top)
                .frame(height: 10)
        }
        .allowsHitTesting(false)
    }
}

/// 次の皿まで（毎日 0 時）
struct NextDishCountdown: View {
    @Environment(AppModel.self) private var model
    var body: some View {
        if model.still {
            text(Date(timeIntervalSince1970: 0), now: Date(timeIntervalSince1970: 0).addingTimeInterval(-4 * 3600 - 12 * 60))
        } else {
            TimelineView(.periodic(from: .now, by: 1)) { ctx in
                text(Calendar.current.startOfDay(for: ctx.date).addingTimeInterval(86_400), now: ctx.date)
            }
        }
    }

    private func text(_ next: Date, now: Date) -> some View {
        let s = max(0, Int(next.timeIntervalSince(now)))
        return Text(trf("次の皿まで %d:%02d:%02d", "Next dish in %d:%02d:%02d", s / 3600, (s / 60) % 60, s % 60))
            .font(Theme.body(13, .bold))
            .monospacedDigit()
            .foregroundStyle(Theme.inkSoft)
    }
}

/// 続けた日・当てた皿・見つけた瓶
struct StatsRow: View {
    @Environment(AppModel.self) private var model
    var body: some View {
        HStack(spacing: 8) {
            chip(value: "\(model.save.streak)", label: tr("続けた日", "Streak"), icon: "flame.fill", tint: Theme.terracotta)
            chip(value: "\(model.save.wins)", label: tr("当てた皿", "Solved"), icon: "fork.knife", tint: Theme.hit)
            chip(value: "\(model.save.jarsFound)/\(Kitchen.seasonings.count)", label: tr("見つけた瓶", "Jars found"), icon: "takeoutbag.and.cup.and.straw.fill", tint: Theme.near)
        }
    }

    private func chip(value: String, label: String, icon: String, tint: Color) -> some View {
        VStack(spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: icon).foregroundStyle(tint)
                Text(value).font(Theme.heading(20)).monospacedDigit().foregroundStyle(Theme.ink)
            }
            Text(label).font(Theme.body(12, .bold)).foregroundStyle(Theme.inkSoft)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: Theme.radiusM, style: .continuous).fill(Theme.cream))
        .overlay(RoundedRectangle(cornerRadius: Theme.radiusM, style: .continuous).stroke(Theme.grout, lineWidth: 1.5))
        .accessibilityElement(children: .combine)
    }
}

/// きのうまでの 7 皿（無料で練習できる）
struct PastStrip: View {
    @Environment(AppModel.self) private var model
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(tr("きのうまでの 7 皿（練習）", "The last 7 dishes (practice)"))
                .font(Theme.body(15, .heavy))
                .foregroundStyle(Theme.ink)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(Array(DailyDish.pastKeys(before: model.today, limit: AppModel.freePastDays).enumerated()), id: \.element) { i, day in
                        PastCard(day: day)
                            .accessibilityIdentifier("past.\(i)")
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }
}

struct PastCard: View {
    @Environment(AppModel.self) private var model
    let day: String

    var body: some View {
        let dish = DailyDish.dish(for: day)
        let status = model.status(day: day)
        Button {
            model.startPast(day)
        } label: {
            VStack(spacing: 3) {
                DishArt(dish: dish, steaming: false).equatable()
                    .frame(width: 92, height: 62)
                Text(dish.name)
                    .font(Theme.body(12, .heavy))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(status == .won ? tr("当てた", "Solved") : status == .lost ? tr("外れ", "Missed") : status == .playing ? tr("途中", "In progress") : shortDate)
                    .font(Theme.body(11.5, .bold))
                    .foregroundStyle(status == .won ? Theme.hit : Theme.inkSoft)
            }
            .frame(width: 104)
            .padding(.vertical, 8)
            .background(RoundedRectangle(cornerRadius: Theme.radiusM, style: .continuous).fill(Theme.cream))
            .overlay(RoundedRectangle(cornerRadius: Theme.radiusM, style: .continuous).stroke(Theme.grout, lineWidth: 1.5))
        }
        .buttonStyle(.plain)
    }

    private var shortDate: String {
        guard let d = Days.date(day, calendar: model.calendar) else { return day }
        let f = DateFormatter()
        f.locale = Lang.locale
        f.setLocalizedDateFormatFromTemplate("MMMd")
        return f.string(from: d)
    }
}

/// Pro の案内（今日の皿を終えたあとだけ）
struct ProTeaser: View {
    @Environment(AppModel.self) private var model
    var body: some View {
        if !model.isPro, model.todayRecord?.status ?? .playing != .playing {
            Button {
                model.activeSheet = .paywall
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "lock.open.fill")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Theme.cream)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(Theme.terracotta))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(tr("もっと皿を：かくし味 Pro", "More dishes: Secret Spice Pro"))
                            .font(Theme.body(15, .heavy))
                            .foregroundStyle(Theme.ink)
                        Text(trf("過去の %d 皿・むずかしい皿 %d・系統の得意と苦手", "%d past dishes, %d hard dishes, flavor-family stats", model.pastDays.count, Kitchen.hardDishes.count))
                            .font(Theme.body(12.5, .semibold))
                            .foregroundStyle(Theme.inkSoft)
                            .multilineTextAlignment(.leading)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").foregroundStyle(Theme.inkSoft)
                }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: Theme.radiusM, style: .continuous).fill(Theme.cream))
                .overlay(RoundedRectangle(cornerRadius: Theme.radiusM, style: .continuous).stroke(Theme.terracotta.opacity(0.5), lineWidth: 1.5))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("pro.teaser")
        }
    }
}

/// ホームの下に固定する「味見する」
struct HomeBar: View {
    @Environment(AppModel.self) private var model
    var body: some View {
        let rec = model.todayRecord
        HStack(spacing: 6) {
            chip("square.grid.2x2.fill", tr("皿の一覧", "All dishes"), id: "main.archive") { model.activeSheet = .archive }
            chip("chart.bar.fill", tr("記録", "Stats"), id: "main.stats") { model.activeSheet = .stats }
            chip("gearshape.fill", tr("設定", "Settings"), id: "main.settings") { model.activeSheet = .settings }
            Button {
                model.startToday()
            } label: {
                Label(rec?.status ?? .playing != .playing ? tr("今日の皿をふり返る", "Review today's dish") : (rec?.guesses.isEmpty ?? true ? tr("味見をはじめる", "Start tasting") : tr("続きから味見する", "Keep tasting")),
                      systemImage: "fork.knife")
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .buttonStyle(BakedButtonStyle())
            .frame(maxWidth: .infinity)
            .mainID("main.today")
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 6)
        .background(Theme.wallDeep.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Theme.grout).frame(height: 1) }
    }

    private func chip(_ icon: String, _ label: String, id: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon).font(.system(size: 16, weight: .bold))
        }
        .buttonStyle(ChipButtonStyle())
        .accessibilityLabel(label)
        .mainID(id)
    }
}
