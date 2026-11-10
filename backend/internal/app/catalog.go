package app

import (
	"context"
	"math"
	"net/http"
	"sort"
	"strings"
)

type productDTO struct {
	ID                 int64  `json:"id"`
	SKU                string `json:"sku"`
	Barcode            string `json:"barcode"` // BE-36
	Name               string `json:"name"`
	NameRu             string `json:"name_ru"`
	INN                string `json:"inn"`
	Form               string `json:"form"`
	Manufacturer       string `json:"manufacturer"`
	CategoryID         int64  `json:"category_id"`
	CategorySlug       string `json:"category_slug"`
	IsRx               bool   `json:"is_rx"`
	PackPrice          int64  `json:"pack_price"`
	UnitsPerPack       int    `json:"units_per_pack"`
	UnitPrice          int64  `json:"unit_price"`
	UnitNameUz         string `json:"unit_name_uz"`
	UnitNameRu         string `json:"unit_name_ru"`
	PartialSaleAllowed bool   `json:"partial_sale_allowed"`
	ColdChain          bool   `json:"cold_chain"`
	Active             bool   `json:"active"`
	AvailableUnits     int64  `json:"available_units"`
	InStock            bool   `json:"in_stock"`
	// Figma (S01, S03, S13) uchun qo'shimcha maydonlar
	Brand             string `json:"brand"`
	Country           string `json:"country"`
	IsHit             bool   `json:"is_hit"`
	IsNew             bool   `json:"is_new"`
	OldPrice          *int64 `json:"old_price"`
	DiscountPercent   int    `json:"discount_percent"`
	ImageURL          string `json:"image_url"`
	DeliveryAllowed   bool   `json:"delivery_allowed"`
	AvailableInBranch *int64 `json:"available_in_branch,omitempty"`
	IsFavorite        *bool  `json:"is_favorite,omitempty"`
}

// mavjud qoldiq = on_hand − reserved; faqat yaroqli partiyalar va faol filiallar (BUS-05, BUS-06)
const productSelect = `SELECT p.id, p.sku, p.barcode, p.name, p.name_ru, p.inn, p.form, p.manufacturer, p.category_id, c.slug, p.is_rx,
	p.pack_price, p.units_per_pack, p.unit_name_uz, p.unit_name_ru, p.partial_sale_allowed, p.cold_chain, p.active,
	COALESCE((SELECT SUM(sb.on_hand - sb.reserved) FROM stock_balances sb
		JOIN batches b ON b.id = sb.batch_id JOIN branches br ON br.id = sb.branch_id
		WHERE b.product_id = p.id AND b.status = 'available' AND b.expiry_date > CURRENT_DATE AND br.status = 'active'), 0),
	p.brand, p.country, p.is_hit, p.image_url, (p.created_at >= now() - interval '30 days'),
	(SELECT ph.old_price FROM price_history ph WHERE ph.product_id = p.id AND ph.new_price = p.pack_price
		AND ph.old_price > ph.new_price AND ph.changed_at >= now() - interval '30 days' ORDER BY ph.changed_at DESC LIMIT 1)
	FROM products p JOIN categories c ON c.id = p.category_id `

type scanner interface {
	Scan(dest ...any) error
}

func scanProduct(s scanner) (productDTO, error) {
	var p productDTO
	err := s.Scan(&p.ID, &p.SKU, &p.Barcode, &p.Name, &p.NameRu, &p.INN, &p.Form, &p.Manufacturer, &p.CategoryID, &p.CategorySlug, &p.IsRx,
		&p.PackPrice, &p.UnitsPerPack, &p.UnitNameUz, &p.UnitNameRu, &p.PartialSaleAllowed, &p.ColdChain, &p.Active, &p.AvailableUnits,
		&p.Brand, &p.Country, &p.IsHit, &p.ImageURL, &p.IsNew, &p.OldPrice)
	if err != nil {
		return p, err
	}
	p.UnitPrice = unitPrice(p.PackPrice, p.UnitsPerPack)
	p.InStock = p.AvailableUnits > 0
	if p.OldPrice != nil && *p.OldPrice > p.PackPrice {
		p.DiscountPercent = int(math.Round(float64(*p.OldPrice-p.PackPrice) * 100 / float64(*p.OldPrice)))
	}
	p.DeliveryAllowed = !p.IsRx && !p.ColdChain // D-57 va sovuq zanjir: kuryer bilan faqat retseptsiz, oddiy dorilar
	return p, nil
}

// unitPrice — bo'lib sotishda birlik narxi: qadoq narxi ÷ birliklar soni, 100 so'mgacha yuqoriga yaxlitlanadi.
func unitPrice(packPrice int64, upp int) int64 {
	if upp <= 1 {
		return packPrice
	}
	per := float64(packPrice) / float64(upp)
	return int64(math.Ceil(per/100.0)) * 100
}

func (a *App) handleCategories(w http.ResponseWriter, r *http.Request) {
	rows, err := a.db.Query(r.Context(), `SELECT c.id, c.slug, c.name_uz, c.name_ru, COUNT(p.id)
		FROM categories c LEFT JOIN products p ON p.category_id = c.id AND p.active
		GROUP BY c.id ORDER BY c.sort`)
	if err != nil {
		serverError(w, err)
		return
	}
	defer rows.Close()
	type category struct {
		ID       int64  `json:"id"`
		Slug     string `json:"slug"`
		NameUz   string `json:"name_uz"`
		NameRu   string `json:"name_ru"`
		Products int64  `json:"products"`
	}
	items := []category{}
	for rows.Next() {
		var c category
		if err := rows.Scan(&c.ID, &c.Slug, &c.NameUz, &c.NameRu, &c.Products); err != nil {
			serverError(w, err)
			return
		}
		items = append(items, c)
	}
	if err := rows.Err(); err != nil {
		serverError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"items": items})
}

// handleProducts — qidiruv: nomi (uz/ru), xalqaro nomi; xatoga chidamli (pg_trgm), toifa va Rx/OTC filtrlari.
func (a *App) handleProducts(w http.ResponseWriter, r *http.Request) {
	q := strings.TrimSpace(r.URL.Query().Get("q"))
	cat := strings.TrimSpace(r.URL.Query().Get("category"))
	rx := strings.ToLower(strings.TrimSpace(r.URL.Query().Get("rx")))
	limit := queryInt(r, "limit", 50)
	if limit < 1 || limit > 200 {
		limit = 50
	}
	offset := queryInt(r, "offset", 0)
	if offset < 0 {
		offset = 0
	}
	rows, err := a.db.Query(r.Context(), productSelect+`
		WHERE p.active
		  AND ($1 = '' OR lower(p.name) LIKE '%' || lower($1) || '%' OR lower(p.name_ru) LIKE '%' || lower($1) || '%'
		       OR lower(p.inn) LIKE '%' || lower($1) || '%'
		       OR similarity(lower(p.name), lower($1)) > 0.25 OR similarity(lower(p.name_ru), lower($1)) > 0.25)
		  AND ($2 = '' OR c.slug = $2)
		  AND ($3 = '' OR ($3 = 'rx' AND p.is_rx) OR ($3 = 'otc' AND NOT p.is_rx))
		ORDER BY CASE WHEN $1 = '' THEN 0 ELSE GREATEST(similarity(lower(p.name), lower($1)), similarity(lower(p.name_ru), lower($1))) END DESC, p.name
		LIMIT $4 OFFSET $5`, q, cat, rx, limit, offset)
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
	writeJSON(w, http.StatusOK, map[string]any{"items": items, "count": len(items), "limit": limit, "offset": offset})
}

func (a *App) handleProduct(w http.ResponseWriter, r *http.Request) {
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
	analogs, err := a.analogs(ctx, p.INN, p.ID)
	if err != nil {
		serverError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"product": p, "analogs": analogs})
}

// analogs — xalqaro nomi (INN) bir xil boshqa dorilar (BUS: analog taklif qilish).
func (a *App) analogs(ctx context.Context, inn string, exclude int64) ([]productDTO, error) {
	out := []productDTO{}
	if strings.TrimSpace(inn) == "" {
		return out, nil
	}
	rows, err := a.db.Query(ctx, productSelect+` WHERE p.active AND p.inn = $1 AND p.id <> $2 ORDER BY p.pack_price LIMIT 10`, inn, exclude)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	for rows.Next() {
		p, err := scanProduct(rows)
		if err != nil {
			return nil, err
		}
		out = append(out, p)
	}
	return out, rows.Err()
}

type branchDTO struct {
	ID         int64    `json:"id"`
	Code       string   `json:"code"`
	Name       string   `json:"name"`
	District   string   `json:"district"`
	Address    string   `json:"address"`
	Lat        float64  `json:"lat"`
	Lng        float64  `json:"lng"`
	Status     string   `json:"status"`
	Is247      bool     `json:"is_24_7"`
	Phone      string   `json:"phone"` // BE-35
	Hours      string   `json:"hours"` // BE-35: is_24_7 = false bo'lsa, masalan "08:00–22:00"
	DistanceKm *float64 `json:"distance_km,omitempty"`
	Available  *int64   `json:"available_units,omitempty"`
}

const branchSelect = `SELECT id, code, name, district, address, lat, lng, status, is_24_7, phone, hours FROM branches `

func scanBranch(s scanner) (branchDTO, error) {
	var b branchDTO
	err := s.Scan(&b.ID, &b.Code, &b.Name, &b.District, &b.Address, &b.Lat, &b.Lng, &b.Status, &b.Is247, &b.Phone, &b.Hours)
	return b, err
}

func (a *App) activeBranches(ctx context.Context) ([]branchDTO, error) {
	rows, err := a.db.Query(ctx, branchSelect+`WHERE status = 'active' ORDER BY code`)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := []branchDTO{}
	for rows.Next() {
		b, err := scanBranch(rows)
		if err != nil {
			return nil, err
		}
		out = append(out, b)
	}
	return out, rows.Err()
}

func refPoint(r *http.Request) (point, bool) {
	lat, ok1 := queryFloat(r, "lat")
	lng, ok2 := queryFloat(r, "lng")
	return point{Lat: lat, Lng: lng}, ok1 && ok2
}

func sortByDistance(list []branchDTO, ref point) {
	for i := range list {
		d := round1(haversineKm(ref, point{Lat: list[i].Lat, Lng: list[i].Lng}))
		list[i].DistanceKm = &d
	}
	sort.SliceStable(list, func(i, j int) bool { return *list[i].DistanceKm < *list[j].DistanceKm })
}

// handleBranches — faol filiallar; lat/lng berilsa masofa bo'yicha (GPS bo'yicha eng yaqini birinchi).
func (a *App) handleBranches(w http.ResponseWriter, r *http.Request) {
	list, err := a.activeBranches(r.Context())
	if err != nil {
		serverError(w, err)
		return
	}
	if ref, ok := refPoint(r); ok {
		sortByDistance(list, ref)
	}
	writeJSON(w, http.StatusOK, map[string]any{"items": list})
}

// handleAvailability — mahsulot qaysi filialda qancha bor.
func (a *App) handleAvailability(w http.ResponseWriter, r *http.Request) {
	id, err := pathID(r, "id")
	if err != nil {
		writeAPIError(w, err)
		return
	}
	rows, err := a.db.Query(r.Context(), `SELECT br.id, br.code, br.name, br.district, br.address, br.lat, br.lng, br.status, br.is_24_7,
			COALESCE(x.available, 0)
		FROM branches br
		LEFT JOIN (SELECT sb.branch_id, SUM(sb.on_hand - sb.reserved) AS available
			FROM stock_balances sb JOIN batches b ON b.id = sb.batch_id
			WHERE b.product_id = $1 AND b.status = 'available' AND b.expiry_date > CURRENT_DATE
			GROUP BY sb.branch_id) x ON x.branch_id = br.id
		WHERE br.status = 'active' ORDER BY br.code`, id)
	if err != nil {
		serverError(w, err)
		return
	}
	defer rows.Close()
	list := []branchDTO{}
	for rows.Next() {
		var b branchDTO
		var avail int64
		if err := rows.Scan(&b.ID, &b.Code, &b.Name, &b.District, &b.Address, &b.Lat, &b.Lng, &b.Status, &b.Is247, &avail); err != nil {
			serverError(w, err)
			return
		}
		v := avail
		b.Available = &v
		list = append(list, b)
	}
	if err := rows.Err(); err != nil {
		serverError(w, err)
		return
	}
	if ref, ok := refPoint(r); ok {
		sortByDistance(list, ref)
	}
	writeJSON(w, http.StatusOK, map[string]any{"product_id": id, "items": list})
}
