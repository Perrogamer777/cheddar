// Renderiza las vistas reales de la app a PNG para el README (sin capturar la pantalla).
// Uso: make previews
import AppKit
import SwiftUI

@main
enum RenderPreviews {
    @MainActor
    static func main() {
        let out = URL(fileURLWithPath: CommandLine.arguments.dropFirst().first ?? "docs/images")
        let settings = Settings(defaults: UserDefaults(suiteName: "previews")!)
        let now = Date()
        func state(_ p: Int, ago: TimeInterval = 20, charging: Bool? = nil, model: String? = nil) -> MouseState {
            MouseState(percent: p, charging: charging, modelName: model, updated: now.addingTimeInterval(-ago))
        }
        let cards: [MouseCardModel] = [
            .init(name: "AJAZZ AJ159 Pro", brand: "AJAZZ", experimental: false, state: state(82)),
            .init(name: "Attack Shark X11", brand: "Attack Shark", experimental: true, state: state(24, ago: 180)),
            .init(name: "Logitech G305", brand: "Logitech", experimental: true,
                  state: state(9, ago: 60 * 6)),
            .init(name: "Keychron K2", brand: "Keychron", experimental: false, state: state(64, ago: 90), kind: .keyboard),
            .init(name: "HyperX Cloud Flight", brand: "HyperX", experimental: false,
                  state: state(47, ago: 30, charging: true), kind: .headset),
        ]

        let menu = MenuMock(cards: cards, settings: settings, now: now)
        save(menu, to: out.appendingPathComponent("menu-preview.png"))
        save(StatusBarMock(), to: out.appendingPathComponent("statusbar-preview.png"))
        let keychronLink = MouseCardModel(name: "Keychron (Link receiver)", brand: "Keychron", experimental: true,
                                          state: MouseState(), kind: .keyboard,
                                          helpURL: URL(string: "https://github.com/Wachitugo/cheddar/issues/2"))
        let devices: [DeviceCardModel] = [
            .init(card: cards[0], detail: "3151:402D · 2.4G 8K receiver", status: .verified),
            .init(card: cards[1], detail: "1D57:FA60 · Attack Shark", status: .experimental),
            .init(card: cards[3], detail: "05AC:024F · macOS battery (Bluetooth)", status: .verified),
            .init(card: keychronLink, detail: "3434:D031 · Keychron (Link receiver)", status: .experimental),
        ]
        save(MainWindowMock(devices: devices, settings: settings, now: now), to: out.appendingPathComponent("mac-main.png"), dark: false)
        save(MainWindowMock(devices: devices, settings: settings, now: now), to: out.appendingPathComponent("mac-main-dark.png"))
        print("✓ Previews in \(out.path)")
    }

    @MainActor
    static func save<V: View>(_ view: V, to url: URL, dark: Bool = true) {
        NSAppearance.current = NSAppearance(named: dark ? .darkAqua : .aqua)
        let renderer = ImageRenderer(content: view.environment(\.colorScheme, dark ? .dark : .light))
        renderer.scale = 2
        guard let image = renderer.nsImage, let tiff = image.tiffRepresentation,
              let png = NSBitmapImageRep(data: tiff)?.representation(using: .png, properties: [:]) else {
            fatalError("Could not render \(url.lastPathComponent)")
        }
        try! png.write(to: url)
    }
}

/// Imita el menú desplegable de macOS en modo oscuro, con el orden de la app (`MenuOrder`): arriba el
/// dispositivo que conviene cargar primero y debajo los demás por nivel.
struct MenuMock: View {
    let cards: [MouseCardModel]
    let settings: Settings
    let now: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let order {
                MenuHeroView(model: card(order.hero), settings: settings, now: now, ranked: !order.rows.isEmpty)
                if !order.rows.isEmpty {
                    divider
                    MenuSectionHeader(title: L("By level"))
                    ForEach(order.rows, id: \.self) { id in
                        MenuDeviceRow(model: card(id), settings: settings, now: now)
                    }
                }
            }
            divider
            row(L("Open Cheddar"), "⌘O")
            row(L("Refresh now"), "⌘R")
            row(L("Measure DPI…"), "⌘D")
            row(L("Preferences…"), "⌘,")
            row(L("Check for Updates…"), "")
            divider
            row(L("Quit Cheddar"), "⌥⌘Q")
        }
        .padding(.vertical, 5)
        .background(RoundedRectangle(cornerRadius: 11, style: .continuous).fill(Color(white: 0.17)))
        .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).strokeBorder(Color.white.opacity(0.12)))
        .padding(24)
        .background(LinearGradient(colors: [Color(red: 0.13, green: 0.15, blue: 0.22), Color(red: 0.06, green: 0.07, blue: 0.1)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing))
        .foregroundStyle(.white)
    }

    /// The cards' positions as ids.
    private var order: (hero: String, rows: [String])? {
        MenuOrder.arrange(cards.enumerated().map { (id: String($0.offset), percent: $0.element.state.percent,
                                                    charging: $0.element.isCharging) })
    }

    private func card(_ id: String) -> MouseCardModel { cards[Int(id)!] }

    private var divider: some View {
        Rectangle().fill(Color.white.opacity(0.1)).frame(height: 1).padding(.horizontal, 14).padding(.vertical, 5)
    }

    /// The actions, without icons, like the app's.
    private func row(_ title: String, _ shortcut: String) -> some View {
        HStack(spacing: 8) {
            Text(title)
            Spacer()
            Text(shortcut).foregroundStyle(.secondary)
        }
        .font(.system(size: 13))
        .padding(.horizontal, 14).padding(.vertical, 4)
    }
}

/// Imita la barra de menú con el ítem de Cheddar: la rueda de queso (normal, baja, crítica y
/// cargando) y el símbolo del sistema.
struct StatusBarMock: View {
    var body: some View {
        HStack(spacing: 28) {
            item(StatusIcon.wheel(percent: 82), "82%", .white)
            item(StatusIcon.wheel(percent: 24), "24%", .white)
            item(StatusIcon.wheel(percent: 9, color: .systemRed), "9%", .red)
            item(StatusIcon.withChargingBolt(StatusIcon.wheel(percent: 47, kind: .headset)), "47%", .white)
            item(StatusIcon.symbol(), "82%", .white)
        }
        .padding(.horizontal, 22).padding(.vertical, 7)
        .background(Color(white: 0.12))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .padding(16)
        .background(Color(red: 0.06, green: 0.07, blue: 0.1))
    }

    private func item(_ image: NSImage?, _ text: String, _ color: Color) -> some View {
        HStack(spacing: 4) {
            if let image {
                Image(nsImage: image).renderingMode(image.isTemplate ? .template : .original)
            }
            Text(text).font(.system(size: 13, weight: .medium).monospacedDigit()).fixedSize()
        }
        .foregroundStyle(color)
    }
}

/// Main window (sidebar + Devices). `NavigationSplitView` and `List` don't render offscreen, so the
/// chrome is drawn here; the cards are the app's real `DeviceCardView`.
struct MainWindowMock: View {
    let devices: [DeviceCardModel]
    let settings: Settings
    let now: Date
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 8) {
                    ForEach([Color.red, .yellow, .green], id: \.self) { Circle().fill($0).frame(width: 12, height: 12) }
                }
                .padding(.leading, 4).padding(.bottom, 22)
                ForEach(MainSection.allCases) { section in
                    let selected = section == .devices
                    Label(section.title, systemImage: section.symbol)
                        .font(.system(size: 13))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 10).padding(.vertical, 7)
                        .background(RoundedRectangle(cornerRadius: 7).fill(selected ? Color.accentColor : .clear))
                        .foregroundStyle(selected ? Color.white : Color.primary)
                }
                Spacer()
            }
            .padding(14)
            .frame(width: 230)
            .background(scheme == .dark ? Color(white: 0.16) : Color(white: 0.93))

            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(verbatim: "Cheddar").font(.system(size: 13, weight: .bold))
                        Text(MainSection.devices.title).font(.system(size: 11)).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "arrow.clockwise").font(.system(size: 14, weight: .medium)).foregroundStyle(.secondary)
                }
                ForEach(DeviceKind.allCases.filter { kind in devices.contains { $0.card.kind == kind } }, id: \.self) { kind in
                    VStack(alignment: .leading, spacing: 10) {
                        Label(kind.groupTitle, systemImage: kind.outlineSymbol)
                            .font(.headline).foregroundStyle(.secondary)
                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
                            ForEach(Array(devices.filter { $0.card.kind == kind }.enumerated()), id: \.offset) { _, device in
                                DeviceCardView(model: device, settings: settings, now: now)
                            }
                        }
                    }
                }
                Spacer()
            }
            .padding(20)
            .frame(maxWidth: .infinity)
            .background(scheme == .dark ? Color(white: 0.12) : Color.white)
        }
        .frame(width: 980, height: 620)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Color.primary.opacity(0.12)))
        .padding(28)
        .background(LinearGradient(colors: [Color(red: 0.13, green: 0.15, blue: 0.22), Color(red: 0.06, green: 0.07, blue: 0.1)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing))
    }
}
