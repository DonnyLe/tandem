# Repo checks. `make` runs lint + GoalKit tests + a DesignSystem build; `make check-app` also builds the app and runs TandemTests.
# `make backend` checks the Go backend. It's separate so `make` doesn't need Go installed.
# Add -k (e.g. `make -k check`) to keep going after a failure and see every problem at once.
.PHONY: check check-app lint test build-design-system test-app backend backend-lint backend-test backend-run
.DEFAULT_GOAL := check

# Override with DESTINATION='platform=iOS Simulator,name=iPhone 17'. Defaults to the first
# available iPhone simulator, since installed devices differ between Macs.
DESTINATION ?= platform=iOS Simulator,name=$(shell xcrun simctl list devices available | grep -m1 -oE 'iPhone [^()]+' | sed 's/ *$$//')

check: lint test build-design-system

check-app: check test-app

lint:
	@command -v swiftlint >/dev/null || { echo "SwiftLint isn't installed. Install it with: brew install swiftlint" >&2; exit 1; }
	swiftlint lint --strict --quiet

test:
	cd Packages/GoalKit && swift test --quiet

# DesignSystem has no tests (see its Package.swift), so building it is the check.
build-design-system:
	cd Packages/DesignSystem && swift build --quiet

test-app:
	xcodebuild test -quiet \
	  -project Tandem.xcodeproj -scheme Tandem \
	  -destination '$(DESTINATION)' \
	  -derivedDataPath build \
	  CODE_SIGNING_ALLOWED=NO

backend: backend-lint backend-test

backend-lint:
	@command -v go >/dev/null || { echo "Go isn't installed. Install it with: brew install go" >&2; exit 1; }
	@cd backend && test -z "$$(gofmt -l .)" || { echo "Run gofmt -w on:" >&2; gofmt -l . >&2; exit 1; }
	cd backend && go vet ./...
	cd backend && go mod tidy -diff

backend-test:
	cd backend && go test ./...

# Loads backend/.env if it exists (copy it from .env.example).
backend-run:
	cd backend && set -a && { [ ! -f .env ] || . ./.env; } && set +a && go run ./cmd/api
