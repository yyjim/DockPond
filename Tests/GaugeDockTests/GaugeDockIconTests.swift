import FloatingDock
@testable import GaugeDock
import Testing
import UIKit

@MainActor
struct GaugeDockIconTests {
    @Test func hasA44PointIcon() throws {
        let icon = try #require(UIImage(named: "DockIcon", in: .gaugeDock, compatibleWith: nil))
        #expect(icon.size == CGSize(width: 44, height: 44))
    }

    @Test func followsTheGaugeByDefault() {
        let gauge = LayoutGauge()
        let dock = FloatingDockController.gaugeDock(gauge)
        #expect(dock.systemImage == gauge.snapshot.symbol)
    }

    @Test func keepsACustomIcon() {
        let dock = FloatingDockController.gaugeDock(LayoutGauge(), systemImage: "ruler")
        #expect(dock.systemImage == "ruler")
    }
}
