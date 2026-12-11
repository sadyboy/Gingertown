import SwiftUI

// Every illustration in Gingertown is drawn in code.

// MARK: - Ginny, the gingerbread mascot

enum GingerPose {
    case idle, wave, cheer, sleepy
}

struct GingerPerson: View {
    var pose: GingerPose = .idle
    var animated: Bool = true

    var body: some View {
        if animated {
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { tl in
                GingerCanvas(pose: pose, time: tl.date.timeIntervalSinceReferenceDate)
            }
        } else {
            GingerCanvas(pose: pose, time: 0)
        }
    }
}

private struct GingerCanvas: View {
    let pose: GingerPose
    let time: Double

    var body: some View {
        Canvas { context, size in
            let s = min(size.width / 100, size.height / 120)
            var ctx = context
            ctx.translateBy(x: (size.width - 100 * s) / 2, y: (size.height - 120 * s) / 2)
            ctx.scaleBy(x: s, y: s)

            let bob = CGFloat(sin(time * 2.2) * 1.5)
            let swing = sin(time * 6) * 14
            var leftArm = 55.0
            var rightArm = -55.0
            switch pose {
            case .idle: break
            case .wave: rightArm = -150 + swing
            case .cheer:
                leftArm = 150 + swing * 0.5
                rightArm = -150 - swing * 0.5
            case .sleepy:
                leftArm = 25
                rightArm = -25
            }

            func limb(_ anchor: CGPoint, _ degrees: Double, _ width: CGFloat, _ length: CGFloat) -> (Path, Path) {
                let t = CGAffineTransform(translationX: anchor.x, y: anchor.y)
                    .rotated(by: CGFloat(degrees * Double.pi / 180))
                let rect = CGRect(x: -width / 2, y: -width / 2, width: width, height: length + width / 2)
                let shape = Path(roundedRect: rect, cornerRadius: width / 2).applying(t)
                var zig = Path()
                let y0 = length - 5
                zig.move(to: CGPoint(x: -width / 2 + 2.5, y: y0))
                for i in 1...4 {
                    let x = -width / 2 + 2.5 + (width - 5) * CGFloat(i) / 4
                    zig.addLine(to: CGPoint(x: x, y: y0 + (i % 2 == 0 ? 0 : 3)))
                }
                return (shape, zig.applying(t))
            }

            let la = limb(CGPoint(x: 35, y: 50 + bob), leftArm, 15, 30)
            let ra = limb(CGPoint(x: 65, y: 50 + bob), rightArm, 15, 30)
            let ll = limb(CGPoint(x: 41, y: 80 + bob), 14, 17, 28)
            let rl = limb(CGPoint(x: 59, y: 80 + bob), -14, 17, 28)

            var dough = Path()
            dough.addEllipse(in: CGRect(x: 30, y: 6 + bob, width: 40, height: 40))
            dough.addRoundedRect(in: CGRect(x: 30, y: 40 + bob, width: 40, height: 46),
                                 cornerSize: CGSize(width: 16, height: 16))
            for p in [la.0, ra.0, ll.0, rl.0] { dough.addPath(p) }

            ctx.fill(dough.applying(CGAffineTransform(translationX: 0, y: 2.5)), with: .color(Color.gingerDark))
            ctx.fill(dough, with: .color(Color.ginger))

            let icingStroke = StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round)
            for z in [la.1, ra.1, ll.1, rl.1] {
                ctx.stroke(z, with: .color(Color.icing), style: icingStroke)
            }

            // Face
            if pose == .sleepy {
                for x in [43.0, 57.0] {
                    var e = Path()
                    e.addArc(center: CGPoint(x: x, y: 22 + bob), radius: 3.2,
                             startAngle: .degrees(20), endAngle: .degrees(160), clockwise: false)
                    ctx.stroke(e, with: .color(Color.icing), style: icingStroke)
                }
            } else {
                for x in [43.0, 57.0] {
                    ctx.fill(Path(ellipseIn: CGRect(x: x - 2.8, y: 19.5 + bob, width: 5.6, height: 6.2)),
                             with: .color(Color.icing))
                }
            }
            var smile = Path()
            let smileR: CGFloat = pose == .cheer ? 8 : 7
            smile.addArc(center: CGPoint(x: 50, y: 27 + bob), radius: smileR,
                         startAngle: .degrees(25), endAngle: .degrees(155), clockwise: false)
            ctx.stroke(smile, with: .color(Color.icing), style: icingStroke)
            for x in [37.0, 63.0] {
                ctx.fill(Path(ellipseIn: CGRect(x: x - 3.5, y: 28 + bob, width: 7, height: 5)),
                         with: .color(Color.candyPink.opacity(0.55)))
            }

            // Gumdrop buttons
            let buttons: [(CGFloat, Color)] = [(53, .candyRed), (64, .candyMint), (75, .gumdrop)]
            for (y, color) in buttons {
                ctx.fill(Path(ellipseIn: CGRect(x: 46.5, y: y - 3.5 + bob, width: 7, height: 7)), with: .color(color))
                ctx.fill(Path(ellipseIn: CGRect(x: 48, y: y - 2.5 + bob, width: 2.2, height: 2.2)),
                         with: .color(Color.white.opacity(0.7)))
            }

            if pose == .sleepy {
                let z = ctx.resolve(Text("z").font(.system(size: 12, weight: .heavy, design: .rounded)).foregroundColor(.icing))
                ctx.draw(z, at: CGPoint(x: 78, y: 12 + bob * 2))
            }
        }
    }
}

// MARK: - Lollipops & jars

struct LollipopView: View {
    var color: Color
    var melt: Double = 0
    var seed: Double = 0

    var body: some View {
        Canvas { ctx, size in
            let w = size.width
            let h = size.height
            let r = min(w, h * 0.62) / 2 * 0.95
            let c = CGPoint(x: w / 2, y: r + 2)
            let m = CGFloat(min(1, max(0, melt)))

            ctx.fill(Path(roundedRect: CGRect(x: w / 2 - r * 0.09, y: c.y, width: r * 0.18, height: max(0, h - c.y)),
                          cornerRadius: r * 0.09),
                     with: .color(Color.icing.opacity(0.92)))

            if m > 0 {
                let offsets: [CGFloat] = [-0.5, 0.15, 0.55]
                let lengths: [CGFloat] = [1, 0.7, 0.85]
                for i in 0..<3 {
                    let len = r * (0.3 + 0.9 * m) * lengths[i]
                    let rect = CGRect(x: c.x + offsets[i] * r - r * 0.11, y: c.y, width: r * 0.22, height: len)
                    ctx.fill(Path(roundedRect: rect, cornerRadius: r * 0.11), with: .color(color.opacity(0.9)))
                }
            }

            let squash = 1 - 0.14 * m
            let disc = CGRect(x: c.x - r, y: c.y - r * squash, width: r * 2, height: r * 2 * squash)
            ctx.fill(Path(ellipseIn: disc), with: .color(color))

            var spiral = Path()
            let turns = 2.6
            for i in 0...120 {
                let f = Double(i) / 120
                let a = f * turns * 2 * Double.pi + seed
                let rr = Double(r) * 0.88 * f
                let pt = CGPoint(x: Double(c.x) + cos(a) * rr, y: Double(c.y) + sin(a) * rr * Double(squash))
                if i == 0 { spiral.move(to: pt) } else { spiral.addLine(to: pt) }
            }
            ctx.stroke(spiral, with: .color(Color.white.opacity(0.5)),
                       style: StrokeStyle(lineWidth: r * 0.17, lineCap: .round))
            ctx.fill(Path(ellipseIn: CGRect(x: c.x - r * 0.6, y: c.y - r * 0.72 * squash, width: r * 0.5, height: r * 0.3)),
                     with: .color(Color.white.opacity(0.35)))
        }
    }
}

struct CandyJarView: View {
    var color: Color
    var count: Int
    var melted: Double = 0

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let shown = min(5, max(0, count))
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: w * 0.22, style: .continuous)
                    .fill(Color.icing.opacity(0.07))
                    .frame(height: h * 0.86)

                ZStack {
                    ForEach(0..<shown, id: \.self) { i in
                        let angle = Double(i - shown / 2) * 14
                        LollipopView(color: i % 2 == 0 ? color : color.opacity(0.75),
                                     melt: i == 0 ? melted : melted * 0.5,
                                     seed: Double(i) * 1.7)
                            .frame(width: w * 0.36, height: h * 0.62)
                            .rotationEffect(.degrees(angle), anchor: .bottom)
                            .offset(x: CGFloat(i - shown / 2) * w * 0.1, y: -h * 0.06)
                    }
                }
                .frame(height: h * 0.86, alignment: .bottom)

                RoundedRectangle(cornerRadius: w * 0.22, style: .continuous)
                    .strokeBorder(Color.icing.opacity(0.55), lineWidth: 2)
                    .frame(height: h * 0.86)
                Capsule()
                    .fill(Color.icing.opacity(0.35))
                    .frame(width: w * 0.06, height: h * 0.4)
                    .offset(x: -w * 0.33, y: -h * 0.3)

                VStack(spacing: 0) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 6).fill(color)
                        StripesShape(spacing: 9, width: 3).fill(Color.white.opacity(0.3))
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                    }
                    .frame(width: w * 0.78, height: h * 0.12)
                    Spacer()
                }
            }
        }
    }
}

// MARK: - Coins, gears

struct CookieCoin: View {
    var size: CGFloat = 24

    var body: some View {
        ZStack {
            Circle().fill(Color.gingerDark)
            Circle().fill(Color.gingerLight).padding(size * 0.08)
            Circle()
                .strokeBorder(Color.icing.opacity(0.85), style: StrokeStyle(lineWidth: max(1, size * 0.06), dash: [size * 0.12, size * 0.1]))
                .padding(size * 0.16)
            Circle().fill(Color.gingerDark).frame(width: size * 0.16).offset(x: -size * 0.1, y: -size * 0.06)
            Circle().fill(Color.gingerDark).frame(width: size * 0.12).offset(x: size * 0.12, y: size * 0.04)
            Circle().fill(Color.gingerDark).frame(width: size * 0.1).offset(x: -size * 0.02, y: size * 0.14)
        }
        .frame(width: size, height: size)
    }
}

struct GearShape: Shape {
    var teeth: Int = 8

    func path(in rect: CGRect) -> Path {
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let outer = min(rect.width, rect.height) / 2
        let inner = outer * 0.76
        var p = Path()
        let n = teeth * 2
        for i in 0..<n {
            let a0 = Double(i) / Double(n) * 2 * Double.pi
            let a1 = Double(i + 1) / Double(n) * 2 * Double.pi
            let r = i % 2 == 0 ? outer : inner
            let p0 = CGPoint(x: c.x + CGFloat(cos(a0)) * r, y: c.y + CGFloat(sin(a0)) * r)
            let p1 = CGPoint(x: c.x + CGFloat(cos(a1)) * r, y: c.y + CGFloat(sin(a1)) * r)
            if i == 0 { p.move(to: p0) } else { p.addLine(to: p0) }
            p.addLine(to: p1)
        }
        p.closeSubpath()
        p.addEllipse(in: CGRect(x: c.x - outer * 0.3, y: c.y - outer * 0.3, width: outer * 0.6, height: outer * 0.6))
        return p
    }
}

struct SpinningGear: View {
    var color: Color = .icing
    var teeth: Int = 8
    var speed: Double = 40
    var running: Bool = true

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: !running)) { tl in
            GearShape(teeth: teeth)
                .fill(color, style: FillStyle(eoFill: true))
                .rotationEffect(.degrees(tl.date.timeIntervalSinceReferenceDate * speed))
        }
    }
}

// MARK: - Factory conveyor

struct ConveyorView: View {
    var running: Bool
    var produced: Int

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: !running)) { tl in
            let t = tl.date.timeIntervalSinceReferenceDate
            Canvas { ctx, size in
                let beltY = size.height * 0.62
                let beltH = size.height * 0.16
                ctx.fill(Path(roundedRect: CGRect(x: 6, y: beltY, width: size.width - 12, height: beltH),
                              cornerRadius: beltH / 2),
                         with: .color(Color(hex: 0x3A2A20)))

                let spacing: CGFloat = 46
                let offset = running ? CGFloat((t * 28).truncatingRemainder(dividingBy: Double(spacing))) : 0
                var x = -spacing + offset
                while x < size.width + spacing {
                    let tick = Path(CGRect(x: x, y: beltY + beltH * 0.45, width: 10, height: 2))
                    ctx.fill(tick, with: .color(Color.icing.opacity(0.25)))
                    x += spacing / 2
                }

                let rollerCount = 7
                for i in 0..<rollerCount {
                    let cx = 20 + (size.width - 40) * CGFloat(i) / CGFloat(rollerCount - 1)
                    let rr = beltH * 0.42
                    ctx.fill(Path(ellipseIn: CGRect(x: cx - rr, y: beltY + beltH + 2, width: rr * 2, height: rr * 2)),
                             with: .color(Color.nightLine))
                }

                var cx = -spacing + offset
                var index = 0
                while cx < size.width + spacing {
                    let r: CGFloat = 15
                    let cy = beltY - r + 2
                    let cookie = CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)
                    ctx.fill(Path(ellipseIn: cookie.offsetBy(dx: 0, dy: 2)), with: .color(Color.gingerDark))
                    ctx.fill(Path(ellipseIn: cookie), with: .color(Color.gingerLight))
                    let iced = cx > size.width * 0.55
                    if iced {
                        ctx.stroke(Path(ellipseIn: cookie.insetBy(dx: 4, dy: 4)), with: .color(Color.icing),
                                   style: StrokeStyle(lineWidth: 2, dash: [4, 3]))
                        let colors: [Color] = [.candyRed, .candyMint, .gumdrop, .candyBlue]
                        ctx.fill(Path(ellipseIn: CGRect(x: cx - 3, y: cy - 3, width: 6, height: 6)),
                                 with: .color(colors[index % colors.count]))
                    } else {
                        for d in [(-5.0, -3.0), (4.0, 2.0), (-1.0, 6.0)] {
                            ctx.fill(Path(ellipseIn: CGRect(x: cx + CGFloat(d.0) - 2, y: cy + CGFloat(d.1) - 2, width: 4, height: 4)),
                                     with: .color(Color.gingerDark))
                        }
                    }
                    cx += spacing
                    index += 1
                }
            }
        }
    }
}
