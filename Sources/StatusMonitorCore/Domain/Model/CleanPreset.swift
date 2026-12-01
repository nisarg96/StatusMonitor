/// The one memory clean: purge, memory_pressure -l warn (stopped at the warning level), then a second purge.
public enum CleanPreset: String, Codable, CaseIterable, Sendable {
    /// The one memory clean: purge, memory_pressure -l warn (stopped at the warning level), then a second purge.
    case memory
}
