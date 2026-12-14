import ServiceManagement
import SwiftUI

struct PreferencesView: View {
    @ObservedObject var settings: Settings
    @ObservedObject var manager: DeviceManager
    @ObservedObject var tap: EventTapController
    var actions: SoftwareSettingsActions
    @ObservedObject var updates: UpdateChecker
    var onCheckUpdates: () -> Void
    var onRequestNotifications: () -> Void

    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @State private var loginError: String?
    @State private var language = AppLanguage.selected
    private let launchLanguage = AppLanguage.selected

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "dev"
    }

    var body: some View {
        TabView {
            general.tabItem { Label(L("General"), systemImage: "gearshape") }
            SoftwareSettingsView(settings: settings, tap: tap, actions: actions)
                .tabItem { Label(L("Mouse"), systemImage: "computermouse") }
        }
        .padding(.top, 8)
        .frame(minWidth: 480, maxWidth: 640, minHeight: 420)
        .frame(maxWidth: .infinity)
    }

    private var general: some View {
        Form {
            Section {
                if manager.mice.isEmpty {
                    Text(L("No supported device detected.")).foregroundStyle(.secondary)
                }
                ForEach(manager.mice) { mouse in
                    DeviceRow(mouse: mouse, state: manager.states[mouse.id])
                }
                Picker(L("Show in menu bar"), selection: $settings.primaryMouseID) {
                    Text(L("Automatic (lowest battery)")).tag("")
                    ForEach(manager.mice) { Text($0.displayName(manager.states[$0.id])).tag($0.id) }
                }
                Toggle(L("Use experimental drivers"), isOn: $settings.enableExperimental)
            } header: {
                Text(L("Devices"))
            } footer: {
                Text(L("Experimental drivers are based on other projects' documentation and haven't been tested on hardware. They only read the battery and never change the mouse's settings."))
                    .font(.caption).foregroundStyle(.secondary)
            }

            Section(L("General")) {
                Toggle(L("Open at login"), isOn: Binding(
                    get: { launchAtLogin },
                    set: { launchAtLogin = $0; setLaunchAtLogin($0) }))
                if let loginError {
                    Text(loginError).font(.caption).foregroundStyle(.red)
                }
                Toggle(L("⌘Q keeps Cheddar in the menu bar"), isOn: $settings.quitKeepsInMenuBar)
                    .help(L("⌘Q closes the window and Cheddar keeps reading the battery. To quit for real, use Quit Cheddar in the menu bar menu."))
                Toggle(L("Show launch animation"), isOn: $settings.showLaunchAnimation)
                    .help(L("Plays when you open Cheddar yourself, never when it starts at login."))
                Picker(L("Refresh every"), selection: $settings.refreshInterval) {
                    ForEach(Settings.refreshOptions, id: \.seconds) { Text($0.title).tag($0.seconds) }
                }
                Picker(L("Language"), selection: Binding(
                    get: { language },
                    set: { language = $0; AppLanguage.selected = $0 })) {
                    ForEach(AppLanguage.allCases) { Text($0.title).tag($0) }
                }
                if language != launchLanguage {
                    HStack {
                        Text(L("Restart Cheddar to apply the new language.")).font(.caption).foregroundStyle(.secondary)
                        Spacer()
                        Button(L("Restart Cheddar")) { AppRelauncher.relaunch() }
                    }
                }
            }

            Section {
                Picker(L("Dock icon"), selection: $settings.dockIconMode) {
                    ForEach(DockIconMode.allCases) { Text($0.title).tag($0) }
                }
                Toggle(L("Show low battery on the Dock icon"), isOn: $settings.showLowBatteryInDock)
                    .disabled(settings.dockIconMode == .never)
                if settings.dockIconMode == .always { DockPinRow() }
            } header: {
                Text(L("Dock"))
            } footer: {
                Text(L("Closing the window never quits Cheddar: it keeps reading the battery from the menu bar. Use Quit Cheddar to close it."))
                    .font(.caption).foregroundStyle(.secondary)
            }

            Section(L("Menu bar")) {
                Picker(L("Icon style"), selection: $settings.iconStyle) {
                    ForEach(IconStyle.allCases) { Text($0.title).tag($0) }
                }
                Toggle(L("Show percentage"), isOn: $settings.showPercentage)
                    .disabled(settings.iconStyle == .textOnly)
            }

            Section {
                VStack(alignment: .leading) {
                    HStack {
                        Text(L("Low battery threshold"))
                        Spacer()
                        Text("\(settings.lowThreshold)%").monospacedDigit().foregroundStyle(.secondary)
                    }
                    Slider(value: Binding(get: { Double(settings.lowThreshold) },
                                          set: { settings.lowThreshold = Int($0) }),
                           in: 5...50, step: 5)
                }
                Toggle(L("Notify when low"), isOn: Binding(
                    get: { settings.notifyLowBattery },
                    set: { settings.notifyLowBattery = $0; if $0 { onRequestNotifications() } }))
            } header: {
                Text(L("Low battery"))
            } footer: {
                Text(L("Red below the threshold and orange below twice the threshold."))
                    .font(.caption).foregroundStyle(.secondary)
            }

            Section {
                Toggle(L("Check for updates automatically"), isOn: $settings.checkForUpdates)
                LabeledContent(L("Last checked"), value: lastCheckText)
                HStack {
                    Button(L("Check now"), action: onCheckUpdates)
                        .disabled(updates.status == .checking)
                    if updates.status == .checking { ProgressView().controlSize(.small) }
                    Spacer()
                    Text(updateStatusText).font(.caption).foregroundStyle(updateStatusColor)
                }
            } header: {
                Text(L("Updates"))
            } footer: {
                Text(L("Cheddar only connects to api.github.com, once a day, to see if there's a new version. It never sends data about you or your mouse."))
                    .font(.caption).foregroundStyle(.secondary)
            }

        }
        .formStyle(.grouped)
    }

    private var lastCheckText: String {
        guard let date = updates.lastCheck else { return L("Never") }
        return date.formatted(date: .abbreviated, time: .shortened)
    }

    private var updateStatusText: String {
        switch updates.status {
        case .idle: return updates.available.map { L("Available: v%@", $0.version?.description ?? $0.tagName) } ?? ""
        case .checking: return L("Checking…")
        case .upToDate: return L("You're up to date (v%@)", version)
        case .available(let release): return L("Available: v%@", release.version?.description ?? release.tagName)
        case .failed(let message): return message
        }
    }

    private var updateStatusColor: Color {
        switch updates.status {
        case .failed: return .orange
        case .available: return .accentColor
        default: return updates.available == nil ? .secondary : .accentColor
        }
    }

    private func setLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            loginError = nil
        } catch {
            loginError = L("Couldn't change it: %@", error.localizedDescription)
            launchAtLogin = SMAppService.mainApp.status == .enabled
        }
    }
}

private struct DeviceRow: View {
    let mouse: DetectedMouse
    let state: MouseState?

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: mouse.kind.symbol).foregroundStyle(.secondary).frame(width: 20)
            VStack(alignment: .leading, spacing: 2) {
                Text(mouse.displayName(state)).font(.system(size: 13, weight: .medium))
                Text("\(mouse.brand) · \(mouse.info.vidPid) · \(mouse.driver.displayName)")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Text(state?.percent.map { "\($0)%" } ?? "--").monospacedDigit().foregroundStyle(.secondary)
            Text(mouse.status(state).title)
                .font(.system(size: 10, weight: .semibold))
                .padding(.horizontal, 6).padding(.vertical, 2)
                .background(Capsule().fill(mouse.status(state) == .verified ? Color.green.opacity(0.2) : Color.purple.opacity(0.2)))
                .foregroundStyle(mouse.status(state) == .verified ? .green : .purple)
        }
    }
}

enum AppLinks {
    static let repository = URL(string: "https://github.com/Wachitugo/cheddar")!
    static let addingDriver = URL(string: "https://github.com/Wachitugo/cheddar/blob/main/docs/ADDING_A_DRIVER.md")!
    static let newDevice = URL(string: "https://github.com/Wachitugo/cheddar/issues/new?template=new_device.yml")!
    static let kofi = URL(string: "https://ko-fi.com/wachitugo")!
    static func github(_ user: String) -> URL { URL(string: "https://github.com/\(user)")! }
    static let captureProtocol = URL(string: "https://github.com/Wachitugo/cheddar/blob/main/CONTRIBUTING.md#capturar-protocolo")!
}

/// "Keep Cheddar in the Dock": pins or unpins Cheddar in the Dock (so the icon stays after quitting).
/// Only acts when the user clicks; the Dock reloads for about a second.
struct DockPinRow: View {
    @State private var pinned = DockPinStore.isPinned
    @State private var confirm = false

    var body: some View {
        HStack {
            if pinned {
                Label(L("Cheddar is pinned in the Dock"), systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                Spacer()
                Button(L("Remove from Dock")) { confirm = true }
            } else {
                VStack(alignment: .leading, spacing: 2) {
                    Text(L("Keep Cheddar in the Dock"))
                    Text(L("The icon stays in the Dock even after you quit Cheddar."))
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Button(L("Keep in Dock")) { confirm = true }
            }
        }
        .confirmationDialog(pinned ? L("Remove Cheddar from the Dock?") : L("Keep Cheddar in the Dock?"),
                            isPresented: $confirm) {
            Button(pinned ? L("Remove from Dock") : L("Keep in Dock")) {
                if pinned { DockPinStore.unpin() } else { DockPinStore.pin() }
                pinned.toggle()
            }
        } message: {
            Text(L("The Dock will reload for a second."))
        }
    }
}
