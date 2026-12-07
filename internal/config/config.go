package config

import "os"

type Config struct {
	HTTPAddr string
}

func Load() Config {
	return Config{HTTPAddr: getenv("HTTP_ADDR", ":8080")}
}

func getenv(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}

	return fallback
}
