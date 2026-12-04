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

    @Test func showsTheHeaderSymbolOnTheTool() {
        let gauge = LayoutGauge()
        func toolSymbol(_ headerIcon: FloatingDockIcon?) -> String? {
            FloatingDockController.gaugeDock(gauge, headerIcon: headerIcon).tools.first?.systemImage
        }
        #expect(toolSymbol(.symbol("ruler")) == "ruler")
        #expect(toolSymbol(.lifebuoy) == gauge.snapshot.symbol)
        #expect(toolSymbol(nil) == gauge.snapshot.symbol)
    }

    @Test func overridesOnlyTheIcon() {
        let gauge = LayoutGauge()
        let dock = FloatingDockController.gaugeDock(gauge, icon: .lifebuoy)
        #expect(dock.headerIcon == .symbol(gauge.snapshot.symbol))
        #expect(dock.icon == .lifebuoy)
    }
}
