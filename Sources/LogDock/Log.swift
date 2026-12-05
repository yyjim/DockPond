/// Declare `typealias Log = LogDock.Log<AppLogCategory>` in each app or module, so call sites write `Log.debug(…)`.
public enum Log<Category: LogCategory> {
    public static func debug(
        _ message: @autoclosure () -> String,
        category: Category? = nil,
        file: StaticString = #fileID,
        function: StaticString = #function,
        line: UInt = #line
    ) {
        LogSystem.log(message, level: .debug, category: category?.name, file: file, function: function, line: line)
    }

    public static func info(
        _ message: @autoclosure () -> String,
        category: Category? = nil,
        file: StaticString = #fileID,
        function: StaticString = #function,
        line: UInt = #line
    ) {
        LogSystem.log(message, level: .info, category: category?.name, file: file, function: function, line: line)
    }

    public static func warning(
        _ message: @autoclosure () -> String,
        category: Category? = nil,
        file: StaticString = #fileID,
        function: StaticString = #function,
        line: UInt = #line
    ) {
        LogSystem.log(message, level: .warning, category: category?.name, file: file, function: function, line: line)
    }

    public static func error(
        _ message: @autoclosure () -> String,
        category: Category? = nil,
        file: StaticString = #fileID,
        function: StaticString = #function,
        line: UInt = #line
    ) {
        LogSystem.log(message, level: .error, category: category?.name, file: file, function: function, line: line)
    }
}
