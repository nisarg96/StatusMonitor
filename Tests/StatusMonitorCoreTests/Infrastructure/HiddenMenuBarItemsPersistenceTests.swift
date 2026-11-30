import Foundation
import Testing
@testable import StatusMonitorCore

@Suite("HiddenMenuBarItemsPersistence")
struct HiddenMenuBarItemsPersistenceTests {
    private func withDefaults(_ body: (UserDefaults) -> Void) {
        let name = "StatusMonitorTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        defer { defaults.removePersistentDomain(forName: name) }
        body(defaults)
    }

    @Test("a legacy stored array loads unchanged and saves back as the same strings")
    func legacyArrayRoundTrips() {
        withDefaults { defaults in
            let legacy = ["battery", "disk", "gpu", "memoryPressure", "ram", "thermal"]
            defaults.set(legacy, forKey: "hiddenMenuBarItems")
            let repository = UserDefaultsSettingsRepository(defaults: defaults)
            let loaded = repository.load()
            #expect(loaded.hiddenMenuBarItems == [.battery, .disk, .gpu, .memoryPressure, .ram, .thermal])
            repository.save(loaded)
            #expect(defaults.stringArray(forKey: "hiddenMenuBarItems") == legacy)
        }
    }

    @Test("a stored cpu or network entry is ignored, because those items have their own switches")
    func cpuAndNetworkIgnored() {
        withDefaults { defaults in
            defaults.set(["cpu", "network", "gpu"], forKey: "hiddenMenuBarItems")
            let loaded = UserDefaultsSettingsRepository(defaults: defaults).load()
            #expect(loaded.hiddenMenuBarItems == [.gpu])
        }
    }

    @Test("the defaults are unchanged")
    func defaultsUnchanged() {
        withDefaults { defaults in
            #expect(UserDefaultsSettingsRepository(defaults: defaults).load().hiddenMenuBarItems
                    == [.memoryPressure, .disk, .battery, .thermal])
        }
    }

    @Test("every item maps to a collector kind or to none, and each collector kind has exactly one item")
    func collectorKindMappingCoversEveryCase() {
        let noCollector: Set<MetricItemID> = [.cpu, .ram, .network]
        for item in MetricItemID.allCases {
            #expect((item.collectorKind == nil) == noCollector.contains(item), "\(item)")
            if let kind = item.collectorKind {
                #expect(kind.rawValue == item.rawValue)
            }
        }
        let mapped = Set(MetricItemID.allCases.compactMap(\.collectorKind))
        #expect(mapped == Set(CollectorKind.allCases))
    }
}
