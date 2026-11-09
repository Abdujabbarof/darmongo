package app

import (
	"context"
	"log"
	"time"
)

// RunSimulator — avto-demo: buyurtma ~10 soniyada tayyor bo'ladi, kuryer yo'li tezlashtirilgan (demo_travel_seconds),
// ekrandagi taxminiy vaqt esa real masofa bo'yicha hisoblangan qiymat. Shuningdek muddati o'tgan band qilishlarni bekor qiladi.
func (a *App) RunSimulator(ctx context.Context) {
	t := time.NewTicker(time.Second)
	defer t.Stop()
	for {
		select {
		case <-ctx.Done():
			return
		case <-t.C:
			a.simStep(ctx)
		}
	}
}

func (a *App) simStep(ctx context.Context) {
	readyAfter := time.Duration(a.settingInt(ctx, "demo_ready_seconds", 10)) * time.Second
	travel := time.Duration(a.settingInt(ctx, "demo_travel_seconds", 60)) * time.Second
	hold := time.Duration(a.settingInt(ctx, "pickup_hold_hours", 24)) * time.Hour
	ttl := time.Duration(a.settingInt(ctx, "reservation_ttl_minutes", 15)) * time.Minute

	rows, err := a.db.Query(ctx, `SELECT id, status, fulfillment, auto_demo, created_at, ready_at, in_transit_at FROM orders
		WHERE status IN ('awaiting_payment', 'confirmed', 'picking', 'ready', 'in_transit')`)
	if err != nil {
		if ctx.Err() == nil {
			log.Printf("simulyator: %v", err)
		}
		return
	}
	type item struct {
		id      int64
		status  string
		ful     string
		auto    bool
		created time.Time
		ready   *time.Time
		transit *time.Time
	}
	var list []item
	for rows.Next() {
		var it item
		if err := rows.Scan(&it.id, &it.status, &it.ful, &it.auto, &it.created, &it.ready, &it.transit); err != nil {
			rows.Close()
			log.Printf("simulyator: %v", err)
			return
		}
		list = append(list, it)
	}
	rows.Close()

	now := time.Now()
	for _, it := range list {
		to, note := "", "Avto-demo"
		switch {
		case it.status == "awaiting_payment" && now.Sub(it.created) >= ttl:
			to, note = "cancelled", "To'lov muddati tugadi, band yechildi"
		case it.status == "ready" && it.ful == "pickup" && it.ready != nil && now.Sub(*it.ready) >= hold:
			to, note = "cancelled", "Olib ketish muddati tugadi"
		case !it.auto:
			// qo'lda boshqariladigan buyurtma — simulyator tegmaydi
		case it.status == "confirmed" && now.Sub(it.created) >= readyAfter/3:
			to = "picking"
		case it.status == "picking" && now.Sub(it.created) >= readyAfter:
			to = "ready"
		case it.status == "ready" && it.ful == "delivery" && it.ready != nil && now.Sub(*it.ready) >= 2*time.Second:
			to = "in_transit"
		case it.status == "in_transit" && it.transit != nil && now.Sub(*it.transit) >= travel:
			to = "delivered"
		}
		if to == "" {
			continue
		}
		if err := a.transition(ctx, it.id, to, note, "system:demo"); err != nil {
			log.Printf("simulyator: buyurtma %d → %s: %v", it.id, to, err)
		}
	}
}
