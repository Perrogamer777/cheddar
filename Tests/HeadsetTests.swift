import Foundation

extension DriverTests {
    static func headsetTests() {
        print("HyperX Cloud Flight Wireless (0951:1723)")
        var reply = [UInt8](repeating: 0, count: 20)
        reply[0...4] = [0x21, 0xFF, 0x05, 0x0F, 0x5D]
        check(HyperXHeadsetDriver.parseCloudFlight(reply) == BatteryReading(percent: 85, charging: false),
              "frame real 21 ff 05 0f 5d (3933 mV) → 85 %")
        check(HyperXHeadsetDriver.parseCloudFlight([0x21, 0xFF, 0x05, 0x10, 0x20])?.charging == true, "21 ff 05 10 20 (4128 mV) → cargando")
        let charging = HyperXHeadsetDriver.parseCloudFlight([0x21, 0xFF, 0x05, 0x11, 0x3A])
        check(charging?.charging == true && charging?.levelKnown == false,
              "21 ff 05 11 3a (4410 mV, real cargando) → nivel desconocido")
        check(HyperXHeadsetDriver.parseCloudFlight([0x21, 0xFF, 0x05, 0x0F, 0x59])?.levelKnown == true, "3929 mV (desenchufado) → nivel conocido")
        check(HyperXHeadsetDriver.parseCloudFlight([0x21, 0xFF, 0x05, 0x0B, 0xB8])?.percent == 5, "3000 mV, bajo la tabla → 5 %")
        check(HyperXHeadsetDriver.parseCloudFlight([0x64, 0x03]) == nil, "64 03 (apagado) ignorado")

        typealias Flight = HyperXHeadsetDriver
        let ramp = Flight.classify(first: 3981, second: 4115)
        check(ramp.charging == true && !ramp.levelKnown,
              "rampa al enchufar 3981 → 4115 mV → cargando, nivel desconocido (no un 100 % falso)")
        let lowRamp = Flight.classify(first: 3920, second: 3990)
        check(lowRamp.charging == true && !lowRamp.levelKnown,
              "rampa desde batería baja 3920 → 3990 mV → cargando, nivel desconocido (no un 85 % falso)")
        let nearFull = Flight.classify(first: 4013, second: 4014)
        check(nearFull == BatteryReading(percent: 100, charging: false),
              "4013 → 4014 mV estable (casi lleno, desenchufado) → 100 %, no cargando")
        check(Flight.classify(first: 3981, second: 3960) == BatteryReading(percent: 95, charging: false),
              "sin subir 20 mV → se usa la segunda muestra")
        let low = Flight.classify(first: 3710, second: 3712)
        check(low.charging == false && low.levelKnown && low.percent == Flight.percent(fromMillivolts: 3712),
              "3710 → 3712 mV estable (batería baja) → nivel de la segunda muestra, no cargando")
        check(Flight.classify(first: 3710, second: nil) == BatteryReading(percent: Flight.percent(fromMillivolts: 3710), charging: false),
              "3710 mV sin segunda muestra → lectura de la primera")
        check(Flight.classify(first: 3929, second: nil) == BatteryReading(percent: 85, charging: false),
              "3929 mV (desenchufado) sin segunda muestra → 85 %")
        let charger = Flight.classify(first: 4238, second: nil)
        check(charger.charging == true && !charger.levelKnown,
              "≥ 4116 mV en la primera muestra → cargando sin segunda muestra")

        let flight = HIDDeviceInfo(vendorID: 0x0951, productID: 0x1723, usagePage: 0x000C, usage: 0x0001,
                                   usagePairs: [HIDUsagePair(page: 0x000C, usage: 0x0001), HIDUsagePair(page: 0xFFC0, usage: 0x0001),
                                                HIDUsagePair(page: 0xFF90, usage: 0x0303), HIDUsagePair(page: 0xFF00, usage: 0x0001)],
                                   product: "HyperX Cloud Flight Wireless", maxInputReportSize: 20, maxOutputReportSize: 64,
                                   maxFeatureReportSize: 64)
        let claimed = flight.simulatedCollections.filter { DriverRegistry.match($0, includeExperimental: true) != nil }
        check(claimed.map { HIDUsagePair(page: $0.usagePage, usage: $0.usage) } == [HIDUsagePair(page: 0xFF90, usage: 0x0303)],
              "una sola colección reclamada: FF90:0303")
        let found = DeviceManager.choose(flight.simulatedCollections, includeExperimental: false)
        check(found.count == 1 && found.first?.driver.id == "hyperx-cloud-flight" && found.first?.kind == .headset,
              "verificado (aparece sin experimentales), tipo audífonos")
        check(found.first?.cliLine(BatteryReading(percent: 85, charging: false))
              == "[Verified] HyperX Cloud Flight Wireless (HyperX, 0951:1723): 85% · headset", "línea de --print")
        let unknown = BatteryReading(percent: 100, charging: true, levelKnown: false)
        check(found.first?.cliLine(unknown)
              == "[Verified] HyperX Cloud Flight Wireless (HyperX, 0951:1723): level unknown · headset · charging",
              "línea de --print cargando: sin un 100 % falso")
        check(DeviceManager.percent(unknown, previous: 85) == 85, "cargando tras una lectura de 85 % → sigue en 85 %")
        check(DeviceManager.percent(unknown, previous: nil) == nil, "cargando sin lectura previa → sin nivel (--), no un 100 % inventado")
        check(DeviceManager.percent(BatteryReading(percent: 90, charging: false), previous: 85) == 90,
              "lectura normal reemplaza el porcentaje")

        print("HyperX Cloud II / Alpha / III S Wireless (experimentales)")
        check(HyperXHeadsetDriver.parse([0x06, 0xFF, 0xBB, 0x02, 0, 0x0F, 0x5D, 85], HyperXHeadsetDriver.cloudII)?.percent == 85,
              "Cloud II: 06 ff bb 02 … byte 7 = 85 %")
        check(HyperXHeadsetDriver.parseCharging([0x06, 0xFF, 0xBB, 0x03, 1], HyperXHeadsetDriver.cloudII) == true,
              "Cloud II: 06 ff bb 03 01 = cargando")
        check(HyperXHeadsetDriver.parse([0x21, 0xBB, 0x0B, 75], HyperXHeadsetDriver.cloudAlpha)?.percent == 75, "Alpha: 21 bb 0b 4b → 75 %")
        check(HyperXHeadsetDriver.parse([0x21, 0xBB, 0x0C, 1], HyperXHeadsetDriver.cloudAlpha) == nil, "Alpha: eco de carga no es nivel")
        check(HyperXHeadsetDriver.parse([0x0C, 0x02, 0x03, 0x01, 0x00, 0x06, 60], HyperXHeadsetDriver.cloudIIIS)?.percent == 60,
              "III S: 0c 02 03 01 00 06 3c → 60 %")
        check(HyperXHeadsetDriver.parse([0x0C, 0x02, 0x03, 0x01, 0x00, 0x06, 0xFF], HyperXHeadsetDriver.cloudIIIS) == nil,
              "III S: FF = audífonos apagados")

        let headsets = HyperXHeadsetDriver.others
        let alpha = HIDDeviceInfo(vendorID: 0x03F0, productID: 0x098D, usagePage: 0xFF00, usage: 0x0001,
                                  usagePairs: [HIDUsagePair(page: 0xFF00, usage: 0x0001), HIDUsagePair(page: 0x000C, usage: 0x0001)],
                                  maxOutputReportSize: 64)
        check(alpha.simulatedCollections.map(headsets.matches) == [true, false], "Alpha 03F0:098D: solo la colección primaria")
        let alphaNoOutput = HIDDeviceInfo(vendorID: 0x03F0, productID: 0x098D, usagePage: 0xFF00, usage: 0x0001)
        check(!headsets.matches(alphaNoOutput), "Alpha sin output report (maxOutputReportSize 0) → rechazado")
        let cloudII = HIDDeviceInfo(vendorID: 0x03F0, productID: 0x0696, usagePage: 0x000C, usage: 0x0001,
                                    usagePairs: [HIDUsagePair(page: 0x000C, usage: 0x0001), HIDUsagePair(page: 0xFF90, usage: 0x0303)],
                                    maxOutputReportSize: 20)
        check(cloudII.simulatedCollections.map(headsets.matches) == [false, true], "Cloud II 03F0:0696: solo FF90:0303")
        let cloudIIIS = HIDDeviceInfo(vendorID: 0x03F0, productID: 0x02CC, usagePage: 0x000C, usage: 0x0001,
                                      usagePairs: [HIDUsagePair(page: 0x000C, usage: 0x0001), HIDUsagePair(page: 0x01C0, usage: 0x0001)],
                                      maxOutputReportSize: 64)
        check(cloudIIIS.simulatedCollections.map(headsets.matches) == [false, true], "Cloud III S 03F0:02CC: solo 01C0:0001")
    }
}
