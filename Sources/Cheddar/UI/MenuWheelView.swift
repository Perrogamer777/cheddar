import SwiftUI

/// What's left of the cheddar wheel is the battery that's left: a wheel cut down to `fraction`
/// (0…1, clockwise from 12 o'clock) over a dashed outline of the whole wheel. `nil` = no reading,
/// only the outline. `detailed` (the menu's hero): a shaded paste with holes.
struct CheeseWheel: View {
    var fraction: Double?
    var size: CGFloat
    var detailed = false

    static let rind = Color(red: 0.608, green: 0.204, blue: 0.094)        // #9B3418
    static let pasteLight = Color(red: 1.0, green: 0.773, blue: 0.290)    // #FFC54A
    static let pasteDark = Color(red: 0.937, green: 0.604, blue: 0.063)   // #EF9A10
    static let hole = Color(red: 0.851, green: 0.541, blue: 0.047)        // #D98A0C

    var body: some View {
        // The paste is the same wedge at 0.86 × the radius.
        let inset = size * 0.07
        ZStack {
            Circle().strokeBorder(Color.primary.opacity(0.14),
                                  style: StrokeStyle(lineWidth: 1, dash: detailed ? [3, 3] : [2, 2]))
            if let fraction, fraction > 0 {
                WheelWedge(fraction: fraction).fill(Self.rind)
                ZStack {
                    if detailed {
                        RadialGradient(colors: [Self.pasteLight, Self.pasteDark], center: UnitPoint(x: 0.35, y: 0.3),
                                       startRadius: 0, endRadius: (size - 2 * inset) * 0.75)
                        WheelHoles().fill(Self.hole)
                    } else {
                        Cheese.bottom   // #FFB020
                    }
                }
                .clipShape(WheelWedge(fraction: fraction))
                .padding(inset)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Pie sector from 12 o'clock, clockwise through `fraction` × 360°.
struct WheelWedge: Shape {
    var fraction: Double

    func path(in rect: CGRect) -> Path {
        let f = min(max(fraction, 0), 1)
        let r = min(rect.width, rect.height) / 2
        let center = CGPoint(x: rect.midX, y: rect.midY)
        guard f < 1 else { return Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: 2 * r, height: 2 * r)) }
        var path = Path()
        path.move(to: center)
        // y points down: increasing angles from -90° (12 o'clock) run clockwise on screen.
        path.addArc(center: center, radius: r, startAngle: .degrees(-90), endAngle: .degrees(-90 + 360 * f),
                    clockwise: false)
        path.closeSubpath()
        return path
    }
}

/// The hero wheel's holes, at fixed spots of the paste (unit coordinates: x, y, radius).
private struct WheelHoles: Shape {
    static let spots: [(x: CGFloat, y: CGFloat, r: CGFloat)] = [
        (0.66, 0.26, 0.075), (0.80, 0.56, 0.055), (0.56, 0.78, 0.085), (0.24, 0.66, 0.06), (0.30, 0.30, 0.05),
    ]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        for spot in Self.spots {
            let r = spot.r * rect.width
            path.addEllipse(in: CGRect(x: rect.minX + spot.x * rect.width - r, y: rect.minY + spot.y * rect.height - r,
                                       width: 2 * r, height: 2 * r))
        }
        return path
    }
}

/// Top of the menu: the device to charge first (see `MenuOrder`), with a big wheel, its name, the
/// percentage and the status line.
struct MenuHeroView: View {
    let model: MouseCardModel
    @ObservedObject var settings: Settings
    var now = Date()
    /// Status line, computed once outside the animation timeline (`nil` = from `now`).
    var status: String? = nil
    /// Other devices are listed below: it reads "Charge first" (when its level is low, see
    /// `MouseCardModel.chargeFirst`).
    var ranked = false
    /// Seconds since the menu opened (it enters and its wheel fills up, see `MenuCardMotion`); `nil` = still.
    var t: Double? = nil
    var reduceMotion = false
    /// Position in the menu: the items enter one after another.
    var index = 0
    var onConfigure: () -> Void = {}

    var body: some View {
        HStack(spacing: 14) {
            CheeseWheel(fraction: model.state.percent.map { MenuCardMotion.barFraction($0, t: t ?? 0, index: index, reduced: still) },
                        size: 88, detailed: true)
            VStack(alignment: .leading, spacing: 2) {
                Text(label).font(.system(size: 11)).foregroundStyle(.secondary)
                // Never cut: a long name wraps onto as many lines as it needs and the item grows.
                Text(model.name).font(.system(size: 14, weight: .medium))
                    .lineLimit(nil).fixedSize(horizontal: false, vertical: true)
                Text(model.state.percent.map { "\(MenuCardMotion.percent($0, t: t ?? 0, index: index, reduced: still))%" } ?? "--")
                    .font(.system(size: 28, weight: .medium).monospacedDigit())
                    .foregroundStyle(model.warning(settings) ?? .primary)
                Group {
                    if model.experimental {
                        // "Experimental" only if it fits: the status line comes first.
                        ViewThatFits(in: .horizontal) {
                            HStack(spacing: 4) {
                                meta.fixedSize()
                                Text(verbatim: "·")
                                Text(L("Experimental")).fixedSize()
                            }
                            meta
                        }
                    } else {
                        meta
                    }
                }
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .help(statusText)
            }
            // The column reaches the padding (a trailing Spacer would also take 14 pt of spacing).
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(width: 330)
        .modifier(MenuDeviceButton(label: model.accessibilityLabel(status: statusText), action: onConfigure))
        .modifier(Rise(progress: MenuCardMotion.entrance(t ?? 0, index: index, reduced: still)))
    }

    /// The status line, or "HyperX · ⚡ Charging" while charging.
    @ViewBuilder private var meta: some View {
        if model.isCharging {
            ChargingStatusLine(brand: model.brand, t: t, still: still)
        } else {
            Text(statusText).lineLimit(1)
        }
    }

    private var label: String {
        ranked && model.chargeFirst(settings) ? L("Charge first") : model.kind.title
    }
    private var statusText: String { status ?? model.statusText(now: now) }
    private var still: Bool { t == nil || reduceMotion }
}

/// One of the other devices, by level: a small wheel, the name and the percentage. Asleep or
/// unsupported, the status goes under the name and an old reading is dimmed.
struct MenuDeviceRow: View {
    let model: MouseCardModel
    @ObservedObject var settings: Settings
    var now = Date()
    /// Status line for the tooltip and, when it matters, under the name (`nil` = from `now`).
    var status: String? = nil
    /// Seconds since the menu opened; `nil` = still.
    var t: Double? = nil
    var reduceMotion = false
    /// Position in the menu: the items enter one after another.
    var index = 1
    var onConfigure: () -> Void = {}

    var body: some View {
        // A wrapped name keeps the wheel, the bolt and the percentage on its first line.
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            CheeseWheel(fraction: model.state.percent.map { MenuCardMotion.barFraction($0, t: t ?? 0, index: index, reduced: still) },
                        size: 16)
                .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + Self.firstLineMiddle }
                .opacity(dimming)
            VStack(alignment: .leading, spacing: 0) {
                // Never cut: a long name wraps onto as many lines as it needs and the row grows.
                Text(model.name).font(.system(size: 13))
                    .lineLimit(nil).fixedSize(horizontal: false, vertical: true)
                if model.needsStatus {
                    Text(statusText).font(.system(size: 11)).foregroundStyle(.secondary).lineLimit(1)
                }
            }
            .padding(.leading, 8)
            Spacer(minLength: 8)
            if model.isCharging {
                Image(systemName: "bolt").font(.system(size: 11)).foregroundStyle(.green)
                    .padding(.trailing, 3).accessibilityHidden(true)
            }
            // Fits "100%": the bolts line up in a column.
            Text(model.state.percent.map { "\(MenuCardMotion.percent($0, t: t ?? 0, index: index, reduced: still))%" } ?? "--")
                .font(.system(size: 12).monospacedDigit())
                .foregroundStyle(model.warning(settings) ?? .secondary)
                .frame(minWidth: 32, alignment: .trailing)
                .opacity(dimming)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 5)
        .frame(width: 330)
        .frame(minHeight: 28)
        .help(statusText)
        .modifier(MenuDeviceButton(label: model.accessibilityLabel(status: statusText), action: onConfigure))
        .modifier(Rise(progress: MenuCardMotion.entrance(t ?? 0, index: index, reduced: still)))
    }

    private var statusText: String { status ?? model.statusText(now: now) }
    /// An old reading is dimmed, like the menu bar's icon.
    private var dimming: Double { model.state.stale ? 0.6 : 1 }
    private var still: Bool { t == nil || reduceMotion }

    /// How far above the baseline the middle of the name's first line sits: the wheel centers on
    /// it, as it did on a one-line row.
    private static let firstLineMiddle: CGFloat = {
        let font = NSFont.systemFont(ofSize: 13)
        return (font.ascender + font.descender) / 2
    }()
}

/// "By level", above the rows, aligned with their names.
struct MenuSectionHeader: View {
    let title: String
    var t: Double? = nil
    var reduceMotion = false
    /// Enters with the first row.
    var index = 1

    var body: some View {
        Text(title)
            .font(.system(size: 11))
            .foregroundStyle(.secondary)
            .padding(.leading, 38)
            .padding(.top, 2)
            .padding(.bottom, 1)
            .frame(width: 330, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
            .modifier(Rise(progress: MenuCardMotion.entrance(t ?? 0, index: index, reduced: t == nil || reduceMotion)))
    }
}

/// The hero and the rows are buttons: a click opens their configuration, hovering shows a subtle
/// rounded highlight inset like the menu's own.
private struct MenuDeviceButton: ViewModifier {
    let label: String
    let action: () -> Void
    @State private var hovering = false

    func body(content: Content) -> some View {
        content
            .background {
                if hovering {
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(Color.primary.opacity(0.08))
                        .padding(.horizontal, 5)
                }
            }
            .contentShape(Rectangle())
            .onHover { hovering = $0 }
            .onTapGesture(perform: action)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(label)
            .accessibilityAddTraits(.isButton)
            .accessibilityHint(L("Configure…"))
            .accessibilityAction(.default, action)
    }
}

/// A device of the menu bar menu bound to `DeviceManager`: its level and charging update while the
/// menu is open (the order is fixed when it opens, see `MenuOrder`).
struct LiveMenuDevice: View {
    @ObservedObject var manager: DeviceManager
    @ObservedObject var settings: Settings
    @ObservedObject var clock: MenuClock
    let mouseID: String
    /// Position in the menu (the hero is 0): the items enter one after another.
    var index = 0
    /// The big item on top (`MenuHeroView`); otherwise a row (`MenuDeviceRow`).
    var hero = false
    /// Other devices are listed below the hero.
    var ranked = false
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
            // Only the hero's bolt breathes: the rows stop ticking once they've filled up.
            MenuTimeline(clock: clock, index: index, charging: hero && model.isCharging) { t, reduced in
                if hero {
                    MenuHeroView(model: model, settings: settings, status: status, ranked: ranked, t: t,
                                 reduceMotion: reduced, index: index, onConfigure: { onConfigure(mouse) })
                } else {
                    MenuDeviceRow(model: model, settings: settings, status: status, t: t, reduceMotion: reduced,
                                  index: index, onConfigure: { onConfigure(mouse) })
                }
            }
        }
    }
}
