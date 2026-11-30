import Foundation

/**
 Runs `/usr/sbin/purge` with root privileges.

 The adapter uses a sudoers rule and runs `sudo -n /usr/sbin/purge`. `isAvailable` must never prompt. Installation is a
 separate, user-initiated action.
 */
public protocol PrivilegedPurgeExecutor: AnyObject {
    /**
     Reports whether `sudo -n` can run purge without a password.

     This never prompts.

     - Returns: True when purge can run now without a password.
     */
    func isAvailable() -> Bool

    /**
     Runs purge once.

     - Returns: The process exit code, or -1 when the command could not be launched or timed out.
     */
    func purge() -> Int32
}
