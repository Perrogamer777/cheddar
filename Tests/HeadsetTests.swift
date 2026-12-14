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
        check(Flight.rampBand.contains(3981) && ramp.charging == true && !ramp.levelKnown,
              "rampa al enchufar 3981 → 4115 mV → cargando, nivel desconocido (no un 100 % falso)")
        let nearFull = Flight.classify(first: 4013, second: 4014)
        check(Flight.rampBand.contains(4013) && nearFull == BatteryReading(percent: 100, charging: false),
              "4013 → 4014 mV estable (casi lleno, desenchufado) → 100 %, no cargando")
        check(Flight.classify(first: 3981, second: 3960) == BatteryReading(percent: 95, charging: false),
              "en la banda sin subir 20 mV → se usa la segunda muestra")
        check(!Flight.rampBand.contains(3929) && Flight.classify(first: 3929, second: nil) == BatteryReading(percent: 85, charging: false),
              "3929 mV (desenchufado) → una sola muestra, 85 % como antes")
        let charger = Flight.classify(first: 4238, second: nil)
        check(!Flight.rampBand.contains(4116) && !Flight.rampBand.contains(4238) && charger.charging == true && !charger.levelKnown,
              "≥ 4116 mV en la primera muestra → cargando sin segunda muestra")
        check(Flight.rampBand.contains(3940) && !Flight.rampBand.contains(3939), "la segunda muestra solo desde 3940 mV")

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

        print("Logitech G headsets (HID++ 0x1F20, experimentales)")
        typealias Logi = LogitechHIDPPDriver
        check(Logi.parseADC([0x0F, 0x3C, 0x01], curve: Logi.g933Curve) == BatteryReading(percent: 70, charging: false),
              "0x1F20 0f 3c 01 (3900 mV, válida) → 70 % (curva G933)")
        check(Logi.parseADC([0x0F, 0x3C, 0x03], curve: Logi.g933Curve) == BatteryReading(percent: 70, charging: true), "flags 03 = cargando")
        check(Logi.parseADC([0x0F, 0x3C, 0x02], curve: Logi.g933Curve) == nil, "bit 0 apagado = sin lectura")
        check(Logi.parseADC([0x00, 0x00, 0x01], curve: Logi.g933Curve) == nil && Logi.parseADC([0xFF, 0xFF, 0x01], curve: Logi.g933Curve) == nil,
              "0 mV / FFFF con bit válido = sin lectura (no un 0 % / 100 % falso)")
        check(Logi.parseADC([0x0B, 0xB8, 0x01], curve: Logi.g933Curve)?.percent == 0, "3000 mV sigue siendo una lectura (0 %)")
        check(Logi.parseADC([0x0F, 0x96, 0x01], curve: Logi.proCurve)?.percent == 75, "3990 mV → 75 % (curva PRO)")
        check([4200, 4100, 4025, 3700, 3150, 3000].map { Logi.percent(fromMillivolts: $0, curve: Logi.g933Curve) } == [100, 100, 90, 30, 0, 0],
              "curva G933: 4200/4100/4025/3700/3150/3000 mV → 100/100/90/30/0/0 %")
        check([4300, 4025, 3820, 3330, 3300].map { Logi.percent(fromMillivolts: $0, curve: Logi.g533Curve) } == [100, 75, 40, 0, 0],
              "curva G533: 4300/4025/3820/3330/3300 mV → 100/75/40/0/0 %")
        check([4150, 3990, 3805, 3705, 3000].map { Logi.percent(fromMillivolts: $0, curve: Logi.proCurve) } == [100, 75, 40, 13, 0],
              "curva PRO: 4150/3990/3805/3705/3000 mV → 100/75/40/13/0 %")
        check(Logi.percent(fromMillivolts: 3800) == 50, "curva LiPo de los mouses sin cambios")

        let g733 = HIDDeviceInfo(vendorID: 0x046D, productID: 0x0AB5, usagePage: 0xFF43, usage: 0x0202,
                                 product: "G733 Gaming Headset", maxInputReportSize: 20, maxOutputReportSize: 20)
        let g733Found = DeviceManager.choose([g733], includeExperimental: true)
        check(g733Found.count == 1 && g733Found.first?.driver.id == "logitech-hidpp20" && g733Found.first?.kind == .headset,
              "046D:0AB5 FF43:0202 → Logitech HID++, tipo audífonos")
        check(g733Found.first?.cliLine(BatteryReading(percent: 70, charging: true))
              == "[Experimental] Logitech G733 (Logitech, 046D:0AB5): 70% · headset · charging", "línea de --print del G733")
        check(DeviceManager.choose([g733], includeExperimental: false).isEmpty, "experimental: oculto sin experimentales")
        check(!Logi().matches(HIDDeviceInfo(vendorID: 0x046D, productID: 0x0AB5, usagePage: 0xFF00, usage: 0x0002)),
              "audífonos: solo la colección FF43:0202")
        check(!Logi().matches(HIDDeviceInfo(vendorID: 0x046D, productID: 0xC54D, usagePage: 0xFF43, usage: 0x0202)),
              "FF43:0202 solo para los PIDs de audífonos")

        let receiver = HIDDeviceInfo(vendorID: 0x046D, productID: 0xC54D, usagePage: 0xFF00, usage: 0x0002, product: "USB Receiver")
        let receiverFound = DeviceManager.choose([receiver], includeExperimental: true)
        check(receiverFound.count == 1 && receiverFound.first?.driver.id == "logitech-hidpp20" && receiverFound.first?.kind == .mouse
              && receiverFound.first?.name == "Logitech mouse (receiver USB Receiver)", "receptor Lightspeed C54D FF00:0002: mouse, como antes")
        check(Logi().matches(HIDDeviceInfo(vendorID: 0x046D, productID: 0xC54F, usagePage: 0xFF43, usage: 0x0302))
              && Logi().kind(for: receiver) == nil, "receptor PRO X3 FF43:0302 sigue reconocido")
    }
}
