package app

import (
	"context"
	_ "embed"
	"fmt"
	"log"
	"net/http"
	"strings"
)

//go:embed seeddata/figma_data.sql
var figmaDataSQL string

// newSettings — Figma dizayni bilan qo'shilgan sozlamalar (D-54, D-57, BE-20, BE-25, BE-26).
var newSettings = map[string]string{
	"cash_on_delivery_enabled":   "false", // D-54: kuryer buyurtmasi faqat onlayn to'lanadi
	"rx_delivery_enabled":        "false", // D-57: retseptli dori bor buyurtma — faqat olib ketish
	"handover_code_required":     "true",  // BE-26: topshirishda kod tekshiriladi
	"rx_verification_required":   "true",  // BE-20: retseptli buyurtma farmatsevt tekshiruvisiz topshirilmaydi
	"demo_prescriptions_enabled": "true",  // BE-04: DMED integratsiyasigacha demo retseptlar
}

// ensureSettings — mavjud bazaga yangi sozlamalarni qo'shadi (bor qiymatlar o'zgarmaydi).
func (a *App) ensureSettings(ctx context.Context) error {
	for _, m := range []map[string]string{defaultSettings, newSettings} {
		for k, v := range m {
			if _, err := a.db.Exec(ctx, `INSERT INTO settings(key, value) VALUES ($1, $2) ON CONFLICT (key) DO NOTHING`, k, v); err != nil {
				return err
			}
		}
	}
	return nil
}

// applyFigmaData — demo ma'lumotlarini bir marta yuklaydi (toifalar daraxti, brendlar, teglar, bannerlar, sahifalar).
func (a *App) applyFigmaData(ctx context.Context) error {
	var done bool
	if err := a.db.QueryRow(ctx, `SELECT EXISTS(SELECT 1 FROM settings WHERE key = 'data_figma_v1')`).Scan(&done); err != nil {
		return err
	}
	if done {
		return nil
	}
	var products int64
	if err := a.db.QueryRow(ctx, `SELECT COUNT(*) FROM products`).Scan(&products); err != nil {
		return err
	}
	if products == 0 {
		return nil // katalog hali yuklanmagan — keyingi ishga tushishda qo'llanadi
	}
	tx, err := a.db.Begin(ctx)
	if err != nil {
		return err
	}
	defer tx.Rollback(ctx)
	if _, err := tx.Exec(ctx, figmaDataSQL); err != nil {
		return fmt.Errorf("figma_data.sql: %w", err)
	}
	if _, err := tx.Exec(ctx, `INSERT INTO settings(key, value) VALUES ('data_figma_v1', 'applied')`); err != nil {
		return err
	}
	if err := tx.Commit(ctx); err != nil {
		return err
	}
	log.Printf("Figma demo ma'lumotlari yuklandi (toifalar daraxti, brendlar, teglar, bannerlar, sahifalar)")
	return nil
}

// optionalCustomer — token bo'lsa va u mijozniki bo'lsa ID qaytaradi; aks holda 0 (ochiq endpointlar uchun).
func (a *App) optionalCustomer(r *http.Request) int64 {
	h := r.Header.Get("Authorization")
	if !strings.HasPrefix(h, "Bearer ") {
		return 0
	}
	c, err := a.parseToken(strings.TrimPrefix(h, "Bearer "))
	if err != nil || c.Role != "customer" {
		return 0
	}
	return c.Sub
}

func clampLimit(r *http.Request, def, max int) (int, int) {
	limit := queryInt(r, "limit", def)
	if limit < 1 || limit > max {
		limit = def
	}
	offset := queryInt(r, "offset", 0)
	if offset < 0 {
		offset = 0
	}
	return limit, offset
}

func trimmed(s string) string { return strings.TrimSpace(s) }
