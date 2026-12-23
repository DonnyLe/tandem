package config

import (
	"log/slog"
	"testing"
)

func env(vars map[string]string) func(string) string {
	return func(key string) string { return vars[key] }
}

func TestLoad(t *testing.T) {
	tests := []struct {
		name    string
		vars    map[string]string
		want    Config
		wantErr bool
	}{
		{
			name: "defaults when nothing is set",
			vars: map[string]string{},
			want: Config{Port: 8080, LogLevel: slog.LevelInfo},
		},
		{
			name: "reads port and log level",
			vars: map[string]string{"PORT": "3000", "LOG_LEVEL": "debug"},
			want: Config{Port: 3000, LogLevel: slog.LevelDebug},
		},
		{name: "rejects a port that isn't a number", vars: map[string]string{"PORT": "abc"}, wantErr: true},
		{name: "rejects a port out of range", vars: map[string]string{"PORT": "70000"}, wantErr: true},
		{name: "rejects an unknown log level", vars: map[string]string{"LOG_LEVEL": "loud"}, wantErr: true},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got, err := Load(env(tt.vars))
			if tt.wantErr {
				if err == nil {
					t.Fatalf("Load() = %+v, want an error", got)
				}
				return
			}
			if err != nil {
				t.Fatalf("Load() error = %v", err)
			}
			if got != tt.want {
				t.Errorf("Load() = %+v, want %+v", got, tt.want)
			}
		})
	}
}
