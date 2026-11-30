import Foundation

/**
 Installs and removes the sudoers rule that lets the app run `/usr/sbin/purge` without a password.

 Install and uninstall are only ever started by an explicit user click. Each one shows a single administrator prompt.
 */
public protocol PurgePermissionService: AnyObject {
    /**
     Reports whether `sudo -n` can run purge right now.

     This never prompts for a password.

     - Returns: True when purge runs without a password.
     */
    func isInstalled() -> Bool

    /**
     Writes the sudoers rule after checking it with visudo.

     - Parameter user: The user name the rule grants purge to. Adapters reject names that are not allowed in a sudoers
       rule, with `PurgePermissionError.unsafeUserName`.
     - Throws: `PurgePermissionError` with the reason on failure, including a cancelled administrator prompt.
     */
    func install(forUser user: String) throws

    /**
     Removes the sudoers rule.

     - Throws: `PurgePermissionError` with the reason on failure, including a cancelled administrator prompt.
     */
    func uninstall() throws
}
