import Darwin
import Foundation
import IOKit

/// Samples SoC energy and ANE memory-controller requests.
struct SoCPowerSampler {
    private enum EnergyDomain: String, CaseIterable {
        case cpu = "CPU Energy"
        case gpu = "GPU Energy"
        case ane = "ANE"

        // macmon documents the AppleT6050CLPC IDs for macOS 27 in src/clpc.rs.
        var reportID: UInt64 {
            switch self {
            case .cpu: 0x0010_d3ab_60bb
            case .gpu: 0x0019_27cd_4ce5
            case .ane: 0x0018_8c0f_1c59
            }
        }
    }

    struct Reading {
        var cpuWatts: Double?
        var gpuWatts: Double?
        var aneWatts: Double?
        var memoryRequestPercent: Double?
    }

    private struct StateTicks {
        let selected: UInt64
        let total: UInt64
    }

    private let reader = Reader()
    private struct Counters {
        var nanojoules: [EnergyDomain: Int64] = [:]
        var floor: StateTicks?
    }

    private var previous: (counters: Counters, time: TimeInterval)?

    mutating func sample() -> Reading {
        guard let current = reader?.read() else {
            previous = nil
            return Reading()
        }

        let time = ProcessInfo.processInfo.systemUptime
        defer { previous = (current, time) }
        guard let previous, time > previous.time else { return Reading() }

        func watts(_ domain: EnergyDomain) -> Double? {
            guard let energy = current.nanojoules[domain], let earlier = previous.counters.nanojoules[domain],
                  energy >= earlier else { return nil }
            return Double(energy - earlier) / 1e9 / (time - previous.time)
        }

        func percent(_ current: StateTicks?, _ earlier: StateTicks?) -> Double? {
            guard let current, let earlier, current.selected >= earlier.selected, current.total > earlier.total else {
                return nil
            }
            let selectedDelta = current.selected - earlier.selected
            let totalDelta = current.total - earlier.total
            guard selectedDelta <= totalDelta else { return nil }
            return 100 * Double(selectedDelta) / Double(totalDelta)
        }

        return Reading(
            cpuWatts: watts(.cpu),
            gpuWatts: watts(.gpu),
            aneWatts: watts(.ane),
            memoryRequestPercent: percent(current.floor, previous.counters.floor)
        )
    }

    private final class Reader {
        private typealias CopyChannels = @convention(c) (UInt64, UInt64) -> Unmanaged<CFDictionary>?
        private typealias Subscribe = @convention(c) (
            UnsafeRawPointer?, CFMutableDictionary, UnsafeMutablePointer<Unmanaged<CFMutableDictionary>?>,
            UInt64, CFTypeRef?
        ) -> Unmanaged<CFTypeRef>?
        private typealias Sample = @convention(c) (
            CFTypeRef, CFMutableDictionary, CFTypeRef?
        ) -> Unmanaged<CFDictionary>?
        private typealias IntegerValue = @convention(c) (CFDictionary, Int32) -> Int64

        private typealias ChannelString = @convention(c) (CFDictionary) -> Unmanaged<CFString>?
        private typealias StateCount = @convention(c) (CFDictionary) -> Int32
        private typealias StateName = @convention(c) (CFDictionary, Int32) -> Unmanaged<CFString>?

        private let channelGroup: ChannelString
        private let channelSubgroup: ChannelString
        private let channelName: ChannelString
        private let stateCount: StateCount
        private let stateName: StateName
        private let stateResidency: IntegerValue
        private let library: UnsafeMutableRawPointer
        private var subscription: CFTypeRef?
        private var channels: CFMutableDictionary?
        private let sample: Sample
        private let integerValue: IntegerValue

        init?() {
            let version = ProcessInfo.processInfo.operatingSystemVersion
            guard version.majorVersion == 27,
                  let driverID = Self.driverID(),
                  let library = dlopen("/usr/lib/libIOReport.dylib", RTLD_NOW | RTLD_LOCAL) else {
                return nil
            }

            guard let copyChannels = dlsym(library, "IOReportCopyAllChannels"),
                  let subscribe = dlsym(library, "IOReportCreateSubscription"),
                  let sample = dlsym(library, "IOReportCreateSamples"),
                  let integerValue = dlsym(library, "IOReportSimpleGetIntegerValue"),
                  let group = dlsym(library, "IOReportChannelGetGroup"),
                  let subgroup = dlsym(library, "IOReportChannelGetSubGroup"),
                  let name = dlsym(library, "IOReportChannelGetChannelName"),
                  let count = dlsym(library, "IOReportStateGetCount"),
                  let stateName = dlsym(library, "IOReportStateGetNameForIndex"),
                  let residency = dlsym(library, "IOReportStateGetResidency"),
                  let source = unsafeBitCast(copyChannels, to: CopyChannels.self)(0, 0)?.takeRetainedValue(),
                  let request = CFDictionaryCreateMutableCopy(nil, 0, source) else {
                dlclose(library)
                return nil
            }

            // IOReport scalar energy descriptors use nanojoules for these counters.
            let scalarPowerType: UInt64 = (1 << 32) | (2 << 16) | 1
            let nanojouleUnit: UInt64 = (3 << 56) | (118 << 32)
            var requested: [NSDictionary] = EnergyDomain.allCases.map { domain in
                let channel: NSMutableDictionary = [
                    "DriverID": NSNumber(value: driverID),
                    "DriverName": "AppleCLPC",
                    "IOReportGroupName": "CLPC",
                    "IOReportSubGroupName": "Energy Counters",
                    "IOReportChannelInfo": ["IOReportChannelUnit": NSNumber(value: nanojouleUnit)],
                    "LegendChannel": [
                        NSNumber(value: domain.reportID), NSNumber(value: scalarPowerType), domain.rawValue
                    ] as [Any]
                ]
                return channel
            }
            let key = "IOReportChannels" as CFString
            let channelGroup = unsafeBitCast(group, to: ChannelString.self)
            let channelSubgroup = unsafeBitCast(subgroup, to: ChannelString.self)
            let channelName = unsafeBitCast(name, to: ChannelString.self)
            if let candidates = (source as NSDictionary)["IOReportChannels"] as? [NSDictionary] {
                requested += candidates.filter {
                    let channel = $0 as CFDictionary
                    let name = Self.text(channelName, channel)
                    let group = Self.text(channelGroup, channel)
                    let subgroup = Self.text(channelSubgroup, channel)
                    return (group == "PMP0" && subgroup == "DCS Floor" && name == "ANE-DCS-BW")
                }
            }
            let requestedChannels = requested as CFArray
            CFDictionarySetValue(
                request,
                Unmanaged.passUnretained(key).toOpaque(),
                Unmanaged.passUnretained(requestedChannels).toOpaque()
            )

            var selected: Unmanaged<CFMutableDictionary>?
            let subscribeToChannels = unsafeBitCast(subscribe, to: Subscribe.self)
            let subscription = subscribeToChannels(nil, request, &selected, 0, nil)?.takeRetainedValue()
            guard let channels = selected?.takeRetainedValue(), let subscription else {
                dlclose(library)
                return nil
            }

            self.channelGroup = channelGroup
            self.channelSubgroup = channelSubgroup
            self.channelName = channelName
            self.stateCount = unsafeBitCast(count, to: StateCount.self)
            self.stateName = unsafeBitCast(stateName, to: StateName.self)
            self.stateResidency = unsafeBitCast(residency, to: IntegerValue.self)
            self.library = library
            self.subscription = subscription
            self.channels = channels
            self.sample = unsafeBitCast(sample, to: Sample.self)
            self.integerValue = unsafeBitCast(integerValue, to: IntegerValue.self)
        }

        deinit {
            subscription = nil
            channels = nil
            dlclose(library)
        }

        func read() -> Counters? {
            guard let subscription, let channels,
                  let report = sample(subscription, channels, nil)?.takeRetainedValue(),
                  let entries = (report as NSDictionary)["IOReportChannels"] as? [NSDictionary] else {
                return nil
            }

            var counters = Counters()
            for entry in entries {
                let channel = entry as CFDictionary
                switch (Self.text(channelGroup, channel), Self.text(channelName, channel)) {
                case ("PMP0", "ANE-DCS-BW"):
                    counters.floor = stateTicks(channel, for: "F2")
                case ("CLPC", let name?):
                    guard let domain = EnergyDomain(rawValue: name) else { continue }
                    let value = integerValue(channel, 0)
                    if value >= 0 { counters.nanojoules[domain] = value }
                default:
                    continue
                }
            }
            return counters
        }

        private func stateTicks(_ channel: CFDictionary, for selectedState: String) -> StateTicks? {
            let count = stateCount(channel)
            guard (2...64).contains(count) else { return nil }
            var total: UInt64 = 0
            var selected: UInt64?
            for index in 0..<count {
                guard let rawName = stateName(channel, index)?.takeUnretainedValue() else { return nil }
                let name = (rawName as String).trimmingCharacters(in: .whitespacesAndNewlines)
                let ticks = stateResidency(channel, index)
                guard ticks >= 0 else { return nil }
                let (sum, overflow) = total.addingReportingOverflow(UInt64(ticks))
                guard !overflow else { return nil }
                total = sum
                if name == selectedState { selected = UInt64(ticks) }
            }
            guard let selected else { return nil }
            return StateTicks(selected: selected, total: total)
        }

        private static func text(_ getter: ChannelString, _ channel: CFDictionary) -> String? {
            getter(channel)?.takeUnretainedValue() as String?
        }

        private static func driverID() -> UInt64? {
            let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleCLPC"))
            guard service != IO_OBJECT_NULL else { return nil }
            defer { IOObjectRelease(service) }

            let property = IORegistryEntryCreateCFProperty(service, "CFBundleIdentifier" as CFString, nil, 0)
            let bundle = property?.takeRetainedValue() as? String
            guard bundle == "com.apple.driver.AppleT6050CLPC" else { return nil }
            var id: UInt64 = 0
            return IORegistryEntryGetRegistryEntryID(service, &id) == KERN_SUCCESS ? id : nil
        }
    }
}
