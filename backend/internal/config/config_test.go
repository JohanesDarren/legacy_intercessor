package config

import (
	"strings"
	"testing"
)

func TestBootstrapPasswordHasNoPublicDefault(t *testing.T) {
	t.Setenv("APP_ENV", "development")
	t.Setenv("DEFAULT_USER_PASSWORD", "")
	cfg, err := Load()
	if err != nil {
		t.Fatal(err)
	}
	if cfg.DefaultUserPassword != "" {
		t.Fatal("bootstrap password must be supplied by the operator")
	}
}

func TestProductionRejectsDemoAccountsAndPublicPassword(t *testing.T) {
	base := Config{
		Env: "production", DatabaseURL: "postgres://app:secret@localhost/app",
		JWTAccessSecret: strings.Repeat("a", 32), JWTRefreshSecret: strings.Repeat("b", 32),
		BcryptCost: 12, RateLimitPerMinute: 100,
	}
	withDemo := base
	withDemo.SeedDemoUsers = true
	if err := withDemo.validate(); err == nil || !strings.Contains(err.Error(), "SEED_DEMO_USERS") {
		t.Fatalf("expected production demo account rejection, got %v", err)
	}
	withOldPassword := base
	withOldPassword.DefaultUserPassword = "LegacyIntercessor#2026"
	if err := withOldPassword.validate(); err == nil || !strings.Contains(err.Error(), "public sample password") {
		t.Fatalf("expected public password rejection, got %v", err)
	}
}
