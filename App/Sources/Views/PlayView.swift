import SwiftUI

/// 味見の画面：上に料理と味見の行、下に調味料の棚。主なボタン（消す・味見する）は下に固定
struct PlayView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        if let round = model.round {
            GeometryReader { geo in
                if sizeClass == .regular {
                    wide(round, size: geo.size)
                } else {
                    compact(round, size: geo.size)
                }
            }
            .overlay(alignment: .bottom) { BannerView().padding(.bottom, 10) }
            .safeAreaInset(edge: .bottom, spacing: 0) { BottomBar(round: round) }
            .safeAreaInset(edge: .top, spacing: 0) { TopBar(round: round, withDish: sizeClass != .regular) }
        }
    }

    /// 縦長（普通の iPhone・Duo の外側）。料理は上の帯に入れ、残りを味見の行と棚で分ける
    private func compact(_ round: Round, size: CGSize) -> some View {
        let rows = CGFloat(round.dish.maxTries)
        // 低い画面（Duo の外側など）では味見の行を詰め、棚が全部見えるようにする
        let rowH: CGFloat = size.height < 560 ? 24 : (size.height < 640 ? 28 : 32)
        let fixed = rows * rowH + 14
        // 棚の 1 段＝瓶＋板 13＋すき間 3。普通の iPhone では 44pt 以上
        let jar = min(60, max(size.height < 640 ? 32 : 44, (size.height - fixed - 7 * 16 - 10) / 7))
        let fits = fixed + 7 * (jar + 16) + 10 <= size.height + 1
        let content = VStack(spacing: 8) {
            GuessGrid(round: round, rowHeight: rowH - 4)
                .padding(.horizontal, 2)
            ShelfView(round: round, jarHeight: jar)
        }
        .padding(.horizontal, 12)
        .padding(.top, 6)
        return Group {
            if fits {
                content.frame(maxHeight: .infinity, alignment: .top)
            } else {
                ScrollView(.vertical, showsIndicators: false) { content }
            }
        }
    }

    /// 広い画面（Duo の内側）：左に料理と味見の行、右に調味料の棚
    private func wide(_ round: Round, size: CGSize) -> some View {
        // 高さいっぱいに：左は料理と味見の行、右は棚
        let rowH = min(60, max(40, (size.height - 230) / CGFloat(round.dish.maxTries) - 6))
        let jar = min(96, max(44, (size.height - 7 * 16 - 24) / 7))
        return HStack(alignment: .top, spacing: 22) {
            VStack(spacing: 14) {
                DishStrip(round: round, height: 150)
                GuessGrid(round: round, rowHeight: rowH)
            }
            .frame(maxWidth: 400)
            ShelfView(round: round, jarHeight: jar)
                .frame(maxWidth: 480)
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .frame(maxWidth: .infinity)
    }
}

struct TopBar: View {
    @Environment(AppModel.self) private var model
    let round: Round
    var withDish = true

    var body: some View {
        HStack(spacing: 8) {
            Button {
                model.quit()
            } label: {
                Image(systemName: "chevron.left").font(.system(size: 16, weight: .bold))
            }
            .buttonStyle(ChipButtonStyle())
            .accessibilityLabel(tr("台所へ戻る", "Back to the kitchen"))
            .mainID("main.quit")
            if withDish {
                DishArt(dish: round.dish, steaming: !model.still && model.activeSheet == nil && !model.reduceMotion)
                    .frame(width: 74, height: 58)
                VStack(alignment: .leading, spacing: 1) {
                    Text(kindLabel)
                        .font(Theme.body(11.5, .bold))
                        .foregroundStyle(Theme.inkSoft)
                        .lineLimit(1)
                    Text(round.dish.name)
                        .font(Theme.dishTitle(20))
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.55)
                    subline
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                Spacer(minLength: 0)
                VStack(spacing: 0) {
                    Text(kindLabel)
                        .font(Theme.body(12, .bold))
                        .foregroundStyle(Theme.inkSoft)
                    Text(round.dish.region.name)
                        .font(Theme.heading(15))
                        .foregroundStyle(Theme.ink)
                }
                Spacer(minLength: 0)
            }
            TriesBadge(left: round.triesLeft, total: round.dish.maxTries, status: round.status)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
        .background(Theme.wall.opacity(0.97))
        .overlay(alignment: .bottom) { Rectangle().fill(Theme.grout).frame(height: 1) }
    }

    @ViewBuilder
    private var subline: some View {
        if round.firstRevealed, let s = Kitchen.seasoning(round.dish.answer[0]), round.status == .playing {
            Label(trf("いちばん多いのは %@", "Most used: %@", s.name), systemImage: "lightbulb.fill")
                .font(Theme.body(11.5, .bold))
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, 6)
                .background(Capsule().fill(Theme.near.opacity(0.4)))
        } else {
            Text(trf("%@ ・ %d つを量の多い順に", "%@ · %d, most used first", round.dish.region.name, round.dish.size))
                .font(Theme.body(11.5, .semibold))
                .foregroundStyle(Theme.inkSoft)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }

    private var kindLabel: String {
        if let day = model.roundDay {
            return day == model.today ? tr("今日の一皿", "Today's dish") : trf("%@ の一皿", "Dish of %@", dateLabel(day))
        }
        return round.dish.hard ? tr("むずかしい皿", "Hard dish") : tr("練習の皿", "Practice dish")
    }

    private func dateLabel(_ key: String) -> String {
        guard let d = Days.date(key, calendar: model.calendar) else { return key }
        let f = DateFormatter()
        f.locale = Lang.locale
        f.setLocalizedDateFormatFromTemplate("MMMd")
        return f.string(from: d)
    }
}

/// 残りの味見：小さなスプーンを並べる
struct TriesBadge: View {
    let left: Int
    let total: Int
    let status: RoundStatus

    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<total, id: \.self) { i in
                Capsule()
                    .fill(i < left ? Theme.terracotta : Theme.grout)
                    .frame(width: 5, height: 16)
            }
        }
        .padding(.horizontal, 8)
        .frame(minWidth: 44, minHeight: 36)
        .background(Capsule().fill(Theme.cream))
        .overlay(Capsule().stroke(Theme.grout, lineWidth: 1.5))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(trf("残り %d 回", "%d tastes left", left))
    }
}

/// 料理の絵と名前（湯気が立つ）
struct DishStrip: View {
    @Environment(AppModel.self) private var model
    let round: Round
    let height: CGFloat

    var body: some View {
        let wide = height > 120
        let layout = wide ? AnyLayout(VStackLayout(spacing: 6)) : AnyLayout(HStackLayout(spacing: 10))
        layout {
            DishArt(dish: round.dish, steaming: !model.still && model.activeSheet == nil && !model.reduceMotion)
                .frame(width: wide ? 200 : height * 1.35, height: wide ? 120 : height)
            VStack(alignment: wide ? .center : .leading, spacing: 2) {
                Text(round.dish.name)
                    .font(Theme.dishTitle(wide ? 26 : (height < 70 ? 19 : 22)))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(trf("%@ ・ 調味料 %d つを量の多い順に", "%@ · %d seasonings, most first", round.dish.region.name, round.dish.size))
                    .font(Theme.body(12.5, .semibold))
                    .foregroundStyle(Theme.inkSoft)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                if round.firstRevealed, let s = Kitchen.seasoning(round.dish.answer[0]), round.status == .playing {
                    Label(trf("いちばん多いのは %@", "Most used: %@", s.name), systemImage: "lightbulb.fill")
                        .font(Theme.body(12.5, .bold))
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(Theme.near.opacity(0.35)))
                }
            }
            .frame(maxWidth: .infinity, alignment: wide ? .center : .leading)
        }
        .frame(height: wide ? nil : height)
    }
}

/// 味見の行（6 行。むずかしい皿は 7 行）
struct GuessGrid: View {
    @Environment(AppModel.self) private var model
    let round: Round
    let rowHeight: CGFloat

    var body: some View {
        VStack(spacing: 4) {
            ForEach(0..<round.dish.maxTries, id: \.self) { row in
                HStack(spacing: round.dish.size > 5 ? 4 : 6) {
                    ForEach(0..<round.dish.size, id: \.self) { col in
                        cell(row: row, col: col)
                            .frame(maxWidth: .infinity)
                            .frame(height: rowHeight)
                    }
                }
            }
        }
        .modifier(Shake(tick: model.shakeTick, row: round.tries))
    }

    @ViewBuilder
    private func cell(row: Int, col: Int) -> some View {
        if row < round.guesses.count {
            let tile = round.guesses[row][col]
            let shown = model.revealRow != row || col < model.revealed
            SaucerView(seasoning: Kitchen.seasoning(tile.seasoning), tile: tile, revealed: shown, compact: round.dish.size > 5)
                .scaleEffect(shown ? 1 : 0.9)
                .animation(model.still ? nil : .spring(response: 0.28, dampingFraction: 0.5), value: shown)
                .accessibilityLabel(label(tile))
        } else if row == round.guesses.count && round.status == .playing {
            let id = round.slots[col]
            Button {
                model.tapSlot(col)
            } label: {
                SaucerView(seasoning: id.flatMap(Kitchen.seasoning), tile: nil, revealed: true, locked: round.isLocked(col), compact: round.dish.size > 5)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(id.flatMap(Kitchen.seasoning)?.name ?? trf("%d 番目の小皿（空き）", "Dish %d (empty)", col + 1))
            .transition(.scale)
        } else {
            RoundedRectangle(cornerRadius: Theme.radiusS, style: .continuous)
                .fill(Theme.empty.opacity(0.45))
                .overlay(RoundedRectangle(cornerRadius: Theme.radiusS, style: .continuous).stroke(Theme.grout, lineWidth: 1))
        }
    }

    private func label(_ t: Tile) -> String {
        let name = Kitchen.seasoning(t.seasoning)?.name ?? ""
        switch t.mark {
        case .hit: return trf("%@：入っていて順も合う", "%@: in, right order", name)
        case .near: return trf("%@：入っているが順が違う", "%@: in, wrong order", name)
        case .miss: return t.sameFamily ? trf("%@：入っていない。この位置は同じ系統", "%@: not in; same family here", name) : trf("%@：入っていない", "%@: not in", name)
        }
    }
}

/// 並びきっていないのに味見したら、その行を左右に揺らす
struct Shake: ViewModifier {
    let tick: Int
    let row: Int
    @State private var offset: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .offset(x: offset)
            .onChange(of: tick) { _, _ in
                withAnimation(.linear(duration: 0.05)) { offset = 8 }
                withAnimation(.linear(duration: 0.05).delay(0.05)) { offset = -7 }
                withAnimation(.linear(duration: 0.05).delay(0.1)) { offset = 5 }
                withAnimation(.spring(response: 0.2, dampingFraction: 0.4).delay(0.15)) { offset = 0 }
            }
    }
}

/// 調味料の棚：7 段（系統）× 7 つ。段の板に「この段から いくつ」
struct ShelfView: View {
    @Environment(AppModel.self) private var model
    let round: Round
    let jarHeight: CGFloat

    var body: some View {
        let states = round.jarStates
        let glowing = round.glowingFamilies
        let counts = round.dish.familyCounts
        let wood = Theme.wood(model.shelfWood)
        VStack(spacing: 3) {
            ForEach(Family.allCases, id: \.self) { family in
                VStack(spacing: 0) {
                    HStack(spacing: 5) {
                        ForEach(Kitchen.shelf(family)) { s in
                            Button {
                                model.tapJar(s.id)
                            } label: {
                                JarView(seasoning: s, state: states[s.id] ?? .unknown, selected: round.contains(s.id))
                                    .equatable()
                                    .frame(maxWidth: .infinity)
                                    .frame(height: jarHeight)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("jar.\(s.id)")
                            .accessibilityLabel(s.name)
                            .accessibilityValue(jarValue(states[s.id] ?? .unknown, selected: round.contains(s.id)))
                            .animation(model.still ? nil : .spring(response: 0.26, dampingFraction: 0.55), value: round.contains(s.id))
                        }
                    }
                    .padding(.horizontal, 6)
                    .background(alignment: .bottom) {
                        // 光る段：棚の奥が系統の色であたたかく灯る
                        if glowing.contains(family) {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color(hex: family.tint).opacity(0.28))
                                .frame(height: jarHeight * 0.9)
                                .allowsHitTesting(false)
                        }
                    }
                    plank(family, count: counts[family] ?? 0, left: round.remaining(in: family), wood: wood, glowing: glowing.contains(family))
                }
            }
        }
        .padding(.vertical, 5)
        .background(RoundedRectangle(cornerRadius: Theme.radiusS).fill(wood.shadow.opacity(0.18)).allowsHitTesting(false))
    }

    private func plank(_ family: Family, count: Int, left: Int, wood: (top: Color, front: Color, shadow: Color, label: Color), glowing: Bool) -> some View {
        HStack(spacing: 6) {
            Circle().fill(Color(hex: family.tint)).frame(width: 8, height: 8)
            Text(family.name)
                .font(Theme.body(10.5, .heavy))
            Spacer(minLength: 4)
            Text(count == 0 ? tr("この段は 0", "none here") : (left == 0 ? tr("ぜんぶ見つけた", "all found") : trf("この段から %d つ（あと %d）", "%d from this shelf (%d left)", count, left)))
                .font(Theme.body(10.5, .heavy))
                .monospacedDigit()
        }
        .foregroundStyle(wood.label)
        .padding(.horizontal, 10)
        .frame(height: 13)
        .background(
            ZStack(alignment: .top) {
                Rectangle().fill(wood.front)
                Rectangle().fill(wood.top).frame(height: 3)
            }
        )
        .overlay(alignment: .bottom) { Rectangle().fill(wood.shadow).frame(height: 1.5) }
        .shadow(color: glowing ? Color(hex: family.tint).opacity(0.9) : .clear, radius: glowing ? 5 : 0)
        .accessibilityElement(children: .combine)
    }

    private func jarValue(_ s: JarState, selected: Bool) -> String {
        var parts: [String] = []
        if selected { parts.append(tr("小皿に置いた", "on a dish")) }
        switch s {
        case .hit: parts.append(tr("入っていて順も合う", "in, right order"))
        case .near: parts.append(tr("入っている", "in the dish"))
        case .miss: parts.append(tr("入っていない", "not in"))
        case .unknown: break
        }
        return parts.joined(separator: "、")
    }
}

/// 下に固定するボタン
struct BottomBar: View {
    @Environment(AppModel.self) private var model
    let round: Round

    var body: some View {
        HStack(spacing: 10) {
            if round.status == .playing {
                Button {
                    model.erase()
                } label: {
                    Label(tr("消す", "Undo"), systemImage: "delete.left")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(WoodButtonStyle(wood: model.shelfWood))
                .frame(maxWidth: .infinity)
                .mainID("main.erase")
                Button {
                    model.taste()
                } label: {
                    Label(tr("味見する", "Taste"), systemImage: "fork.knife")
                }
                .buttonStyle(BakedButtonStyle(fill: round.isFull ? Theme.terracotta : Theme.terracotta.opacity(0.75)))
                .frame(maxWidth: .infinity)
                .layoutPriority(0)
                .mainID("main.taste")
            } else {
                Button {
                    model.quit()
                } label: {
                    Text(tr("台所へ", "Kitchen")).frame(maxWidth: .infinity)
                }
                .buttonStyle(WoodButtonStyle(wood: model.shelfWood))
                .frame(maxWidth: .infinity)
                .mainID("main.home")
                Button {
                    model.showResult(after: 0)
                } label: {
                    Label(tr("結果を見る", "See result"), systemImage: "star.fill")
                }
                .buttonStyle(BakedButtonStyle())
                .frame(maxWidth: .infinity)
                .mainID("main.result")
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 8)
        .padding(.bottom, 6)
        .background(Theme.wallDeep.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Theme.grout).frame(height: 1) }
    }
}

/// 上に出る一言（ヒント・注意）
struct BannerView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        if let text = model.banner {
            Text(text)
                .font(Theme.body(14, .bold))
                .foregroundStyle(Theme.cream)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(Capsule().fill(Theme.ink.opacity(0.92)))
                .padding(.horizontal, 20)
                .transition(.move(edge: .top).combined(with: .opacity))
                .allowsHitTesting(false)
                .accessibilityAddTraits(.isStaticText)
        }
    }
}
