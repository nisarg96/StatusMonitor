import Foundation
@testable import StatusMonitorCore

/// Scripted stand-in for the installer. It never touches /etc and never prompts.
final class FakePurgePermission: PurgePermissionService {
    var installed = false
    var installError: Error?
    var uninstallError: Error?
    private(set) var installCalls: [String] = []

    func isInstalled() -> Bool { installed }

    func install(forUser user: String) throws {
        installCalls.append(user)
        if let installError { throw installError }
        installed = true
    }

    func uninstall() throws {
        if let uninstallError { throw uninstallError }
        installed = false
    }
}
