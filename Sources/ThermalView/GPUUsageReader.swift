import Foundation
import IOKit

/// Reads the same device-utilization field as Stats. A second monitor can
/// affect the driver's next reading, so each refresh reads the property once.
enum GPUUsageReader {
    static func currentUsagePercent() -> Double? {
        var iterator: io_iterator_t = 0
        guard IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching("IOAccelerator"), &iterator)
                == KERN_SUCCESS else { return nil }
        defer { IOObjectRelease(iterator) }

        var highest: Double?
        while case let service = IOIteratorNext(iterator), service != IO_OBJECT_NULL {
            defer { IOObjectRelease(service) }
            let property = IORegistryEntryCreateCFProperty(service, "PerformanceStatistics" as CFString, nil, 0)
            guard let statistics = property?.takeRetainedValue() as? [String: Any],
                  let value = statistics["Device Utilization %"] as? Int ?? statistics["GPU Activity(%)"] as? Int,
                  value >= 0 else { continue }
            let percent = Double(min(value, 100))
            highest = max(highest ?? percent, percent)
        }
        return highest
    }
}
