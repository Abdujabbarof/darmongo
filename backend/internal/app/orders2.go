package app

// Buyurtmalarim (S22, S23): faol / yakunlangan / bekor qilingan tablar, sonlar va mahsulot ko'rinishi (BE-12).

import (
	"net/http"
	"time"
)

var orderGroups = map[string][]string{
	"active":    {"awaiting_payment", "confirmed", "picking", "ready", "in_transit", "failed"},
	"completed": {"delivered", "returned"},
	"cancelled": {"cancelled"},
}

func (a *App) handleMyOrderList(w http.ResponseWriter, r *http.Request) {
	ctx := r.Context()
	c := claimsFrom(r)
	group := trimmed(r.URL.Query().Get("group"))
	statuses, ok := orderGroups[group]
	if group != "" && !ok {
		writeError(w, http.StatusUnprocessableEntity, "validation_error", "group: active, completed yoki cancelled", nil)
		return
	}
	if statuses == nil {
		statuses = []string{} // bo'sh massiv — barcha holatlar (NULL emas)
	}
	limit, offset := clampLimit(r, 20, 100)
	rows, err := a.db.Query(ctx, `SELECT o.id, o.number, o.status, o.fulfillment, o.total, o.created_at, o.address, o.eta_minutes,
			o.payment_method, o.payment_status, o.pickup_code, o.handover_code, b.id, b.name,
			(SELECT COUNT(*) FROM order_items oi WHERE oi.order_id = o.id),
			COALESCE((SELECT array_agg(x.product_id) FROM (SELECT oi.product_id FROM order_items oi WHERE oi.order_id = o.id ORDER BY oi.id LIMIT 3) x), '{}')
		FROM orders o JOIN branches b ON b.id = o.branch_id
		WHERE o.customer_id = $1 AND (cardinality($2::text[]) = 0 OR o.status = ANY($2::text[]))
		ORDER BY o.created_at DESC LIMIT $3 OFFSET $4`, c.Sub, statuses, limit, offset)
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
		Total         int64     `json:"total"`
		CreatedAt     time.Time `json:"created_at"`
		Address       string    `json:"address"`
		EtaMinutes    int       `json:"eta_minutes"`
		PaymentMethod string    `json:"payment_method"`
		PaymentStatus string    `json:"payment_status"`
		PickupCode    string    `json:"pickup_code,omitempty"`
		HandoverCode  string    `json:"handover_code,omitempty"`
		BranchID      int64     `json:"branch_id"`
		BranchName    string    `json:"branch_name"`
		ItemsCount    int64     `json:"items_count"`
		PreviewIDs    []int64   `json:"preview_product_ids"`
		CanCancel     bool      `json:"can_cancel"`
		CanTrack      bool      `json:"can_track"`
		CanReorder    bool      `json:"can_reorder"`
	}
	items := []row{}
	for rows.Next() {
		var x row
		if err := rows.Scan(&x.ID, &x.Number, &x.Status, &x.Fulfillment, &x.Total, &x.CreatedAt, &x.Address, &x.EtaMinutes,
			&x.PaymentMethod, &x.PaymentStatus, &x.PickupCode, &x.HandoverCode, &x.BranchID, &x.BranchName, &x.ItemsCount, &x.PreviewIDs); err != nil {
			serverError(w, err)
			return
		}
		x.CanCancel = x.Status == "confirmed" || x.Status == "awaiting_payment"
		x.CanTrack = x.Fulfillment == "delivery" && (x.Status == "in_transit" || x.Status == "ready" || x.Status == "picking" || x.Status == "confirmed")
		x.CanReorder = x.Status == "delivered" || x.Status == "cancelled" || x.Status == "returned"
		if x.Status != "ready" { // olish kodi faqat tayyor bo'lganda ko'rsatiladi; kuryer kodi — yo'lda
			x.PickupCode = ""
		}
		if x.Status != "in_transit" && x.Status != "ready" && x.Status != "picking" && x.Status != "confirmed" {
			x.HandoverCode = ""
		}
		items = append(items, x)
	}
	if err := rows.Err(); err != nil {
		serverError(w, err)
		return
	}
	counts := map[string]int64{}
	for g, st := range orderGroups {
		var n int64
		if err := a.db.QueryRow(ctx, `SELECT COUNT(*) FROM orders WHERE customer_id = $1 AND status = ANY($2::text[])`, c.Sub, st).Scan(&n); err != nil {
			serverError(w, err)
			return
		}
		counts[g] = n
	}
	writeJSON(w, http.StatusOK, map[string]any{"items": items, "counts": counts, "limit": limit, "offset": offset})
}
