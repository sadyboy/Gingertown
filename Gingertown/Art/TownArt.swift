import SwiftUI

// MARK: - Building pieces

struct RoofShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.midX, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.maxY))
        p.closeSubpath()
        return p
    }
}

/// Wavy icing line along the two slopes of a roof.
struct RoofIcing: Shape {
    var waves: Int = 5

    func path(in r: CGRect) -> Path {
        var p = Path()
        let top = CGPoint(x: r.midX, y: r.minY)
        let sides = [CGPoint(x: r.minX, y: r.maxY), CGPoint(x: r.maxX, y: r.maxY)]
        for end in sides {
            p.move(to: top)
            for i in 1...waves {
                let f = CGFloat(i) / CGFloat(waves)
                let pt = CGPoint(x: top.x + (end.x - top.x) * f, y: top.y + (end.y - top.y) * f)
                let prevF = CGFloat(i - 1) / CGFloat(waves)
                let mid = CGPoint(x: top.x + (end.x - top.x) * (prevF + f) / 2,
                                  y: top.y + (end.y - top.y) * (prevF + f) / 2 + 5)
                p.addQuadCurve(to: pt, control: mid)
            }
        }
        return p
    }
}

struct GlowWindow: View {
    var glow: Color = .gumdrop
    var round: Bool = false

    var body: some View {
        ZStack {
            if round {
                Circle().fill(glow)
                Circle().strokeBorder(Color.icing, lineWidth: 2)
                Rectangle().fill(Color.icing).frame(width: 1.5)
                Rectangle().fill(Color.icing).frame(height: 1.5)
            } else {
                RoundedRectangle(cornerRadius: 3).fill(glow)
                RoundedRectangle(cornerRadius: 3).strokeBorder(Color.icing, lineWidth: 2)
                Rectangle().fill(Color.icing).frame(width: 1.5)
                Rectangle().fill(Color.icing).frame(height: 1.5)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: round ? 100 : 3))
        .shadow(color: glow.opacity(0.7), radius: 6)
    }
}

struct DoughWall: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [.gingerLight, .ginger], startPoint: .top, endPoint: .bottom)
            CrumbTexture(seed: 9, count: 25)
        }
    }
}

struct GingerHouseView: View {
    let kind: BuildingKind
    let roof: Color

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            VStack(spacing: 0) {
                roofView(w: w, h: h)
                ZStack {
                    DoughWall()
                    facade(w: w, h: h)
                }
                .frame(width: w * bodyWidth, height: h * bodyHeight)
                .overlay(
                    Rectangle()
                        .strokeBorder(Color.icing.opacity(0.85), style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
                        .padding(3)
                )
            }
            .frame(width: w, height: h, alignment: .bottom)
        }
    }

    private var bodyWidth: CGFloat {
        switch kind {
        case .tall, .tower: return 0.62
        case .hall, .shop: return 0.95
        default: return 0.82
        }
    }

    private var bodyHeight: CGFloat {
        switch kind {
        case .tall: return 0.6
        case .tower: return 0.66
        default: return 0.52
        }
    }

    @ViewBuilder
    private func roofView(w: CGFloat, h: CGFloat) -> some View {
        let rw = w * min(1, bodyWidth + 0.14)
        let rh = h * (kind == .tower ? 0.3 : 0.36)
        ZStack {
            RoofShape().fill(roof)
            if kind == .tall {
                StripesShape(spacing: 10, width: 4).fill(Color.white.opacity(0.5)).clipShape(RoofShape())
            }
            RoofIcing().stroke(Color.icing, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
            if kind == .tower {
                ClockFace().frame(width: rw * 0.38, height: rw * 0.38).offset(y: rh * 0.14)
            }
            if kind == .school {
                Image(systemName: "bell.fill")
                    .font(.system(size: rw * 0.16))
                    .foregroundColor(.gumdrop)
                    .offset(y: rh * 0.12)
            }
            if kind == .hall {
                Circle().fill(Color.gumdrop).frame(width: rw * 0.14).offset(y: rh * 0.18)
            }
        }
        .frame(width: rw, height: rh)
    }

    @ViewBuilder
    private func facade(w: CGFloat, h: CGFloat) -> some View {
        let bw = w * bodyWidth
        let bh = h * bodyHeight
        switch kind {
        case .hall:
            HStack(spacing: bw * 0.08) {
                ForEach(0..<4, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 2).fill(Color.icing.opacity(0.9))
                        .frame(width: bw * 0.1, height: bh * 0.78)
                }
            }
        case .shop:
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    ForEach(0..<6, id: \.self) { i in
                        Rectangle().fill(i % 2 == 0 ? roof : Color.icing)
                    }
                }
                .frame(height: bh * 0.2)
                Spacer()
                HStack(alignment: .bottom, spacing: bw * 0.1) {
                    GlowWindow().frame(width: bw * 0.38, height: bh * 0.4)
                    door(bw: bw, bh: bh)
                }
            }
        default:
            VStack(spacing: bh * 0.08) {
                if kind == .tall || kind == .tower {
                    GlowWindow(round: kind == .tower).frame(width: bw * 0.34, height: bw * 0.34)
                }
                HStack(alignment: .bottom, spacing: bw * 0.12) {
                    GlowWindow().frame(width: bw * 0.26, height: bw * 0.26)
                    door(bw: bw, bh: bh)
                    if kind != .tall && kind != .tower {
                        GlowWindow().frame(width: bw * 0.26, height: bw * 0.26)
                    }
                }
            }
            .frame(maxHeight: .infinity, alignment: .bottom)
        }
    }

    private func door(bw: CGFloat, bh: CGFloat) -> some View {
        ZStack {
            DoorShape().fill(Color.gingerDark)
            DoorShape().stroke(Color.icing, lineWidth: 1.5)
            Circle().fill(Color.gumdrop).frame(width: 4, height: 4).offset(x: bw * 0.05)
        }
        .frame(width: bw * 0.22, height: bh * 0.42)
    }
}

struct DoorShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let radius = r.width / 2
        p.move(to: CGPoint(x: r.minX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.minY + radius))
        p.addArc(center: CGPoint(x: r.midX, y: r.minY + radius), radius: radius,
                 startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
        p.closeSubpath()
        return p
    }
}

struct ClockFace: View {
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { tl in
            let comps = Calendar.current.dateComponents([.hour, .minute, .second], from: tl.date)
            let minute = Double(comps.minute ?? 0)
            let hour = Double((comps.hour ?? 0) % 12) + minute / 60
            ZStack {
                Circle().fill(Color.icing)
                Circle().strokeBorder(Color.gingerDark, lineWidth: 2)
                Capsule().fill(Color.gingerDark)
                    .frame(width: 2, height: 6)
                    .offset(y: -3)
                    .rotationEffect(.degrees(hour * 30))
                Capsule().fill(Color.candyRed)
                    .frame(width: 1.5, height: 9)
                    .offset(y: -4.5)
                    .rotationEffect(.degrees(minute * 6))
            }
        }
    }
}

// MARK: - Landmark buildings (always present)

struct FactoryBuilding: View {
    var running: Bool = true
    @State private var puff = false

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack(alignment: .bottom) {
                // Chimney + smoke
                VStack(spacing: 0) {
                    ZStack {
                        Circle().fill(Color.icing.opacity(0.7)).frame(width: w * 0.12)
                            .offset(x: puff ? 8 : -2, y: puff ? -h * 0.18 : -h * 0.06)
                            .opacity(puff ? 0 : 0.9)
                        Circle().fill(Color.icing.opacity(0.6)).frame(width: w * 0.08)
                            .offset(x: puff ? -6 : 2, y: puff ? -h * 0.1 : 0)
                            .opacity(puff ? 0.2 : 0.8)
                    }
                    .frame(height: h * 0.12)
                    Rectangle().fill(Color.candyRed)
                        .frame(width: w * 0.12, height: h * 0.3)
                        .overlay(StripesShape(spacing: 8, width: 3).fill(Color.white.opacity(0.5)).clipped())
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .padding(.trailing, w * 0.14)

                VStack(spacing: 0) {
                    HStack(spacing: 0) {
                        ForEach(0..<3, id: \.self) { _ in
                            SawTooth().fill(Color.gingerDark)
                        }
                    }
                    .frame(height: h * 0.16)
                    ZStack {
                        DoughWall()
                        HStack(spacing: w * 0.06) {
                            SpinningGear(color: .icing, teeth: 8, speed: 50, running: running)
                                .frame(width: w * 0.24, height: w * 0.24)
                            VStack(spacing: h * 0.04) {
                                GlowWindow(glow: .candyMint).frame(width: w * 0.2, height: h * 0.12)
                                RoundedRectangle(cornerRadius: 2).fill(Color.gingerDark)
                                    .frame(width: w * 0.24, height: h * 0.18)
                            }
                        }
                    }
                    .frame(height: h * 0.44)
                    .overlay(
                        Rectangle().strokeBorder(Color.icing.opacity(0.85), style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
                            .padding(3)
                    )
                }
                .frame(width: w * 0.92)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 2.4).repeatForever(autoreverses: false)) { puff = true }
        }
    }
}

struct SawTooth: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
        p.closeSubpath()
        return p
    }
}

struct BankBuilding: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            VStack(spacing: 0) {
                ZStack {
                    RoofShape().fill(Color.gingerDark)
                    RoofIcing(waves: 6).stroke(Color.icing, style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
                    CookieCoin(size: w * 0.16).offset(y: h * 0.05)
                }
                .frame(width: w, height: h * 0.3)
                RoundedRectangle(cornerRadius: 2).fill(Color.icing).frame(width: w * 0.94, height: h * 0.04)
                ZStack {
                    DoughWall()
                    HStack(spacing: w * 0.07) {
                        ForEach(0..<5, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color.icing.opacity(0.92))
                                .frame(width: w * 0.08)
                        }
                    }
                    .padding(.vertical, h * 0.04)
                }
                .frame(width: w * 0.86, height: h * 0.5)
                RoundedRectangle(cornerRadius: 2).fill(Color.icing).frame(width: w * 0.96, height: h * 0.06)
            }
            .frame(width: w, height: h, alignment: .bottom)
        }
    }
}

struct LibraryBuilding: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack(alignment: .bottom) {
                LollipopView(color: .candyPink, melt: 0, seed: 1)
                    .frame(width: w * 0.36, height: h * 0.42)
                    .offset(y: -h * 0.52)
                VStack(spacing: 0) {
                    ZStack {
                        Capsule().fill(Color.candyPurple)
                        StripesShape(spacing: 10, width: 4).fill(Color.white.opacity(0.35)).clipShape(Capsule())
                    }
                    .frame(width: w * 0.95, height: h * 0.12)
                    ZStack {
                        DoughWall()
                        HStack(alignment: .bottom, spacing: w * 0.06) {
                            GlowWindow(glow: .candyPink, round: true).frame(width: w * 0.2, height: w * 0.2)
                            DoorShape().fill(Color.gingerDark)
                                .overlay(DoorShape().stroke(Color.icing, lineWidth: 1.5))
                                .frame(width: w * 0.2, height: h * 0.3)
                            GlowWindow(glow: .candyPink, round: true).frame(width: w * 0.2, height: w * 0.2)
                        }
                        .frame(maxHeight: .infinity, alignment: .bottom)
                    }
                    .frame(width: w * 0.86, height: h * 0.4)
                    .overlay(
                        Rectangle().strokeBorder(Color.icing.opacity(0.85), style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
                            .padding(3)
                    )
                }
            }
            .frame(width: w, height: h, alignment: .bottom)
        }
    }
}

// MARK: - Decor bits

struct PineTree: View {
    var body: some View {
        VStack(spacing: -6) {
            ZStack {
                RoofShape().fill(Color(hex: 0x2E8B6A))
                RoofIcing(waves: 3).stroke(Color.icing, lineWidth: 2)
            }
            .frame(width: 26, height: 22)
            ZStack {
                RoofShape().fill(Color(hex: 0x2E8B6A))
                RoofIcing(waves: 3).stroke(Color.icing, lineWidth: 2)
            }
            .frame(width: 34, height: 26)
            Rectangle().fill(Color.gingerDark).frame(width: 6, height: 10)
        }
    }
}

struct CaneLamp: View {
    var body: some View {
        VStack(spacing: 0) {
            Circle().fill(Color.gumdrop).frame(width: 9, height: 9)
                .shadow(color: .gumdrop, radius: 6)
            ZStack {
                Rectangle().fill(Color.icing)
                StripesShape(spacing: 7, width: 3).fill(Color.candyRed).clipped()
            }
            .frame(width: 4, height: 34)
        }
    }
}

// MARK: - The whole town

struct TownSceneView: View {
    let built: Set<String>
    let townName: String

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                sky(w: w, h: h)

                // Back hill
                Ellipse()
                    .fill(Color(hex: 0x3A281E))
                    .frame(width: w * 1.5, height: h * 0.6)
                    .offset(y: h * 0.36)
                Ellipse()
                    .fill(Color.icing.opacity(0.92))
                    .frame(width: w * 1.6, height: h * 0.4)
                    .offset(y: h * 0.5)

                // Landmarks
                HStack(alignment: .bottom, spacing: w * 0.02) {
                    FactoryBuilding().frame(width: w * 0.3, height: h * 0.42)
                    LibraryBuilding().frame(width: w * 0.24, height: h * 0.46)
                    BankBuilding().frame(width: w * 0.3, height: h * 0.36)
                }
                .offset(y: -h * 0.02)

                if built.contains("pines") {
                    HStack {
                        PineTree()
                        Spacer()
                        PineTree()
                    }
                    .padding(.horizontal, 6)
                    .offset(y: h * 0.04)
                }

                // Houses row
                HStack(alignment: .bottom, spacing: w * 0.012) {
                    ForEach(Building.houses) { b in
                        if built.contains(b.id) {
                            GingerHouseView(kind: b.kind, roof: Color(hex: b.roof))
                                .frame(width: w * 0.145, height: h * (b.kind == .tower || b.kind == .tall ? 0.3 : 0.24))
                        } else {
                            EmptyPlot()
                                .frame(width: w * 0.145, height: h * 0.14)
                        }
                    }
                }
                .frame(maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, h * 0.08)

                if built.contains("lamps") {
                    HStack {
                        CaneLamp()
                        Spacer()
                        CaneLamp()
                        Spacer()
                        CaneLamp()
                    }
                    .padding(.horizontal, w * 0.18)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, h * 0.08)
                }

                if built.contains("rink") {
                    Ellipse()
                        .fill(Color.candyBlue.opacity(0.45))
                        .overlay(Ellipse().strokeBorder(Color.icing, lineWidth: 2))
                        .frame(width: w * 0.3, height: h * 0.06)
                        .frame(maxHeight: .infinity, alignment: .bottom)
                        .padding(.bottom, h * 0.015)
                }

                if built.contains("fence") {
                    HStack(spacing: 5) {
                        ForEach(0..<26, id: \.self) { _ in
                            Capsule().fill(Color(hex: 0x1A0F0A)).frame(width: 4, height: 12)
                        }
                    }
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, 2)
                }
            }
            .frame(width: w, height: h)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
    }

    @ViewBuilder
    private func sky(w: CGFloat, h: CGFloat) -> some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x120B1E), Color(hex: 0x2B1A2E), Color(hex: 0x4A2B22)],
                           startPoint: .top, endPoint: .bottom)
            SnowField(seed: 77, count: 40)
            if built.contains("aurora") {
                AuroraView()
                    .frame(height: h * 0.45)
                    .frame(maxHeight: .infinity, alignment: .top)
            }
            Circle()
                .fill(Color.icing)
                .frame(width: h * 0.13)
                .overlay(Circle().fill(Color(hex: 0x2B1A2E)).frame(width: h * 0.13).offset(x: h * 0.04, y: -h * 0.02))
                .shadow(color: .icing.opacity(0.6), radius: 12)
                .position(x: w * 0.86, y: h * 0.14)
            if built.contains("lanterns") {
                LanternString()
                    .frame(width: w, height: h * 0.16)
                    .position(x: w / 2, y: h * 0.1)
            }
        }
    }
}

struct EmptyPlot: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6)
                .strokeBorder(Color.gingerDark.opacity(0.6), style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
            Image(systemName: "plus")
                .font(.system(size: 10, weight: .heavy))
                .foregroundColor(.gingerDark.opacity(0.7))
        }
    }
}

struct LanternString: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let colors: [Color] = [.gumdrop, .candyRed, .candyMint, .candyPink, .candyBlue]
            ZStack {
                Path { p in
                    p.move(to: CGPoint(x: 0, y: h * 0.2))
                    p.addQuadCurve(to: CGPoint(x: w, y: h * 0.2), control: CGPoint(x: w / 2, y: h * 1.1))
                }
                .stroke(Color.icing.opacity(0.5), lineWidth: 1)
                ForEach(0..<9, id: \.self) { i in
                    let t = CGFloat(i + 1) / 10
                    let x = w * t
                    let y = h * 0.2 * (1 - t) * (1 - t) + h * 1.1 * 2 * t * (1 - t) + h * 0.2 * t * t
                    Capsule()
                        .fill(colors[i % colors.count])
                        .frame(width: 7, height: 10)
                        .shadow(color: colors[i % colors.count], radius: 5)
                        .position(x: x, y: y + 5)
                }
            }
        }
    }
}

struct AuroraView: View {
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 20.0)) { tl in
            let t = tl.date.timeIntervalSinceReferenceDate
            Canvas { ctx, size in
                let colors: [Color] = [.candyMint, .candyPurple, .candyPink]
                for (i, c) in colors.enumerated() {
                    var p = Path()
                    let baseY = size.height * (0.35 + Double(i) * 0.14)
                    p.move(to: CGPoint(x: 0, y: baseY))
                    var x: CGFloat = 0
                    while x <= size.width {
                        let y = baseY + sin(Double(x) / 40 + t * 0.8 + Double(i)) * 10
                        p.addLine(to: CGPoint(x: x, y: y))
                        x += 6
                    }
                    ctx.stroke(p, with: .color(c.opacity(0.35)), style: StrokeStyle(lineWidth: 14, lineCap: .round))
                }
            }
            .blur(radius: 6)
        }
    }
}
