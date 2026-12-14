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

    /// Charging per a fresh reading, also without a level ("--"): "Charging" label, bolts and the
    /// bar's shine. Same rule as the menu bar's bolt (`MouseState.isChargingNow`).
    var isCharging: Bool { state.isChargingNow }

    /// What VoiceOver reads for the level: the real percentage (not the one counting up) and
    /// whether it's charging.
    var accessibilityLevel: String {
        [state.percent.map { "\($0)%" } ?? L("no reading"), isCharging ? L("charging") : nil]
            .compactMap { $0 }.joined(separator: ", ")
    }
}

/// Tarjeta de un mouse en el menú: nombre, marca, porcentaje, barra y estado.
struct MenuCardView: View {
    let model: MouseCardModel
    @ObservedObject var settings: Settings
    var now: Date = Date()
    /// Status line, computed once outside the animation timeline (`nil` = from `now`).
    var status: String? = nil
    /// Seconds since the menu opened (the card enters and its level fills up, see `MenuCardMotion`);
    /// `nil` = still.
    var t: Double? = nil
    /// Reduce motion: final values right away.
    var reduceMotion = false
    /// Position in the menu: the cards enter one after another.
    var index = 0
    /// Si no es nil se muestra el botón "Configurar…".
    var onConfigure: (() -> Void)?

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 9, style: .continuous).fill(.quaternary)
                Image(systemName: model.kind.symbol).font(.system(size: model.kind == .keyboard ? 16 : 19)).foregroundStyle(tint)
                if model.isCharging {
                    Image(systemName: "bolt.fill").font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.yellow).offset(x: 12, y: 12)
                }
            }
            .frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: 5) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(model.name).font(.system(size: 13, weight: .semibold)).lineLimit(1)
                    if model.experimental {
                        Text(L("Experimental"))
                            .font(.system(size: 9, weight: .semibold))
                            .padding(.horizontal, 5).padding(.vertical, 1.5)
                            .background(Capsule().fill(Color.purple.opacity(0.22)))
                            .foregroundStyle(.purple)
                    }
                    Spacer(minLength: 4)
                    Text(model.state.percent.map { "\(MenuCardMotion.percent($0, t: t ?? 0, index: index, reduced: still))%" } ?? "--")
                        .font(.system(size: 13, weight: .semibold).monospacedDigit())
                        .accessibilityLabel(model.accessibilityLevel)
                }
                GeometryReader { geo in
                    let fill = geo.size.width * MenuCardMotion.barFraction(model.state.percent ?? 0, t: t ?? 0, index: index, reduced: still)
                    ZStack(alignment: .leading) {
                        Capsule().fill(.quaternary)
                        Capsule().fill(tint)
                            .frame(width: fill)
                            .overlay(alignment: .leading) {
                                if model.isCharging, let x = MenuCardMotion.shine(t ?? 0, index: index, reduced: still) {
                                    LinearGradient(colors: [.white.opacity(0), .white.opacity(0.55), .white.opacity(0)],
                                                   startPoint: .leading, endPoint: .trailing)
                                        .frame(width: 30)
                                        .offset(x: -30 + (fill + 30) * x)
                                }
                            }
                            .clipShape(Capsule())
                    }
                }
                .frame(height: 5)
                HStack {
                    if model.isCharging {
                        chargingStatus
                    } else {
                        Text(statusText).font(.system(size: 11)).foregroundStyle(.secondary)
                            .lineLimit(1).minimumScaleFactor(0.85).truncationMode(.tail)
                            .help(statusText)
                    }
                    Spacer(minLength: 4)
                    if let onConfigure {
                        Text(L("Configure…"))
                            .font(.system(size: 11, weight: .medium))
                            .fixedSize()
                            .layoutPriority(1)
                            .foregroundStyle(Color.accentColor)
                            .contentShape(Rectangle())
                            .onTapGesture(perform: onConfigure)
                            .accessibilityAddTraits(.isButton)
                    }
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .frame(width: 330)
        .modifier(Rise(progress: MenuCardMotion.entrance(t ?? 0, index: index, reduced: still)))
    }

    private var tint: Color { model.tint(settings) }
    private var statusText: String { status ?? model.statusText(now: now) }
    private var still: Bool { t == nil || reduceMotion }

    /// "HyperX · ⚡ Charging" in green; the bolt breathes while the menu is open.
    private var chargingStatus: some View {
        let pulse = MenuCardMotion.boltPulse(t ?? 0, reduced: still)
        return HStack(spacing: 4) {
            Text(verbatim: "\(model.brand) ·").foregroundStyle(.secondary)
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
        .help(statusText)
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

/// When the menu bar menu opened, `nil` while it's closed. Set by `AppDelegate`; the cards time
/// their animation from it.
final class MenuClock: ObservableObject {
    @Published var openedAt: Date?
}

/// Tarjeta enlazada a un mouse del `DeviceManager` (se actualiza sola mientras el menú está abierto).
struct LiveMouseCard: View {
    @ObservedObject var manager: DeviceManager
    @ObservedObject var settings: Settings
    @ObservedObject var clock: MenuClock
    let mouseID: String
    /// Position in the menu: the cards enter one after another.
    var index = 0
    var onConfigure: (DetectedMouse) -> Void = { _ in }

    var body: some View {
        if let mouse = manager.mice.first(where: { $0.id == mouseID }) {
            let state = manager.states[mouse.id]
            let model = MouseCardModel(name: mouse.displayName(state), brand: mouse.brand,
                                       experimental: mouse.status(state) == .experimental,
                                       state: state ?? MouseState(), kind: mouse.kind, helpURL: mouse.helpURL,
                                       threshold: settings.lowThresholdOverrides[mouse.id])
            // Once per update, not on every animation frame.
            let status = model.statusText(now: Date())
            MenuTimeline(clock: clock, index: index, charging: model.isCharging) { t, reduced in
                MenuCardView(model: model, settings: settings, status: status, t: t, reduceMotion: reduced,
                             index: index, onConfigure: { onConfigure(mouse) })
            }
        }
    }
}

/// Animates a menu item's content from `MenuClock.openedAt`: `content` gets `t` (seconds since the
/// menu opened, `nil` while it's closed) and Reduce motion.
///
/// `TimelineView(.animation)` keeps ticking while the menu tracks events (unlike a default-mode
/// `Timer`). The timeline pauses once item `index` has entered and filled up (while `charging` it
/// keeps going at 30 fps for the bolt and the shine) and while the menu is closed.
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
