import AppKit
import SwiftUI

/// Content of the launch animation. Every value is derived from the elapsed time `t`, so the same
/// view renders live (inside a `TimelineView`) and offline for the README GIF.
struct SplashView: View {
    /// Seconds since the splash appeared.
    let t: Double
    let mode: SplashMode
    let status: SplashStatus
    /// Elapsed time when the first reading arrived (starts the count-up).
    var readingTime: Double?
    /// Elapsed time when the exit animation started.
    var exitStart: Double?
    /// `false` when rendering offline: `NSVisualEffectView` can't be captured by `ImageRenderer`.
    var liveMaterial = true
    /// Apply the fade in/out to the content itself (offline renders). Live, the window's alpha fades.
    var fadeContent = false

    static let size = CGSize(width: 360, height: 260)

    private var reduced: Bool { mode == .reduced }

    var body: some View {
        VStack(spacing: 0) {
            CheddarIconView(t: t, reduced: reduced)
                .frame(width: 104, height: 104)
                .padding(.bottom, 16)

            Text(verbatim: "Cheddar")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .modifier(Rise(t: t, delay: 0.30, reduced: reduced))

            Text(L("Your mouse battery, always in sight"))
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.62))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .padding(.top, 4)
                .modifier(Rise(t: t, delay: 0.42, reduced: reduced))

            statusLine
                .frame(height: 20)
                .padding(.top, 12)
        }
        .padding(.horizontal, 24)
        .frame(width: Self.size.width, height: Self.size.height)
        .background(background)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(.white.opacity(0.10), lineWidth: 1))
        .scaleEffect(scale)
        .opacity(fadeContent ? contentOpacity : 1)
        .environment(\.colorScheme, .dark)
        .accessibilityElement(children: .combine)
    }

    // MARK: Status line

    @ViewBuilder private var statusLine: some View {
        let visible = reduced ? 1 : SplashMath.easeOutCubic(SplashMath.progress(t, start: 0.6, duration: 0.35))
        switch status {
        case .none:
            Color.clear
        case .searching:
            HStack(spacing: 6) {
                LoadingDots(t: t, reduced: reduced)
                Text(L("Looking for your mouse…"))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.55))
            }
            .opacity(visible)
        case .reading(let name, let percent, let kind):
            let start = max(readingTime ?? 0, 0.6)
            let count = reduced ? 1 : SplashMath.progress(t, start: start, duration: 0.45)
            HStack(spacing: 6) {
                Image(systemName: kind.symbol)
                    .font(.system(size: kind == .keyboard ? 9.5 : 11))
                    .foregroundStyle(Cheese.top)
                Text(verbatim: "\(name) · \(SplashMath.countUp(percent, progress: count))%")
                    .font(.system(size: 13, weight: .semibold).monospacedDigit())
                    .foregroundStyle(.white.opacity(0.9))
            }
            .padding(.horizontal, 10).padding(.vertical, 3)
            .background(Capsule().fill(.white.opacity(0.08)))
            .opacity(min(visible, reduced ? 1 : SplashMath.easeOutCubic(count * 2)))
            .offset(y: reduced ? 0 : 4 * (1 - SplashMath.easeOutCubic(count)))
        }
    }

    // MARK: Background, scale and fades

    @ViewBuilder private var background: some View {
        if liveMaterial {
            VisualEffectBackground(material: .hudWindow)
        } else {
            LinearGradient(colors: [Color(white: 0.17), Color(white: 0.11)], startPoint: .top, endPoint: .bottom)
        }
    }

    private var exitProgress: Double {
        guard let exitStart else { return 0 }
        return SplashMath.progress(t, start: exitStart, duration: SplashPolicy.exitDuration(mode))
    }

    private var scale: Double {
        let appear = reduced ? 1 : 0.94 + 0.06 * SplashMath.spring(t, response: 0.45, damping: 0.78)
        let exit = reduced ? 1 : 1 + 0.03 * SplashMath.easeOutCubic(exitProgress)
        return appear * exit
    }

    private var contentOpacity: Double {
        let fadeIn = SplashMath.easeOutCubic(SplashMath.progress(t, start: 0, duration: reduced ? 0.25 : 0.22))
        return fadeIn * (1 - exitProgress)
    }
}

/// Fade in and slide up 8 pt as `progress` goes 0 → 1: the splash's title and tagline, the menu cards
/// (`MenuCardMotion.entrance`).
struct Rise: ViewModifier {
    let progress: Double

    func body(content: Content) -> some View {
        content.opacity(progress).offset(y: 8 * (1 - progress))
    }
}

extension Rise {
    /// Splash: 0.45 s from `delay`.
    init(t: Double, delay: Double, reduced: Bool) {
        self.init(progress: reduced ? 1 : SplashMath.rise(t, delay: delay))
    }
}

/// Three dots that pulse one after another while the first reading is pending.
private struct LoadingDots: View {
    let t: Double
    let reduced: Bool

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<3) { i in
                Circle()
                    .fill(Cheese.top)
                    .frame(width: 4, height: 4)
                    .opacity(reduced ? 0.7 : 0.35 + 0.65 * max(0, sin(t * 6 - Double(i) * 0.9)))
            }
        }
    }
}

// MARK: - Icon

enum Cheese {
    static let top = Color(red: 1.0, green: 0.784, blue: 0.239)      // #FFC83D
    static let bottom = Color(red: 1.0, green: 0.690, blue: 0.125)   // #FFB020
    static let hole = Color(red: 0.85, green: 0.50, blue: 0.08).opacity(0.55)
}

/// The Cheddar app icon (dark squircle + mouse outline), with the "cheese" filling up.
struct CheddarIconView: View {
    let t: Double
    let reduced: Bool

    /// Final level of the cheese inside the mouse, like the app icon.
    static let finalLevel = 0.6
    /// Holes: x, y (0…1 from the bottom of the final cheese level), radius (× inner width), delay.
    private static let holes: [(x: Double, y: Double, r: Double, delay: Double)] = [
        (0.30, 0.62, 0.11, 0.55), (0.66, 0.36, 0.14, 0.66), (0.40, 0.18, 0.08, 0.76), (0.76, 0.78, 0.07, 0.86),
    ]

    private var level: Double {
        reduced ? Self.finalLevel : Self.finalLevel * SplashMath.fillCurve(SplashMath.progress(t, start: 0.15, duration: 0.9))
    }

    var body: some View {
        GeometryReader { geo in
            let s = min(geo.size.width, geo.size.height)
            let u = s / 824  // the icon's squircle is 824 units wide (see scripts/make-icon.swift)
            let mouse = CGSize(width: 330 * u, height: 520 * u)
            let inner = CGSize(width: mouse.width - 124 * u, height: mouse.height - 124 * u)
            ZStack {
                RoundedRectangle(cornerRadius: 185 * u, style: .continuous)
                    .fill(LinearGradient(colors: [Color(red: 0.20, green: 0.22, blue: 0.27), Color(red: 0.06, green: 0.07, blue: 0.09)],
                                         startPoint: .top, endPoint: .bottom))
                    .overlay(
                        RoundedRectangle(cornerRadius: 185 * u, style: .continuous)
                            .fill(LinearGradient(colors: [.white.opacity(0.10), .clear], startPoint: .top, endPoint: .center)))
                    .shadow(color: .black.opacity(0.35), radius: 8 * s / 104, y: 4 * s / 104)

                ZStack(alignment: .top) {
                    RoundedRectangle(cornerRadius: mouse.width / 2, style: .continuous)
                        .stroke(Color(white: 0.92), lineWidth: 34 * u)
                    Capsule()
                        .fill(Color(white: 0.92))
                        .frame(width: 34 * u, height: 90 * u)
                        .offset(y: 85 * u)
                    cheese(inner: inner)
                        .frame(width: inner.width, height: inner.height)
                        .offset(y: 62 * u)
                }
                .frame(width: mouse.width, height: mouse.height)
                .offset(y: 10 * u)
            }
            .frame(width: s, height: s)
        }
    }

    private func cheese(inner: CGSize) -> some View {
        let shape = CheeseFill(level: level, phase: t * 4.2, amplitude: reduced ? 0 : inner.height * 0.03)
        return ZStack {
            shape.fill(LinearGradient(colors: [Cheese.top, Cheese.bottom], startPoint: .top, endPoint: .bottom))
            ForEach(Array(Self.holes.enumerated()), id: \.offset) { _, hole in
                let pop = reduced ? 1 : max(0, SplashMath.spring(t - hole.delay, response: 0.35, damping: 0.55))
                let r = hole.r * inner.width
                let levelHeight = inner.height * Self.finalLevel
                Circle()
                    .fill(Cheese.hole)
                    .frame(width: r * 2, height: r * 2)
                    .scaleEffect(pop)
                    .position(x: hole.x * inner.width, y: inner.height - hole.y * levelHeight)
            }
            .mask(shape)
        }
        .clipShape(RoundedRectangle(cornerRadius: inner.width / 2, style: .continuous))
    }
}

/// Cheese rising from the bottom, with a gentle wave on its surface.
struct CheeseFill: Shape {
    var level: Double
    var phase: Double
    var amplitude: Double

    var animatableData: Double {
        get { level }
        set { level = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard level > 0.001 else { return path }
        let surface = rect.maxY - rect.height * level
        // Calm the wave when the level is very low so it doesn't poke through the bottom.
        let amp = amplitude * min(1, level * 6)
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        let steps = 24
        for i in 0...steps {
            let x = rect.minX + rect.width * Double(i) / Double(steps)
            let y = surface + amp * sin(Double(i) / Double(steps) * 2 * .pi * 1.1 + phase)
            path.addLine(to: CGPoint(x: x, y: y))
        }
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// `NSVisualEffectView` behind the splash (blurs the desktop, like a HUD).
struct VisualEffectBackground: NSViewRepresentable {
    var material: NSVisualEffectView.Material

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = .behindWindow
        view.state = .active
        return view
    }

    func updateNSView(_ view: NSVisualEffectView, context: Context) {
        view.material = material
    }
}
