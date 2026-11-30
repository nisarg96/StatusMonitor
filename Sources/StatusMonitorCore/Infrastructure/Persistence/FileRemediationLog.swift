import Foundation

/**
 Appends one line per clean attempt to ~/Library/Logs/StatusMonitor/remediation.log.

 Each line is "<ISO-8601 timestamp> <message>", so the file can be read with any text tool.
 When the file grows past `maxBytes`, it is renamed to `remediation.log.1` (replacing an older one)
 and a new file starts.
 */
public final class FileRemediationLog: RemediationLogWriter {
    /// Default size at which the log is rotated: 1 MiB.
    public static let defaultMaxBytes = 1_048_576

    private let url: URL
    private let maxBytes: Int
    private let lock = NSLock()
    private let formatter = ISO8601DateFormatter()

    /**
     Creates a log that appends to a file.

     - Parameters:
       - url: The log file. Its directory is created on the first write.
       - maxBytes: The size above which the file is rotated before the next write. Defaults to 1 MiB.
     */
    public init(url: URL = FileRemediationLog.defaultURL, maxBytes: Int = FileRemediationLog.defaultMaxBytes) {
        self.url = url
        self.maxBytes = maxBytes
    }

    /// The default log file, `remediation.log` under `~/Library/Logs/StatusMonitor/`, in the current user's home.
    public static var defaultURL: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Logs/StatusMonitor/remediation.log")
    }

    /**
     Appends the entry as one line, creating the file and its directory when needed.

     Write failures are ignored. A failed log write must never stop a clean or crash the app, so the error is dropped.

     - Parameters:
       - entry: The timestamp and message to record.
     */
    public func write(_ entry: RemediationLogEntry) {
        lock.lock()
        defer { lock.unlock() }
        let line = "\(formatter.string(from: entry.timestamp)) \(entry.message)\n"
        do {
            try FileManager.default.createDirectory(
                at: url.deletingLastPathComponent(), withIntermediateDirectories: true
            )
            rotateIfNeeded()
            if FileManager.default.fileExists(atPath: url.path) {
                let handle = try FileHandle(forWritingTo: url)
                defer { try? handle.close() }
                try handle.seekToEnd()
                try handle.write(contentsOf: Data(line.utf8))
            } else {
                try Data(line.utf8).write(to: url, options: .atomic)
                try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: url.path)
            }
        } catch {
        }
    }

    private func rotateIfNeeded() {
        let manager = FileManager.default
        let size = (try? manager.attributesOfItem(atPath: url.path))?[.size] as? Int
        guard let size, size > maxBytes else { return }
        let rotated = url.appendingPathExtension("1")
        try? manager.removeItem(at: rotated)
        try? manager.moveItem(at: url, to: rotated)
    }
}
