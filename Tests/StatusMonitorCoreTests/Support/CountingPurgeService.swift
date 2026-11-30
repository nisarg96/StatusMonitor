import Foundation
@testable import StatusMonitorCore

/// Counts install and uninstall calls. Never touches sudo and never prompts.
final class CountingPurgeService: PurgePermissionService {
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
