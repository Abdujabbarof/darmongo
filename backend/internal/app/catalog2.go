package app

// Katalog v2 — Figma dizayni (v3.2) ekranlariga 1:1 mos API: S01–S14, S28–S29, S37–S38, M1, M2.

import (
	"context"
	"fmt"
	"net/http"
	"sort"
	"strconv"
	"strings"
	"time"
)

// ------------------------------------------------------------------ toifalar daraxti (S02, M1)

type categoryNode struct {
	ID       int64           `json:"id"`
	Slug     string          `json:"slug"`
	NameUz   string          `json:"name_uz"`
	NameRu   string          `json:"name_ru"`
	ParentID *int64          `json:"parent_id"`
	Products int64           `json:"products"`
	Children []*categoryNode `json:"children"`
}

func (a *App) handleCategoryTree(w http.ResponseWriter, r *http.Request) {
	rows, err := a.db.Query(r.Context(), `SELECT c.id, c.slug, c.name_uz, c.name_ru, c.parent_id, COUNT(p.id)
		FROM categories c LEFT JOIN products p ON p.category_id = c.id AND p.active
		GROUP BY c.id ORDER BY c.sort, c.id`)
	if err != nil {
		serverError(w, err)
		return
	}
	defer rows.Close()
	all := []*categoryNode{}
	byID := map[int64]*categoryNode{}
	for rows.Next() {
		n := &categoryNode{Children: []*categoryNode{}}
		if err := rows.Scan(&n.ID, &n.Slug, &n.NameUz, &n.NameRu, &n.ParentID, &n.Products); err != nil {
			serverError(w, err)
			return
		}
		all = append(all, n)
		byID[n.ID] = n
	}
	if err := rows.Err(); err != nil {
		serverError(w, err)
		return
	}
	roots := []*categoryNode{}
	for _, n := range all {
		if n.ParentID != nil {
			if parent, ok := byID[*n.ParentID]; ok {
				parent.Children = append(parent.Children, n)
				continue
			}
		}
		roots = append(roots, n)
	}
	for _, n := range roots { // yuqori darajadagi son — o'zi va ichki toifalar yig'indisi
		for _, ch := range n.Children {
			n.Products += ch.Products
		}
	}
	writeJSON(w, http.StatusOK, map[string]any{"items": roots})
}

// ------------------------------------------------------------------ mahsulotlar ro'yxati: filtrlar, saralash, facet'lar (S03–S12)

type sqlWhere struct {
	conds []string
	args  []any
}

// add — shartdagi har bir «?» navbatdagi $n bilan almashtiriladi.
func (b *sqlWhere) add(cond string, vals ...any) {
	var sb strings.Builder
	vi := 0
	for _, ch := range cond {
		if ch == '?' && vi < len(vals) {
			b.args = append(b.args, vals[vi])
			vi++
			sb.WriteString("$" + strconv.Itoa(len(b.args)))
			continue
		}
		sb.WriteRune(ch)
	}
	b.conds = append(b.conds, sb.String())
}

func (b *sqlWhere) sql() string {
	if len(b.conds) == 0 {
		return " WHERE TRUE "
	}
	return " WHERE " + strings.Join(b.conds, " AND ") + " "
}

func (b *sqlWhere) next() string { return "$" + strconv.Itoa(len(b.args)+1) }

func splitList(v string) []string {
	out := []string{}
	for _, s := range strings.Split(v, ",") {
		if s = strings.TrimSpace(s); s != "" {
			out = append(out, s)
		}
	}
	return out
}

// productFilter — /products va /admin/products uchun umumiy filtr.
// Qaytaradi: WHERE sharti, ORDER BY ifodasi va faqat ORDER BY uchun kerak bo'lgan argumentlar (WHERE argumentlaridan keyin keladi).
func productFilter(r *http.Request, onlyActive bool) (*sqlWhere, string, []any) {
	qv := r.URL.Query()
	b := &sqlWhere{}
	if onlyActive {
		b.add("p.active")
	}
	q := trimmed(qv.Get("q"))
	if q != "" {
		b.add(`(lower(p.name) LIKE '%' || lower(?) || '%' OR lower(p.name_ru) LIKE '%' || lower(?) || '%' OR lower(p.inn) LIKE '%' || lower(?) || '%'
			OR p.sku = ? OR (p.barcode <> '' AND p.barcode = ?) OR similarity(lower(p.name), lower(?)) > 0.25 OR similarity(lower(p.name_ru), lower(?)) > 0.25)`, q, q, q, q, q, q, q)
	}
	// BE-36: aniq shtrix-kod (USB skaner) — faqat shu kodli mahsulot
	if v := trimmed(qv.Get("barcode")); v != "" {
		b.add("p.barcode = ?", v)
	}
	if v := trimmed(qv.Get("category")); v != "" {
		b.add("(c.slug = ? OR c.parent_id = (SELECT id FROM categories WHERE slug = ?))", v, v)
	}
	// BE-31: brend — vergul bilan ro'yxat (form, country kabi)
	if v := splitList(qv.Get("brand")); len(v) > 0 {
		b.add("p.brand = ANY(?)", v)
	}
	// BE-32: aniq mahsulotlar (savat, S15) — ids=1,5,9 (ko'pi bilan 200 ta)
	if raw := splitList(qv.Get("ids")); len(raw) > 0 {
		ids := make([]int64, 0, len(raw))
		for _, s := range raw {
			if n, err := strconv.ParseInt(s, 10, 64); err == nil && n > 0 && len(ids) < 200 {
				ids = append(ids, n)
			}
		}
		b.add("p.id = ANY(?)", ids)
	}
	if v := trimmed(qv.Get("manufacturer")); v != "" {
		b.add("p.manufacturer = ?", v)
	}
	if v := splitList(qv.Get("form")); len(v) > 0 {
		b.add("p.form = ANY(?)", v)
	}
	if v := trimmed(qv.Get("inn")); v != "" {
		b.add("p.inn = ?", v)
	}
	if v := splitList(qv.Get("country")); len(v) > 0 {
		b.add("p.country = ANY(?)", v)
	}
	if v := trimmed(qv.Get("letter")); v != "" {
		b.add("upper(left(p.name, 1)) = upper(?)", v)
	}
	if v := splitList(qv.Get("tag")); len(v) > 0 {
		b.add("EXISTS (SELECT 1 FROM product_tags pt JOIN tags t ON t.id = pt.tag_id WHERE pt.product_id = p.id AND t.slug = ANY(?))", v)
	}
	switch strings.ToLower(trimmed(qv.Get("rx"))) {
	case "rx":
		b.add("p.is_rx")
	case "otc":
		b.add("NOT p.is_rx")
	}
	if qv.Get("partial") == "true" {
		b.add("p.partial_sale_allowed")
	}
	if qv.Get("delivery") == "true" {
		b.add("NOT p.is_rx AND NOT p.cold_chain")
	}
	if v, ok := queryFloat(r, "price_min"); ok {
		b.add("p.pack_price >= ?", int64(v))
	}
	if v, ok := queryFloat(r, "price_max"); ok {
		b.add("p.pack_price <= ?", int64(v))
	}
	if bid := queryInt64(r, "branch_id"); bid > 0 && qv.Get("in_branch") == "true" {
		b.add(`EXISTS (SELECT 1 FROM stock_balances sb JOIN batches bt ON bt.id = sb.batch_id
			WHERE sb.branch_id = ? AND bt.product_id = p.id AND bt.status = 'available' AND bt.expiry_date > CURRENT_DATE
			AND sb.on_hand - sb.reserved > 0)`, bid)
	}
	switch trimmed(qv.Get("collection")) {
	case "hits":
		b.add("p.is_hit")
	case "new":
		b.add("p.created_at >= now() - interval '30 days'")
	case "price_drops":
		b.add(`EXISTS (SELECT 1 FROM price_history ph WHERE ph.product_id = p.id AND ph.new_price = p.pack_price
			AND ph.old_price > ph.new_price AND ph.changed_at >= now() - interval '30 days')`)
	case "partial":
		b.add("p.partial_sale_allowed")
	}
	order := "p.is_hit DESC, p.name"
	var orderArgs []any
	switch trimmed(qv.Get("sort")) {
	case "price_asc":
		order = "p.pack_price, p.name"
	case "price_desc":
		order = "p.pack_price DESC, p.name"
	case "new":
		order = "p.created_at DESC, p.name"
	case "name":
		order = "p.name"
	default:
		if q != "" {
			ph := b.next()
			orderArgs = append(orderArgs, q)
			order = "GREATEST(similarity(lower(p.name), lower(" + ph + ")), similarity(lower(p.name_ru), lower(" + ph + "))) DESC, p.name"
		}
	}
	return b, order, orderArgs
}

type facetValue struct {
	Value  string `json:"value"`
	NameRu string `json:"name_ru,omitempty"`
	Count  int64  `json:"count"`
}

func (a *App) facet(ctx context.Context, col string, b *sqlWhere) ([]facetValue, error) {
	rows, err := a.db.Query(ctx, `SELECT `+col+`, COUNT(*) FROM products p JOIN categories c ON c.id = p.category_id`+b.sql()+
		` AND `+col+` <> '' GROUP BY 1 ORDER BY 2 DESC, 1 LIMIT 40`, b.args...)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := []facetValue{}
	for rows.Next() {
		var f facetValue
		if err := rows.Scan(&f.Value, &f.Count); err != nil {
			return nil, err
		}
		out = append(out, f)
	}
	return out, rows.Err()
}

func (a *App) productFacets(ctx context.Context, b *sqlWhere) (map[string]any, error) {
	forms, err := a.facet(ctx, "p.form", b)
	if err != nil {
		return nil, err
	}
	brands, err := a.facet(ctx, "p.brand", b)
	if err != nil {
		return nil, err
	}
	countries, err := a.facet(ctx, "p.country", b)
	if err != nil {
		return nil, err
	}
	rows, err := a.db.Query(ctx, `SELECT t.slug, t.name_uz, t.name_ru, COUNT(*) FROM products p JOIN categories c ON c.id = p.category_id
		JOIN product_tags pt ON pt.product_id = p.id JOIN tags t ON t.id = pt.tag_id`+b.sql()+` GROUP BY t.id ORDER BY 4 DESC, 2`, b.args...)
	if err != nil {
		return nil, err
	}
	type tagFacet struct {
		Slug   string `json:"slug"`
		NameUz string `json:"name_uz"`
		NameRu string `json:"name_ru"`
		Count  int64  `json:"count"`
	}
	tags := []tagFacet{}
	for rows.Next() {
		var t tagFacet
		if err := rows.Scan(&t.Slug, &t.NameUz, &t.NameRu, &t.Count); err != nil {
			rows.Close()
			return nil, err
		}
		tags = append(tags, t)
	}
	rows.Close()
	var rx, otc, partial, delivery, pmin, pmax int64
	if err := a.db.QueryRow(ctx, `SELECT COUNT(*) FILTER (WHERE p.is_rx), COUNT(*) FILTER (WHERE NOT p.is_rx),
			COUNT(*) FILTER (WHERE p.partial_sale_allowed), COUNT(*) FILTER (WHERE NOT p.is_rx AND NOT p.cold_chain),
			COALESCE(MIN(p.pack_price), 0), COALESCE(MAX(p.pack_price), 0)
		FROM products p JOIN categories c ON c.id = p.category_id`+b.sql(), b.args...).Scan(&rx, &otc, &partial, &delivery, &pmin, &pmax); err != nil {
		return nil, err
	}
	return map[string]any{
		"forms": forms, "brands": brands, "countries": countries, "tags": tags,
		"rx": map[string]int64{"rx": rx, "otc": otc}, "partial_sale": partial, "delivery_allowed": delivery,
		"price": map[string]int64{"min": pmin, "max": pmax},
	}, nil
}

// decorateProducts — tanlangan filialdagi qoldiq va sevimlilar belgisini qo'shadi.
func (a *App) decorateProducts(ctx context.Context, items []productDTO, branchID, customerID int64) error {
	if len(items) == 0 {
		return nil
	}
	ids := make([]int64, len(items))
	for i := range items {
		ids[i] = items[i].ID
	}
	if branchID > 0 {
		avail := map[int64]int64{}
		rows, err := a.db.Query(ctx, `SELECT bt.product_id, COALESCE(SUM(sb.on_hand - sb.reserved), 0)
			FROM stock_balances sb JOIN batches bt ON bt.id = sb.batch_id
			WHERE sb.branch_id = $1 AND bt.product_id = ANY($2) AND bt.status = 'available' AND bt.expiry_date > CURRENT_DATE
			GROUP BY bt.product_id`, branchID, ids)
		if err != nil {
			return err
		}
		for rows.Next() {
			var pid, q int64
			if err := rows.Scan(&pid, &q); err != nil {
				rows.Close()
				return err
			}
			avail[pid] = q
		}
		rows.Close()
		for i := range items {
			v := avail[items[i].ID]
			items[i].AvailableInBranch = &v
		}
	}
	if customerID > 0 {
		fav := map[int64]bool{}
		rows, err := a.db.Query(ctx, `SELECT product_id FROM favorites WHERE customer_id = $1 AND product_id = ANY($2)`, customerID, ids)
		if err != nil {
			return err
		}
		for rows.Next() {
			var pid int64
			if err := rows.Scan(&pid); err != nil {
				rows.Close()
				return err
			}
			fav[pid] = true
		}
		rows.Close()
		for i := range items {
			v := fav[items[i].ID]
			items[i].IsFavorite = &v
		}
	}
	return nil
}

func (a *App) queryProducts(ctx context.Context, sql string, args ...any) ([]productDTO, error) {
	rows, err := a.db.Query(ctx, sql, args...)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := []productDTO{}
	for rows.Next() {
		p, err := scanProduct(rows)
		if err != nil {
			return nil, err
		}
		out = append(out, p)
	}
	return out, rows.Err()
}

// handleProductList — GET /products: S03 toifa, S04 qidiruv, S05 harf, S07/S09/S12 ma'lumotnoma sahifalari, S25 kartalari.
func (a *App) handleProductList(w http.ResponseWriter, r *http.Request) {
	ctx := r.Context()
	b, order, orderArgs := productFilter(r, true)
	limit, offset := clampLimit(r, 24, 200)
	var total int64
	if err := a.db.QueryRow(ctx, `SELECT COUNT(*) FROM products p JOIN categories c ON c.id = p.category_id`+b.sql(), b.args...).Scan(&total); err != nil {
		serverError(w, err)
		return
	}
	args := append(append(append([]any{}, b.args...), orderArgs...), limit, offset)
	lp := "$" + strconv.Itoa(len(args)-1)
	op := "$" + strconv.Itoa(len(args))
	items, err := a.queryProducts(ctx, productSelect+b.sql()+" ORDER BY "+order+" LIMIT "+lp+" OFFSET "+op, args...)
	if err != nil {
		serverError(w, err)
		return
	}
	if err := a.decorateProducts(ctx, items, queryInt64(r, "branch_id"), a.optionalCustomer(r)); err != nil {
		serverError(w, err)
		return
	}
	resp := map[string]any{"items": items, "count": len(items), "total": total, "limit": limit, "offset": offset}
	if r.URL.Query().Get("facets") != "false" {
		facets, err := a.productFacets(ctx, b)
		if err != nil {
			serverError(w, err)
			return
		}
		resp["facets"] = facets
	}
	writeJSON(w, http.StatusOK, resp)
}

// ------------------------------------------------------------------ mahsulot sahifasi (S13)

func (a *App) handleProductPage(w http.ResponseWriter, r *http.Request) {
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
	branchID, customerID := queryInt64(r, "branch_id"), a.optionalCustomer(r)
	one := []productDTO{p}
	if err := a.decorateProducts(ctx, one, branchID, customerID); err != nil {
		serverError(w, err)
		return
	}
	p = one[0]
	var ins struct {
		Description       string `json:"description"`
		Composition       string `json:"composition"`
		Indications       string `json:"indications"`
		Contraindications string `json:"contraindications"`
		Dosage            string `json:"dosage"`
		SideEffects       string `json:"side_effects"`
		Storage           string `json:"storage"`
	}
	var catName, catNameRu, parentSlug, parentName string
	if err := a.db.QueryRow(ctx, `SELECT p.description, p.composition, p.indications, p.contraindications, p.dosage, p.side_effects, p.storage,
			c.name_uz, c.name_ru, COALESCE(pc.slug, ''), COALESCE(pc.name_uz, '')
		FROM products p JOIN categories c ON c.id = p.category_id LEFT JOIN categories pc ON pc.id = c.parent_id WHERE p.id = $1`, id).
		Scan(&ins.Description, &ins.Composition, &ins.Indications, &ins.Contraindications, &ins.Dosage, &ins.SideEffects, &ins.Storage,
			&catName, &catNameRu, &parentSlug, &parentName); err != nil {
		serverError(w, err)
		return
	}
	var nearestExpiry *time.Time
	var branchesWithStock int64
	if err := a.db.QueryRow(ctx, `SELECT MIN(bt.expiry_date), COUNT(DISTINCT sb.branch_id)
		FROM stock_balances sb JOIN batches bt ON bt.id = sb.batch_id JOIN branches br ON br.id = sb.branch_id
		WHERE bt.product_id = $1 AND bt.status = 'available' AND bt.expiry_date > CURRENT_DATE AND br.status = 'active'
		  AND sb.on_hand - sb.reserved > 0`, id).Scan(&nearestExpiry, &branchesWithStock); err != nil {
		serverError(w, err)
		return
	}
	analogs, err := a.analogs(ctx, p.INN, p.ID)
	if err != nil {
		serverError(w, err)
		return
	}
	// «Ko'pincha birga olishadi»: shu mahsulot bilan bir buyurtmada bo'lganlar, bo'lmasa — shu toifadagi xitlar
	also, err := a.queryProducts(ctx, productSelect+` WHERE p.active AND p.id <> $1 AND p.id IN (
			SELECT oi2.product_id FROM order_items oi1 JOIN order_items oi2 ON oi2.order_id = oi1.order_id
			WHERE oi1.product_id = $1 AND oi2.product_id <> $1 GROUP BY oi2.product_id ORDER BY COUNT(*) DESC LIMIT 10)
		ORDER BY p.is_hit DESC, p.name LIMIT 10`, id)
	if err != nil {
		serverError(w, err)
		return
	}
	if len(also) < 5 {
		more, err := a.queryProducts(ctx, productSelect+` WHERE p.active AND p.id <> $1 AND p.category_id = $2 AND p.inn <> $3
			ORDER BY p.is_hit DESC, p.name LIMIT 10`, id, p.CategoryID, p.INN)
		if err != nil {
			serverError(w, err)
			return
		}
		seen := map[int64]bool{}
		for _, x := range also {
			seen[x.ID] = true
		}
		for _, x := range more {
			if !seen[x.ID] && len(also) < 10 {
				also = append(also, x)
			}
		}
	}
	tagRows, err := a.db.Query(ctx, `SELECT t.slug, t.name_uz, t.name_ru FROM product_tags pt JOIN tags t ON t.id = pt.tag_id WHERE pt.product_id = $1 ORDER BY t.name_uz`, id)
	if err != nil {
		serverError(w, err)
		return
	}
	tags := []map[string]string{}
	for tagRows.Next() {
		var s1, s2, s3 string
		if err := tagRows.Scan(&s1, &s2, &s3); err != nil {
			tagRows.Close()
			serverError(w, err)
			return
		}
		tags = append(tags, map[string]string{"slug": s1, "name_uz": s2, "name_ru": s3})
	}
	tagRows.Close()
	var expiry any
	if nearestExpiry != nil {
		expiry = nearestExpiry.Format("2006-01-02")
	}
	writeJSON(w, http.StatusOK, map[string]any{
		"product":             p,
		"instruction":         ins,
		"category":            map[string]string{"slug": p.CategorySlug, "name_uz": catName, "name_ru": catNameRu, "parent_slug": parentSlug, "parent_name_uz": parentName},
		"tags":                tags,
		"nearest_expiry":      expiry,
		"branches_with_stock": branchesWithStock,
		"analogs":             analogs,
		"also_bought":         also,
		"reviews":             map[string]any{"enabled": false, "note": "Sharhlar MVP’dan keyin (D-56)"},
	})
}

// ------------------------------------------------------------------ bosh sahifa (S01)

func (a *App) handleHome(w http.ResponseWriter, r *http.Request) {
	ctx := r.Context()
	lang := r.URL.Query().Get("lang")
	rows, err := a.db.Query(ctx, `SELECT id, placement, title, title_ru, subtitle, subtitle_ru, image_url, link_type, link_value
		FROM banners WHERE active ORDER BY placement, sort, id`)
	if err != nil {
		serverError(w, err)
		return
	}
	type banner struct {
		ID        int64  `json:"id"`
		Title     string `json:"title"`
		Subtitle  string `json:"subtitle"`
		ImageURL  string `json:"image_url"`
		LinkType  string `json:"link_type"`
		LinkValue string `json:"link_value"`
	}
	hero, promo := []banner{}, []banner{}
	for rows.Next() {
		var bn banner
		var place, tru, sru string
		if err := rows.Scan(&bn.ID, &place, &bn.Title, &tru, &bn.Subtitle, &sru, &bn.ImageURL, &bn.LinkType, &bn.LinkValue); err != nil {
			rows.Close()
			serverError(w, err)
			return
		}
		if lang == "ru" && tru != "" {
			bn.Title, bn.Subtitle = tru, sru
		}
		if place == "hero" {
			hero = append(hero, bn)
		} else {
			promo = append(promo, bn)
		}
	}
	rows.Close()
	branchID, customerID := queryInt64(r, "branch_id"), a.optionalCustomer(r)
	tab := func(where, order string) ([]productDTO, error) {
		items, err := a.queryProducts(ctx, productSelect+` WHERE p.active AND `+where+` ORDER BY `+order+` LIMIT 10`)
		if err != nil {
			return nil, err
		}
		return items, a.decorateProducts(ctx, items, branchID, customerID)
	}
	hits, err := tab("p.is_hit", "p.name")
	if err != nil {
		serverError(w, err)
		return
	}
	drops, err := tab(`EXISTS (SELECT 1 FROM price_history ph WHERE ph.product_id = p.id AND ph.new_price = p.pack_price
		AND ph.old_price > ph.new_price AND ph.changed_at >= now() - interval '30 days')`, "p.name")
	if err != nil {
		serverError(w, err)
		return
	}
	fresh, err := tab("p.created_at >= now() - interval '30 days'", "p.created_at DESC")
	if err != nil {
		serverError(w, err)
		return
	}
	day := []productDTO{} // kun mahsuloti — xitlar orasidan har kuni navbat bilan
	if len(hits) > 0 {
		day = append(day, hits[time.Now().YearDay()%len(hits)])
	}
	brands, err := a.groupCounts(ctx, "brand", "", 12)
	if err != nil {
		serverError(w, err)
		return
	}
	var branches int64
	_ = a.db.QueryRow(ctx, `SELECT COUNT(*) FROM branches WHERE status = 'active'`).Scan(&branches)
	writeJSON(w, http.StatusOK, map[string]any{
		"hero_banners":  hero,
		"promo_banners": promo,
		"tabs":          map[string]any{"hits": hits, "price_drops": drops, "new": fresh, "product_of_day": day},
		"brands":        brands,
		"conditions": map[string]any{
			"delivery_fee":            a.settingInt(ctx, "delivery_fee", 15000),
			"free_delivery_threshold": a.settingInt(ctx, "free_delivery_threshold", 150000),
			"prep_minutes":            a.settingInt(ctx, "prep_minutes", 10),
			"active_branches":         branches,
		},
		"hidden_blocks": []string{"articles", "reviews"}, // D-56: MVP’da yashiriladi
	})
}

// ------------------------------------------------------------------ ma'lumotnomalar (S05–S12)

type groupCount struct {
	Name     string `json:"name"`
	Country  string `json:"country,omitempty"`
	Products int64  `json:"products"`
	MinPrice int64  `json:"min_price,omitempty"`
}

// groupCounts — brend, ishlab chiqaruvchi, dori shakli yoki modda bo'yicha guruhlash.
func (a *App) groupCounts(ctx context.Context, col, letter string, limit int) ([]groupCount, error) {
	if limit <= 0 {
		limit = 1000
	}
	rows, err := a.db.Query(ctx, `SELECT `+col+`, COALESCE(MAX(country), ''), COUNT(*), MIN(pack_price) FROM products
		WHERE active AND `+col+` <> '' AND ($1 = '' OR upper(left(`+col+`, 1)) = upper($1))
		GROUP BY `+col+` ORDER BY `+map[bool]string{true: "3 DESC, 1", false: "1"}[letter == "" && limit < 1000]+` LIMIT $2`, letter, limit)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := []groupCount{}
	for rows.Next() {
		var g groupCount
		if err := rows.Scan(&g.Name, &g.Country, &g.Products, &g.MinPrice); err != nil {
			return nil, err
		}
		if col != "brand" && col != "manufacturer" {
			g.Country = ""
		}
		out = append(out, g)
	}
	return out, rows.Err()
}

func (a *App) directory(col string) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		ctx := r.Context()
		q := strings.ToLower(trimmed(r.URL.Query().Get("q")))
		items, err := a.groupCounts(ctx, col, trimmed(r.URL.Query().Get("letter")), 0)
		if err != nil {
			serverError(w, err)
			return
		}
		if q != "" || r.URL.Query().Get("country") != "" {
			country := trimmed(r.URL.Query().Get("country"))
			filtered := []groupCount{}
			for _, g := range items {
				if (q == "" || strings.Contains(strings.ToLower(g.Name), q)) && (country == "" || g.Country == country) {
					filtered = append(filtered, g)
				}
			}
			items = filtered
		}
		resp := map[string]any{"items": items, "count": len(items)}
		if col == "brand" {
			popular, err := a.groupCounts(ctx, col, "", 12)
			if err != nil {
				serverError(w, err)
				return
			}
			resp["popular"] = popular
		}
		if col == "manufacturer" {
			countries, err := a.groupCounts(ctx, "country", "", 0)
			if err != nil {
				serverError(w, err)
				return
			}
			resp["countries"] = countries
		}
		writeJSON(w, http.StatusOK, resp)
	}
}

// directoryItem — bitta brend, ishlab chiqaruvchi yoki modda haqida (S07, S09, S12 sarlavha bloki).
func (a *App) directoryItem(col string) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		name := trimmed(r.PathValue("name"))
		var count, minPrice, maxPrice int64
		var country string
		var forms, categories []string
		err := a.db.QueryRow(r.Context(), `SELECT COUNT(*), COALESCE(MAX(p.country), ''), COALESCE(MIN(p.pack_price), 0), COALESCE(MAX(p.pack_price), 0),
				COALESCE(array_agg(DISTINCT p.form) FILTER (WHERE p.form <> ''), '{}'), COALESCE(array_agg(DISTINCT c.name_uz), '{}')
			FROM products p JOIN categories c ON c.id = p.category_id WHERE p.active AND p.`+col+` = $1`, name).
			Scan(&count, &country, &minPrice, &maxPrice, &forms, &categories)
		if err != nil {
			serverError(w, err)
			return
		}
		if count == 0 {
			writeError(w, http.StatusNotFound, "not_found", "Topilmadi", nil)
			return
		}
		sort.Strings(forms)
		sort.Strings(categories)
		writeJSON(w, http.StatusOK, map[string]any{
			"name": name, "kind": col, "country": country, "products": count,
			"min_price": minPrice, "max_price": maxPrice, "forms": forms, "categories": categories,
			"products_url": fmt.Sprintf("/api/v1/products?%s=%s", map[string]string{"brand": "brand", "manufacturer": "manufacturer", "inn": "inn"}[col], name),
		})
	}
}

// ------------------------------------------------------------------ qidiruv tavsiyalari (S04)

func (a *App) handleSearchSuggest(w http.ResponseWriter, r *http.Request) {
	ctx := r.Context()
	q := trimmed(r.URL.Query().Get("q"))
	if len([]rune(q)) < 2 {
		writeJSON(w, http.StatusOK, map[string]any{"query": q, "products": []productDTO{}, "substances": []groupCount{}, "brands": []groupCount{}, "categories": []any{}})
		return
	}
	products, err := a.queryProducts(ctx, productSelect+` WHERE p.active AND (lower(p.name) LIKE '%' || lower($1) || '%' OR lower(p.name_ru) LIKE '%' || lower($1) || '%'
			OR similarity(lower(p.name), lower($1)) > 0.3) ORDER BY similarity(lower(p.name), lower($1)) DESC, p.is_hit DESC LIMIT 6`, q)
	if err != nil {
		serverError(w, err)
		return
	}
	groups := func(col string) ([]groupCount, error) {
		rows, err := a.db.Query(ctx, `SELECT `+col+`, COUNT(*), MIN(pack_price) FROM products WHERE active AND `+col+` <> ''
			AND (lower(`+col+`) LIKE '%' || lower($1) || '%' OR similarity(lower(`+col+`), lower($1)) > 0.3)
			GROUP BY 1 ORDER BY 2 DESC LIMIT 5`, q)
		if err != nil {
			return nil, err
		}
		defer rows.Close()
		out := []groupCount{}
		for rows.Next() {
			var g groupCount
			if err := rows.Scan(&g.Name, &g.Products, &g.MinPrice); err != nil {
				return nil, err
			}
			out = append(out, g)
		}
		return out, rows.Err()
	}
	subs, err := groups("inn")
	if err != nil {
		serverError(w, err)
		return
	}
	brands, err := groups("brand")
	if err != nil {
		serverError(w, err)
		return
	}
	rows, err := a.db.Query(ctx, `SELECT slug, name_uz, name_ru FROM categories WHERE lower(name_uz) LIKE '%' || lower($1) || '%'
		OR lower(name_ru) LIKE '%' || lower($1) || '%' ORDER BY sort LIMIT 5`, q)
	if err != nil {
		serverError(w, err)
		return
	}
	cats := []map[string]string{}
	for rows.Next() {
		var s1, s2, s3 string
		if err := rows.Scan(&s1, &s2, &s3); err != nil {
			rows.Close()
			serverError(w, err)
			return
		}
		cats = append(cats, map[string]string{"slug": s1, "name_uz": s2, "name_ru": s3})
	}
	rows.Close()
	var total int64
	_ = a.db.QueryRow(ctx, `SELECT COUNT(*) FROM products p WHERE p.active AND (lower(p.name) LIKE '%' || lower($1) || '%'
		OR lower(p.name_ru) LIKE '%' || lower($1) || '%' OR lower(p.inn) LIKE '%' || lower($1) || '%'
		OR similarity(lower(p.name), lower($1)) > 0.25 OR similarity(lower(p.name_ru), lower($1)) > 0.25)`, q).Scan(&total)
	writeJSON(w, http.StatusOK, map[string]any{
		"query": q, "products": products, "substances": subs, "brands": brands, "categories": cats,
		"counts": map[string]any{"products": total, "substances": len(subs), "brands": len(brands), "articles": 0},
	})
}

// ------------------------------------------------------------------ filial sahifasi va hudud tekshiruvi (S29, M2, S22c)

func (a *App) handleBranchPage(w http.ResponseWriter, r *http.Request) {
	id, err := pathID(r, "id")
	if err != nil {
		writeAPIError(w, err)
		return
	}
	ctx := r.Context()
	b, err := scanBranch(a.db.QueryRow(ctx, branchSelect+`WHERE id = $1 AND status = 'active'`, id))
	if err != nil {
		notFoundOr500(w, err, "Filial topilmadi")
		return
	}
	var positions int64
	_ = a.db.QueryRow(ctx, `SELECT COUNT(DISTINCT bt.product_id) FROM stock_balances sb JOIN batches bt ON bt.id = sb.batch_id
		WHERE sb.branch_id = $1 AND sb.on_hand - sb.reserved > 0 AND bt.expiry_date > CURRENT_DATE AND bt.status = 'available'`, id).Scan(&positions)
	list, err := a.activeBranches(ctx)
	if err != nil {
		serverError(w, err)
		return
	}
	sortByDistance(list, point{Lat: b.Lat, Lng: b.Lng})
	nearby := []branchDTO{}
	for _, x := range list {
		if x.ID != b.ID && len(nearby) < 3 {
			nearby = append(nearby, x)
		}
	}
	if ref, ok := refPoint(r); ok {
		d := round1(haversineKm(ref, point{Lat: b.Lat, Lng: b.Lng}))
		b.DistanceKm = &d
	}
	writeJSON(w, http.StatusOK, map[string]any{
		"branch": b, "positions_in_stock": positions, "services": []string{"pickup", "delivery"},
		"hours": branchHours(b), "phone": orDefault(b.Phone, "+998 71 200-00-00"), "nearby": nearby,
	})
}

func (a *App) handleGeoCheck(w http.ResponseWriter, r *http.Request) {
	ref, ok := refPoint(r)
	if !ok {
		writeError(w, http.StatusUnprocessableEntity, "validation_error", "lat va lng kerak", nil)
		return
	}
	ctx := r.Context()
	list, err := a.activeBranches(ctx)
	if err != nil {
		serverError(w, err)
		return
	}
	sortByDistance(list, ref)
	var nearest *branchDTO
	if len(list) > 0 {
		nearest = &list[0]
	}
	writeJSON(w, http.StatusOK, map[string]any{
		"in_zone":                 a.inZone(ref),
		"nearest_branch":          nearest,
		"delivery_fee":            a.settingInt(ctx, "delivery_fee", 15000),
		"free_delivery_threshold": a.settingInt(ctx, "free_delivery_threshold", 150000),
	})
}

// ------------------------------------------------------------------ ma'lumot sahifalari (S37) va murojaatlar (S38)

type pageSection struct {
	Title string `json:"title"`
	Body  string `json:"body"`
}

func parseSections(body string) []pageSection {
	body = strings.ReplaceAll(body, `\n`, "\n")
	out := []pageSection{}
	for _, part := range strings.Split("\n"+body, "\n## ") {
		part = strings.TrimSpace(part)
		if part == "" {
			continue
		}
		part = strings.TrimPrefix(part, "## ")
		title, rest, _ := strings.Cut(part, "\n")
		out = append(out, pageSection{Title: strings.TrimSpace(title), Body: strings.TrimSpace(rest)})
	}
	return out
}

func (a *App) handlePages(w http.ResponseWriter, r *http.Request) {
	rows, err := a.db.Query(r.Context(), `SELECT slug, group_name, title, title_ru FROM pages ORDER BY sort, slug`)
	if err != nil {
		serverError(w, err)
		return
	}
	defer rows.Close()
	type item struct {
		Slug    string `json:"slug"`
		Group   string `json:"group"`
		Title   string `json:"title"`
		TitleRu string `json:"title_ru"`
	}
	groups := map[string][]item{"help": {}, "docs": {}, "company": {}}
	for rows.Next() {
		var it item
		if err := rows.Scan(&it.Slug, &it.Group, &it.Title, &it.TitleRu); err != nil {
			serverError(w, err)
			return
		}
		groups[it.Group] = append(groups[it.Group], it)
	}
	writeJSON(w, http.StatusOK, map[string]any{"groups": groups})
}

func (a *App) handlePage(w http.ResponseWriter, r *http.Request) {
	var title, titleRu, body, bodyRu, group string
	var updated time.Time
	err := a.db.QueryRow(r.Context(), `SELECT title, title_ru, body, body_ru, group_name, updated_at FROM pages WHERE slug = $1`, r.PathValue("slug")).
		Scan(&title, &titleRu, &body, &bodyRu, &group, &updated)
	if err != nil {
		notFoundOr500(w, err, "Sahifa topilmadi")
		return
	}
	if r.URL.Query().Get("lang") == "ru" && bodyRu != "" {
		title, body = titleRu, bodyRu
	}
	writeJSON(w, http.StatusOK, map[string]any{
		"slug": r.PathValue("slug"), "group": group, "title": title, "updated_at": updated, "sections": parseSections(body),
		"seller": map[string]string{"name": "[MChJ nomi]", "tin": "", "license": "", "address": "", "note": "MChJ ochilgach to‘ldiriladi"},
	})
}

func (a *App) handleFeedback(w http.ResponseWriter, r *http.Request) {
	var in struct {
		Name        string `json:"name"`
		Phone       string `json:"phone"`
		Topic       string `json:"topic"`
		OrderNumber string `json:"order_number"`
		Message     string `json:"message"`
		Consent     bool   `json:"consent"`
	}
	if !decodeJSON(w, r, &in) {
		return
	}
	phone, ok := normalizePhone(in.Phone)
	topics := map[string]bool{"order": true, "quality": true, "delivery": true, "partnership": true, "other": true}
	if trimmed(in.Name) == "" || !ok || !topics[trimmed(in.Topic)] || len([]rune(trimmed(in.Message))) < 5 {
		writeError(w, http.StatusUnprocessableEntity, "validation_error",
			"name, phone (+998XXXXXXXXX), topic (order, quality, delivery, partnership, other) va message (5+ belgi) majburiy", nil)
		return
	}
	if !in.Consent {
		writeError(w, http.StatusUnprocessableEntity, "consent_required", "Shaxsiy ma’lumotlarni qayta ishlashga rozilik kerak", nil)
		return
	}
	var custID *int64
	if id := a.optionalCustomer(r); id > 0 {
		custID = &id
	}
	var id int64
	if err := a.db.QueryRow(r.Context(), `INSERT INTO feedback(customer_id, name, phone, topic, order_number, message) VALUES ($1, $2, $3, $4, $5, $6) RETURNING id`,
		custID, trimmed(in.Name), phone, trimmed(in.Topic), trimmed(in.OrderNumber), trimmed(in.Message)).Scan(&id); err != nil {
		serverError(w, err)
		return
	}
	writeJSON(w, http.StatusCreated, map[string]any{"id": id, "status": "new", "message": "Murojaatingiz qabul qilindi"})
}

// handlePublicSettings — UI matnlari va qoidalari uchun ochiq sozlamalar (yetkazish shartlari, to'lov usullari).
func (a *App) handlePublicSettings(w http.ResponseWriter, r *http.Request) {
	ctx := r.Context()
	delivery := []string{"payme", "click", "card"}
	if a.settingBool(ctx, "cash_on_delivery_enabled", false) {
		delivery = append(delivery, "cash")
	}
	writeJSON(w, http.StatusOK, map[string]any{
		"delivery_fee":            a.settingInt(ctx, "delivery_fee", 15000),
		"free_delivery_threshold": a.settingInt(ctx, "free_delivery_threshold", 150000),
		"prep_minutes":            a.settingInt(ctx, "prep_minutes", 10),
		"pickup_hold_hours":       a.settingInt(ctx, "pickup_hold_hours", 24),
		"reservation_ttl_minutes": a.settingInt(ctx, "reservation_ttl_minutes", 15),
		"rx_online_enabled":       a.settingBool(ctx, "rx_online_enabled", true),
		"rx_delivery_enabled":     a.settingBool(ctx, "rx_delivery_enabled", false),
		"payment_methods":         map[string][]string{"pickup": {"payme", "click", "card", "cash"}, "delivery": delivery},
		"support_phone":           "+998 71 200-00-00",
		"languages":               []string{"uz", "ru"},
	})
}

// branchHours — BE-35: 24/7 filiallar uchun "24/7", aks holda saqlangan ish vaqti (bo'sh bo'lsa "24/7" emas, "").
func branchHours(b branchDTO) string {
	if b.Is247 {
		return "24/7"
	}
	return b.Hours
}

func orDefault(s, def string) string {
	if s == "" {
		return def
	}
	return s
}
