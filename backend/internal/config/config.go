package config

import (
	"errors"
	"os"
)

type Config struct {
	AppEnv        string
	HTTPPort      string
	DatabaseURL   string
	MigrationsURL string
}

func Load() (Config, error) {
	cfg := Config{
		AppEnv:        envOr("APP_ENV", "development"),
		HTTPPort:      envOr("HTTP_PORT", "8080"),
		DatabaseURL:   envOr("DATABASE_URL", ""),
		MigrationsURL: envOr("MIGRATIONS_URL", "file://migrations"),
	}
	if cfg.DatabaseURL == "" {
		return Config{}, errors.New("DATABASE_URL is required")
	}
	return cfg, nil
}

func envOr(name, fallback string) string {
	if value := os.Getenv(name); value != "" {
		return value
	}
	return fallback
}
