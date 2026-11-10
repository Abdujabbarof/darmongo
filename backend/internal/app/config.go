package app

import (
	"fmt"
	"os"
)

// Demo qiymatlari — faqat lokal ishlab chiqish uchun (APP_ENV=production da rad etiladi, BE-37).
const (
	demoJWTSecret     = "demo-secret-change-before-server"
	demoAdminPassword = "DarmonGo2026!"
	demoStaffPassword = "Filial2026!"
)

// Config — muhit o'zgaruvchilaridan olinadigan sozlamalar.
type Config struct {
	Port        string
	DatabaseURL string
	JWTSecret   string
	Env         string
	Seed        bool
	// BE-37: xodim parollari (admin, filial01). Bo'sh bo'lmasa — har ishga tushishda bazadagi parol shu qiymatga yangilanadi.
	AdminPassword string
	StaffPassword string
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
		Port:          getenv("PORT", "8080"),
		DatabaseURL:   getenv("DATABASE_URL", "postgres://darmongo:darmongo@localhost:5432/darmongo?sslmode=disable"),
		JWTSecret:     getenv("JWT_SECRET", demoJWTSecret),
		Env:           getenv("APP_ENV", "demo"),
		Seed:          getenv("SEED", "true") == "true",
		AdminPassword: os.Getenv("ADMIN_PASSWORD"),
		StaffPassword: os.Getenv("STAFF_PASSWORD"),
	}
}

// Validate — BE-37: serverda (APP_ENV=production) demo kalit va parollar bilan ishga tushirilmaydi.
func (c Config) Validate() error {
	if c.Env != "production" {
		return nil
	}
	if c.JWTSecret == demoJWTSecret || len(c.JWTSecret) < 32 {
		return fmt.Errorf("APP_ENV=production: JWT_SECRET kamida 32 belgili maxfiy qiymat bo'lishi kerak")
	}
	for name, pw := range map[string]string{"ADMIN_PASSWORD": c.AdminPassword, "STAFF_PASSWORD": c.StaffPassword} {
		if len(pw) < 12 || pw == demoAdminPassword || pw == demoStaffPassword {
			return fmt.Errorf("APP_ENV=production: %s kamida 12 belgili, demo paroldan farqli bo'lishi kerak", name)
		}
	}
	return nil
}

func (c Config) adminPassword() string {
	if c.AdminPassword != "" {
		return c.AdminPassword
	}
	return demoAdminPassword
}

func (c Config) staffPassword() string {
	if c.StaffPassword != "" {
		return c.StaffPassword
	}
	return demoStaffPassword
}
