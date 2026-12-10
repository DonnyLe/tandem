# Tandem

A shared goal tracker for two partners: an iOS app plus an iMessage extension.

- **What we're building:** [docs/SPEC.md](docs/SPEC.md)
- **How we write code** (architecture, MVVM, testing, workflow): [CLAUDE.md](CLAUDE.md)

## Project layout

```
Tandem.xcodeproj          Xcode project (iOS 17+, Swift 6)
Tandem/                   iOS app (SwiftUI)
MessagesExtension/        iMessage extension
TandemTests/              App unit tests (view models)
Packages/GoalKit/         Shared logic: models, progress, payloads
Packages/DesignSystem/    Shared UI tokens: colors, spacing, corner radius
Makefile                  Lint and test commands (see Checks)
Config/                   iMessage extension Info.plist
docs/SPEC.md              Product spec
```

`Tandem/`, `MessagesExtension/` and `TandemTests/` are Xcode synchronized folders: any file you add there is automatically part of that target.

## Quick start

1. Install SwiftLint: `brew install swiftlint`.
2. Open `Tandem.xcodeproj` in Xcode.
3. Under **Signing & Capabilities**, choose your Team for **Tandem** and **TandemMessages**, and change the `com.example.Tandem` bundle IDs to your own.
4. Run on a simulator or your iPhone. To try the extension, open Messages, start a conversation, and pick Tandem from the app drawer.

## Checks

```bash
make                # SwiftLint (strict) + GoalKit tests + DesignSystem build
make check-app      # also builds the app and runs TandemTests on a simulator
make lint           # or run one step: lint, test, test-app
```

CI (`.github/workflows/ci.yml`) runs on every pull request and on pushes to `main`: SwiftLint, GoalKit tests on macOS and on iOS 26.2 and 26.5 simulators, and an app build that runs TandemTests. Xcode is pinned with `XCODE_VERSION` in the workflow.
