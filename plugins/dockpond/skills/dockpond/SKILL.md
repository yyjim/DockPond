---
name: dockpond
description: Adds and uses the DockPond Swift package in an iOS app. FloatingDock gives a floating debug button with a panel of tools. GaugeDock shows layout facts such as size classes, safe area, and the hinge. TweakDock gives runtime tweaks and A/B test experiments with the @Tweak macro. Use when the user asks for a debug panel, a floating dev-tools button, a layout inspector, runtime tweaks, feature flags in a debug screen, or experiments from YAML, or when the code imports FloatingDock, GaugeDock, or TweakDock.
---

# DockPond

This skill helps you select a library and prevent common mistakes. The API and the examples are in the DockPond guides.

## Select the library

| The user wants | Library | Guide |
| --- | --- | --- |
| A floating button that opens a panel of debug tools or actions | FloatingDock | `README.md`, section "FloatingDock" |
| Window size, size classes, safe area, orientation, scale, or hinge facts, on screen or in code | GaugeDock | `README.md`, section "GaugeDock" |
| Values to change at runtime from a debug screen | TweakDock | `README.md`, section "TweakDock" |
| A/B test variants from Firebase Remote Config | TweakDock | `docs/TweakDockSources.md` |
| A/B test variants from a YAML file | TweakDock and the `tweakdock` gem | `gems/tweakdock/README.md` |

## Read the guide

Read the guide before you write code. Do not guess the API.

1. If the app already uses DockPond, read the guide in the package checkout. It agrees with the version that the app uses.
   - Xcode: `~/Library/Developer/Xcode/DerivedData/<project>/SourcePackages/checkouts/DockPond`
   - SwiftPM: `.build/checkouts/DockPond`
2. If there is no checkout, read the guide at `https://raw.githubusercontent.com/yyjim/DockPond/main/<path>`.
   The README section "Install" has the package URL and the latest version.
3. If the guide does not show a type or an option, read `Sources/<library>` in the checkout.

## Common mistakes

- Apply `.floatingDock` or `.gaugeDock` one time, to the root view of the scene. Do not apply it to each screen.
- The panel does not get custom environment values or environment objects. Give the tool view an `@Observable` model.
- In UIKit, keep a strong reference to `FloatingDockController`.
- Give each dock its own `id` when the app has more than one dock.
- In release builds, disable each dock and each `TweakStore`, also the custom stores.
- Do not edit, format, or lint a Swift file that the `tweakdock` gem generates. Change the YAML file, and generate it again.
- On the command line, give `-skipMacroValidation` to `xcodebuild` when the app uses TweakDock.

## Verify

1. Build the app for an iOS Simulator.
2. In a UI test, find the dock with the accessibility identifiers `FloatingDock.<id>.button` and `FloatingDock.<id>.panel`. The default `id` is `default`, and `gauge` for a gauge dock.
3. To set the start position of the button, give the launch arguments `-FloatingDock.<id>.edge leading` and `-FloatingDock.<id>.fraction 0.2`.
4. To test an experiment variant, give the launch argument `-tweak.<key> <value>`, for example `-tweak.exp_paywall B`.
