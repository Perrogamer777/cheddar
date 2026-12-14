import Foundation

/// How the launch animation is played.
enum SplashMode: Equatable {
    /// No animation (started at login, disabled in Preferences, or `--background`).
    case none
    /// Full animation: scale, cheese fill with a wave, staggered holes and text.
    case full
    /// "Reduce motion" is on: a short fade with everything already in place.
    case reduced
}

/// Facts about the current launch used to decide whether to show the splash.
struct SplashContext: Equatable {
    /// Preferences → General → "Show launch animation".
    var enabled: Bool
    /// The launch Apple Event says the app was opened as a login item.
    var launchedAsLoginItem: Bool
    /// Started with `--background` (useful for scripts and launch agents).
    var backgroundArgument: Bool
    /// Seconds since the Mac booted (`ProcessInfo.systemUptime`).
    var systemUptime: TimeInterval
    /// System Settings → Accessibility → Display → Reduce motion.
    var reduceMotion: Bool
}

/// Pure rules for the launch animation (unit-tested in `Tests/SplashTests.swift`).
enum SplashPolicy {
    /// Login items registered with `SMAppService.mainApp` can't receive arguments and macOS doesn't
    /// always tag their launch event, so as a heuristic a launch in the first two minutes after boot
    /// is treated as "started at login" and stays silent.
    static let loginUptimeThreshold: TimeInterval = 120

    static func mode(for context: SplashContext) -> SplashMode {
        guard context.enabled, !context.launchedAsLoginItem, !context.backgroundArgument,
              context.systemUptime >= loginUptimeThreshold else { return .none }
        return context.reduceMotion ? .reduced : .full
    }

    /// Normal length of the animation when the first reading (or "no mouse") is already known.
    static func targetDuration(_ mode: SplashMode) -> TimeInterval { mode == .reduced ? 0.9 : 1.6 }
    /// Never shorter than this (unless the user skips it with a click or Esc).
    static func minimumDuration(_ mode: SplashMode) -> TimeInterval { mode == .reduced ? 0.7 : 1.2 }
    /// Never longer than this, even if the mouse hasn't answered yet.
    static func maximumDuration(_ mode: SplashMode) -> TimeInterval { mode == .reduced ? 1.4 : 2.0 }
    /// Fade-out at the end.
    static func exitDuration(_ mode: SplashMode) -> TimeInterval { mode == .reduced ? 0.2 : 0.25 }

    /// Whether it's time to start the exit animation.
    /// - Parameters:
    ///   - hasReading: the primary mouse already has a battery reading.
    ///   - expectingReading: there's at least one supported mouse, so a reading may still arrive.
    static func shouldDismiss(mode: SplashMode, elapsed: TimeInterval, hasReading: Bool, expectingReading: Bool) -> Bool {
        if elapsed >= maximumDuration(mode) { return true }
        guard elapsed >= max(minimumDuration(mode), targetDuration(mode)) else { return false }
        // Give a pending reading a little extra time (up to the maximum) so it can be shown.
        return hasReading || !expectingReading
    }
}

/// Easing curves for the splash, computed from the elapsed time so the same frame can be rendered
/// live (`TimelineView`) or offline (README GIF).
enum SplashMath {
    static func clamp(_ x: Double, _ lo: Double = 0, _ hi: Double = 1) -> Double { min(max(x, lo), hi) }

    /// 0…1 progress of `t` inside `[start, start + duration]`.
    static func progress(_ t: Double, start: Double, duration: Double) -> Double {
        duration <= 0 ? (t >= start ? 1 : 0) : clamp((t - start) / duration)
    }

    static func easeOutCubic(_ x: Double) -> Double {
        let p = 1 - clamp(x)
        return 1 - p * p * p
    }

    /// CSS-style cubic Bézier timing curve with control points (x1, y1) and (x2, y2).
    static func cubicBezier(_ x: Double, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double) -> Double {
        let x = clamp(x)
        if x == 0 || x == 1 { return x }
        func bezier(_ t: Double, _ a: Double, _ b: Double) -> Double {
            let u = 1 - t
            return 3 * u * u * t * a + 3 * u * t * t * b + t * t * t
        }
        func slope(_ t: Double, _ a: Double, _ b: Double) -> Double {
            let u = 1 - t
            return 3 * u * u * a + 6 * u * t * (b - a) + 3 * t * t * (1 - b)
        }
        var t = x
        for _ in 0..<8 {  // Newton–Raphson on x(t) = x
            let dx = slope(t, x1, x2)
            if abs(dx) < 1e-6 { break }
            t = clamp(t - (bezier(t, x1, x2) - x) / dx)
        }
        return bezier(t, y1, y2)
    }

    /// Smooth "expo-out" curve used for the cheese fill: fast start, soft landing.
    static func fillCurve(_ x: Double) -> Double { cubicBezier(x, 0.22, 1, 0.36, 1) }

    /// Step response of a damped spring (0 → 1, may overshoot when `damping` < 1).
    /// `response` is the period of the undamped oscillation, like SwiftUI's `.spring(response:)`.
    static func spring(_ t: Double, response: Double, damping: Double) -> Double {
        guard t > 0 else { return 0 }
        let omega = 2 * Double.pi / response
        let zeta = min(damping, 0.999)
        let omegaD = omega * (1 - zeta * zeta).squareRoot()
        let decay = exp(-zeta * omega * t)
        return 1 - decay * (cos(omegaD * t) + zeta * omega / omegaD * sin(omegaD * t))
    }

    /// Displayed percentage while it counts up after a reading arrives.
    static func countUp(_ percent: Int, progress: Double) -> Int {
        Int((Double(percent) * easeOutCubic(progress)).rounded())
    }
}

/// The menu bar menu's cards when the menu opens: the level bar fills up from 0 and the percentage
/// counts up with the splash's curve; while charging, the bolt breathes and a shine runs along the
/// bar. `t` = seconds since the menu opened; `reduced` = Reduce motion (final values, no effects).
enum MenuCardMotion {
    static let fillDuration: TimeInterval = 0.55

    static func fillProgress(_ t: Double, reduced: Bool) -> Double {
        reduced ? 1 : SplashMath.progress(t, start: 0, duration: fillDuration)
    }

    /// Percentage shown while it counts up.
    static func percent(_ percent: Int, t: Double, reduced: Bool) -> Int {
        SplashMath.countUp(percent, progress: fillProgress(t, reduced: reduced))
    }

    /// Filled part (0…1) of the level bar, in step with the count-up.
    static func barFraction(_ percent: Int, t: Double, reduced: Bool) -> Double {
        Double(percent) / 100 * SplashMath.easeOutCubic(fillProgress(t, reduced: reduced))
    }

    /// Charging bolt: a slow breath, 1 → 0 → 1 every 1.6 s (steady 1 with Reduce motion).
    static func boltPulse(_ t: Double, reduced: Bool) -> Double {
        reduced ? 1 : 0.5 + 0.5 * cos(2 * .pi * t / 1.6)
    }

    /// Shine running along the charging bar after the fill-up: its position (0…1 across the filled
    /// part) during a 1.1 s pass every 2.4 s, `nil` between passes and with Reduce motion.
    static func shine(_ t: Double, reduced: Bool) -> Double? {
        guard !reduced, t >= fillDuration else { return nil }
        let cycle = (t - fillDuration).truncatingRemainder(dividingBy: 2.4)
        guard cycle < 1.1 else { return nil }
        return SplashMath.cubicBezier(cycle / 1.1, 0.4, 0, 0.6, 1)
    }

    /// Whether the card still needs frames: during the fill-up and, while charging, as long as the
    /// menu stays open.
    /// - Parameter elapsed: seconds since the menu opened, `nil` while it's closed.
    static func needsFrames(elapsed: Double?, charging: Bool = false, reduced: Bool) -> Bool {
        guard let elapsed, !reduced else { return false }
        return charging || elapsed < fillDuration
    }
}

/// What the splash shows under the tagline.
enum SplashStatus: Equatable {
    /// No supported mouse: just the tagline.
    case none
    /// A supported mouse is connected but hasn't answered yet.
    case searching
    /// First reading of the primary device (`kind` picks the pill's icon).
    case reading(name: String, percent: Int, kind: DeviceKind = .mouse)

    /// Short model name for the splash ("AJAZZ AJ159 Pro" → "AJ159 Pro"). `brand` may list several
    /// brands that share a receiver ("AJAZZ / Attack Shark").
    static func shortName(_ name: String, brand: String) -> String {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        let brands = [brand] + brand.components(separatedBy: "/").map { $0.trimmingCharacters(in: .whitespaces) }
        for candidate in brands where !candidate.isEmpty && trimmed.count > candidate.count + 1 {
            if trimmed.lowercased().hasPrefix(candidate.lowercased() + " ") {
                return String(trimmed.dropFirst(candidate.count + 1))
            }
        }
        return trimmed
    }
}
