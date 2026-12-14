import AppKit
import SwiftUI

/// Navigation state of the main window. Lives in `AppDelegate`, so it survives closing the window.
final class MainRouter: ObservableObject {
    enum Tool: String, CaseIterable, Identifiable {
        case dpi, polling
        var id: String { rawValue }
        var title: String { self == .dpi ? L("Measure DPI") : L("Measure polling rate") }
    }

    @Published var section: MainSection = .devices
    /// Mouse shown in "Mouse configuration" (`DetectedMouse.id`); `nil` = the first one.
    @Published var configurationMouseID: String?
    @Published var tool: Tool = .dpi
    /// Mouse preselected in the measuring tools (`VID:PID`).
    @Published var toolVidPid: String?
    /// Changes on every `open(tool:)` so the tool view restarts with the new preselection.
    @Published private(set) var toolToken = UUID()

    func open(tool: Tool, vidPid: String?) {
        self.tool = tool
        toolVidPid = vidPid
        toolToken = UUID()
        section = .tools
    }

    func configure(mouseID: String) {
        configurationMouseID = mouseID
        section = .configuration
    }
}

/// Callbacks the main window delegates to the app.
struct MainActions {
    var refresh: () -> Void = {}
    var checkForUpdates: () -> Void = {}
    var showUpdate: () -> Void = {}
    var requestNotifications: () -> Void = {}
    var software = SoftwareSettingsActions()
}

/// Main window: sidebar with Devices, Tools, Mouse configuration, Preferences and About.
struct MainView: View {
    @ObservedObject var router: MainRouter
    @ObservedObject var manager: DeviceManager
    @ObservedObject var settings: Settings
    @ObservedObject var tap: EventTapController
    @ObservedObject var updates: UpdateChecker
    var actions: MainActions

    var body: some View {
        NavigationSplitView {
            List(MainSection.allCases, selection: Binding<MainSection?>(
                get: { router.section }, set: { if let s = $0 { router.section = s } })) { section in
                Label(section.title, systemImage: section.symbol).tag(section)
            }
            .navigationSplitViewColumnWidth(min: 210, ideal: 230, max: 280)
        } detail: {
            detail
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: actions.refresh) { Label(L("Refresh now"), systemImage: "arrow.clockwise") }
                    .keyboardShortcut("r")
                    .help(L("Refresh now"))
            }
        }
        .frame(minWidth: 720, minHeight: 480)
    }

    @ViewBuilder private var detail: some View {
        switch router.section {
        case .devices:
            DevicesSection(manager: manager, settings: settings, updates: updates,
                           onConfigure: { router.configure(mouseID: $0.id) }, onShowUpdate: actions.showUpdate)
        case .tools:
            ToolsSection(router: router, settings: settings)
        case .configuration:
            ConfigurationSection(router: router, manager: manager, settings: settings, tap: tap,
                                 actions: actions.software)
        case .preferences:
            PreferencesView(settings: settings, manager: manager, tap: tap, actions: actions.software,
                            updates: updates, onCheckUpdates: actions.checkForUpdates,
                            onRequestNotifications: actions.requestNotifications)
        case .about:
            AboutSection(updates: updates, onCheckUpdates: actions.checkForUpdates)
        }
    }
}

// MARK: - Devices

struct DevicesSection: View {
    @ObservedObject var manager: DeviceManager
    @ObservedObject var settings: Settings
    @ObservedObject var updates: UpdateChecker
    var onConfigure: (DetectedMouse) -> Void
    var onShowUpdate: () -> Void

    var body: some View {
        TimelineView(.periodic(from: .now, by: 30)) { context in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let release = updates.available {
                        UpdateBanner(version: release.version?.description ?? release.tagName, action: onShowUpdate)
                    }
                    if manager.mice.isEmpty {
                        DevicesEmptyState()
                    } else {
                        let groups = DeviceGroups.group(manager.mice)
                        ForEach(groups, id: \.kind) { group in
                            if groups.count > 1 {
                                Label(group.kind.groupTitle, systemImage: group.kind.outlineSymbol)
                                    .font(.headline).foregroundStyle(.secondary)
                            }
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), spacing: 14)], spacing: 14) {
                                ForEach(group.devices) { mouse in
                                    let state = manager.states[mouse.id]
                                    DeviceCardView(model: .init(mouse: mouse, state: state,
                                                                threshold: settings.lowThresholdOverrides[mouse.id]),
                                                   settings: settings, now: context.date) { onConfigure(mouse) }
                                }
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
            }
        }
    }
}

/// Everything a large device card shows (a plain value, so previews can render it without hardware).
struct DeviceCardModel {
    var card: MouseCardModel
    /// "3151:402D · AJAZZ / Rongyuan"
    var detail: String
    var status: DriverStatus

    init(card: MouseCardModel, detail: String, status: DriverStatus) {
        self.card = card
        self.detail = detail
        self.status = status
    }

    init(mouse: DetectedMouse, state: MouseState?, threshold: Int? = nil) {
        let status = mouse.status(state)
        self.init(card: MouseCardModel(name: mouse.displayName(state), brand: mouse.brand,
                                       experimental: status == .experimental, state: state ?? MouseState(),
                                       kind: mouse.kind, helpURL: mouse.helpURL, threshold: threshold),
                  detail: "\(mouse.info.vidPid) · \(mouse.driver.displayName)", status: status)
    }
}

/// Large card for the Devices section: name, big percentage, bar, status and "Configure…".
struct DeviceCardView: View {
    let model: DeviceCardModel
    @ObservedObject var settings: Settings
    var now = Date()
    var onConfigure: () -> Void = {}

    private var card: MouseCardModel { model.card }
    private var tint: Color { card.tint(settings) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 11, style: .continuous).fill(tint.opacity(0.15))
                    Image(systemName: card.kind.symbol).font(.system(size: card.kind == .keyboard ? 19 : 22)).foregroundStyle(tint)
                }
                .frame(width: 46, height: 46)
                VStack(alignment: .leading, spacing: 3) {
                    Text(card.name).font(.system(size: 15, weight: .semibold)).lineLimit(1)
                    Text("\(card.brand) · \(model.detail)")
                        .font(.caption).foregroundStyle(.secondary).lineLimit(1).truncationMode(.tail)
                        .help("\(card.brand) · \(model.detail)")
                }
                Spacer(minLength: 6)
                StatusBadge(status: model.status)
            }

            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(card.state.percent.map { "\($0)%" } ?? "--")
                    .font(.system(size: 34, weight: .bold, design: .rounded).monospacedDigit())
                if card.isCharging {
                    Image(systemName: "bolt.fill").foregroundStyle(.yellow).font(.system(size: 18, weight: .bold))
                }
                Spacer()
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(.quaternary)
                    Capsule().fill(tint).frame(width: geo.size.width * CGFloat(card.state.percent ?? 0) / 100)
                }
            }
            .frame(height: 8)

            HStack {
                Text(card.statusText(now: now)).font(.callout).foregroundStyle(.secondary).lineLimit(1)
                Spacer(minLength: 6)
                if let help = card.helpURL, card.state.percent == nil {
                    // Sin lectura no hay nada que configurar todavía: el botón lleva al issue donde ayudar.
                    Button(L("Help us add it")) { NSWorkspace.shared.open(help) }
                } else {
                    Button(L("Configure…"), action: onConfigure)
                }
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color(nsColor: .controlBackgroundColor)))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Color(nsColor: .separatorColor)))
        .opacity(card.state.stale ? 0.75 : 1)
    }
}

struct StatusBadge: View {
    let status: DriverStatus
    var body: some View {
        let color: Color = status == .verified ? .green : .purple
        Text(status.title)
            .font(.system(size: 10, weight: .semibold))
            .padding(.horizontal, 7).padding(.vertical, 2.5)
            .background(Capsule().fill(color.opacity(0.2)))
            .foregroundStyle(color)
    }
}

struct UpdateBanner: View {
    let version: String
    var action: () -> Void
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "sparkles").foregroundStyle(Color.accentColor)
            Text(L("Update available: v%@", version)).font(.system(size: 13, weight: .semibold))
            Spacer()
            Button(L("View update…"), action: action)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.accentColor.opacity(0.12)))
    }
}

struct DevicesEmptyState: View {
    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 14) {
                Image(systemName: "computermouse")
                Image(systemName: "keyboard")
            }
            .font(.system(size: 36)).foregroundStyle(.tertiary)
            Text(L("No supported devices")).font(.title3.weight(.semibold))
            Text(L("Connect the receiver or turn on the mouse or keyboard.")).foregroundStyle(.secondary)
            Link(L("Device not listed? Report it"), destination: AppLinks.newDevice)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }
}

// MARK: - Tools

struct ToolsSection: View {
    @ObservedObject var router: MainRouter
    @ObservedObject var settings: Settings

    var body: some View {
        VStack(spacing: 0) {
            Picker("", selection: $router.tool) {
                ForEach(MainRouter.Tool.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .frame(maxWidth: 380)
            .padding(.top, 14)
            ScrollView {
                Group {
                    switch router.tool {
                    case .dpi: MeasureDPIView(settings: settings, preselectedVidPid: router.toolVidPid)
                    case .polling: MeasurePollingView(settings: settings, preselectedVidPid: router.toolVidPid)
                    }
                }
                .id(router.toolToken)
                .frame(maxWidth: .infinity)
            }
        }
    }
}

// MARK: - Mouse configuration

struct ConfigurationSection: View {
    @ObservedObject var router: MainRouter
    @ObservedObject var manager: DeviceManager
    @ObservedObject var settings: Settings
    @ObservedObject var tap: EventTapController
    var actions: SoftwareSettingsActions

    private var selected: DetectedMouse? {
        manager.mice.first { $0.id == router.configurationMouseID } ?? manager.mice.first
    }

    var body: some View {
        if let mouse = selected {
            VStack(spacing: 0) {
                if manager.mice.count > 1 {
                    Picker(L("Mouse"), selection: Binding(
                        get: { mouse.id }, set: { router.configurationMouseID = $0 })) {
                        ForEach(manager.mice) { Text($0.displayName(manager.states[$0.id])).tag($0.id) }
                    }
                    .frame(maxWidth: 420)
                    .padding([.horizontal, .top], 16)
                }
                ConfigurationView(mouse: mouse, settings: settings, tap: tap, actions: actions)
                    .id(mouse.id)
            }
        } else {
            DevicesEmptyState()
        }
    }
}

// MARK: - About

struct AboutSection: View {
    @ObservedObject var updates: UpdateChecker
    var onCheckUpdates: () -> Void

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "dev"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                Image(nsImage: NSApp?.applicationIconImage ?? NSImage())
                    .resizable().frame(width: 96, height: 96)
                VStack(spacing: 4) {
                    Text(verbatim: "Cheddar").font(.largeTitle.bold())
                    Text(L("Version %@", version)).foregroundStyle(.secondary)
                    Text(L("Your gaming mouse battery and settings, in the menu bar."))
                        .multilineTextAlignment(.center).foregroundStyle(.secondary)
                }
                HStack(spacing: 10) {
                    Button(L("Check for Updates…"), action: onCheckUpdates).disabled(updates.status == .checking)
                    Link(destination: AppLinks.repository) { Label(L("GitHub"), systemImage: "chevron.left.forwardslash.chevron.right") }
                        .buttonStyle(.bordered)
                    Link(destination: AppLinks.kofi) { Label(L("Support on Ko-fi"), systemImage: "cup.and.saucer.fill") }
                        .buttonStyle(.borderedProminent)
                }
                Form {
                    Section(L("Community testers")) {
                        LabeledContent {
                            Link(destination: AppLinks.github("FCollante")) { Text(verbatim: "@FCollante") }
                        } label: {
                            Text(L("Attack Shark X8 Plus"))
                        }
                        Link(L("Mouse not listed? Report it"), destination: AppLinks.newDevice)
                    }
                    Section {
                        LabeledContent(L("License"), value: "MIT")
                        Text(L("Cheddar is free and open source. It never sends data about you or your mouse."))
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
                .formStyle(.grouped)
                .frame(maxWidth: 520)
                .scrollDisabled(true)
                .frame(height: 230)
            }
            .padding(28)
            .frame(maxWidth: .infinity)
        }
    }
}
