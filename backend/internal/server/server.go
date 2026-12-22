package server

import (
	"encoding/json"
	"log/slog"
	"net/http"
)

func New(logger *slog.Logger) http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("GET /healthz", healthz(logger))
	return mux
}

// No database call here, so a slow database can't get the server restarted in a loop.
func healthz(logger *slog.Logger) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		if err := json.NewEncoder(w).Encode(map[string]string{"status": "ok"}); err != nil {
			logger.ErrorContext(r.Context(), "write healthz response", "error", err)
		}
	}
}
