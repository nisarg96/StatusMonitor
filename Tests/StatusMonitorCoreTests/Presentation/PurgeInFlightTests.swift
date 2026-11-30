import Testing
@testable import StatusMonitorCore

/// Counts install, uninstall and check calls. Never touches sudo and never prompts.
private final class InFlightPurgeService: PurgePermissionService {
    var installed = false
    private(set) var installCalls = 0
    private(set) var uninstallCalls = 0

    func isInstalled() -> Bool { installed }
    func install(forUser user: String) throws {
        installCalls += 1
        installed = true
    }
    func uninstall() throws {
        uninstallCalls += 1
        installed = false
    }
}

/// Queues every job the view model hands to the runner, so the test decides when each one finishes.
@MainActor
private final class PurgeInFlightDeferredRunner {
    private typealias State = PurgePermissionViewModel.State
    private var jobs: [(work: () -> State, done: (State) -> Void)] = []

    var queued: Int { jobs.count }

    lazy var runner: PurgePermissionViewModel.Runner = { [unowned self] work, done in
        self.jobs.append((work, done))
    }

    /// Runs the work of the job at `index` and delivers its result.
    func finish(_ index: Int) {
        let job = jobs[index]
        job.done(job.work())
    }

    /// Delivers a result for the job at `index` without running its work.
    func deliver(_ index: Int, _ state: PurgePermissionViewModel.State) {
        jobs[index].done(state)
    }
}

@MainActor
@Suite("PurgePermissionViewModel in-flight guard")
struct PurgeInFlightTests {
    @Test("a second install while one is working is ignored")
    func secondInstallIgnored() {
        let service = InFlightPurgeService()
        let deferred = PurgeInFlightDeferredRunner()
        let viewModel = PurgePermissionViewModel(service: service, userName: "nisarg", runner: deferred.runner)

        viewModel.install()
        viewModel.install()
        #expect(viewModel.state == .working)
        #expect(deferred.queued == 1)

        deferred.finish(0)
        #expect(service.installCalls == 1)
        #expect(viewModel.state == .installed)
    }

    @Test("an uninstall while an install is working is ignored")
    func uninstallDuringInstallIgnored() {
        let service = InFlightPurgeService()
        let deferred = PurgeInFlightDeferredRunner()
        let viewModel = PurgePermissionViewModel(service: service, userName: "nisarg", runner: deferred.runner)

        viewModel.install()
        viewModel.uninstall()
        #expect(deferred.queued == 1)

        deferred.finish(0)
        #expect(service.uninstallCalls == 0)
        #expect(viewModel.state == .installed)
    }

    @Test("a refresh that finishes after an install started is dropped, but still reports to its caller")
    func staleRefreshDropped() {
        let service = InFlightPurgeService()
        let deferred = PurgeInFlightDeferredRunner()
        let viewModel = PurgePermissionViewModel(service: service, userName: "nisarg", runner: deferred.runner)

        var reported: [PurgePermissionViewModel.State] = []
        viewModel.refresh { reported.append($0) }
        viewModel.install()
        #expect(viewModel.state == .working)

        deferred.deliver(0, .notInstalled)
        #expect(viewModel.state == .working)
        #expect(reported == [.notInstalled])

        deferred.finish(1)
        #expect(viewModel.state == .installed)
    }

    @Test("a refresh while working calls its completion at once and starts no check")
    func refreshWhileWorkingCompletes() {
        let service = InFlightPurgeService()
        let deferred = PurgeInFlightDeferredRunner()
        let viewModel = PurgePermissionViewModel(service: service, userName: "nisarg", runner: deferred.runner)

        viewModel.install()
        var reported: [PurgePermissionViewModel.State] = []
        viewModel.refresh { reported.append($0) }

        #expect(reported == [.working])
        #expect(deferred.queued == 1)
    }
}
