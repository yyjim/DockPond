import LogDock
import SwiftUI
import TweakDock
import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        LogSystem.bootstrap(LogConfiguration(redactsMessages: false))
        return true
    }

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }
}

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        if ProcessInfo.processInfo.arguments.contains("-resetTweaks") {
            StudioTweaks.tweakStore.resetAll()
        }
        let window = TweaksWindow(windowScene: windowScene, tweaks: StudioTweaks.allTweaks)
        window.rootViewController = UIHostingController(rootView: PondRoot { [weak window] in window?.presentTweaks() })
        window.makeKeyAndVisible()
        self.window = window
    }
}
