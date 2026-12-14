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

    /// `Rise` (fade in + slide up) progress: 0 before `delay`, then easeOutCubic up to 1.
    static func rise(_ t: Double, delay: Double, duration: Double = 0.45) -> Double {
        easeOutCubic(progress(t, start: delay, duration: duration))
    }
}

/// The menu bar menu's devices when the menu opens: each item fades in and slides up (`Rise`), one
/// after another, while its cheese wheel fills up from 0 (`barFraction`) and the percentage counts
/// up; while charging, the bolt breathes. `t` = seconds since the menu opened, `index` = the item's
/// position in the menu; `reduced` = Reduce motion (final values, no effects).
enum MenuCardMotion {
    /// `openedAt` is stamped in `menuNeedsUpdate`, before the system fades the menu window in: wait
    /// for it to be on screen.
    static let startDelay: TimeInterval = 0.15
    /// Each card starts this much after the one above it.
    static let stagger: TimeInterval = 0.06
    /// Card fade-in and slide-up.
    static let entranceDuration: TimeInterval = 0.45
    /// Level bar fill-up and count-up.
    static let fillDuration: TimeInterval = 0.95

    /// When card `index` starts entering and filling up.
    static func start(_ index: Int) -> Double { startDelay + Double(max(index, 0)) * stagger }
    /// When card `index` is done (entrance and fill-up): from here it's still unless charging.
    static func end(_ index: Int) -> Double { start(index) + max(entranceDuration, fillDuration) }

    /// Card entrance, 0…1: its opacity, and how far it has slid up.
    static func entrance(_ t: Double, index: Int = 0, reduced: Bool) -> Double {
        reduced ? 1 : SplashMath.rise(t, delay: start(index), duration: entranceDuration)
    }

    /// Gentle, overshoot-free ease-out (CSS `ease`): soft start, long landing, so the bar is still
    /// moving once the card is fully visible.
    static func fillEase(_ x: Double) -> Double { SplashMath.cubicBezier(x, 0.25, 0.1, 0.25, 1) }

    /// Eased fill-up progress, 0…1.
    static func fillProgress(_ t: Double, index: Int = 0, reduced: Bool) -> Double {
        reduced ? 1 : fillEase(SplashMath.progress(t, start: start(index), duration: fillDuration))
    }

    /// Percentage shown while it counts up.
    static func percent(_ percent: Int, t: Double, index: Int = 0, reduced: Bool) -> Int {
        Int((Double(percent) * fillProgress(t, index: index, reduced: reduced)).rounded())
    }

    /// Filled part (0…1) of the level bar, in step with the count-up.
    static func barFraction(_ percent: Int, t: Double, index: Int = 0, reduced: Bool) -> Double {
        Double(percent) / 100 * fillProgress(t, index: index, reduced: reduced)
    }

    /// Charging bolt: a slow breath, 1 → 0 → 1 every 1.6 s (steady 1 with Reduce motion).
    static func boltPulse(_ t: Double, reduced: Bool) -> Double {
        reduced ? 1 : 0.5 + 0.5 * cos(2 * .pi * t / 1.6)
    }

    /// Shine running along the charging bar of `MenuCardView` (the README previews) after the
    /// fill-up: its position (0…1 across the filled part) during a 1.1 s pass every 2.4 s, `nil`
    /// between passes and with Reduce motion.
    static func shine(_ t: Double, index: Int = 0, reduced: Bool) -> Double? {
        guard !reduced, t >= end(index) else { return nil }
        let cycle = (t - end(index)).truncatingRemainder(dividingBy: 2.4)
        guard cycle < 1.1 else { return nil }
        return SplashMath.cubicBezier(cycle / 1.1, 0.4, 0, 0.6, 1)
    }

    /// Whether the card still needs frames: during its entrance and fill-up and, while charging, as
    /// long as the menu stays open.
    /// - Parameter elapsed: seconds since the menu opened, `nil` while it's closed.
    static func needsFrames(elapsed: Double?, index: Int = 0, charging: Bool = false, reduced: Bool) -> Bool {
        guard let elapsed, !reduced else { return false }
        return charging || elapsed < end(index)
    }
}

/// Order of the devices in the menu bar menu, fixed when it opens (the levels keep updating): on
/// top the device to charge first, then the rest by level.
enum MenuOrder {
    typealias Device = (id: String, percent: Int?, charging: Bool)

    /// - Returns: `nil` without devices. `hero`: the first one with a level, not charging and the
    ///   lowest percent, in that order of priority. `rows`: the rest by percent, lowest first, the
    ///   ones without a level last. Ties keep the order of `devices`.
    static func arrange(_ devices: [Device]) -> (hero: String, rows: [String])? {
        let indexed = devices.enumerated().map { (index: $0.offset, device: $0.element) }
        func heroRank(_ e: (index: Int, device: Device)) -> [Int] {
            [e.device.percent == nil ? 1 : 0, e.device.charging ? 1 : 0, e.device.percent ?? 0, e.index]
        }
        guard let hero = indexed.min(by: { heroRank($0).lexicographicallyPrecedes(heroRank($1)) }) else { return nil }
        func rowRank(_ e: (index: Int, device: Device)) -> [Int] {
            [e.device.percent == nil ? 1 : 0, e.device.percent ?? 0, e.index]
        }
        let rows = indexed.filter { $0.index != hero.index }
            .sorted { rowRank($0).lexicographicallyPrecedes(rowRank($1)) }
        return (hero.device.id, rows.map(\.device.id))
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
