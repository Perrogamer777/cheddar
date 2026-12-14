import Foundation
import IOKit
import IOKit.hid

/// Mouses y teclados que macOS ya conoce (Bluetooth, Magic Mouse/Keyboard, Logitech/Keychron por
/// Bluetooth…): el sistema publica la propiedad `BatteryPercent` en el IORegistry, la misma que
/// muestra el menú de Bluetooth, bajo la colección o bajo otra interfaz del mismo dispositivo.
/// No se envía nada al dispositivo.
struct GenericHIDBatteryDriver: BatteryDriver {
    let id = "generic-hid-battery"
    let displayName = "macOS battery (Bluetooth)"
    let brand = "Bluetooth"
    let status = DriverStatus.verified

    /// Colecciones que identifican un mouse, puntero o teclado.
    static let usages: Set<Int> = [0x01, 0x02, 0x06]

    func matches(_ info: HIDDeviceInfo) -> Bool {
        // Excluye el trackpad/teclado internos (transporte FIFO/SPI/SPU).
        !info.isInternal && info.usagePage == 0x01 && Self.usages.contains(info.usage)
            && Self.batteryPercent(info) != nil
    }

    func brand(for info: HIDDeviceInfo) -> String { info.manufacturer.isEmpty ? brand : info.manufacturer }

    func kind(for info: HIDDeviceInfo) -> DeviceKind? {
        DeviceKind.infer(product: info.product, pairs: info.usagePairs) ?? (info.isKeyboard ? .keyboard : .mouse)
    }

    func read(_ info: HIDDeviceInfo) -> BatteryReading? {
        guard let percent = Self.batteryPercent(info), (0...100).contains(percent) else { return nil }
        return BatteryReading(percent: percent, charging: nil)
    }

    static func property(_ info: HIDDeviceInfo, _ key: String) -> Any? {
        let service = info.service
        guard service != IO_OBJECT_NULL else { return nil }
        return search(service, key) ?? siblingProperty(info, key)
    }

    static func batteryPercent(_ info: HIDDeviceInfo) -> Int? { property(info, "BatteryPercent") as? Int }

    /// ¿Es `(vid, pid, location)` otra interfaz del mismo dispositivo físico que `info`?
    /// Con LocationID 0 (desconocido) nunca, para no mezclar dos dispositivos del mismo modelo.
    static func isSibling(vid: Int, pid: Int, location: Int, of info: HIDDeviceInfo) -> Bool {
        location != 0 && vid == info.vendorID && pid == info.productID && location == info.locationID
    }

    /// `key` en el servicio o en cualquier servicio que cuelgue de él.
    private static func search(_ service: io_service_t, _ key: String) -> Any? {
        let options = IOOptionBits(kIORegistryIterateRecursively)
        return IORegistryEntrySearchCFProperty(service, kIOServicePlane, key as CFString, kCFAllocatorDefault, options)
    }

    /// Algunos dispositivos publican la batería bajo otra interfaz: el Magic Mouse por Bluetooth
    /// (macOS 26) la deja bajo la colección vendor `FF00:000B`, no bajo la del mouse `0001:0002`.
    private static func siblingProperty(_ info: HIDDeviceInfo, _ key: String) -> Any? {
        let matching = IOServiceMatching(kIOHIDDeviceKey) as NSMutableDictionary
        matching[kIOHIDVendorIDKey] = info.vendorID
        matching[kIOHIDProductIDKey] = info.productID
        var iterator: io_iterator_t = IO_OBJECT_NULL
        guard IOServiceGetMatchingServices(kIOMainPortDefault, matching, &iterator) == KERN_SUCCESS else { return nil }
        defer { IOObjectRelease(iterator) }
        while case let service = IOIteratorNext(iterator), service != IO_OBJECT_NULL {
            defer { IOObjectRelease(service) }
            func int(_ key: String) -> Int {
                (IORegistryEntryCreateCFProperty(service, key as CFString, kCFAllocatorDefault, 0)?
                    .takeRetainedValue() as? Int) ?? 0
            }
            if isSibling(vid: int(kIOHIDVendorIDKey), pid: int(kIOHIDProductIDKey), location: int(kIOHIDLocationIDKey),
                         of: info), let value = search(service, key) {
                return value
            }
        }
        return nil
    }
}
