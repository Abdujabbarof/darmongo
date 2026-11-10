package app

// Mijoz kabineti — S21c, S22–S27c (BE-01…BE-07, BE-11).

import (
	"context"
	"errors"
	"fmt"
	"net/http"
	"time"

	"github.com/jackc/pgx/v5"
)

type meDTO struct {
	ID              int64          `json:"id"`
	Phone           string         `json:"phone"`
	Name            string         `json:"name"`
	Lang            string         `json:"lang"`
	TermsAcceptedAt *time.Time     `json:"terms_accepted_at"`
	Settings        map[string]any `json:"settings"`
	Counts          map[string]any `json:"counts"`
	ProfileComplete bool           `json:"profile_complete"`
}

// loadMe — profil, sozlamalar va kabinet menyusidagi sonlar (S22).
func (a *App) loadMe(ctx context.Context, id int64) (*meDTO, error) {
	m := &meDTO{ID: id}
	var mkt, sms, push bool
	err := a.db.QueryRow(ctx, `SELECT phone, name, lang, terms_accepted_at, marketing_opt_in, notify_sms, notify_push FROM customers WHERE id = $1`, id).
		Scan(&m.Phone, &m.Name, &m.Lang, &m.TermsAcceptedAt, &mkt, &sms, &push)
	if err != nil {
		return nil, err
	}
	m.Settings = map[string]any{"marketing_opt_in": mkt, "notify_sms": sms, "notify_push": push}
	var active, favs, rx, unread int64
	if err := a.db.QueryRow(ctx, `SELECT
			(SELECT COUNT(*) FROM orders WHERE customer_id = $1 AND status IN ('awaiting_payment', 'confirmed', 'picking', 'ready', 'in_transit', 'failed')),
			(SELECT COUNT(*) FROM favorites WHERE customer_id = $1),
			(SELECT COUNT(*) FROM prescriptions WHERE customer_id = $1 AND status = 'active' AND valid_until >= CURRENT_DATE),
			(SELECT COUNT(*) FROM notifications WHERE customer_id = $1 AND read_at IS NULL)`, id).Scan(&active, &favs, &rx, &unread); err != nil {
		return nil, err
	}
	m.Counts = map[string]any{"active_orders": active, "favorites": favs, "active_prescriptions": rx, "unread_notifications": unread}
	m.ProfileComplete = m.Name != ""
	return m, nil
}

func (a *App) handleMeFull(w http.ResponseWriter, r *http.Request) {
	m, err := a.loadMe(r.Context(), claimsFrom(r).Sub)
	if err != nil {
		notFoundOr500(w, err, "Mijoz topilmadi")
		return
	}
	writeJSON(w, http.StatusOK, m)
}

// handleUpdateMe — PATCH /me: ism va til (S21c, S22). Telefon raqami o'zgarmaydi (yordam xizmati orqali).
func (a *App) handleUpdateMe(w http.ResponseWriter, r *http.Request) {
	var in struct {
		Name *string `json:"name"`
		Lang *string `json:"lang"`
	}
	if !decodeJSON(w, r, &in) {
		return
	}
	ctx := r.Context()
	c := claimsFrom(r)
	if in.Name != nil {
		name := trimmed(*in.Name)
		if name == "" || len([]rune(name)) > 60 {
			writeError(w, http.StatusUnprocessableEntity, "validation_error", "Ism 1–60 belgi bo'lishi kerak", nil)
			return
		}
		if _, err := a.db.Exec(ctx, `UPDATE customers SET name = $2 WHERE id = $1`, c.Sub, name); err != nil {
			serverError(w, err)
			return
		}
	}
	if in.Lang != nil {
		if *in.Lang != "uz" && *in.Lang != "ru" {
			writeError(w, http.StatusUnprocessableEntity, "validation_error", "lang: uz yoki ru", nil)
			return
		}
		if _, err := a.db.Exec(ctx, `UPDATE customers SET lang = $2 WHERE id = $1`, c.Sub, *in.Lang); err != nil {
			serverError(w, err)
			return
		}
	}
	a.handleMeFull(w, r)
}

// handleUpdateSettings — PATCH /me/settings: SMS, push va reklama roziligi (S27c).
func (a *App) handleUpdateSettings(w http.ResponseWriter, r *http.Request) {
	var in struct {
		NotifySMS       *bool `json:"notify_sms"`
		NotifyPush      *bool `json:"notify_push"`
		MarketingOptIn  *bool `json:"marketing_opt_in"`
	}
	if !decodeJSON(w, r, &in) {
		return
	}
	ctx := r.Context()
	c := claimsFrom(r)
	if _, err := a.db.Exec(ctx, `UPDATE customers SET
			notify_sms = COALESCE($2, notify_sms), notify_push = COALESCE($3, notify_push), marketing_opt_in = COALESCE($4, marketing_opt_in)
		WHERE id = $1`, c.Sub, in.NotifySMS, in.NotifyPush, in.MarketingOptIn); err != nil {
		serverError(w, err)
		return
	}
	a.audit(ctx, actorOf(c), "settings", "customer", c.Sub, "bildirishnoma va rozilik sozlamalari")
	a.handleMeFull(w, r)
}

// ------------------------------------------------------------------ manzillar (S22b, S22c, S17)

type addressDTO struct {
	ID        int64     `json:"id"`
	Label     string    `json:"label"`
	Address   string    `json:"address"`
	Lat       float64   `json:"lat"`
	Lng       float64   `json:"lng"`
	Apartment string    `json:"apartment"`
	Entrance  string    `json:"entrance"`
	Floor     string    `json:"floor"`
	Intercom  string    `json:"intercom"`
	Comment   string    `json:"comment"`
	IsDefault bool      `json:"is_default"`
	InZone    bool      `json:"in_zone"`
	CreatedAt time.Time `json:"created_at"`
}

type addressInput struct {
	Label     *string  `json:"label"`
	Address   *string  `json:"address"`
	Lat       *float64 `json:"lat"`
	Lng       *float64 `json:"lng"`
	Apartment *string  `json:"apartment"`
	Entrance  *string  `json:"entrance"`
	Floor     *string  `json:"floor"`
	Intercom  *string  `json:"intercom"`
	Comment   *string  `json:"comment"`
	IsDefault *bool    `json:"is_default"`
}

const addressSelect = `SELECT id, label, address, lat, lng, apartment, entrance, floor, intercom, comment, is_default, created_at FROM customer_addresses `

func (a *App) scanAddress(row pgx.Row) (addressDTO, error) {
	var x addressDTO
	err := row.Scan(&x.ID, &x.Label, &x.Address, &x.Lat, &x.Lng, &x.Apartment, &x.Entrance, &x.Floor, &x.Intercom, &x.Comment, &x.IsDefault, &x.CreatedAt)
	if err == nil {
		x.InZone = a.inZone(point{Lat: x.Lat, Lng: x.Lng})
	}
	return x, err
}

func (a *App) handleAddresses(w http.ResponseWriter, r *http.Request) {
	rows, err := a.db.Query(r.Context(), addressSelect+`WHERE customer_id = $1 ORDER BY is_default DESC, id`, claimsFrom(r).Sub)
	if err != nil {
		serverError(w, err)
		return
	}
	defer rows.Close()
	items := []addressDTO{}
	for rows.Next() {
		x, err := a.scanAddress(rows)
		if err != nil {
			serverError(w, err)
			return
		}
		items = append(items, x)
	}
	writeJSON(w, http.StatusOK, map[string]any{"items": items})
}

func labelOK(l string) bool { return l == "home" || l == "work" || l == "other" }

func (a *App) handleCreateAddress(w http.ResponseWriter, r *http.Request) {
	var in addressInput
	if !decodeJSON(w, r, &in) {
		return
	}
	if in.Address == nil || trimmed(*in.Address) == "" || in.Lat == nil || in.Lng == nil {
		writeError(w, http.StatusUnprocessableEntity, "validation_error", "address, lat va lng majburiy", nil)
		return
	}
	label := "home"
	if in.Label != nil {
		label = trimmed(*in.Label)
	}
	if !labelOK(label) {
		writeError(w, http.StatusUnprocessableEntity, "validation_error", "label: home, work yoki other", nil)
		return
	}
	ctx := r.Context()
	c := claimsFrom(r)
	tx, err := a.db.Begin(ctx)
	if err != nil {
		serverError(w, err)
		return
	}
	defer tx.Rollback(ctx)
	// BE-34: bir mijozning parallel so'rovlari navbat bilan (asosiy manzil yagona indeksi 500 bermasin)
	if _, err := tx.Exec(ctx, `SELECT 1 FROM customers WHERE id = $1 FOR UPDATE`, c.Sub); err != nil {
		serverError(w, err)
		return
	}
	var cnt int64
	if err := tx.QueryRow(ctx, `SELECT COUNT(*) FROM customer_addresses WHERE customer_id = $1`, c.Sub).Scan(&cnt); err != nil {
		serverError(w, err)
		return
	}
	if cnt >= 10 {
		writeError(w, http.StatusConflict, "limit_reached", "Ko'pi bilan 10 ta manzil saqlash mumkin", nil)
		return
	}
	isDefault := cnt == 0 || boolv(in.IsDefault)
	if isDefault {
		if _, err := tx.Exec(ctx, `UPDATE customer_addresses SET is_default = FALSE WHERE customer_id = $1`, c.Sub); err != nil {
			serverError(w, err)
			return
		}
	}
	x, err := a.scanAddress(tx.QueryRow(ctx, `INSERT INTO customer_addresses(customer_id, label, address, lat, lng, apartment, entrance, floor, intercom, comment, is_default)
		VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11)
		RETURNING id, label, address, lat, lng, apartment, entrance, floor, intercom, comment, is_default, created_at`,
		c.Sub, label, trimmed(*in.Address), *in.Lat, *in.Lng, strv(in.Apartment), strv(in.Entrance), strv(in.Floor), strv(in.Intercom), strv(in.Comment), isDefault))
	if err != nil {
		serverError(w, err)
		return
	}
	if err := tx.Commit(ctx); err != nil {
		serverError(w, err)
		return
	}
	writeJSON(w, http.StatusCreated, x)
}

func (a *App) handleUpdateAddress(w http.ResponseWriter, r *http.Request) {
	id, err := pathID(r, "id")
	if err != nil {
		writeAPIError(w, err)
		return
	}
	var in addressInput
	if !decodeJSON(w, r, &in) {
		return
	}
	if in.Label != nil && !labelOK(trimmed(*in.Label)) {
		writeError(w, http.StatusUnprocessableEntity, "validation_error", "label: home, work yoki other", nil)
		return
	}
	ctx := r.Context()
	c := claimsFrom(r)
	tx, err := a.db.Begin(ctx)
	if err != nil {
		serverError(w, err)
		return
	}
	defer tx.Rollback(ctx)
	// BE-34: bir mijozning parallel so'rovlari navbat bilan (asosiy manzil yagona indeksi 500 bermasin)
	if _, err := tx.Exec(ctx, `SELECT 1 FROM customers WHERE id = $1 FOR UPDATE`, c.Sub); err != nil {
		serverError(w, err)
		return
	}
	if boolv(in.IsDefault) {
		if _, err := tx.Exec(ctx, `UPDATE customer_addresses SET is_default = FALSE WHERE customer_id = $1 AND id <> $2`, c.Sub, id); err != nil {
			serverError(w, err)
			return
		}
	}
	x, err := a.scanAddress(tx.QueryRow(ctx, `UPDATE customer_addresses SET
			label = COALESCE($3, label), address = COALESCE($4, address), lat = COALESCE($5, lat), lng = COALESCE($6, lng),
			apartment = COALESCE($7, apartment), entrance = COALESCE($8, entrance), floor = COALESCE($9, floor),
			intercom = COALESCE($10, intercom), comment = COALESCE($11, comment), is_default = COALESCE($12, is_default)
		WHERE id = $1 AND customer_id = $2
		RETURNING id, label, address, lat, lng, apartment, entrance, floor, intercom, comment, is_default, created_at`,
		id, c.Sub, in.Label, in.Address, in.Lat, in.Lng, in.Apartment, in.Entrance, in.Floor, in.Intercom, in.Comment, in.IsDefault))
	if err != nil {
		notFoundOr500(w, err, "Manzil topilmadi")
		return
	}
	if err := tx.Commit(ctx); err != nil {
		serverError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, x)
}

func (a *App) handleDeleteAddress(w http.ResponseWriter, r *http.Request) {
	id, err := pathID(r, "id")
	if err != nil {
		writeAPIError(w, err)
		return
	}
	ctx := r.Context()
	c := claimsFrom(r)
	var wasDefault bool
	if err := a.db.QueryRow(ctx, `DELETE FROM customer_addresses WHERE id = $1 AND customer_id = $2 RETURNING is_default`, id, c.Sub).Scan(&wasDefault); err != nil {
		notFoundOr500(w, err, "Manzil topilmadi")
		return
	}
	if wasDefault { // asosiy manzil o'chirilsa — eng eskisi asosiy bo'ladi
		_, _ = a.db.Exec(ctx, `UPDATE customer_addresses SET is_default = TRUE WHERE id = (
			SELECT id FROM customer_addresses WHERE customer_id = $1 ORDER BY id LIMIT 1)`, c.Sub)
	}
	writeJSON(w, http.StatusOK, map[string]any{"deleted": true})
}

// applySavedAddress — address_id berilsa, saqlangan manzil ma'lumotlari savatga qo'yiladi (S17).
func (a *App) applySavedAddress(ctx context.Context, customerID int64, req *checkoutReq) error {
	if req.AddressID <= 0 {
		return nil
	}
	if customerID == 0 {
		return newErr(http.StatusUnauthorized, "unauthorized", "Saqlangan manzil uchun tizimga kiring", nil)
	}
	x, err := a.scanAddress(a.db.QueryRow(ctx, addressSelect+`WHERE id = $1 AND customer_id = $2`, req.AddressID, customerID))
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return newErr(http.StatusNotFound, "not_found", "Manzil topilmadi", nil)
		}
		return err
	}
	lat, lng := x.Lat, x.Lng
	req.Lat, req.Lng = &lat, &lng
	if trimmed(req.Address) == "" {
		req.Address = x.Address
	}
	if req.Apartment == "" {
		req.Apartment = x.Apartment
	}
	if req.Entrance == "" {
		req.Entrance = x.Entrance
	}
	if req.Floor == "" {
		req.Floor = x.Floor
	}
	if req.Intercom == "" {
		req.Intercom = x.Intercom
	}
	if req.CourierComment == "" {
		req.CourierComment = x.Comment
	}
	return nil
}

// ------------------------------------------------------------------ sevimlilar (S25)

func (a *App) handleFavorites(w http.ResponseWriter, r *http.Request) {
	ctx := r.Context()
	c := claimsFrom(r)
	items, err := a.queryProducts(ctx, productSelect+` JOIN favorites f ON f.product_id = p.id WHERE f.customer_id = $1 ORDER BY f.created_at DESC`, c.Sub)
	if err != nil {
		serverError(w, err)
		return
	}
	if err := a.decorateProducts(ctx, items, queryInt64(r, "branch_id"), c.Sub); err != nil {
		serverError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"items": items, "count": len(items)})
}

func (a *App) handleAddFavorite(w http.ResponseWriter, r *http.Request) {
	id, err := pathID(r, "product_id")
	if err != nil {
		writeAPIError(w, err)
		return
	}
	if _, err := a.db.Exec(r.Context(), `INSERT INTO favorites(customer_id, product_id) VALUES ($1, $2) ON CONFLICT DO NOTHING`, claimsFrom(r).Sub, id); err != nil {
		if isFKViolation(err) {
			writeError(w, http.StatusNotFound, "not_found", "Mahsulot topilmadi", nil)
			return
		}
		serverError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"product_id": id, "is_favorite": true})
}

func (a *App) handleRemoveFavorite(w http.ResponseWriter, r *http.Request) {
	id, err := pathID(r, "product_id")
	if err != nil {
		writeAPIError(w, err)
		return
	}
	if _, err := a.db.Exec(r.Context(), `DELETE FROM favorites WHERE customer_id = $1 AND product_id = $2`, claimsFrom(r).Sub, id); err != nil {
		serverError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"product_id": id, "is_favorite": false})
}

// ------------------------------------------------------------------ elektron retseptlar (S26) — DMED integratsiyasigacha demo

func (a *App) ensureDemoPrescriptions(ctx context.Context, customerID int64) error {
	if !a.settingBool(ctx, "demo_prescriptions_enabled", true) {
		return nil
	}
	tx, err := a.db.Begin(ctx)
	if err != nil {
		return err
	}
	defer tx.Rollback(ctx)
	// BE-33: mijoz qatori qulflanadi — birinchi parallel so'rovlar demo retseptlarni ikki marta yaratmaydi
	if _, err := tx.Exec(ctx, `SELECT 1 FROM customers WHERE id = $1 FOR UPDATE`, customerID); err != nil {
		return err
	}
	var n int64
	if err := tx.QueryRow(ctx, `SELECT COUNT(*) FROM prescriptions WHERE customer_id = $1`, customerID).Scan(&n); err != nil || n > 0 {
		return err
	}
	demo := []struct {
		number, doctor, clinic, status, inn, title string
		issuedAgo, validDays                       int
	}{
		{fmt.Sprintf("26%02d-%04d-%04d", customerID%90+10, customerID%9000+1000, 7781), "Karimova N.", "12-oilaviy poliklinika", "active", "amoxicillin", "Amoksitsillin 500 mg", 3, 30},
		{fmt.Sprintf("26%02d-%04d-%04d", customerID%90+10, customerID%9000+1000, 1145), "Aliyev B.", "Shahar klinik shifoxonasi", "used", "azithromycin", "Azitromitsin 500 mg", 28, 30},
	}
	for _, d := range demo {
		var pid int64
		if err := tx.QueryRow(ctx, `INSERT INTO prescriptions(customer_id, number, issued_at, valid_until, doctor, clinic, status)
			VALUES ($1, $2, CURRENT_DATE - $3::int, CURRENT_DATE - $3::int + $4::int, $5, $6, $7) RETURNING id`,
			customerID, d.number, d.issuedAgo, d.validDays, d.doctor, d.clinic, d.status).Scan(&pid); err != nil {
			return err
		}
		if _, err := tx.Exec(ctx, `INSERT INTO prescription_items(prescription_id, inn, title, packs) VALUES ($1, $2, $3, 1)`, pid, d.inn, d.title); err != nil {
			return err
		}
	}
	return tx.Commit(ctx)
}

func (a *App) handlePrescriptions(w http.ResponseWriter, r *http.Request) {
	ctx := r.Context()
	c := claimsFrom(r)
	if err := a.ensureDemoPrescriptions(ctx, c.Sub); err != nil {
		serverError(w, err)
		return
	}
	rows, err := a.db.Query(ctx, `SELECT pr.id, pr.number, pr.issued_at, pr.valid_until, pr.doctor, pr.clinic,
			CASE WHEN pr.status = 'active' AND pr.valid_until < CURRENT_DATE THEN 'expired' ELSE pr.status END, pr.source,
			pi.inn, pi.title, pi.packs
		FROM prescriptions pr JOIN prescription_items pi ON pi.prescription_id = pr.id
		WHERE pr.customer_id = $1 ORDER BY pr.issued_at DESC, pr.id, pi.id`, c.Sub)
	if err != nil {
		serverError(w, err)
		return
	}
	defer rows.Close()
	type item struct {
		INN      string       `json:"inn"`
		Title    string       `json:"title"`
		Packs    int          `json:"packs"`
		Products []productDTO `json:"products"`
	}
	type rxDTO struct {
		ID         int64     `json:"id"`
		Number     string    `json:"number"`
		IssuedAt   time.Time `json:"issued_at"`
		ValidUntil time.Time `json:"valid_until"`
		Doctor     string    `json:"doctor"`
		Clinic     string    `json:"clinic"`
		Status     string    `json:"status"`
		Source     string    `json:"source"`
		Items      []*item   `json:"items"`
	}
	list := []*rxDTO{}
	byID := map[int64]*rxDTO{}
	for rows.Next() {
		var x rxDTO
		var it item
		if err := rows.Scan(&x.ID, &x.Number, &x.IssuedAt, &x.ValidUntil, &x.Doctor, &x.Clinic, &x.Status, &x.Source, &it.INN, &it.Title, &it.Packs); err != nil {
			serverError(w, err)
			return
		}
		cur, ok := byID[x.ID]
		if !ok {
			cur = &x
			cur.Items = []*item{}
			byID[x.ID] = cur
			list = append(list, cur)
		}
		itCopy := it
		cur.Items = append(cur.Items, &itCopy)
	}
	rows.Close()
	for _, rx := range list { // retseptdagi modda bo'yicha sotuvdagi dorilar (arzonidan)
		for _, it := range rx.Items {
			prods, err := a.queryProducts(ctx, productSelect+` WHERE p.active AND p.inn = $1 ORDER BY p.pack_price LIMIT 5`, it.INN)
			if err != nil {
				serverError(w, err)
				return
			}
			it.Products = prods
		}
	}
	writeJSON(w, http.StatusOK, map[string]any{"items": list, "source": "demo", "note": "DMED integratsiyasigacha namunaviy retseptlar"})
}

// ------------------------------------------------------------------ elektron cheklar (S27)

func (a *App) handleReceipts(w http.ResponseWriter, r *http.Request) {
	limit, offset := clampLimit(r, 20, 100)
	rows, err := a.db.Query(r.Context(), `SELECT o.id, o.number, o.delivered_at, b.name, o.total, o.payment_method
		FROM orders o JOIN branches b ON b.id = o.branch_id
		WHERE o.customer_id = $1 AND o.status = 'delivered' ORDER BY o.delivered_at DESC LIMIT $2 OFFSET $3`, claimsFrom(r).Sub, limit, offset)
	if err != nil {
		serverError(w, err)
		return
	}
	defer rows.Close()
	type receipt struct {
		OrderID       int64      `json:"order_id"`
		OrderNumber   string     `json:"order_number"`
		Date          *time.Time `json:"date"`
		BranchName    string     `json:"branch_name"`
		Total         int64      `json:"total"`
		PaymentMethod string     `json:"payment_method"`
		FiscalURL     *string    `json:"fiscal_url"`
		Status        string     `json:"status"`
	}
	items := []receipt{}
	for rows.Next() {
		var x receipt
		if err := rows.Scan(&x.OrderID, &x.OrderNumber, &x.Date, &x.BranchName, &x.Total, &x.PaymentMethod); err != nil {
			serverError(w, err)
			return
		}
		x.Status = "pending_integration" // fiskal chek havolasi kassa dasturi integratsiyasidan keyin (D-47)
		items = append(items, x)
	}
	writeJSON(w, http.StatusOK, map[string]any{"items": items, "note": "Fiskal chek havolasi kassa dasturi ulangach qaytariladi"})
}

// ------------------------------------------------------------------ bildirishnomalar: o'qildi (S27b)

func (a *App) handleReadNotification(w http.ResponseWriter, r *http.Request) {
	id, err := pathID(r, "id")
	if err != nil {
		writeAPIError(w, err)
		return
	}
	tag, err := a.db.Exec(r.Context(), `UPDATE notifications SET read_at = COALESCE(read_at, now()) WHERE id = $1 AND customer_id = $2`, id, claimsFrom(r).Sub)
	if err != nil {
		serverError(w, err)
		return
	}
	if tag.RowsAffected() == 0 {
		writeError(w, http.StatusNotFound, "not_found", "Bildirishnoma topilmadi", nil)
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"id": id, "read": true})
}

func (a *App) handleReadAllNotifications(w http.ResponseWriter, r *http.Request) {
	tag, err := a.db.Exec(r.Context(), `UPDATE notifications SET read_at = now() WHERE customer_id = $1 AND read_at IS NULL`, claimsFrom(r).Sub)
	if err != nil {
		serverError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"marked": tag.RowsAffected()})
}
