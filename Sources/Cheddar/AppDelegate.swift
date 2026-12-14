import AppKit
import Combine
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate, NSWindowDelegate {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let settings = Settings.shared
    private lazy var manager = DeviceManager(includeExperimental: settings.enableExperimental)
    private let notifier = Notifier()
    private var timer: Timer?
    private var mainWindow: NSWindow?
    private let router = MainRouter()
    private let pointer = PointerController()
    private let tap = EventTapController()
    private lazy var softwareActions = SoftwareSettingsActions(
        measureDPI: { [weak self] in self?.openTool(.dpi, vidPid: $0) },
        measurePolling: { [weak self] in self?.openTool(.polling, vidPid: $0) },
        reset: { [weak self] in self?.resetSoftwareSettings() })
    private var cancellables = Set<AnyCancellable>()
    private let updates = UpdateChecker()
    private var updateTimer: Timer?
    private var updateWindow: NSWindow?
    private var splash: SplashController?
    /// Silent launches (login item, `--background`) ignore the "reopen" event LaunchServices may
    /// send right after launching, so the window doesn't pop up at login.
    private var ignoreReopenUntil = Date.distantPast
    /// Set by "Quit Cheddar" in the menu bar menu: that one always really quits.
    private var reallyQuit = false
    /// Log out, restart or shut down in progress.
    private var poweringOff = false
    private var quitHint: NSPopover?
    /// When the menu bar menu opened: the devices' wheels fill up from that moment.
    private let menuClock = MenuClock()

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Read before anything else: the launch Apple Event is only available during this call.
        let launchedAsLoginItem = Self.launchedAsLoginItem()

        NSApp.mainMenu = buildMainMenu()
        applyDockPolicy()

        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu

        manager.onReading = { [weak self] mouse, reading in
            guard let self else { return }
            self.notifier.evaluate(mouseID: mouse.id, name: reading.deviceName ?? mouse.name, kind: mouse.kind, reading: reading,
                                   threshold: self.settings.threshold(for: mouse.id), enabled: self.settings.notifyLowBattery)
        }
        manager.start()
        scheduleTimer()

        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(refresh), name: NSWorkspace.didWakeNotification, object: nil)
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(willPowerOff), name: NSWorkspace.willPowerOffNotification, object: nil)

        settings.$refreshInterval.dropFirst().receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.scheduleTimer() }.store(in: &cancellables)
        settings.$dockIconMode.dropFirst().receive(on: RunLoop.main)
            .sink { [weak self] _ in DispatchQueue.main.async { self?.applyDockPolicy() } }.store(in: &cancellables)
        settings.$enableExperimental.dropFirst().receive(on: RunLoop.main)
            .sink { [weak self] in self?.manager.includeExperimental = $0 }.store(in: &cancellables)
        settings.objectWillChange.merge(with: manager.objectWillChange).receive(on: RunLoop.main)
            .sink { [weak self] _ in DispatchQueue.main.async { self?.render() } }.store(in: &cancellables)
        render()
        setUpSoftwareSettings()
        setUpUpdates()
        router.$section.receive(on: RunLoop.main)
            .sink { [weak self] in self?.mainWindow?.subtitle = $0.title }.store(in: &cancellables)
        let context = launchContext(launchedAsLoginItem: launchedAsLoginItem)
        var opensWindow = DockPolicy.opensWindowAtLaunch(context)
        // Hidden: `--section tools` opens the window at a section (used for screenshots).
        if !opensWindow { ignoreReopenUntil = Date().addingTimeInterval(3) }
        if let index = CommandLine.arguments.firstIndex(of: "--section"),
           let section = CommandLine.arguments.dropFirst(index + 1).first.flatMap(MainSection.init(rawValue:)) {
            router.section = section
            opensWindow = true
        }
        showSplashIfNeeded(context) { [weak self] in
            if opensWindow { self?.showMainWindow() }
        }
    }

    /// Clicking the Dock icon or opening Cheddar again (Finder, Spotlight) brings the window back,
    /// without replaying the splash.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if splash == nil, Date() >= ignoreReopenUntil { showMainWindow() }
        return false
    }

    // MARK: - Salir

    @objc private func willPowerOff() { poweringOff = true }

    /// "Quit Cheddar" in the menu bar menu (⌥⌘Q): quits for real.
    @objc private func quitForReal() {
        reallyQuit = true
        NSApp.terminate(nil)
    }

    /// ⌘Q and Dock → Quit close the window and keep Cheddar in the menu bar (Preferences → General);
    /// log out / shut down, other apps and installers, and the menu bar's "Quit Cheddar" really quit.
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        if reallyQuit { return .terminateNow }
        let event = NSAppleEventManager.shared().currentAppleEvent
        let isQuitEvent = event?.eventClass == AEEventClass(kCoreEventClass) && event?.eventID == AEEventID(kAEQuitApplication)
        let hasReason = isQuitEvent && event?.attributeDescriptor(forKeyword: AEKeyword(kAEQuitReason)) != nil
            || isQuitEvent && event?.paramDescriptor(forKeyword: AEKeyword(kAEQuitReason)) != nil
        var senderID: String?
        if isQuitEvent, let pid = event?.attributeDescriptor(forKeyword: AEKeyword(keySenderPIDAttr))?.int32Value {
            senderID = NSRunningApplication(processIdentifier: pid_t(pid))?.bundleIdentifier
        }
        let source = QuitPolicy.source(isQuitEvent: isQuitEvent, hasQuitReason: hasReason,
                                       senderBundleID: senderID, poweringOff: poweringOff)
        guard !QuitPolicy.shouldTerminate(source, keepInMenuBar: settings.quitKeepsInMenuBar) else { return .terminateNow }
        mainWindow?.performClose(nil)
        // Leave the Dock right away (windowWillClose also does it, asynchronously).
        applyDockPolicy(windowVisible: false)
        NSApp.windows.filter { $0.isVisible && $0 !== mainWindow && $0.styleMask.contains(.titled) }.forEach { $0.close() }
        showQuitHintIfNeeded()
        return .terminateCancel
    }

    /// The first time ⌘Q hides instead of quitting, a small bubble under the menu bar icon explains it.
    private func showQuitHintIfNeeded() {
        guard !settings.quitHintShown, let button = statusItem.button else { return }
        settings.quitHintShown = true
        let text = NSTextField(wrappingLabelWithString: L("Cheddar is still in the menu bar. To quit, use Quit in its menu."))
        text.font = .systemFont(ofSize: 12)
        text.preferredMaxLayoutWidth = 240
        let controller = NSViewController()
        let container = NSView()
        text.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(text)
        NSLayoutConstraint.activate([
            text.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
            text.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),
            text.topAnchor.constraint(equalTo: container.topAnchor, constant: 10),
            text.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -10),
            text.widthAnchor.constraint(equalToConstant: 240),
        ])
        controller.view = container
        let popover = NSPopover()
        popover.contentViewController = controller
        popover.behavior = .transient
        quitHint = popover
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            DispatchQueue.main.asyncAfter(deadline: .now() + 6) { popover.close(); self?.quitHint = nil }
        }
    }

    /// Closing the window keeps Cheddar running in the menu bar (and in the Dock, depending on the setting).
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }

    /// Right-click on the Dock icon: primary mouse battery (informative), Open Cheddar, Refresh now.
    func applicationDockMenu(_ sender: NSApplication) -> NSMenu? {
        let menu = NSMenu()
        if let primary = manager.primaryMouse(preferredID: settings.primaryMouseID) {
            let state = manager.states[primary.id]
            let percent = state?.percent.map { "\($0)%" } ?? L("no reading")
            let info = NSMenuItem(title: "\(primary.displayName(state)): \(percent)" + (state?.isChargingNow == true ? " ⚡︎" : ""),
                                  action: nil, keyEquivalent: "")
            info.isEnabled = false
            info.image = NSImage(systemSymbolName: primary.kind.outlineSymbol, accessibilityDescription: nil)
            menu.addItem(info)
        } else {
            let info = NSMenuItem(title: L("No supported devices"), action: nil, keyEquivalent: "")
            info.isEnabled = false
            menu.addItem(info)
        }
        menu.addItem(.separator())
        menu.addItem(item(L("Open Cheddar"), symbol: "macwindow", key: "", action: #selector(openMainWindow)))
        menu.addItem(item(L("Refresh now"), symbol: "arrow.clockwise", key: "", action: #selector(refresh)))
        return menu
    }

    /// Los ajustes por software solo rigen mientras Cheddar está abierto.
    func applicationWillTerminate(_ notification: Notification) {
        if settings.pointerOverride { pointer.restore(systemAcceleration: settings.savedSystemAcceleration) }
    }

    // MARK: - Menú

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        // Called on every opening, right before the items are rebuilt: they render their first frame
        // already at t = 0 (hidden, empty wheel) and enter and fill up from here (`MenuCardMotion`).
        menuClock.openedAt = Date()
        if let release = updates.available {
            let version = release.version?.description ?? release.tagName
            let update = item(L("Update available: v%@", version), symbol: "sparkles", key: "", action: #selector(showUpdateWindow))
            update.attributedTitle = NSAttributedString(
                string: L("🎉 Update available: v%@", version),
                attributes: [.font: NSFont.systemFont(ofSize: NSFont.systemFontSize, weight: .semibold)])
            update.image = nil
            menu.addItem(update)
            menu.addItem(.separator())
        }
        // The order is fixed now; the levels keep updating while the menu is open.
        let order = MenuOrder.arrange(manager.mice.map { mouse in
            let state = manager.states[mouse.id]
            return (id: mouse.id, percent: state?.percent, charging: state?.isChargingNow == true)
        })
        if let order {
            let configure: (DetectedMouse) -> Void = { [weak self, weak menu] mouse in
                menu?.cancelTracking()
                DispatchQueue.main.async { self?.showConfiguration(for: mouse) }
            }
            menu.addItem(hosted(LiveMenuDevice(manager: manager, settings: settings, clock: menuClock, mouseID: order.hero,
                                               index: 0, hero: true, ranked: !order.rows.isEmpty, onConfigure: configure)))
            if !order.rows.isEmpty {
                menu.addItem(.separator())
                menu.addItem(hosted(MenuTimeline(clock: menuClock, index: 1) { t, reduced in
                    MenuSectionHeader(title: L("By level"), t: t, reduceMotion: reduced)
                }))
                for (offset, id) in order.rows.enumerated() {
                    menu.addItem(hosted(LiveMenuDevice(manager: manager, settings: settings, clock: menuClock, mouseID: id,
                                                       index: offset + 1, onConfigure: configure)))
                }
            }
        } else {
            menu.addItem(hosted(MenuTimeline(clock: menuClock) { t, reduced in
                EmptyStateView(t: t, reduceMotion: reduced)
            }))
            let help = item(L("Mouse not listed?"), symbol: "questionmark.circle", key: "", action: #selector(reportDevice))
            menu.addItem(help)
        }
        menu.addItem(.separator())
        menu.addItem(item(L("Open Cheddar"), key: "o", action: #selector(openMainWindow)))
        menu.addItem(item(L("Refresh now"), key: "r", action: #selector(refresh)))
        menu.addItem(item(L("Measure DPI…"), key: "d", action: #selector(showMeasureDPI)))
        menu.addItem(item(L("Preferences…"), key: ",", action: #selector(showPreferences)))
        menu.addItem(item(L("Check for Updates…"), key: "", action: #selector(checkForUpdatesManually)))
        menu.addItem(.separator())
        let quit = NSMenuItem(title: L("Quit Cheddar"), action: #selector(quitForReal), keyEquivalent: "q")
        quit.keyEquivalentModifierMask = [.command, .option]
        quit.target = self
        menu.addItem(quit)
    }

    func menuWillOpen(_ menu: NSMenu) { refresh() }

    /// Stops the items' animation timelines.
    func menuDidClose(_ menu: NSMenu) { menuClock.openedAt = nil }

    private func hosted<V: View>(_ view: V) -> NSMenuItem {
        let menuItem = NSMenuItem()
        let host = NSHostingView(rootView: view)
        host.frame.size = host.fittingSize
        menuItem.view = host
        return menuItem
    }

    /// `symbol`: SF Symbol shown before the title (the menu bar menu's actions have none).
    private func item(_ title: String, symbol: String? = nil, key: String, action: Selector) -> NSMenuItem {
        let menuItem = NSMenuItem(title: title, action: action, keyEquivalent: key)
        menuItem.target = self
        menuItem.image = symbol.flatMap { NSImage(systemSymbolName: $0, accessibilityDescription: nil) }
        return menuItem
    }

    // MARK: - Lectura

    private func scheduleTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: TimeInterval(settings.refreshInterval), repeats: true) {
            [weak self] _ in self?.refresh()
        }
        timer?.tolerance = 5
    }

    @objc private func refresh() { manager.refresh() }

    @objc private func reportDevice() { NSWorkspace.shared.open(AppLinks.newDevice) }

    // MARK: - Barra de menú

    private func render() {
        guard let button = statusItem.button else { return }
        let primary = manager.primaryMouse(preferredID: settings.primaryMouseID)
        let state = primary.flatMap { manager.states[$0.id] } ?? MouseState()
        let percent = state.percent
        let threshold = settings.threshold(for: primary?.id)
        let critical = percent.map { settings.level(for: $0, threshold: threshold) == .critical } ?? false
        let color: NSColor? = (critical && state.charging != true) ? .systemRed : nil

        let kind = primary?.kind ?? .mouse
        var icon = StatusIcon.image(style: settings.iconStyle, kind: kind, percent: percent, color: color)
        if updates.available != nil, let image = icon { icon = StatusIcon.withUpdateBadge(image) }
        // The bolt goes after the update dot so they don't overlap (Text only: the bolt alone).
        button.image = state.isChargingNow ? StatusIcon.withChargingBolt(icon, color: color) : icon
        button.imagePosition = .imageLeading

        let showText = StatusIcon.showsPercentage(style: settings.iconStyle, kind: kind,
                                                  setting: settings.showPercentage, hasReading: percent != nil)
        var text = showText ? (percent.map { "\($0)%" } ?? "--") : ""
        if showText && button.image != nil { text = " " + text }
        var attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .medium),
            .baselineOffset: 0.5,
        ]
        if let color { attributes[.foregroundColor] = color }
        button.attributedTitle = NSAttributedString(string: text, attributes: attributes)
        button.alphaValue = state.stale ? 0.6 : 1
        NSApp.dockTile.badgeLabel = DockPolicy.badge(
            percent: percent, charging: state.charging, threshold: threshold,
            enabled: settings.showLowBatteryInDock, inDock: NSApp.activationPolicy() == .regular)
        if let primary {
            button.toolTip = "\(primary.displayName(manager.states[primary.id])): " + (percent.map { "\($0)%" } ?? L("no reading"))
        } else {
            button.toolTip = L("Cheddar: no supported devices")
        }
    }

    // MARK: - Animación de inicio

    /// `true` when macOS opened Cheddar as a login item (the "open application" Apple Event carries
    /// `keyAELaunchedAsLogInItem`). Not every macOS version tags `SMAppService` launches, so
    /// `SplashPolicy` also treats launches right after boot as login launches.
    private static func launchedAsLoginItem() -> Bool {
        guard let event = NSAppleEventManager.shared().currentAppleEvent,
              event.eventID == AEEventID(kAEOpenApplication) else { return false }
        return event.paramDescriptor(forKeyword: AEKeyword(keyAEPropData))?.enumCodeValue == OSType(keyAELaunchedAsLogInItem)
    }

    private func launchContext(launchedAsLoginItem: Bool) -> SplashContext {
        SplashContext(
            enabled: settings.showLaunchAnimation,
            launchedAsLoginItem: launchedAsLoginItem,
            backgroundArgument: CommandLine.arguments.contains("--background"),
            systemUptime: ProcessInfo.processInfo.systemUptime,
            reduceMotion: NSWorkspace.shared.accessibilityDisplayShouldReduceMotion)
    }

    /// Plays the splash when it applies; `completion` runs when it ends (or right away without splash).
    private func showSplashIfNeeded(_ context: SplashContext, completion: @escaping () -> Void) {
        let mode = SplashPolicy.mode(for: context)
        guard mode != .none else { completion(); return }
        let splash = SplashController(mode: mode, status: { [weak self] in self?.splashStatus() ?? .none }) { [weak self] in
            self?.splash = nil
            if mode == .full { self?.flashStatusItem() }
            completion()
        }
        self.splash = splash
        splash.show()
    }

    private func splashStatus() -> SplashStatus {
        guard let primary = manager.primaryMouse(preferredID: settings.primaryMouseID) else { return .none }
        guard let percent = manager.states[primary.id]?.percent else { return .searching }
        return .reading(name: SplashStatus.shortName(primary.name, brand: primary.brand), percent: percent, kind: primary.kind)
    }

    /// After the splash: highlight the menu bar item twice so the user sees where Cheddar lives.
    private func flashStatusItem() {
        guard let button = statusItem.button else { return }
        for (index, on) in [true, false, true, false].enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05 + Double(index) * 0.16) { button.highlight(on) }
        }
    }

    // MARK: - Ventana principal

    @objc private func openMainWindow() { showMainWindow() }

    private func showConfiguration(for mouse: DetectedMouse) { showMainWindow(router.configure(mouseID: mouse.id)) }

    @objc private func showMeasureDPI() { openTool(.dpi, vidPid: nil) }

    private func openTool(_ tool: MainRouter.Tool, vidPid: String?) { showMainWindow(router.open(tool: tool, vidPid: vidPid)) }

    @objc private func showPreferences() { showMainWindow(router.section = .preferences) }

    @objc private func showAbout() { showMainWindow(router.section = .about) }

    /// Shows (creating it if needed) the main window. The argument is evaluated first, so callers can
    /// route to a section: `showMainWindow(router.section = .tools)`.
    private func showMainWindow(_ route: @autoclosure () -> Void = ()) {
        route()
        let window = mainWindow ?? makeMainWindow()
        mainWindow = window
        applyDockPolicy(windowVisible: true)
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    private func makeMainWindow() -> NSWindow {
        let actions = MainActions(
            refresh: { [weak self] in self?.refresh() },
            checkForUpdates: { [weak self] in self?.checkForUpdatesManually() },
            showUpdate: { [weak self] in self?.showUpdateWindow() },
            requestNotifications: { [weak self] in
                self?.notifier.requestAuthorization { granted in
                    if !granted { self?.settings.notifyLowBattery = false }
                }
            },
            software: softwareActions)
        let view = MainView(router: router, manager: manager, settings: settings, tap: tap, updates: updates, actions: actions)
        let window = NSWindow(contentViewController: NSHostingController(rootView: view))
        window.title = "Cheddar"
        window.subtitle = router.section.title
        window.styleMask = [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView]
        window.toolbarStyle = .unified
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.setContentSize(NSSize(width: 880, height: 580))
        window.contentMinSize = NSSize(width: 720, height: 480)
        window.tabbingMode = .disallowed
        if !window.setFrameUsingName(Self.mainWindowAutosave) { window.center() }
        window.setFrameAutosaveName(Self.mainWindowAutosave)
        return window
    }

    private static let mainWindowAutosave = "CheddarMainWindow"

    /// The window is destroyed on close: its views (and any HID monitor of the measuring tools) go
    /// away, and the router keeps the last section for next time.
    func windowWillClose(_ notification: Notification) {
        guard let window = notification.object as? NSWindow, window === mainWindow else { return }
        window.saveFrame(usingName: Self.mainWindowAutosave)
        DispatchQueue.main.async { [weak self] in
            window.contentViewController = nil
            self?.mainWindow = nil
            self?.applyDockPolicy(windowVisible: false)
        }
    }

    // MARK: - Dock

    private func applyDockPolicy(windowVisible: Bool? = nil) {
        let visible = windowVisible ?? (mainWindow?.isVisible ?? false)
        let policy: NSApplication.ActivationPolicy =
            DockPolicy.showsInDock(mode: settings.dockIconMode, windowVisible: visible) ? .regular : .accessory
        if NSApp.activationPolicy() != policy {
            let leavingDock = policy == .accessory
            NSApp.setActivationPolicy(policy)
            // Out of the Dock with no window: don't stay active with a dangling app menu;
            // give the focus back to the previous app.
            if leavingDock, !visible, splash == nil { NSApp.hide(nil) }
            // Leaving the Dock hides the window of an inactive app; keep it in front.
            if policy == .accessory, visible, let mainWindow {
                DispatchQueue.main.async {
                    NSApp.activate(ignoringOtherApps: true)
                    mainWindow.makeKeyAndOrderFront(nil)
                }
            }
        }
        render()
    }

    /// App menu, Edit (text fields need it for copy and paste) and Window. Only visible while
    /// Cheddar is a regular app (icon in the Dock).
    private func buildMainMenu() -> NSMenu {
        let main = NSMenu()
        func submenu(_ title: String, _ items: [NSMenuItem]) {
            let holder = NSMenuItem(title: title, action: nil, keyEquivalent: "")
            let menu = NSMenu(title: title)
            items.forEach(menu.addItem)
            holder.submenu = menu
            main.addItem(holder)
        }
        func entry(_ title: String, _ action: Selector?, _ key: String = "", target: AnyObject? = nil,
                   modifiers: NSEvent.ModifierFlags = .command) -> NSMenuItem {
            let menuItem = NSMenuItem(title: title, action: action, keyEquivalent: key)
            menuItem.keyEquivalentModifierMask = modifiers
            menuItem.target = target
            return menuItem
        }
        submenu("Cheddar", [
            entry(L("About Cheddar"), #selector(showAbout), target: self),
            entry(L("Check for Updates…"), #selector(checkForUpdatesManually), target: self),
            .separator(),
            entry(L("Preferences…"), #selector(showPreferences), ",", target: self),
            .separator(),
            entry(L("Hide Cheddar"), #selector(NSApplication.hide(_:)), "h"),
            entry(L("Hide Others"), #selector(NSApplication.hideOtherApplications(_:)), "h", modifiers: [.command, .option]),
            entry(L("Show All"), #selector(NSApplication.unhideAllApplications(_:))),
            .separator(),
            entry(L("Quit Cheddar"), #selector(NSApplication.terminate(_:)), "q"),
        ])
        submenu(L("Edit"), [
            entry(L("Undo"), Selector(("undo:")), "z"),
            entry(L("Redo"), Selector(("redo:")), "z", modifiers: [.command, .shift]),
            .separator(),
            entry(L("Cut"), #selector(NSText.cut(_:)), "x"),
            entry(L("Copy"), #selector(NSText.copy(_:)), "c"),
            entry(L("Paste"), #selector(NSText.paste(_:)), "v"),
            entry(L("Select All"), #selector(NSText.selectAll(_:)), "a"),
        ])
        submenu(L("View"), [
            entry(L("Devices"), #selector(openMainWindow), "o", target: self),
            entry(L("Tools"), #selector(showMeasureDPI), "d", target: self),
            .separator(),
            entry(L("Refresh now"), #selector(refresh), "r", target: self),
        ])
        let windowMenu = [
            entry(L("Minimize"), #selector(NSWindow.performMiniaturize(_:)), "m"),
            entry(L("Zoom"), #selector(NSWindow.performZoom(_:))),
            entry(L("Close"), #selector(NSWindow.performClose(_:)), "w"),
        ]
        submenu(L("Window"), windowMenu)
        NSApp.windowsMenu = main.items.last?.submenu
        return main
    }

    // MARK: - Ajustes por software

    private func setUpSoftwareSettings() {
        tap.update(settings.tapConfig)
        applyPointer()
        // Cualquier cambio de ajustes: reconfigurar el tap y el puntero (con un pequeño retardo
        // para no reaplicar 60 veces por segundo mientras se arrastra un slider).
        settings.objectWillChange.debounce(for: .milliseconds(150), scheduler: RunLoop.main)
            .sink { [weak self] _ in
                guard let self else { return }
                self.tap.update(self.settings.tapConfig)
                self.applyPointer()
            }.store(in: &cancellables)
        // Mouse conectado en caliente: aplicarle también los ajustes del puntero.
        manager.$mice.dropFirst().receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.applyPointer() }.store(in: &cancellables)
    }

    private func applyPointer() {
        guard settings.pointerOverride else { return }
        if settings.savedSystemAcceleration == nil {
            settings.savedSystemAcceleration = pointer.currentAcceleration() ?? 0.6875
        }
        pointer.apply(disableAcceleration: settings.disableAcceleration,
                      acceleration: settings.pointerAcceleration, sensitivity: settings.pointerSensitivity)
    }

    private func resetSoftwareSettings() {
        if settings.pointerOverride || settings.savedSystemAcceleration != nil {
            pointer.restore(systemAcceleration: settings.savedSystemAcceleration)
        }
        settings.resetSoftwareSettings()
        settings.savedSystemAcceleration = nil
        tap.update(settings.tapConfig)
    }

    // MARK: - Actualizaciones

    private func setUpUpdates() {
        updates.$available.receive(on: RunLoop.main)
            .sink { [weak self] _ in DispatchQueue.main.async { self?.render() } }.store(in: &cancellables)
        // Primera comprobación con retraso, para no competir con el arranque.
        DispatchQueue.main.asyncAfter(deadline: .now() + 10) { [weak self] in self?.automaticUpdateCheck(force: true) }
        updateTimer = Timer.scheduledTimer(withTimeInterval: 60 * 60, repeats: true) { [weak self] _ in
            self?.automaticUpdateCheck(force: false)
        }
        updateTimer?.tolerance = 300
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(wakeUpdateCheck), name: NSWorkspace.didWakeNotification, object: nil)
    }

    @objc private func wakeUpdateCheck() { automaticUpdateCheck(force: false) }

    /// Comprobación automática: al iniciar, y luego cuando hayan pasado 24 h.
    private func automaticUpdateCheck(force: Bool) {
        guard settings.checkForUpdates, force || updates.isDue else { return }
        updates.check { [weak self] status in
            guard let self, case .available(let release) = status else { return }
            let version = release.version?.description ?? release.tagName
            if self.updates.notifiedVersion != version {
                self.updates.notifiedVersion = version
                self.notifier.notifyUpdate(version: version)
            }
        }
    }

    @objc private func checkForUpdatesManually() {
        updates.check(manual: true) { [weak self] status in
            guard let self else { return }
            switch status {
            case .available: self.showUpdateWindow()
            case .upToDate:
                self.alert(L("You're up to date"), L("You have the latest version of Cheddar (v%@).", self.updates.currentVersion))
            case .failed(let message):
                self.alert(L("Couldn't check for updates"), message + " " + L("Please try again later."))
            default: break
            }
        }
    }

    @objc private func showUpdateWindow() {
        guard let release = updates.available else { return }
        updateWindow?.close()
        let view = UpdateView(
            release: release, currentVersion: updates.currentVersion,
            onDownload: { [weak self] in
                NSWorkspace.shared.open(release.macDownloadURL)
                self?.updateWindow?.close()
            },
            onLater: { [weak self] in self?.updateWindow?.close() },
            onSkip: { [weak self] in
                self?.updates.skip(release)
                self?.updateWindow?.close()
            })
        let window = NSWindow(contentViewController: NSHostingController(rootView: view))
        window.title = L("Cheddar Update")
        window.styleMask = [.titled, .closable]
        window.isReleasedWhenClosed = false
        window.center()
        updateWindow = window
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    private func alert(_ title: String, _ message: String) {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.runModal()
    }
}
