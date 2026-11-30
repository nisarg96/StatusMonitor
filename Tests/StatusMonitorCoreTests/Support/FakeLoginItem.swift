import Foundation
@testable import StatusMonitorCore

final class FakeLoginItem: LoginItemService {
    var enabled = false
    var failure: Error?

    var isEnabled: Bool { enabled }

    func setEnabled(_ value: Bool) throws {
        if let failure { throw failure }
        enabled = value
    }
}
