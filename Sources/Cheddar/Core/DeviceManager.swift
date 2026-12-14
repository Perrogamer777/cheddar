import Combine
import Foundation
import IOKit.hid

/// Observa los dispositivos HID conectados, les asigna un driver y mantiene sus lecturas.
///
/// No abre los dispositivos del `IOHIDManager` (eso pediría el permiso de Monitoreo de
/// entrada); cada driver abre solo la colección que necesita mediante `HIDChannel`.
final class DeviceManager: ObservableObject {
    @Published private(set) var mice: [DetectedMouse] = []
    @Published private(set) var states: [String: MouseState] = [:]

    var includeExperimental: Bool { didSet { if oldValue != includeExperimental { rebuild() } } }
    /// Se llama en el hilo principal después de cada lectura exitosa.
    var onReading: ((DetectedMouse, BatteryReading) -> Void)?

    private let manager = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))
    private let readQueue = DispatchQueue(label: "io.github.wachitugo.cheddar.read", qos: .utility)
    private var isRefreshing = false
    private var pendingRebuild: DispatchWorkItem?

    init(includeExperimental: Bool) {
        self.includeExperimental = includeExperimental
        IOHIDManagerSetDeviceMatching(manager, nil)
    }

    /// Empieza a observar conexiones y desconexiones en el run loop principal.
    func start() {
        let context = Unmanaged.passUnretained(self).toOpaque()
        IOHIDManagerRegisterDeviceMatchingCallback(manager, { context, _, _, _ in
            guard let context else { return }
            Unmanaged<DeviceManager>.fromOpaque(context).takeUnretainedValue().scheduleRebuild()
        }, context)
        IOHIDManagerRegisterDeviceRemovalCallback(manager, { context, _, _, _ in
            guard let context else { return }
            Unmanaged<DeviceManager>.fromOpaque(context).takeUnretainedValue().scheduleRebuild()
        }, context)
        IOHIDManagerScheduleWithRunLoop(manager, CFRunLoopGetMain(), CFRunLoopMode.defaultMode.rawValue)
        rebuild()
    }

    /// Todas las colecciones HID conectadas (para `--list` y diagnósticos), incluidas las
    /// colecciones secundarias de cada interfaz (ver `HIDDeviceInfo.collections(of:)`).
    func allDevices() -> [HIDDeviceInfo] {
        let devices = (IOHIDManagerCopyDevices(manager) as? Set<IOHIDDevice>) ?? []
        return devices.flatMap(HIDDeviceInfo.collections(of:)).sorted {
            ($0.vendorID, $0.productID, $0.usagePage, $0.usage) < ($1.vendorID, $1.productID, $1.usagePage, $1.usage)
        }
    }

    /// Detecta los mouses compatibles agrupando colecciones del mismo dispositivo físico.
    ///
    /// Por dispositivo (VID, PID, locationID) gana el driver de mayor prioridad del registro entre
    /// todas sus colecciones (también las secundarias de cada interfaz) y, a igual driver, la
    /// primera colección en orden (VID, PID, página, uso). Así un driver genérico en una colección
    /// estándar no tapa a uno específico en una colección vendor.
    func detect() -> [DetectedMouse] {
        DeviceManager.choose(allDevices(), includeExperimental: includeExperimental)
    }

    /// Selección pura (testeable con colecciones simuladas).
    static func choose(_ collections: [HIDDeviceInfo], includeExperimental: Bool) -> [DetectedMouse] {
        var best: [String: (rank: Int, mouse: DetectedMouse)] = [:]
        var order: [String] = []
        for info in collections {
            guard let match = DriverRegistry.match(info, includeExperimental: includeExperimental) else { continue }
            let key = String(format: "%04x:%04x:%08x", info.vendorID, info.productID, info.locationID)
            if let current = best[key], current.rank <= match.rank { continue }
            if best[key] == nil { order.append(key) }
            best[key] = (match.rank, DetectedMouse(id: "\(key):\(match.driver.id)", info: info, driver: match.driver))
        }
        let result = order.compactMap { best[$0]?.mouse }
        return result.sorted { ($0.driver.status == .verified ? 0 : 1, $0.name) < ($1.driver.status == .verified ? 0 : 1, $1.name) }
    }

    private func scheduleRebuild() {
        pendingRebuild?.cancel()
        let work = DispatchWorkItem { [weak self] in self?.rebuild() }
        pendingRebuild = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: work)
    }

    private func rebuild() {
        let detected = detect()
        let previousIDs = Set(mice.map(\.id))
        mice = detected
        states = states.filter { key, _ in detected.contains { $0.id == key } }
        if Set(detected.map(\.id)) != previousIDs { refresh() }
    }

    /// Consulta la batería de todos los mouses en segundo plano.
    func refresh() {
        guard !isRefreshing else { return }
        let snapshot = mice
        guard !snapshot.isEmpty else { return }
        isRefreshing = true
        readQueue.async { [weak self] in
            for mouse in snapshot {
                let reading = mouse.driver.read(mouse.info)
                DispatchQueue.main.async { self?.apply(reading, to: mouse) }
            }
            DispatchQueue.main.async { self?.isRefreshing = false }
        }
    }

    private func apply(_ reading: BatteryReading?, to mouse: DetectedMouse) {
        guard mice.contains(where: { $0.id == mouse.id }) else { return }
        var state = states[mouse.id] ?? MouseState()
        if let reading {
            state.percent = Self.percent(reading, previous: state.percent)
            state.charging = reading.charging
            state.modelName = reading.deviceName ?? state.modelName
            state.verified = reading.verified
            state.updated = Date()
            state.stale = false
            onReading?(mouse, reading)
        } else {
            state.stale = state.percent != nil
        }
        states[mouse.id] = state
    }

    /// Percent to show after `reading`: a reading without a known level keeps the previous one, or
    /// none (`nil`, shown as "--") if there is none yet; its own percent is never shown.
    static func percent(_ reading: BatteryReading, previous: Int?) -> Int? {
        reading.levelKnown ? reading.percent : previous
    }

    /// El mouse que se muestra en la barra: el elegido, o automático
    /// (el de menor batería con lectura; si no hay lecturas, el primero verificado).
    func primaryMouse(preferredID: String) -> DetectedMouse? {
        if !preferredID.isEmpty, let chosen = mice.first(where: { $0.id == preferredID }) { return chosen }
        let withReading = mice.filter { states[$0.id]?.percent != nil }
        if let lowest = withReading.min(by: { (states[$0.id]?.percent ?? 101) < (states[$1.id]?.percent ?? 101) }) {
            return lowest
        }
        return mice.first { $0.driver.status == .verified } ?? mice.first
    }
}
