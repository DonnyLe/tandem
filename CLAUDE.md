# Tandem

A shared goal tracker for two partners: an iOS app plus an iMessage extension. The product spec is in `docs/SPEC.md`. iOS 17+, Swift 6, SwiftUI.

These are the rules for writing code in this repo. They will change as the project grows; update this file in the same PR when a rule changes.

## Overview

- **App (`Tandem/`):** the screens, built with MVVM (below). Its unit tests are in `TandemTests/`.
- **iMessage extension (`MessagesExtension/`):** compose and read cards in Messages. It reuses the app's shared code; keep extension-only code here.
- **GoalKit (`Packages/GoalKit`):** shared logic for the app and the extension: models, business rules, store protocols, message payloads. No UI. Tested with `swift test`, which is fast and needs no simulator.
- **DesignSystem (`Packages/DesignSystem`):** shared UI tokens for the app and the extension. For now colors (`Palette`), `Spacing` and `Radius`. No app-specific names or logic. Checked with its gallery preview, not tests.
- **Backend (`backend/`):** the Go HTTP API the app syncs with: accounts, pairing, shared data, push. Its own Go module; `go test ./...` from `backend/`. See `backend/README.md`.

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

## Go conventions (backend)

- Standard library first. A new module in `go.mod` counts as a dependency: agree on it first (#35).
- Functions that do I/O take `ctx context.Context` as their first parameter and pass it on.
- Wrap errors with context: `fmt.Errorf("load goals: %w", err)`. Log or return an error, not both.
- No package-level mutable state. Pass dependencies (logger, database, config) in through constructors, so tests can swap them.
- Config comes from environment variables through `internal/config`; nothing else reads `os.Getenv`.
- Code under `internal/` unless something outside the module needs it.
- Tests are table-driven and live next to the code (`foo_test.go`). Handlers are tested with `httptest`.
- `gofmt` formatting and golangci-lint's standard linters, enforced by `make backend-lint` (config in `backend/.golangci.yml`).

## Design system (#5)

> **Colors, spacing and corner radius so far.** Fonts and components aren't built yet: until they are, follow the view rules above and keep those values easy to swap later.

The Figma file's Foundations page is the source of truth. General UI uses `DesignSystem` instead of hard-coded values:

- **Colors:** use `Palette` (e.g. `Palette.cream`, `Palette.charcoal`, `Palette.rose`). No raw hex or system colors like `.blue` in views.
- **Naming:** colors are named for how they look, not what the app uses them for. The design system knows nothing about the app: the app decides that rose means "me" and sage means "partner". Names match the Figma Palette variables exactly.
- **Spacing and shape:** `Spacing` (`xxs` 2 to `xxl` 32, on a 4 pt grid) for padding and stack spacing, `Radius` (`sm` 8 to `xl` 24) for corners, and `Capsule()` for pills. No numeric literals for padding, spacing or corner radius.
- **Light mode only** for now. Dark mode ideas live in the Ideas section next to the Foundations page in Figma, not in code.
- **No emoji in the UI.**
- **New tokens** go in Figma and the package in the same PR, with an entry in `DesignSystemGallery`.

Still to come, same rules once they exist: Dynamic Type fonts (no `.font(.system(size:))`) and shared components, which move into the package when they're generic and used 3+ times (see Views).

## Comments

Explain non-obvious decisions in a comment next to the code they affect: why something is done this way, what was ruled out, or what to revisit. We don't keep a separate decision log, so the comment is the record. Don't comment what the code already says.

## Workflow

- One ticket per branch, named `<issue number>-short-name` (e.g. `9-claude-md-mvvm`).
- Commit messages and PR titles use conventional commit types: `feat:`, `fix:`, `docs:`, `test:`, `ci:`, `refactor:`, `perf:`, `chore:`, `revert:`. CI checks PR titles.
- PRs follow `.github/pull_request_template.md` and say `Closes #<issue>`.
- Don't add yourself (Claude or any AI tool) as a contributor: no `Co-Authored-By` trailers in commits and no "Generated with" lines in PR descriptions. Commits are authored by the person who opened the branch.
- Before pushing, run `make` (lint, GoalKit tests, DesignSystem build). Run `make check-app` too when you change the app or its tests, and `make backend` when you change `backend/`.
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
make backend        # Go backend: golangci-lint, go mod tidy check, go test
make backend-run    # run the API locally, loading backend/.env if it exists
```
