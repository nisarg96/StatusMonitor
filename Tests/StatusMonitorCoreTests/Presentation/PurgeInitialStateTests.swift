import Foundation
import Testing
@testable import StatusMonitorCore

@MainActor
@Suite("PurgePermissionViewModel initial state")
struct PurgeInitialStateTests {
    @Test("the view model starts in the state it is given")
    func startsInGivenState() {
        let viewModel = PurgePermissionViewModel(
            service: CountingPurgeService(), userName: "nisarg",
            runner: { _, _ in }, initialState: .installed
        )

        #expect(viewModel.state == .installed)
    }

    @Test("without an initial state the view model starts as not installed")
    func defaultsToNotInstalled() {
        let service = CountingPurgeService()
        service.installed = true
        let viewModel = PurgePermissionViewModel(service: service, userName: "nisarg", runner: { _, _ in })

        #expect(viewModel.state == .notInstalled)
    }

    @Test("with a no-op runner the given state stays, and install or uninstall are never called")
    func noOpRunnerNeverChangesOrInstalls() {
        let service = CountingPurgeService()
        service.installed = true
        let viewModel = PurgePermissionViewModel(
            service: service, userName: "nisarg",
            runner: { _, _ in }, initialState: .installed
        )

        viewModel.refresh()

        #expect(viewModel.state == .installed)
        #expect(service.installCalls == 0)
        #expect(service.uninstallCalls == 0)
    }

    @Test("the snapshot configuration, a no-op runner, never calls install or uninstall even when asked")
    func snapshotConfigurationNeverInstalls() {
        let service = CountingPurgeService()
        let viewModel = PurgePermissionViewModel(
            service: service, userName: "nisarg",
            runner: { _, _ in }, initialState: .notInstalled
        )

        viewModel.install()
        viewModel.uninstall()
        viewModel.refresh()

        #expect(service.installCalls == 0)
        #expect(service.uninstallCalls == 0)
        #expect(!service.installed)
    }
}
