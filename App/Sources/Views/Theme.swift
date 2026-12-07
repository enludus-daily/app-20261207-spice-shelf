import SwiftUI

/// 明るい台所の調味料の棚：クリームのタイルの壁・木の棚・色とりどりの瓶・湯気の立つ料理・暖色。
/// 色は 1 系統（木と焼き色の茶）＋判定の 3 色（ハーブの緑・からしの黄・灰）。小さい文字は濃い茶で、明るい地に灰の小さい文字を置かない。
enum Theme {
    // 壁（タイル）
    static let wall = Color(hex: 0xF8EFE1)
    static let wallDeep = Color(hex: 0xF1E2CB)
    static let grout = Color(hex: 0xE6D3B6)
    // 文字（濃い茶。小さい文字もこれ）
    static let ink = Color(hex: 0x3A2414)
    static let inkSoft = Color(hex: 0x5E3E26)
    // 焼き色（主なボタン・飾り）
    static let terracotta = Color(hex: 0xC4552B)
    static let terracottaDeep = Color(hex: 0x9C3E1C)
    static let cream = Color(hex: 0xFFF9EF)
    // 判定
    static let hit = Color(hex: 0x3F8A46)
    static let near = Color(hex: 0xDDA12A)
    static let miss = Color(hex: 0x857A70)
    static let empty = Color(hex: 0xFFFCF6)

    /// 棚の木（明るい面・板の前・影）
    static func wood(_ w: ShelfWood) -> (top: Color, front: Color, shadow: Color, label: Color) {
        switch w {
        case .oak: (Color(hex: 0xD9A867), Color(hex: 0xB27840), Color(hex: 0x7A4A22), Color(hex: 0x3A2414))
        case .walnut: (Color(hex: 0x9A6A44), Color(hex: 0x6E4528), Color(hex: 0x40250F), Color(hex: 0xFFF3E0))
        case .birch: (Color(hex: 0xEBD9B8), Color(hex: 0xCFB58A), Color(hex: 0x9A7E54), Color(hex: 0x3A2414))
        }
    }

    static func color(_ mark: Mark) -> Color {
        switch mark {
        case .hit: hit
        case .near: near
        case .miss: miss
        }
    }

    // 書体：料理名は献立の黒板のようなセリフ体の斜体、ほかは丸い字
    static func dishTitle(_ size: CGFloat) -> Font { .system(size: size, weight: .bold, design: .serif).italic() }
    static func heading(_ size: CGFloat) -> Font { .system(size: size, weight: .heavy, design: .rounded) }
    static func body(_ size: CGFloat, _ weight: Font.Weight = .medium) -> Font { .system(size: size, weight: weight, design: .rounded) }

    // 角丸の段階
    static let radiusS: CGFloat = 8
    static let radiusM: CGFloat = 14
    static let radiusL: CGFloat = 24
    // 余白の段階
    static let gap: CGFloat = 8
    static let pad: CGFloat = 16
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB, red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255, opacity: opacity)
    }

    /// 明るさ（0〜1）。瓶の札の文字色を決める
    static func luminance(_ hex: UInt32) -> Double {
        let r = Double((hex >> 16) & 0xFF) / 255, g = Double((hex >> 8) & 0xFF) / 255, b = Double(hex & 0xFF) / 255
        return 0.299 * r + 0.587 * g + 0.114 * b
    }
}

/// 主なボタン（焼き色の札。押すと沈む）
struct BakedButtonStyle: ButtonStyle {
    var fill: Color = Theme.terracotta
    var edge: Color = Theme.terracottaDeep
    var text: Color = Theme.cream

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.body(17, .bold))
            .foregroundStyle(text)
            .padding(.horizontal, 16)
            .frame(minHeight: 50)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: Theme.radiusM, style: .continuous)
                    .fill(edge)
                    .offset(y: configuration.isPressed ? 1 : 4)
            )
            .background(
                RoundedRectangle(cornerRadius: Theme.radiusM, style: .continuous).fill(fill)
            )
            .offset(y: configuration.isPressed ? 3 : 0)
            .animation(.spring(response: 0.18, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

/// 木の札のボタン（消す・戻るなど）
struct WoodButtonStyle: ButtonStyle {
    var wood: ShelfWood = .oak
    func makeBody(configuration: Configuration) -> some View {
        let w = Theme.wood(wood)
        configuration.label
            .font(Theme.body(16, .bold))
            .foregroundStyle(w.label)
            .padding(.horizontal, 14)
            .frame(minHeight: 50)
            .background(RoundedRectangle(cornerRadius: Theme.radiusM, style: .continuous).fill(w.shadow).offset(y: configuration.isPressed ? 1 : 4))
            .background(RoundedRectangle(cornerRadius: Theme.radiusM, style: .continuous).fill(w.top))
            .offset(y: configuration.isPressed ? 3 : 0)
            .animation(.spring(response: 0.18, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

/// 丸い小さなボタン（閉じる・設定）
struct ChipButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.body(15, .bold))
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, 12)
            .frame(minWidth: 44, minHeight: 44)
            .background(Capsule().fill(Theme.cream))
            .overlay(Capsule().stroke(Theme.grout, lineWidth: 1.5))
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

/// 主なボタンの印（UI テストが画面の中にあり押せるかを確かめる）。
/// シートが出ている間は、下に残る画面のボタンから印を外す（シートに覆われたボタンを「押せない」と拾わないように）
struct MainID: ViewModifier {
    @Environment(AppModel.self) private var model
    let id: String
    func body(content: Content) -> some View {
        content.accessibilityIdentifier(model.activeSheet == nil ? id : "")
    }
}

extension View {
    func mainID(_ id: String) -> some View { modifier(MainID(id: id)) }
}
