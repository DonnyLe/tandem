# Tandem

A shared goal tracker for two partners: an iOS app plus an iMessage extension. The product spec is in `docs/SPEC.md`. iOS 17+, Swift 6, SwiftUI.

These are the rules for writing code in this repo. They will change as the project grows; update this file in the same PR when a rule changes.

## Overview

- **App (`Tandem/`):** the screens, built with MVVM (below). Its unit tests are in `TandemTests/`.
- **iMessage extension (`MessagesExtension/`):** compose and read cards in Messages. It reuses the app's shared code; keep extension-only code here.
- **GoalKit (`Packages/GoalKit`):** shared logic for the app and the extension: models, business rules, store protocols, message payloads. No UI. Tested with `swift test`, which is fast and needs no simulator.
- **DesignSystem (`Packages/DesignSystem`):** shared UI tokens for the app and the extension. For now only colors (`Palette`); fonts, spacing and components come later. Checked with its gallery previews, not tests.

If logic could be tested without UI, it belongs in GoalKit, not in a view model. Add to this list when you add a top-level folder or package.

## MVVM

We follow MVVM as far as SwiftUI allows.

### Models (GoalKit)

- Plain value types: `struct` (or `enum`), `Codable`, `Sendable`, `Equatable`. No SwiftUI import.
- Business rules are functions in GoalKit (e.g. `progress(for:in:)`), not methods on view models, so `swift test` covers them.
- Data access goes through protocols, e.g. `protocol GoalStore: Sendable`. The real store (JSON in the App Group container) is one implementation; tests and previews use an in-memory one.

### View models (app)

- One per screen, not per row: `@Observable @MainActor final class <Screen>ViewModel`.
- Holds the screen's state. Loading and errors are part of that state, usually as an enum.
- Exposes intent methods named after what the user did: `log(_:)`, `delete(_:)`, `refresh()`.
- Gets its dependencies through `init` as protocols, so tests and previews can pass mocks.
- No `import UIKit`, no SwiftUI view types, no formatting for display beyond simple strings.
- Async work goes in `async` methods; the view calls them from `.task` or a button.
- Keep each screen's view and view model together, and its tests in `TandemTests/`.

### Views (app)

- **Readable first.** `body` should read like an outline of the screen. Split it into named pieces, each its own `@ViewBuilder` property (e.g. `header`, `goalList`, `emptyState`) or a private subview when it needs its own parameters or state.
- **Don't abstract too early.** Keep a piece local to its view until the same thing appears 3+ times. Then extract it, and if it's generic (not tied to one feature), move it to the design system.
- **No logic in views.** Views render state and forward user actions to the view model. No business logic in `body`.
- A screen owns its view model with `@State private var viewModel`.
- Small subviews (rows, cards) take plain values and closures, not the view model.
- State shared across screens (signed-in user, partner) lives in one app-level `@Observable` object passed with `.environment(...)`.
- Every screen has a `#Preview` that uses in-memory data. No network, no real user data.

### Shape of a screen

```swift
@Observable @MainActor
final class HomeViewModel {
    enum State: Equatable { case loading, loaded([Goal]), failed(String) }

    private(set) var state: State = .loading
    private let store: any GoalStore

    init(store: any GoalStore) { self.store = store }

    func load() async {
        do { state = .loaded(try await store.loadGoals()) }
        catch { state = .failed("Couldn't load your goals.") }
    }
}

struct HomeView: View {
    @State private var viewModel: HomeViewModel

    init(store: any GoalStore) { _viewModel = State(initialValue: HomeViewModel(store: store)) }

    var body: some View {
        VStack {
            header
            content
        }
        .task { await viewModel.load() }
    }

    @ViewBuilder private var header: some View {
        Text("This week")
    }

    @ViewBuilder private var content: some View {
        switch viewModel.state {
        case .loading: ProgressView()
        case .loaded(let goals): ForEach(goals) { GoalRow(goal: $0) }
        case .failed(let message): Text(message)
        }
    }
}
```

## Swift conventions

- Swift 6 strict concurrency. UI types and view models are `@MainActor`; models are `Sendable`. Don't use `@unchecked Sendable` or `nonisolated(unsafe)` without a comment explaining why it's safe.
- No force unwraps (`!`), `try!` or `fatalError` outside tests, except for true programmer errors, with a comment.
- Handle errors: show the user something or log it. Don't swallow them with `try?` unless failure really doesn't matter, and say so in a comment.
- Prefer `struct` and `enum`; use `final class` only when you need identity or `@Observable`.
- Keep access control tight: `private` by default; `public` only for package APIs the app uses.
- The rule of three applies to all code, not just views: duplicate twice, extract on the third.

## Testing

- New GoalKit logic ships with tests in the same PR.
- Date logic takes a `Calendar` and `TimeZone` (or a `now` date) as parameters. Tests pass fixed ones; never rely on `.current` or `Date()` in tests.
- View models are tested in `TandemTests` with mock stores: call an intent method, then check `state`.
- Use Swift Testing (`import Testing`, `@Test`, `#expect`), not XCTest.

## Design system (#5)

> **Colors only so far.** `Palette` is in `Packages/DesignSystem`. Fonts, spacing, shape and components aren't built yet: until they are, follow the view rules above and keep those values easy to swap later.

The Figma file's Foundations page is the source of truth. All general UI uses `DesignSystem` tokens instead of hard-coded values:

- **Colors:** semantic tokens only, e.g. `Palette.textPrimary`, `Palette.accent`, `Palette.me`, `Palette.partner`. No raw hex or system colors like `.blue` in views. The raw values in `Primitive` are internal to the package.
- **Naming:** each `Palette` name maps one-to-one to a Figma variable. Drop the slashes and camel-case the rest: `background/primary` → `backgroundPrimary`, `me/subtle` → `meSubtle`. Add or rename a color in Figma and the package in the same PR.
- **Partner colors:** dusty rose is `me`, sage is `partner`. Don't use them for anything else (categories, status, buttons), so they always mean whose goal it is. Everything else is a warm neutral.
- **No emoji in the UI.** The visual theme is a plant growing (progress grows from seed to bloom).
- **New tokens** get an entry in `PaletteGallery`, checked in light and dark mode. The package has no unit tests; the gallery is the check.

Still to come, same rules once they exist: `Typography` on Dynamic Type (no `.font(.system(size:))`); `Spacing`, `Radius`, `Stroke` and elevation tokens (no numeric literals for padding, corner radius or shadows); and shared components (cards, progress, chips, button styles), which move into the package when they're generic and used 3+ times (see Views). A one-off, very specific view (e.g. a celebration animation) can build its own pieces but still uses tokens, with a short comment saying why.

## Comments

Explain non-obvious decisions in a comment next to the code they affect: why something is done this way, what was ruled out, or what to revisit. We don't keep a separate decision log, so the comment is the record. Don't comment what the code already says.

## Workflow

- One ticket per branch, named `<issue number>-short-name` (e.g. `9-claude-md-mvvm`).
- Commit messages and PR titles use conventional commit types: `feat:`, `fix:`, `docs:`, `test:`, `ci:`, `refactor:`, `perf:`, `chore:`, `revert:`. CI checks PR titles.
- PRs follow `.github/pull_request_template.md` and say `Closes #<issue>`.
- Don't add yourself (Claude or any AI tool) as a contributor: no `Co-Authored-By` trailers in commits and no "Generated with" lines in PR descriptions. Commits are authored by the person who opened the branch.
- Before pushing, run `make` (lint, GoalKit tests, DesignSystem build). Run `make check-app` too when you change the app or its tests.
- After a large change (a new screen, a refactor across files, a GoalKit model change), run `make` before moving on, and fix what it reports. No need to run it after every small edit.

## Don't

- Commit secrets, API keys or tokens. Config with secrets stays out of git.
- Add a dependency (Swift package or otherwise) without agreeing on it first.
- Hand-edit `project.pbxproj` when Xcode can make the change (adding targets, packages, capabilities). Files under the synchronized folders (`Tandem/`, `MessagesExtension/`, `TandemTests/`) are picked up automatically, so adding files never needs a project edit.
- Put business logic in views or view models when it could live in GoalKit.
- Use `.current` calendars or time zones, or `Date()`, inside GoalKit logic; pass them in.

## Commands

```bash
make                # SwiftLint (strict) + GoalKit tests + DesignSystem build
make check-app      # also builds the app and runs TandemTests on a simulator
make lint           # or run one step: lint, test, build-design-system, test-app
```
