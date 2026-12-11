import SwiftUI

enum AppInfo {
    /// Change the app name in one place.
    static let name = "Gingertown"
    static let tagline = "Focus, words & smart money — baked into one sweet town"
}

// MARK: - Palette (gingerbread night)

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >> 8) & 0xFF) / 255
        let b = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: r, green: g, blue: b, opacity: opacity)
    }

    static let night = Color(hex: 0x1E130D)
    static let nightSoft = Color(hex: 0x2B1C14)
    static let nightLine = Color(hex: 0x433023)
    static let ginger = Color(hex: 0xB7703A)
    static let gingerLight = Color(hex: 0xDB9C60)
    static let gingerDark = Color(hex: 0x7E4620)
    static let icing = Color(hex: 0xFFF7EA)
    static let icingDim = Color(hex: 0xFFF7EA, opacity: 0.62)
    static let candyRed = Color(hex: 0xE5484D)
    static let candyMint = Color(hex: 0x3CC7A0)
    static let gumdrop = Color(hex: 0xFFC845)
    static let candyBlue = Color(hex: 0x5AA9F5)
    static let candyPink = Color(hex: 0xFF8FB1)
    static let candyPurple = Color(hex: 0xA78BFA)
}

// MARK: - Type

extension Font {
    /// Serif display face for titles — the signature of Gingertown.
    static func display(_ size: CGFloat, _ weight: Font.Weight = .black) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }

    /// Rounded UI face for everything else.
    static func ui(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}

extension UIFont {
    static func designed(_ design: UIFontDescriptor.SystemDesign, size: CGFloat, weight: UIFont.Weight) -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: weight)
        if let d = base.fontDescriptor.withDesign(design) {
            return UIFont(descriptor: d, size: size)
        }
        return base
    }
}

// MARK: - Textures & shapes

struct SeededRNG: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed &+ 0x9E37_79B9_7F4A_7C15 }
    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

/// Tiny speckles that make flat colour look like baked dough.
struct CrumbTexture: View {
    var seed: UInt64 = 3
    var count: Int = 60
    var color: Color = Color.black.opacity(0.12)

    var body: some View {
        Canvas { ctx, size in
            var rng = SeededRNG(seed: seed)
            for _ in 0..<count {
                let x = Double.random(in: 0...Double(max(1, size.width)), using: &rng)
                let y = Double.random(in: 0...Double(max(1, size.height)), using: &rng)
                let r = Double.random(in: 0.8...2.2, using: &rng)
                ctx.fill(Path(ellipseIn: CGRect(x: x, y: y, width: r * 2, height: r * 1.6)), with: .color(color))
            }
        }
        .allowsHitTesting(false)
    }
}

/// Falling-snow / starfield dots for the night background.
struct SnowField: View {
    var seed: UInt64 = 21
    var count: Int = 70

    var body: some View {
        Canvas { ctx, size in
            var rng = SeededRNG(seed: seed)
            for _ in 0..<count {
                let x = Double.random(in: 0...Double(max(1, size.width)), using: &rng)
                let y = Double.random(in: 0...Double(max(1, size.height)), using: &rng)
                let r = Double.random(in: 0.6...2.0, using: &rng)
                let a = Double.random(in: 0.08...0.35, using: &rng)
                ctx.fill(Path(ellipseIn: CGRect(x: x, y: y, width: r * 2, height: r * 2)),
                         with: .color(Color.icing.opacity(a)))
            }
        }
        .allowsHitTesting(false)
    }
}

/// Diagonal candy-cane stripes.
struct StripesShape: Shape {
    var spacing: CGFloat = 14
    var width: CGFloat = 6

    func path(in rect: CGRect) -> Path {
        var p = Path()
        var x = -rect.height
        while x < rect.width + rect.height {
            p.move(to: CGPoint(x: x, y: rect.maxY))
            p.addLine(to: CGPoint(x: x + width, y: rect.maxY))
            p.addLine(to: CGPoint(x: x + width + rect.height, y: rect.minY))
            p.addLine(to: CGPoint(x: x + rect.height, y: rect.minY))
            p.closeSubpath()
            x += spacing
        }
        return p
    }
}

// MARK: - Background

struct GTBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x140C08), .night, Color(hex: 0x2A1810)],
                           startPoint: .top, endPoint: .bottom)
            SnowField()
        }
        .ignoresSafeArea()
    }
}

extension View {
    /// Standard screen chrome: night background + room for the floating tab bar.
    func gtScreen() -> some View {
        self
            .background(GTBackground())
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 78) }
    }

    func icingBorder(radius: CGFloat = 22, inset: CGFloat = 5, opacity: Double = 0.7) -> some View {
        overlay(
            RoundedRectangle(cornerRadius: max(4, radius - inset), style: .continuous)
                .strokeBorder(Color.icing.opacity(opacity),
                              style: StrokeStyle(lineWidth: 1.6, lineCap: .round, dash: [6, 5]))
                .padding(inset)
                .allowsHitTesting(false)
        )
    }

    func gingerCard(padding: CGFloat = 16) -> some View {
        modifier(CardModifier(style: .ginger, padding: padding))
    }

    func darkCard(padding: CGFloat = 16) -> some View {
        modifier(CardModifier(style: .dark, padding: padding))
    }

    func candyCard(_ color: Color, padding: CGFloat = 16) -> some View {
        modifier(CardModifier(style: .candy(color), padding: padding))
    }
}

enum CardStyle {
    case ginger, dark, candy(Color)
}

struct CardModifier: ViewModifier {
    let style: CardStyle
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .modifier(BorderIfNeeded(style: style))
            .shadow(color: Color.black.opacity(0.35), radius: 10, x: 0, y: 6)
    }

    @ViewBuilder
    private var background: some View {
        switch style {
        case .ginger:
            ZStack {
                LinearGradient(colors: [.gingerLight, .ginger, .gingerDark],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                CrumbTexture()
            }
        case .dark:
            ZStack {
                Color.nightSoft
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(Color.nightLine, lineWidth: 1.5)
            }
        case .candy(let c):
            ZStack {
                LinearGradient(colors: [c.opacity(0.85), c], startPoint: .top, endPoint: .bottom)
                StripesShape(spacing: 22, width: 8).fill(Color.white.opacity(0.08))
            }
        }
    }
}

private struct BorderIfNeeded: ViewModifier {
    let style: CardStyle
    @ViewBuilder
    func body(content: Content) -> some View {
        switch style {
        case .dark: content
        default: content.icingBorder()
        }
    }
}

// MARK: - Buttons

struct CaneButtonStyle: ButtonStyle {
    var color: Color = .candyRed
    var textColor: Color = .icing

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.ui(17, .heavy))
            .foregroundColor(textColor)
            .padding(.vertical, 15)
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity)
            .background(
                ZStack {
                    Capsule().fill(color)
                    StripesShape().fill(Color.white.opacity(0.16)).clipShape(Capsule())
                }
            )
            .overlay(
                Capsule()
                    .strokeBorder(Color.icing.opacity(0.75),
                                  style: StrokeStyle(lineWidth: 1.6, dash: [6, 5]))
                    .padding(4)
            )
            .shadow(color: color.opacity(0.45), radius: configuration.isPressed ? 2 : 10, x: 0, y: configuration.isPressed ? 1 : 6)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

struct ChipButtonStyle: ButtonStyle {
    var color: Color = .gumdrop
    var filled: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.ui(14, .bold))
            .foregroundColor(filled ? .night : color)
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(Capsule().fill(filled ? color : color.opacity(0.14)))
            .overlay(Capsule().strokeBorder(color.opacity(filled ? 0 : 0.5), style: StrokeStyle(lineWidth: 1.2, dash: [4, 3])))
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - Small components

struct GTHeader: View {
    let title: String
    var subtitle: String? = nil
    var color: Color = .icing

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.display(21))
                .foregroundColor(color)
            if let subtitle {
                Text(subtitle)
                    .font(.ui(13))
                    .foregroundColor(color.opacity(0.65))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct Chip: View {
    let icon: String
    let text: String
    var color: Color = .gumdrop

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon).font(.system(size: 12, weight: .bold))
            Text(text).font(.ui(13, .bold)).monospacedDigit()
        }
        .foregroundColor(color)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Capsule().fill(color.opacity(0.15)))
    }
}

struct CrumbsPill: View {
    let amount: Int

    var body: some View {
        HStack(spacing: 6) {
            CookieCoin(size: 20)
            Text("\(amount)")
                .font(.ui(16, .heavy))
                .monospacedDigit()
                .foregroundColor(.icing)
        }
        .padding(.leading, 6)
        .padding(.trailing, 12)
        .padding(.vertical, 5)
        .background(Capsule().fill(Color.nightSoft))
        .overlay(Capsule().strokeBorder(Color.gumdrop.opacity(0.5), lineWidth: 1.2))
    }
}

struct CaneProgress: View {
    var value: Double
    var color: Color = .candyRed
    var height: CGFloat = 12

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width * CGFloat(min(1, max(0, value)))
            ZStack(alignment: .leading) {
                Capsule().fill(Color.black.opacity(0.3))
                ZStack {
                    Capsule().fill(color)
                    StripesShape(spacing: 10, width: 4).fill(Color.white.opacity(0.35))
                }
                .frame(width: max(height, w))
                .clipShape(Capsule())
            }
        }
        .frame(height: height)
    }
}

struct IconTile: View {
    let icon: String
    var color: Color
    var size: CGFloat = 44

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.3, style: .continuous)
                .fill(color.opacity(0.18))
            RoundedRectangle(cornerRadius: size * 0.3, style: .continuous)
                .strokeBorder(color.opacity(0.45), style: StrokeStyle(lineWidth: 1.2, dash: [3, 3]))
            Image(systemName: icon)
                .font(.system(size: size * 0.42, weight: .bold))
                .foregroundColor(color)
        }
        .frame(width: size, height: size)
    }
}

struct EmptyHint: View {
    let title: String
    let text: String
    var pose: GingerPose = .wave

    var body: some View {
        VStack(spacing: 10) {
            GingerPerson(pose: pose)
                .frame(width: 90, height: 110)
            Text(title)
                .font(.display(18))
                .foregroundColor(.icing)
            Text(text)
                .font(.ui(14))
                .foregroundColor(.icingDim)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
    }
}
