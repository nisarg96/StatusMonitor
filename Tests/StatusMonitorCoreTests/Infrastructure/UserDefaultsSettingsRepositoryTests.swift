import Foundation
import Testing
@testable import StatusMonitorCore

@Suite("UserDefaultsSettingsRepository")
struct UserDefaultsSettingsRepositoryTests {
    /// A throwaway defaults suite so tests never touch the real preferences. The suite is removed afterwards.
    private func withDefaults(_ body: (UserDefaults) -> Void) {
        let name = "StatusMonitorTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        defer { defaults.removePersistentDomain(forName: name) }
        body(defaults)
    }

    @Test("empty defaults load the documented defaults")
    func emptyDefaults() {
        withDefaults { defaults in
            #expect(UserDefaultsSettingsRepository(defaults: defaults).load() == MetricSettings())
        }
    }

    @Test("save then load round-trips every field, each set to a non-default value")
    func roundTrip() {
        withDefaults { defaults in
            let original = MetricSettings(
                showCPU: false,
                cpuMode: .memoryGB,
                showNetwork: false,
                showDownload: false,
                showUpload: false,
                includeLoopback: true,
                allowedInterfaces: ["en0", "utun3"],
                collectorOverrides: [.gpu: false, .thermal: true],
                hiddenBatteryDetails: [.cycles, .health],
                hiddenMenuBarItems: [.ram, .gpu],
                menuBarPriorities: [.cpu: .low, .network: .high],
                autoCleanEnabled: true,
                autoCleanThresholdPercent: 90,
                menuBarItemConfigs: [
                    .cpu: MenuBarItemConfig(hideWhenIdle: true, idleBelow: 7, alertAbove: 80)
                ],
                menuBarOrder: MetricItemID.allCases.reversed(),
                appearance: .dark
            )
            UserDefaultsSettingsRepository(defaults: defaults).save(original)
            #expect(UserDefaultsSettingsRepository(defaults: defaults).load() == original)
        }
    }

    @Test("unknown collector names in stored preferences are ignored, not crashed on")
    func unknownCollectorIgnored() {
        withDefaults { defaults in
            defaults.set(
                ["gpu": false, "holographicDisplay": true],
                forKey: UserDefaultsSettingsRepository.Key.collectorOverrides)
            let loaded = UserDefaultsSettingsRepository(defaults: defaults).load()
            #expect(loaded.collectorOverrides == [.gpu: false])
        }
    }

    @Test("one wrongly typed entry is dropped without losing the valid ones")
    func badEntryKeepsOthers() {
        withDefaults { defaults in
            defaults.set(["gpu": false, "disk": "yes"], forKey: UserDefaultsSettingsRepository.Key.collectorOverrides)
            defaults.set(["cpu": "high", "network": 3], forKey: UserDefaultsSettingsRepository.Key.menuBarPriorities)
            let config = MenuBarItemConfig(hideWhenIdle: true)
            let encoded = (try? JSONEncoder().encode(config)) ?? Data()
            defaults.set(
                ["cpu": encoded, "network": "junk"] as [String: Any],
                forKey: UserDefaultsSettingsRepository.Key.menuBarItemConfigs)
            let loaded = UserDefaultsSettingsRepository(defaults: defaults).load()
            #expect(loaded.collectorOverrides == [.gpu: false])
            #expect(loaded.menuBarPriorities == [.cpu: .high])
            #expect(loaded.menuBarItemConfigs == [.cpu: config])
        }
    }
}

@Suite("MetricSettings")
struct MetricSettingsTests {
    @Test("defaults show CPU and network, percent mode, loopback off, no allow-list")
    func documentedDefaults() {
        let settings = MetricSettings()
        #expect(settings.showCPU && settings.showNetwork)
        #expect(settings.cpuMode == .percent)
        #expect(!settings.includeLoopback)
        #expect(settings.allowedInterfaces.isEmpty)
    }

    @Test("a supported collector with no override is enabled by default")
    func defaultsOnWhenSupported() {
        let caps = MetricCapabilities(available: [.gpu])
        #expect(MetricSettings().isCollectorEnabled(.gpu, capabilities: caps))
    }

    @Test("an unsupported collector is off regardless of the override")
    func unsupportedIsOff() {
        let caps = MetricCapabilities(available: [])
        #expect(!MetricSettings(collectorOverrides: [.gpu: true]).isCollectorEnabled(.gpu, capabilities: caps))
    }

    @Test("an explicit user override wins over the default")
    func overrideWins() {
        let caps = MetricCapabilities(available: [.battery])
        #expect(!MetricSettings(collectorOverrides: [.battery: false]).isCollectorEnabled(.battery, capabilities: caps))
    }

    @Test("enabledCollectors lists exactly the supported, not-disabled set")
    func enabledSet() {
        let caps = MetricCapabilities(available: [.gpu, .disk, .battery])
        let settings = MetricSettings(collectorOverrides: [.disk: false])
        #expect(settings.enabledCollectors(capabilities: caps) == [.gpu, .battery])
    }
}

@Suite("SystemSnapshot.retaining")
struct SnapshotRetainingTests {
    @Test("clears only the collectors that are not enabled")
    func clearsDisabled() {
        var snapshot = SystemSnapshot()
        snapshot.gpu = GPUReading(utilizationPercent: 5)
        snapshot.disk = DiskRates(readBps: 1, writeBps: 1)
        snapshot.thermal = ThermalReading(cpuTemperatureC: 40)

        let kept = snapshot.retaining([.gpu])
        #expect(kept.gpu != nil)
        #expect(kept.disk == nil)
        #expect(kept.thermal == nil)
    }
}
