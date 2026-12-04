# DockPond

This file has only the rules that the other documents do not have.

- `README.md`: the user guide, and the Swift tooling setup.
- `PLAN.md`: the repository map and the design decisions. Read the decisions before you change behavior.
- `make help`: the build, test, and lint commands. Run `make verify` before a PR.

## Rules

- Use `make`, not `swift build` or `swift test`. They do not work on macOS, because the libraries use UIKit.
- Keep these keys stable, because apps and UI tests use them:
  - Accessibility identifiers `FloatingDock.<id>.button` and `FloatingDock.<id>.panel`.
  - `UserDefaults` keys `FloatingDock.<id>.edge`, `FloatingDock.<id>.fraction`, and `FloatingDock.<id>.tool`.
  - The launch argument `-tweak.<key> <value>`.
- Do not edit `Tests/TweakDockTests/GeneratedExperiments.swift`. Change the fixture in `gems/tweakdock/test/fixtures`, and generate the file again.
- Write unit tests with Swift Testing (`import Testing`). UI tests use XCTest.
- If your agent does not run the hooks in `.claude/settings.json`, run `make format` after you edit Swift files.

## Documentation

- Write docs, comments, commit messages, and PR text in ASD-STE100 Simplified Technical English.
- Write each fact in one place. Link to it from the other documents.
- When you change a public API, update `README.md` or the guide in `docs` in the same PR.
- When you release a version, update it in the README install line, the gem README, and `plugins/dockpond/.claude-plugin/plugin.json`.

## Commits and PRs

- Use Conventional Commits, with the title in lower case after the type: `feat: move the open panel and set its background`.
- The PR body has the sections `# Description`, `# Test Plan`, and `# Screenshots`.
