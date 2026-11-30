import Foundation
import Testing
@testable import StatusMonitorCore

enum SpeedTestStubReply: Sendable {
    case respond(status: Int, bodyBytes: Int)
    case fail(URLError.Code)
    case hold
    case redirect(location: String)
}

typealias SpeedTestStubHandler = @Sendable (_ path: String, _ bytes: Int?) -> SpeedTestStubReply
