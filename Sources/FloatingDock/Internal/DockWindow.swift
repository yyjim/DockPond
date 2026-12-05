import SwiftUI
import UIKit

/// Finds the window scene that hosts the modified view, and keeps a dock window in
/// that scene. The scene comes from the view itself, so each scene of a
/// multi-window app gets its own dock.
struct DockInstaller: UIViewRepresentable {
    let content: DockContent
    let configuration: FloatingDockConfiguration

    func makeCoordinator() -> DockWindowController {
        DockWindowController(configuration: configuration)
    }

    func makeUIView(context: Context) -> SceneProbeView {
        let view = SceneProbeView()
        view.isUserInteractionEnabled = false
        let controller = context.coordinator
        view.onSceneChange = { controller.attach(to: $0) }
        return view
    }

    func updateUIView(_ view: SceneProbeView, context: Context) {
        context.coordinator.update(content)
    }

    static func dismantleUIView(_ view: SceneProbeView, coordinator: DockWindowController) {
        coordinator.detach()
    }
}

final class SceneProbeView: UIView {
    var onSceneChange: ((UIWindowScene?) -> Void)?

    override func didMoveToWindow() {
        super.didMoveToWindow()
        onSceneChange?(window?.windowScene)
    }
}

@MainActor
final class DockWindowController {
    private let configuration: FloatingDockConfiguration
    let model = DockModel()
    /// A plain copy of `model.content`. `update(_:)` runs inside `updateUIView`,
    /// where SwiftUI records every observable read as a dependency, so reading the
    /// model there and then writing it loops forever.
    private var content = DockContent()
    private var window: DockWindow?
    private var viewController: DockViewController?

    init(configuration: FloatingDockConfiguration) {
        self.configuration = configuration
    }

    func attach(to scene: UIWindowScene?) {
        guard let scene, model.scene !== scene else { return }
        detach()
        model.scene = scene
        if content.isPresented {
            makeWindow(in: scene)
        }
    }

    func update(_ newContent: DockContent) {
        let previous = content
        content = newContent
        model.content = newContent

        if newContent.isPresented != previous.isPresented {
            if newContent.isPresented {
                if window == nil, let scene = model.scene {
                    makeWindow(in: scene)
                }
                window?.isHidden = false
            } else {
                viewController?.setExpanded(false, animated: false)
                window?.isHidden = true
            }
        }
        if newContent.title != previous.title || newContent.icon != previous.icon {
            viewController?.updateButton(title: newContent.title, icon: newContent.icon)
        }
        viewController?.updateLabel(newContent.buttonLabel)
    }

    func detach() {
        window?.isHidden = true
        window = nil
        viewController = nil
        model.scene = nil
        model.isPanelOpen = false
    }

    private func makeWindow(in scene: UIWindowScene) {
        let viewController = DockViewController(model: model, configuration: configuration)
        viewController.updateButton(title: content.title, icon: content.icon)
        viewController.updateLabel(content.buttonLabel)
        let window = DockWindow(windowScene: scene)
        window.windowLevel = configuration.windowLevel
        window.backgroundColor = .clear
        window.model = model
        window.rootViewController = viewController
        if configuration.closesOnOutsideTap {
            window.onOutsideTouch = { [weak viewController] in
                guard let viewController, viewController.isExpanded, !viewController.isPanelMoved else { return }
                Task { @MainActor in viewController.setExpanded(false) }
            }
        }
        window.isHidden = false
        self.window = window
        self.viewController = viewController
    }
}

/// Passes through every touch that does not land on the button or the panel. If the user selects it in the panel
/// header, it also passes through the touches on the pass-through areas of the panel.
final class DockWindow: UIWindow {
    var onOutsideTouch: (() -> Void)?
    weak var model: DockModel?
    private let passThroughAreas = NSHashTable<PassThroughAreaView>.weakObjects()

    override var canBecomeKey: Bool { false }

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hit = super.hitTest(point, with: event)
        guard hit == nil || hit === rootViewController?.view else {
            return passesThroughPanel(point, hit: hit) ? nil : hit
        }
        if event?.type == .touches {
            onOutsideTouch?()
        }
        return nil
    }

    func addPassThroughArea(_ area: PassThroughAreaView) {
        passThroughAreas.add(area)
        updateModel()
    }

    func removePassThroughArea(_ area: PassThroughAreaView) {
        passThroughAreas.remove(area)
        updateModel()
    }

    /// SwiftUI adds and removes the areas during a view update, so the model changes after it.
    private func updateModel() {
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.model?.hasPassThroughArea = !self.passThroughAreas.allObjects.isEmpty
        }
    }

    /// A menu that is open above the panel is not in the root view, so it keeps its touches.
    private func passesThroughPanel(_ point: CGPoint, hit: UIView?) -> Bool {
        guard let model, model.isPanelOpen, model.passesTouches else { return false }
        guard let hit, let root = rootViewController?.view, hit.isDescendant(of: root) else { return false }
        return passThroughAreas.allObjects.contains { $0.contains(point, in: self) }
    }
}
