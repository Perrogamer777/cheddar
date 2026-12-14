import Foundation
import IOKit.hid

/// Un driver sabe reconocer una colección HID de una marca y consultar su batería.
///
/// Regla del proyecto: los drivers son **solo lectura**. Pueden enviar consultas de estado,
/// pero nunca comandos que cambien la configuración del mouse.
protocol BatteryDriver {
    /// Identificador estable (se usa en ids y logs).
    var id: String { get }
    var displayName: String { get }
    var brand: String { get }
    var status: DriverStatus { get }

    /// `true` si esta colección HID es la que el driver usa para leer la batería.
    func matches(_ info: HIDDeviceInfo) -> Bool

    /// Consulta la batería. Bloquea (hasta unos segundos): llamar fuera del hilo principal.
    func read(_ info: HIDDeviceInfo) -> BatteryReading?

    /// Nombre de modelo conocido para este dispositivo (p. ej. a partir del PID), si lo hay.
    func modelName(for info: HIDDeviceInfo) -> String?

    /// Ajustes de hardware cuyo protocolo está documentado por otros proyectos pero
    /// **no verificado** en Cheddar (solo informativo: no se escriben).
    var documentedCapabilities: Set<MouseCapability> { get }

    /// Marca a mostrar para este dispositivo (por defecto, la del driver).
    func brand(for info: HIDDeviceInfo) -> String

    /// Tipo de dispositivo si el driver lo sabe; `nil` = deducirlo del nombre y las colecciones HID.
    func kind(for info: HIDDeviceInfo) -> DeviceKind?

    /// Dispositivo reconocido cuya batería todavía no se sabe leer: enlace al issue donde ayudar.
    var helpURL: URL? { get }
}

extension BatteryDriver {
    func modelName(for info: HIDDeviceInfo) -> String? { nil }
    var documentedCapabilities: Set<MouseCapability> { [] }
    func brand(for info: HIDDeviceInfo) -> String { brand }
    func kind(for info: HIDDeviceInfo) -> DeviceKind? { nil }
    var helpURL: URL? { nil }
}

/// Lista de drivers en orden de prioridad (el primero que coincide gana).
enum DriverRegistry {
    static let all: [any BatteryDriver] = [
        RongyuanDriver.verified,
        AjazzCompxDriver(),
        AjazzXctechDriver(),
        AjazzAJ139Driver(),
        AjazzAJ200Driver(),
        AttackSharkDriver(),
        LogitechHIDPPDriver(),
        RazerDriver(),
        SteelSeriesDriver(),
        HyperXDriver(),
        HyperXHeadsetDriver.verified,
        HyperXHeadsetDriver.others,
        SinowealthDriver.glorious,
        SinowealthDriver.lamzuMayaX,
        SinowealthDriver.wlmouse,
        SinowealthDriver.gwolves,
        SinowealthDriver.attackSharkUltra,
        SinowealthDriver.hitscan,
        VaxeeDriver(),
        ZowieDriver(),
        FinalmouseDriver(),
        KeychronDriver(),
        NinjutsoDriver(),
        NinjutsoSoraV2Driver(),
        PulsarSonixDriver(),
        AsusRogDriver(),
        CoolerMasterDriver(),
        CherryDriver(),
        MachenikeDriver(),
        MSIDriver(),
        DarmosharkDriver(),
        RongyuanDriver.others,
    ] + Report08Driver.all.map { $0 as any BatteryDriver }
      + CompxDriver.all.map { $0 as any BatteryDriver } + [
        GenericHIDBatteryDriver(),
        StandardHIDBatteryDriver(),
        // Al final: si un driver de arriba sabe leerlo, gana ese.
        KnownUnsupportedDriver.keychronLink,
    ]

    static func driver(for info: HIDDeviceInfo, includeExperimental: Bool) -> (any BatteryDriver)? {
        match(info, includeExperimental: includeExperimental)?.driver
    }

    /// El primer driver que coincide con la colección y su posición en el registro (prioridad).
    static func match(_ info: HIDDeviceInfo, includeExperimental: Bool) -> (driver: any BatteryDriver, rank: Int)? {
        for (rank, driver) in all.enumerated()
        where (includeExperimental || driver.status == .verified) && driver.matches(info) {
            return (driver, rank)
        }
        return nil
    }
}
