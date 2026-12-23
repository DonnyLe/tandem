# Tandem backend

Tandem's HTTP API, written in Go. The iOS app talks to it for everything two partners share: accounts, pairing, sync, the feed, cheers and push.

## Run it

Needs Go 1.27 or newer (`go version`), and golangci-lint for `make backend` (`brew install golangci-lint`).

```bash
cd backend
cp .env.example .env          # once; edit as needed
set -a; source .env; set +a   # load the settings into your shell
go run ./cmd/api
```

Then check it's up:

```bash
curl localhost:8080/healthz   # {"status":"ok"}
```

Stop it with Ctrl-C; in-flight requests get a few seconds to finish.

## Test it

```bash
make backend   # from the repo root: golangci-lint, go mod tidy check, go test
```

CI runs the same checks, plus the race detector, on every PR that touches `backend/`.

## Settings

All settings come from environment variables. The server refuses to start if one is invalid.

| Variable | Default | What it does |
| --- | --- | --- |
| `PORT` | `8080` | Port the API listens on |
| `LOG_LEVEL` | `info` | `debug`, `info`, `warn` or `error` |

## Layout

| Path | What's in it |
| --- | --- |
| `cmd/api/` | Starts the server: reads config, sets up logging, shuts down cleanly |
| `internal/config/` | Reads and checks environment variables |
| `internal/server/` | The HTTP routes |

More packages (database, auth, pairing, sync) arrive with their tickets under epic #14 and the epics after it.
