<p align="center">
  <img src="docs/logo.png" alt="DockPond logo: a duck in a round pool float" width="200">
</p>

<h1 align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/wordmark-dark.svg">
    <img src="docs/wordmark-light.svg" alt="DockPond" width="284" height="47">
  </picture>
</h1>

<p align="center">Floating docks for iOS layout work.</p>

DockPond has four libraries:

| Library | Use |
|---|---|
| **FloatingDock** | A floating button that docks to a screen edge and opens a panel. You supply the panel content and its actions. |
| **GaugeDock** | A layout gauge. It measures the window size, the screen, the orientation, the size classes, the safe area, the display scale, and the hinge. It can show the values in a floating dock. |
| **LogDock** | A small log API with levels and categories, on top of `os.Logger`. A floating dock shows the latest logs in the app. |
| **TweakDock** | Runtime tweaks. Declare values with macros, and change them in a debug screen while the app runs. |

Requirements: iOS 17 or later, Swift 6. LogDock also supports watchOS 10 or later. The hinge values need iOS 27.1 or later.

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/floating-dock.gif" alt="The dock button moves to an edge, opens the Dev Tools panel, switches tabs, and changes the appearance" width="260"></td>
    <td align="center"><img src="docs/screenshots/layout-gauge.gif" alt="The gauge dock opens and shows window, screen, size class, safe area, hinge, and posture rows" width="260"></td>
  </tr>
  <tr>
    <td align="center"><b>FloatingDock</b>: a panel of tools</td>
    <td align="center"><b>GaugeDock</b>: layout facts</td>
  </tr>
</table>

## Install

Add the package to `Package.swift`:

```swift
.package(url: "https://github.com/yyjim/DockPond", from: "1.0.1")
```

Then add the products that you need to your target:

```swift
.product(name: "FloatingDock", package: "DockPond"),
.product(name: "GaugeDock", package: "DockPond"),
.product(name: "LogDock", package: "DockPond"),
.product(name: "TweakDock", package: "DockPond"),
```

In Xcode, select **File > Add Package Dependencies**, and enter the repository URL.

## FloatingDock

The dock shows a button in a separate window above the app, also above sheets.

- Drag the button. When you release it, it moves to the nearest screen edge. The dock keeps this position after rotation, a fold, and a new launch.
- After a period without use, the button fades.
- Tap the button to open the panel. Tap outside the panel to close it. The app also receives that tap.
- Drag the panel header to move the open panel. The panel docks to the nearest edge. A moved panel stays open when you tap outside it. It opens at the same place until you move the button. A panel that you release within 10 points of its place at the button is not a moved panel.
- Tap a panel action to close the panel and run the action.

### SwiftUI

Apply the modifier one time, to the root view of the scene:

```swift
import FloatingDock

WindowGroup {
    RootView()
        .floatingDock(title: "Tools", icon: .symbol("wrench.and.screwdriver")) {
            ToolsView(model: model)
        } actions: {
            Button("Settings", systemImage: "slider.horizontal.3") { showsSettings = true }
        }
}
```

The panel is not in the hierarchy of your view, so it does not get your custom environment values. Give the content an observable model to read.

### UIKit

Create the controller in `scene(_:willConnectTo:options:)`, and keep a strong reference to it:

```swift
import FloatingDock

let dock = FloatingDockController(title: "Tools", contentView: toolsView)
dock.actions = [
    FloatingDockAction(title: "About", systemImage: "info.circle") { showAbout() },
]
dock.install(in: windowScene)
self.dock = dock
```

The content view must calculate its size with Auto Layout. You can also give a SwiftUI view with `FloatingDockController(title:content:)`.

### Configuration

Use `FloatingDockConfiguration` to change the dock. The dock reads it one time, when you create the dock. Only `panelBackground` can change later.

| Option | Default | Use |
|---|---|---|
| `id` | `"default"` | The key for the saved button position. Give each dock its own `id`. |
| `initialEdge`, `initialPosition` | `.trailing`, `0.7` | The start position before the user moves the button. |
| `buttonSize` | `44` | The width and height of the button. |
| `idleDelay`, `idleOpacity` | 3 seconds, `0.45` | When the button fades, and how much. |
| `closesOnOutsideTap` | `true` | Closes the panel when a tap occurs outside it. |
| `windowLevel` | `.alert + 1` | The level of the dock window. |
| `tint` | `.primary` | The tint of the panel: its actions, its element controls, and the tool content. A view keeps its own tint if it sets one. |
| `panelBackground` | `.regular` | How much of the app shows through the panel. `.translucent` uses a thinner blur. `.plain` uses the system background color with no blur. Add `.opacity(_:)` to any of them, for example `.translucent.opacity(0.7)`. A SwiftUI dock follows later changes to this option. In UIKit, set `panelBackground` of the controller. |
| `panelSnapsToEdge` | `true` | Docks the panel to the nearest edge after the user moves it. If it is `false`, the panel stays where the user releases it. A drag of less than 10 points does not move the panel. |
| `panelMaxWidth` | `340` | The width of the panel, if the screen has space for it. `.infinity` uses all the available width. A value below 300 gives 300. |

### Tools

A panel can hold more than one tool. Each `DockTool` has a title, an icon, a view, and optional actions.

```swift
.floatingDock(title: "Dev Tools", icon: .symbol("wrench.and.screwdriver"), panelStyle: .tabs) {
    DockTool("Controls", systemImage: "slider.horizontal.3") {
        ControlsView(model: model)
    } actions: {
        Button("Reset", systemImage: "arrow.counterclockwise") { model.reset() }
    }
    DockTool.layoutGauge(gauge)
    DockTool.appearance()
} actions: {
    Button("About", systemImage: "info.circle") { showsAbout = true }
}
```

`panelStyle` sets how the panel shows more than one tool:

| Style | Result |
|---|---|
| `.tabs` (default) | One tool at a time, with a tab for each tool. The actions of the tool show in the panel header. |
| `.sections` | All tools in one panel. Each tool has a header that collapses it. The actions of the tool show in its header. |

A panel with one tool shows no tabs and no section header.

Actions close the panel when you tap them. This applies to the actions of the dock and to the actions of a tool. Controls in a tool view do not close the panel.

Ready-made tools:

| Tool | Use |
|---|---|
| `DockTool.appearance()` | Sets the window scene to the system, light, or dark appearance. It changes all SwiftUI and UIKit windows in the scene. |
| `DockTool.layoutGauge(_:sections:)` | Shows the GaugeDock rows. It is in the GaugeDock library. Refer to [GaugeDock](#gaugedock). |

In UIKit, make a tool from a view that calculates its size with Auto Layout:

```swift
let dock = FloatingDockController(title: "Dev Tools", panelStyle: .sections, tools: [
    .layoutGauge(gauge),
    DockTool(title: "Controls", systemImage: "slider.horizontal.3", contentView: controlsView,
             actions: [FloatingDockAction(title: "Reset", systemImage: "arrow.counterclockwise") { reset() }]),
    .appearance(),
])
```

A tool that must change the window scene can read it from the `floatingDockScene` environment value.

### Element tools

Element tools show or change one value of the app. You do not write a view for them. The panel puts all element tools of a dock into one "General" tool. You can use element tools together with other tools in one dock.

```swift
.floatingDock(title: "Dev Tools", icon: .symbol("wrench.and.screwdriver")) {
    DockTool.toggle("Grid", isOn: $settings.showsGrid)
    DockTool.selector("Theme", selection: $settings.theme, options: [
        "Ocean": .ocean, "Forest": .forest, "Sand": .sand,
    ])
    DockTool.stepper("Columns", value: $settings.columns, in: 1...6)
    DockTool.slider("Speed", value: $settings.speed, in: 0...2)
    DockTool.button("Reset", systemImage: "arrow.counterclockwise") { settings.reset() }
    DockTool.value("Size") { "\(settings.columns) × \(settings.rows)" }
}
```

A value row shows text that the user cannot change, for example the app version. The row reads its value again each time the panel opens.

A selector with four options or fewer shows segments. A selector with more options shows a menu.

A switch uses the panel `tint` by default. Give `tint` to set its own color, for example `DockTool.toggle("Grid", isOn: $settings.showsGrid, tint: .green)`. A `FloatingDockAction` also takes a `tint`.

A switch shows at the trailing edge of its row by default. Give `alignment: .leading` to show it next to the title.

In UIKit, give closures that read and write the value:

```swift
dock.tools = [
    .toggle("Grid", get: { settings.showsGrid }, set: { settings.showsGrid = $0 }),
    .selector("Theme", options: ["Ocean", "Forest", "Sand"],
              get: { settings.themeIndex }, set: { settings.themeIndex = $0 }),
]
```

### Icon

<img src="Sources/FloatingDock/Resources/Media.xcassets/DockIcon.imageset/DockIcon@3x.png" alt="FloatingDock icon: a duck in a swim ring" width="44" align="right">

Each dock has a default icon. Give `icon` to change it:

| Icon | The button shows |
|---|---|
| `.lifebuoy` | The duck in a swim ring. The default of a floating dock. |
| `.gauge` | The GaugeDock duck. The default of a gauge dock. Import GaugeDock to use it. |
| `.log` | The LogDock duck. The default of a log dock. Import LogDock to use it. |
| `.symbol("hammer")` | An SF Symbol on glass. |
| `.image(Image("mascot"))` | Your image, with no glass. For a `UIImage`, use `Image(uiImage:)`. |

```swift
RootView().logDock(icon: .lifebuoy)                                  // SwiftUI

let dock = FloatingDockController.logDock(icon: .lifebuoy)           // UIKit
```

The panel header shows the same icon. Give `headerIcon` to show a different one. The header of a gauge dock shows a symbol that follows the layout, unless you give `headerIcon`.

### Custom button

Add a `label` closure to show your own view in place of the default button. The closure receives a `FloatingDockButtonState` with the live state of the button:

| Property | Value |
|---|---|
| `edge` | The edge of the button. During a drag, it is the edge that the button moves to when the user releases it. |
| `isDragging` | `true` while the user drags the button. |
| `isExpanded` | `true` while the panel is open. The button fades out and becomes smaller while the panel shows. |
| `isIdle` | `true` after the button fades because nobody used it. |

```swift
.floatingDock(title: "Pool Toys", headerIcon: .symbol("bird.fill")) {
    DockTool("Toys", systemImage: "bird.fill") { ToysPanel() }
} label: { state in
    Image("duck")
        .resizable()
        .frame(width: 56, height: 56)
        .scaleEffect(x: state.edge == .trailing ? -1 : 1)
        .rotationEffect(.degrees(state.isDragging ? 15 : 0))
        .animation(.spring, value: state)
}
```

In UIKit, call `setButtonLabel(_:)` on the controller. Call `removeButtonLabel()` to show the `icon` again.

The dock keeps the drag, the edge snapping, and the tap. The label does not receive touches, and it can draw outside the button. The touch area is `buttonSize`, and it is never smaller than 44 points. VoiceOver reads the `title`. The panel header shows `headerIcon`. The label gets the `tint` of the configuration.

### More than one dock

You can show more than one dock at the same time. Give each dock its own `id` and its own start position, so the buttons do not start on top of each other:

```swift
RootView()
    .floatingDock(title: "Tools", configuration: FloatingDockConfiguration(id: "tools")) { ToolsView() }
    .gaugeDock(configuration: FloatingDockConfiguration(id: "gauge", initialEdge: .leading))
```

Only one panel is open at a time in each window scene. When you open a panel, the other docks close their panels. The docks do not move apart if you drag one button onto another.

UI tests can find each dock by its accessibility identifier: `FloatingDock.<id>.button` and `FloatingDock.<id>.panel`.

To show the dock in debug builds only, set `isEnabled` (SwiftUI) or `isEnabled` on the controller (UIKit) to `false` in release builds.

## GaugeDock

<img src="docs/gaugedock-logo.png" alt="GaugeDock logo: a duck that measures a folding phone with a ruler" width="120" align="right">

GaugeDock measures the layout of a window, and shows the values in a floating dock.
You can also read the values in your code.

### One line

```swift
import GaugeDock

RootView().gaugeDock()                               // SwiftUI

let gauge = LayoutGauge()                            // UIKit
gauge.attach(to: window)
let dock = FloatingDockController.gaugeDock(gauge)
dock.install(in: windowScene)
```

The dock title shows the size classes, for example "Regular · Compact". The panel shows these rows:

```
Window       951 × 669 pt · full screen
Screen       951 × 669 pt
Orientation  Landscape · right
Size class   H regular · V compact
Safe area    T 0 · L 59 · B 21 · R 59
Scale        3×
Hinge        Half Open · 92°                       ┐
Posture      Book                                  ├ only on a device with a hinge
Fold         Vertical at x 476 pt (estimated)      ┘
```

Use `sections:` to show fewer rows, for example `.gaugeDock(sections: [.window, .sizeClasses])`.

### Gauge icon

<img src="Sources/GaugeDock/Resources/Media.xcassets/DockIcon.imageset/DockIcon@3x.png" alt="GaugeDock icon: a duck behind a corner ruler" width="44" align="right">

The button shows the GaugeDock duck. To change it, give an `icon`, for example `.gaugeDock(icon: .symbol("ruler"))`. See [Icon](#icon).

To show your own view in place of the default button, add a `label` closure. It works as in [Custom button](#custom-button).

```swift
RootView().gaugeDock { state in
    Image("gauge")
        .rotationEffect(.degrees(state.isDragging ? 15 : 0))
}
```

In UIKit, call `setButtonLabel(_:)` on the controller.

### Read the values in your code

`LayoutGauge` is observable. Use `snapshot` to make your own layout decisions:

```swift
@State private var gauge = LayoutGauge()

RootView()
    .layoutGauge(gauge)
    .floatingDock(title: "My App") {
        LayoutGaugeView(gauge)
        MyRows(model: model)
    }
```

In UIKit, call `gauge.observe { snapshot in … }` and keep the returned observation.

iOS gives the hinge state and angle, but not the position of the fold on the screen. GaugeDock estimates the fold: it crosses the longer edge of the screen at its middle. The Fold row always says "estimated". Compare it with a real device before you use it for layout.

## LogDock

<img src="docs/logdock-logo.png" alt="LogDock logo: a detective duck that examines a log window with a magnifying glass" width="120" align="right">

LogDock gives each app the same log API on top of `os.Logger`, and shows the latest logs in a floating dock. It writes no files.

### Write logs

Declare the categories of your app:

```swift
import LogDock

typealias Log = LogDock.Log<AppLogCategory>

enum AppLogCategory: String, LogCategory {
    case music = "Music"
    case store = "Store"
}
```

Set it up one time, at launch. Then write logs:

```swift
LogSystem.bootstrap(LogConfiguration(minimumLevel: .info))

Log.info("Playlist loaded", category: .music)
Log.error("Purchase failed: \(error)", category: .store)
```

Each line starts with a level mark and the category:

```
⬜ Volume: 0.5
🟦 [Music] Playlist loaded
🟨 [Store] (MyApp/Store.swift:42) No products
🟥 [Store] (MyApp/Store.swift:57) Purchase failed: timeout
```

| Option | Default | Use |
|---|---|---|
| `minimumLevel` | `.debug` | The lowest level that goes to the console, to the log dock, and to `handler`. |
| `sendsToConsole` | `true` | Sends lines to Xcode and Console.app. |
| `redactsMessages` | `true` | Shows `<private>` in place of the message in the system log of a device. Xcode still shows the text while it runs the app. |
| `historyLimit` | `500` | The number of latest entries that stay in memory for the log dock. `0` keeps none. The messages are not redacted. |
| `handler` | `nil` | Receives each `LogEntry`, for example to send errors to a crash reporter. The message is not redacted. |

Warnings and errors add the file and line of the call, because Xcode links each line to LogDock and not to the caller. The location is before the message, because the system log cuts the end of a long line.

### Show the logs in the app

```swift
RootView().logDock()                            // SwiftUI

let dock = FloatingDockController.logDock()     // UIKit
dock.install(in: windowScene)
self.dock = dock
```

<img src="Sources/LogDock/Resources/Media.xcassets/DockIcon.imageset/DockIcon@3x.png" alt="LogDock icon: a duck above a console with log rows" width="44" align="right">

The button shows the LogDock duck. To change it, give an `icon`, for example `.logDock(icon: .symbol("ladybug"))`. See [Icon](#icon).

The panel shows the newest entry first:

- The level buttons show the number of entries for each level. Tap a button to hide or show its level.
- The filter menu selects one category.
- The copy button copies the entries that show. Touch and hold an entry to copy only that entry.
- The clear button removes the entries from memory. It does not change the system log.

To show longer lines on a wide screen, make the panel wider:

```swift
.logDock(configuration: FloatingDockConfiguration(id: "log", panelMaxWidth: 500))
```

To see the app through the logs, make the panel and the color behind the log text transparent:

```swift
.logDock(
    listBackground: .logConsole.opacity(0.6),
    configuration: FloatingDockConfiguration(id: "log", panelBackground: .translucent.opacity(0.7))
)
```

The log text is white, so use a dark color for `listBackground`. The panel still receives the touches inside it. To touch the app through the logs, tap the hand in the panel header. You can still scroll the logs at their trailing edge, which is 44 points wide.

To add the logs to a dock that you already have, use `DockTool.logs()`:

```swift
.floatingDock(title: "Dev Tools", icon: .symbol("wrench.and.screwdriver")) {
    DockTool.logs()
    DockTool.appearance()
}
```

To show the list in your own view, use `LogListView` (SwiftUI) or `LogListUIView` (UIKit). To show your own view in place of the default button, add a `label` closure. It works as in [Custom button](#custom-button).

In release builds, set `isEnabled` to `false` and `historyLimit` to `0`.

The log dock is for iOS. On watchOS, LogDock has only the log API.

## TweakDock

<img src="docs/tweakdock-logo.png" alt="TweakDock logo: a duck at a fader console" width="120" align="right">

TweakDock lets you change values at runtime from an in-app debug screen.
It uses ideas from [SwiftTweaks](https://github.com/bryanjclark/SwiftTweaks).

### Declare tweaks

```swift
import TweakDock

@Tweaks
enum AppTweaks {
    enum Size: String, CaseIterable, TweakValue { case small, medium, large }

    @Tweak(collection: "UI", group: "Theme", name: "Dark Mode", defaultValue: true)
    static var isDarkMode: Bool

    @Tweak(collection: "UI", group: "Font", name: "Font Size", min: 10, max: 40, defaultValue: 14)
    static var fontSize: CGFloat

    @Tweak(collection: "UI", group: "Appearance", name: "Theme", options: ["light", "dark"], defaultValue: "light")
    static var theme: String

    @Tweak(collection: "UI", group: "Appearance", name: "Size", defaultValue: Size.small)
    static var size: Size

    @Tweak(collection: "Debug", group: "Session", name: "Clear Cache")
    static func clearCache() { /* runs when you tap it */ }
}
```

### Read and write tweaks

```swift
let size = AppTweaks.fontSize
AppTweaks.fontSize = 20

AppTweaks.fontSizeTweak.publisher          // Publishes the current value, then each change.
    .sink { size in /* ... */ }
    .store(in: &cancellables)

AppTweaks.fontSizeTweak.reset()
AppTweaks.tweakStore.resetAll()
```

Each `@Tweak` adds a `<name>Tweak` peer. `@Tweaks` adds `allTweaks`, which the UI uses.

### Show the UI

```swift
// SwiftUI
.sheet(isPresented: $showsTweaks) { TweaksView(AppTweaks.allTweaks) }

// UIKit: shake the device to show the tweaks.
window = TweaksWindow(windowScene: scene, tweaks: AppTweaks.allTweaks)
```

To show the tweaks without a shake, for example from a dock action, call `presentTweaks()` on the window. Give `onDismiss` to `TweaksView` to show a close button.

### Storage and app groups

`TweakStore` saves the changed values to `Application Support/TweakDock/<name>.json`.
To share tweaks with app extensions, make a store in an app group container, and give it to `@Tweaks`:

```swift
extension TweakStore {
    static let appGroup = TweakStore(appGroup: "group.com.example.app")
}

@Tweaks(store: .appGroup)
enum AppTweaks { ... }
```

Declare the store one time.

Each process reads the file when it makes the store, and again before each change.
A change keeps the changes that other processes saved.
An extension sees the changes of the app only when it makes a store or changes a tweak.

### Disable in release builds

```swift
#if !DEBUG
TweakStore.shared.isEnabled = false        // The store of each @Tweaks type without store:
TweakStore.experiments.isEnabled = false   // A custom store. Refer to "Use more than one store".
#endif
```

`isEnabled` is a property of the store, not of a `@Tweaks` type.
A disabled store ignores overrides and launch arguments.
Each tweak in the store returns its source value or its default value.

Set `isEnabled` on each store that the app uses.
All `@Tweaks` types that use the same store are disabled together.
`AppTweaks.tweakStore` is the same object as `TweakStore.shared` when `AppTweaks` has no `store:`.

### Experiments

Give `from: .experiment(key)` to read the value of a tweak from an A/B test service, such as Firebase Remote Config.
The store uses the override, then a valid experiment value, then the default value.

```swift
// Give the store its own name, so that it does not share Tweaks.json with TweakStore.shared.
@Tweaks(store: TweakStore(name: "Experiments", experimentProvider: FirebaseValueProvider.shared))
enum Experiments {
    enum Paywall: String, CaseIterable, TweakValue { case A, B, C }

    @Tweak(collection: "Experiments", group: "Paywall", name: "Layout",
           defaultValue: Paywall.A, from: .experiment("exp_paywall"))
    static var paywall: Paywall
}

Experiments.paywall                    // The remote value when it is valid, else .A.
Experiments.paywallTweak.currentValue  // .default(.A), .source("Firebase", .B), or .override(.C)
```

The tweaks UI shows each case of `Paywall` in a picker.
An experiment value is valid only when it is equal to a raw value, for example `"B"`.

For devices, launch arguments, `experimentProperties` for analytics, and a Firebase adapter, see [TweakDock experiments](docs/TweakDockSources.md).

To write the experiments from a YAML file, use the [tweakdock gem](gems/tweakdock/README.md):

```yaml
output: Experiments.swift
store: .experiments
experiments:
  exp_paywall: [A, B, C]
```

### Use more than one store

Each `@Tweaks` type uses one store. Without `store:`, it uses `TweakStore.shared`, which saves to `Tweaks.json`.
Use a different store for a different set of tweaks, for example the experiments:

```swift
extension TweakStore {
    static let experiments = TweakStore(name: "Experiments", experimentProvider: FirebaseValueProvider.shared)
}

@Tweaks                        // TweakStore.shared
enum AppTweaks { ... }

@Tweaks(store: .experiments)   // Experiments.json
enum Experiments { ... }
```

- Give each store a different name. Two stores with the same name use the same file, but they do not publish the changes of each other.
- Declare each store one time, as a `static let`.
- Only a store with `experimentProvider` reads experiment values. In a store without it, each experiment uses its default value.
- `isEnabled` and `resetAll()` apply only to their store.

Each tweak keeps its store, so one `TweaksView` can show the tweaks of all stores:

```swift
TweaksView(AppTweaks.allTweaks + Experiments.allTweaks)
TweaksWindow(windowScene: scene, tweaks: AppTweaks.allTweaks + Experiments.allTweaks)
```

A shake shows the tweaks when the store of one of the tweaks is enabled.

### Supported types

`Bool`, `Int`, `Double`, `CGFloat`, `String`, and `String`-backed `CaseIterable` enums.
To add a type, conform it to `TweakValue`.

When you open a project that uses TweakDock for the first time, Xcode asks you to trust the TweakDock macros.

## Demo

`DockPondDemo/DockPondDemo.xcodeproj` has four apps that use this package:

- **PondDemo** ("DockPond"): one app for all four libraries. Pool Party shows a FloatingDock with a custom duck button. Pool Survey shows a GaugeDock with a custom gauge button. Log Detective shows a LogDock and writes logs at each level. Duck Studio shows TweakDock. A Lifeguard dock with a lifebuoy button shows on every screen.
- **SwiftUIDemo** (SwiftUI): a Dev Tools dock with tabs, a Style dock with element tools, and the gauge dock.
- **UIKitDemo** (UIKit): a Dev Tools dock with sections, and a Style dock with element tools.
- **TweakDemo**: TweakDock tweaks of each control type, and `TweaksWindow`. Its UI tests edit tweaks, check that the app updates, and check that the values stay after a relaunch.

SwiftUIDemo and UIKitDemo adapt their layout to the iPhone Duo hinge. Run them on the "iPhone Duo" simulator to see the hinge tools.

## Development

Run the unit tests of the four libraries on iOS:

```sh
xcodebuild test -scheme DockPond -destination 'platform=iOS Simulator,name=iPhone Duo' -skipMacroValidation
```

The TweakDock macro tests run only on macOS:

```sh
xcodebuild test -scheme TweakDockMacros -destination 'platform=macOS' -skipMacroValidation
```

### Swift tooling

The [swift-style](https://github.com/yyjim/swift-style) gem runs SwiftLint and SwiftFormat. The gem sets the tool versions, and mise installs them on the first run.

The tools need [mise](https://mise.jdx.dev), Ruby 3.2 or later with Bundler, and Node 18 or later.

After you clone the repo, install the gem and the Husky hooks. Run `npm install` in each new git worktree too, because the worktree has no hooks before that.

```sh
bundle install
npm install
```

```sh
bundle exec swift-style check --all   # report the findings in all files
bundle exec swift-style fix           # fix the changed Swift files
bundle exec swift-style fix --all     # fix all Swift files
```

Edit the rules in `.swift-style.yml`. Then run `bundle exec swift-style sync`. Do not edit `.swiftlint.yml` or `.swiftformat`, because `sync` writes them.

The Husky pre-push hook runs `bundle exec swift-style check` on the outgoing Swift files. It changes no files. Use `git push --no-verify` when you need to bypass the hook.

After Claude Code edits a Swift file, a hook in `.claude/settings.json` formats the file and fixes it.

`.git-blame-ignore-revs` lists the commits that only format code. GitHub ignores them in the blame view. Run `git config blame.ignoreRevsFile .git-blame-ignore-revs` to ignore them locally too.

## Licence

MIT. Refer to [LICENSE](LICENSE).
