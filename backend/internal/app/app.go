package app

import (
	"context"
	"embed"
	"fmt"
	"io/fs"
	"log"
	"sort"
	"strings"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"
)

//go:embed migrations/*.sql
var migrationsFS embed.FS

// App — DarmonGo demo backend (Modular Monolith'ning soddalashtirilgan ko'rinishi).
type App struct {
	cfg  Config
	db   *pgxpool.Pool
	zone []point
}

// New bazaga ulanadi, migratsiyalarni qo'llaydi va kerak bo'lsa demo ma'lumotlarini yuklaydi.
func New(ctx context.Context, cfg Config) (*App, error) {
	var pool *pgxpool.Pool
	var err error
	for i := 1; i <= 30; i++ {
		pool, err = pgxpool.New(ctx, cfg.DatabaseURL)
		if err == nil {
			err = pool.Ping(ctx)
			if err == nil {
				break
			}
			pool.Close()
		}
		log.Printf("bazaga ulanish kutilmoqda (%d/30): %v", i, err)
		time.Sleep(2 * time.Second)
	}
	if err != nil {
		return nil, fmt.Errorf("bazaga ulanib bo'lmadi: %w", err)
	}
	if err = cfg.Validate(); err != nil {
		pool.Close()
		return nil, err
	}
	a := &App{cfg: cfg, db: pool}
	if a.zone, err = loadZone(); err != nil {
		return nil, err
	}
	if err = a.migrate(ctx); err != nil {
		return nil, err
	}
	if cfg.Seed {
		if err = a.seedIfEmpty(ctx); err != nil {
			return nil, fmt.Errorf("seed: %w", err)
		}
	}
	if err = a.syncStaffPasswords(ctx); err != nil {
		return nil, fmt.Errorf("xodim parollari: %w", err)
	}
	if err = a.ensureSettings(ctx); err != nil {
		return nil, fmt.Errorf("sozlamalar: %w", err)
	}
	if err = a.applyFigmaData(ctx); err != nil {
		return nil, fmt.Errorf("figma ma'lumotlari: %w", err)
	}
	return a, nil
}

// Close baza ulanishlarini yopadi.
func (a *App) Close() { a.db.Close() }

func (a *App) migrate(ctx context.Context) error {
	if _, err := a.db.Exec(ctx, `CREATE TABLE IF NOT EXISTS schema_migrations (name TEXT PRIMARY KEY, applied_at TIMESTAMPTZ NOT NULL DEFAULT now())`); err != nil {
		return err
	}
	entries, err := fs.ReadDir(migrationsFS, "migrations")
	if err != nil {
		return err
	}
	names := make([]string, 0, len(entries))
	for _, e := range entries {
		names = append(names, e.Name())
	}
	sort.Strings(names)
	for _, name := range names {
		var exists bool
		if err := a.db.QueryRow(ctx, `SELECT EXISTS(SELECT 1 FROM schema_migrations WHERE name = $1)`, name).Scan(&exists); err != nil {
			return err
		}
		if exists {
			continue
		}
		sqlBytes, err := migrationsFS.ReadFile("migrations/" + name)
		if err != nil {
			return err
		}
		tx, err := a.db.Begin(ctx)
		if err != nil {
			return err
		}
		if _, err := tx.Exec(ctx, string(sqlBytes)); err != nil {
			_ = tx.Rollback(ctx)
			return fmt.Errorf("migratsiya %s: %w", name, err)
		}
		if _, err := tx.Exec(ctx, `INSERT INTO schema_migrations(name) VALUES ($1)`, name); err != nil {
			_ = tx.Rollback(ctx)
			return err
		}
		if err := tx.Commit(ctx); err != nil {
			return err
		}
		log.Printf("migratsiya qo'llandi: %s", name)
	}
	return nil
}

// audit — muhim amallarni o'zgarmas jurnalga yozadi.
func (a *App) audit(ctx context.Context, actor, action, entity string, entityID any, details string) {
	a.auditMeta(ctx, actor, action, entity, entityID, details, nil)
}

// auditMeta — audit yozuvi va tuzilgan qo'shimcha ma'lumot (BE-35: masalan, old_price/new_price).
func (a *App) auditMeta(ctx context.Context, actor, action, entity string, entityID any, details string, meta map[string]any) {
	if meta == nil {
		meta = map[string]any{}
	}
	if _, err := a.db.Exec(ctx, `INSERT INTO audit_log(actor, action, entity, entity_id, details, meta) VALUES ($1, $2, $3, $4, $5, $6)`,
		actor, action, entity, fmt.Sprint(entityID), details, meta); err != nil {
		log.Printf("audit: %v", err)
	}
}

// changedFields — "col = $N" ko'rinishidagi SET bo'laklaridan faqat ustun nomlari (audit uchun o'qiladigan matn).
func changedFields(sets []string) string {
	out := make([]string, 0, len(sets))
	for _, s := range sets {
		col, _, _ := strings.Cut(s, " = ")
		if col != "updated_at" {
			out = append(out, col)
		}
	}
	return strings.Join(out, ", ")
}

func actorOf(c *Claims) string {
	if c == nil {
		return "system"
	}
	return fmt.Sprintf("%s:%d", c.Role, c.Sub)
}

// syncStaffPasswords — BE-37: ADMIN_PASSWORD / STAFF_PASSWORD berilgan bo'lsa, admin va filial01 paroli shu qiymatga
// yangilanadi (bazani o'chirmasdan parolni almashtirish uchun). Berilmagan bo'lsa — hech narsa qilinmaydi.
func (a *App) syncStaffPasswords(ctx context.Context) error {
	for user, pw := range map[string]string{"admin": a.cfg.AdminPassword, "filial01": a.cfg.StaffPassword} {
		if pw == "" {
			continue
		}
		var hash string
		err := a.db.QueryRow(ctx, `SELECT password_hash FROM staff_users WHERE username = $1`, user).Scan(&hash)
		if err != nil {
			continue // foydalanuvchi yo'q (seed o'chirilgan) — o'tkazib yuboriladi
		}
		if checkPassword(pw, hash) {
			continue
		}
		if _, err := a.db.Exec(ctx, `UPDATE staff_users SET password_hash = $2 WHERE username = $1`, user, hashPassword(pw)); err != nil {
			return err
		}
		log.Printf("xodim paroli yangilandi: %s", user)
	}
	return nil
}
