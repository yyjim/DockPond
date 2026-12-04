import SwiftUI
import UIKit

extension EnvironmentValues {
    /// A closed panel stays in the view hierarchy, so its content uses this to stop its work.
    /// The value is `true` outside a dock.
    package var isDockPanelOpen: Bool {
        get { self[DockPanelOpenKey.self] }
        set { self[DockPanelOpenKey.self] = newValue }
    }
}

/// The trait sends the value through UIKit content views to the SwiftUI views in them.
private struct DockPanelOpenKey: UITraitBridgedEnvironmentKey {
    static let defaultValue = true

    static func read(from traitCollection: UITraitCollection) -> Bool {
        traitCollection[DockPanelOpenTrait.self]
    }

    static func write(to mutableTraits: inout any UIMutableTraits, value: Bool) {
        mutableTraits[DockPanelOpenTrait.self] = value
    }
}

private struct DockPanelOpenTrait: UITraitDefinition {
    static let defaultValue = true
}
