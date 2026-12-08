import os

public enum LogLevel: Int, Comparable, Sendable, CaseIterable {
    case debug
    case info
    case warning
    case error

    public static func < (lhs: LogLevel, rhs: LogLevel) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    var mark: String {
        switch self {
        case .debug:
            "⬜"

        case .info:
            "🟦"

        case .warning:
            "🟨"

        case .error:
            "🟥"
        }
    }

    // `Logger.warning` uses the error type, so Console.app can't show warnings and errors apart.
    var osLogType: OSLogType {
        switch self {
        case .debug:
            .debug

        case .info:
            .info

        case .warning:
            .default

        case .error:
            .error
        }
    }
}
