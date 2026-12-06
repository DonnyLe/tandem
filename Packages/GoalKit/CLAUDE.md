# GoalKit

Shared logic for the app and the iMessage extension. See the root `CLAUDE.md` for the overall rules.

- No UI: don't import SwiftUI, UIKit or Messages. GoalKit must build on macOS, because `swift test` runs it there without a simulator.
- Models are value types: `struct`/`enum`, `Codable`, `Sendable`, `Equatable`.
- Business rules are plain functions or methods on models, not on view models.
- Access to stored data goes through protocols (e.g. `GoalStore`) so the app and tests can swap implementations.
- Never read `Calendar.current`, `TimeZone.current` or `Date()` inside logic. Take them as parameters so tests can pin them.
- Every new rule or model behavior ships with a test in `Tests/GoalKitTests`. Run `swift test` here.
- `public` only for what the app or extension actually uses.
