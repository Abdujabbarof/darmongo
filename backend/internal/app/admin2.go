package app

// Admin panel v2 — Figma A02–A12 ekranlariga mos (BE-20…BE-26).

import (
	"context"
	"errors"
	"fmt"
	"net/http"
	"strings"
	"time"

	"github.com/jackc/pgx/v5"
)

// ------------------------------------------------------------------ buyurtmalar ro'yxati (A09)

func (a *App) handleAdminOrderList(w http.ResponseWriter, r *http.Request) {
	c := claimsFrom(r)
	ctx := r.Context()
	branch, err := scopeBranch(c, queryInt64(r, "branch_id"))
	if err != nil {
		writeAPIError(w, err)
		return
	}
	qv := r.URL.Query()
	statuses := splitList(qv.Get("status"))
	if g, ok := orderGroups[trimmed(qv.Get("group"))]; ok {
		statuses = g
	}
	if statuses == nil {
		statuses = []string{}
	}
	ful := trimmed(qv.Get("fulfillment"))
	q := trimmed(qv.Get("q"))
	today := qv.Get("today") == "true"
	limit, offset := clampLimit(r, 50, 500)
	rows, err := a.db.Query(ctx, `SELECT o.id, o.number, o.status, o.fulfillment, o.payment_method, o.payment_status, o.total,
			o.created_at, o.auto_demo, o.eta_minutes, b.id, b.code, b.name, cu.name,
			'+998 ' || substr(cu.phone, 5, 2) || ' ***-' || substr(cu.phone, 10, 2) || '-' || substr(cu.phone, 12, 2),
			(SELECT COUNT(*) FROM order_items oi WHERE oi.order_id = o.id),
			EXISTS (SELECT 1 FROM order_items oi JOIN products p ON p.id = oi.product_id WHERE oi.order_id = o.id AND p.is_rx),
			o.erx_verified_at IS NOT NULL,
			GREATEST(0, EXTRACT(EPOCH FROM (now() - COALESCE(o.ready_at, o.created_at))) / 60)::int
		FROM orders o JOIN branches b ON b.id = o.branch_id JOIN customers cu ON cu.id = o.customer_id
		WHERE ($1::bigint = 0 OR o.branch_id = $1::bigint)
		  AND (cardinality($2::text[]) = 0 OR o.status = ANY($2::text[]))
		  AND ($3 = '' OR o.fulfillment = $3)
		  AND ($4 = '' OR o.number ILIKE '%' || $4 || '%' OR cu.phone LIKE '%' || $4)
		  AND (NOT $5 OR o.created_at::date = CURRENT_DATE)
		ORDER BY o.created_at DESC LIMIT $6 OFFSET $7`, branch, statuses, ful, q, today, limit, offset)
	if err != nil {
		serverError(w, err)
		return
	}
	defer rows.Close()
	type row struct {
		ID             int64     `json:"id"`
		Number         string    `json:"number"`
		Status         string    `json:"status"`
		Fulfillment    string    `json:"fulfillment"`
		PaymentMethod  string    `json:"payment_method"`
		PaymentStatus  string    `json:"payment_status"`
		Total          int64     `json:"total"`
		CreatedAt      time.Time `json:"created_at"`
		AutoDemo       bool      `json:"auto_demo"`
		EtaMinutes     int       `json:"eta_minutes"`
		BranchID       int64     `json:"branch_id"`
		BranchCode     string    `json:"branch_code"`
		BranchName     string    `json:"branch_name"`
		CustomerName   string    `json:"customer_name"`
		CustomerPhone  string    `json:"customer_phone_masked"`
		ItemsCount     int64     `json:"items_count"`
		HasRx          bool      `json:"has_rx"`
		ErxVerified    bool      `json:"erx_verified"`
		WaitingMinutes int       `json:"waiting_minutes"`
		Late           bool      `json:"late"`
	}
	items := []row{}
	for rows.Next() {
		var x row
		if err := rows.Scan(&x.ID, &x.Number, &x.Status, &x.Fulfillment, &x.PaymentMethod, &x.PaymentStatus, &x.Total, &x.CreatedAt,
			&x.AutoDemo, &x.EtaMinutes, &x.BranchID, &x.BranchCode, &x.BranchName, &x.CustomerName, &x.CustomerPhone,
			&x.ItemsCount, &x.HasRx, &x.ErxVerified, &x.WaitingMinutes); err != nil {
			serverError(w, err)
			return
		}
		active := x.Status != "delivered" && x.Status != "cancelled" && x.Status != "returned"
		x.Late = active && time.Since(x.CreatedAt) > time.Duration(x.EtaMinutes)*time.Minute
		if !active {
			x.WaitingMinutes = 0
		}
		items = append(items, x)
	}
	if err := rows.Err(); err != nil {
		serverError(w, err)
		return
	}
	counts := map[string]int64{}
	crows, err := a.db.Query(ctx, `SELECT status, COUNT(*) FROM orders WHERE ($1::bigint = 0 OR branch_id = $1::bigint)
		AND (NOT $2 OR created_at::date = CURRENT_DATE) GROUP BY status`, branch, today)
	if err != nil {
		serverError(w, err)
		return
	}
	for crows.Next() {
		var st string
		var n int64
		if err := crows.Scan(&st, &n); err != nil {
			crows.Close()
			serverError(w, err)
			return
		}
		counts[st] = n
	}
	crows.Close()
	writeJSON(w, http.StatusOK, map[string]any{"items": items, "count": len(items), "status_counts": counts, "limit": limit, "offset": offset})
}

// ------------------------------------------------------------------ holatni o'zgartirish: kod va e-retsept tekshiruvi (A09, A10)

func (a *App) handleAdminOrderStatusV2(w http.ResponseWriter, r *http.Request) {
	o, ok := a.staffOrder(w, r)
	if !ok {
		return
	}
	var in struct {
		Status string `json:"status"`
		Note   string `json:"note"`
		Code   string `json:"code"`
	}
	if !decodeJSON(w, r, &in) {
		return
	}
	ctx := r.Context()
	to := trimmed(in.Status)
	if to == "delivered" {
		var pickupCode, handoverCode string
		var erxVerified bool
		if err := a.db.QueryRow(ctx, `SELECT pickup_code, handover_code, erx_verified_at IS NOT NULL FROM orders WHERE id = $1`, o.ID).
			Scan(&pickupCode, &handoverCode, &erxVerified); err != nil {
			serverError(w, err)
			return
		}
		if o.HasRx && !erxVerified && a.settingBool(ctx, "rx_verification_required", true) { // BE-20
			writeError(w, http.StatusConflict, "erx_not_verified", "Retseptli dori: avval farmatsevt e-retseptni tekshirishi kerak", nil)
			return
		}
		expected := pickupCode
		if o.Fulfillment == "delivery" {
			expected = handoverCode
		}
		if expected != "" && a.settingBool(ctx, "handover_code_required", true) && trimmed(in.Code) != expected { // BE-26
			writeError(w, http.StatusConflict, "handover_code_invalid", "Kod noto'g'ri — mijozdan buyurtma kodini so'rang", nil)
			return
		}
	}
	note := trimmed(in.Note)
	if note == "" {
		note = "Xodim tomonidan o'zgartirildi"
	}
	if err := a.transition(ctx, o.ID, to, note, actorOf(claimsFrom(r))); err != nil {
		writeAPIError(w, err)
		return
	}
	a.writeStaffOrder(w, ctx, o.ID)
}

// handleVerifyErx — farmatsevt e-retseptni tekshirganini qayd etadi (A10, BE-20).
func (a *App) handleVerifyErx(w http.ResponseWriter, r *http.Request) {
	o, ok := a.staffOrder(w, r)
	if !ok {
		return
	}
	if !o.HasRx {
		writeError(w, http.StatusConflict, "validation_error", "Buyurtmada retseptli dori yo'q", nil)
		return
	}
	ctx := r.Context()
	actor := actorOf(claimsFrom(r))
	if _, err := a.db.Exec(ctx, `UPDATE orders SET erx_verified_by = $2, erx_verified_at = now(), updated_at = now() WHERE id = $1`, o.ID, actor); err != nil {
		serverError(w, err)
		return
	}
	a.audit(ctx, actor, "erx_verified", "order", o.ID, o.ErxID)
	a.writeStaffOrder(w, ctx, o.ID)
}

// writeStaffOrder — xodimga buyurtma; olish va topshirish kodlari ko'rsatilmaydi (xodim kodni mijozdan so'raydi).
func (a *App) writeStaffOrder(w http.ResponseWriter, ctx context.Context, id int64) {
	o, err := a.loadOrder(ctx, id)
	if err != nil {
		serverError(w, err)
		return
	}
	o.PickupCode, o.HandoverCode = "", ""
	if err := a.attachBatches(ctx, o); err != nil {
		serverError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, o)
}

// ------------------------------------------------------------------ mahsulotlar (A03, A04)

func (a *App) handleAdminProductList(w http.ResponseWriter, r *http.Request) {
	ctx := r.Context()
	onlyActive := false
	b, _, _ := productFilter(r, onlyActive)
	switch r.URL.Query().Get("active") {
	case "true":
		b.add("p.active")
	case "false":
		b.add("NOT p.active")
	}
	limit, offset := clampLimit(r, 50, 500)
	var total int64
	if err := a.db.QueryRow(ctx, `SELECT COUNT(*) FROM products p JOIN categories c ON c.id = p.category_id`+b.sql(), b.args...).Scan(&total); err != nil {
		serverError(w, err)
		return
	}
	args := append(append([]any{}, b.args...), limit, offset)
	items, err := a.queryProducts(ctx, productSelect+b.sql()+fmt.Sprintf(" ORDER BY p.name LIMIT $%d OFFSET $%d", len(args)-1, len(args)), args...)
	if err != nil {
		serverError(w, err)
		return
	}
	var inactive int64
	_ = a.db.QueryRow(ctx, `SELECT COUNT(*) FROM products WHERE NOT active`).Scan(&inactive)
	writeJSON(w, http.StatusOK, map[string]any{"items": items, "count": len(items), "total": total, "inactive_total": inactive, "limit": limit, "offset": offset})
}

func (a *App) handleAdminProductDetail(w http.ResponseWriter, r *http.Request) {
	id, err := pathID(r, "id")
	if err != nil {
		writeAPIError(w, err)
		return
	}
	ctx := r.Context()
	p, err := scanProduct(a.db.QueryRow(ctx, productSelect+` WHERE p.id = $1`, id))
	if err != nil {
		notFoundOr500(w, err, "Mahsulot topilmadi")
		return
	}
	var ex struct {
		Description       string `json:"description"`
		Composition       string `json:"composition"`
		Indications       string `json:"indications"`
		Contraindications string `json:"contraindications"`
		Dosage            string `json:"dosage"`
		SideEffects       string `json:"side_effects"`
		Storage           string `json:"storage"`
	}
	var updatedAt time.Time
	if err := a.db.QueryRow(ctx, `SELECT description, composition, indications, contraindications, dosage, side_effects, storage, updated_at
		FROM products WHERE id = $1`, id).Scan(&ex.Description, &ex.Composition, &ex.Indications, &ex.Contraindications, &ex.Dosage,
		&ex.SideEffects, &ex.Storage, &updatedAt); err != nil {
		serverError(w, err)
		return
	}
	rows, err := a.db.Query(ctx, `SELECT old_price, new_price, changed_by, reason, changed_at FROM price_history WHERE product_id = $1 ORDER BY changed_at DESC LIMIT 20`, id)
	if err != nil {
		serverError(w, err)
		return
	}
	type ph struct {
		OldPrice  int64     `json:"old_price"`
		NewPrice  int64     `json:"new_price"`
		ChangedBy string    `json:"changed_by"`
		Reason    string    `json:"reason"`
		ChangedAt time.Time `json:"changed_at"`
	}
	history := []ph{}
	for rows.Next() {
		var x ph
		if err := rows.Scan(&x.OldPrice, &x.NewPrice, &x.ChangedBy, &x.Reason, &x.ChangedAt); err != nil {
			rows.Close()
			serverError(w, err)
			return
		}
		history = append(history, x)
	}
	rows.Close()
	writeJSON(w, http.StatusOK, map[string]any{
		"product": p, "content": ex, "updated_at": updatedAt, "price_history": history,
		"unit_price": unitPrice(p.PackPrice, p.UnitsPerPack), "large_change_percent": 30,
	})
}

// saveProductExtras — brend, mamlakat, xit belgisi va yo'riqnoma matnlari (A04).
func (a *App) saveProductExtras(ctx context.Context, id int64, in productInput) error {
	_, err := a.db.Exec(ctx, `UPDATE products SET brand = COALESCE($2, brand), country = COALESCE($3, country), is_hit = COALESCE($4, is_hit),
			image_url = COALESCE($5, image_url), description = COALESCE($6, description), composition = COALESCE($7, composition),
			indications = COALESCE($8, indications), contraindications = COALESCE($9, contraindications), dosage = COALESCE($10, dosage),
			side_effects = COALESCE($11, side_effects), storage = COALESCE($12, storage)
		WHERE id = $1`, id, in.Brand, in.Country, in.IsHit, in.ImageURL, in.Description, in.Composition, in.Indications,
		in.Contraindications, in.Dosage, in.SideEffects, in.Storage)
	return err
}

func (in productInput) hasExtras() bool {
	return in.Brand != nil || in.Country != nil || in.IsHit != nil || in.ImageURL != nil || in.Description != nil || in.Composition != nil ||
		in.Indications != nil || in.Contraindications != nil || in.Dosage != nil || in.SideEffects != nil || in.Storage != nil
}

// ------------------------------------------------------------------ filial kartasi (A06)

func (a *App) handleAdminBranchDetail(w http.ResponseWriter, r *http.Request) {
	id, err := pathID(r, "id")
	if err != nil {
		writeAPIError(w, err)
		return
	}
	c := claimsFrom(r)
	if _, err := scopeBranch(c, id); err != nil {
		writeAPIError(w, err)
		return
	}
	ctx := r.Context()
	b, err := scanBranch(a.db.QueryRow(ctx, branchSelect+`WHERE id = $1`, id))
	if err != nil {
		notFoundOr500(w, err, "Filial topilmadi")
		return
	}
	var openOrders, stockUnits, positions, staff int64
	if err := a.db.QueryRow(ctx, `SELECT
			(SELECT COUNT(*) FROM orders WHERE branch_id = $1 AND status IN ('awaiting_payment', 'confirmed', 'picking', 'ready', 'in_transit', 'failed')),
			COALESCE((SELECT SUM(on_hand) FROM stock_balances WHERE branch_id = $1), 0),
			(SELECT COUNT(DISTINCT bt.product_id) FROM stock_balances sb JOIN batches bt ON bt.id = sb.batch_id WHERE sb.branch_id = $1 AND sb.on_hand > 0),
			(SELECT COUNT(*) FROM staff_users WHERE branch_id = $1 AND active)`, id).Scan(&openOrders, &stockUnits, &positions, &staff); err != nil {
		serverError(w, err)
		return
	}
	rows, err := a.db.Query(ctx, `SELECT from_status, to_status, reason, changed_by, changed_at FROM branch_status_history WHERE branch_id = $1 ORDER BY changed_at DESC`, id)
	if err != nil {
		serverError(w, err)
		return
	}
	type hist struct {
		From      string    `json:"from"`
		To        string    `json:"to"`
		Reason    string    `json:"reason"`
		ChangedBy string    `json:"changed_by"`
		ChangedAt time.Time `json:"changed_at"`
	}
	history := []hist{}
	for rows.Next() {
		var x hist
		if err := rows.Scan(&x.From, &x.To, &x.Reason, &x.ChangedBy, &x.ChangedAt); err != nil {
			rows.Close()
			serverError(w, err)
			return
		}
		history = append(history, x)
	}
	rows.Close()
	writeJSON(w, http.StatusOK, map[string]any{
		"branch": b, "open_orders": openOrders, "stock_units": stockUnits, "positions": positions, "staff": staff,
		"allowed_transitions": branchTransitions[b.Status], "can_archive": openOrders == 0 && stockUnits == 0, "status_history": history,
	})
}

// ------------------------------------------------------------------ tovar qabul qilish hujjati (A08, BE-23)

type receiptLine struct {
	ProductID     int64  `json:"product_id"`
	Series        string `json:"series"`
	ExpiryDate    string `json:"expiry_date"`
	Packs         int    `json:"packs"`
	PurchasePrice int64  `json:"purchase_price"`
}

func (a *App) handleGoodsReceiptDoc(w http.ResponseWriter, r *http.Request) {
	c := claimsFrom(r)
	var in struct {
		BranchID  int64         `json:"branch_id"`
		Supplier  string        `json:"supplier"`
		DocNumber string        `json:"doc_number"`
		DocDate   string        `json:"doc_date"`
		Lines     []receiptLine `json:"lines"`
		receiptLine             // eski bitta qatorli format ham qabul qilinadi
	}
	if !decodeJSON(w, r, &in) {
		return
	}
	if len(in.Lines) == 0 && in.ProductID > 0 {
		in.Lines = []receiptLine{in.receiptLine}
	}
	branch, err := scopeBranch(c, in.BranchID)
	if err != nil {
		writeAPIError(w, err)
		return
	}
	if branch == 0 || len(in.Lines) == 0 || len(in.Lines) > 200 {
		writeError(w, http.StatusUnprocessableEntity, "validation_error", "branch_id va lines (1–200 ta qator) majburiy", nil)
		return
	}
	var docDate *time.Time
	if d := trimmed(in.DocDate); d != "" {
		t, err := time.Parse("2006-01-02", d)
		if err != nil {
			writeError(w, http.StatusUnprocessableEntity, "validation_error", "doc_date: YYYY-MM-DD", nil)
			return
		}
		docDate = &t
	}
	// avval hamma qatorlar tekshiriladi — xato bo'lsa hech narsa yozilmaydi (A08: qator bo'yicha xatolar)
	lineErrors := []map[string]any{}
	exps := make([]time.Time, len(in.Lines))
	for i, ln := range in.Lines {
		exp, perr := time.Parse("2006-01-02", trimmed(ln.ExpiryDate))
		switch {
		case ln.ProductID <= 0 || trimmed(ln.Series) == "" || perr != nil || ln.Packs <= 0 || ln.PurchasePrice < 0:
			lineErrors = append(lineErrors, map[string]any{"line": i + 1, "error": "validation_error",
				"message": "product_id, series, expiry_date (YYYY-MM-DD) va packs (> 0) majburiy"})
		case !exp.After(time.Now()):
			lineErrors = append(lineErrors, map[string]any{"line": i + 1, "error": "expired_batch", "message": "Muddati o'tgan partiyani qabul qilib bo'lmaydi"})
		}
		exps[i] = exp
	}
	if len(lineErrors) > 0 {
		writeError(w, http.StatusUnprocessableEntity, "receipt_lines_invalid", "Qatorlarda xato bor", map[string]any{"lines": lineErrors})
		return
	}
	ctx := r.Context()
	actor := actorOf(c)
	tx, err := a.db.Begin(ctx)
	if err != nil {
		serverError(w, err)
		return
	}
	defer tx.Rollback(ctx)
	var bstatus string
	if err := tx.QueryRow(ctx, `SELECT status FROM branches WHERE id = $1`, branch).Scan(&bstatus); err != nil {
		notFoundOr500(w, err, "Filial topilmadi")
		return
	}
	if bstatus == "archived" {
		writeError(w, http.StatusConflict, "branch_not_active", "Arxivlangan filialga kirim qilinmaydi", nil)
		return
	}
	var receiptID int64
	if err := tx.QueryRow(ctx, `INSERT INTO goods_receipts(branch_id, supplier, doc_number, doc_date, created_by) VALUES ($1, $2, $3, $4, $5) RETURNING id`,
		branch, trimmed(in.Supplier), trimmed(in.DocNumber), docDate, actor).Scan(&receiptID); err != nil {
		serverError(w, err)
		return
	}
	totalUnits := 0
	for i, ln := range in.Lines {
		series := trimmed(ln.Series)
		var upp int
		if err := tx.QueryRow(ctx, `SELECT units_per_pack FROM products WHERE id = $1`, ln.ProductID).Scan(&upp); err != nil {
			if errors.Is(err, pgx.ErrNoRows) {
				writeError(w, http.StatusUnprocessableEntity, "receipt_lines_invalid", "Mahsulot topilmadi",
					map[string]any{"lines": []map[string]any{{"line": i + 1, "error": "not_found", "message": "Mahsulot topilmadi"}}})
				return
			}
			serverError(w, err)
			return
		}
		var batchID int64
		var existingExp time.Time
		err := tx.QueryRow(ctx, `SELECT id, expiry_date FROM batches WHERE product_id = $1 AND series = $2`, ln.ProductID, series).Scan(&batchID, &existingExp)
		switch {
		case errors.Is(err, pgx.ErrNoRows):
			if err := tx.QueryRow(ctx, `INSERT INTO batches(product_id, series, expiry_date) VALUES ($1, $2, $3) RETURNING id`,
				ln.ProductID, series, exps[i]).Scan(&batchID); err != nil {
				serverError(w, err)
				return
			}
		case err != nil:
			serverError(w, err)
			return
		default:
			if existingExp.Format("2006-01-02") != exps[i].Format("2006-01-02") {
				writeError(w, http.StatusConflict, "receipt_lines_invalid", "Seriya boshqa yaroqlilik muddati bilan mavjud",
					map[string]any{"lines": []map[string]any{{"line": i + 1, "error": "batch_conflict", "existing_expiry": existingExp.Format("2006-01-02")}}})
				return
			}
		}
		units := ln.Packs * upp
		totalUnits += units
		if _, err := tx.Exec(ctx, `INSERT INTO stock_balances(branch_id, batch_id, on_hand) VALUES ($1, $2, $3)
			ON CONFLICT (branch_id, batch_id) DO UPDATE SET on_hand = stock_balances.on_hand + EXCLUDED.on_hand`, branch, batchID, units); err != nil {
			serverError(w, err)
			return
		}
		if _, err := tx.Exec(ctx, `INSERT INTO stock_movements(branch_id, batch_id, qty, type, ref_type, ref_id, created_by) VALUES ($1, $2, $3, 'receipt', 'goods_receipt', $4, $5)`,
			branch, batchID, units, receiptID, actor); err != nil {
			serverError(w, err)
			return
		}
		if _, err := tx.Exec(ctx, `INSERT INTO goods_receipt_lines(receipt_id, product_id, batch_id, packs, units, purchase_price) VALUES ($1, $2, $3, $4, $5, $6)`,
			receiptID, ln.ProductID, batchID, ln.Packs, units, ln.PurchasePrice); err != nil {
			serverError(w, err)
			return
		}
	}
	if err := tx.Commit(ctx); err != nil {
		serverError(w, err)
		return
	}
	a.audit(ctx, actor, "receipt", "goods_receipt", receiptID, fmt.Sprintf("filial %d, %d qator, hujjat %s", branch, len(in.Lines), trimmed(in.DocNumber)))
	writeJSON(w, http.StatusCreated, map[string]any{"receipt_id": receiptID, "branch_id": branch, "lines": len(in.Lines), "received_units": totalUnits})
}

// ------------------------------------------------------------------ audit jurnali (A12, BE-24)

func (a *App) handleAuditList(w http.ResponseWriter, r *http.Request) {
	qv := r.URL.Query()
	kind := trimmed(qv.Get("kind")) // prices | branches | orders | settings | logins
	entity, action, priceOnly := "", "", false
	switch kind {
	case "prices":
		// BE-35: faqat narx o'zgarishlari (meta.old_price) va yangi mahsulotlar
		entity, priceOnly = "product", true
	case "branches":
		entity = "branch"
	case "orders":
		entity = "order"
	case "settings":
		entity = "settings"
	case "logins":
		action = "login"
	}
	if v := trimmed(qv.Get("entity")); v != "" {
		entity = v
	}
	actor := trimmed(qv.Get("actor"))
	from, to := trimmed(qv.Get("from")), trimmed(qv.Get("to"))
	limit, offset := clampLimit(r, 50, 500)
	// BE-35: xodim logini va ismi (actor = "rol:id"), tuzilgan meta (old_price/new_price)
	rows, err := a.db.Query(r.Context(), `SELECT al.id, al.actor, al.action, al.entity, al.entity_id, al.details, al.meta, al.created_at,
			COALESCE(su.username, ''), COALESCE(su.full_name, '')
		FROM audit_log al
		LEFT JOIN staff_users su ON su.id = CASE WHEN al.actor ~ '^(super_admin|branch_staff):[0-9]+$' THEN split_part(al.actor, ':', 2)::bigint END
		WHERE ($1 = '' OR al.entity = $1) AND ($2 = '' OR al.action = $2) AND ($3 = '' OR al.actor = $3 OR su.username = $3)
		  AND ($4 = '' OR al.created_at >= NULLIF($4, '')::date) AND ($5 = '' OR al.created_at < NULLIF($5, '')::date + 1)
		  AND (NOT $8::boolean OR al.action = 'create' OR al.meta ? 'old_price')
		ORDER BY al.id DESC LIMIT $6 OFFSET $7`, entity, action, actor, from, to, limit, offset, priceOnly)
	if err != nil {
		serverError(w, err)
		return
	}
	defer rows.Close()
	type row struct {
		ID        int64     `json:"id"`
		Actor     string    `json:"actor"`
		Action    string    `json:"action"`
		Entity    string    `json:"entity"`
		EntityID  string    `json:"entity_id"`
		Details   string         `json:"details"`
		Meta      map[string]any `json:"meta"`
		CreatedAt time.Time      `json:"created_at"`
		// BE-35
		ActorLogin string `json:"actor_login"`
		ActorName  string `json:"actor_name"`
		OldPrice   *int64 `json:"old_price"`
		NewPrice   *int64 `json:"new_price"`
	}
	items := []row{}
	for rows.Next() {
		var x row
		if err := rows.Scan(&x.ID, &x.Actor, &x.Action, &x.Entity, &x.EntityID, &x.Details, &x.Meta, &x.CreatedAt, &x.ActorLogin, &x.ActorName); err != nil {
			serverError(w, err)
			return
		}
		x.OldPrice, x.NewPrice = metaInt(x.Meta, "old_price"), metaInt(x.Meta, "new_price")
		if strings.Contains(x.Details, " = $") { // BE-35 dan oldingi yozuvlar: "col = $N; ..." -> "col, ..."
			x.Details = changedFields(strings.Split(x.Details, "; "))
		}
		items = append(items, x)
	}
	if err := rows.Err(); err != nil {
		serverError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"items": items, "count": len(items), "limit": limit, "offset": offset, "kind": kind})
}

// dashboardExtras — A02 uchun qo'shimcha bloklar: holatlar, kechikayotganlar, filiallar reytingi, katta narx o'zgarishlari (BE-21).
func (a *App) dashboardExtras(ctx context.Context, branch int64) (map[string]any, error) {
	status := map[string]int64{}
	rows, err := a.db.Query(ctx, `SELECT status, COUNT(*) FROM orders WHERE ($1::bigint = 0 OR branch_id = $1::bigint)
		AND (status IN ('confirmed', 'picking', 'ready', 'in_transit', 'failed') OR created_at::date = CURRENT_DATE) GROUP BY status`, branch)
	if err != nil {
		return nil, err
	}
	for rows.Next() {
		var st string
		var n int64
		if err := rows.Scan(&st, &n); err != nil {
			rows.Close()
			return nil, err
		}
		status[st] = n
	}
	rows.Close()
	var late int64
	if err := a.db.QueryRow(ctx, `SELECT COUNT(*) FROM orders WHERE ($1::bigint = 0 OR branch_id = $1::bigint)
		AND status IN ('confirmed', 'picking', 'ready', 'in_transit') AND created_at + eta_minutes * interval '1 minute' < now()`, branch).Scan(&late); err != nil {
		return nil, err
	}
	type rank struct {
		ID         int64  `json:"id"`
		Code       string `json:"code"`
		Name       string `json:"name"`
		Orders     int64  `json:"orders"`
		Revenue    int64  `json:"revenue"`
		AvgMinutes int64  `json:"avg_minutes"`
	}
	ranking := []rank{}
	rows, err = a.db.Query(ctx, `SELECT b.id, b.code, b.name, COUNT(o.id), COALESCE(SUM(o.total), 0)::bigint,
			COALESCE(AVG(EXTRACT(EPOCH FROM (COALESCE(o.delivered_at, o.ready_at) - o.created_at)) / 60)
				FILTER (WHERE COALESCE(o.delivered_at, o.ready_at) IS NOT NULL), 0)::bigint
		FROM branches b JOIN orders o ON o.branch_id = b.id AND o.created_at::date = CURRENT_DATE AND o.status <> 'cancelled'
		WHERE ($1::bigint = 0 OR b.id = $1::bigint)
		GROUP BY b.id ORDER BY 5 DESC LIMIT 10`, branch)
	if err != nil {
		return nil, err
	}
	for rows.Next() {
		var x rank
		if err := rows.Scan(&x.ID, &x.Code, &x.Name, &x.Orders, &x.Revenue, &x.AvgMinutes); err != nil {
			rows.Close()
			return nil, err
		}
		ranking = append(ranking, x)
	}
	rows.Close()
	var bigChanges int64
	if err := a.db.QueryRow(ctx, `SELECT COUNT(*) FROM price_history WHERE changed_at >= now() - interval '7 days'
		AND abs(new_price - old_price) * 100 > old_price * 30`).Scan(&bigChanges); err != nil {
		return nil, err
	}
	return map[string]any{"status_counts": status, "late_orders": late, "branch_ranking_today": ranking, "large_price_changes_7d": bigChanges}, nil
}

// stripCodes — staffOrder natijasidan kodlarni olib tashlaydi.
func stripCodes(o *orderDTO) {
	o.PickupCode, o.HandoverCode = "", ""
}

var _ = strings.TrimSpace // strings paketi boshqa joylarda ishlatilishi uchun

// metaInt — JSONB dan butun son (json raqamlari float64 bo'lib keladi).
func metaInt(m map[string]any, key string) *int64 {
	if f, ok := m[key].(float64); ok {
		v := int64(f)
		return &v
	}
	return nil
}
