@testable import FloatingDock
import Testing
import UIKit

/// Each test makes its own `Dock`: Swift Testing releases the suite instance off the main thread, and UIKit views must not be released there.
@MainActor
struct DockTouchPassThroughTests {
    @MainActor
    private final class Dock {
        let window = DockWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 800))
        let panel = UIView(frame: CGRect(x: 0, y: 100, width: 300, height: 300))
        let area = PassThroughAreaView(frame: CGRect(x: 0, y: 50, width: 300, height: 400))
        let root = UIViewController()
        let model = DockModel()

        init() {
            window.model = model
            model.isPanelOpen = true
            window.rootViewController = root
            window.isHidden = false
            root.view.addSubview(panel)
            panel.addSubview(area)
            panel.clipsToBounds = true
        }

        func hit(y: CGFloat) -> UIView? {
            window.hitTest(CGPoint(x: 150, y: y), with: nil)
        }
    }

    @Test func keepsTheTouchesByDefault() {
        let dock = Dock()
        #expect(dock.hit(y: 200) === dock.panel)
    }

    @Test func passesOnlyTheTouchesOnTheArea() {
        let dock = Dock()
        var outsideTouches = 0
        dock.window.onOutsideTouch = { outsideTouches += 1 }
        dock.model.passesTouches = true
        #expect(dock.hit(y: 200) == nil)
        #expect(dock.hit(y: 120) === dock.panel)
        #expect(outsideTouches == 0)
    }

    @Test func ignoresThePartOfTheAreaThatIsClipped() {
        let dock = Dock()
        let button = UIView(frame: CGRect(x: 0, y: 400, width: 300, height: 100))
        dock.root.view.addSubview(button)
        dock.model.passesTouches = true
        #expect(dock.hit(y: 420) === button)
    }

    @Test func keepsTheTouchesOfTheButtonWhileThePanelIsClosed() {
        let dock = Dock()
        let button = UIView(frame: CGRect(x: 0, y: 180, width: 300, height: 44))
        dock.root.view.addSubview(button)
        dock.panel.isHidden = true
        dock.model.isPanelOpen = false
        dock.model.passesTouches = true
        #expect(dock.hit(y: 200) === button)
    }

    @Test func showsTheHeaderButtonOnlyWhileThePanelHasAnArea() async throws {
        let dock = Dock()
        try await Task.sleep(for: .milliseconds(50))
        #expect(dock.model.hasPassThroughArea)
        dock.area.removeFromSuperview()
        try await Task.sleep(for: .milliseconds(50))
        #expect(!dock.model.hasPassThroughArea)
    }

    @Test func keepsTheTouchesOfAMenuAboveThePanel() {
        let dock = Dock()
        let menu = UIView(frame: dock.window.bounds)
        dock.window.addSubview(menu)
        dock.model.passesTouches = true
        #expect(dock.hit(y: 200) === menu)
    }
}
