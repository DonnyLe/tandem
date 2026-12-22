// Package config reads the server's settings from environment variables.
package config

import (
	"fmt"
	"log/slog"
	"strconv"
)

// Config holds everything the server needs to start.
type Config struct {
	// Port is the TCP port the HTTP server listens on.
	Port int
	// LogLevel is the minimum level that gets logged.
	LogLevel slog.Level
}

// Load reads the config through getenv (os.Getenv in production, a map in
// tests) and returns an error for any value it can't use, so the server
// fails at startup instead of on the first request.
func Load(getenv func(string) string) (Config, error) {
	cfg := Config{Port: 8080, LogLevel: slog.LevelInfo}

	if v := getenv("PORT"); v != "" {
		port, err := strconv.Atoi(v)
		if err != nil || port < 1 || port > 65535 {
			return Config{}, fmt.Errorf("PORT must be a number from 1 to 65535, got %q", v)
		}
		cfg.Port = port
	}

	if v := getenv("LOG_LEVEL"); v != "" {
		if err := cfg.LogLevel.UnmarshalText([]byte(v)); err != nil {
			return Config{}, fmt.Errorf("LOG_LEVEL must be debug, info, warn or error, got %q", v)
		}
	}

	return cfg, nil
}
