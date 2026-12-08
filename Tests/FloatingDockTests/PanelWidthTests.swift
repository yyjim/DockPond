@testable import FloatingDock
import Testing
import UIKit

extension OpenDockTests {
    @MainActor
    struct PanelWidthTests {
        @Test func fitsTheAvailableWidth() {
            func width(_ maxWidth: CGFloat, in available: CGFloat) -> CGFloat {
                FloatingDockConfiguration(panelMaxWidth: maxWidth).panelWidth(in: available)
            }
            #expect(width(340, in: 386) == 340)
            #expect(width(500, in: 386) == 386)
            #expect(width(500, in: 858) == 500)
            #expect(width(.infinity, in: 858) == 858)
            #expect(width(100, in: 386) == 300)
            #expect(width(100, in: 280) == 280)
        }

        @Test func isAtMost340ByDefault() {
            #expect(FloatingDockConfiguration().panelWidth(in: 858) == 340)
        }

        @Test func setsTheWidthOfTheOpenPanel() throws {
            let controller = DockViewController(
                model: DockModel(),
                configuration: FloatingDockConfiguration(id: UUID().uuidString, panelMaxWidth: 500)
            )
            let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 800, height: 600))
            window.rootViewController = controller
            window.isHidden = false
            window.layoutIfNeeded()
            controller.setExpanded(true, animated: false)
            let panel = try #require(controller.view.subviews.first)
            #expect(panel.bounds.width == 500)
        }
    }
}
