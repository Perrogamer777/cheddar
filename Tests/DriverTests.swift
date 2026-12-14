// Pruebas sin dependencias: parsers de cada driver y comportamiento sin dispositivos.
// Ejecutar con `make test`.
import CoreGraphics
import Foundation

@main
enum DriverTests {
    static var failures = 0

    static func check(_ condition: Bool, _ message: String, line: Int = #line) {
        if condition { print("  ✓ \(message)") } else { failures += 1; print("  ✗ \(message) (línea \(line))") }
    }

    static func main() {
        print("Rongyuan (AJAZZ 2.4G 8K / Attack Shark R3)")
        check(RongyuanDriver.parse([0, 0, 0x64, 1, 1, 1, 2])?.percent == 100, "frame real 00 00 64 01 01 → mouse 100 % (dormido)")
        check(RongyuanDriver.parse([0, 0, 0x64, 1, 0, 1, 2])?.percent == 100, "frame real con mouse despierto")
        check(RongyuanDriver.parse([1, 80, 55, 0, 0, 1])?.percent == 55, "teclado 80 % + mouse 55 %: se lee el slot del mouse")
        check(RongyuanDriver.parse([0, 0, 0, 0, 0, 0, 0]) == nil, "0 % = sin dato")
        check(RongyuanDriver.parse([0x05, 0xAD, 0x04, 0, 0, 0, 0]) == nil, "frame transitorio rechazado")
        check(RongyuanDriver.modelName(vendorID: 0x3151, productID: 0x402D, product: "AJAZZ 2.4G 8K") == "AJAZZ AJ159 Pro",
              "402D \"AJAZZ 2.4G 8K\" → AJAZZ AJ159 Pro")
        check(RongyuanDriver.modelName(vendorID: 0x3151, productID: 0x402D, product: "2.4G Wireless Mouse") == "Attack Shark R3",
              "402D \"2.4G Wireless Mouse\" → Attack Shark R3")
        check(RongyuanDriver.brand(of: "Akko 2.4G Wireless Receiver") == "Akko", "marca desde el nombre del receptor")

        print("AJAZZ Compx")
        var compx = [UInt8](repeating: 0, count: 33)
        compx[0] = 0x0C; compx[2] = 0x20; compx[6] = 0x10; compx[0x12] = 57; compx[0x13] = 1
        check(AjazzCompxDriver.parse(compx) == BatteryReading(percent: 57, charging: true), "57 % cargando")
        compx[6] = 0
        check(AjazzCompxDriver.parse(compx) == nil, "longitud 0 = sin dato")

        print("AJAZZ XCTECH")
        // Frame real (ferloom, ajazz_aj179.rs): 10 00 01 0b "N625" 00 00 11 01 00 4b 01 00 … 49 = 75 %.
        var n625 = [UInt8](repeating: 0, count: 32)
        n625[0...14] = [0x10, 0x00, 0x01, 0x0B, 0x4E, 0x36, 0x32, 0x35, 0, 0, 0x11, 0x01, 0x00, 0x4B, 0x01]
        n625[31] = 0x49
        check(AjazzXctechDriver.checksum(n625) == 0x49, "checksum del frame real N625 = 49")
        check(AjazzXctechDriver.parse(n625) == BatteryReading(percent: 75, charging: false, deviceName: "AJAZZ N625"),
              "device info N625 75 %")
        var asleep = n625; asleep[14] = 0; asleep[31] = AjazzXctechDriver.checksum(asleep)
        check(AjazzXctechDriver.parse(asleep) == nil, "receptor con enlace 0 = dormido")
        check(AjazzXctechDriver.parse(asleep, wired: true)?.percent == 75, "por cable el enlace 0 es válido")
        var info = n625; info[4...7] = [0x4D, 0x36, 0x32, 0x30]; info[12] = 1; info[13] = 96
        info[31] = AjazzXctechDriver.checksum(info)
        let x = AjazzXctechDriver.parse(info)
        check(x?.percent == 96 && x?.charging == true && x?.deviceName == "AJAZZ M620", "device info M620 96 % cargando")
        var badSum = info; badSum[31] &+= 1
        check(AjazzXctechDriver.parse(badSum) == nil, "checksum incorrecto rechazado")
        check(AjazzXctechDriver.parse([0xC0, 0x01, 87, 0])?.percent == 87, "push C0 01 87")
        check(AjazzXctechDriver.parse([0xC0, 0x00, 50]) == nil, "C0 00 = eco, no batería")

        print("Attack Shark")
        check(AttackSharkDriver.parse([3, 0x55, 0x40, 1, 72], productID: 0xFA60)
              == BatteryReading(percent: 72, charging: false, deviceName: "Attack Shark X11"), "X11 72 %")
        check(AttackSharkDriver.parse([3, 0x10, 0x40, 1, 9], productID: 0xFA60)?.percent == 90, "X6/R1 en decenas")
        check(AttackSharkDriver.parse([3, 0x55, 0x01, 0, 0], productID: 0xFA60) == nil, "parpadeo de enlace ignorado")
        // Frames reales citados: X8 Pro `03 08 40 01 41` = 65 % (Wireless-Device-Battery-Monitor,
        // misc_mice.cpp) y X8 SE `03 02 40 01 50` = 80 % (su test incott_driver_test.cpp).
        check(AttackSharkDriver.parse([3, 0x08, 0x40, 1, 0x41], productID: 0xFA65)
              == BatteryReading(percent: 65, charging: false, deviceName: "Attack Shark X8 Pro"), "X8 Pro 65 %")
        check(AttackSharkDriver.parse([3, 0x02, 0x40, 1, 0x50], productID: 0xFA60)?.deviceName == "Attack Shark X8 SE",
              "X8 SE 80 % con nombre")
        // X8 Plus = código de modelo 0x06 (tablas de BatteryTray y BrimDeck); frame sintético.
        check(AttackSharkDriver.parse([3, 0x06, 0x40, 3, 42], productID: 0xFA60)
              == BatteryReading(percent: 42, charging: true, deviceName: "Attack Shark X8 Plus", verified: true), "X8 Plus 42 % cargando")
        check(AttackSharkDriver.parse([3, 0x06, 0x43, 1, 30], productID: 0xFA60)?.percent == 30, "frame 0x43 aceptado")
        check(AttackSharkDriver.matches(vendorID: 0x1D57, productID: 0xFA60, usagePage: 0x000A, usage: 0), "1D57:FA60 página 000A")
        check(AttackSharkDriver.matches(vendorID: 0x1D57, productID: 0xFA62, usagePage: 0x000A, usage: 0), "1D57:FA62 página 000A")
        check(AttackSharkDriver.matches(vendorID: 0x1D57, productID: 0x2126, usagePage: 0x000A, usage: 0), "X8 Pro por cable 1D57:2126")
        check(AttackSharkDriver.matches(vendorID: 0x1D57, productID: 0xFA65, usagePage: 0xFF00, usage: 1), "FA65 firmware vendor FF00:0001")
        check(!AttackSharkDriver.matches(vendorID: 0x1D57, productID: 0xFA60, usagePage: 0x0001, usage: 2), "colección de mouse ignorada")

        print("Logitech")
        check(LogitechHIDPPDriver.percent(fromMillivolts: 4200) == 100, "4200 mV → 100 %")
        check(LogitechHIDPPDriver.percent(fromMillivolts: 3800) == 50, "3800 mV → 50 %")
        check(LogitechHIDPPDriver.percent(fromMillivolts: 3400) == 0, "3400 mV → 0 %")
        check(LogitechHIDPPDriver.parseUnified([62, 0x04, 0]) == BatteryReading(percent: 62, charging: false),
              "0x1004 soc 62 % descargando")
        check(LogitechHIDPPDriver.parseUnified([0, 0x08, 2])?.percent == 90, "0x1004 sin soc: flag full → ~90 %")
        check(LogitechHIDPPDriver.parseUnified([0, 0x08, 2])?.charging == true, "0x1004 estado 2 = cargando")
        check(LogitechHIDPPDriver.parseUnified([0, 0, 0]) == nil, "0x1004 sin datos")
        check(LogitechHIDPPDriver.parseRegister0D([80, 0, 0x50])?.charging == true, "registro 0x0D 80 % cargando")
        check(LogitechHIDPPDriver.parseRegister07([5, 0x00])?.percent == 50, "registro 0x07 nivel 5 → 50 %")
        var hidppRequest = [UInt8](repeating: 0, count: 20)
        hidppRequest[0] = 0x11; hidppRequest[1] = 0x01; hidppRequest[2] = 0x00; hidppRequest[3] = 0x0A
        var hidppReply = hidppRequest; hidppReply[4] = 0x06
        check(LogitechHIDPPDriver.parseResponse(hidppReply, request: hidppRequest) == .ok(Array(hidppReply[4..<20])),
              "respuesta larga a la petición")
        check(LogitechHIDPPDriver.parseResponse([0x10, 0x01, 0x8F, 0x00, 0x0A, 0x01, 0], request: hidppRequest) == .error(0x01),
              "8F … 01 = HID++ 1.0 (pasa a registros)")
        check(LogitechHIDPPDriver.parseResponse([0x10, 0x02, 0x8F, 0x00, 0x0A, 0x09, 0], request: hidppRequest) == nil,
              "error de otro dispositivo ignorado")
        check(LogitechHIDPPDriver.receiverPIDs.contains(0xC54D) && LogitechHIDPPDriver.receiverPIDs.contains(0xC52B),
              "receptores Lightspeed C54D y Unifying C52B")

        print("Razer")
        let r = RazerDriver.makeReport(transaction: 0x1F, commandClass: 0x07, command: 0x80, dataSize: 0x02)
        check(r.count == 90 && r[1] == 0x1F && r[6] == 0x07 && r[7] == 0x80, "estructura del report")
        check(r[88] == r[2..<88].reduce(0, ^), "CRC = XOR bytes 2…87")

        print("SteelSeries (rivalcfg / HaloBattery)")
        check(SteelSeriesDriver.parseAerox([0xD2, 0x04], command: 0xD2) == BatteryReading(percent: 15, charging: false),
              "Aerox 9 'd2 04' → 15 % (captura de HaloBattery #79)")
        check(SteelSeriesDriver.parseAerox([0x92, 0x95], command: 0x92) == BatteryReading(percent: 100, charging: true),
              "bit 7 = cargando, paso 21 → 100 %")
        check(SteelSeriesDriver.parseAerox([0x00, 0xD2, 0x0B], command: 0xD2)?.percent == 50, "report ID 00 delante tolerado")
        check(SteelSeriesDriver.parseAerox([0xD2, 0x00], command: 0xD2) == nil, "nivel 0 = dormido, no 0 %")
        check(SteelSeriesDriver.parseAerox([0x92, 0x05], command: 0xD2) == nil, "eco de otro comando rechazado")
        check(SteelSeriesDriver.parseRival([50, 0, 1]) == BatteryReading(percent: 50, charging: true), "Rival 3 (forma rivalcfg)")
        check(SteelSeriesDriver.parseRival([0xAA, 70, 0, 0]) == BatteryReading(percent: 70, charging: false), "Rival 3 (forma con eco)")
        check(SteelSeriesDriver.parseRival([50, 0, 7]) == nil, "byte de carga inválido rechazado")
        check(SteelSeriesDriver.models[0x1838]?.name == "SteelSeries Aerox 3 Wireless", "PID 1038:1838 → Aerox 3 Wireless")

        print("HyperX")
        let haste: [UInt8] = [0x51, 0, 0, 0x09, 0x4E, 0x00, 0x0A, 0x1B, 0x00, 0x92, 0x0F, 0x02, 0x04]
        check(HyperXDriver.parseHaste(haste) == BatteryReading(percent: 78, charging: false), "Haste: heartbeat 51 … 4e 00 → 78 %")
        check(HyperXDriver.parseHaste([0x51, 0, 0, 0x02, 0xEC, 0xAC]) == nil, "Haste: '02 ec ac' = sin datos")
        check(HyperXDriver.parseNgenuity([0x51, 0x02, 85, 1]) == BatteryReading(percent: 85, charging: true), "Haste 2: 51 02 85 01")
        check(HyperXDriver.parseNgenuity([0x51, 0x02, 85, 0xFF])?.charging == nil, "Haste 2: estado FF = carga desconocida")
        check(HyperXDriver.models[HyperXDriver.key(0x03F0, 0x028E)] != nil && HyperXDriver.models[HyperXDriver.key(0x03F0, 0x0F98)] != nil, "PIDs 03F0:028E y 03F0:0F98")

        print("Glorious / LAMZU Maya X (Sinowealth)")
        check(SinowealthDriver.parse([0xA1, 0, 2, 2, 0, 0x83, 0, 41]) == BatteryReading(percent: 41, charging: false),
              "a1 … 83 00 29 → 41 %")
        check(SinowealthDriver.parse([0, 0xA1, 0, 2, 2, 0, 0x83, 1, 36])?.charging == true, "con report ID delante, cargando")
        check(SinowealthDriver.parse([0xA4, 0, 2, 2, 0, 0x83, 0, 50]) == nil, "A4 dormido rechazado")
        check(SinowealthDriver.parse([0xA1, 0, 2, 8, 2, 0, 1, 0xFF]) == nil, "frame de SignalRGB (sin 83) rechazado")
        check(SinowealthDriver.glorious.models[0x2022] == "Glorious Model O Wireless", "PID 258A:2022 → Model O")
        check(SinowealthDriver.lamzuMayaX.models[0x001E] == "LAMZU Maya X", "PID 373E:001E → Maya X")
        // WLmouse Beast X Max por cable (HaloBattery wlmouse.py): 00 a1 00 02 02 00 83 01 60 = 96 %, cargando.
        check(SinowealthDriver.parse([0x00, 0xA1, 0x00, 0x02, 0x02, 0x00, 0x83, 0x01, 0x60, 0, 0, 0])
              == BatteryReading(percent: 96, charging: true), "WLmouse Beast X Max 96 % cargando (frame real)")
        check(SinowealthDriver.wlmouse.models[0xA880] == "WLmouse Beast X Max", "36A7:A880 → Beast X Max")
        check(SinowealthDriver.gwolves.models[0x3854] != nil, "G-Wolves receptor 8K 33E4:3854")

        print("Report 0x08 (Endgame Gear XM2we / DAREU / Fantech)")
        let r08 = Report08Driver.request()
        check(r08.count == 17 && r08[0] == 0x08 && r08[1] == 0x04 && r08[16] == 0x49, "petición 08 04 … 49")
        // DAREU A950 (HaloBattery dareu.py): 09 04 00 00 00 02 5a 00 … = 90 %, sin cargar.
        check(Report08Driver.parse([0x09, 0x04, 0, 0, 0, 0x02, 0x5A, 0x00]) == BatteryReading(percent: 90, charging: false),
              "DAREU A950 09 04 … 5a 00 → 90 %")
        var xm2we: [UInt8] = [0x09, 0x04, 0, 0, 0, 0x02, 77, 1] + [UInt8](repeating: 0, count: 9)
        xm2we[16] = Report08Driver.checksum(xm2we[0..<16])
        check(Report08Driver.parse(xm2we) == BatteryReading(percent: 77, charging: true), "XM2we 77 % cargando con checksum")
        xm2we[16] &+= 1
        check(Report08Driver.parse(xm2we) == nil, "checksum incorrecto rechazado")
        check(Report08Driver.parse([0x09, 0x04, 0x01, 0, 0, 0, 0, 0]) == nil, "estado 1 = ack vacío")
        check(Report08Driver.parse([0x08, 0x04, 0, 0, 0, 0x02, 8, 0], tenths: true)?.percent == 80, "Redragon Invader Pro en décimas")

        print("VAXEE")
        check(VaxeeDriver.request(0x0B).prefix(5) == [0x0E, 0xA5, 0x0B, 0x01, 0x01], "petición 0e a5 0b 01 01")
        check(VaxeeDriver.parse([0x0E, 0xA5, 0x0B, 0x01, 0x01, 17], command: 0x0B).flatMap(VaxeeDriver.percent(fromSteps:)) == 85,
              "0e a5 0b … 17 → 85 %")
        check(VaxeeDriver.parse([0x0E, 0xA5, 0x10, 0x01, 0x01, 1], command: 0x0B) == nil, "respuesta a otro comando rechazada")
        check(VaxeeDriver.percent(fromSteps: 21) == nil, "más de 20 pasos rechazado")

        print("Keychron")
        var kc = [UInt8](repeating: 0, count: 64)
        kc[0] = 0xB4; kc[1] = 0x06; kc[20] = 0x80 | 64
        check(KeychronDriver.parse(kc) == BatteryReading(percent: 64, charging: true), "b4 06 … byte20 = 0xC0 → 64 % cargando")
        kc[1] = 0x07
        check(KeychronDriver.parse(kc) == nil, "otro comando rechazado")

        print("Finalmouse")
        let fm = FinalmouseDriver.request(.battery)
        check(fm[0] == 0x04 && fm[1] == 2 && fm[2] == 0xA6 && fm.count == 64, "petición 04 02 a6 00")
        let fmFrame = FinalmouseDriver.parseFrame([0x05, 5, 0xA6, 3, 73, 0x10, 0x0F])
        check(fmFrame?.0 == 38 && fmFrame.flatMap { FinalmouseDriver.parseBatteryStatus($0.1) } == 73, "05 … 26 03 49 → 73 %")
        check(FinalmouseDriver.percent(fromMillivolts: 3880) == 50, "3,88 V → 50 % (curva XPanel)")
        check(FinalmouseDriver.percent(fromMillivolts: 0xFFFF) == nil, "voltaje inválido")

        print("ZOWIE")
        check(ZowieDriver.parseCW([0x68, 0x10, 80]) == BatteryReading(percent: 80, charging: nil), "EC-CW 4200 mV + 80 %")
        check(ZowieDriver.parseCW([0, 0, 0]) == nil, "EC-CW 0 mV = sin enlace")
        check(ZowieDriver.parseDW([0x09, 0x01, 0x85, 0, 0xC8])?.percent == 50, "DW 389 × 10 mV → 50 %")
        check(ZowieDriver.parseDW([0x09, 0xE6, 0x85, 0, 0xC8]) == nil, "DW E6 rechazado")

        print("Compx (Pulsar / VXE / ATK / LAMZU / VGN / Zaopin)")
        let request = CompxDriver.makeRequest(command: 0x04)
        check(request.count == 17 && request[0] == 0x08 && request[1] == 0x04 && request[16] == 0x49,
              "petición 08 04 … 49 (0x55 − 0x0C)")
        let pulsarID: [UInt8] = [0x10, 0, 0, 0, 0x03, 0x57, 0x1A, 0xE4, 0, 0, 0, 0, 0, 0, 0]
        check(CompxDriver.checksum(pulsarID[...]) == 0xE5, "checksum del frame real de Pulsar (… e5)")
        var reply: [UInt8] = [0x04, 0, 0, 0, 0x02, 0x5F, 0x01, 0x10, 0x3B, 0, 0, 0, 0, 0, 0]
        reply.append(CompxDriver.checksum(reply[...]))
        check(CompxDriver.parse([0x08] + reply) == BatteryReading(percent: 95, charging: true), "VXE R1 PRO: 95 % cargando")
        var bad = reply; bad[15] &+= 1
        check(CompxDriver.parse([0x08] + bad) == nil, "checksum incorrecto rechazado")
        check(CompxDriver.vxe.models[CompxDriver.key(0x3554, 0xF58A)] != nil, "PID 3554:F58A → VXE")
        check(CompxDriver.pulsar.models[CompxDriver.key(0x3710, 0x5406)] != nil, "PID 3710:5406 → Pulsar")
        // Attack Shark X8 Ultra (rescue-whale, PROTOCOL.md): mismo paquete; respuesta 04: dato 0 = %, dato 1 = 01 cargando.
        var x8u: [UInt8] = [0x04, 0, 0, 0, 0x02, 75, 0x01, 0, 0, 0, 0, 0, 0, 0, 0]
        x8u.append(CompxDriver.checksum(x8u[...]))
        check(CompxDriver.parse([0x08] + x8u) == BatteryReading(percent: 75, charging: true), "X8 Ultra: 75 % cargando")
        check(CompxDriver.attackShark.matches(vendorID: 0x3554, productID: 0xFB44, usagePage: 0xFF02, usage: 1),
              "3554:FB44 (receptor 8K X8 Ultra) con cualquier usage")
        check(CompxDriver.attackShark.matches(vendorID: 0x3554, productID: 0xFB43, usagePage: 0xFF02, usage: 2), "3554:FB43 por cable")
        check(CompxDriver.generic.matches(vendorID: 0x3554, productID: 0xFB99, usagePage: 0xFF02, usage: 2),
              "genérico atrapa otro PID 3554 con FF02/2")
        check(!CompxDriver.generic.matches(vendorID: 0x3554, productID: 0xFB99, usagePage: 0xFF02, usage: 1),
              "genérico exige usage 2")
        check(CompxDriver.all.firstIndex { $0.brand == "Attack Shark" }! < CompxDriver.all.firstIndex { $0.brand == "Compx" }!,
              "Attack Shark antes que el genérico")

        print("Colecciones HID secundarias (interfaces con varias top-level collections)")
        func detectOne(_ interfaces: [HIDDeviceInfo]) -> [DetectedMouse] {
            DeviceManager.choose(interfaces.flatMap(\.simulatedCollections).sorted {
                ($0.vendorID, $0.productID, $0.usagePage, $0.usage) < ($1.vendorID, $1.productID, $1.usagePage, $1.usage)
            }, includeExperimental: true)
        }
        // Issue #1: Attack Shark X8 Plus, receptor 1D57:FA60 en macOS (vía hub USB). Interfaz real:
        // PrimaryUsage 0001:0080, DeviceUsagePairs (1,128),(12,1),(10,0),(11,0); las demás interfaces del
        // receptor son teclado (1,6), mouse (1,2)+(1,1) y NKRO (1,6).
        let fa60 = HIDDeviceInfo(vendorID: 0x1D57, productID: 0xFA60, usagePage: 0x0001, usage: 0x0080,
                                 usagePairs: [HIDUsagePair(page: 0x0001, usage: 0x0080), HIDUsagePair(page: 0x000C, usage: 0x0001),
                                              HIDUsagePair(page: 0x000A, usage: 0x0000), HIDUsagePair(page: 0x000B, usage: 0x0000)],
                                 product: "2.4G Wireless Device", locationID: 1, maxInputReportSize: 5)
        let fa60Others = [
            HIDDeviceInfo(vendorID: 0x1D57, productID: 0xFA60, usagePage: 0x0001, usage: 0x0006, locationID: 1),
            HIDDeviceInfo(vendorID: 0x1D57, productID: 0xFA60, usagePage: 0x0001, usage: 0x0002,
                          usagePairs: [HIDUsagePair(page: 0x0001, usage: 0x0002), HIDUsagePair(page: 0x0001, usage: 0x0001)], locationID: 1),
            HIDDeviceInfo(vendorID: 0x1D57, productID: 0xFA60, usagePage: 0x0001, usage: 0x0006, locationID: 1),
        ]
        check(!AttackSharkDriver().matches(fa60), "la primaria 0001:0080 sola no basta")
        check(fa60.has(page: 0x000A) && fa60.hasPage(0x000C) && !fa60.has(page: 0x000A, usage: 2), "has(page:usage:) mira todas las colecciones")
        let fa60Detected = detectOne(fa60Others + [fa60])
        check(fa60Detected.count == 1 && fa60Detected.first?.driver.id == AttackSharkDriver().id
              && fa60Detected.first?.info.usagePage == 0x000A, "X8 Plus: un solo mouse, AttackShark en la colección 000A")
        check(fa60Others.flatMap(\.simulatedCollections).allSatisfy { !AttackSharkDriver().matches($0) },
              "las interfaces de teclado / mouse / NKRO no coinciden")
        check(detectOne(fa60Others).isEmpty, "sin la interfaz 000A no se detecta nada")
        check(AttackSharkDriver.parse([0x03, 0x06, 0x40, 0x01, 0x50], productID: 0xFA60)
              == BatteryReading(percent: 80, charging: false, deviceName: "Attack Shark X8 Plus", verified: true), "03 06 40 01 50 → X8 Plus 80 %")
        // Verificación por modelo (issue #1): solo el X8 Plus en FA60; el resto de modelos sigue experimental.
        check(AttackSharkDriver.parse([3, 0x08, 0x40, 1, 0x41], productID: 0xFA65)?.verified == false, "X8 Pro sigue experimental")
        check(AttackSharkDriver.parse([3, 0x06, 0x40, 1, 0x50], productID: 0xFA65)?.verified == false, "código 06 en FA65: sin verificar")
        if let x8 = fa60Detected.first, let reading = AttackSharkDriver.parse([0x03, 0x06, 0x40, 0x01, 0x64], productID: 0xFA60) {
            check(x8.cliLine(reading)
                  == "[Verified] Attack Shark X8 Plus (Attack Shark, 1D57:FA60): 100% · receiver: 2.4G Wireless Device",
                  "--print: modelo primero, verificado y receptor al final")
            var state = MouseState(); state.modelName = reading.deviceName; state.verified = reading.verified
            check(x8.displayName(state) == "Attack Shark X8 Plus" && x8.status(state) == .verified, "tarjeta: X8 Plus verificado")
            check(x8.displayName(nil) == "2.4G Wireless Device" && x8.status(nil) == .experimental, "sin lectura: nombre del receptor, experimental")
        } else {
            check(false, "X8 Plus detectado para la línea de --print")
        }
        check(DetectedMouse.displayName(model: "", fallback: "R") == "R", "modelo vacío → nombre del receptor")
        check(DetectedMouse.status(driver: .verified, modelVerified: false) == .verified, "driver verificado gana")
        if let descriptor = HIDDescriptorFixture.load("Tests/Fixtures/attackshark-x8plus-fa60.hex") {
            let collections = HIDDescriptorFixture.topLevelCollections(descriptor)
            check(collections.map { HIDUsagePair(page: $0.page, usage: $0.usage) } == fa60.usagePairs,
                  "fixture (issue #1): las colecciones del descriptor = DeviceUsagePairs")
            check(collections.first { $0.page == 0x000A }?.inputReportIDs == [0x03], "fixture: 000A usa el input report 03 (el que filtra listen)")
            check(collections.filter { $0.page != 0x000A }.allSatisfy { !$0.inputReportIDs.contains(0x03) },
                  "fixture: ninguna otra colección emite el report 03")
        } else {
            check(false, "fixture Tests/Fixtures/attackshark-x8plus-fa60.hex legible")
        }
        // AJAZZ 3151:402D: su colección FFFF:0002 es la primaria de su propia interfaz.
        let ajazz = HIDDeviceInfo(vendorID: 0x3151, productID: 0x402D, usagePage: 0xFFFF, usage: 0x0002,
                                  product: "AJAZZ 2.4G 8K", maxInputReportSize: 64, maxOutputReportSize: 64, maxFeatureReportSize: 64)
        check(ajazz.simulatedCollections.count == 1, "una sola colección si no hay pairs")
        // Un driver específico en una colección vendor secundaria gana a uno de menor prioridad.
        let compxSecondary = HIDDeviceInfo(vendorID: 0x3554, productID: 0xF58A, usagePage: 0x0001, usage: 0x0002,
                                           usagePairs: [HIDUsagePair(page: 0x0001, usage: 0x0002), HIDUsagePair(page: 0xFF02, usage: 0x0002)],
                                           maxOutputReportSize: 16)
        check(detectOne([compxSecondary]).first?.driver.id == CompxDriver.vxe.id, "Compx: FF02:0002 secundaria detectada")

        print("Ninjutso Sora V3")
        check(NinjutsoDriver.parseValue([6, 0x12, 0, 0, 1, 0, 1, 0, 80], command: 0x12) == 80, "06 12 … 50 → 80 %")
        check(NinjutsoDriver.parseValue([6, 0x11, 0, 0, 1, 0, 1, 0, 1], command: 0x12) == nil, "comando distinto rechazado")

        print("Darmoshark (Nordic)")
        check(DarmosharkDriver.makeRequest(wireless: false)[63] == 30, "checksum cable = 30 (doc)")
        let rx = DarmosharkDriver.makeRequest(wireless: true)
        check(rx[0] == 0x41 && rx.reduce(0) { $0 + Int($1) } % 256 == 0xA1, "receptor: 0x41 y suma 0xA1")
        var dms = [UInt8](repeating: 0, count: 64); dms[0] = 0x41; dms[3] = 1; dms[6] = 63
        check(DarmosharkDriver.parse(dms)?.percent == 63, "formato legacy: nivel en byte 6")
        dms[6] = 0x15; dms[7] = 0x19; dms[11] = 63
        check(DarmosharkDriver.parse(dms)?.percent == 63, "formato v2: nivel en byte 11")

        print("Modelos nuevos (more-models)")
        // Pulsar ReadCIDMID, frame real (HaloBattery): 08 10 00 00 00 03 57 1a e4 00 … e5 → cid 87, mid 26.
        var cidmid: [UInt8] = [0x10, 0, 0, 0, 0x03, 0x57, 0x1A, 0xE4, 0, 0, 0, 0, 0, 0, 0]
        cidmid.append(CompxDriver.checksum(cidmid[...]))
        check(cidmid[15] == 0xE5, "ReadCIDMID: checksum e5 como el frame real")
        let cidMid = CompxDriver.parseModel([0x08] + cidmid)
        check(cidMid.map { PulsarModels.name(cid: $0.cid, mid: $0.mid) } == "Pulsar X2N CrazyLight Mini", "cid 87 / mid 26 → X2N CrazyLight Mini")
        check(PulsarModels.name(cid: 12, mid: 26) == nil, "otro customer id no se nombra")
        check(CompxDriver.vgn.models[CompxDriver.key(0x391D, 0x1A30)] == "VGN Dragonfly F2 Turbo", "VGN 391D:1A30")
        check(CompxDriver.vxe.models[CompxDriver.key(0x373B, 0x11D9)] == "ATK A9 Ultimate", "ATK 373B:11D9")
        check(CompxDriver.others.models[CompxDriver.key(0x35BB, 0xD3FA)] != nil
              && CompxDriver.others.models[CompxDriver.key(0x1B1C, 0x2B2A)] != nil, "HECATE y Corsair Sabre v2 Pro")
        check(!CompxDriver.generic.matches(vendorID: 0x3554, productID: 0xFA09, usagePage: 0xFF02, usage: 2),
              "teclado Compx / AULA F75 3554:FA09 excluido")
        let aula = HIDDeviceInfo(vendorID: 0x3554, productID: 0xFB40, usagePage: 0xFF02, usage: 2, maxOutputReportSize: 20)
        check(!CompxDriver.generic.matches(aula), "3554:FB40 con reports de 20 bytes (AULA) no es Compx")
        let sonix = PulsarSonixDriver.makeRequest()
        check(Array(sonix[0...3]) == [0, 0x08, 0x81, 0x01] && sonix[62] == 0x8A && sonix[63] == 0, "Pulsar X2 V3: 00 08 81 01 … suma 8A 00")
        var sonixReply = [UInt8](repeating: 0, count: 64); sonixReply[1...3] = [0x08, 0x81, 0x01]; sonixReply[6] = 77
        check(PulsarSonixDriver.parse(sonixReply) == 77, "Pulsar X2 V3: nivel en el byte 6")
        check(SinowealthDriver.parse([0, 0xA1, 0, 2, 2, 0, 0x83, 0, 0x59]) == BatteryReading(percent: 89, charging: false),
              "Hitscan Hyperlight X: 00 a1 00 02 02 00 83 00 59 → 89 %")
        check(SinowealthDriver.parse([0xA1, 0, 2, 2, 0, 0x83, 64, 1], swappable: true) == BatteryReading(percent: 64, charging: true),
              "Attack Shark R6: orden <nivel> <carga>")
        check(SinowealthDriver.parse([0xA1, 0, 2, 2, 0, 0x83, 0, 64], swappable: true)?.percent == 64, "Attack Shark R6: orden <carga> <nivel>")
        check(SinowealthDriver.attackSharkUltra.models[0x0047] == "Attack Shark R5 Ultra", "373E:0047 → R5 Ultra")
        var m3 = [UInt8](repeating: 0, count: 64); m3[0...6] = [0x41, 0, 0x8C, 0x01, 0, 0x01, 58]
        check(DarmosharkDriver.parse(m3) == BatteryReading(percent: 58, charging: true), "Darmoshark M3 PRO: 8C 01 00 01 3A → 58 % cargando")
        check(NinjutsoDriver.levelOK(0, asksOnline: true) && !NinjutsoDriver.levelOK(0, asksOnline: false), "Ten admite 0 %, Sora V3 no")
        var sora = [UInt8](repeating: 0, count: 32); sora[0] = 5; sora[1] = 0x15; sora[9] = 0; sora[12] = 1
        check(NinjutsoSoraV2Driver.parse(sora, cable: false)?.percent == 100, "Sora V2: nivel 0 = 100 %")
        sora[9] = 40; sora[12] = 0
        check(NinjutsoSoraV2Driver.parse(sora, cable: false) == nil && NinjutsoSoraV2Driver.parse(sora, cable: true)?.percent == 40,
              "Sora V2: en línea 0 = dormido por receptor, válido por cable")
        check(HyperXDriver.parseDart([0x51, 0, 0, 0x03, 66, 1]) == BatteryReading(percent: 66, charging: true), "Pulsefire Dart: 51 00 00 03 42 01")
        check(HyperXDriver.models[HyperXDriver.key(0x03F0, 0x0DA0)]?.name == "HyperX Pulsefire Haste 2 Mini", "03F0:0DA0 → Haste 2 Mini")
        let aj139 = AjazzAJ139Driver.makeRequest()
        check(Array(aj139[0...4]) == [0x55, 0x30, 0xA5, 0x2E, 0x2E], "AJ139: 55 30 A5 2E 2E (PROTOCOL.md)")
        var aj139Reply = [UInt8](repeating: 0, count: 64); aj139Reply[0...1] = [0xAA, 0x30]; aj139Reply[8] = 91; aj139Reply[9] = 1
        check(AjazzAJ139Driver.parse(aj139Reply) == BatteryReading(percent: 91, charging: true), "AJ139: AA 30 … 5B 01")
        check(AjazzAJ139Driver.parse([0xAA, 0xFA, 0, 0, 0, 0, 0, 0, 50, 0]) == nil, "AJ139: AA FA espontáneo ignorado")
        var aj200 = [UInt8](repeating: 0, count: 128); aj200[0...3] = [0x0A, 0x13, 55, 0x00]; aj200[18] = 64; aj200[20] = 1
        check(AjazzAJ200Driver.parse(aj200) == BatteryReading(percent: 64, charging: false), "AJ200P: 0A 13 37 00 … 64 % inalámbrico")
        aj200[17] = 1; aj200[20] = 0
        check(AjazzAJ200Driver.parse(aj200)?.charging == true, "AJ200P: por cable y cargando")
        aj200[3] = 1
        check(AjazzAJ200Driver.parse(aj200) == nil, "AJ200P: estado de error rechazado")
        check(AjazzXctechDriver().modelName(for: HIDDeviceInfo(vendorID: 0x248A, productID: 0x5D2E, usagePage: 0xFF00, usage: 1))
              == "AJAZZ AJ179 V2 MAX", "248A:5D2E → AJ179 V2 MAX por cable")
        var asus = [UInt8](repeating: 0, count: 64); asus[0...1] = [0x12, 0x07]; asus[4] = 3
        check(AsusRogDriver.parse(asus, steps: true)?.percent == 75, "ASUS: modelos por pasos, 3 → 75 %")
        asus[4] = 0
        check(AsusRogDriver.parse(asus, steps: false) == nil, "ASUS: 0 sin cargar = en reposo")
        check(AsusRogDriver.isError([0xFF, 0xAA, 0]) && AsusRogDriver.isError([0, 0xFF, 0xAA]), "ASUS: FF AA = comando desconocido")
        var cm = [UInt8](repeating: 0, count: 16); cm[0...2] = [0x47, 0x81, 0x70]; cm[10] = 45; cm[11] = 0
        check(CoolerMasterDriver.parse(cm) == BatteryReading(percent: 45, charging: false, deviceName: "Cooler Master MM731"), "MM731: 47 81 70 … 2D 00")
        let cherry = CherryDriver.makeRequest()
        check(Array(cherry[0...7]) == [0x04, 0x72, 0x00, 0x1A, 0x03, 0, 0, 0x55], "CHERRY: 04 72 00 1A 03 00 00 55 (suma de 3…63)")
        var ml7 = [UInt8](repeating: 0, count: 21); ml7[0...1] = [0x51, 0x06]; ml7[4...7] = [0x8A, 0x24, 0x4E, 0xFF]
        ml7[10] = 0x09; ml7[11] = 70
        check(MachenikeDriver.parse(ml7, cable: false)?.reading == BatteryReading(percent: 70, charging: false), "Machenike L7: receptor conectado 70 %")
        ml7[10] = 0x01
        check(MachenikeDriver.parse(ml7, cable: false)?.connected == false, "Machenike L7: receptor sin mouse")
        var versa = [UInt8](repeating: 0, count: 64); versa[6] = 0x05; versa[8] = 83; versa[9] = 0x02
        check(MSIDriver.parseVersaPro(versa) == BatteryReading(percent: 83, charging: false), "MSI VERSA PRO: 05 … 53 02")
        var gm31 = [UInt8](repeating: 0, count: 64); gm31[0...1] = [0x0F, 0x20]; gm31[14] = 0x80 | 60
        check(MSIDriver.parseQuery(gm31) == BatteryReading(percent: 60, charging: true), "MSI GM31: byte 14 = BC → 60 % cargando")

        print("Registro: ids únicos y sin PIDs solapados")
        let ids = DriverRegistry.all.map(\.id)
        check(Set(ids).count == ids.count, "ids de driver únicos (\(ids.count))")
        let (overlaps, covered) = registryOverlaps()
        check(covered > 300, "el recorrido encuentra los PIDs de los drivers (\(covered) VID:PID)")
        check(overlaps.isEmpty, "ninguna colección VID:PID la reclaman dos drivers específicos"
              + (overlaps.isEmpty ? "" : ": " + overlaps.prefix(12).joined(separator: "; ")))

        print("Medir DPI")
        let dpi = DPIMath.dpi(counts: 3150, distance: 10, unit: .centimeters)
        check(dpi.map { abs($0 - 800.1) < 0.1 } == true && dpi.map { DPIMath.rounded($0) } == 800, "3150 cuentas en 10 cm → 800 DPI")
        check(DPIMath.dpi(counts: 6400, distance: 4, unit: .inches) == 1600, "6400 cuentas en 4 in → 1600 DPI")
        check(DPIMath.rounded(1624) == 1600 && DPIMath.rounded(1626) == 1650, "redondeo a pasos de 50")
        check(DPIMath.dominantCounts(x: -3150, y: 120) == 3150, "eje dominante (dirección negativa)")
        check(DPIMath.dpi(counts: 0, distance: 10, unit: .centimeters) == nil, "sin movimiento = sin resultado")
        check(DPIMath.dpi(counts: 100, distance: 0, unit: .centimeters) == nil, "distancia 0 rechazada")
        check(DPIMath.average([790, 800, 810]) == 800, "promedio de 3 mediciones")
        check((DPIMath.spread([780, 800, 820]) ?? 0) > 0.049, "dispersión relativa")

        print("Ajustes por software")
        let defaults = ExtraButton.defaults
        check(ButtonMapper.binding(forButton: 2, in: defaults) == nil, "botón 3 predeterminado pasa sin cambios")
        check(ButtonMapper.binding(forButton: 3, in: defaults)?.action == .back, "botón 4 → Atrás por defecto")
        check(ButtonMapper.binding(forButton: 0, in: defaults) == nil, "clic izquierdo nunca se intercepta")
        let back = ButtonBinding(action: .back).keyStroke
        check(back?.keyCode == 33 && back?.flags == .maskCommand, "Atrás = ⌘[")
        check(ButtonBinding(action: .forward).keyStroke?.keyCode == 30, "Adelante = ⌘]")
        let custom = ButtonBinding(action: .customShortcut,
                                   shortcut: KeyShortcut(keyCode: 0, modifiers: CGEventFlags.maskControl.rawValue | 0x100, display: "⌃A"))
        check(custom.keyStroke?.flags == .maskControl, "atajo personalizado: solo modificadores válidos")
        check(ButtonBinding(action: .customShortcut).passesThrough, "atajo sin grabar = no interceptar")
        check(ButtonMapper.binding(forButton: 4, in: [4: ButtonBinding(action: .disabled)])?.action == .disabled, "Desactivar se intercepta")

        let wheel = ScrollDelta(lines: 1, fixed: 1, point: 10)
        check(ScrollTransform.apply(wheel, options: ScrollOptions()) == wheel, "scroll sin cambios")
        check(ScrollTransform.apply(wheel, options: ScrollOptions(invert: true)) == ScrollDelta(lines: -1, fixed: -1, point: -10), "invertir")
        check(ScrollTransform.apply(wheel, options: ScrollOptions(speed: 3)) == ScrollDelta(lines: 3, fixed: 3, point: 30), "velocidad ×3")
        check(ScrollTransform.apply(wheel, options: ScrollOptions(speed: 0.25)).lines == 1, "velocidad baja no se come el clic")
        let accelerated = ScrollDelta(lines: -7, fixed: -6.8, point: -70)
        check(ScrollTransform.apply(accelerated, options: ScrollOptions(linear: true, lines: 3)) == ScrollDelta(lines: -3, fixed: -3, point: -30),
              "lineal: 3 líneas fijas, conserva el signo")
        check(ScrollTransform.apply(ScrollDelta(lines: 0, fixed: 0, point: 0), options: ScrollOptions(invert: true)).lines == 0, "evento vacío intacto")

        check(PointerMath.fixed(0.6875) == 45056, "aceleración 0,6875 = 45056 (valor de macOS)")
        check(PointerMath.resolution(forSensitivity: 1) == PointerMath.defaultResolution, "sensibilidad ×1 = 400 dpi")
        check(PointerMath.resolution(forSensitivity: 2) == 200 * 65536, "sensibilidad ×2 = 200 dpi")

        let thousand: [Double] = (0..<3000).map { (i: Int) -> Double in Double(i) / 1000 }
        let polling = PollingMath.analyze(thousand)
        check(polling?.nearest == 1000 && abs((polling?.average ?? 0) - 1000) < 1, "3000 reports en 3 s → 1000 Hz")
        let jittery: [Double] = (0..<1200).map { (i: Int) -> Double in
            let base = Double(i) / 500
            return i % 2 == 0 ? base + 0.0003 : base
        }
        check(PollingMath.analyze(jittery)?.nearest == 500, "500 Hz con jitter")
        check(PollingMath.analyze([0, 0.1]) == nil, "muy pocos reports = sin resultado")
        check(PollingMath.nearestStandard(7400) == 8000 && PollingMath.nearestStandard(130) == 125, "frecuencia estándar más cercana")

        print("Restablecer ajustes por software")
        let resetSuite = "cheddar-tests-reset-\(UUID())"
        let soft = Settings(defaults: UserDefaults(suiteName: resetSuite)!)
        // A custom acceleration was applied (the app saved the system's first), then everything is reset.
        soft.savedSystemAcceleration = 1.5
        soft.pointerOverride = true
        soft.disableAcceleration = true
        soft.pointerAcceleration = 2.5
        soft.pointerSensitivity = 2
        soft.buttonRemapEnabled = true
        soft.buttonBindings[ExtraButton.back.rawValue] = ButtonBinding(action: .disabled)
        soft.scrollInvertMouse = true
        soft.scrollSpeed = 3
        soft.scrollLinear = true
        soft.scrollLines = 5
        soft.resetSoftwareSettings()
        soft.savedSystemAcceleration = nil  // AppDelegate clears it right after the reset
        check(soft.pointerAcceleration == 1.5, "la aceleración vuelve a la del sistema guardada")
        check(!soft.pointerOverride && !soft.disableAcceleration && soft.pointerSensitivity == 1,
              "puntero: sin control de Cheddar, aceleración activa, sensibilidad ×1")
        check(!soft.buttonRemapEnabled && soft.buttonBindings == ExtraButton.defaults, "botones por defecto")
        check(!soft.scrollInvertMouse && soft.scrollSpeed == 1 && !soft.scrollLinear && soft.scrollLines == 3, "scroll por defecto")
        // The sensitivity slider takes control again; the app then applies `pointerAcceleration`.
        soft.pointerOverride = true
        soft.pointerSensitivity = 1.5
        check(soft.pointerAcceleration == 1.5, "mover la sensibilidad después usa la aceleración del sistema, no la vieja")
        check(Settings(defaults: UserDefaults(suiteName: resetSuite)!).pointerAcceleration == 1.5, "se guarda al reabrir")
        let unsaved = Settings(defaults: UserDefaults(suiteName: "cheddar-tests-reset-unsaved-\(UUID())")!)
        unsaved.pointerAcceleration = 2.5
        unsaved.resetSoftwareSettings()
        check(unsaved.pointerAcceleration == 0.6875, "sin aceleración guardada → la de fábrica de macOS (0,6875)")

        updateTests()
        splashTests()
        mainWindowTests()
        dockPinTests()
        quitTests()
        keyboardTests()

        print("Sin dispositivos / timeouts")
        let manager = DeviceManager(includeExperimental: true)
        let start = Date()
        let mice = manager.detect()
        check(Date().timeIntervalSince(start) < 2, "detección rápida (\(mice.count) mouse(s))")
        if let sonix = manager.allDevices().first(where: { $0.vendorID == 0x3151 && $0.usagePage == 0xFFFF }),
           let channel = HIDChannel(sonix) {
            let t = Date()
            let none: Int? = channel.listen(timeout: 0.4) { _ in nil }
            let elapsed = Date().timeIntervalSince(t)
            check(none == nil && elapsed < 1.0, String(format: "listen() respeta el timeout (%.2f s)", elapsed))
        } else {
            print("  – sin receptor AJAZZ conectado: se omite la prueba de timeout real")
        }

        print(failures == 0 ? "\nTodas las pruebas pasaron." : "\n\(failures) prueba(s) fallaron.")
        exit(failures == 0 ? 0 : 1)
    }
}
