public struct LogEntry: Sendable {
    public let level: LogLevel
    /// The category name, or `nil` when the call gives no category.
    public let category: String?
    /// The full message. `LogConfiguration.redactsMessages` does not change it.
    public let message: String
    /// The file in the `#fileID` format, for example `MyApp/Player.swift`.
    public let file: String
    public let function: String
    public let line: UInt
}
