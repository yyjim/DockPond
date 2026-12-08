# DockPond plan

This file records the decisions, the current status, and the next steps for DockPond and its demo apps.

## Repository

- GitHub: https://github.com/yyjim/DockPond (public).
- `main` has the README, the licence, and `.gitignore`. PR #1 (`feat/dockpond-initial`) adds the code.
- Licence: MIT. Version: 0.1.0.
- Bundle IDs use the `io.github.yyjim.DockPondDemo` prefix.

| Path | Contents |
| --- | --- |
| `Sources/FloatingDock` | The floating dock: button, panel, tools, element tools, and the appearance tool. |
| `Sources/TweakDock`, `Sources/TweakDockMacros` | TweakDock: the `@Tweak` and `@Tweaks` macros, `TweakStore`, `TweaksView`, and `TweaksWindow`. |
| `Sources/GaugeDock` | `LayoutGauge`: window, screen, orientation, size class, safe area, scale, hinge, and fold facts. |
| `Sources/LogDock` | The `Log` API on top of `os.Logger`, and the log dock. |
| `Tests` | Unit tests for the four products, and the TweakDock macro tests. |
| `DockPondDemo/DockPondDemo.xcodeproj` | The demo project. It uses the package at `..`. |
| `DockPondDemo/SwiftUIDemo` | The SwiftUI demo app. |
| `DockPondDemo/UIKitDemo` | The UIKit demo app ("DockPond UIKit"). |
| `DockPondDemo/TweakDemo` | The TweakDock demo app ("DockPond Tweaks"). |
| `DockPondDemo/PondDemo` | One demo app for all four libraries ("DockPond"). |
| `DockPondDemo/TweakDemoUITests` | UI tests for the TweakDock demo. |
| `DockPondDemo/Shared` | Types that both demo apps compile: `HingeState`, `FoldAxis`, `Posture`. |
| `DockPondDemo/SwiftUIDemoUITests` | UI tests for the SwiftUI demo. |

## Decisions

### Platform

- The package and the demos support iOS 17 and later.
- Put `#available(iOS 27.1, *)` around the hinge APIs (`DeviceHinge`, `UIHingeInteraction`).
- The package is not only for iPhone Duo. On a device without a hinge, do not show hinge or fold information.
- Support all orientations on iPhone. Face ID iPhones do not rotate upside down.
- Support SwiftUI and UIKit with the same features.

### FloatingDock

- The app installs a dock at launch. There is no switch in the app to remove it.
- The dock button moves like AssistiveTouch. It docks to the nearest edge. It saves its edge and position in `UserDefaults` (`FloatingDock.<id>.edge`, `FloatingDock.<id>.fraction`).
- A drag on the panel header moves the open panel. The panel then docks to the nearest edge, unless `panelSnapsToEdge` is `false`. A moved panel ignores outside taps. The dock keeps the panel place in memory only, and a drag of the button clears it.
- `panelBackground` sets how much of the app shows through the panel: `.regular`, `.translucent`, or `.plain`, each with an optional `.opacity(_:)`. It is the only configuration option that a dock follows after creation.
- An app can have more than one dock. Only one panel is open at a time in a window scene.
- A dock holds one or more `DockTool` values. `panelStyle` is `.tabs` or `.sections`.
- A panel with one tool shows no tabs and no section header.
- A tool can be a custom SwiftUI view, a custom UIKit view, or a ready-made tool (`.appearance()`, `.layoutGauge(_:)`).
- Element tools (`.toggle`, `.selector`, `.stepper`, `.slider`, `.button`) change one app value. The panel puts all element tools of a dock into one "General" tool. SwiftUI uses bindings. UIKit uses `get`/`set` closures.
- After any element changes a value, all elements read their values again. This keeps closure-backed UIKit values correct.
- Dock actions and tool actions close the panel. Controls in the panel do not close it.
- FloatingDock, GaugeDock, and LogDock each have a 44 pt duck icon with a transparent background. The button shows an image icon with no glass, and a symbol icon on glass.
- `icon` sets the button, and `headerIcon` sets the panel header. They replace `systemImage` of 0.6.0, which set both. They are parameters of the dock functions, and not of `FloatingDockConfiguration`, because each dock has its own default icon.
- `FloatingDockIcon` is a struct with static values. Each library adds its own icon and keeps its own image, so an app gets only the images of the libraries that it uses.
- The default `buttonSize` is 44 pt, the same as the icons and the minimum touch area. It was 60 pt, which covered too much of the app.
- Accessibility identifiers include the dock id: `FloatingDock.<id>.button`, `FloatingDock.<id>.panel`.

### GaugeDock

- GaugeDock shows device facts only. The app makes layout decisions.
- iOS does not give the fold position. GaugeDock estimates it: the fold crosses the middle of the longer screen edge. The UI labels it "estimated".
- The fold section shows only on a device with a hinge.

### LogDock

- LogDock uses `os.Logger` and no external library. CocoaLumberjack is useful for log files, and LogDock has none.
- The API matches PicLog in PicCollage: `Log<Category>`, `LogCategory`, and `LogSystem.bootstrap`.
- Each category is an `os.Logger` category, so Xcode and Console.app can filter on it.
- Each line starts with a level mark (⬜ 🟦 🟨 🟥) and the category, as in PicLog. The message that `handler` gets has no mark.
- `warning` uses the default type and not the error type, so Console.app can show warnings and errors apart.
- Messages are private by default. An app can turn this off in debug builds.
- LogDock does not depend on Firebase. The app sends entries to a crash reporter with `handler`.
- LogDock supports watchOS, because the Rumbo watch app uses it. It depends on FloatingDock only on iOS, so the log dock is not available on watchOS.
- The log dock reads the latest entries from memory (`historyLimit`). It does not read the system log, because `OSLogStore` is slow and gives redacted messages.
- The log dock has the same API shape as the gauge dock: `.logDock()`, `FloatingDockController.logDock()`, `DockTool.logs()`, `LogListView`, and `LogListUIView`.
- Many logs in a short time give one update of the list.

### TweakDock experiments

- Each `@Tweak` declares its whole experiment in `from: .experiment(key, devices:)`, as one YAML entry does in PicCollage.
- The first version has only `.experiment`. Config values, local splits, rollouts, and custom providers can come later.
- The store gets `experimentProvider` in `init`, and it does not change. The store needs no lock for it.
- `defaultValue` stays on `@Tweak`, because each tweak needs it, and the macro uses it to check the type.
- The order is override, then a launch argument (`-tweak.<key>`), then the provider, then the default value. A value that is not valid goes to the next step.
- `devices` applies to the provider. Launch arguments and overrides apply on all devices.
- `isEnabled = false` disables overrides and launch arguments. Provider values still apply, so an experiment tweak is also the release read path.
- An invalid provider value gives `currentValue == .default(defaultValue)`. The store does not clamp or correct it. This keeps the analytics rule: `.default` reports `"default"`.
- The device comes from the model identifier, because `UIDevice` can be read only on the main thread.
- `.phone` is `[.standardPhone, .foldablePhone]`, so existing `.phone` experiments include iPhone Duo. The foldable model identifiers are copied from DeviceKit, so DockPond does not depend on it. `UIHingeInteraction` needs a view and the main thread, so the store cannot use it.
- `TweakCurrentValue` is one enum (`.default`, `.source`, `.override`), and each case holds its value. The provider value that an override hides is internal. Only the tweaks UI shows it.
- TweakDock does not depend on Firebase. The app adds the Firebase adapter (see `docs/TweakDockSources.md`). A Firebase product in DockPond would add Firebase to the dependency graph of each DockPond user, and tie DockPond releases to Firebase versions.
- The TweakDock demo uses `DemoRemoteConfig` as a fake remote config. It keeps the activated values in `UserDefaults` and sends `changes`.

### Demo apps

- SwiftUI demo: three docks. "Dev Tools" (tabs: General, Controls, Appearance), "Style" (element tools only), and the gauge dock.
- UIKit demo: two docks. "Dev Tools" (sections: Layout, General, Controls, Appearance) and "Style" (element tools only).
- The hinge history keeps the last 30 hinge state changes. Angle-only updates do not add rows.
- The SwiftUI split layout does not use `.inspector`. SwiftUI's inspector crashes `UISplitViewController` when the window resizes while it shows.

## Testing

- Use the Xcode MCP tools (`BuildProject`, `RunSomeTests`) when possible.
- Run the UI tests on the "iPhone Duo" simulator (iOS 27.1). Tests that need a hinge skip on other devices.
- Run only the tests that a change affects.
- Package unit tests: `xcodebuild test -scheme DockPond -destination 'platform=iOS Simulator,name=iPhone Duo' -skipMacroValidation`.
- Do not use the `DockPond-Package` scheme. It includes the macro tests, which cannot load on iOS.
- Macro tests: `xcodebuild test -scheme TweakDockMacros -destination 'platform=macOS' -skipMacroValidation`.
- The shared `DockPond` and `TweakDockMacros` schemes are in `.swiftpm/xcode/xcshareddata/xcschemes`.

## Status

- Done: FloatingDock, GaugeDock, tools, panel styles, element tools, multiple docks, both demos, and the code review fixes.
- On 2026-10-26, all 7 dock UI tests passed from `DockPondDemo/` on the iPhone Duo simulator. The orientation test did not run.

## Next steps

1. Test the UIKit demo by hand: the Style dock, the live hinge history, and the sections panel.
2. Run the UI tests again after the rename to `SwiftUIDemo`, and run the orientation test.
3. Add a UI test target for the UIKit demo.
4. Update the design guide artifact (https://claude.ai/artifact/FBiv7hjUnsnM7NTfqRnShy). It shows the dock before tools existed.
5. Merge PR #1.
