/// A log area. Each app or module declares its own categories.
public protocol LogCategory: Sendable {
    var name: String { get }
}

public extension LogCategory where Self: RawRepresentable, RawValue == String {
    var name: String {
        rawValue
    }
}
