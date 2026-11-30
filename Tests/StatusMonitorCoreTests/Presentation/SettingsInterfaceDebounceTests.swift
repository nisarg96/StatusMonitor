import Foundation
import Testing
@testable import StatusMonitorCore

/// Holds the latest scheduled action until the test runs it. Never sleeps.
private final class ManualDebouncer: DebounceScheduling {
    private var pending: (() -> Void)?
    private(set) var scheduleCount = 0

    func schedule(after delay: TimeInterval, action: @escaping () -> Void) {
        scheduleCount += 1
        pending = action
    }

    func cancel() { pending = nil }

    func fire() {
        let action = pending
        pending = nil
        action?()
    }
}

@MainActor
@Suite("SettingsViewModel interface text debounce")
struct SettingsInterfaceDebounceTests {
    @Test("many edits produce one save, and the value reads correctly before it")
    func manyEditsOneSave() {
        let repository = InMemorySettingsRepository()
        let debouncer = ManualDebouncer()
        let viewModel = SettingsViewModel(repository: repository, debouncer: debouncer)

        for text in ["e", "en", "en0", "en0,", "en0, en1"] { viewModel.interfaceText = text }

        #expect(viewModel.interfaceText == "en0, en1")
        #expect(viewModel.settings.allowedInterfaces == ["en0", "en1"])
        #expect(repository.saveCount == 0)

        debouncer.fire()

        #expect(repository.saveCount == 1)
        #expect(repository.stored.allowedInterfaces == ["en0", "en1"])
    }

    @Test("savePendingChange saves at once and the timer then has nothing to run")
    func savePendingChangeFlushes() {
        let repository = InMemorySettingsRepository()
        let debouncer = ManualDebouncer()
        let viewModel = SettingsViewModel(repository: repository, debouncer: debouncer)

        viewModel.interfaceText = "en0"
        viewModel.savePendingChange()
        debouncer.fire()

        #expect(repository.saveCount == 1)
        #expect(repository.stored.allowedInterfaces == ["en0"])
    }

    @Test("without a debouncer the text is saved on every edit")
    func noDebouncerSavesImmediately() {
        let repository = InMemorySettingsRepository()
        let viewModel = SettingsViewModel(repository: repository)

        viewModel.interfaceText = "en0"

        #expect(repository.saveCount == 1)
    }
}
