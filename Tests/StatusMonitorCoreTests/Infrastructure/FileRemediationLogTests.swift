import Foundation
import Testing
@testable import StatusMonitorCore

@Suite("FileRemediationLog")
struct FileRemediationLogTests {
    private func withTempDirectory(_ body: (URL) throws -> Void) throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("FileRemediationLogTests.\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: directory) }
        try body(directory)
    }

    private func entry(_ seconds: TimeInterval, _ message: String) -> RemediationLogEntry {
        RemediationLogEntry(timestamp: Date(timeIntervalSince1970: seconds), message: message)
    }

    @Test("the first write creates the directory and the file, and a second write appends")
    func createsThenAppends() throws {
        try withTempDirectory { directory in
            let url = directory.appendingPathComponent("logs/remediation.log")
            let log = FileRemediationLog(url: url)
            log.write(entry(0, "first"))
            #expect(FileManager.default.fileExists(atPath: url.path))
            log.write(entry(60, "second"))

            let text = try String(contentsOf: url, encoding: .utf8)
            #expect(text == "1970-01-01T00:00:00Z first\n1970-01-01T00:01:00Z second\n")
        }
    }

    @Test("the created log file is readable and writable by the owner only")
    func fileModeIsOwnerOnly() throws {
        try withTempDirectory { directory in
            let url = directory.appendingPathComponent("logs/remediation.log")
            FileRemediationLog(url: url).write(entry(0, "first"))

            let mode = try FileManager.default.attributesOfItem(atPath: url.path)[.posixPermissions] as? Int
            #expect(mode == 0o600)
        }
    }

    @Test("a path that cannot be written does not throw or crash")
    func unwritablePathIsIgnored() {
        let log = FileRemediationLog(url: URL(fileURLWithPath: "/dev/null/nope/remediation.log"))
        log.write(entry(0, "ignored"))
    }

    @Test("a file over the size limit is moved to remediation.log.1 before the next line")
    func rotatesWhenLarge() throws {
        try withTempDirectory { directory in
            let url = directory.appendingPathComponent("remediation.log")
            let log = FileRemediationLog(url: url, maxBytes: 40)
            log.write(entry(0, String(repeating: "a", count: 60)))
            log.write(entry(60, "fresh"))

            let rotated = try String(contentsOf: url.appendingPathExtension("1"), encoding: .utf8)
            #expect(rotated.hasSuffix(String(repeating: "a", count: 60) + "\n"))
            #expect(try String(contentsOf: url, encoding: .utf8) == "1970-01-01T00:01:00Z fresh\n")
        }
    }
}
