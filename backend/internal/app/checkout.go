package app

import (
	"context"
	"math"
	"net/http"
	"strings"
)

type cartItem struct {
	ProductID int64  `json:"product_id"`
	Mode      string `json:"mode"` // pack — butun qadoq, unit — bo'lib (blister/paketcha)
	Qty       int    `json:"qty"`
}

type checkoutReq struct {
	Items         []cartItem `json:"items"`
	Fulfillment   string     `json:"fulfillment"` // pickup | delivery
	BranchID      int64      `json:"branch_id"`
	Lat           *float64   `json:"lat"`
	Lng           *float64   `json:"lng"`
	Address       string     `json:"address"`
	PaymentMethod string     `json:"payment_method"`
	ErxID         string     `json:"erx_id"`
	AutoDemo      *bool      `json:"auto_demo"`
	// Figma S16–S18, M4: saqlangan manzil, manzil tafsilotlari, qabul qiluvchi va buyurtma manbai
	AddressID      int64  `json:"address_id"`
	Apartment      string `json:"apartment"`
	Entrance       string `json:"entrance"`
	Floor          string `json:"floor"`
	Intercom       string `json:"intercom"`
	CourierComment string `json:"courier_comment"`
	RecipientName  string `json:"recipient_name"`
	RecipientPhone string `json:"recipient_phone"`
	Source         string `json:"source"` // checkout | quick (D-55: «1 bosishda sotib olish»)
}

type planLine struct {
	ProductID int64  `json:"product_id"`
	Name      string `json:"name"`
	Mode      string `json:"mode"`
	Qty       int    `json:"qty"`
	Units     int    `json:"units"`
	UnitPrice int64  `json:"unit_price"`
	LineTotal int64  `json:"line_total"`
	IsRx      bool   `json:"is_rx"`
}

type shortage struct {
	ProductID       int64        `json:"product_id"`
	Name            string       `json:"name"`
	RequiredUnits   int          `json:"required_units"`
	BestBranchID    int64        `json:"best_branch_id,omitempty"`
	BestBranchUnits int64        `json:"best_branch_units"`
	Analogs         []productDTO `json:"analogs"`
}

type checkoutPlan struct {
	Fulfillment           string     `json:"fulfillment"`
	Branch                branchDTO  `json:"branch"`
	Lines                 []planLine `json:"lines"`
	Subtotal              int64      `json:"subtotal"`
	DeliveryFee           int64      `json:"delivery_fee"`
	FreeDeliveryThreshold int64      `json:"free_delivery_threshold"`
	Total                 int64      `json:"total"`
	DistanceKm            float64    `json:"distance_km"`
	EtaMinutes            int        `json:"eta_minutes"`
	RequiresErx           bool       `json:"requires_erx"`
	PaymentMethods        []string   `json:"payment_methods"`
	PickupHoldHours       int64      `json:"pickup_hold_hours"`
	dest                  *point
}

type productMeta struct {
	name      string
	inn       string
	isRx      bool
	packPrice int64
	upp       int
	partial   bool
	cold      bool
	active    bool
}

// buildPlan — savat bo'yicha filial, narx, yetkazish narxi va taxminiy vaqtni hisoblaydi.
// Qoidalar: BUS-21 (bitta, barcha dorilar mavjud eng yaqin filial), BUS-34 (yetkazish narxi), BUS-11, BUS-28, BUS-29.
func (a *App) buildPlan(ctx context.Context, req checkoutReq) (*checkoutPlan, error) {
	if len(req.Items) == 0 {
		return nil, newErr(http.StatusUnprocessableEntity, "validation_error", "Savat bo'sh", nil)
	}
	ful := strings.ToLower(strings.TrimSpace(req.Fulfillment))
	if ful != "pickup" && ful != "delivery" {
		return nil, newErr(http.StatusUnprocessableEntity, "validation_error", "fulfillment: pickup yoki delivery bo'lishi kerak", nil)
	}
	var ref *point
	if req.Lat != nil && req.Lng != nil {
		ref = &point{Lat: *req.Lat, Lng: *req.Lng}
	}
	if ful == "delivery" {
		if ref == nil {
			return nil, newErr(http.StatusUnprocessableEntity, "validation_error", "Yetkazish uchun manzil koordinatalari (lat, lng) kerak", nil)
		}
		if !a.inZone(*ref) {
			return nil, newErr(http.StatusUnprocessableEntity, "delivery_out_of_zone", "Manzil yetkazish hududidan tashqarida (Toshkent shahri)", nil)
		}
	}

	type key struct {
		id   int64
		mode string
	}
	merged := map[key]int{}
	order := []key{}
	for _, it := range req.Items {
		mode := strings.ToLower(strings.TrimSpace(it.Mode))
		if mode == "" {
			mode = "pack"
		}
		if mode != "pack" && mode != "unit" {
			return nil, newErr(http.StatusUnprocessableEntity, "validation_error", "mode: pack yoki unit bo'lishi kerak", nil)
		}
		if it.Qty <= 0 || it.ProductID <= 0 {
			return nil, newErr(http.StatusUnprocessableEntity, "validation_error", "product_id va qty musbat bo'lishi kerak", nil)
		}
		k := key{id: it.ProductID, mode: mode}
		if _, ok := merged[k]; !ok {
			order = append(order, k)
		}
		merged[k] += it.Qty
	}
	ids := make([]int64, 0, len(order))
	for _, k := range order {
		ids = append(ids, k.id)
	}

	meta := map[int64]productMeta{}
	rows, err := a.db.Query(ctx, `SELECT id, name, inn, is_rx, pack_price, units_per_pack, partial_sale_allowed, cold_chain, active
		FROM products WHERE id = ANY($1)`, ids)
	if err != nil {
		return nil, err
	}
	for rows.Next() {
		var id int64
		var m productMeta
		if err := rows.Scan(&id, &m.name, &m.inn, &m.isRx, &m.packPrice, &m.upp, &m.partial, &m.cold, &m.active); err != nil {
			rows.Close()
			return nil, err
		}
		meta[id] = m
	}
	rows.Close()
	if err := rows.Err(); err != nil {
		return nil, err
	}

	plan := &checkoutPlan{Fulfillment: ful, Lines: []planLine{}}
	need := map[int64]int{}
	coldDeliveryOK := a.settingBool(ctx, "cold_chain_delivery_enabled", false)
	for _, k := range order {
		m, ok := meta[k.id]
		if !ok || !m.active {
			return nil, newErr(http.StatusNotFound, "not_found", "Mahsulot topilmadi", map[string]any{"product_id": k.id})
		}
		qty := merged[k]
		line := planLine{ProductID: k.id, Name: m.name, Mode: k.mode, Qty: qty, IsRx: m.isRx}
		if k.mode == "unit" {
			if !m.partial {
				return nil, newErr(http.StatusUnprocessableEntity, "partial_sale_not_allowed", "Bu dorini bo'lib sotib bo'lmaydi", map[string]any{"product_id": k.id})
			}
			line.Units = qty
			line.UnitPrice = unitPrice(m.packPrice, m.upp)
		} else {
			line.Units = qty * m.upp
			line.UnitPrice = m.packPrice
		}
		line.LineTotal = line.UnitPrice * int64(qty)
		plan.Lines = append(plan.Lines, line)
		plan.Subtotal += line.LineTotal
		need[k.id] += line.Units
		if m.isRx {
			plan.RequiresErx = true
		}
		if m.cold && ful == "delivery" && !coldDeliveryOK {
			return nil, newErr(http.StatusUnprocessableEntity, "cold_chain_pickup_only", "Sovuq zanjir talab qiladigan dori faqat filialdan olib ketiladi", map[string]any{"product_id": k.id})
		}
	}
	if plan.RequiresErx && !a.settingBool(ctx, "rx_online_enabled", true) {
		return nil, newErr(http.StatusUnprocessableEntity, "rx_not_allowed_online", "Retseptli dorilar faqat dorixonada sotiladi", nil)
	}
	// D-57: retseptli dori bor buyurtma — faqat olib ketish (JSHSHIR orqali tasdiqlash qonuniy bo'lgach sozlama yoqiladi)
	if plan.RequiresErx && ful == "delivery" && !a.settingBool(ctx, "rx_delivery_enabled", false) {
		rxIDs := []int64{}
		for _, ln := range plan.Lines {
			if ln.IsRx {
				rxIDs = append(rxIDs, ln.ProductID)
			}
		}
		return nil, newErr(http.StatusUnprocessableEntity, "rx_delivery_not_allowed",
			"Savatda retseptli dori bor — bu buyurtmani faqat filialdan olib ketish mumkin", map[string]any{"rx_product_ids": rxIDs})
	}

	avail := map[int64]map[int64]int64{}
	rows, err = a.db.Query(ctx, `SELECT sb.branch_id, b.product_id, SUM(sb.on_hand - sb.reserved)
		FROM stock_balances sb JOIN batches b ON b.id = sb.batch_id JOIN branches br ON br.id = sb.branch_id
		WHERE b.product_id = ANY($1) AND b.status = 'available' AND b.expiry_date > CURRENT_DATE AND br.status = 'active'
		GROUP BY sb.branch_id, b.product_id`, ids)
	if err != nil {
		return nil, err
	}
	for rows.Next() {
		var bid, pid, qty int64
		if err := rows.Scan(&bid, &pid, &qty); err != nil {
			rows.Close()
			return nil, err
		}
		if avail[bid] == nil {
			avail[bid] = map[int64]int64{}
		}
		avail[bid][pid] = qty
	}
	rows.Close()
	if err := rows.Err(); err != nil {
		return nil, err
	}
	branches, err := a.activeBranches(ctx)
	if err != nil {
		return nil, err
	}
	hasAll := func(bid int64) bool {
		for pid, units := range need {
			if avail[bid][pid] < int64(units) {
				return false
			}
		}
		return true
	}

	var chosen *branchDTO
	if req.BranchID > 0 {
		for i := range branches {
			if branches[i].ID == req.BranchID {
				chosen = &branches[i]
				break
			}
		}
		if chosen == nil {
			return nil, newErr(http.StatusConflict, "branch_not_active", "Tanlangan filial faol emas", nil)
		}
		if !hasAll(chosen.ID) {
			return nil, a.shortageError(ctx, need, meta, avail, "Tanlangan filialda barcha dorilar yetarli emas — boshqa filialni tanlang")
		}
		if ref != nil {
			d := round1(haversineKm(*ref, point{Lat: chosen.Lat, Lng: chosen.Lng}))
			chosen.DistanceKm = &d
		}
	} else {
		center := point{Lat: 41.3111, Lng: 69.2797} // koordinata bo'lmasa — shahar markazi
		if ref != nil {
			center = *ref
		}
		sortByDistance(branches, center)
		for i := range branches {
			if hasAll(branches[i].ID) {
				chosen = &branches[i]
				break
			}
		}
		if chosen == nil {
			return nil, a.shortageError(ctx, need, meta, avail, "Barcha dorilar bitta filialda yo'q — savatni o'zgartiring yoki analog tanlang")
		}
	}
	plan.Branch = *chosen

	plan.FreeDeliveryThreshold = a.settingInt(ctx, "free_delivery_threshold", 150000)
	prep := a.settingInt(ctx, "prep_minutes", 10)
	bp := point{Lat: chosen.Lat, Lng: chosen.Lng}
	if ful == "delivery" {
		detour := a.settingFloat(ctx, "route_detour_factor", 1.3)
		speed := a.settingFloat(ctx, "courier_speed_kmh", 20)
		if speed <= 0 {
			speed = 20
		}
		dist := haversineKm(bp, *ref) * detour
		plan.DistanceKm = round1(dist)
		plan.EtaMinutes = int(prep) + int(math.Ceil(dist/speed*60))
		if plan.Subtotal <= plan.FreeDeliveryThreshold { // aynan chegara summasi — pullik (D-36)
			plan.DeliveryFee = a.settingInt(ctx, "delivery_fee", 15000)
		}
		dest := *ref
		plan.dest = &dest
	} else {
		if chosen.DistanceKm != nil && ref != nil {
			plan.DistanceKm = *chosen.DistanceKm
		}
		plan.EtaMinutes = int(prep)
	}
	plan.Total = plan.Subtotal + plan.DeliveryFee
	// D-54: kuryer buyurtmasi — faqat onlayn; naqd — faqat olib ketishda (sozlama bilan o'zgaradi)
	plan.PaymentMethods = []string{"payme", "click", "card"}
	if ful == "pickup" || a.settingBool(ctx, "cash_on_delivery_enabled", false) {
		plan.PaymentMethods = append(plan.PaymentMethods, "cash")
	}
	plan.PickupHoldHours = a.settingInt(ctx, "pickup_hold_hours", 24)
	return plan, nil
}

func (a *App) shortageError(ctx context.Context, need map[int64]int, meta map[int64]productMeta, avail map[int64]map[int64]int64, msg string) error {
	items := []shortage{}
	for pid, units := range need {
		s := shortage{ProductID: pid, Name: meta[pid].name, RequiredUnits: units, Analogs: []productDTO{}}
		for bid, m := range avail {
			if m[pid] > s.BestBranchUnits {
				s.BestBranchUnits = m[pid]
				s.BestBranchID = bid
			}
		}
		if s.BestBranchUnits < int64(units) {
			if list, err := a.analogs(ctx, meta[pid].inn, pid); err == nil {
				for _, p := range list {
					if p.InStock {
						s.Analogs = append(s.Analogs, p)
					}
				}
			}
		}
		items = append(items, s)
	}
	return newErr(http.StatusConflict, "insufficient_stock", msg, map[string]any{"items": items})
}

func (a *App) handleQuote(w http.ResponseWriter, r *http.Request) {
	var req checkoutReq
	if !decodeJSON(w, r, &req) {
		return
	}
	if err := a.applySavedAddress(r.Context(), a.optionalCustomer(r), &req); err != nil {
		writeAPIError(w, err)
		return
	}
	plan, err := a.buildPlan(r.Context(), req)
	if err != nil {
		writeAPIError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, plan)
}
