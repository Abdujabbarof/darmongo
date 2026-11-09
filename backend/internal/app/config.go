package app

import "os"

// Config — muhit o'zgaruvchilaridan olinadigan sozlamalar.
type Config struct {
	Port        string
	DatabaseURL string
	JWTSecret   string
	Env         string
	Seed        bool
}

func getenv(key, def string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return def
}

// LoadConfig sozlamalarni o'qiydi.
func LoadConfig() Config {
	return Config{
		Port:        getenv("PORT", "8080"),
		DatabaseURL: getenv("DATABASE_URL", "postgres://darmongo:darmongo@localhost:5432/darmongo?sslmode=disable"),
		JWTSecret:   getenv("JWT_SECRET", "demo-secret-change-before-server"),
		Env:         getenv("APP_ENV", "demo"),
		Seed:        getenv("SEED", "true") == "true",
	}
}
