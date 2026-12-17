import SwiftUI

/// Datos que muestra una tarjeta (valor plano: facilita previews y pruebas).
struct MouseCardModel {
    var name: String
    var brand: String
    var experimental: Bool
    var state: MouseState
    var kind: DeviceKind = .mouse
    /// Dispositivo reconocido sin lectura de batería: enlace al issue donde ayudar.
    var helpURL: URL? = nil
    /// Umbral de batería baja de este dispositivo (`nil` = el general).
    var threshold: Int? = nil

    /// Charging per a fresh reading, also without a level ("--"): "Charging" label and bolts. Same
    /// rule as the menu bar's bolt (`MouseState.isChargingNow`).
    var isCharging: Bool { state.isChargingNow }

    /// The level alone would mislead: an old reading ("Asleep · last reading …") or none to have
    /// ("Battery not supported yet"). The menu's rows show the status line then, and VoiceOver reads it.
    var needsStatus: Bool { state.stale || (helpURL != nil && state.percent == nil) }

    /// What VoiceOver reads for the level: the real percentage (not the one counting up) and
    /// whether it's charging.
    var accessibilityLevel: String {
        [state.percent.map { "\($0)%" } ?? L("no reading"), isCharging ? L("charging") : nil]
            .compactMap { $0 }.joined(separator: ", ")
    }

    /// What VoiceOver reads for a device of the menu: the name, the level, `status` (its status
    /// line) when it matters (see `needsStatus`) and whether it's experimental.
    func accessibilityLabel(status: String) -> String {
        [name, accessibilityLevel, needsStatus ? status : nil, experimental ? L("Experimental") : nil]
            .compactMap { $0 }.joined(separator: ", ")
    }
}

/// "HyperX · ⚡ Charging" in green; the bolt breathes while the menu is open.
struct ChargingStatusLine: View {
    let brand: String
    /// Seconds since the menu opened.
    var t: Double?
    /// No breathing (Reduce motion, or `t == nil`).
    var still: Bool

    var body: some View {
        let pulse = MenuCardMotion.boltPulse(t ?? 0, reduced: still)
        HStack(spacing: 4) {
            Text(verbatim: "\(brand) ·").foregroundStyle(.secondary)
            HStack(spacing: 2) {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 9, weight: .bold))
                    .opacity(0.55 + 0.45 * pulse)
                    .shadow(color: .green.opacity(still ? 0 : 0.8 * pulse), radius: 2.5)
                    .accessibilityHidden(true)
                Text(L("Charging")).fontWeight(.semibold)
            }
            .foregroundStyle(.green)
        }
        .font(.system(size: 11))
        .lineLimit(1)
    }
}

extension MouseCardModel {
    /// Green / orange / red by battery level (green while charging, grey without a reading).
    func tint(_ settings: Settings) -> Color {
        guard let p = state.percent else { return .secondary }
        if state.charging == true { return .green }
        switch settings.level(for: p, threshold: threshold) {
        case .critical: return .red
        case .low: return .orange
        case .normal: return .green
        }
    }

    /// Colour of the percentage in the menu: red when critical, orange when low, `nil` otherwise
    /// (also without a reading and while charging, like `tint`).
    func warning(_ settings: Settings) -> Color? {
        guard let p = state.percent, state.charging != true else { return nil }
        switch settings.level(for: p, threshold: threshold) {
        case .critical: return .red
        case .low: return .orange
        case .normal: return nil
        }
    }

    /// The menu's hero reads "Charge first" (when other devices are listed below) only if it has a
    /// level, low or critical, and isn't charging: at 95 % there's nothing to charge first.
    func chargeFirst(_ settings: Settings) -> Bool {
        guard let p = state.percent, !isCharging else { return false }
        return settings.level(for: p, threshold: threshold) != .normal
    }

    /// "AJAZZ · 2 min ago", "AJAZZ · charging", "Asleep · last reading …".
    func statusText(now: Date) -> String {
        if helpURL != nil, state.percent == nil { return L("Battery not supported yet") }
        if isCharging { return L("%@ · charging", brand) }
        guard state.percent != nil, let updated = state.updated else {
            return L("%@ · waiting for a reading…", brand)
        }
        let when: String
        if now.timeIntervalSince(updated) < 60 {
            when = L("just now")
        } else {
            let f = Self.relativeFormatter
            f.locale = AppLanguage.locale
            when = f.localizedString(for: updated, relativeTo: now)
        }
        if state.stale { return L("Asleep · last reading %@", when) }
        return "\(brand) · \(when)"
    }

    private static let relativeFormatter: RelativeDateTimeFormatter = {
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .short
        return f
    }()
}

/// When the menu bar menu opened, `nil` while it's closed. Set by `AppDelegate`; the menu's items
/// time their animation from it.
final class MenuClock: ObservableObject {
    @Published var openedAt: Date?
}

/// Animates a menu item's content from `MenuClock.openedAt`: `content` gets `t` (seconds since the
/// menu opened, `nil` while it's closed) and Reduce motion.
///
/// `TimelineView(.animation)` keeps ticking while the menu tracks events (unlike a default-mode
/// `Timer`). The timeline pauses once item `index` has entered and filled up (while `charging` it
/// keeps going at 30 fps for the bolt) and while the menu is closed.
struct MenuTimeline<Content: View>: View {
    @ObservedObject var clock: MenuClock
    var index = 0
    var charging = false
    @ViewBuilder var content: (_ t: Double?, _ reduced: Bool) -> Content
    /// `openedAt` of the menu opening whose animation already finished.
    @State private var settled: Date?

    var body: some View {
        let openedAt = clock.openedAt
        let reduced = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        let running = (charging || settled != openedAt)
            && MenuCardMotion.needsFrames(elapsed: openedAt.map { Date().timeIntervalSince($0) }, index: index,
                                          charging: charging, reduced: reduced)
        // Full frame rate while entering and filling up; the charging effects are slow enough for 30 fps.
        let interval = settled == openedAt ? 1.0 / 30 : nil
        TimelineView(.animation(minimumInterval: interval, paused: !running)) { context in
            let t = openedAt.map { context.date.timeIntervalSince($0) }
            content(t, reduced)
                .background {
                    // Entrance and fill-up done: pause the timeline (re-evaluates `running`).
                    if let t, t >= MenuCardMotion.end(index) { Color.clear.onAppear { settled = openedAt } }
                }
        }
    }
}

/// Estado vacío cuando no se detecta ningún dispositivo compatible.
struct EmptyStateView: View {
    /// Seconds since the menu opened (it enters like the cards); `nil` = still.
    var t: Double? = nil
    var reduceMotion = false

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 9, style: .continuous).fill(.quaternary)
                Image(systemName: "computermouse").font(.system(size: 19)).foregroundStyle(.secondary)
            }
            .frame(width: 40, height: 40)
            VStack(alignment: .leading, spacing: 3) {
                Text(L("No supported devices")).font(.system(size: 13, weight: .semibold))
                Text(L("Connect the receiver or turn on the mouse or keyboard."))
                    .font(.system(size: 11)).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .frame(width: 330)
        .modifier(Rise(progress: MenuCardMotion.entrance(t ?? 0, reduced: t == nil || reduceMotion)))
    }
}
