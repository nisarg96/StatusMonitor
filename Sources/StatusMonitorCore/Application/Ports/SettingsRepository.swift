import Foundation

/// Persistence port for user settings.
public protocol SettingsRepository: AnyObject {
    /**
     Loads the stored settings.

     - Returns: The stored settings, with defaults for any value that is not stored.
     */
    func load() -> MetricSettings

    /**
     Persists the settings.

     - Parameter settings: The settings to store.
     */
    func save(_ settings: MetricSettings)
}
