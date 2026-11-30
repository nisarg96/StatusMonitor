import Foundation

/// Writes one line per clean attempt, including skipped attempts, to the remediation log.
public protocol RemediationLogWriter: AnyObject {
    /**
     Appends one entry to the remediation log.

     - Parameter entry: The entry to record.
     */
    func write(_ entry: RemediationLogEntry)
}
