import Foundation
import UserNotifications

/// Pure rules for the low battery notification, one alarm per device (unit-tested in
/// `Tests/NotifierTests.swift`).
struct LowBatteryAlarm {
    /// Points above the threshold a device must reach before it can notify again. Many devices
    /// report in coarse steps (5, 10 or 25 %) that wobble at the edge, so re-arming right above the
    /// threshold would repeat the notification on every 15 → 20 → 15.
    static let rearmMargin = 5

    private var disarmed = Set<String>()

    /// Records a reading and returns `true` when the notification should be sent now: once per
    /// crossing, until the device charges or climbs above `threshold + rearmMargin`.
    mutating func evaluate(deviceID: String, percent: Int, charging: Bool?, threshold: Int, enabled: Bool) -> Bool {
        if charging == true || percent > threshold + Self.rearmMargin {
            disarmed.remove(deviceID)
            return false
        }
        guard percent <= threshold, enabled, !disarmed.contains(deviceID) else { return false }
        disarmed.insert(deviceID)
        return true
    }
}

/// Envía un aviso por mouse cuando la batería cruza el umbral, y se re-arma al recuperarse.
final class Notifier {
    private var alarm = LowBatteryAlarm()

    func requestAuthorization(_ completion: @escaping (Bool) -> Void = { _ in }) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
            DispatchQueue.main.async { completion(granted) }
        }
    }

    func evaluate(mouseID: String, name: String, kind: DeviceKind = .mouse, reading: BatteryReading, threshold: Int, enabled: Bool) {
        guard alarm.evaluate(deviceID: mouseID, percent: reading.percent, charging: reading.charging,
                             threshold: threshold, enabled: enabled) else { return }
        let content = UNMutableNotificationContent()
        content.title = L("Low battery")
        content.subtitle = kind.title
        content.body = L("%@ is at %@%%. Plug it in to charge.", name, "\(reading.percent)")
        content.sound = .default
        UNUserNotificationCenter.current().add(
            UNNotificationRequest(identifier: "low-battery-\(mouseID)", content: content, trigger: nil))
    }

    /// Avisa de una versión nueva, solo si el usuario ya autorizó las notificaciones
    /// (no pide permiso por su cuenta para no molestar).
    func notifyUpdate(version: String) {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            guard settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional else { return }
            let content = UNMutableNotificationContent()
            content.title = L("Cheddar update available")
            content.body = L("Version %@ is ready. Open it from the Cheddar menu.", version)
            center.add(UNNotificationRequest(identifier: "update-\(version)", content: content, trigger: nil))
        }
    }
}
