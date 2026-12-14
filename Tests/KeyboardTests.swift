import Foundation

extension DriverTests {
    static func keyboardTests() {
        print("Report descriptor HID: batería estándar")
        // Teclado (ID 1) + Battery Strength 0…100 en un feature report (ID 5).
        let feature: [UInt8] = [
            0x05, 0x01, 0x09, 0x06, 0xA1, 0x01, 0x85, 0x01,
            0x05, 0x07, 0x19, 0xE0, 0x29, 0xE7, 0x15, 0x00, 0x25, 0x01, 0x75, 0x01, 0x95, 0x08, 0x81, 0x02,
            0x95, 0x01, 0x75, 0x08, 0x81, 0x01, 0xC0,
            0x05, 0x0C, 0x09, 0x01, 0xA1, 0x01, 0x85, 0x05,
            0x05, 0x06, 0x09, 0x20, 0x15, 0x00, 0x25, 0x64, 0x75, 0x08, 0x95, 0x01, 0xB1, 0x02, 0xC0,
        ]
        let parsedFeature = HIDReportDescriptor.parse(feature)
        check(parsedFeature.fields.filter { $0.usagePage == 0x07 }.count == 8, "8 modificadores (Usage Min/Max) como campos")
        let f = HIDBatteryFields.find(in: feature)
        check(f?.level.type == .feature && f?.level.reportID == 5 && f?.level.bitOffset == 0, "Battery Strength en feature ID 5")
        check(parsedFeature.reportLength(type: .feature, reportID: 5) == 2, "largo del report = ID + 1 byte")
        check(f?.reading(from: [0x05, 87]) == BatteryReading(percent: 87, charging: nil), "05 57 → 87 %")
        check(f?.reading(from: [0x04, 87]) == nil, "report con otro ID → sin lectura")
        check(f?.reading(from: [0x05, 140]) == nil, "fuera de rango → sin lectura")

        // Battery System en un input report (ID 3): constante de relleno, AbsoluteStateOfCharge 0…255 mal
        // codificado (25 FF = -1) y bit de carga.
        let input: [UInt8] = [
            0x05, 0x01, 0x09, 0x02, 0xA1, 0x01, 0x85, 0x03,
            0x75, 0x08, 0x95, 0x01, 0x81, 0x03,
            0x05, 0x85, 0x09, 0x65, 0x15, 0x00, 0x25, 0xFF, 0x75, 0x08, 0x95, 0x01, 0x81, 0x02,
            0x09, 0x44, 0x25, 0x01, 0x75, 0x01, 0x95, 0x01, 0x81, 0x02,
            0x75, 0x07, 0x95, 0x01, 0x81, 0x03, 0xC0,
        ]
        let i = HIDBatteryFields.find(in: input)
        check(i?.level.type == .input && i?.level.bitOffset == 8 && i?.level.logicalMax == 255,
              "AbsoluteStateOfCharge tras 1 byte de relleno, máximo 255 aunque venga como 25 FF")
        check(i?.charging?.bitOffset == 16, "bit Charging en el mismo report")
        check(i?.reading(from: [0x03, 0x00, 128, 0x01]) == BatteryReading(percent: 50, charging: true), "128/255 → 50 % cargando")
        check(i?.reading(from: [0x03, 0x00, 255, 0x00]) == BatteryReading(percent: 100, charging: false), "255 → 100 % sin cargar")
        check(HIDReportDescriptor.parse(input).reportLength(type: .input, reportID: 3) == 4, "largo del input report = 4")

        // Página extendida en un Usage de 4 bytes y prioridad de Battery Strength sobre RemainingCapacity.
        let both: [UInt8] = [
            0x05, 0x01, 0x09, 0x06, 0xA1, 0x01,
            0x0B, 0x66, 0x00, 0x85, 0x00, 0x15, 0x00, 0x25, 0x64, 0x75, 0x08, 0x95, 0x01, 0x81, 0x02,
            0x05, 0x06, 0x09, 0x20, 0x81, 0x02, 0xC0,
        ]
        let b = HIDBatteryFields.find(in: both)
        check(b?.level.usagePage == 0x06 && b?.level.bitOffset == 8, "Battery Strength preferido; usage de 4 bytes leído")
        check(b?.reading(from: [10, 42]) == BatteryReading(percent: 42, charging: nil), "sin report ID: byte 1 = 42 %")

        let mouseOnly: [UInt8] = [0x05, 0x01, 0x09, 0x02, 0xA1, 0x01, 0x05, 0x09, 0x19, 0x01, 0x29, 0x03,
                                  0x15, 0x00, 0x25, 0x01, 0x75, 0x01, 0x95, 0x03, 0x81, 0x02, 0xC0]
        check(HIDBatteryFields.find(in: mouseOnly) == nil, "mouse sin campos de batería → no coincide")
        check(HIDBatteryFields.find(in: [0x05, 0x06, 0x09]) == nil, "descriptor truncado no rompe el parser")

        print("Tipo de dispositivo")
        let kb = [HIDUsagePair(page: 1, usage: 6), HIDUsagePair(page: 0x0C, usage: 1)]
        let gaming = [HIDUsagePair(page: 1, usage: 2), HIDUsagePair(page: 1, usage: 6)]
        check(DeviceKind.infer(product: "Keychron K2", pairs: kb) == .keyboard, "colección de teclado → teclado")
        check(DeviceKind.infer(product: "2.4G Receiver", pairs: gaming) == .mouse, "receptor con mouse y teclado (macros) → mouse")
        check(DeviceKind.infer(product: "MX Keys", pairs: gaming) == .keyboard, "el nombre manda: MX Keys → teclado")
        check(DeviceKind.infer(product: "Magic Mouse", pairs: kb) == .mouse, "el nombre manda: Magic Mouse → mouse")
        check(DeviceKind.infer(product: "Receiver", pairs: [HIDUsagePair(page: 0xFF00, usage: 1)]) == nil, "solo vendor → sin tipo")
        let consumer = [HIDUsagePair(page: 0x0C, usage: 1), HIDUsagePair(page: 0xFF00, usage: 1)]
        check(DeviceKind.infer(product: "HyperX Cloud Flight Wireless Headset", pairs: consumer) == .headset, "…Wireless Headset → audífonos")
        check(DeviceKind.infer(product: "Gaming Headphones", pairs: kb) == .headset, "el nombre manda: Headphones → audífonos aunque declare teclado")
        check(DeviceKind.infer(product: "HyperX Cloud Flight", pairs: consumer) == nil, "Cloud sin «Headset» → sin tipo (lo dice el driver)")
        check([DeviceKind.other, .headset, .mouse, .keyboard].sorted() == [.mouse, .keyboard, .headset, .other],
              "orden de los grupos: mouses, teclados, audífonos, otros")

        print("Keychron Link (3434:D031): reconocido, sin batería todavía")
        let link = HIDDeviceInfo(vendorID: 0x3434, productID: 0xD031, usagePage: 0x01, usage: 0x06,
                                 usagePairs: [HIDUsagePair(page: 1, usage: 6), HIDUsagePair(page: 0x0C, usage: 1),
                                              HIDUsagePair(page: 0xFFC1, usage: 1)],
                                 product: "Keychron Link")
        let found = DeviceManager.choose(link.simulatedCollections, includeExperimental: true)
        check(found.count == 1 && found.first?.driver.id == "keychron-link", "una sola entrada, driver keychron-link")
        check(found.first?.kind == .keyboard, "tipo teclado")
        check(found.first?.helpURL?.absoluteString == "https://github.com/Wachitugo/cheddar/issues/2", "enlace al issue #2")
        check(found.first?.cliUnsupportedLine?.hasPrefix("[Needs data] Keychron (Link receiver) (Keychron, 3434:D031)") == true,
              "--print explica que falta información")
        check(KeychronDriver().matches(link.simulatedCollections[2]) == false, "el protocolo Ultra-Link no se usa en D031")
        check(DeviceManager.choose(link.simulatedCollections, includeExperimental: false).isEmpty, "sin experimentales no aparece")
        let ajazz = DeviceManager.choose(HIDDeviceInfo(vendorID: 0x3151, productID: 0x402D, usagePage: 0xFFFF, usage: 0x0002,
                                                       product: "AJAZZ 2.4G 8K").simulatedCollections, includeExperimental: true)
        check(ajazz.first?.kind == .mouse, "AJAZZ 2.4G 8K sigue siendo mouse")
        let groups = DeviceGroups.group(found + ajazz)
        check(groups.map(\.kind) == [.mouse, .keyboard], "Dispositivos agrupados: mouses primero, luego teclados")

        print("Umbral de batería baja por dispositivo")
        let s = Settings(defaults: UserDefaults(suiteName: "cheddar-tests-threshold-\(UUID())")!)
        s.lowThreshold = 15
        check(s.threshold(for: "kb") == 15 && s.threshold(for: nil) == 15, "sin umbral propio → el general")
        s.lowThresholdOverrides["kb"] = 30
        check(s.threshold(for: "kb") == 30 && s.threshold(for: "mouse") == 15, "umbral propio solo para ese dispositivo")
        check(s.level(for: 25, threshold: 30) == .critical && s.level(for: 25) == .low, "25 %: crítico con 30, bajo con 15")
    }
}
