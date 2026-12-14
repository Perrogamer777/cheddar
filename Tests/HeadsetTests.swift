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
        check(charging?.charging == true && charging?.levelKnown == false && charging?.percent == 100,
              "21 ff 05 11 3a (4410 mV, real cargando) → nivel desconocido, 100 % solo de respaldo")
        check(HyperXHeadsetDriver.parseCloudFlight([0x21, 0xFF, 0x05, 0x0F, 0x59])?.levelKnown == true, "3929 mV (desenchufado) → nivel conocido")
        check(HyperXHeadsetDriver.parseCloudFlight([0x21, 0xFF, 0x05, 0x0B, 0xB8])?.percent == 5, "3000 mV, bajo la tabla → 5 %")
        check(HyperXHeadsetDriver.parseCloudFlight([0x64, 0x03]) == nil, "64 03 (apagado) ignorado")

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
        check(DeviceManager.percent(unknown, previous: nil) == 100, "cargando sin lectura previa → valor de respaldo")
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
    }
}
