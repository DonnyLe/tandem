// Package server builds the HTTP handler: every route the API serves.
package server

import (
	"encoding/json"
	"log/slog"
	"net/http"
)

// New returns the API's routes. It uses the standard library's router, which
// matches methods and path patterns since Go 1.22; a third-party router (chi)
// waits until we need route groups and shared middleware (see #35).
func New(logger *slog.Logger) http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("GET /healthz", healthz(logger))
	return mux
}

// healthz tells the host and uptime checks that the process is up. It stays
// cheap on purpose: no database call, so a slow database can't get the
// server restarted in a loop.
func healthz(logger *slog.Logger) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		if err := json.NewEncoder(w).Encode(map[string]string{"status": "ok"}); err != nil {
			logger.ErrorContext(r.Context(), "write healthz response", "error", err)
		}
	}
}
