import SwiftUI

/// Ventana de configuración por dispositivo.
///
/// - **Ajustes de Cheddar**: por software, funcionan con cualquier mouse.
/// - **Hardware** (Rendimiento, Botones, Iluminación, Energía): se guardan en el propio mouse y
///   requieren el protocolo del fabricante; se muestran deshabilitados hasta verificarlo.
struct ConfigurationView: View {
    let mouse: DetectedMouse
    @ObservedObject var settings: Settings
    @ObservedObject var tap: EventTapController
    var actions: SoftwareSettingsActions
    @State private var config: MouseConfig?

    private var capabilities: Set<MouseCapability> { mouse.capabilities }
    private var vidPid: String { mouse.info.vidPid }

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            TabView {
                if mouse.kind == .mouse {
                    SoftwareSettingsView(settings: settings, tap: tap, actions: actions, vidPid: vidPid)
                        .tabItem { Label(L("Cheddar settings"), systemImage: "slider.horizontal.3") }
                }
                BatteryAlertView(deviceID: mouse.id, kind: mouse.kind, settings: settings)
                    .tabItem { Label(L("Battery"), systemImage: "battery.75percent") }
                if mouse.kind == .mouse {
                    tab(L("Performance"), symbol: "speedometer",
                        [.dpiStages, .pollingRate, .liftOffDistance, .motionSync, .angleSnapping, .rippleControl])
                    tab(L("Buttons"), symbol: "computermouse", [.buttonRemap, .debounce, .profiles])
                    tab(L("Lighting"), symbol: "lightbulb", [.rgb])
                    tab(L("Power"), symbol: "bolt", [.sleepTimer])
                }
            }
            .padding(16)
        }
        .frame(minWidth: 520, minHeight: 420)
        .task {
            guard let driver = mouse.driver as? any ConfigurableDriver else { return }
            let info = mouse.info
            config = await Task.detached { driver.readConfig(info) }.value
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: mouse.kind.symbol).font(.system(size: 24)).foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: 2) {
                Text(mouse.name).font(.headline)
                Text("\(mouse.brand) · \(vidPid) · \(mouse.driver.displayName)")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(16)
    }

    private func tab(_ title: String, symbol: String, _ items: [MouseCapability]) -> some View {
        Form {
            Section {
                ForEach(items) { capability in
                    if capabilities.contains(capability) {
                        HStack {
                            Text(capability.title)
                            Spacer()
                            Text(value(for: capability)).foregroundStyle(.secondary)
                        }
                    } else {
                        HardwareRow(capability: capability,
                                    documented: mouse.driver.documentedCapabilities.contains(capability),
                                    measured: measured(capability),
                                    measure: measureAction(capability))
                    }
                }
            } header: {
                Text(L("Mouse settings (hardware)"))
            } footer: {
                Text(L("These settings are stored in the mouse's memory and need the manufacturer's protocol. Cheddar never sends write commands that haven't been verified on real hardware, so your mouse can't be misconfigured. Meanwhile, check the “Cheddar settings” tab."))
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .tabItem { Label(title, systemImage: symbol) }
    }

    private func measured(_ capability: MouseCapability) -> String? {
        switch capability {
        case .dpiStages: return settings.measuredDPI[vidPid].map { L("Measured DPI: %@", "\($0)") }
        case .pollingRate: return settings.measuredPollingHz[vidPid].map { L("Measured polling: %@ Hz", "\($0)") }
        default: return nil
        }
    }

    private func measureAction(_ capability: MouseCapability) -> (() -> Void)? {
        switch capability {
        case .dpiStages: return { actions.measureDPI(vidPid) }
        case .pollingRate: return { actions.measurePolling(vidPid) }
        default: return nil
        }
    }

    private func value(for capability: MouseCapability) -> String {
        guard let config else { return "…" }
        switch capability {
        case .dpiStages: return config.dpiStages.map { $0.map(String.init).joined(separator: " / ") } ?? "—"
        case .pollingRate: return config.pollingRateHz.map { "\($0) Hz" } ?? "—"
        case .liftOffDistance: return config.liftOffDistanceMM.map { "\($0) mm" } ?? "—"
        case .debounce: return config.debounceMs.map { "\($0) ms" } ?? "—"
        case .sleepTimer: return config.sleepTimerSeconds.map { "\($0) s" } ?? "—"
        case .angleSnapping: return config.angleSnapping.map { $0 ? L("On") : L("Off") } ?? "—"
        case .rippleControl: return config.rippleControl.map { $0 ? L("On") : L("Off") } ?? "—"
        case .motionSync: return config.motionSync.map { $0 ? L("On") : L("Off") } ?? "—"
        case .profiles: return config.activeProfile.map { L("Profile %@", "\($0 + 1)") } ?? "—"
        case .buttonRemap: return config.buttons.map { L("%@ buttons", "\($0.count)") } ?? "—"
        case .rgb: return config.rgb?.effect.rawValue ?? "—"
        }
    }
}

/// Fila de un ajuste de hardware no disponible: explica por qué y cómo ayudar.
private struct HardwareRow: View {
    let capability: MouseCapability
    let documented: Bool
    let measured: String?
    let measure: (() -> Void)?

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text(capability.title)
                Text(L("Requires the manufacturer's protocol") + " · "
                     + (documented ? L("Documented protocol, unverified") : L("No protocol for this model")))
                    .font(.caption).foregroundStyle(.secondary)
                Link(L("Help enable it"), destination: AppLinks.captureProtocol).font(.caption)
            }
            Spacer()
            if let measure {
                VStack(alignment: .trailing, spacing: 4) {
                    if let measured { Text(measured).font(.callout.monospacedDigit()).foregroundStyle(.secondary) }
                    Button(L("Measure"), action: measure).controlSize(.small)
                }
            } else {
                Image(systemName: documented ? "doc.text.magnifyingglass" : "lock")
                    .foregroundStyle(.tertiary)
            }
        }
    }
}

/// Aviso de batería baja de un dispositivo: el umbral general o uno propio.
struct BatteryAlertView: View {
    let deviceID: String
    let kind: DeviceKind
    @ObservedObject var settings: Settings

    private var custom: Binding<Bool> {
        Binding(get: { settings.lowThresholdOverrides[deviceID] != nil },
                set: { settings.lowThresholdOverrides[deviceID] = $0 ? settings.lowThreshold : nil })
    }

    private var value: Binding<Int> {
        Binding(get: { settings.lowThresholdOverrides[deviceID] ?? settings.lowThreshold },
                set: { settings.lowThresholdOverrides[deviceID] = min(50, max(5, $0)) })
    }

    var body: some View {
        Form {
            Section {
                Toggle(L("Custom low battery threshold for this device"), isOn: custom)
                if custom.wrappedValue {
                    Stepper(value: value, in: 5...50, step: 5) {
                        HStack {
                            Text(L("Low battery threshold"))
                            Spacer()
                            Text("\(value.wrappedValue)%").monospacedDigit().foregroundStyle(.secondary)
                        }
                    }
                } else {
                    LabeledContent(L("Low battery threshold"), value: L("General (%@)", "\(settings.lowThreshold)%"))
                }
            } footer: {
                Text(L("Used for the low battery notice, the red and orange colors and the Dock badge."))
                    .font(.caption).foregroundStyle(.secondary)
            }
            if kind != .mouse {
                Section {
                    Text(kind == .headset ? L("Cheddar only reads the battery of headsets. It never changes their settings.")
                                          : L("Cheddar only reads the battery of keyboards. It never changes their settings."))
                        .font(.callout).foregroundStyle(.secondary)
                }
            }
        }
        .formStyle(.grouped)
    }
}
