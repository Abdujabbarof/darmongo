package app

import (
	"context"
	"errors"
	"fmt"
	"math"
	"net/http"
	"strings"
	"time"

	"github.com/jackc/pgx/v5"
)

// scopeBranch — filial xodimi faqat o'z filiali bilan ishlaydi (BUS-13, SEC-02). 0 = barcha filiallar.
func scopeBranch(c *Claims, requested int64) (int64, error) {
	if c.Role == "branch_staff" {
		if requested != 0 && requested != c.BranchID {
			return 0, newErr(http.StatusForbidden, "forbidden", "Faqat o'z filialingiz ma'lumotlarini ko'ra olasiz", nil)
		}
		return c.BranchID, nil
	}
	return requested, nil
}

// --- Dashboard ---

func (a *App) handleDashboard(w http.ResponseWriter, r *http.Request) {
	c := claimsFrom(r)
	ctx := r.Context()
	branch, err := scopeBranch(c, queryInt64(r, "branch_id"))
	if err != nil {
		writeAPIError(w, err)
		return
	}
	type dayPoint struct {
		Day     string `json:"day"`
		Orders  int64  `json:"orders"`
		Revenue int64  `json:"revenue"`
	}
	series := []dayPoint{}
	rows, err := a.db.Query(ctx, `WITH days AS (
			SELECT generate_series(CURRENT_DATE - 29, CURRENT_DATE, interval '1 day')::date AS day),
		s AS (SELECT day, SUM(orders)::bigint AS orders, SUM(revenue)::bigint AS revenue FROM demo_daily_sales
			WHERE ($1::bigint = 0 OR branch_id = $1::bigint) GROUP BY day),
		l AS (SELECT created_at::date AS day, COUNT(*)::bigint AS orders, COALESCE(SUM(total), 0)::bigint AS revenue FROM orders
			WHERE status <> 'cancelled' AND ($1::bigint = 0 OR branch_id = $1::bigint) GROUP BY created_at::date)
		SELECT to_char(d.day, 'YYYY-MM-DD'), COALESCE(s.orders, 0) + COALESCE(l.orders, 0), COALESCE(s.revenue, 0) + COALESCE(l.revenue, 0)
		FROM days d LEFT JOIN s ON s.day = d.day LEFT JOIN l ON l.day = d.day ORDER BY d.day`, branch)
	if err != nil {
		serverError(w, err)
		return
	}
	for rows.Next() {
		var p dayPoint
		if err := rows.Scan(&p.Day, &p.Orders, &p.Revenue); err != nil {
			rows.Close()
			serverError(w, err)
			return
		}
		series = append(series, p)
	}
	rows.Close()
	if err := rows.Err(); err != nil {
		serverError(w, err)
		return
	}

	var todayOrders, todayRevenue int64
	if err := a.db.QueryRow(ctx, `SELECT COUNT(*), COALESCE(SUM(total), 0)::bigint FROM orders
		WHERE status <> 'cancelled' AND created_at::date = CURRENT_DATE AND ($1::bigint = 0 OR branch_id = $1::bigint)`, branch).
		Scan(&todayOrders, &todayRevenue); err != nil {
		serverError(w, err)
		return
	}
	var online, total int64
	if err := a.db.QueryRow(ctx, `SELECT COALESCE(SUM(online_orders), 0)::bigint, COALESCE(SUM(orders), 0)::bigint FROM demo_daily_sales
		WHERE ($1::bigint = 0 OR branch_id = $1::bigint)`, branch).Scan(&online, &total); err != nil {
		serverError(w, err)
		return
	}
	var lowStock, expiring int64
	if err := a.db.QueryRow(ctx, `SELECT COUNT(*) FROM (
			SELECT sb.branch_id, b.product_id, SUM(sb.on_hand - sb.reserved) AS avail
			FROM stock_balances sb JOIN batches b ON b.id = sb.batch_id JOIN branches br ON br.id = sb.branch_id
			WHERE b.status = 'available' AND b.expiry_date > CURRENT_DATE AND br.status = 'active'
			  AND ($1::bigint = 0 OR sb.branch_id = $1::bigint)
			GROUP BY sb.branch_id, b.product_id) t WHERE t.avail < $2`, branch, a.settingInt(ctx, "low_stock_units", 5)).Scan(&lowStock); err != nil {
		serverError(w, err)
		return
	}
	if err := a.db.QueryRow(ctx, `SELECT COUNT(*) FROM stock_balances sb JOIN batches b ON b.id = sb.batch_id
		WHERE sb.on_hand > 0 AND b.expiry_date <= CURRENT_DATE + $2::int AND ($1::bigint = 0 OR sb.branch_id = $1::bigint)`,
		branch, a.settingInt(ctx, "expiry_warning_days", 60)).Scan(&expiring); err != nil {
		serverError(w, err)
		return
	}

	type topProduct struct {
		ProductID int64  `json:"product_id"`
		Name      string `json:"name"`
		Qty       int64  `json:"qty"`
		Revenue   int64  `json:"revenue"`
	}
	top := []topProduct{}
	rows, err = a.db.Query(ctx, `SELECT p.id, p.name, SUM(oi.qty)::bigint, SUM(oi.line_total)::bigint
		FROM order_items oi JOIN orders o ON o.id = oi.order_id JOIN products p ON p.id = oi.product_id
		WHERE o.status <> 'cancelled' AND o.created_at >= now() - interval '30 days' AND ($1::bigint = 0 OR o.branch_id = $1::bigint)
		GROUP BY p.id, p.name ORDER BY 4 DESC LIMIT 5`, branch)
	if err != nil {
		serverError(w, err)
		return
	}
	for rows.Next() {
		var t topProduct
		if err := rows.Scan(&t.ProductID, &t.Name, &t.Qty, &t.Revenue); err != nil {
			rows.Close()
			serverError(w, err)
			return
		}
		top = append(top, t)
	}
	rows.Close()

	type branchPoint struct {
		ID          int64   `json:"id"`
		Code        string  `json:"code"`
		Name        string  `json:"name"`
		Lat         float64 `json:"lat"`
		Lng         float64 `json:"lng"`
		Status      string  `json:"status"`
		TodayOrders int64   `json:"today_orders"`
	}
	mapPoints := []branchPoint{}
	rows, err = a.db.Query(ctx, `SELECT br.id, br.code, br.name, br.lat, br.lng, br.status,
			(SELECT COUNT(*) FROM orders o WHERE o.branch_id = br.id AND o.created_at::date = CURRENT_DATE AND o.status <> 'cancelled')
		FROM branches br WHERE ($1::bigint = 0 OR br.id = $1::bigint) ORDER BY br.code`, branch)
	if err != nil {
		serverError(w, err)
		return
	}
	for rows.Next() {
		var b branchPoint
		if err := rows.Scan(&b.ID, &b.Code, &b.Name, &b.Lat, &b.Lng, &b.Status, &b.TodayOrders); err != nil {
			rows.Close()
			serverError(w, err)
			return
		}
		mapPoints = append(mapPoints, b)
	}
	rows.Close()

	var avg int64
	if todayOrders > 0 {
		avg = todayRevenue / todayOrders
	}
	share := 0.0
	if total > 0 {
		share = math.Round(float64(online)/float64(total)*1000) / 10
	}
	extras, err := a.dashboardExtras(ctx, branch)
	if err != nil {
		serverError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{
		"status_counts":          extras["status_counts"],
		"late_orders":            extras["late_orders"],
		"branch_ranking_today":   extras["branch_ranking_today"],
		"large_price_changes_7d": extras["large_price_changes_7d"],
		"demo_data":              true,
		"note":                   "30 kunlik grafik — DEMO ma'lumot (statik tarix + test buyurtmalari); bugungi ko'rsatkichlar — haqiqiy test buyurtmalari",
		"branch_id":              branch,
		"today":                  map[string]any{"orders": todayOrders, "revenue": todayRevenue, "avg_check": avg},
		"online_share_percent":   share,
		"low_stock_items":        lowStock,
		"expiring_batches":       expiring,
		"series_30d":             series,
		"top_products_30d":       top,
		"branches":               mapPoints,
	})
}

// --- Mahsulotlar ---

type productInput struct {
	SKU                *string `json:"sku"`
	Name               *string `json:"name"`
	NameRu             *string `json:"name_ru"`
	INN                *string `json:"inn"`
	Form               *string `json:"form"`
	Manufacturer       *string `json:"manufacturer"`
	CategoryID         *int64  `json:"category_id"`
	IsRx               *bool   `json:"is_rx"`
	PackPrice          *int64  `json:"pack_price"`
	UnitsPerPack       *int    `json:"units_per_pack"`
	PartialSaleAllowed *bool   `json:"partial_sale_allowed"`
	ColdChain          *bool   `json:"cold_chain"`
	Active             *bool   `json:"active"`
	Barcode            *string `json:"barcode"` // BE-36: 8–14 raqam, bo'sh — kod yo'q
	PriceChangeReason  string  `json:"price_change_reason"`
	ConfirmLargeChange bool    `json:"confirm_large_change"`
	// Figma A04: brend, mamlakat, xit belgisi, rasm va yo'riqnoma matnlari
	Brand             *string `json:"brand"`
	Country           *string `json:"country"`
	IsHit             *bool   `json:"is_hit"`
	ImageURL          *string `json:"image_url"`
	Description       *string `json:"description"`
	Composition       *string `json:"composition"`
	Indications       *string `json:"indications"`
	Contraindications *string `json:"contraindications"`
	Dosage            *string `json:"dosage"`
	SideEffects       *string `json:"side_effects"`
	Storage           *string `json:"storage"`
}

func strv(p *string) string {
	if p == nil {
		return ""
	}
	return strings.TrimSpace(*p)
}

func boolv(p *bool) bool { return p != nil && *p }

// normBarcode — BE-36: shtrix-kod (EAN-8/13, UPC, ITF-14): faqat raqamlar, 8–14 ta; bo'sh qiymat ruxsat etiladi.
func normBarcode(p *string) (string, bool) {
	s := strings.ReplaceAll(strv(p), " ", "")
	if s == "" {
		return "", true
	}
	if len(s) < 8 || len(s) > 14 {
		return "", false
	}
	for _, r := range s {
		if r < '0' || r > '9' {
			return "", false
		}
	}
	return s, true
}

// productConflict — takrorlanish xatosi: shtrix-kod yoki SKU band.
func productConflict(w http.ResponseWriter, err error) {
	if uniqueConstraint(err) == "products_barcode_uidx" {
		writeError(w, http.StatusConflict, "barcode_taken", "Bu shtrix-kod boshqa mahsulotga biriktirilgan", nil)
		return
	}
	writeError(w, http.StatusConflict, "conflict", "Bu SKU allaqachon mavjud", nil)
}

func (a *App) handleAdminProducts(w http.ResponseWriter, r *http.Request) {
	q := strings.TrimSpace(r.URL.Query().Get("q"))
	rows, err := a.db.Query(r.Context(), productSelect+` WHERE ($1 = '' OR lower(p.name) LIKE '%' || lower($1) || '%'
		OR lower(p.name_ru) LIKE '%' || lower($1) || '%' OR lower(p.inn) LIKE '%' || lower($1) || '%' OR p.sku = $1 OR (p.barcode <> '' AND p.barcode = $1))
		ORDER BY p.name LIMIT 500`, q)
	if err != nil {
		serverError(w, err)
		return
	}
	defer rows.Close()
	items := []productDTO{}
	for rows.Next() {
		p, err := scanProduct(rows)
		if err != nil {
			serverError(w, err)
			return
		}
		items = append(items, p)
	}
	if err := rows.Err(); err != nil {
		serverError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"items": items, "count": len(items)})
}

func (a *App) handleCreateProduct(w http.ResponseWriter, r *http.Request) {
	var in productInput
	if !decodeJSON(w, r, &in) {
		return
	}
	if strv(in.Name) == "" || in.CategoryID == nil || in.PackPrice == nil || *in.PackPrice <= 0 {
		writeError(w, http.StatusUnprocessableEntity, "validation_error", "name, category_id va pack_price (> 0) majburiy", nil)
		return
	}
	barcode, ok := normBarcode(in.Barcode)
	if !ok {
		writeError(w, http.StatusUnprocessableEntity, "validation_error", "Shtrix-kod 8–14 ta raqamdan iborat bo'lishi kerak", map[string]any{"field": "barcode"})
		return
	}
	upp := 1
	if in.UnitsPerPack != nil && *in.UnitsPerPack > 1 {
		upp = *in.UnitsPerPack
	}
	if boolv(in.PartialSaleAllowed) && upp < 2 {
		writeError(w, http.StatusUnprocessableEntity, "validation_error", "Bo'lib sotish uchun units_per_pack kamida 2 bo'lishi kerak", nil)
		return
	}
	ctx := r.Context()
	var id int64
	err := a.db.QueryRow(ctx, `INSERT INTO products(sku, name, name_ru, inn, form, manufacturer, category_id, is_rx, pack_price,
			units_per_pack, partial_sale_allowed, cold_chain, barcode)
		VALUES (COALESCE(NULLIF($1, ''), 'DG' || nextval('product_sku_seq')::text), $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13)
		RETURNING id`,
		strv(in.SKU), strv(in.Name), strv(in.NameRu), strv(in.INN), strv(in.Form), strv(in.Manufacturer), *in.CategoryID,
		boolv(in.IsRx), *in.PackPrice, upp, boolv(in.PartialSaleAllowed), boolv(in.ColdChain), barcode).Scan(&id)
	if err != nil {
		switch {
		case isUniqueViolation(err):
			productConflict(w, err)
		case isFKViolation(err):
			writeError(w, http.StatusUnprocessableEntity, "validation_error", "category_id noto'g'ri", nil)
		default:
			serverError(w, err)
		}
		return
	}
	if in.hasExtras() {
		if err := a.saveProductExtras(ctx, id, in); err != nil {
			serverError(w, err)
			return
		}
	}
	a.audit(ctx, actorOf(claimsFrom(r)), "create", "product", id, strv(in.Name))
	p, err := scanProduct(a.db.QueryRow(ctx, productSelect+` WHERE p.id = $1`, id))
	if err != nil {
		serverError(w, err)
		return
	}
	writeJSON(w, http.StatusCreated, p)
}

// handleUpdateProduct — tahrirlash; narx ±30% dan ko'p o'zgarsa tasdiq kerak, narx tarixi saqlanadi (BUS-27).
func (a *App) handleUpdateProduct(w http.ResponseWriter, r *http.Request) {
	id, err := pathID(r, "id")
	if err != nil {
		writeAPIError(w, err)
		return
	}
	var in productInput
	if !decodeJSON(w, r, &in) {
		return
	}
	ctx := r.Context()
	var curPrice int64
	var curUpp int
	var curPartial bool
	if err := a.db.QueryRow(ctx, `SELECT pack_price, units_per_pack, partial_sale_allowed FROM products WHERE id = $1`, id).
		Scan(&curPrice, &curUpp, &curPartial); err != nil {
		notFoundOr500(w, err, "Mahsulot topilmadi")
		return
	}
	if in.PackPrice != nil {
		np := *in.PackPrice
		if np <= 0 {
			writeError(w, http.StatusUnprocessableEntity, "validation_error", "pack_price > 0 bo'lishi kerak", nil)
			return
		}
		if np != curPrice {
			change := math.Abs(float64(np-curPrice)) / float64(curPrice)
			if change > 0.30 && !in.ConfirmLargeChange {
				writeError(w, http.StatusConflict, "approval_required", "Narx 30% dan ko'proq o'zgarmoqda — tasdiqlash uchun confirm_large_change: true yuboring",
					map[string]any{"old_price": curPrice, "new_price": np, "change_percent": math.Round(change*1000) / 10})
				return
			}
		}
	}
	newUpp := curUpp
	if in.UnitsPerPack != nil {
		if *in.UnitsPerPack < 1 {
			writeError(w, http.StatusUnprocessableEntity, "validation_error", "units_per_pack ≥ 1 bo'lishi kerak", nil)
			return
		}
		newUpp = *in.UnitsPerPack
	}
	if newUpp != curUpp {
		var hasStock bool
		if err := a.db.QueryRow(ctx, `SELECT EXISTS (SELECT 1 FROM stock_balances sb JOIN batches b ON b.id = sb.batch_id
			WHERE b.product_id = $1 AND sb.on_hand > 0)`, id).Scan(&hasStock); err != nil {
			serverError(w, err)
			return
		}
		if hasStock {
			writeError(w, http.StatusConflict, "conflict", "Qoldiq bor paytda units_per_pack o'zgartirilmaydi (ombor birliklari buziladi)", nil)
			return
		}
	}
	newPartial := curPartial
	if in.PartialSaleAllowed != nil {
		newPartial = *in.PartialSaleAllowed
	}
	if newPartial && newUpp < 2 {
		writeError(w, http.StatusUnprocessableEntity, "validation_error", "Bo'lib sotish uchun units_per_pack kamida 2 bo'lishi kerak", nil)
		return
	}

	sets := []string{}
	args := []any{id}
	add := func(col string, v any) {
		args = append(args, v)
		sets = append(sets, fmt.Sprintf("%s = $%d", col, len(args)))
	}
	if in.Name != nil {
		add("name", strv(in.Name))
	}
	if in.NameRu != nil {
		add("name_ru", strv(in.NameRu))
	}
	if in.INN != nil {
		add("inn", strv(in.INN))
	}
	if in.Form != nil {
		add("form", strv(in.Form))
	}
	if in.Manufacturer != nil {
		add("manufacturer", strv(in.Manufacturer))
	}
	if in.CategoryID != nil {
		add("category_id", *in.CategoryID)
	}
	if in.IsRx != nil {
		add("is_rx", *in.IsRx)
	}
	if in.PackPrice != nil {
		add("pack_price", *in.PackPrice)
	}
	if in.UnitsPerPack != nil {
		add("units_per_pack", newUpp)
	}
	if in.PartialSaleAllowed != nil {
		add("partial_sale_allowed", newPartial)
	}
	if in.ColdChain != nil {
		add("cold_chain", *in.ColdChain)
	}
	if in.Active != nil {
		add("active", *in.Active)
	}
	if in.Barcode != nil {
		bc, ok := normBarcode(in.Barcode)
		if !ok {
			writeError(w, http.StatusUnprocessableEntity, "validation_error", "Shtrix-kod 8–14 ta raqamdan iborat bo'lishi kerak", map[string]any{"field": "barcode"})
			return
		}
		add("barcode", bc)
	}
	if len(sets) == 0 && !in.hasExtras() {
		writeError(w, http.StatusUnprocessableEntity, "validation_error", "O'zgartirish uchun maydon yo'q", nil)
		return
	}
	sets = append(sets, "updated_at = now()")
	tx, err := a.db.Begin(ctx)
	if err != nil {
		serverError(w, err)
		return
	}
	defer tx.Rollback(ctx)
	if _, err := tx.Exec(ctx, "UPDATE products SET "+strings.Join(sets, ", ")+" WHERE id = $1", args...); err != nil {
		if isUniqueViolation(err) {
			productConflict(w, err)
			return
		}
		if isFKViolation(err) {
			writeError(w, http.StatusUnprocessableEntity, "validation_error", "category_id noto'g'ri", nil)
			return
		}
		serverError(w, err)
		return
	}
	actor := actorOf(claimsFrom(r))
	if in.PackPrice != nil && *in.PackPrice != curPrice {
		if _, err := tx.Exec(ctx, `INSERT INTO price_history(product_id, old_price, new_price, changed_by, reason) VALUES ($1, $2, $3, $4, $5)`,
			id, curPrice, *in.PackPrice, actor, in.PriceChangeReason); err != nil {
			serverError(w, err)
			return
		}
	}
	if err := tx.Commit(ctx); err != nil {
		serverError(w, err)
		return
	}
	if in.hasExtras() {
		if err := a.saveProductExtras(ctx, id, in); err != nil {
			serverError(w, err)
			return
		}
	}
	// BE-35: auditda o'zgargan maydonlar va narx o'zgargan bo'lsa — eski va yangi narx
	var meta map[string]any
	if in.PackPrice != nil && *in.PackPrice != curPrice {
		meta = map[string]any{"old_price": curPrice, "new_price": *in.PackPrice}
		if in.PriceChangeReason != "" {
			meta["reason"] = in.PriceChangeReason
		}
	}
	a.auditMeta(ctx, actor, "update", "product", id, changedFields(sets), meta)
	p, err := scanProduct(a.db.QueryRow(ctx, productSelect+` WHERE p.id = $1`, id))
	if err != nil {
		serverError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, p)
}

// --- Filiallar (BUS-01, BUS-02, BUS-31) ---

type branchInput struct {
	Code     *string  `json:"code"`
	Name     *string  `json:"name"`
	District *string  `json:"district"`
	Address  *string  `json:"address"`
	Lat      *float64 `json:"lat"`
	Lng      *float64 `json:"lng"`
	Is247    *bool    `json:"is_24_7"`
	Status   *string  `json:"status"`
	Phone    *string  `json:"phone"` // BE-35: +998XXXXXXXXX yoki bo'sh
	Hours    *string  `json:"hours"` // BE-35: is_24_7 = false bo'lsa ish vaqti, masalan "08:00–22:00"
}

// branchPhone — BE-35: bo'sh yoki +998XXXXXXXXX.
func branchPhone(p *string) (string, bool) {
	if strv(p) == "" {
		return "", true
	}
	return normalizePhone(strv(p))
}

var branchTransitions = map[string][]string{
	"planned":     {"active", "archived"},
	"active":      {"closed_temp", "archived"},
	"closed_temp": {"active", "archived"},
	"archived":    {"active"},
}

func (a *App) handleAdminBranches(w http.ResponseWriter, r *http.Request) {
	c := claimsFrom(r)
	branch, err := scopeBranch(c, 0)
	if err != nil {
		writeAPIError(w, err)
		return
	}
	rows, err := a.db.Query(r.Context(), `SELECT br.id, br.code, br.name, br.district, br.address, br.lat, br.lng, br.status, br.is_24_7, br.phone, br.hours,
			COALESCE((SELECT SUM(sb.on_hand) FROM stock_balances sb WHERE sb.branch_id = br.id), 0),
			(SELECT COUNT(*) FROM orders o WHERE o.branch_id = br.id AND o.status IN ('awaiting_payment', 'confirmed', 'picking', 'ready', 'in_transit', 'failed'))
		FROM branches br WHERE ($1::bigint = 0 OR br.id = $1::bigint) ORDER BY br.code`, branch)
	if err != nil {
		serverError(w, err)
		return
	}
	defer rows.Close()
	type row struct {
		branchDTO
		StockUnits int64 `json:"stock_units"`
		OpenOrders int64 `json:"open_orders"`
	}
	items := []row{}
	for rows.Next() {
		var x row
		if err := rows.Scan(&x.ID, &x.Code, &x.Name, &x.District, &x.Address, &x.Lat, &x.Lng, &x.Status, &x.Is247, &x.Phone, &x.Hours, &x.StockUnits, &x.OpenOrders); err != nil {
			serverError(w, err)
			return
		}
		items = append(items, x)
	}
	if err := rows.Err(); err != nil {
		serverError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"items": items, "count": len(items)})
}

func (a *App) handleCreateBranch(w http.ResponseWriter, r *http.Request) {
	var in branchInput
	if !decodeJSON(w, r, &in) {
		return
	}
	if strv(in.Name) == "" || in.Lat == nil || in.Lng == nil {
		writeError(w, http.StatusUnprocessableEntity, "validation_error", "name, lat va lng majburiy", nil)
		return
	}
	if !a.inZone(point{Lat: *in.Lat, Lng: *in.Lng}) {
		writeError(w, http.StatusUnprocessableEntity, "validation_error", "Koordinata Toshkent hududidan tashqarida", nil)
		return
	}
	phone, ok := branchPhone(in.Phone)
	if !ok {
		writeError(w, http.StatusUnprocessableEntity, "validation_error", "Telefon +998XXXXXXXXX ko'rinishida bo'lishi kerak", map[string]any{"field": "phone"})
		return
	}
	status := "active"
	if strv(in.Status) == "planned" {
		status = "planned"
	}
	is247 := true
	if in.Is247 != nil {
		is247 = *in.Is247
	}
	ctx := r.Context()
	actor := actorOf(claimsFrom(r))
	tx, err := a.db.Begin(ctx)
	if err != nil {
		serverError(w, err)
		return
	}
	defer tx.Rollback(ctx)
	var id int64
	err = tx.QueryRow(ctx, `INSERT INTO branches(code, name, district, address, lat, lng, status, is_24_7, phone, hours)
		VALUES (COALESCE(NULLIF($1, ''), 'DG-' || lpad(nextval('branch_code_seq')::text, 2, '0')), $2, $3, $4, $5, $6, $7, $8, $9, $10) RETURNING id`,
		strv(in.Code), strv(in.Name), strv(in.District), strv(in.Address), *in.Lat, *in.Lng, status, is247, phone, strv(in.Hours)).Scan(&id)
	if err != nil {
		if isUniqueViolation(err) {
			writeError(w, http.StatusConflict, "conflict", "Bu filial kodi allaqachon mavjud", nil)
			return
		}
		serverError(w, err)
		return
	}
	if _, err := tx.Exec(ctx, `INSERT INTO branch_status_history(branch_id, from_status, to_status, reason, changed_by) VALUES ($1, '', $2, 'Yaratildi', $3)`,
		id, status, actor); err != nil {
		serverError(w, err)
		return
	}
	if err := tx.Commit(ctx); err != nil {
		serverError(w, err)
		return
	}
	a.audit(ctx, actor, "create", "branch", id, strv(in.Name))
	b, err := scanBranch(a.db.QueryRow(ctx, branchSelect+`WHERE id = $1`, id))
	if err != nil {
		serverError(w, err)
		return
	}
	writeJSON(w, http.StatusCreated, b)
}

func (a *App) handleUpdateBranch(w http.ResponseWriter, r *http.Request) {
	id, err := pathID(r, "id")
	if err != nil {
		writeAPIError(w, err)
		return
	}
	var in branchInput
	if !decodeJSON(w, r, &in) {
		return
	}
	if in.Status != nil {
		writeError(w, http.StatusUnprocessableEntity, "validation_error", "Holat /status endpointi orqali o'zgartiriladi", nil)
		return
	}
	if (in.Lat == nil) != (in.Lng == nil) {
		writeError(w, http.StatusUnprocessableEntity, "validation_error", "lat va lng birga yuborilishi kerak", nil)
		return
	}
	if in.Lat != nil && !a.inZone(point{Lat: *in.Lat, Lng: *in.Lng}) {
		writeError(w, http.StatusUnprocessableEntity, "validation_error", "Koordinata Toshkent hududidan tashqarida", nil)
		return
	}
	sets := []string{}
	args := []any{id}
	add := func(col string, v any) {
		args = append(args, v)
		sets = append(sets, fmt.Sprintf("%s = $%d", col, len(args)))
	}
	if in.Code != nil {
		add("code", strv(in.Code))
	}
	if in.Name != nil {
		add("name", strv(in.Name))
	}
	if in.District != nil {
		add("district", strv(in.District))
	}
	if in.Address != nil {
		add("address", strv(in.Address))
	}
	if in.Lat != nil {
		add("lat", *in.Lat)
		add("lng", *in.Lng)
	}
	if in.Is247 != nil {
		add("is_24_7", *in.Is247)
	}
	if in.Phone != nil {
		phone, ok := branchPhone(in.Phone)
		if !ok {
			writeError(w, http.StatusUnprocessableEntity, "validation_error", "Telefon +998XXXXXXXXX ko'rinishida bo'lishi kerak", map[string]any{"field": "phone"})
			return
		}
		add("phone", phone)
	}
	if in.Hours != nil {
		add("hours", strv(in.Hours))
	}
	if len(sets) == 0 {
		writeError(w, http.StatusUnprocessableEntity, "validation_error", "O'zgartirish uchun maydon yo'q", nil)
		return
	}
	ctx := r.Context()
	tag, err := a.db.Exec(ctx, "UPDATE branches SET "+strings.Join(sets, ", ")+" WHERE id = $1", args...)
	if err != nil {
		if isUniqueViolation(err) {
			writeError(w, http.StatusConflict, "conflict", "Bu filial kodi allaqachon mavjud", nil)
			return
		}
		serverError(w, err)
		return
	}
	if tag.RowsAffected() == 0 {
		writeError(w, http.StatusNotFound, "not_found", "Filial topilmadi", nil)
		return
	}
	a.audit(ctx, actorOf(claimsFrom(r)), "update", "branch", id, changedFields(sets))
	b, err := scanBranch(a.db.QueryRow(ctx, branchSelect+`WHERE id = $1`, id))
	if err != nil {
		serverError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, b)
}

// handleBranchStatus — yopish, qayta ochish, arxivlash, qayta faollashtirish. Tarix o'chirilmaydi.
func (a *App) handleBranchStatus(w http.ResponseWriter, r *http.Request) {
	id, err := pathID(r, "id")
	if err != nil {
		writeAPIError(w, err)
		return
	}
	var in struct {
		Status string `json:"status"`
		Reason string `json:"reason"`
	}
	if !decodeJSON(w, r, &in) {
		return
	}
	to := strings.TrimSpace(in.Status)
	ctx := r.Context()
	actor := actorOf(claimsFrom(r))
	tx, err := a.db.Begin(ctx)
	if err != nil {
		serverError(w, err)
		return
	}
	defer tx.Rollback(ctx)
	var from string
	if err := tx.QueryRow(ctx, `SELECT status FROM branches WHERE id = $1 FOR UPDATE`, id).Scan(&from); err != nil {
		notFoundOr500(w, err, "Filial topilmadi")
		return
	}
	allowed := false
	for _, s := range branchTransitions[from] {
		if s == to {
			allowed = true
			break
		}
	}
	if !allowed {
		writeError(w, http.StatusConflict, "invalid_status_transition", fmt.Sprintf("%s → %s o'tishiga ruxsat yo'q", from, to),
			map[string]any{"from": from, "to": to, "allowed": branchTransitions[from]})
		return
	}
	var open, stock int64
	if err := tx.QueryRow(ctx, `SELECT
			(SELECT COUNT(*) FROM orders WHERE branch_id = $1 AND status IN ('awaiting_payment', 'confirmed', 'picking', 'ready', 'in_transit', 'failed')),
			COALESCE((SELECT SUM(on_hand) FROM stock_balances WHERE branch_id = $1), 0)`, id).Scan(&open, &stock); err != nil {
		serverError(w, err)
		return
	}
	if to == "archived" {
		if open > 0 {
			writeError(w, http.StatusConflict, "branch_has_open_orders", "Filialda ochiq buyurtmalar bor — avval yakunlang yoki boshqa filialga o'tkazing",
				map[string]any{"open_orders": open})
			return
		}
		if stock > 0 {
			writeError(w, http.StatusConflict, "branch_has_stock", "Filialda qoldiq bor — avval transfer yoki hisobdan chiqarish kerak",
				map[string]any{"stock_units": stock})
			return
		}
	}
	if _, err := tx.Exec(ctx, `UPDATE branches SET status = $2, archived_at = CASE WHEN $2 = 'archived' THEN now() ELSE NULL END WHERE id = $1`, id, to); err != nil {
		serverError(w, err)
		return
	}
	if _, err := tx.Exec(ctx, `INSERT INTO branch_status_history(branch_id, from_status, to_status, reason, changed_by) VALUES ($1, $2, $3, $4, $5)`,
		id, from, to, strings.TrimSpace(in.Reason), actor); err != nil {
		serverError(w, err)
		return
	}
	if err := tx.Commit(ctx); err != nil {
		serverError(w, err)
		return
	}
	a.audit(ctx, actor, "status:"+to, "branch", id, in.Reason)
	b, err := scanBranch(a.db.QueryRow(ctx, branchSelect+`WHERE id = $1`, id))
	if err != nil {
		serverError(w, err)
		return
	}
	resp := map[string]any{"branch": b, "open_orders": open}
	if to == "closed_temp" && open > 0 {
		resp["warning"] = "Yangi buyurtmalar qabul qilinmaydi; mavjud ochiq buyurtmalarni yakunlang yoki o'tkazing"
	}
	writeJSON(w, http.StatusOK, resp)
}

// --- Ombor ---

func (a *App) handleAdminStock(w http.ResponseWriter, r *http.Request) {
	c := claimsFrom(r)
	ctx := r.Context()
	branch, err := scopeBranch(c, queryInt64(r, "branch_id"))
	if err != nil {
		writeAPIError(w, err)
		return
	}
	if branch == 0 {
		writeError(w, http.StatusUnprocessableEntity, "validation_error", "branch_id kerak", nil)
		return
	}
	q := strings.TrimSpace(r.URL.Query().Get("q"))
	expiringOnly := r.URL.Query().Get("expiring") == "true"
	lowOnly := r.URL.Query().Get("low") == "true" // A07: «Kam qoldiq» filtri
	warn := a.settingInt(ctx, "expiry_warning_days", 60)
	lowUnits := a.settingInt(ctx, "low_stock_units", 5)
	rows, err := a.db.Query(ctx, `SELECT p.id, p.sku, p.name, p.units_per_pack, b.id, b.series, to_char(b.expiry_date, 'YYYY-MM-DD'), b.status,
			sb.on_hand, sb.reserved, (b.expiry_date - CURRENT_DATE)
		FROM stock_balances sb JOIN batches b ON b.id = sb.batch_id JOIN products p ON p.id = b.product_id
		WHERE sb.branch_id = $1 AND ($2 = '' OR lower(p.name) LIKE '%' || lower($2) || '%' OR p.sku = $2 OR (p.barcode <> '' AND p.barcode = $2))
		  AND (NOT $3 OR b.expiry_date <= CURRENT_DATE + $4::int)
		  AND (NOT $5 OR sb.on_hand - sb.reserved < $6)
		ORDER BY p.name, b.expiry_date LIMIT 2000`, branch, q, expiringOnly, warn, lowOnly, lowUnits)
	if err != nil {
		serverError(w, err)
		return
	}
	defer rows.Close()
	type row struct {
		ProductID    int64  `json:"product_id"`
		SKU          string `json:"sku"`
		Name         string `json:"name"`
		UnitsPerPack int    `json:"units_per_pack"`
		BatchID      int64  `json:"batch_id"`
		Series       string `json:"series"`
		ExpiryDate   string `json:"expiry_date"`
		BatchStatus  string `json:"batch_status"`
		OnHand       int    `json:"on_hand_units"`
		Reserved     int    `json:"reserved_units"`
		Available    int    `json:"available_units"`
		DaysToExpiry int    `json:"days_to_expiry"`
		ExpiringSoon bool   `json:"expiring_soon"`
	}
	items := []row{}
	for rows.Next() {
		var x row
		if err := rows.Scan(&x.ProductID, &x.SKU, &x.Name, &x.UnitsPerPack, &x.BatchID, &x.Series, &x.ExpiryDate, &x.BatchStatus,
			&x.OnHand, &x.Reserved, &x.DaysToExpiry); err != nil {
			serverError(w, err)
			return
		}
		x.Available = x.OnHand - x.Reserved
		x.ExpiringSoon = int64(x.DaysToExpiry) <= warn
		items = append(items, x)
	}
	if err := rows.Err(); err != nil {
		serverError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"branch_id": branch, "items": items, "count": len(items)})
}

// handleGoodsReceipt — distribyutordan kirim: partiya (seriya) va yaroqlilik muddati bilan (BUS-04).
func (a *App) handleGoodsReceipt(w http.ResponseWriter, r *http.Request) {
	c := claimsFrom(r)
	var in struct {
		BranchID   int64  `json:"branch_id"`
		ProductID  int64  `json:"product_id"`
		Series     string `json:"series"`
		ExpiryDate string `json:"expiry_date"`
		Packs      int    `json:"packs"`
	}
	if !decodeJSON(w, r, &in) {
		return
	}
	branch, err := scopeBranch(c, in.BranchID)
	if err != nil {
		writeAPIError(w, err)
		return
	}
	series := strings.TrimSpace(in.Series)
	exp, perr := time.Parse("2006-01-02", strings.TrimSpace(in.ExpiryDate))
	if branch == 0 || in.ProductID <= 0 || series == "" || perr != nil || in.Packs <= 0 {
		writeError(w, http.StatusUnprocessableEntity, "validation_error", "branch_id, product_id, series, expiry_date (YYYY-MM-DD) va packs (> 0) majburiy", nil)
		return
	}
	if !exp.After(time.Now()) {
		writeError(w, http.StatusUnprocessableEntity, "expired_batch", "Muddati o'tgan partiya qabul qilinmaydi", nil)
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
	var upp int
	if err := tx.QueryRow(ctx, `SELECT units_per_pack FROM products WHERE id = $1`, in.ProductID).Scan(&upp); err != nil {
		notFoundOr500(w, err, "Mahsulot topilmadi")
		return
	}
	var batchID int64
	var existingExp time.Time
	err = tx.QueryRow(ctx, `SELECT id, expiry_date FROM batches WHERE product_id = $1 AND series = $2`, in.ProductID, series).Scan(&batchID, &existingExp)
	switch {
	case errors.Is(err, pgx.ErrNoRows):
		if err := tx.QueryRow(ctx, `INSERT INTO batches(product_id, series, expiry_date) VALUES ($1, $2, $3) RETURNING id`,
			in.ProductID, series, exp).Scan(&batchID); err != nil {
			serverError(w, err)
			return
		}
	case err != nil:
		serverError(w, err)
		return
	default:
		if existingExp.Format("2006-01-02") != exp.Format("2006-01-02") {
			writeError(w, http.StatusConflict, "batch_conflict", "Bu seriya boshqa yaroqlilik muddati bilan allaqachon mavjud",
				map[string]any{"existing_expiry": existingExp.Format("2006-01-02")})
			return
		}
	}
	units := in.Packs * upp
	if _, err := tx.Exec(ctx, `INSERT INTO stock_balances(branch_id, batch_id, on_hand) VALUES ($1, $2, $3)
		ON CONFLICT (branch_id, batch_id) DO UPDATE SET on_hand = stock_balances.on_hand + EXCLUDED.on_hand`, branch, batchID, units); err != nil {
		serverError(w, err)
		return
	}
	if _, err := tx.Exec(ctx, `INSERT INTO stock_movements(branch_id, batch_id, qty, type, ref_type, created_by) VALUES ($1, $2, $3, 'receipt', 'goods_receipt', $4)`,
		branch, batchID, units, actor); err != nil {
		serverError(w, err)
		return
	}
	if err := tx.Commit(ctx); err != nil {
		serverError(w, err)
		return
	}
	a.audit(ctx, actor, "receipt", "batch", batchID, fmt.Sprintf("filial %d, %d qadoq", branch, in.Packs))
	writeJSON(w, http.StatusCreated, map[string]any{
		"branch_id": branch, "product_id": in.ProductID, "batch_id": batchID, "series": series,
		"expiry_date": exp.Format("2006-01-02"), "received_packs": in.Packs, "received_units": units,
	})
}

// --- Buyurtmalar (admin) ---

func (a *App) handleAdminOrders(w http.ResponseWriter, r *http.Request) {
	c := claimsFrom(r)
	branch, err := scopeBranch(c, queryInt64(r, "branch_id"))
	if err != nil {
		writeAPIError(w, err)
		return
	}
	status := strings.TrimSpace(r.URL.Query().Get("status"))
	limit := queryInt(r, "limit", 100)
	if limit < 1 || limit > 500 {
		limit = 100
	}
	rows, err := a.db.Query(r.Context(), `SELECT o.id, o.number, o.status, o.fulfillment, o.payment_method, o.payment_status, o.total,
			o.created_at, o.auto_demo, b.id, b.code, b.name, cu.phone, cu.name,
			(SELECT COUNT(*) FROM order_items oi WHERE oi.order_id = o.id)
		FROM orders o JOIN branches b ON b.id = o.branch_id JOIN customers cu ON cu.id = o.customer_id
		WHERE ($1::bigint = 0 OR o.branch_id = $1::bigint) AND ($2 = '' OR o.status = $2)
		ORDER BY o.created_at DESC LIMIT $3`, branch, status, limit)
	if err != nil {
		serverError(w, err)
		return
	}
	defer rows.Close()
	type row struct {
		ID            int64     `json:"id"`
		Number        string    `json:"number"`
		Status        string    `json:"status"`
		Fulfillment   string    `json:"fulfillment"`
		PaymentMethod string    `json:"payment_method"`
		PaymentStatus string    `json:"payment_status"`
		Total         int64     `json:"total"`
		CreatedAt     time.Time `json:"created_at"`
		AutoDemo      bool      `json:"auto_demo"`
		BranchID      int64     `json:"branch_id"`
		BranchCode    string    `json:"branch_code"`
		BranchName    string    `json:"branch_name"`
		CustomerPhone string    `json:"customer_phone"`
		CustomerName  string    `json:"customer_name"`
		ItemsCount    int64     `json:"items_count"`
	}
	items := []row{}
	for rows.Next() {
		var x row
		if err := rows.Scan(&x.ID, &x.Number, &x.Status, &x.Fulfillment, &x.PaymentMethod, &x.PaymentStatus, &x.Total, &x.CreatedAt, &x.AutoDemo,
			&x.BranchID, &x.BranchCode, &x.BranchName, &x.CustomerPhone, &x.CustomerName, &x.ItemsCount); err != nil {
			serverError(w, err)
			return
		}
		items = append(items, x)
	}
	if err := rows.Err(); err != nil {
		serverError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"items": items, "count": len(items)})
}

func (a *App) staffOrder(w http.ResponseWriter, r *http.Request) (*orderDTO, bool) {
	c := claimsFrom(r)
	id, err := pathID(r, "id")
	if err != nil {
		writeAPIError(w, err)
		return nil, false
	}
	o, err := a.loadOrder(r.Context(), id)
	if err != nil {
		notFoundOr500(w, err, "Buyurtma topilmadi")
		return nil, false
	}
	if c.Role == "branch_staff" && o.Branch.ID != c.BranchID {
		writeError(w, http.StatusNotFound, "not_found", "Buyurtma topilmadi", nil)
		return nil, false
	}
	if err := a.attachBatches(r.Context(), o); err != nil {
		serverError(w, err)
		return nil, false
	}
	return o, true
}

// attachBatches — BE-35: har bir qatorga band qilingan/sarflangan partiyalar (bekor qilinganlari emas), muddat bo'yicha.
func (a *App) attachBatches(ctx context.Context, o *orderDTO) error {
	rows, err := a.db.Query(ctx, `SELECT r.order_item_id, b.series, to_char(b.expiry_date, 'YYYY-MM-DD'), SUM(r.qty)::int
		FROM reservations r JOIN batches b ON b.id = r.batch_id
		WHERE r.order_id = $1 AND r.status <> 'released'
		GROUP BY r.order_item_id, b.series, b.expiry_date ORDER BY b.expiry_date, b.series`, o.ID)
	if err != nil {
		return err
	}
	defer rows.Close()
	byItem := map[int64][]itemBatchDTO{}
	for rows.Next() {
		var item int64
		var x itemBatchDTO
		if err := rows.Scan(&item, &x.Series, &x.ExpiryDate, &x.Qty); err != nil {
			return err
		}
		byItem[item] = append(byItem[item], x)
	}
	if err := rows.Err(); err != nil {
		return err
	}
	for i := range o.Items {
		o.Items[i].Batches = byItem[o.Items[i].itemID]
	}
	return nil
}

func (a *App) handleAdminOrder(w http.ResponseWriter, r *http.Request) {
	if o, ok := a.staffOrder(w, r); ok {
		stripCodes(o) // xodim kodni mijozdan so'raydi (BE-26)
		writeJSON(w, http.StatusOK, o)
	}
}

func (a *App) handleAdminOrderStatus(w http.ResponseWriter, r *http.Request) {
	o, ok := a.staffOrder(w, r)
	if !ok {
		return
	}
	var in struct {
		Status string `json:"status"`
		Note   string `json:"note"`
	}
	if !decodeJSON(w, r, &in) {
		return
	}
	ctx := r.Context()
	actor := actorOf(claimsFrom(r))
	note := strings.TrimSpace(in.Note)
	if note == "" {
		note = "Xodim tomonidan o'zgartirildi"
	}
	if err := a.transition(ctx, o.ID, strings.TrimSpace(in.Status), note, actor); err != nil {
		writeAPIError(w, err)
		return
	}
	a.writeStaffOrder(w, ctx, o.ID) // BE-35: javobda olish/topshirish kodlari ko'rsatilmaydi (BE-26 bilan bir xil)
}

func (a *App) handleAudit(w http.ResponseWriter, r *http.Request) {
	rows, err := a.db.Query(r.Context(), `SELECT id, actor, action, entity, entity_id, details, created_at FROM audit_log ORDER BY id DESC LIMIT 200`)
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
		Details   string    `json:"details"`
		CreatedAt time.Time `json:"created_at"`
	}
	items := []row{}
	for rows.Next() {
		var x row
		if err := rows.Scan(&x.ID, &x.Actor, &x.Action, &x.Entity, &x.EntityID, &x.Details, &x.CreatedAt); err != nil {
			serverError(w, err)
			return
		}
		items = append(items, x)
	}
	if err := rows.Err(); err != nil {
		serverError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"items": items})
}
