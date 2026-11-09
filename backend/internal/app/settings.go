package app

import (
	"context"
	"fmt"
	"net/http"
	"strconv"
	"strings"
)

func (a *App) setting(ctx context.Context, key, def string) string {
	var v string
	if err := a.db.QueryRow(ctx, `SELECT value FROM settings WHERE key = $1`, key).Scan(&v); err != nil {
		return def
	}
	return v
}

func (a *App) settingInt(ctx context.Context, key string, def int64) int64 {
	v, err := strconv.ParseInt(strings.TrimSpace(a.setting(ctx, key, "")), 10, 64)
	if err != nil {
		return def
	}
	return v
}

func (a *App) settingFloat(ctx context.Context, key string, def float64) float64 {
	v, err := strconv.ParseFloat(strings.TrimSpace(a.setting(ctx, key, "")), 64)
	if err != nil {
		return def
	}
	return v
}

func (a *App) settingBool(ctx context.Context, key string, def bool) bool {
	v := strings.ToLower(strings.TrimSpace(a.setting(ctx, key, "")))
	if v == "" {
		return def
	}
	return v == "true" || v == "1"
}

func (a *App) handleGetSettings(w http.ResponseWriter, r *http.Request) {
	rows, err := a.db.Query(r.Context(), `SELECT key, value FROM settings ORDER BY key`)
	if err != nil {
		serverError(w, err)
		return
	}
	defer rows.Close()
	out := map[string]string{}
	for rows.Next() {
		var k, v string
		if err := rows.Scan(&k, &v); err != nil {
			serverError(w, err)
			return
		}
		if strings.HasPrefix(k, "data_") { // ichki belgilar (ma'lumot versiyasi) ko'rsatilmaydi
			continue
		}
		out[k] = v
	}
	if err := rows.Err(); err != nil {
		serverError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, out)
}

func (a *App) handlePutSettings(w http.ResponseWriter, r *http.Request) {
	var req map[string]any
	if !decodeJSON(w, r, &req) {
		return
	}
	vals := map[string]string{}
	for k, v := range req {
		_, known := defaultSettings[k]
		_, knownNew := newSettings[k]
		if !known && !knownNew {
			writeError(w, http.StatusUnprocessableEntity, "validation_error", "Noma'lum sozlama: "+k, nil)
			return
		}
		vals[k] = strings.TrimSpace(fmt.Sprint(v))
	}
	ctx := r.Context()
	tx, err := a.db.Begin(ctx)
	if err != nil {
		serverError(w, err)
		return
	}
	defer tx.Rollback(ctx)
	for k, v := range vals {
		if _, err := tx.Exec(ctx, `INSERT INTO settings(key, value, updated_at) VALUES ($1, $2, now())
			ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value, updated_at = now()`, k, v); err != nil {
			serverError(w, err)
			return
		}
	}
	if err := tx.Commit(ctx); err != nil {
		serverError(w, err)
		return
	}
	a.audit(ctx, actorOf(claimsFrom(r)), "update", "settings", "", fmt.Sprint(vals))
	a.handleGetSettings(w, r)
}
