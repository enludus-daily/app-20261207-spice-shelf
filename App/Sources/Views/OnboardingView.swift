import SwiftUI

/// 案内 3 ページ → そのまま今日の一皿へ（最初の 10 秒で遊び始める）
struct OnboardingView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 6) {
                ForEach(0..<3, id: \.self) { i in
                    Capsule().fill(i == model.onboardingPage ? Theme.terracotta : Theme.grout)
                        .frame(width: i == model.onboardingPage ? 22 : 8, height: 8)
                }
            }
            .padding(.top, 12)
            Spacer(minLength: 0)
            Group {
                switch model.onboardingPage {
                case 0: page1
                case 1: page2
                default: page3
                }
            }
            .frame(maxWidth: 460)
            .transition(.opacity)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Group {
                if model.onboardingPage < 2 {
                    Button {
                        withAnimation(.easeOut(duration: 0.25)) { model.onboardingPage += 1 }
                        model.pickTick += 1
                        Sound.play(.clink, on: model.soundOn)
                    } label: { Text(tr("次へ", "Next")) }
                    .buttonStyle(BakedButtonStyle())
                    .accessibilityIdentifier("main.onboardNext")
                } else {
                    Button {
                        model.onboarded = true
                        model.startToday()
                    } label: { Label(tr("今日の一皿を味見する", "Taste today's dish"), systemImage: "fork.knife") }
                    .buttonStyle(BakedButtonStyle())
                    .accessibilityIdentifier("main.onboardStart")
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .frame(maxWidth: 520)
        }
    }

    private func title(_ t: String, _ sub: String) -> some View {
        VStack(spacing: 8) {
            Text(t).font(Theme.dishTitle(28)).foregroundStyle(Theme.ink).multilineTextAlignment(.center)
            Text(sub).font(Theme.body(16, .semibold)).foregroundStyle(Theme.inkSoft).multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var page1: some View {
        let dish = Kitchen.dish("mapo") ?? Kitchen.dishes[0]
        return VStack(spacing: 18) {
            DishArt(dish: dish, steaming: !model.still)
                .frame(height: 170)
            HStack(spacing: 6) {
                ForEach(0..<5, id: \.self) { _ in
                    Text("?")
                        .font(Theme.heading(20))
                        .foregroundStyle(Theme.inkSoft)
                        .frame(maxWidth: .infinity, minHeight: 40)
                        .background(RoundedRectangle(cornerRadius: Theme.radiusS).fill(Theme.cream))
                        .overlay(RoundedRectangle(cornerRadius: Theme.radiusS).strokeBorder(Theme.inkSoft.opacity(0.45), style: StrokeStyle(lineWidth: 1.4, dash: [4, 3])))
                }
            }
            title(tr("この一皿の、かくし味は？", "What's in today's dish?"),
                  tr("毎日 1 皿、世界のどこかの料理が出る。使った調味料 5 つを、棚から選んで量の多い順に並べる。", "Every day, one dish from somewhere in the world. Pick its 5 seasonings from the shelf, most used first."))
        }
    }

    private var page2: some View {
        let ex: [Tile] = [
            Tile(seasoning: "doubanjiang", mark: .hit, sameFamily: false),
            Tile(seasoning: "garlic", mark: .near, sameFamily: false),
            Tile(seasoning: "soy", mark: .miss, sameFamily: false),
            Tile(seasoning: "chili", mark: .miss, sameFamily: true),
            Tile(seasoning: "sugar", mark: .miss, sameFamily: false),
        ]
        return VStack(spacing: 16) {
            HStack(spacing: 6) {
                ForEach(Array(ex.enumerated()), id: \.offset) { _, t in
                    SaucerView(seasoning: Kitchen.seasoning(t.seasoning), tile: t).frame(height: 40)
                }
            }
            VStack(alignment: .leading, spacing: 10) {
                legend(Theme.hit, tr("緑：入っていて、量の順も合う", "Green: in the dish, right order"))
                legend(Theme.near, tr("黄：入っているが、順が違う", "Yellow: in the dish, wrong order"))
                legend(Theme.miss, tr("灰：入っていない", "Gray: not in the dish"))
                HStack(spacing: 10) {
                    RoundedRectangle(cornerRadius: 5).stroke(Color(hex: Family.hot.tint), lineWidth: 3).frame(width: 22, height: 22)
                    Text(tr("ふちが光る：その位置の答えと同じ系統（辛いものどうし など）", "Glowing rim: the answer here is the same family (both hot, etc.)"))
                        .font(Theme.body(15, .semibold)).foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: Theme.radiusM).fill(Theme.cream))
            title(tr("色で近づく", "Follow the colors"), tr("味見するたびに小皿の色が変わる。", "Every taste colors the little dishes."))
        }
    }

    private func legend(_ c: Color, _ t: String) -> some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 5).fill(c).frame(width: 22, height: 22)
            Text(t).font(Theme.body(15, .semibold)).foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var page3: some View {
        VStack(spacing: 16) {
            VStack(spacing: 0) {
                HStack(spacing: 5) {
                    ForEach(Kitchen.shelf(.hot)) { s in
                        JarView(seasoning: s, state: s.id == "chili" ? .near : (s.id == "pepper" ? .miss : .unknown)).frame(height: 50)
                    }
                }
                .padding(.horizontal, 6)
                HStack {
                    Circle().fill(Color(hex: Family.hot.tint)).frame(width: 8, height: 8)
                    Text(Family.hot.name)
                    Spacer()
                    Text(trf("この段から %d つ（あと %d）", "%d from this shelf (%d left)", 2, 1))
                }
                .font(Theme.body(11, .heavy))
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, 10)
                .frame(height: 16)
                .background(Theme.wood(.oak).front)
            }
            title(tr("棚の段が教えてくれる", "The shelf gives hints"),
                  tr("段の板に「この段から いくつ」。4 回外すと、いちばん多い調味料を教える。6 回で当てたら、その料理の一言が読める。", "Each shelf says how many come from it. Miss 4 times and you learn the most-used one. Solve it in 6 to read the dish's story."))
        }
    }
}
