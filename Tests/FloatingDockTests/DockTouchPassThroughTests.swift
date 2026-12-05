@testable import FloatingDock
import Testing
import UIKit

@MainActor
struct DockTouchPassThroughTests {
    private let window = DockWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 800))
    private let panel = UIView(frame: CGRect(x: 0, y: 100, width: 300, height: 300))
    private let area = PassThroughAreaView(frame: CGRect(x: 0, y: 50, width: 300, height: 400))
    private let root = UIViewController()
    private let model = DockModel()

    init() {
        window.model = model
        model.isPanelOpen = true
        window.rootViewController = root
        window.isHidden = false
        root.view.addSubview(panel)
        panel.addSubview(area)
        panel.clipsToBounds = true
    }

    private func hit(y: CGFloat) -> UIView? {
        window.hitTest(CGPoint(x: 150, y: y), with: nil)
    }

    @Test func keepsTheTouchesByDefault() {
        #expect(hit(y: 200) === panel)
    }

    @Test func passesOnlyTheTouchesOnTheArea() {
        var outsideTouches = 0
        window.onOutsideTouch = { outsideTouches += 1 }
        model.passesTouches = true
        #expect(hit(y: 200) == nil)
        #expect(hit(y: 120) === panel)
        #expect(outsideTouches == 0)
    }

    @Test func ignoresThePartOfTheAreaThatIsClipped() {
        let button = UIView(frame: CGRect(x: 0, y: 400, width: 300, height: 100))
        root.view.addSubview(button)
        model.passesTouches = true
        #expect(hit(y: 420) === button)
    }

    @Test func keepsTheTouchesOfTheButtonWhileThePanelIsClosed() {
        let button = UIView(frame: CGRect(x: 0, y: 180, width: 300, height: 44))
        root.view.addSubview(button)
        panel.isHidden = true
        model.isPanelOpen = false
        model.passesTouches = true
        #expect(hit(y: 200) === button)
    }

    @Test func showsTheHeaderButtonOnlyWhileThePanelHasAnArea() async throws {
        try await Task.sleep(for: .milliseconds(50))
        #expect(model.hasPassThroughArea)
        area.removeFromSuperview()
        try await Task.sleep(for: .milliseconds(50))
        #expect(!model.hasPassThroughArea)
    }

    @Test func keepsTheTouchesOfAMenuAboveThePanel() {
        let menu = UIView(frame: window.bounds)
        window.addSubview(menu)
        model.passesTouches = true
        #expect(hit(y: 200) === menu)
    }
}
