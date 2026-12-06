#!/bin/bash
# Claude Code hooks, wired up in .claude/settings.json.
#   post-edit  After Claude edits a file: lint it if it's Swift, and remember that Swift changed.
#   stop       Before Claude finishes a turn: if Swift changed, run scripts/check.sh and send
#              failures back to Claude so it fixes them.
# Exit code 2 sends stderr back to Claude. Hook input arrives as JSON on stdin.
set -uo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
input="$(cat)"
field() { printf '%s' "$input" | plutil -extract "$1" raw -o - - 2>/dev/null; }

session="$(field session_id)"
marker="${TMPDIR:-/tmp}/tandem-claude-swift-changed-${session:-default}"

case "${1:-}" in
  post-edit)
    file="$(field tool_input.file_path)"
    [[ "$file" == *.swift ]] || exit 0
    touch "$marker"
    command -v swiftlint >/dev/null 2>&1 || exit 0  # the stop hook reports a missing SwiftLint
    if ! output="$(cd "$root" && swiftlint lint --strict --quiet "$file" 2>&1)"; then
      echo "SwiftLint found problems in $file:" >&2
      echo "$output" >&2
      exit 2
    fi
    ;;
  stop)
    [[ -f "$marker" ]] || exit 0
    if output="$("$root/scripts/check.sh" 2>&1)"; then
      rm -f "$marker"
      if ! command -v swiftlint >/dev/null 2>&1; then
        echo '{"systemMessage": "Tests passed, but SwiftLint is not installed so lint was skipped. Install it with: brew install swiftlint"}'
      fi
      exit 0
    fi
    if [[ "$(field stop_hook_active)" == "true" ]]; then
      # Claude already tried to fix a failure this turn. Tell the user instead of looping.
      echo '{"systemMessage": "scripts/check.sh is still failing. Run it to see the errors."}'
      exit 0
    fi
    echo "scripts/check.sh failed. Fix these before finishing:" >&2
    echo "$output" | tail -40 >&2
    exit 2
    ;;
esac
exit 0
