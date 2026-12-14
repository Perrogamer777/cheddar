import Foundation
import IOKit.hid

/// Nivel de confianza de un driver.
enum DriverStatus: String {
    /// Probado en hardware real.
    case verified
    /// Implementado a partir de documentación de terceros, sin probar en hardware por este proyecto.
    case experimental

    var title: String { self == .verified ? L("Verified") : L("Experimental") }
    /// Fixed English label for the CLI and issue reports.
    var cliTitle: String { self == .verified ? "Verified" : "Experimental" }
}

/// Qué tipo de dispositivo es (para el ícono, los textos y la agrupación en Dispositivos).
enum DeviceKind: String, CaseIterable, Comparable {
    case mouse, keyboard, headset, other

    /// SF Symbol del tipo.
    var symbol: String {
        switch self {
        case .mouse: return "computermouse.fill"
        case .keyboard: return "keyboard.fill"
        case .headset: return "headphones"
        case .other: return "dot.radiowaves.left.and.right"
        }
    }
    /// Variante sin relleno (estado vacío, menús).
    var outlineSymbol: String {
        switch self {
        case .mouse: return "computermouse"
        case .keyboard: return "keyboard"
        case .headset: return "headphones"
        case .other: return "dot.radiowaves.left.and.right"
        }
    }
    var title: String {
        switch self {
        case .mouse: return L("Mouse")
        case .keyboard: return L("Keyboard")
        case .headset: return L("Headset")
        case .other: return L("Other device")
        }
    }
    /// Encabezado de grupo en Dispositivos.
    var groupTitle: String {
        switch self {
        case .mouse: return L("Mice")
        case .keyboard: return L("Keyboards")
        case .headset: return L("Headsets")
        case .other: return L("Other devices")
        }
    }
    /// Fixed English label for the CLI.
    var cliTitle: String { rawValue }

    static func < (a: DeviceKind, b: DeviceKind) -> Bool {
        allCases.firstIndex(of: a)! < allCases.firstIndex(of: b)!
    }

    /// Tipo a partir del nombre del producto y de las colecciones HID de la interfaz.
    ///
    /// Un receptor de mouse gaming suele declarar también una colección de teclado (macros), y un
    /// receptor combinado de teclado puede declarar un mouse: el nombre manda si lo dice claro
    /// ("Keyboard", "Keys", "Mouse"); si no, mouse antes que teclado.
    /// Headsets are only recognized by name ("Headset", "Headphones"…): their HID collections
    /// (consumer control, telephony) don't tell them apart, so drivers set the kind explicitly.
    static func infer(product: String, pairs: [HIDUsagePair]) -> DeviceKind? {
        let name = product.lowercased()
        let keyboardWords = ["keyboard", "keeb", "keys", "teclado"]
        let mouseWords = ["mouse", "mice", "trackball", "rat\u{f3}n", "raton"]
        let headsetWords = ["headset", "headphone", "auricular", "aud\u{ed}fono", "audifono"]
        if keyboardWords.contains(where: name.contains) && !mouseWords.contains(where: name.contains) { return .keyboard }
        if mouseWords.contains(where: name.contains) { return .mouse }
        if headsetWords.contains(where: name.contains) { return .headset }
        if pairs.contains(HIDUsagePair(page: 0x01, usage: 0x02)) { return .mouse }
        if pairs.contains(HIDUsagePair(page: 0x01, usage: 0x06)) { return .keyboard }
        return nil
    }
}

/// Resultado de una consulta de batería.
struct BatteryReading: Equatable {
    /// Porcentaje de carga (0…100).
    var percent: Int
    /// `true` cargando, `false` descargando, `nil` si el protocolo no lo informa.
    var charging: Bool?
    /// Nombre del mouse si el protocolo lo informa (p. ej. modelo detrás de un receptor).
    var deviceName: String?
    /// `true` si este modelo concreto fue verificado en hardware real, aunque el driver
    /// sea experimental (p. ej. Attack Shark X8 Plus, confirmado por la comunidad en el issue #1).
    var verified: Bool = false
    /// `false` when the device can't tell its level in this reading (a Cloud Flight while charging):
    /// `percent` is not shown and the last known level, if any, is kept.
    var levelKnown = true
}

/// Un par usage page / usage de una top-level collection.
struct HIDUsagePair: Hashable {
    let page: Int
    let usage: Int
}

/// Una colección HID enumerada por IOKit, con las propiedades que usan los drivers para decidir.
struct HIDDeviceInfo {
    /// `nil` solo en dispositivos simulados (tests).
    let device: IOHIDDevice?
    let vendorID: Int
    let productID: Int
    let usagePage: Int
    let usage: Int
    /// Todas las top-level collections de la interfaz a la que pertenece esta colección
    /// (la primaria primero), para diagnóstico y `has(page:usage:)`.
    let usagePairs: [HIDUsagePair]
    let product: String
    let manufacturer: String
    let transport: String
    let locationID: Int
    let maxInputReportSize: Int
    let maxOutputReportSize: Int
    let maxFeatureReportSize: Int

    /// Colección principal del dispositivo, o la colección `(usagePage, usage)` indicada.
    init(_ device: IOHIDDevice, collection: (usagePage: Int, usage: Int)? = nil) {
        func int(_ key: String) -> Int { (IOHIDDeviceGetProperty(device, key as CFString) as? Int) ?? 0 }
        func str(_ key: String) -> String {
            ((IOHIDDeviceGetProperty(device, key as CFString) as? String) ?? "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }
        self.device = device
        vendorID = int(kIOHIDVendorIDKey)
        productID = int(kIOHIDProductIDKey)
        usagePage = collection?.usagePage ?? int(kIOHIDPrimaryUsagePageKey)
        usage = collection?.usage ?? int(kIOHIDPrimaryUsageKey)
        product = str(kIOHIDProductKey)
        manufacturer = str(kIOHIDManufacturerKey)
        transport = str(kIOHIDTransportKey)
        locationID = int(kIOHIDLocationIDKey)
        maxInputReportSize = int(kIOHIDMaxInputReportSizeKey)
        maxOutputReportSize = int(kIOHIDMaxOutputReportSizeKey)
        maxFeatureReportSize = int(kIOHIDMaxFeatureReportSizeKey)
        usagePairs = Self.interfacePairs(device)
    }

    /// Dispositivo simulado (tests): sin servicio IOKit, no se puede abrir.
    init(vendorID: Int, productID: Int, usagePage: Int, usage: Int, usagePairs: [HIDUsagePair] = [],
         product: String = "", transport: String = "USB", locationID: Int = 0,
         maxInputReportSize: Int = 0, maxOutputReportSize: Int = 0, maxFeatureReportSize: Int = 0) {
        device = nil
        self.vendorID = vendorID
        self.productID = productID
        self.usagePage = usagePage
        self.usage = usage
        self.usagePairs = usagePairs.isEmpty ? [HIDUsagePair(page: usagePage, usage: usage)] : usagePairs
        self.product = product
        manufacturer = ""
        self.transport = transport
        self.locationID = locationID
        self.maxInputReportSize = maxInputReportSize
        self.maxOutputReportSize = maxOutputReportSize
        self.maxFeatureReportSize = maxFeatureReportSize
    }

    /// Las colecciones de una interfaz simulada, como `collections(of:)` para una real (tests).
    var simulatedCollections: [HIDDeviceInfo] {
        usagePairs.map {
            HIDDeviceInfo(vendorID: vendorID, productID: productID, usagePage: $0.page, usage: $0.usage,
                          usagePairs: usagePairs, product: product, transport: transport, locationID: locationID,
                          maxInputReportSize: maxInputReportSize, maxOutputReportSize: maxOutputReportSize,
                          maxFeatureReportSize: maxFeatureReportSize)
        }
    }

    /// Primaria + `DeviceUsagePairs`, sin duplicados.
    static func interfacePairs(_ device: IOHIDDevice) -> [HIDUsagePair] {
        func int(_ key: String) -> Int { (IOHIDDeviceGetProperty(device, key as CFString) as? Int) ?? 0 }
        let raw = (IOHIDDeviceGetProperty(device, kIOHIDDeviceUsagePairsKey as CFString) as? [[String: Any]]) ?? []
        var seen = Set<HIDUsagePair>()
        let primary = HIDUsagePair(page: int(kIOHIDPrimaryUsagePageKey), usage: int(kIOHIDPrimaryUsageKey))
        let pairs = raw.compactMap { dict -> HIDUsagePair? in
            guard let page = dict[kIOHIDDeviceUsagePageKey] as? Int, let usage = dict[kIOHIDDeviceUsageKey] as? Int else { return nil }
            return HIDUsagePair(page: page, usage: usage)
        }
        return ([primary] + pairs).filter { seen.insert($0).inserted }
    }

    /// ¿Alguna top-level collection de la interfaz tiene esta página (y usage, si se indica)?
    func has(page: Int, usage: Int? = nil) -> Bool {
        usagePairs.contains { $0.page == page && (usage == nil || $0.usage == usage) }
    }
    func hasPage(_ page: Int) -> Bool { has(page: page) }

    /// ¿Es esta entrada la colección primaria de su interfaz? (`--list --verbose` imprime el
    /// descriptor una sola vez por interfaz).
    var isPrimaryCollection: Bool { usagePairs.first == HIDUsagePair(page: usagePage, usage: usage) }

    /// Report descriptor en crudo de la interfaz (diagnóstico de `--list --verbose`).
    var reportDescriptor: [UInt8]? {
        guard let device, let data = IOHIDDeviceGetProperty(device, kIOHIDReportDescriptorKey as CFString) as? Data
        else { return nil }
        return [UInt8](data)
    }

    /// Una entrada por cada colección de nivel superior del dispositivo.
    ///
    /// macOS crea un `IOHIDDevice` por interfaz USB, no por colección: si una interfaz declara
    /// varias colecciones (p. ej. HID++ de Logitech, `FF00:0001` corta + `FF00:0002` larga),
    /// `PrimaryUsage` solo informa la primera. Los drivers comparan `usagePage`/`usage`, así que
    /// se expone cada par de `DeviceUsagePairs` como su propia entrada (mismo `IOHIDDevice`).
    static func collections(of device: IOHIDDevice) -> [HIDDeviceInfo] {
        let primary = HIDDeviceInfo(device)
        let pairs = (IOHIDDeviceGetProperty(device, kIOHIDDeviceUsagePairsKey as CFString) as? [[String: Any]]) ?? []
        var seen: Set<Int> = [primary.usagePage << 16 | primary.usage]
        var result = [primary]
        for pair in pairs {
            guard let page = pair[kIOHIDDeviceUsagePageKey] as? Int, let usage = pair[kIOHIDDeviceUsageKey] as? Int,
                  seen.insert(page << 16 | usage).inserted else { continue }
            result.append(HIDDeviceInfo(device, collection: (page, usage)))
        }
        return result
    }

    var service: io_service_t { device.map(IOHIDDeviceGetService) ?? IO_OBJECT_NULL }
    var isVendorDefined: Bool { usagePage >= 0xFF00 }
    var isMouse: Bool { usagePage == 0x01 && usage == 0x02 }
    var isKeyboard: Bool { usagePage == 0x01 && usage == 0x06 }
    /// Transportes de los dispositivos internos de la Mac (teclado/trackpad integrados, sensores).
    var isInternal: Bool { ["FIFO", "SPI", "SPU", "SPMI"].contains(transport) }
    var isBluetooth: Bool { transport.hasPrefix("Bluetooth") }
    var vidPid: String { String(format: "%04X:%04X", vendorID, productID) }
}

/// Un dispositivo detectado (mouse, teclado…): el dispositivo físico (agrupado) y el driver que sabe leerlo.
/// Se llama `DetectedMouse` por historia; cubre cualquier `DeviceKind`.
struct DetectedMouse: Identifiable {
    let id: String
    let info: HIDDeviceInfo
    let driver: any BatteryDriver

    var name: String {
        driver.modelName(for: info) ?? (info.product.isEmpty ? driver.displayName : info.product)
    }
    var brand: String { driver.brand(for: info) }
    /// Mouse, teclado u otro: lo dice el driver o se deduce del nombre y las colecciones HID.
    var kind: DeviceKind { driver.kind(for: info) ?? DeviceKind.infer(product: info.product, pairs: info.usagePairs) ?? .mouse }
    /// Dispositivo reconocido cuya batería aún no se sabe leer: enlace al issue donde ayudar.
    var helpURL: URL? { driver.helpURL }

    /// Nombre a mostrar: el modelo identificado por el driver va primero; si no, el nombre del receptor.
    func displayName(_ state: MouseState?) -> String {
        Self.displayName(model: state?.modelName, fallback: name)
    }

    /// Estado efectivo: verificado si el driver lo está o si el modelo leído está verificado.
    func status(_ state: MouseState?) -> DriverStatus {
        Self.status(driver: driver.status, modelVerified: state?.verified == true)
    }

    /// Línea de `--print` (siempre en inglés):
    /// `[Verified] Attack Shark X8 Plus (Attack Shark, 1D57:FA60): 100% · receiver: 2.4G Wireless Device`
    /// Línea de `--print` para un dispositivo reconocido sin lectura de batería (ver `helpURL`).
    var cliUnsupportedLine: String? {
        guard let helpURL else { return nil }
        return "[Needs data] \(name) (\(brand), \(info.vidPid)): battery not supported yet, help us at \(helpURL.absoluteString)"
    }

    func cliLine(_ r: BatteryReading) -> String {
        var state = MouseState()
        state.modelName = r.deviceName
        state.verified = r.verified
        let shown = displayName(state)
        var line = "[\(status(state).cliTitle)] \(shown) (\(brand), \(info.vidPid)): " + (r.levelKnown ? "\(r.percent)%" : "level unknown")
        if kind != .mouse { line += " · \(kind.cliTitle)" }
        if r.charging == true { line += " · charging" }
        if r.deviceName != nil, !info.product.isEmpty, info.product != shown { line += " · receiver: \(info.product)" }
        return line
    }

    static func displayName(model: String?, fallback: String) -> String {
        guard let model, !model.isEmpty else { return fallback }
        return model
    }

    static func status(driver: DriverStatus, modelVerified: Bool) -> DriverStatus {
        driver == .verified || modelVerified ? .verified : .experimental
    }
}

/// Último estado conocido de un mouse.
struct MouseState: Equatable {
    var percent: Int?
    var charging: Bool?
    var modelName: String?
    /// El modelo leído está verificado en hardware (ver `BatteryReading.verified`).
    var verified = false
    var updated: Date?
    /// La última consulta falló y se muestra un valor guardado (mouse dormido o apagado).
    var stale = false

    /// Charging per a fresh reading (a stale one may predate turning the device off), with or
    /// without a level: the bolt in the menu bar and the cards.
    var isChargingNow: Bool { charging == true && updated != nil && !stale }
}

/// Dispositivos agrupados por tipo para la sección Dispositivos (mouses, teclados, otros).
enum DeviceGroups {
    struct Group { let kind: DeviceKind; let devices: [DetectedMouse] }

    static func group(_ devices: [DetectedMouse]) -> [Group] {
        Dictionary(grouping: devices, by: \.kind)
            .sorted { $0.key < $1.key }
            .map { Group(kind: $0.key, devices: $0.value) }
    }
}
