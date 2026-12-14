import Foundation

/// Logitech HID++ (VID `0x046D`): receptores Unifying / Bolt / Nano / Lightspeed y mouses por cable.
///
/// Implementado desde la especificación pública de HID++ (sin copiar código de Solaar):
/// - Long report `0x11` (20 bytes): `11 <devIdx> <featIdx> <func<<4 | swId> <params…>`, en la
///   colección vendor `FF00:0002` (o `FF43:0302` en el receptor del PRO X3 SUPERSTRIKE).
/// - `IRoot` (índice 0x00), función 0 `getFeature(featureId)` → índice de la feature (0 = no existe).
/// - Batería, en orden de preferencia:
///   `0x1004` Unified Battery, función 1 `getStatus` → `[soc%, flags de nivel, estado, …]`
///   (si `soc` es 0 se usan los flags: 8 lleno, 4 bien, 2 bajo, 1 crítico);
///   `0x1000` Battery Level Status, función 0 → `[nivel%, siguiente, estado]`;
///   `0x1001` Battery Voltage, función 0 → `[mV hi, mV lo, flags]` (se convierte a %).
///   Estado: 0 descargando, 1 cargando, 2 casi lleno, 3 lleno, 4 carga lenta.
/// - Dispositivos HID++ 1.0 (sin tabla de features, responden error `0x01`): lectura de
///   registros con short report `10 <idx> 81 <reg>`: `0x0D` → `<%> … <estado>`,
///   `0x07` → `<nivel 7/5/3/1> <estado>`. Solo se **leen** registros (sub-id `0x81`).
/// - Errores: `<idx> 8F` (HID++ 1.0) o `<idx> FF` (2.0) + código: `0x08` slot vacío,
///   `0x09`/`0x04` emparejado pero apagado, `0x01` protocolo 1.0.
/// - Device index `0xFF` para conexión directa; `1…6` para dispositivos tras un receptor.
/// - Headsets (G733/G933/G935, G533, PRO / PRO X / PRO X 2 over HID++): collection
///   `FF43:0202` of the USB dongle, device index `0xFF` only (no reply = headset off; `1…6` are not
///   tried). Feature `0x1F20` ADC Measurement, function 0 → `[mV hi, mV lo, flags]`: flags bit 0 =
///   valid reading, bit 1 = charging. Millivolts → percent with a per-family curve, interpolated linearly.
///
/// PIDs de receptores: Solaar (`base_usb.py`, solo los datos) y HaloBattery (MIT, `C54F`).
/// Headsets: Sapd/HeadsetControl (GPL-3.0, facts only: PIDs and voltage curves) and Solaar
/// (GPL-2.0, facts only: `0x1F20` reply flags).
struct LogitechHIDPPDriver: BatteryDriver {
    let id = "logitech-hidpp20"
    let displayName = "Logitech (HID++)"
    let brand = "Logitech"
    let status = DriverStatus.experimental

    static let shortReportID: UInt8 = 0x10
    static let longReportID: UInt8 = 0x11
    static let softwareID: UInt8 = 0x0B
    static let timeout: TimeInterval = 0.3
    /// Una radio dormida tarda hasta ~0,5 s en contestar la primera petición.
    static let firstTimeout: TimeInterval = 0.8

    /// Receptores conocidos: Bolt, Unifying, Nano y Lightspeed.
    static let receiverPIDs: Set<Int> = [
        0xC548,                                                          // Bolt
        0xC52B, 0xC532,                                                  // Unifying
        0xC52F, 0xC518, 0xC51A, 0xC51B, 0xC521, 0xC525, 0xC526,          // Nano
        0xC52E, 0xC531, 0xC534, 0xC535, 0xC537,
        0xC539, 0xC53A, 0xC53D, 0xC53F, 0xC541, 0xC545, 0xC547, 0xC54D,  // Lightspeed
        0xC54F,                                                          // PRO X3 SUPERSTRIKE
    ]
    /// Receptor y mouse del PRO X3 SUPERSTRIKE: HID++ en `FF43:0301/0302`.
    static let proX3PIDs: Set<Int> = [0xC54F, 0xC0A9]

    /// Battery voltage curves (mV → %, highest first).
    typealias Curve = [(mv: Int, pct: Int)]
    static let g933Curve: Curve = [(4100, 100), (3950, 80), (3850, 60), (3750, 40), (3650, 20), (3500, 10), (3300, 5), (3150, 0)]
    static let g533Curve: Curve = [(4200, 100), (3850, 50), (3790, 30), (3750, 20), (3680, 5), (3330, 0)]
    static let proCurve: Curve = [(4150, 100), (3830, 50), (3780, 30), (3740, 20), (3670, 5), (3320, 0)]

    /// HID++ headsets by PID: model and voltage curve.
    static let headsets: [Int: (name: String, curve: Curve)] = [
        0x0A5B: ("Logitech G933", g933Curve), 0x0A87: ("Logitech G935", g933Curve),
        0x0AB5: ("Logitech G733", g933Curve), 0x0AFE: ("Logitech G733", g933Curve), 0x0B1F: ("Logitech G733", g933Curve),
        0x0A66: ("Logitech G533", g533Curve),
        0x0AA7: ("Logitech G PRO", proCurve),
        0x0AAA: ("Logitech G PRO X", proCurve), 0x0ABA: ("Logitech G PRO X", proCurve),
        0x0AFB: ("Logitech G PRO X 2", proCurve), 0x0AFC: ("Logitech G PRO X 2", proCurve),
    ]

    func matches(_ info: HIDDeviceInfo) -> Bool {
        guard info.vendorID == 0x046D else { return false }
        if Self.headsets[info.productID] != nil { return info.usagePage == 0xFF43 && info.usage == 0x0202 }
        if info.usagePage == 0xFF00 && info.usage == 0x02 { return true }
        return Self.proX3PIDs.contains(info.productID) && info.usagePage == 0xFF43 && info.usage == 0x0302
    }

    func modelName(for info: HIDDeviceInfo) -> String? {
        if let headset = Self.headsets[info.productID] { return headset.name }
        return Self.isReceiver(info) ? "Logitech mouse (receiver \(info.product.isEmpty ? "USB" : info.product))" : nil
    }

    func kind(for info: HIDDeviceInfo) -> DeviceKind? { Self.headsets[info.productID] != nil ? .headset : nil }

    static func isReceiver(_ info: HIDDeviceInfo) -> Bool {
        receiverPIDs.contains(info.productID) || info.product.localizedCaseInsensitiveContains("receiver")
    }

    func read(_ info: HIDDeviceInfo) -> BatteryReading? {
        guard let channel = HIDChannel(info) else { return nil }
        if let headset = Self.headsets[info.productID] { return readHeadset(channel, curve: headset.curve) }
        let indices: [UInt8] = Self.isReceiver(info) ? [1, 2, 3, 4, 5, 6] : [0xFF, 1, 2, 3, 4, 5, 6]
        for index in indices {
            if let reading = readBattery(channel, deviceIndex: index) { return reading }
        }
        return nil
    }

    enum Response: Equatable {
        case ok([UInt8])
        case error(UInt8)
        case timeout
    }

    private func readBattery(_ channel: HIDChannel, deviceIndex: UInt8) -> BatteryReading? {
        // El primer getFeature dice si hay algo en el slot y qué protocolo habla.
        switch featureIndex(channel, deviceIndex, feature: 0x1004, timeout: Self.firstTimeout) {
        case .timeout:
            return nil                                         // slot vacío o dormido
        case .error(let code):
            return code == 0x01 ? readRegisters(channel, deviceIndex: deviceIndex) : nil
        case .ok(let p):
            if p[0] != 0, case .ok(let s) = request(channel, deviceIndex, featureIndex: p[0], function: 1),
               let reading = Self.parseUnified(s) {
                return reading
            }
        }
        if case .ok(let p) = featureIndex(channel, deviceIndex, feature: 0x1000), p[0] != 0,
           case .ok(let s) = request(channel, deviceIndex, featureIndex: p[0], function: 0),
           (1...100).contains(s[0]) {
            return BatteryReading(percent: Int(s[0]), charging: Self.isCharging(s[2]))
        }
        if case .ok(let p) = featureIndex(channel, deviceIndex, feature: 0x1001), p[0] != 0,
           case .ok(let s) = request(channel, deviceIndex, featureIndex: p[0], function: 0) {
            let millivolts = Int(s[0]) << 8 | Int(s[1])
            guard (2500...4500).contains(millivolts) else { return nil }  // 0xFFFF = relleno
            return BatteryReading(percent: Self.percent(fromMillivolts: millivolts), charging: s[2] & 0x80 != 0)
        }
        return nil
    }

    /// `0x1004 getStatus`: `soc%`, o los flags de nivel si el dispositivo no informa porcentaje.
    static func parseUnified(_ s: [UInt8]) -> BatteryReading? {
        guard s.count >= 3 else { return nil }
        let percent: Int
        if (1...100).contains(s[0]) {
            percent = Int(s[0])
        } else if s[0] == 0 {
            let flags = s[1]
            if flags & 0x08 != 0 { percent = 90 } else if flags & 0x04 != 0 { percent = 50 }
            else if flags & 0x02 != 0 { percent = 20 } else if flags & 0x01 != 0 { percent = 5 } else { return nil }
        } else {
            return nil
        }
        return BatteryReading(percent: percent, charging: isCharging(s[2]))
    }

    /// Headset: index `0xFF` only; HID++ error or no reply (headset off) → `nil`.
    private func readHeadset(_ channel: HIDChannel, curve: Curve) -> BatteryReading? {
        guard case .ok(let p) = featureIndex(channel, 0xFF, feature: 0x1F20, timeout: Self.firstTimeout), p[0] != 0,
              case .ok(let s) = request(channel, 0xFF, featureIndex: p[0], function: 0) else { return nil }
        return Self.parseADC(s, curve: curve)
    }

    /// `0x1F20` function 0 parameters (frame bytes 4…6): `[mV hi, mV lo, flags]`.
    /// Flags bit 0 = valid reading (clear → `nil`), bit 1 = charging. A voltage outside 3000–4500 mV
    /// (0, `FFFF`) is no reading either, so it can't fire a 0 % notification.
    static func parseADC(_ s: [UInt8], curve: Curve) -> BatteryReading? {
        guard s.count >= 3, s[2] & 0x01 != 0 else { return nil }
        let mv = Int(s[0]) << 8 | Int(s[1])
        guard (3000...4500).contains(mv) else { return nil }
        return BatteryReading(percent: percent(fromMillivolts: mv, curve: curve), charging: s[2] & 0x02 != 0)
    }

    /// Linear interpolation on `curve` (highest mV first), clamped to 0…100.
    static func percent(fromMillivolts mv: Int, curve: Curve) -> Int {
        var pct = curve.last?.pct ?? 0
        if let first = curve.first, mv >= first.mv {
            pct = first.pct
        } else if case let (high, low)? = zip(curve, curve.dropFirst()).first(where: { mv >= $0.1.mv }) {
            pct = low.pct + Int((Double(high.pct - low.pct) * Double(mv - low.mv) / Double(high.mv - low.mv)).rounded())
        }
        return min(max(pct, 0), 100)
    }

    static func isCharging(_ status: UInt8) -> Bool? {
        switch status {
        case 0: false
        case 1, 2, 4: true
        case 3: false      // lleno
        default: nil
        }
    }

    // MARK: HID++ 1.0

    private func readRegisters(_ channel: HIDChannel, deviceIndex: UInt8) -> BatteryReading? {
        if let r = readRegister(channel, deviceIndex, register: 0x0D) { return Self.parseRegister0D(r) }
        if let r = readRegister(channel, deviceIndex, register: 0x07) { return Self.parseRegister07(r) }
        return nil
    }

    /// Registro 0x0D: `<%> <?> <estado: 0x30 descargando, 0x50 cargando, 0x90 lleno>`.
    static func parseRegister0D(_ r: [UInt8]) -> BatteryReading? {
        guard r.count >= 3, (1...100).contains(r[0]) else { return nil }
        let charging: Bool? = switch r[2] { case 0x30: false; case 0x50: true; case 0x90: false; default: nil }
        return BatteryReading(percent: Int(r[0]), charging: charging)
    }

    /// Registro 0x07: `<nivel 7 lleno / 5 bien / 3 bajo / 1 crítico> <estado>` (flag 0x21 = cargando).
    static func parseRegister07(_ r: [UInt8]) -> BatteryReading? {
        guard r.count >= 2 else { return nil }
        let percent: Int
        switch r[0] { case 7: percent = 90; case 5: percent = 50; case 3: percent = 20; case 1: percent = 5; default: return nil }
        return BatteryReading(percent: percent, charging: r[1] & 0x21 == 0x21)
    }

    /// Lectura (sub-id `0x81`) de un registro HID++ 1.0; devuelve sus parámetros.
    private func readRegister(_ channel: HIDChannel, _ deviceIndex: UInt8, register: UInt8) -> [UInt8]? {
        let report: [UInt8] = [Self.shortReportID, deviceIndex, 0x81, register, 0, 0, 0]
        let response: Response? = channel.listen(timeout: Self.timeout, send: {
            channel.setOutput(reportID: Self.shortReportID, report)
        }, accept: { frame -> Response? in
            guard frame.count >= 7, frame[0] == 0x10 || frame[0] == 0x11, frame[1] == deviceIndex else { return nil }
            if frame[2] == 0x8F || frame[2] == 0xFF { return frame[3] == 0x81 && frame[4] == register ? .error(frame[5]) : nil }
            guard frame[2] == 0x81, frame[3] == register else { return nil }
            return .ok(Array(frame[4...]))
        })
        if case .ok(let params) = response { return params }
        return nil
    }

    // MARK: HID++ 2.0

    /// Índice de una feature: `.ok([índice, …])` (índice 0 = no soportada), `.error` o `.timeout`.
    private func featureIndex(_ channel: HIDChannel, _ deviceIndex: UInt8, feature: UInt16,
                              timeout: TimeInterval = LogitechHIDPPDriver.timeout) -> Response {
        request(channel, deviceIndex, featureIndex: 0x00, function: 0,
                params: [UInt8(feature >> 8), UInt8(feature & 0xFF)], timeout: timeout)
    }

    /// Envía una petición larga y devuelve los 16 bytes de parámetros de la respuesta.
    private func request(_ channel: HIDChannel, _ deviceIndex: UInt8, featureIndex: UInt8, function: UInt8,
                         params: [UInt8] = [], timeout: TimeInterval = LogitechHIDPPDriver.timeout) -> Response {
        var report = [UInt8](repeating: 0, count: 20)
        report[0] = Self.longReportID
        report[1] = deviceIndex
        report[2] = featureIndex
        report[3] = (function << 4) | Self.softwareID
        for (i, byte) in params.prefix(16).enumerated() { report[4 + i] = byte }

        let response: Response? = channel.listen(timeout: timeout, send: {
            channel.setOutput(reportID: Self.longReportID, report)
        }, accept: { frame in Self.parseResponse(frame, request: report) })
        return response ?? .timeout
    }

    /// Respuesta a `request` (o su error), o `nil` si el frame es de otra cosa.
    static func parseResponse(_ frame: [UInt8], request: [UInt8]) -> Response? {
        guard frame.count >= 7, frame[0] == 0x10 || frame[0] == 0x11, frame[1] == request[1] else { return nil }
        if frame[2] == 0x8F || frame[2] == 0xFF {
            return frame[3] == request[2] && frame[4] == request[3] ? .error(frame[5]) : nil
        }
        guard frame[0] == 0x11, frame.count >= 20, frame[2] == request[2], frame[3] == request[3] else { return nil }
        return .ok(Array(frame[4..<20]))
    }

    /// Curva aproximada de una celda LiPo de 1S (mV → %), interpolada linealmente.
    static func percent(fromMillivolts mv: Int) -> Int {
        let curve: [(mv: Int, pct: Int)] = [
            (4150, 100), (4050, 90), (3970, 80), (3900, 70), (3840, 60),
            (3800, 50), (3770, 40), (3740, 30), (3700, 20), (3650, 10), (3500, 0),
        ]
        if mv >= curve[0].mv { return 100 }
        for (high, low) in zip(curve, curve.dropFirst()) where mv >= low.mv {
            let t = Double(mv - low.mv) / Double(high.mv - low.mv)
            return low.pct + Int((Double(high.pct - low.pct) * t).rounded())
        }
        return 0
    }
}
