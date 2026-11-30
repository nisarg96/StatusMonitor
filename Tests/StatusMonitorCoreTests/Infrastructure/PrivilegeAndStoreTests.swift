import Foundation
import Testing
@testable import StatusMonitorCore

@Suite("SudoersRule")
struct SudoersRuleTests {
    @Test("the rule allows exactly /usr/sbin/purge with no arguments, NOPASSWD, for one user")
    func exactLine() {
        #expect(SudoersRule.line(forUser: "nisarg") == "nisarg ALL=(root) NOPASSWD: /usr/sbin/purge \"\"")
    }

    @Test("the install path is the statusmonitor-specific sudoers.d file")
    func installPath() {
        #expect(SudoersRule.installPath == "/etc/sudoers.d/statusmonitor-purge")
    }
}

@Suite("SudoersPurgeExecutor")
struct SudoersPurgeExecutorTests {
    @Test("availability is true when the runner exits 0")
    func availableOnZero() {
        let sudo = ScriptedSudoRunner(status: 0)
        #expect(SudoersPurgeExecutor(runner: sudo.run).isAvailable())
        #expect(sudo.lastArguments == ["-n", "-l", "/usr/sbin/purge"])
    }

    @Test("availability is false when the runner exits non-zero")
    func unavailableOnOne() {
        #expect(!SudoersPurgeExecutor(runner: ScriptedSudoRunner(status: 1).run).isAvailable())
    }

    @Test("two availability checks run the runner once")
    func cached() {
        let sudo = ScriptedSudoRunner(status: 0)
        let executor = SudoersPurgeExecutor(runner: sudo.run)
        _ = executor.isAvailable()
        _ = executor.isAvailable()
        #expect(sudo.calls == 1)
    }

    @Test("invalidating the cache makes the next check run the runner again")
    func invalidateRerunsCheck() {
        let sudo = ScriptedSudoRunner(status: 0)
        let executor = SudoersPurgeExecutor(runner: sudo.run)
        _ = executor.isAvailable()
        executor.invalidateAvailability()
        _ = executor.isAvailable()
        #expect(sudo.calls == 2)
    }

    @Test("a check overlapped by an invalidation does not cache its stale answer")
    func generationRaceNotCached() {
        let sudo = ScriptedSudoRunner(status: 1)
        var executor: SudoersPurgeExecutor?
        sudo.onRun = {
            executor?.invalidateAvailability()
            sudo.onRun = nil
        }
        executor = SudoersPurgeExecutor(runner: sudo.run)
        #expect(executor?.isAvailable() == false)
        sudo.status = 0
        #expect(executor?.isAvailable() == true)
        #expect(sudo.calls == 2)
    }

    @Test("purge runs sudo -n /usr/sbin/purge with a 60 second timeout")
    func purgeArgumentsAndTimeout() {
        let sudo = ScriptedSudoRunner(status: 7)
        let status = SudoersPurgeExecutor(runner: sudo.run).purge()
        #expect(status == 7)
        #expect(sudo.lastArguments == ["-n", "/usr/sbin/purge"])
        #expect(sudo.lastTimeout == 60)
    }
}

@Suite("UserDefaultsRemediationStore")
struct UserDefaultsRemediationStoreTests {
    private func withDefaults(_ body: (UserDefaults) -> Void) {
        let name = "StatusMonitorRemediationTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        defer { defaults.removePersistentDomain(forName: name) }
        body(defaults)
    }

    @Test("last clean timestamp persists, and nil clears it")
    func cleanTimestampPersists() {
        withDefaults { defaults in
            let store = UserDefaultsRemediationStore(defaults: defaults)
            store.lastCleanAt = 42

            let reopened = UserDefaultsRemediationStore(defaults: defaults)
            #expect(reopened.lastCleanAt == 42)

            reopened.lastCleanAt = nil
            #expect(reopened.lastCleanAt == nil)
        }
    }
}

@Suite("UserDefaultsDailyTrafficStore")
struct UserDefaultsDailyTrafficStoreTests {
    private func withDefaults(_ body: (UserDefaults) -> Void) {
        let name = "StatusMonitorTrafficTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        defer { defaults.removePersistentDomain(forName: name) }
        body(defaults)
    }

    @Test("load on empty defaults returns nil")
    func emptyLoadsNil() {
        withDefaults { defaults in
            #expect(UserDefaultsDailyTrafficStore(defaults: defaults).load() == nil)
        }
    }

    @Test("save then load round-trips the day and both byte totals")
    func roundTrip() {
        withDefaults { defaults in
            let traffic = DailyTraffic(day: "2026-11-30", downBytes: 1234.5, upBytes: 678)
            UserDefaultsDailyTrafficStore(defaults: defaults).save(traffic)
            let loaded = UserDefaultsDailyTrafficStore(defaults: defaults).load()
            #expect(loaded?.day == "2026-11-30")
            #expect(loaded?.downBytes == 1234.5)
            #expect(loaded?.upBytes == 678)
        }
    }
}
