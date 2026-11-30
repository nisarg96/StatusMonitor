import Foundation
import IOKit
import IOKit.ps

/**
 Iterates the services matching a class name, releasing each one after use.

 - Parameters:
   - className: The IOKit class to match, for example `IOAccelerator`.
   - body: Called once per matching service. The service is valid only for the duration of the call.
 */
func forEachService(matching className: String, _ body: (io_service_t) -> Void) {
    guard let matching = IOServiceMatching(className) else { return }
    var iterator: io_iterator_t = 0
    guard IOServiceGetMatchingServices(kIOMainPortDefault, matching, &iterator) == KERN_SUCCESS else { return }
    defer { IOObjectRelease(iterator) }

    var service = IOIteratorNext(iterator)
    while service != 0 {
        body(service)
        IOObjectRelease(service)
        service = IOIteratorNext(iterator)
    }
}

/**
 Reads one registry property as a dictionary.

 - Parameters:
   - service: The registry entry to read.
   - key: The property name.
 - Returns: The property as a dictionary, or nil when it is missing or has another type.
 */
func dictionaryProperty(_ service: io_service_t, _ key: String) -> [String: Any]? {
    IORegistryEntryCreateCFProperty(service, key as CFString, kCFAllocatorDefault, 0)?
        .takeRetainedValue() as? [String: Any]
}
