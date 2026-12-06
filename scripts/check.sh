#!/bin/bash
# Runs the repo's checks: SwiftLint (strict) and GoalKit tests.
#   scripts/check.sh          lint + GoalKit tests (fast; what the Claude Code Stop hook runs)
#   scripts/check.sh --app    also builds the app and runs TandemTests on a simulator
# Set DESTINATION to pick a simulator, e.g. DESTINATION='platform=iOS Simulator,name=iPhone 17'.
set -uo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
status=0

echo "==> SwiftLint"
if command -v swiftlint >/dev/null 2>&1; then
  (cd "$root" && swiftlint lint --strict --quiet) || status=1
else
  # Don't fail: CI still lints, and the hook shouldn't block on a missing tool.
  echo "SwiftLint isn't installed, so lint was skipped. Install it with: brew install swiftlint" >&2
fi

echo "==> GoalKit tests"
(cd "$root/Packages/GoalKit" && swift test --quiet) || status=1

if [[ "${1:-}" == "--app" ]]; then
  echo "==> TandemTests"
  destination="${DESTINATION:-}"
  if [[ -z "$destination" ]]; then
    # Use the first available iPhone simulator, since installed devices differ between Macs.
    device="$(xcrun simctl list devices available | grep -m1 -oE 'iPhone [^()]+' | sed 's/ *$//')"
    destination="platform=iOS Simulator,name=${device}"
  fi
  (cd "$root" && xcodebuild test -quiet \
    -project Tandem.xcodeproj -scheme Tandem \
    -destination "$destination" \
    -derivedDataPath build \
    CODE_SIGNING_ALLOWED=NO) || status=1
fi

exit $status
