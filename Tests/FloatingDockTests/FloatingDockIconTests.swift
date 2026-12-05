@testable import FloatingDock
import SwiftUI
import Testing
import UIKit

@MainActor
struct FloatingDockIconTests {
    @Test func hasA44PointIcon() throws {
        let icon = try #require(UIImage(named: "DockIcon", in: .floatingDock, compatibleWith: nil))
        #expect(icon.size == CGSize(width: 44, height: 44))
    }

    @Test func showsTheLifebuoyByDefault() {
        let dock = FloatingDockController(title: "Tools")
        #expect(dock.icon == .lifebuoy)
        #expect(dock.headerIcon == nil)
    }

    @Test func symbolIconKeepsTheGlassButton() {
        #expect(DockContent(icon: .symbol("ladybug")).buttonLabel == nil)
    }

    @Test func imageIconReplacesTheGlassButton() {
        #expect(DockContent(icon: .image(Image(uiImage: UIImage()))).buttonLabel != nil)
    }

    @Test func customLabelHasPriorityOverTheIcon() {
        var isCustomLabel = false
        let label = DockButtonLabel { _ in
            isCustomLabel = true
            return Text("Duck")
        }
        _ = DockContent(icon: .lifebuoy, label: label).buttonLabel?.body(FloatingDockButtonState())
        #expect(isCustomLabel)
    }
}
