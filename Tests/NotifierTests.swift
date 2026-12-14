// Tests for the low battery notification: once per crossing, with a margin before re-arming.
import Foundation

extension DriverTests {
    static func lowBatteryTests() {
        print("Aviso de batería baja")
        let threshold = 15
        /// Feeds one device's readings to a fresh alarm and returns which of them notify.
        func notifications(_ percents: [Int], enabled: Bool = true) -> [Bool] {
            var alarm = LowBatteryAlarm()
            return percents.map {
                alarm.evaluate(deviceID: "mouse", percent: $0, charging: false, threshold: threshold, enabled: enabled)
            }
        }
        check(notifications([40, 15, 15, 10, 5]) == [false, true, false, false, false],
              "avisa al cruzar el umbral y no repite mientras sigue baja")
        check(notifications([15, 20, 15, 20, 15]) == [true, false, false, false, false],
              "oscilar 15 → 20 → 15 no repite el aviso")
        check(notifications([15, 15 + LowBatteryAlarm.rearmMargin + 1, 15]) == [true, false, true],
              "subir sobre umbral + 5 y volver a bajar avisa de nuevo")
        check(notifications([10, 5, 10], enabled: false) == [false, false, false], "desactivado nunca avisa")

        var alarm = LowBatteryAlarm()
        func notify(_ id: String, _ percent: Int, charging: Bool? = false, enabled: Bool = true) -> Bool {
            alarm.evaluate(deviceID: id, percent: percent, charging: charging, threshold: threshold, enabled: enabled)
        }
        _ = notify("mouse", 10, enabled: false)
        check(notify("mouse", 10), "activarlo con la batería aún baja avisa")

        alarm = LowBatteryAlarm()
        _ = notify("mouse", 10)
        check(!notify("mouse", 10, charging: true), "cargando no avisa")
        check(notify("mouse", 10), "cargar re-arma: al desconectarlo con batería baja avisa de nuevo")
        _ = notify("mouse", 10, charging: nil)
        check(!notify("mouse", 10, charging: nil), "carga desconocida (nil) no re-arma")

        alarm = LowBatteryAlarm()
        check(notify("mouse", 10) && notify("keyboard", 12), "cada dispositivo avisa por su cuenta")
        _ = notify("mouse", 10, charging: true)
        check(notify("mouse", 10) && !notify("keyboard", 12), "re-armar un dispositivo no re-arma los demás")
    }
}
