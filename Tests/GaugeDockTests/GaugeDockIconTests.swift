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
        #expect(dock.headerIcon == .symbol(gauge.snapshot.symbol))
        #expect(dock.icon == .gauge)
    }

    @Test func keepsCustomIcons() {
        let dock = FloatingDockController.gaugeDock(LayoutGauge(), icon: .symbol("ruler"), headerIcon: .lifebuoy)
        #expect(dock.icon == .symbol("ruler"))
        #expect(dock.headerIcon == .lifebuoy)
    }

    @Test func overridesOnlyTheIcon() {
        let gauge = LayoutGauge()
        let dock = FloatingDockController.gaugeDock(gauge, icon: .lifebuoy)
        #expect(dock.headerIcon == .symbol(gauge.snapshot.symbol))
        #expect(dock.icon == .lifebuoy)
    }
}
