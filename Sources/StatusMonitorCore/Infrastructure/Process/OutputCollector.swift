import Foundation

/**
 Reads a pipe on a background queue so a full pipe cannot block the child.

 The read ends at end-of-file. A grandchild that keeps the pipe open is not waited for beyond a grace period.
 */
final class OutputCollector: @unchecked Sendable {
    private let lock = NSLock()
    private var data = Data()
    private let finished = DispatchSemaphore(value: 0)

    /**
     Starts reading.

     - Parameters:
       - handle: The read end of the pipe.
     */
    init(handle: FileHandle) {
        DispatchQueue.global().async { [self] in
            while true {
                let chunk = handle.availableData
                if chunk.isEmpty { break }
                lock.lock()
                data.append(chunk)
                lock.unlock()
            }
            finished.signal()
        }
    }

    /**
     Waits for end-of-file for a short time and returns what was read.

     - Parameters:
       - waiting: Seconds to wait for end-of-file.
     - Returns: The decoded text read so far.
     */
    func finish(waiting: TimeInterval) -> String {
        _ = finished.wait(timeout: .now() + waiting)
        lock.lock()
        defer { lock.unlock() }
        return String(bytes: data, encoding: .utf8) ?? ""
    }
}
