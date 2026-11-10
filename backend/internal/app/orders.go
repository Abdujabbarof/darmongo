package app

import (
	"context"
	"crypto/rand"
	"errors"
	"fmt"
	"math"
	"math/big"
	"net/http"
	"sort"
	"strings"
	"time"

	"github.com/jackc/pgx/v5"
)

type orderItemDTO struct {
	ProductID int64  `json:"product_id"`
	Name      string `json:"name"`
	Mode      string `json:"mode"`
	Qty       int    `json:"qty"`
	Units     int    `json:"units"`
	UnitPrice int64  `json:"unit_price"`
	LineTotal int64  `json:"line_total"`
	// Figma S15, S18, S24, A10: birlik nomi, dori shakli va retsept belgisi
	IsRx         bool   `json:"is_rx"`
	Form         string `json:"form"`
	UnitNameUz   string `json:"unit_name_uz"`
	UnitNameRu   string `json:"unit_name_ru"`
	UnitsPerPack int    `json:"units_per_pack"`
	// BE-35, A10: band qilingan partiyalar (FEFO) — faqat xodim API'sida
	Batches []itemBatchDTO `json:"batches,omitempty"`
	itemID  int64
}

type itemBatchDTO struct {
	Series     string `json:"series"`
	ExpiryDate string `json:"expiry_date"`
	Qty        int    `json:"qty"` // asosiy birlikda (qoldiq birligi)
}

type orderEventDTO struct {
	Status    string    `json:"status"`
	Note      string    `json:"note"`
	CreatedAt time.Time `json:"created_at"`
}

type courierDTO struct {
	Name                     string  `json:"name"`
	Lat                      float64 `json:"lat"`
	Lng                      float64 `json:"lng"`
	Progress                 float64 `json:"progress"`
	Simulated                bool    `json:"simulated"`
	RemainingMinutesEstimate int     `json:"remaining_minutes_estimate"`
}

type orderDTO struct {
	ID            int64           `json:"id"`
	Number        string          `json:"number"`
	CustomerID    int64           `json:"customer_id"`
	Status        string          `json:"status"`
	Fulfillment   string          `json:"fulfillment"`
	PaymentMethod string          `json:"payment_method"`
	PaymentStatus string          `json:"payment_status"`
	Subtotal      int64           `json:"subtotal"`
	DeliveryFee   int64           `json:"delivery_fee"`
	Total         int64           `json:"total"`
	Address       string          `json:"address"`
	DestLat       *float64        `json:"dest_lat"`
	DestLng       *float64        `json:"dest_lng"`
	DistanceKm    float64         `json:"distance_km"`
	EtaMinutes    int             `json:"eta_minutes"`
	ErxID         string          `json:"erx_id,omitempty"`
	PickupCode    string          `json:"pickup_code,omitempty"`
	AutoDemo      bool            `json:"auto_demo"`
	CreatedAt     time.Time       `json:"created_at"`
	ReadyAt       *time.Time      `json:"ready_at"`
	InTransitAt   *time.Time      `json:"in_transit_at"`
	DeliveredAt   *time.Time      `json:"delivered_at"`
	CancelledAt   *time.Time      `json:"cancelled_at"`
	CancelReason  string          `json:"cancel_reason,omitempty"`
	Branch        branchDTO       `json:"branch"`
	Items         []orderItemDTO  `json:"items"`
	Events        []orderEventDTO `json:"events"`
	Courier       *courierDTO     `json:"courier,omitempty"`
	// Figma S17–S20, S24, A10
	HandoverCode   string     `json:"handover_code,omitempty"`
	ErxVerifiedBy  string     `json:"erx_verified_by,omitempty"`
	ErxVerifiedAt  *time.Time `json:"erx_verified_at"`
	Apartment      string     `json:"apartment"`
	Entrance       string     `json:"entrance"`
	Floor          string     `json:"floor"`
	Intercom       string     `json:"intercom"`
	CourierComment string     `json:"courier_comment"`
	RecipientName  string     `json:"recipient_name"`
	RecipientPhone string     `json:"recipient_phone"`
	Source         string     `json:"source"`
	HasRx          bool       `json:"has_rx"`
	CanCancel      bool       `json:"can_cancel"`
	PickupDeadline *time.Time `json:"pickup_deadline"`
}

var paymentMethods = map[string]bool{"click": true, "payme": true, "uzum": true, "card": true, "cash": true}

// Buyurtma holatlari mashinasi (03-TZ, 7.1).
var allowedTransitions = map[string][]string{
	"awaiting_payment": {"confirmed", "cancelled"},
	"confirmed":        {"picking", "cancelled"},
	"picking":          {"ready", "cancelled"},
	"ready":            {"in_transit", "delivered", "cancelled"},
	"in_transit":       {"delivered", "failed"},
	"failed":           {"in_transit", "returned"},
}

func canTransition(from, to string) bool {
	for _, s := range allowedTransitions[from] {
		if s == to {
			return true
		}
	}
	return false
}

// Bildirishnoma matnlari: [uz sarlavha, uz matn, ru sarlavha, ru matn].
var statusText = map[string][4]string{
	"confirmed":  {"Buyurtma qabul qilindi", "Buyurtmangiz tasdiqlandi va filialga yuborildi", "Заказ принят", "Ваш заказ подтверждён и передан в аптеку"},
	"picking":    {"Buyurtma yig‘ilmoqda", "Farmatsevt buyurtmangizni yig‘moqda", "Заказ собирается", "Фармацевт собирает ваш заказ"},
	"ready":      {"Buyurtma tayyor", "Buyurtmangiz tayyor", "Заказ готов", "Ваш заказ готов"},
	"in_transit": {"Kuryer yo‘lda", "Kuryer buyurtmangizni olib kelmoqda", "Курьер в пути", "Курьер везёт ваш заказ"},
	"delivered":  {"Buyurtma topshirildi", "Xaridingiz uchun rahmat!", "Заказ выдан", "Спасибо за покупку!"},
	"cancelled":  {"Buyurtma bekor qilindi", "Band qilingan dorilar qaytarildi", "Заказ отменён", "Резерв лекарств снят"},
	"failed":     {"Yetkazib bo‘lmadi", "Kuryer buyurtmani topshira olmadi", "Доставка не удалась", "Курьер не смог передать заказ"},
	"returned":   {"Buyurtma qaytarildi", "Buyurtma filialga qaytarildi", "Заказ возвращён", "Заказ возвращён в аптеку"},
}

func randomCode() string {
	n, err := rand.Int(rand.Reader, big.NewInt(9000))
	if err != nil {
		return "1234"
	}
	return fmt.Sprintf("%04d", n.Int64()+1000)
}

func addEvent(ctx context.Context, tx pgx.Tx, orderID int64, status, note string) error {
	_, err := tx.Exec(ctx, `INSERT INTO order_events(order_id, status, note) VALUES ($1, $2, $3)`, orderID, status, note)
	return err
}

func notify(ctx context.Context, tx pgx.Tx, customerID, orderID int64, status string) error {
	t, ok := statusText[status]
	if !ok {
		return nil
	}
	_, err := tx.Exec(ctx, `INSERT INTO notifications(customer_id, order_id, title, body, title_ru, body_ru) VALUES ($1, $2, $3, $4, $5, $6)`,
		customerID, orderID, t[0], t[1], t[2], t[3])
	return err
}

// reserveFEFO — qoldiqni muddati eng yaqin partiyadan boshlab band qiladi (BUS-04, BUS-05).
// Balans qatorlari FOR UPDATE bilan qulflanadi — parallel buyurtmalarda manfiy qoldiq bo'lmaydi.
func reserveFEFO(ctx context.Context, tx pgx.Tx, orderID, itemID, branchID, productID int64, units int) error {
	rows, err := tx.Query(ctx, `SELECT sb.batch_id, sb.on_hand - sb.reserved
		FROM stock_balances sb JOIN batches b ON b.id = sb.batch_id
		WHERE sb.branch_id = $1 AND b.product_id = $2 AND b.status = 'available' AND b.expiry_date > CURRENT_DATE
		  AND sb.on_hand - sb.reserved > 0
		ORDER BY b.expiry_date, b.id
		FOR UPDATE OF sb`, branchID, productID)
	if err != nil {
		return err
	}
	type free struct {
		batchID int64
		qty     int
	}
	var list []free
	for rows.Next() {
		var f free
		if err := rows.Scan(&f.batchID, &f.qty); err != nil {
			rows.Close()
			return err
		}
		list = append(list, f)
	}
	rows.Close()
	if err := rows.Err(); err != nil {
		return err
	}
	remaining := units
	for _, f := range list {
		if remaining == 0 {
			break
		}
		take := f.qty
		if take > remaining {
			take = remaining
		}
		if _, err := tx.Exec(ctx, `UPDATE stock_balances SET reserved = reserved + $3 WHERE branch_id = $1 AND batch_id = $2`, branchID, f.batchID, take); err != nil {
			return err
		}
		if _, err := tx.Exec(ctx, `INSERT INTO reservations(order_id, order_item_id, branch_id, batch_id, qty) VALUES ($1, $2, $3, $4, $5)`,
			orderID, itemID, branchID, f.batchID, take); err != nil {
			return err
		}
		remaining -= take
	}
	if remaining > 0 {
		return newErr(http.StatusConflict, "insufficient_stock", "Dori boshqa xaridor tomonidan band qilindi — qayta urinib ko'ring", map[string]any{"product_id": productID})
	}
	return nil
}

func consumeReservations(ctx context.Context, tx pgx.Tx, orderID int64, actor string) error {
	if _, err := tx.Exec(ctx, `UPDATE stock_balances sb SET on_hand = sb.on_hand - x.q, reserved = sb.reserved - x.q
		FROM (SELECT branch_id, batch_id, SUM(qty) AS q FROM reservations WHERE order_id = $1 AND status = 'active' GROUP BY branch_id, batch_id) x
		WHERE sb.branch_id = x.branch_id AND sb.batch_id = x.batch_id`, orderID); err != nil {
		return err
	}
	if _, err := tx.Exec(ctx, `INSERT INTO stock_movements(branch_id, batch_id, qty, type, ref_type, ref_id, created_by)
		SELECT branch_id, batch_id, -SUM(qty), 'sale', 'order', $1, $2 FROM reservations
		WHERE order_id = $1 AND status = 'active' GROUP BY branch_id, batch_id`, orderID, actor); err != nil {
		return err
	}
	_, err := tx.Exec(ctx, `UPDATE reservations SET status = 'consumed' WHERE order_id = $1 AND status = 'active'`, orderID)
	return err
}

func releaseReservations(ctx context.Context, tx pgx.Tx, orderID int64) error {
	if _, err := tx.Exec(ctx, `UPDATE stock_balances sb SET reserved = sb.reserved - x.q
		FROM (SELECT branch_id, batch_id, SUM(qty) AS q FROM reservations WHERE order_id = $1 AND status = 'active' GROUP BY branch_id, batch_id) x
		WHERE sb.branch_id = x.branch_id AND sb.batch_id = x.batch_id`, orderID); err != nil {
		return err
	}
	_, err := tx.Exec(ctx, `UPDATE reservations SET status = 'released' WHERE order_id = $1 AND status = 'active'`, orderID)
	return err
}

func (a *App) placeOrder(ctx context.Context, customerID int64, key, pm, erx string, autoDemo bool, address string, plan *checkoutPlan, req checkoutReq) (int64, error) {
	tx, err := a.db.Begin(ctx)
	if err != nil {
		return 0, err
	}
	defer tx.Rollback(ctx)

	payStatus := "paid" // DEMO: onlayn to'lov imitatsiyasi darhol muvaffaqiyatli
	if pm == "cash" {
		payStatus = "cash_on_delivery"
	}
	pickupCode, handoverCode := "", ""
	if plan.Fulfillment == "pickup" {
		pickupCode = randomCode() // S19: mijoz filialda aytadi
	} else {
		handoverCode = randomCode() // S20: mijoz kuryerga aytadi (BE-08)
	}
	source := "checkout"
	if req.Source == "quick" {
		source = "quick"
	}
	recipientPhone := ""
	if p, ok := normalizePhone(req.RecipientPhone); ok {
		recipientPhone = p
	}
	var destLat, destLng *float64
	if plan.dest != nil {
		la, lo := plan.dest.Lat, plan.dest.Lng
		destLat, destLng = &la, &lo
	}
	var orderID int64
	err = tx.QueryRow(ctx, `INSERT INTO orders(number, customer_id, branch_id, fulfillment, status, payment_method, payment_status,
			subtotal, delivery_fee, total, address, dest_lat, dest_lng, distance_km, eta_minutes, erx_id, pickup_code, auto_demo, idempotency_key,
			handover_code, addr_apartment, addr_entrance, addr_floor, addr_intercom, courier_comment, recipient_name, recipient_phone, source)
		VALUES ('DG-' || lpad(nextval('order_number_seq')::text, 6, '0'), $1, $2, $3, 'confirmed', $4, $5,
			$6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16, $17,
			$18, $19, $20, $21, $22, $23, $24, $25, $26)
		RETURNING id`,
		customerID, plan.Branch.ID, plan.Fulfillment, pm, payStatus,
		plan.Subtotal, plan.DeliveryFee, plan.Total, address, destLat, destLng, plan.DistanceKm, plan.EtaMinutes, erx, pickupCode, autoDemo, key,
		handoverCode, trimmed(req.Apartment), trimmed(req.Entrance), trimmed(req.Floor), trimmed(req.Intercom), trimmed(req.CourierComment),
		trimmed(req.RecipientName), recipientPhone, source).Scan(&orderID)
	if err != nil {
		return 0, err
	}
	// qulflash tartibi bir xil bo'lishi uchun pozitsiyalar mahsulot ID bo'yicha saralanadi
	lines := append([]planLine(nil), plan.Lines...)
	sort.Slice(lines, func(i, j int) bool { return lines[i].ProductID < lines[j].ProductID })
	for _, ln := range lines {
		var itemID int64
		if err := tx.QueryRow(ctx, `INSERT INTO order_items(order_id, product_id, mode, qty, units, unit_price, line_total)
			VALUES ($1, $2, $3, $4, $5, $6, $7) RETURNING id`,
			orderID, ln.ProductID, ln.Mode, ln.Qty, ln.Units, ln.UnitPrice, ln.LineTotal).Scan(&itemID); err != nil {
			return 0, err
		}
		if err := reserveFEFO(ctx, tx, orderID, itemID, plan.Branch.ID, ln.ProductID, ln.Units); err != nil {
			return 0, err
		}
	}
	note := "Buyurtma qabul qilindi (naqd to'lov)"
	if payStatus == "paid" {
		note = "To'lov qabul qilindi (DEMO imitatsiya)"
	}
	if err := addEvent(ctx, tx, orderID, "confirmed", note); err != nil {
		return 0, err
	}
	if err := notify(ctx, tx, customerID, orderID, "confirmed"); err != nil {
		return 0, err
	}
	if err := tx.Commit(ctx); err != nil {
		return 0, err
	}
	return orderID, nil
}

// transition — holatni o'zgartiradi va ombor ta'sirini bir tranzaksiyada bajaradi (BUS-03, BUS-23, BUS-24).
func (a *App) transition(ctx context.Context, orderID int64, to, note, actor string) error {
	tx, err := a.db.Begin(ctx)
	if err != nil {
		return err
	}
	defer tx.Rollback(ctx)
	var from, ful, pay string
	var customerID int64
	if err := tx.QueryRow(ctx, `SELECT status, fulfillment, payment_status, customer_id FROM orders WHERE id = $1 FOR UPDATE`, orderID).
		Scan(&from, &ful, &pay, &customerID); err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return newErr(http.StatusNotFound, "not_found", "Buyurtma topilmadi", nil)
		}
		return err
	}
	if !canTransition(from, to) {
		return newErr(http.StatusConflict, "invalid_status_transition", fmt.Sprintf("%s → %s o'tishiga ruxsat yo'q", from, to),
			map[string]any{"from": from, "to": to})
	}
	if to == "in_transit" && ful != "delivery" {
		return newErr(http.StatusConflict, "invalid_status_transition", "Olib ketish buyurtmasi yo'lga chiqmaydi", nil)
	}
	switch to {
	case "ready":
		_, err = tx.Exec(ctx, `UPDATE orders SET status = $2, ready_at = now(), updated_at = now() WHERE id = $1`, orderID, to)
	case "in_transit":
		_, err = tx.Exec(ctx, `UPDATE orders SET status = $2, in_transit_at = now(), updated_at = now() WHERE id = $1`, orderID, to)
	case "delivered":
		if err = consumeReservations(ctx, tx, orderID, actor); err == nil {
			newPay := pay
			if pay == "cash_on_delivery" {
				newPay = "paid"
			}
			_, err = tx.Exec(ctx, `UPDATE orders SET status = $2, payment_status = $3, delivered_at = now(), updated_at = now() WHERE id = $1`, orderID, to, newPay)
		}
	case "cancelled", "returned":
		if err = releaseReservations(ctx, tx, orderID); err == nil {
			newPay := pay
			if pay == "paid" {
				newPay = "refunded"
			} else if pay == "cash_on_delivery" {
				newPay = "not_charged"
			}
			if to == "cancelled" {
				_, err = tx.Exec(ctx, `UPDATE orders SET status = $2, payment_status = $3, cancelled_at = now(), cancel_reason = $4, updated_at = now() WHERE id = $1`,
					orderID, to, newPay, note)
			} else {
				_, err = tx.Exec(ctx, `UPDATE orders SET status = $2, payment_status = $3, updated_at = now() WHERE id = $1`, orderID, to, newPay)
			}
		}
	default:
		_, err = tx.Exec(ctx, `UPDATE orders SET status = $2, updated_at = now() WHERE id = $1`, orderID, to)
	}
	if err != nil {
		return err
	}
	if err := addEvent(ctx, tx, orderID, to, note); err != nil {
		return err
	}
	if err := notify(ctx, tx, customerID, orderID, to); err != nil {
		return err
	}
	if err := tx.Commit(ctx); err != nil {
		return err
	}
	a.audit(ctx, actor, "status:"+to, "order", orderID, note)
	return nil
}

func (a *App) loadOrder(ctx context.Context, id int64) (*orderDTO, error) {
	o := &orderDTO{}
	err := a.db.QueryRow(ctx, `SELECT o.id, o.number, o.customer_id, o.status, o.fulfillment, o.payment_method, o.payment_status,
			o.subtotal, o.delivery_fee, o.total, o.address, o.dest_lat, o.dest_lng, o.distance_km, o.eta_minutes, o.erx_id, o.pickup_code,
			o.auto_demo, o.created_at, o.ready_at, o.in_transit_at, o.delivered_at, o.cancelled_at, o.cancel_reason,
			b.id, b.code, b.name, b.district, b.address, b.lat, b.lng, b.status, b.is_24_7,
			o.handover_code, o.erx_verified_by, o.erx_verified_at, o.addr_apartment, o.addr_entrance, o.addr_floor, o.addr_intercom,
			o.courier_comment, o.recipient_name, o.recipient_phone, o.source
		FROM orders o JOIN branches b ON b.id = o.branch_id WHERE o.id = $1`, id).Scan(
		&o.ID, &o.Number, &o.CustomerID, &o.Status, &o.Fulfillment, &o.PaymentMethod, &o.PaymentStatus,
		&o.Subtotal, &o.DeliveryFee, &o.Total, &o.Address, &o.DestLat, &o.DestLng, &o.DistanceKm, &o.EtaMinutes, &o.ErxID, &o.PickupCode,
		&o.AutoDemo, &o.CreatedAt, &o.ReadyAt, &o.InTransitAt, &o.DeliveredAt, &o.CancelledAt, &o.CancelReason,
		&o.Branch.ID, &o.Branch.Code, &o.Branch.Name, &o.Branch.District, &o.Branch.Address, &o.Branch.Lat, &o.Branch.Lng, &o.Branch.Status, &o.Branch.Is247,
		&o.HandoverCode, &o.ErxVerifiedBy, &o.ErxVerifiedAt, &o.Apartment, &o.Entrance, &o.Floor, &o.Intercom,
		&o.CourierComment, &o.RecipientName, &o.RecipientPhone, &o.Source)
	if err != nil {
		return nil, err
	}
	rows, err := a.db.Query(ctx, `SELECT oi.id, oi.product_id, p.name, oi.mode, oi.qty, oi.units, oi.unit_price, oi.line_total,
			p.is_rx, p.form, p.unit_name_uz, p.unit_name_ru, p.units_per_pack
		FROM order_items oi JOIN products p ON p.id = oi.product_id WHERE oi.order_id = $1 ORDER BY oi.id`, id)
	if err != nil {
		return nil, err
	}
	o.Items = []orderItemDTO{}
	for rows.Next() {
		var it orderItemDTO
		if err := rows.Scan(&it.itemID, &it.ProductID, &it.Name, &it.Mode, &it.Qty, &it.Units, &it.UnitPrice, &it.LineTotal,
			&it.IsRx, &it.Form, &it.UnitNameUz, &it.UnitNameRu, &it.UnitsPerPack); err != nil {
			rows.Close()
			return nil, err
		}
		if it.IsRx {
			o.HasRx = true
		}
		o.Items = append(o.Items, it)
	}
	rows.Close()
	if err := rows.Err(); err != nil {
		return nil, err
	}
	rows, err = a.db.Query(ctx, `SELECT status, note, created_at FROM order_events WHERE order_id = $1 ORDER BY id`, id)
	if err != nil {
		return nil, err
	}
	o.Events = []orderEventDTO{}
	for rows.Next() {
		var ev orderEventDTO
		if err := rows.Scan(&ev.Status, &ev.Note, &ev.CreatedAt); err != nil {
			rows.Close()
			return nil, err
		}
		o.Events = append(o.Events, ev)
	}
	rows.Close()
	if err := rows.Err(); err != nil {
		return nil, err
	}
	a.attachCourier(ctx, o)
	o.CanCancel = o.Status == "confirmed" || o.Status == "awaiting_payment"
	if o.Fulfillment == "pickup" && o.ReadyAt != nil && o.Status == "ready" {
		d := o.ReadyAt.Add(time.Duration(a.settingInt(ctx, "pickup_hold_hours", 24)) * time.Hour)
		o.PickupDeadline = &d
	}
	return o, nil
}

// attachCourier — kuryer harakati SIMULYATSIYASI: tezlashtirilgan (demo_travel_seconds), lekin taxminiy vaqt real hisob.
func (a *App) attachCourier(ctx context.Context, o *orderDTO) {
	if o.Fulfillment != "delivery" || o.DestLat == nil || o.DestLng == nil {
		return
	}
	if o.Status != "in_transit" && o.Status != "delivered" {
		return
	}
	travelSec := float64(a.settingInt(ctx, "demo_travel_seconds", 60))
	if travelSec <= 0 {
		travelSec = 60
	}
	progress := 1.0
	if o.Status == "in_transit" && o.InTransitAt != nil {
		progress = math.Min(1, time.Since(*o.InTransitAt).Seconds()/travelSec)
	}
	pos := lerp(point{Lat: o.Branch.Lat, Lng: o.Branch.Lng}, point{Lat: *o.DestLat, Lng: *o.DestLng}, progress)
	travelMin := o.EtaMinutes - int(a.settingInt(ctx, "prep_minutes", 10))
	if travelMin < 1 {
		travelMin = 1
	}
	o.Courier = &courierDTO{
		Name:                     "Kuryer (simulyatsiya)",
		Lat:                      pos.Lat,
		Lng:                      pos.Lng,
		Progress:                 math.Round(progress*100) / 100,
		Simulated:                true,
		RemainingMinutesEstimate: int(math.Ceil(float64(travelMin) * (1 - progress))),
	}
}

// --- mijoz endpointlari ---

func (a *App) handleCreateOrder(w http.ResponseWriter, r *http.Request) {
	c := claimsFrom(r)
	ctx := r.Context()
	key := strings.TrimSpace(r.Header.Get("Idempotency-Key"))
	if key == "" || len(key) > 100 {
		writeError(w, http.StatusBadRequest, "idempotency_key_required", "Idempotency-Key sarlavhasi kerak (masalan, UUID)", nil)
		return
	}
	if id, ok := a.existingOrder(ctx, c.Sub, key); ok {
		a.writeOrder(w, ctx, id, http.StatusOK)
		return
	}
	var req checkoutReq
	if !decodeJSON(w, r, &req) {
		return
	}
	pm := strings.ToLower(strings.TrimSpace(req.PaymentMethod))
	if !paymentMethods[pm] {
		writeError(w, http.StatusUnprocessableEntity, "validation_error", "payment_method: payme, click, card yoki cash", nil)
		return
	}
	if err := a.applySavedAddress(ctx, c.Sub, &req); err != nil {
		writeAPIError(w, err)
		return
	}
	plan, err := a.buildPlan(ctx, req)
	if err != nil {
		writeAPIError(w, err)
		return
	}
	allowed := false
	for _, m := range plan.PaymentMethods {
		if m == pm {
			allowed = true
		}
	}
	if !allowed { // D-54
		writeError(w, http.StatusUnprocessableEntity, "payment_method_not_allowed", "Kuryer orqali yetkazishda faqat onlayn to'lov: Payme, Click yoki karta",
			map[string]any{"allowed": plan.PaymentMethods})
		return
	}
	erx := strings.TrimSpace(req.ErxID)
	if plan.RequiresErx && len(erx) < 4 {
		writeError(w, http.StatusUnprocessableEntity, "erx_required", "Retseptli dori uchun e-retsept ID kiriting (DEMO: istalgan 4+ belgili ID qabul qilinadi)", nil)
		return
	}
	autoDemo := true
	if req.AutoDemo != nil {
		autoDemo = *req.AutoDemo
	}
	id, err := a.placeOrder(ctx, c.Sub, key, pm, erx, autoDemo, strings.TrimSpace(req.Address), plan, req)
	if err != nil {
		if isUniqueViolation(err) {
			if existing, ok := a.existingOrder(ctx, c.Sub, key); ok {
				a.writeOrder(w, ctx, existing, http.StatusOK)
				return
			}
		}
		writeAPIError(w, err)
		return
	}
	a.writeOrder(w, ctx, id, http.StatusCreated)
}

func (a *App) existingOrder(ctx context.Context, customerID int64, key string) (int64, bool) {
	var id int64
	if err := a.db.QueryRow(ctx, `SELECT id FROM orders WHERE customer_id = $1 AND idempotency_key = $2`, customerID, key).Scan(&id); err != nil {
		return 0, false
	}
	return id, true
}

func (a *App) writeOrder(w http.ResponseWriter, ctx context.Context, id int64, status int) {
	o, err := a.loadOrder(ctx, id)
	if err != nil {
		serverError(w, err)
		return
	}
	writeJSON(w, status, o)
}

func (a *App) handleMyOrders(w http.ResponseWriter, r *http.Request) {
	c := claimsFrom(r)
	rows, err := a.db.Query(r.Context(), `SELECT o.id, o.number, o.status, o.fulfillment, o.total, o.created_at, b.name,
			(SELECT COUNT(*) FROM order_items oi WHERE oi.order_id = o.id)
		FROM orders o JOIN branches b ON b.id = o.branch_id
		WHERE o.customer_id = $1 ORDER BY o.created_at DESC LIMIT 100`, c.Sub)
	if err != nil {
		serverError(w, err)
		return
	}
	defer rows.Close()
	type row struct {
		ID          int64     `json:"id"`
		Number      string    `json:"number"`
		Status      string    `json:"status"`
		Fulfillment string    `json:"fulfillment"`
		Total       int64     `json:"total"`
		CreatedAt   time.Time `json:"created_at"`
		BranchName  string    `json:"branch_name"`
		ItemsCount  int64     `json:"items_count"`
	}
	items := []row{}
	for rows.Next() {
		var x row
		if err := rows.Scan(&x.ID, &x.Number, &x.Status, &x.Fulfillment, &x.Total, &x.CreatedAt, &x.BranchName, &x.ItemsCount); err != nil {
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

func (a *App) customerOrder(w http.ResponseWriter, r *http.Request) (*orderDTO, bool) {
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
	if o.CustomerID != c.Sub {
		writeError(w, http.StatusNotFound, "not_found", "Buyurtma topilmadi", nil)
		return nil, false
	}
	return o, true
}

func (a *App) handleMyOrder(w http.ResponseWriter, r *http.Request) {
	if o, ok := a.customerOrder(w, r); ok {
		writeJSON(w, http.StatusOK, o)
	}
}

func (a *App) handleCancelMyOrder(w http.ResponseWriter, r *http.Request) {
	o, ok := a.customerOrder(w, r)
	if !ok {
		return
	}
	if o.Status != "confirmed" && o.Status != "awaiting_payment" {
		writeError(w, http.StatusConflict, "invalid_status_transition", "Buyurtma yig'ila boshlangan — bekor qilish uchun qo'llab-quvvatlashga murojaat qiling", nil)
		return
	}
	ctx := r.Context()
	if err := a.transition(ctx, o.ID, "cancelled", "Mijoz bekor qildi", actorOf(claimsFrom(r))); err != nil {
		writeAPIError(w, err)
		return
	}
	a.writeOrder(w, ctx, o.ID, http.StatusOK)
}

func (a *App) handleNotifications(w http.ResponseWriter, r *http.Request) {
	c := claimsFrom(r)
	rows, err := a.db.Query(r.Context(), `SELECT id, order_id, title, body, title_ru, body_ru, created_at, read_at
		FROM notifications WHERE customer_id = $1 ORDER BY id DESC LIMIT 50`, c.Sub)
	if err != nil {
		serverError(w, err)
		return
	}
	defer rows.Close()
	type note struct {
		ID        int64      `json:"id"`
		OrderID   *int64     `json:"order_id"`
		Title     string     `json:"title"`
		Body      string     `json:"body"`
		TitleRu   string     `json:"title_ru"`
		BodyRu    string     `json:"body_ru"`
		CreatedAt time.Time  `json:"created_at"`
		ReadAt    *time.Time `json:"read_at"`
	}
	items := []note{}
	for rows.Next() {
		var n note
		if err := rows.Scan(&n.ID, &n.OrderID, &n.Title, &n.Body, &n.TitleRu, &n.BodyRu, &n.CreatedAt, &n.ReadAt); err != nil {
			serverError(w, err)
			return
		}
		items = append(items, n)
	}
	if err := rows.Err(); err != nil {
		serverError(w, err)
		return
	}
	var unread int64
	_ = a.db.QueryRow(r.Context(), `SELECT COUNT(*) FROM notifications WHERE customer_id = $1 AND read_at IS NULL`, c.Sub).Scan(&unread)
	writeJSON(w, http.StatusOK, map[string]any{"items": items, "unread_count": unread})
}

// handleRegisterDevice — push token saqlanadi; haqiqiy yuborish Firebase sozlangach qo'shiladi.
func (a *App) handleRegisterDevice(w http.ResponseWriter, r *http.Request) {
	c := claimsFrom(r)
	var req struct {
		Platform string `json:"platform"`
		Token    string `json:"token"`
	}
	if !decodeJSON(w, r, &req) {
		return
	}
	platform := strings.ToLower(strings.TrimSpace(req.Platform))
	token := strings.TrimSpace(req.Token)
	if (platform != "ios" && platform != "android" && platform != "web") || token == "" {
		writeError(w, http.StatusUnprocessableEntity, "validation_error", "platform (ios, android, web) va token kerak", nil)
		return
	}
	if _, err := a.db.Exec(r.Context(), `INSERT INTO devices(customer_id, platform, token) VALUES ($1, $2, $3)
		ON CONFLICT (token) DO UPDATE SET customer_id = EXCLUDED.customer_id, platform = EXCLUDED.platform`, c.Sub, platform, token); err != nil {
		serverError(w, err)
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"registered": true, "push_enabled": false, "note": "Push yuborish Firebase sozlangach yoqiladi"})
}
