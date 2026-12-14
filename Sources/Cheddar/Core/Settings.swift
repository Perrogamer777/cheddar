import Foundation

/// Estilo del ítem en la barra de menú.
enum IconStyle: String, CaseIterable, Identifiable {
    case mouseLevel, systemSymbol, textOnly
    var id: String { rawValue }
    var title: String {
        switch self {
        case .mouseLevel: return L("Device with level")
        case .systemSymbol: return L("System symbol")
        case .textOnly: return L("Text only")
        }
    }
}

/// Preferencias del usuario, persistidas en `UserDefaults`.
final class Settings: ObservableObject {
    static let shared = Settings()
    static let refreshOptions: [(seconds: Int, title: String)] = [
        (30, L("30 seconds")), (60, L("1 minute")), (120, L("2 minutes")), (300, L("5 minutes")),
    ]

    private let defaults: UserDefaults

    @Published var refreshInterval: Int { didSet { defaults.set(refreshInterval, forKey: Keys.refreshInterval) } }
    @Published var showPercentage: Bool { didSet { defaults.set(showPercentage, forKey: Keys.showPercentage) } }
    @Published var iconStyle: IconStyle { didSet { defaults.set(iconStyle.rawValue, forKey: Keys.iconStyle) } }
    @Published var lowThreshold: Int { didSet { defaults.set(lowThreshold, forKey: Keys.lowThreshold) } }
    /// Umbral de batería baja propio de algunos dispositivos (id → %); el resto usa `lowThreshold`.
    @Published var lowThresholdOverrides: [String: Int] {
        didSet { defaults.set(lowThresholdOverrides, forKey: Keys.lowThresholdOverrides) }
    }
    @Published var notifyLowBattery: Bool { didSet { defaults.set(notifyLowBattery, forKey: Keys.notifyLowBattery) } }
    @Published var enableExperimental: Bool { didSet { defaults.set(enableExperimental, forKey: Keys.enableExperimental) } }
    /// Id del mouse que se muestra en la barra; vacío = automático.
    @Published var primaryMouseID: String { didSet { defaults.set(primaryMouseID, forKey: Keys.primaryMouseID) } }
    /// Buscar versiones nuevas en GitHub una vez al día.
    @Published var checkForUpdates: Bool { didSet { defaults.set(checkForUpdates, forKey: Keys.checkForUpdates) } }
    /// Play the launch animation when Cheddar is opened by hand (never at login).
    @Published var showLaunchAnimation: Bool { didSet { defaults.set(showLaunchAnimation, forKey: Keys.showLaunchAnimation) } }
    /// When Cheddar shows its icon in the Dock (default: only while the window is open).
    @Published var dockIconMode: DockIconMode { didSet { defaults.set(dockIconMode.rawValue, forKey: Keys.dockIconMode) } }
    /// Badge the Dock icon with the primary mouse's percentage when it's low.
    @Published var showLowBatteryInDock: Bool { didSet { defaults.set(showLowBatteryInDock, forKey: Keys.showLowBatteryInDock) } }
    /// ⌘Q (app menu or Dock) closes the window and keeps Cheddar in the menu bar.
    @Published var quitKeepsInMenuBar: Bool { didSet { defaults.set(quitKeepsInMenuBar, forKey: Keys.quitKeepsInMenuBar) } }
    /// The one-time "Cheddar is still in the menu bar" hint was already shown.
    @Published var quitHintShown: Bool { didSet { defaults.set(quitHintShown, forKey: Keys.quitHintShown) } }
    /// Último DPI medido por mouse (clave `VID:PID`).
    @Published var measuredDPI: [String: Int] { didSet { defaults.set(measuredDPI, forKey: Keys.measuredDPI) } }
    /// Último polling rate medido por mouse (clave `VID:PID`), en Hz.
    @Published var measuredPollingHz: [String: Int] { didSet { defaults.set(measuredPollingHz, forKey: Keys.measuredPollingHz) } }

    // MARK: Ajustes por software

    /// `true` cuando Cheddar controla la aceleración / sensibilidad del puntero.
    @Published var pointerOverride: Bool { didSet { defaults.set(pointerOverride, forKey: Keys.pointerOverride) } }
    @Published var disableAcceleration: Bool { didSet { defaults.set(disableAcceleration, forKey: Keys.disableAcceleration) } }
    /// Aceleración en la escala de macOS (0…3).
    @Published var pointerAcceleration: Double { didSet { defaults.set(pointerAcceleration, forKey: Keys.pointerAcceleration) } }
    /// Multiplicador de sensibilidad (0,25…4).
    @Published var pointerSensitivity: Double { didSet { defaults.set(pointerSensitivity, forKey: Keys.pointerSensitivity) } }
    /// Aceleración del sistema guardada antes del primer cambio (para "Restablecer").
    @Published var savedSystemAcceleration: Double? { didSet { defaults.set(savedSystemAcceleration, forKey: Keys.savedSystemAcceleration) } }

    @Published var buttonRemapEnabled: Bool { didSet { defaults.set(buttonRemapEnabled, forKey: Keys.buttonRemapEnabled) } }
    @Published var buttonBindings: [Int: ButtonBinding] {
        didSet { defaults.set(try? JSONEncoder().encode(buttonBindings), forKey: Keys.buttonBindings) }
    }

    @Published var scrollInvertMouse: Bool { didSet { defaults.set(scrollInvertMouse, forKey: Keys.scrollInvertMouse) } }
    @Published var scrollSpeed: Double { didSet { defaults.set(scrollSpeed, forKey: Keys.scrollSpeed) } }
    @Published var scrollLinear: Bool { didSet { defaults.set(scrollLinear, forKey: Keys.scrollLinear) } }
    @Published var scrollLines: Int { didSet { defaults.set(scrollLines, forKey: Keys.scrollLines) } }

    var scrollOptions: ScrollOptions {
        ScrollOptions(invert: scrollInvertMouse, speed: scrollSpeed, linear: scrollLinear, lines: scrollLines)
    }

    var tapConfig: TapConfig {
        TapConfig(buttonsEnabled: buttonRemapEnabled, bindings: buttonBindings, scroll: scrollOptions)
    }

    /// Vuelve los ajustes por software a sus valores por defecto (la app restaura el sistema).
    func resetSoftwareSettings() {
        pointerOverride = false
        disableAcceleration = false
        // Back to the acceleration the system is restored to (same fallback as
        // `PointerController.restore`), so moving a slider later doesn't reapply the old custom one.
        // `savedSystemAcceleration` still holds it here: the app clears it after this call.
        pointerAcceleration = savedSystemAcceleration ?? 0.6875
        pointerSensitivity = 1
        buttonRemapEnabled = false
        buttonBindings = ExtraButton.defaults
        scrollInvertMouse = false
        scrollSpeed = 1
        scrollLinear = false
        scrollLines = 3
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defaults.register(defaults: [
            Keys.refreshInterval: 60,
            Keys.showPercentage: true,
            Keys.iconStyle: IconStyle.mouseLevel.rawValue,
            Keys.lowThreshold: 15,
            Keys.notifyLowBattery: false,
            Keys.enableExperimental: true,
            Keys.primaryMouseID: "",
            Keys.checkForUpdates: true,
            Keys.showLaunchAnimation: true,
            Keys.dockIconMode: DockIconMode.whileWindowOpen.rawValue,
            Keys.showLowBatteryInDock: true,
            Keys.quitKeepsInMenuBar: true,
        ])
        refreshInterval = defaults.integer(forKey: Keys.refreshInterval)
        showPercentage = defaults.bool(forKey: Keys.showPercentage)
        iconStyle = IconStyle(rawValue: defaults.string(forKey: Keys.iconStyle) ?? "") ?? .mouseLevel
        lowThreshold = defaults.integer(forKey: Keys.lowThreshold)
        lowThresholdOverrides = (defaults.dictionary(forKey: Keys.lowThresholdOverrides) as? [String: Int]) ?? [:]
        notifyLowBattery = defaults.bool(forKey: Keys.notifyLowBattery)
        enableExperimental = defaults.bool(forKey: Keys.enableExperimental)
        primaryMouseID = defaults.string(forKey: Keys.primaryMouseID) ?? ""
        checkForUpdates = defaults.bool(forKey: Keys.checkForUpdates)
        showLaunchAnimation = defaults.bool(forKey: Keys.showLaunchAnimation)
        dockIconMode = DockIconMode(rawValue: defaults.string(forKey: Keys.dockIconMode) ?? "") ?? .whileWindowOpen
        showLowBatteryInDock = defaults.bool(forKey: Keys.showLowBatteryInDock)
        quitKeepsInMenuBar = defaults.bool(forKey: Keys.quitKeepsInMenuBar)
        quitHintShown = defaults.bool(forKey: Keys.quitHintShown)
        measuredDPI = (defaults.dictionary(forKey: Keys.measuredDPI) as? [String: Int]) ?? [:]
        measuredPollingHz = (defaults.dictionary(forKey: Keys.measuredPollingHz) as? [String: Int]) ?? [:]
        pointerOverride = defaults.bool(forKey: Keys.pointerOverride)
        disableAcceleration = defaults.bool(forKey: Keys.disableAcceleration)
        pointerAcceleration = defaults.object(forKey: Keys.pointerAcceleration) as? Double ?? 0.6875
        pointerSensitivity = defaults.object(forKey: Keys.pointerSensitivity) as? Double ?? 1
        savedSystemAcceleration = defaults.object(forKey: Keys.savedSystemAcceleration) as? Double
        buttonRemapEnabled = defaults.bool(forKey: Keys.buttonRemapEnabled)
        buttonBindings = defaults.data(forKey: Keys.buttonBindings)
            .flatMap { try? JSONDecoder().decode([Int: ButtonBinding].self, from: $0) } ?? ExtraButton.defaults
        scrollInvertMouse = defaults.bool(forKey: Keys.scrollInvertMouse)
        scrollSpeed = defaults.object(forKey: Keys.scrollSpeed) as? Double ?? 1
        scrollLinear = defaults.bool(forKey: Keys.scrollLinear)
        scrollLines = defaults.object(forKey: Keys.scrollLines) as? Int ?? 3
    }

    /// Nivel visual para un porcentaje según el umbral configurado.
    /// Umbral de batería baja de un dispositivo: el suyo si lo tiene, si no el general.
    func threshold(for deviceID: String?) -> Int {
        deviceID.flatMap { lowThresholdOverrides[$0] } ?? lowThreshold
    }

    func level(for percent: Int, threshold: Int? = nil) -> BatteryLevel {
        let low = threshold ?? lowThreshold
        if percent <= low { return .critical }
        if percent <= low * 2 { return .low }
        return .normal
    }

    private enum Keys {
        static let refreshInterval = "refreshInterval"
        static let showPercentage = "showPercentage"
        static let iconStyle = "iconStyle"
        static let lowThreshold = "lowThreshold"
        static let lowThresholdOverrides = "lowThresholdOverrides"
        static let notifyLowBattery = "notifyLowBattery"
        static let enableExperimental = "enableExperimental"
        static let primaryMouseID = "primaryMouseID"
        static let checkForUpdates = "checkForUpdates"
        static let showLaunchAnimation = "showLaunchAnimation"
        static let dockIconMode = "dockIconMode"
        static let showLowBatteryInDock = "showLowBatteryInDock"
        static let quitKeepsInMenuBar = "quitKeepsInMenuBar"
        static let quitHintShown = "quitHintShown"
        static let measuredDPI = "measuredDPI"
        static let measuredPollingHz = "measuredPollingHz"
        static let pointerOverride = "pointerOverride"
        static let disableAcceleration = "disableAcceleration"
        static let pointerAcceleration = "pointerAcceleration"
        static let pointerSensitivity = "pointerSensitivity"
        static let savedSystemAcceleration = "savedSystemAcceleration"
        static let buttonRemapEnabled = "buttonRemapEnabled"
        static let buttonBindings = "buttonBindings"
        static let scrollInvertMouse = "scrollInvertMouse"
        static let scrollSpeed = "scrollSpeed"
        static let scrollLinear = "scrollLinear"
        static let scrollLines = "scrollLines"
    }
}

enum BatteryLevel { case normal, low, critical }
