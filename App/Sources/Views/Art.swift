import SwiftUI

/// 台所の壁：クリームのタイルと目地（Canvas で 1 枚に描く。押せる範囲を持たない）
struct TileWall: View, Equatable {
    nonisolated static func == (a: TileWall, b: TileWall) -> Bool { true }

    var body: some View {
        Canvas { ctx, size in
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Theme.wall))
            let tile: CGFloat = 46
            var grid = Path()
            var x: CGFloat = 0
            while x <= size.width { grid.move(to: CGPoint(x: x, y: 0)); grid.addLine(to: CGPoint(x: x, y: size.height)); x += tile }
            var y: CGFloat = 0
            while y <= size.height { grid.move(to: CGPoint(x: 0, y: y)); grid.addLine(to: CGPoint(x: size.width, y: y)); y += tile }
            ctx.stroke(grid, with: .color(Theme.grout.opacity(0.55)), lineWidth: 1.2)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// 文字列から決まる種（hashValue は起動ごとに変わるので使わない）
func stableSeed(_ s: String) -> UInt64 {
    var h: UInt64 = 1_469_598_103_934_665_603
    for b in s.utf8 { h = (h ^ UInt64(b)) &* 1_099_511_628_211 }
    return h
}

// MARK: - 瓶

/// 棚の 1 つの瓶。入れ物の形は調味料ごと（瓶・びん・缶・袋・生のもの）
struct JarView: View, Equatable {
    let seasoning: Seasoning
    var state: JarState = .unknown
    var selected = false
    var glowing = false
    /// 判定の印（✓・⇆・✕）を出すか。記録の「見つけた瓶」では、まだの瓶を ✕ にしない
    var badge = true

    nonisolated static func == (a: JarView, b: JarView) -> Bool {
        a.seasoning == b.seasoning && a.state == b.state && a.selected == b.selected && a.glowing == b.glowing && a.badge == b.badge
    }

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
                Canvas { ctx, size in
                    JarArt.draw(seasoning, in: &ctx, size: size)
                }
                .saturation(state == .miss ? 0.05 : 1)
                .opacity(state == .miss ? 0.5 : 1)
                // 札
                Text(seasoning.short)
                    .font(.system(size: max(9, min(11, size.width * 0.23)), weight: .heavy, design: .rounded))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
                    .padding(.horizontal, 2)
                    .frame(width: size.width * 0.96, height: max(14, size.height * 0.27))
                    .background(RoundedRectangle(cornerRadius: 3).fill(Theme.cream))
                    .overlay(RoundedRectangle(cornerRadius: 3).stroke(Theme.grout, lineWidth: 0.8))
                    .position(x: size.width / 2, y: size.height * 0.66)
                if !badge {
                    EmptyView()
                } else if state == .hit || state == .near {
                    Circle()
                        .fill(state == .hit ? Theme.hit : Theme.near)
                        .overlay(Image(systemName: state == .hit ? "checkmark" : "arrow.left.arrow.right")
                            .font(.system(size: 7, weight: .black)).foregroundStyle(state == .hit ? .white : Theme.ink))
                        .overlay(Circle().stroke(Theme.cream, lineWidth: 1.5))
                        .frame(width: 15, height: 15)
                        .position(x: size.width - 6, y: 7)
                } else if state == .miss {
                    Image(systemName: "xmark")
                        .font(.system(size: 9, weight: .black))
                        .foregroundStyle(Theme.cream)
                        .frame(width: 15, height: 15)
                        .background(Circle().fill(Theme.miss))
                        .position(x: size.width - 6, y: 7)
                }
            }
            .frame(width: size.width, height: size.height)
        }
        // 1 つの瓶は 1 つの読み上げの要素にする（中の札・印を数えない。UI テストの問い合わせを軽くする）
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(seasoning.name)
        .offset(y: selected ? -7 : 0)
        .scaleEffect(selected ? 1.07 : 1, anchor: .bottom)
        .shadow(color: Theme.ink.opacity(selected ? 0.28 : 0), radius: 5, y: 4)
    }
}

enum JarArt {
    static func draw(_ s: Seasoning, in ctx: inout GraphicsContext, size: CGSize) {
        let w = size.width, h = size.height
        let content = Color(hex: s.color)
        let glass = Color.white.opacity(0.55)
        let outline = Theme.ink.opacity(0.55)
        switch s.kind {
        case .jar:
            let body = Path(roundedRect: CGRect(x: w * 0.1, y: h * 0.2, width: w * 0.8, height: h * 0.78), cornerRadius: w * 0.16)
            ctx.fill(body, with: .color(glass))
            let fill = Path(roundedRect: CGRect(x: w * 0.13, y: h * 0.36, width: w * 0.74, height: h * 0.6), cornerRadius: w * 0.13)
            ctx.fill(fill, with: .color(content))
            ctx.stroke(body, with: .color(outline), lineWidth: 1.2)
            let lid = Path(roundedRect: CGRect(x: w * 0.16, y: h * 0.06, width: w * 0.68, height: h * 0.15), cornerRadius: 3)
            ctx.fill(lid, with: .color(Color(hex: 0x8A5A32)))
            ctx.stroke(lid, with: .color(outline), lineWidth: 1)
            highlight(&ctx, x: w * 0.2, y: h * 0.28, h: h * 0.22)
        case .bottle:
            var p = Path()
            p.move(to: CGPoint(x: w * 0.38, y: h * 0.1))
            p.addLine(to: CGPoint(x: w * 0.62, y: h * 0.1))
            p.addLine(to: CGPoint(x: w * 0.62, y: h * 0.26))
            p.addQuadCurve(to: CGPoint(x: w * 0.84, y: h * 0.42), control: CGPoint(x: w * 0.84, y: h * 0.28))
            p.addLine(to: CGPoint(x: w * 0.84, y: h * 0.92))
            p.addQuadCurve(to: CGPoint(x: w * 0.74, y: h * 0.98), control: CGPoint(x: w * 0.84, y: h * 0.98))
            p.addLine(to: CGPoint(x: w * 0.26, y: h * 0.98))
            p.addQuadCurve(to: CGPoint(x: w * 0.16, y: h * 0.92), control: CGPoint(x: w * 0.16, y: h * 0.98))
            p.addLine(to: CGPoint(x: w * 0.16, y: h * 0.42))
            p.addQuadCurve(to: CGPoint(x: w * 0.38, y: h * 0.26), control: CGPoint(x: w * 0.16, y: h * 0.28))
            p.closeSubpath()
            ctx.fill(p, with: .color(content))
            ctx.stroke(p, with: .color(outline), lineWidth: 1.2)
            let cap = Path(roundedRect: CGRect(x: w * 0.35, y: h * 0.01, width: w * 0.3, height: h * 0.11), cornerRadius: 2)
            ctx.fill(cap, with: .color(Theme.terracottaDeep))
            highlight(&ctx, x: w * 0.24, y: h * 0.44, h: h * 0.2)
        case .tin:
            let body = Path(CGRect(x: w * 0.12, y: h * 0.16, width: w * 0.76, height: h * 0.78))
            ctx.fill(body, with: .color(content))
            let rimColor = Color(hex: 0xB9B3AA)
            ctx.fill(Path(ellipseIn: CGRect(x: w * 0.12, y: h * 0.88, width: w * 0.76, height: h * 0.1)), with: .color(rimColor))
            ctx.fill(Path(CGRect(x: w * 0.12, y: h * 0.16, width: w * 0.76, height: h * 0.06)), with: .color(rimColor))
            ctx.fill(Path(ellipseIn: CGRect(x: w * 0.12, y: h * 0.1, width: w * 0.76, height: h * 0.12)), with: .color(Color(hex: 0xD8D2C8)))
            ctx.stroke(Path(roundedRect: CGRect(x: w * 0.12, y: h * 0.1, width: w * 0.76, height: h * 0.86), cornerRadius: 3), with: .color(outline), lineWidth: 1.1)
        case .bag:
            var p = Path()
            p.move(to: CGPoint(x: w * 0.18, y: h * 0.2))
            p.addLine(to: CGPoint(x: w * 0.82, y: h * 0.2))
            p.addQuadCurve(to: CGPoint(x: w * 0.9, y: h * 0.96), control: CGPoint(x: w * 0.96, y: h * 0.6))
            p.addLine(to: CGPoint(x: w * 0.1, y: h * 0.96))
            p.addQuadCurve(to: CGPoint(x: w * 0.18, y: h * 0.2), control: CGPoint(x: w * 0.04, y: h * 0.6))
            p.closeSubpath()
            ctx.fill(p, with: .color(Color(hex: 0xE6CFA4)))
            ctx.stroke(p, with: .color(outline), lineWidth: 1.1)
            // 折り返した口から中身がのぞく
            ctx.fill(Path(ellipseIn: CGRect(x: w * 0.22, y: h * 0.14, width: w * 0.56, height: h * 0.14)), with: .color(content))
            ctx.fill(Path(CGRect(x: w * 0.16, y: h * 0.2, width: w * 0.68, height: h * 0.08)), with: .color(Color(hex: 0xC9AE7E)))
        case .fresh:
            // 小鉢に盛った生のもの
            let bowl = Path { p in
                p.move(to: CGPoint(x: w * 0.06, y: h * 0.62))
                p.addLine(to: CGPoint(x: w * 0.94, y: h * 0.62))
                p.addQuadCurve(to: CGPoint(x: w * 0.5, y: h * 0.98), control: CGPoint(x: w * 0.9, y: h * 0.98))
                p.addQuadCurve(to: CGPoint(x: w * 0.06, y: h * 0.62), control: CGPoint(x: w * 0.1, y: h * 0.98))
            }
            // 山
            var rng = SeededRandom(seed: stableSeed(s.id))
            for _ in 0..<7 {
                let r = w * (0.14 + 0.08 * rng.double())
                let cx = w * (0.2 + 0.6 * rng.double())
                let cy = h * (0.3 + 0.28 * rng.double())
                ctx.fill(Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)), with: .color(content))
                ctx.stroke(Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)), with: .color(outline.opacity(0.5)), lineWidth: 0.8)
            }
            ctx.fill(bowl, with: .color(Color(hex: 0xF4EDE2)))
            ctx.stroke(bowl, with: .color(outline), lineWidth: 1.1)
            ctx.stroke(Path(CGRect(x: w * 0.1, y: h * 0.7, width: w * 0.8, height: 0.1)), with: .color(Color(hex: 0x5E7FA3)), lineWidth: 1.6)
        }
    }

    private static func highlight(_ ctx: inout GraphicsContext, x: CGFloat, y: CGFloat, h: CGFloat) {
        ctx.fill(Path(roundedRect: CGRect(x: x, y: y, width: 3, height: h), cornerRadius: 1.5), with: .color(.white.opacity(0.7)))
    }
}

// MARK: - 小皿（味見の 1 つ）

struct SaucerView: View {
    let seasoning: Seasoning?
    var tile: Tile?
    var revealed = true
    var locked = false
    var compact = false

    var body: some View {
        let mark = revealed ? tile?.mark : nil
        let fill: Color = mark.map(Theme.color) ?? (seasoning == nil ? Theme.empty.opacity(0.75) : Theme.cream)
        let textColor: Color = (mark == .hit || mark == .miss) ? .white : Theme.ink
        ZStack {
            RoundedRectangle(cornerRadius: Theme.radiusS, style: .continuous).fill(fill)
            if seasoning == nil {
                RoundedRectangle(cornerRadius: Theme.radiusS, style: .continuous)
                    .strokeBorder(Theme.inkSoft.opacity(0.45), style: StrokeStyle(lineWidth: 1.4, dash: [4, 3]))
            } else {
                RoundedRectangle(cornerRadius: Theme.radiusS, style: .continuous)
                    .strokeBorder(mark == nil ? Theme.grout : .clear, lineWidth: 1.4)
            }
            if let seasoning {
                HStack(spacing: 3) {
                    if !compact {
                        Circle().fill(Color(hex: seasoning.color))
                            .overlay(Circle().stroke(Theme.ink.opacity(0.35), lineWidth: 0.8))
                            .frame(width: 9, height: 9)
                    }
                    Text(seasoning.short)
                        .font(.system(size: compact ? 10 : 11.5, weight: .heavy, design: .rounded))
                        .foregroundStyle(textColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
                .padding(.horizontal, 3)
            }
            if locked {
                Image(systemName: "pin.fill")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 14, height: 14)
                    .background(Circle().fill(Theme.hit))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .offset(x: 4, y: -4)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(seasoning?.name ?? "")
        // 同じ系統なら、ふちが系統の色で光る
        .overlay {
            if revealed, let tile, tile.sameFamily, tile.mark != .hit, let f = Kitchen.family(of: tile.seasoning) {
                RoundedRectangle(cornerRadius: Theme.radiusS + 2, style: .continuous)
                    .stroke(Color(hex: f.tint), lineWidth: 3)
                    .padding(-3)
                    .shadow(color: Color(hex: f.tint).opacity(0.6), radius: 3)
            }
        }
    }
}

// MARK: - 料理の絵

/// 料理の絵（写真は使わない）。湯気は 1 秒 10 回まで描き直し、止めている間は描かない
struct DishArt: View, Equatable {
    let dish: Dish
    var steaming = true

    nonisolated static func == (a: DishArt, b: DishArt) -> Bool { a.dish.id == b.dish.id && a.steaming == b.steaming }

    var body: some View {
        if steaming {
            TimelineView(.periodic(from: .now, by: 0.1)) { context in
                canvas(time: context.date.timeIntervalSinceReferenceDate)
            }
        } else {
            canvas(time: 0.6)
        }
    }

    private func canvas(time: Double) -> some View {
        Canvas { ctx, size in
            DishPainter.draw(dish, in: &ctx, size: size, time: time)
        }
        .accessibilityLabel(dish.name)
    }
}

enum DishPainter {
    static func draw(_ dish: Dish, in ctx: inout GraphicsContext, size: CGSize, time: Double) {
        let look = dish.look
        let w = size.width, h = size.height
        let cx = w / 2
        let outline = Theme.ink.opacity(0.75)
        var rng = SeededRandom(seed: stableSeed(dish.id))
        let food = Color(hex: look.food), sauce = Color(hex: look.sauce), garnish = Color(hex: look.garnish)
        // 料理の面（楕円）
        var surface: CGRect
        // 台の影
        ctx.fill(Path(ellipseIn: CGRect(x: w * 0.08, y: h * 0.78, width: w * 0.84, height: h * 0.16)), with: .color(Theme.ink.opacity(0.12)))
        switch look.vessel {
        case .bowl, .cup:
            let bw = look.vessel == .cup ? w * 0.62 : w * 0.8
            let rim = CGRect(x: cx - bw / 2, y: h * 0.36, width: bw, height: h * 0.24)
            var body = Path()
            body.move(to: CGPoint(x: rim.minX, y: rim.midY))
            body.addQuadCurve(to: CGPoint(x: cx, y: h * 0.9), control: CGPoint(x: rim.minX + bw * 0.04, y: h * 0.9))
            body.addQuadCurve(to: CGPoint(x: rim.maxX, y: rim.midY), control: CGPoint(x: rim.maxX - bw * 0.04, y: h * 0.9))
            body.closeSubpath()
            let bowlColor = look.vessel == .cup ? Color(hex: 0xF4EDE2) : Color(hex: 0x5E7FA3)
            ctx.fill(body, with: .color(bowlColor))
            ctx.stroke(body, with: .color(outline), lineWidth: 1.6)
            if look.vessel == .bowl {
                // 藍の帯
                var band = Path()
                band.move(to: CGPoint(x: rim.minX + bw * 0.08, y: h * 0.62))
                band.addQuadCurve(to: CGPoint(x: rim.maxX - bw * 0.08, y: h * 0.62), control: CGPoint(x: cx, y: h * 0.76))
                ctx.stroke(band, with: .color(Theme.cream.opacity(0.8)), lineWidth: 2.5)
            } else {
                // 取っ手
                ctx.stroke(Path(ellipseIn: CGRect(x: rim.maxX - 8, y: h * 0.5, width: w * 0.14, height: h * 0.2)), with: .color(Color(hex: 0xF4EDE2)), lineWidth: 6)
                ctx.stroke(Path(ellipseIn: CGRect(x: rim.maxX - 8, y: h * 0.5, width: w * 0.14, height: h * 0.2)), with: .color(outline), lineWidth: 1.2)
                ctx.fill(body, with: .color(Color(hex: 0xF4EDE2)))
                ctx.stroke(body, with: .color(outline), lineWidth: 1.6)
            }
            ctx.fill(Path(ellipseIn: rim), with: .color(Theme.cream))
            ctx.stroke(Path(ellipseIn: rim), with: .color(outline), lineWidth: 1.6)
            surface = rim.insetBy(dx: bw * 0.05, dy: h * 0.02)
        case .plate:
            let rim = CGRect(x: w * 0.06, y: h * 0.4, width: w * 0.88, height: h * 0.44)
            ctx.fill(Path(ellipseIn: rim.offsetBy(dx: 0, dy: 4)), with: .color(Color(hex: 0xD8CDBE)))
            ctx.fill(Path(ellipseIn: rim), with: .color(Theme.cream))
            ctx.stroke(Path(ellipseIn: rim), with: .color(outline), lineWidth: 1.6)
            ctx.stroke(Path(ellipseIn: rim.insetBy(dx: w * 0.07, dy: h * 0.05)), with: .color(Theme.grout), lineWidth: 1.4)
            surface = rim.insetBy(dx: w * 0.14, dy: h * 0.08).offsetBy(dx: 0, dy: -h * 0.03)
        case .pot:
            let rim = CGRect(x: w * 0.12, y: h * 0.36, width: w * 0.76, height: h * 0.22)
            let body = Path(roundedRect: CGRect(x: rim.minX, y: rim.midY, width: rim.width, height: h * 0.34), cornerRadius: 14)
            ctx.fill(body, with: .color(Color(hex: 0x4A3A30)))
            ctx.stroke(body, with: .color(outline), lineWidth: 1.6)
            for side in [-1.0, 1.0] {
                let hx = side < 0 ? rim.minX - w * 0.07 : rim.maxX
                ctx.fill(Path(roundedRect: CGRect(x: hx, y: h * 0.52, width: w * 0.07, height: h * 0.07), cornerRadius: 3), with: .color(Color(hex: 0x4A3A30)))
            }
            ctx.fill(Path(ellipseIn: rim), with: .color(Color(hex: 0x2E241E)))
            surface = rim.insetBy(dx: w * 0.03, dy: h * 0.02)
        case .skillet:
            ctx.stroke(Path { p in p.move(to: CGPoint(x: w * 0.82, y: h * 0.6)); p.addLine(to: CGPoint(x: w * 0.99, y: h * 0.5)) },
                       with: .color(Color(hex: 0x2E241E)), style: StrokeStyle(lineWidth: 8, lineCap: .round))
            let rim = CGRect(x: w * 0.06, y: h * 0.38, width: w * 0.8, height: h * 0.44)
            ctx.fill(Path(ellipseIn: rim.offsetBy(dx: 0, dy: 5)), with: .color(Color(hex: 0x1E1814)))
            ctx.fill(Path(ellipseIn: rim), with: .color(Color(hex: 0x3A302A)))
            ctx.stroke(Path(ellipseIn: rim), with: .color(outline), lineWidth: 1.6)
            surface = rim.insetBy(dx: w * 0.05, dy: h * 0.04)
        case .flat:
            // 木のまな板にのせた平たい料理
            let board = Path(roundedRect: CGRect(x: w * 0.06, y: h * 0.5, width: w * 0.88, height: h * 0.34), cornerRadius: 12)
            ctx.fill(board, with: .color(Color(hex: 0xC99560)))
            ctx.stroke(board, with: .color(outline), lineWidth: 1.4)
            let bread = CGRect(x: w * 0.12, y: h * 0.38, width: w * 0.76, height: h * 0.4)
            ctx.fill(Path(ellipseIn: bread), with: .color(food))
            ctx.stroke(Path(ellipseIn: bread), with: .color(outline), lineWidth: 1.4)
            surface = bread.insetBy(dx: w * 0.06, dy: h * 0.04)
        }
        // 料理の面
        if look.vessel != .flat {
            ctx.fill(Path(ellipseIn: surface), with: .color(food))
        }
        ctx.fill(Path(ellipseIn: surface.insetBy(dx: surface.width * 0.12, dy: surface.height * 0.14)), with: .color(sauce.opacity(0.85)))
        // 飾り
        ctx.drawLayer { layer in
            layer.clip(to: Path(ellipseIn: surface))
            toppings(look.topping, in: &layer, rect: surface, food: food, garnish: garnish, sauce: sauce, rng: &rng)
        }
        // 湯気（3 本の波線が上がる）
        for i in 0..<3 {
            let phase = time * 0.8 + Double(i) * 0.33
            let t = phase - floor(phase)
            let x = cx + CGFloat(i - 1) * w * 0.16
            let yBase = surface.minY - 4
            var p = Path()
            let rise = h * 0.3
            p.move(to: CGPoint(x: x, y: yBase - CGFloat(t) * rise * 0.3))
            for k in 1...8 {
                let yy = yBase - CGFloat(t) * rise * 0.3 - CGFloat(k) * rise / 8
                let xx = x + sin(Double(k) * 0.9 + phase * 6.28) * 5
                p.addLine(to: CGPoint(x: xx, y: yy))
            }
            ctx.stroke(p, with: .color(.white.opacity(0.85 * (1 - t))), style: StrokeStyle(lineWidth: 3.5, lineCap: .round, lineJoin: .round))
            ctx.stroke(p, with: .color(Theme.inkSoft.opacity(0.12 * (1 - t))), style: StrokeStyle(lineWidth: 1, lineCap: .round))
        }
    }

    private static func toppings(_ kind: Topping, in ctx: inout GraphicsContext, rect: CGRect, food: Color, garnish: Color, sauce: Color, rng: inout SeededRandom) {
        func pt() -> CGPoint { CGPoint(x: rect.minX + rect.width * (0.1 + 0.8 * rng.double()), y: rect.minY + rect.height * (0.15 + 0.7 * rng.double())) }
        let outline = Theme.ink.opacity(0.35)
        let u = rect.width / 10
        switch kind {
        case .cubes:
            for _ in 0..<10 {
                let p = pt()
                let r = Path(roundedRect: CGRect(x: p.x - u * 0.5, y: p.y - u * 0.4, width: u, height: u * 0.8), cornerRadius: 2)
                ctx.fill(r, with: .color(Color(hex: 0xF7F0E2)))
                ctx.stroke(r, with: .color(outline), lineWidth: 0.8)
            }
        case .slices:
            for _ in 0..<7 {
                let p = pt()
                var c = ctx
                c.translateBy(x: p.x, y: p.y)
                c.rotate(by: .degrees(-30 + 60 * rng.double()))
                let e = Path(ellipseIn: CGRect(x: -u * 1.1, y: -u * 0.35, width: u * 2.2, height: u * 0.7))
                c.fill(e, with: .color(food))
                c.stroke(e, with: .color(outline), lineWidth: 0.8)
            }
        case .noodles:
            for k in 0..<7 {
                var p = Path()
                let y0 = rect.minY + rect.height * (0.2 + 0.09 * Double(k))
                p.move(to: CGPoint(x: rect.minX, y: y0))
                var x = rect.minX
                while x < rect.maxX { x += u * 0.8; p.addLine(to: CGPoint(x: x, y: y0 + sin(Double(x) * 0.25 + Double(k)) * u * 0.35)) }
                ctx.stroke(p, with: .color(food.opacity(0.95)), lineWidth: 2.4)
            }
        case .rice:
            for _ in 0..<44 {
                let p = pt()
                ctx.fill(Path(ellipseIn: CGRect(x: p.x - 2.2, y: p.y - 1.4, width: 4.4, height: 2.8)), with: .color(Color(hex: 0xFFFDF6)))
            }
        case .swirl:
            var p = Path()
            let c = CGPoint(x: rect.midX, y: rect.midY)
            for k in 0..<60 {
                let a = Double(k) * 0.32
                let r = Double(k) * Double(u) * 0.05
                let q = CGPoint(x: c.x + CGFloat(cos(a) * r * 1.6), y: c.y + CGFloat(sin(a) * r * 0.8))
                if k == 0 { p.move(to: q) } else { p.addLine(to: q) }
            }
            ctx.stroke(p, with: .color(Color(hex: 0xFFF6E0)), lineWidth: 2.5)
        case .wedge:
            for _ in 0..<6 {
                let p = pt()
                var t = Path()
                t.move(to: CGPoint(x: p.x, y: p.y - u * 0.6))
                t.addLine(to: CGPoint(x: p.x + u * 0.7, y: p.y + u * 0.4))
                t.addLine(to: CGPoint(x: p.x - u * 0.7, y: p.y + u * 0.4))
                t.closeSubpath()
                ctx.fill(t, with: .color(food))
                ctx.stroke(t, with: .color(outline), lineWidth: 0.8)
            }
        case .skewer:
            for k in 0..<3 {
                let y = rect.minY + rect.height * (0.3 + 0.2 * Double(k))
                ctx.stroke(Path { p in p.move(to: CGPoint(x: rect.minX + u * 0.5, y: y + u * 0.3)); p.addLine(to: CGPoint(x: rect.maxX - u * 0.5, y: y - u * 0.3)) },
                           with: .color(Color(hex: 0xC99560)), lineWidth: 2)
                for j in 0..<4 {
                    let x = rect.minX + rect.width * (0.22 + 0.18 * Double(j))
                    let yy = y + u * 0.3 - (x - rect.minX) / rect.width * u * 0.6
                    let r = Path(roundedRect: CGRect(x: x - u * 0.5, y: yy - u * 0.45, width: u, height: u * 0.9), cornerRadius: 3)
                    ctx.fill(r, with: .color(sauce))
                    ctx.stroke(r, with: .color(outline), lineWidth: 0.8)
                }
            }
        case .leaves, .dots:
            break
        }
        // 飾りの葉・粒（どの料理にも少し）
        let count = kind == .leaves ? 9 : (kind == .dots ? 12 : 5)
        for _ in 0..<count {
            let p = pt()
            if kind == .dots {
                ctx.fill(Path(ellipseIn: CGRect(x: p.x - u * 0.28, y: p.y - u * 0.28, width: u * 0.56, height: u * 0.56)), with: .color(garnish))
            } else {
                var c = ctx
                c.translateBy(x: p.x, y: p.y)
                c.rotate(by: .degrees(360 * rng.double()))
                var leaf = Path()
                leaf.move(to: CGPoint(x: -u * 0.45, y: 0))
                leaf.addQuadCurve(to: CGPoint(x: u * 0.45, y: 0), control: CGPoint(x: 0, y: -u * 0.4))
                leaf.addQuadCurve(to: CGPoint(x: -u * 0.45, y: 0), control: CGPoint(x: 0, y: u * 0.4))
                c.fill(leaf, with: .color(garnish))
            }
        }
    }
}
