import Foundation

/// HyperX wireless headsets (VID `0x0951` Kingston, `0x03F0` HP). Read-only: every request is a
/// status query sent as an output report (report ID first), answered by an input report that
/// echoes the request header. With the headset off there is no reply (`nil`).
///
/// - **Cloud Flight Wireless** (`0951:1723`, `0951:16C4`): `21 FF 05` zero-padded to 20 bytes;
///   reply `21 FF 05 <mV hi> <mV lo> …` (big-endian millivolts), mapped to a percent with
///   HyperHeadset's threshold table. From 4116 mV on the headset is charging and the voltage is the
///   charger's, so the level is unknown: the reading says so and Cheddar keeps the last level.
///   Power (`64 01`/`64 03`), mute (`65 …`) and volume reports are ignored. Verified in Cheddar on
///   `0951:1723`: `21 FF 05 0F 5D` = 3933 mV → 85 %. Measured there: unplugged, a steady 3929 mV;
///   5–10 s after plugging the cable it passes 4116 mV (3981, 4115, 4238, 4391) and settles at
///   4406–4426 mV while charging; unplugged, it drops at once to 3950 mV and then decays slowly.
///   Near full and unplugged it also sits at a steady 4013 mV. Once plugged in the voltage climbs
///   from the battery's own, so any sample below 4116 mV may be the charge ramp: on every such
///   reading the driver takes a second sample 0.5 s later, and a rise of 20 mV or more is the ramp
///   (charging, level unknown); otherwise the second sample is the reading (`classify`). That
///   catches a read during the ramp from any starting level, at the cost of 0.5 s more per reading
///   while the headset is on and not charging.
/// - **Cloud II Wireless** (`03F0:0696`, `03F0:018B`): `06 FF BB 02` → byte 7 = percent;
///   `06 FF BB 03` → byte 4 = charging state.
/// - **Cloud Alpha Wireless** (`03F0:098D`): `21 BB 0B` → byte 3 = percent; `21 BB 0C` → byte 3 = charging state.
/// - **Cloud III S Wireless** (`03F0:02CC`, collection `01C0:0001`): `0C 02 03 01 00 06` (64 bytes)
///   → byte 6 = percent (`FF` = headset off); `0C 02 03 01 00 48` → byte 6 = charging state.
///
/// Charging state: 0 not charging, 1 charging, 2 full. A Cloud Flight interface has several
/// collections and the reply arrives through any of them: the driver claims one so the headset is
/// listed once. Sources: LennardKittner/HyperHeadset (MIT, threshold table and all four
/// protocols), srn/hyperx-cloud-flight-wireless and kondinskis/hyperx-cloud-flight (MIT, Cloud
/// Flight) and Sapd/HeadsetControl (GPL-3.0, facts only).
struct HyperXHeadsetDriver: BatteryDriver {
    let id: String
    let displayName = "HyperX (headset)"
    let brand = "HyperX"
    let status: DriverStatus
    /// `VID << 16 | PID` keys this instance covers.
    let keys: Set<Int>

    /// A headset that answers with the percent: battery request and the byte with the level,
    /// charging request and the byte with its state, and the padded request length.
    struct Query {
        let battery: [UInt8], level: Int, charging: [UInt8], state: Int, length: Int
    }

    enum Kind { case cloudFlight, percent(Query) }

    static let cloudII = Query(battery: [0x06, 0xFF, 0xBB, 0x02], level: 7, charging: [0x06, 0xFF, 0xBB, 0x03], state: 4, length: 20)
    static let cloudAlpha = Query(battery: [0x21, 0xBB, 0x0B], level: 3, charging: [0x21, 0xBB, 0x0C], state: 3, length: 64)
    static let cloudIIIS = Query(battery: [0x0C, 0x02, 0x03, 0x01, 0x00, 0x06], level: 6,
                                 charging: [0x0C, 0x02, 0x03, 0x01, 0x00, 0x48], state: 6, length: 64)

    static func key(_ vid: Int, _ pid: Int) -> Int { vid << 16 | pid }

    /// Model, protocol and the collection the driver claims (`nil`: the interface's primary one).
    static let models: [Int: (name: String, proto: Kind, collection: HIDUsagePair?)] = [
        key(0x0951, 0x1723): ("HyperX Cloud Flight Wireless", .cloudFlight, HIDUsagePair(page: 0xFF90, usage: 0x0303)),
        key(0x0951, 0x16C4): ("HyperX Cloud Flight Wireless", .cloudFlight, HIDUsagePair(page: 0xFF53, usage: 0x0303)),
        key(0x03F0, 0x0696): ("HyperX Cloud II Wireless", .percent(cloudII), HIDUsagePair(page: 0xFF90, usage: 0x0303)),
        key(0x03F0, 0x018B): ("HyperX Cloud II Wireless", .percent(cloudII), HIDUsagePair(page: 0xFF90, usage: 0x0303)),
        key(0x03F0, 0x098D): ("HyperX Cloud Alpha Wireless", .percent(cloudAlpha), nil),
        key(0x03F0, 0x02CC): ("HyperX Cloud III S Wireless", .percent(cloudIIIS), HIDUsagePair(page: 0x01C0, usage: 0x0001)),
    ]

    /// The model tested in Cheddar; it shows up even with experimental drivers off.
    static let verified = HyperXHeadsetDriver(id: "hyperx-cloud-flight", status: .verified, keys: [key(0x0951, 0x1723)])
    static let others = HyperXHeadsetDriver(id: "hyperx-headset", status: .experimental,
                                            keys: Set(models.keys).subtracting(verified.keys))

    func matches(_ info: HIDDeviceInfo) -> Bool {
        let k = Self.key(info.vendorID, info.productID)
        guard keys.contains(k), let model = Self.models[k], info.maxOutputReportSize > 0 else { return false }
        return model.collection.map { $0 == HIDUsagePair(page: info.usagePage, usage: info.usage) } ?? info.isPrimaryCollection
    }

    func modelName(for info: HIDDeviceInfo) -> String? { Self.models[Self.key(info.vendorID, info.productID)]?.name }

    func kind(for info: HIDDeviceInfo) -> DeviceKind? { .headset }

    func read(_ info: HIDDeviceInfo) -> BatteryReading? {
        guard let model = Self.models[Self.key(info.vendorID, info.productID)],
              let channel = HIDChannel(info) else { return nil }
        switch model.proto {
        case .cloudFlight:
            let sample = { Self.send(channel, [0x21, 0xFF, 0x05], length: 20, accept: Self.millivolts) }
            guard let first = sample() else { return nil }
            var second: Int?
            if first < Self.chargingMillivolts {
                Thread.sleep(forTimeInterval: 0.5)  // off the UI: DeviceManager's read queue or --print
                second = sample()
            }
            return Self.classify(first: first, second: second)
        case .percent(let query):
            guard var reading = Self.send(channel, query.battery, length: query.length, accept: { Self.parse($0, query) })
            else { return nil }
            reading.charging = Self.send(channel, query.charging, length: query.length) { Self.parseCharging($0, query) }
            return reading
        }
    }

    /// Sends `request` zero-padded to `length` as an output report and waits for a reply `accept` takes.
    private static func send<T>(_ channel: HIDChannel, _ request: [UInt8], length: Int, accept: ([UInt8]) -> T?) -> T? {
        let report = request + [UInt8](repeating: 0, count: length - request.count)
        return channel.listen(timeout: 1.0, send: { channel.setOutput(reportID: request[0], report) }, accept: accept)
    }

    /// HyperHeadset's Cloud Flight table (MIT): reaching the n-th threshold (mV) gives 5·n %; below the first, 5 %.
    static let thresholds = [3328, 3584, 3674, 3704, 3732, 3744, 3754, 3764, 3774, 3784,
                             3794, 3804, 3824, 3840, 3860, 3890, 3910, 3940, 3960, 3970]

    static func percent(fromMillivolts millivolts: Int) -> Int { max(thresholds.filter { $0 <= millivolts }.count, 1) * 5 }

    /// Millivolts of a `21 FF 05` reply; any other report is `nil`.
    static func millivolts(_ r: [UInt8]) -> Int? {
        guard r.count >= 5, r.starts(with: [0x21, 0xFF, 0x05]) else { return nil }
        let millivolts = Int(r[3]) << 8 | Int(r[4])
        return millivolts > 0 ? millivolts : nil
    }

    /// A single sample, without the charge-ramp check.
    static func parseCloudFlight(_ r: [UInt8]) -> BatteryReading? { millivolts(r).map { classify(first: $0, second: nil) } }

    /// From this voltage on the headset is charging and the voltage is the charger's. Below it a
    /// sample may be the battery or the charge ramp on its way up: `read` takes a second one.
    static let chargingMillivolts = 4116

    /// A first sample below `chargingMillivolts` followed by a rise of 20 mV or more is the charge
    /// ramp; otherwise the second sample (if any) is the reading. Charging readings don't know the
    /// level (the table clamps to 100 %): `levelKnown` is `false` and DeviceManager keeps the last
    /// known level.
    static func classify(first: Int, second: Int?) -> BatteryReading {
        var millivolts = first
        if first < chargingMillivolts, let second {
            if second - first >= 20 {
                return BatteryReading(percent: percent(fromMillivolts: second), charging: true, levelKnown: false)
            }
            millivolts = second
        }
        let charging = millivolts >= chargingMillivolts
        return BatteryReading(percent: percent(fromMillivolts: millivolts), charging: charging, levelKnown: !charging)
    }

    /// Percent reply of `query`; 0 or `FF` (headset off) is no reading.
    static func parse(_ r: [UInt8], _ query: Query) -> BatteryReading? {
        guard r.count > query.level, r.starts(with: query.battery), (1...100).contains(r[query.level]) else { return nil }
        return BatteryReading(percent: Int(r[query.level]), charging: nil)
    }

    static func parseCharging(_ r: [UInt8], _ query: Query) -> Bool? {
        guard r.count > query.state, r.starts(with: query.charging) else { return nil }
        switch r[query.state] {
        case 0: return false
        case 1, 2: return true
        default: return nil
        }
    }
}
