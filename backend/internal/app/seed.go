package app

import (
	"context"
	"embed"
	"encoding/json"
	"fmt"
	"log"
	"math/rand"
	"time"

	"github.com/jackc/pgx/v5"
)

//go:embed seeddata/seed.json
var seedFS embed.FS

type seedFile struct {
	Categories []struct {
		Slug   string `json:"slug"`
		NameUz string `json:"name_uz"`
		NameRu string `json:"name_ru"`
	} `json:"categories"`
	Branches []struct {
		Code     string  `json:"code"`
		Name     string  `json:"name"`
		District string  `json:"district"`
		Address  string  `json:"address"`
		Lat      float64 `json:"lat"`
		Lng      float64 `json:"lng"`
	} `json:"branches"`
	Products []struct {
		SKU          string `json:"sku"`
		Name         string `json:"name"`
		NameRu       string `json:"name_ru"`
		INN          string `json:"inn"`
		Form         string `json:"form"`
		Manufacturer string `json:"manufacturer"`
		Category     string `json:"category"`
		IsRx         bool   `json:"is_rx"`
		PackPrice    int64  `json:"pack_price"`
		UnitsPerPack int    `json:"units_per_pack"`
		UnitNameUz   string `json:"unit_name_uz"`
		UnitNameRu   string `json:"unit_name_ru"`
		Partial      bool   `json:"partial_sale_allowed"`
		ColdChain    bool   `json:"cold_chain"`
	} `json:"products"`
}

// defaultSettings — Admin paneldan o'zgartiriladigan parametrlar (D-36, D-39 va demo sozlamalari).
var defaultSettings = map[string]string{
	"delivery_fee":                "15000",
	"free_delivery_threshold":     "150000",
	"reservation_ttl_minutes":     "15",
	"pickup_hold_hours":           "24",
	"courier_accept_seconds":      "120",
	"courier_speed_kmh":           "20",
	"route_detour_factor":         "1.3",
	"prep_minutes":                "10",
	"demo_ready_seconds":          "10",
	"demo_travel_seconds":         "60",
	"rx_online_enabled":           "true",
	"cold_chain_delivery_enabled": "false",
	"demo_otp_code":               "1111",
	"expiry_warning_days":         "60",
	"low_stock_units":             "5",
}

func (a *App) seedIfEmpty(ctx context.Context) error {
	var n int64
	if err := a.db.QueryRow(ctx, `SELECT COUNT(*) FROM branches`).Scan(&n); err != nil {
		return err
	}
	if n > 0 {
		return nil
	}
	raw, err := seedFS.ReadFile("seeddata/seed.json")
	if err != nil {
		return err
	}
	var sf seedFile
	if err := json.Unmarshal(raw, &sf); err != nil {
		return err
	}
	started := time.Now()
	tx, err := a.db.Begin(ctx)
	if err != nil {
		return err
	}
	defer tx.Rollback(ctx)

	for k, v := range defaultSettings {
		if _, err := tx.Exec(ctx, `INSERT INTO settings(key, value) VALUES ($1, $2) ON CONFLICT (key) DO NOTHING`, k, v); err != nil {
			return err
		}
	}
	catIDs := map[string]int64{}
	for i, c := range sf.Categories {
		var id int64
		if err := tx.QueryRow(ctx, `INSERT INTO categories(slug, name_uz, name_ru, sort) VALUES ($1, $2, $3, $4) RETURNING id`,
			c.Slug, c.NameUz, c.NameRu, i).Scan(&id); err != nil {
			return err
		}
		catIDs[c.Slug] = id
	}
	branchIDs := make([]int64, 0, len(sf.Branches))
	for _, b := range sf.Branches {
		var id int64
		if err := tx.QueryRow(ctx, `INSERT INTO branches(code, name, district, address, lat, lng) VALUES ($1, $2, $3, $4, $5, $6) RETURNING id`,
			b.Code, b.Name, b.District, b.Address, b.Lat, b.Lng).Scan(&id); err != nil {
			return err
		}
		branchIDs = append(branchIDs, id)
	}
	if len(branchIDs) == 0 {
		return fmt.Errorf("seed: filiallar yo'q")
	}
	type prodRef struct {
		id  int64
		upp int
	}
	prods := make([]prodRef, 0, len(sf.Products))
	for _, p := range sf.Products {
		catID, ok := catIDs[p.Category]
		if !ok {
			return fmt.Errorf("noma'lum toifa: %s", p.Category)
		}
		upp := p.UnitsPerPack
		if upp < 1 {
			upp = 1
		}
		var id int64
		if err := tx.QueryRow(ctx, `INSERT INTO products(sku, name, name_ru, inn, form, manufacturer, category_id, is_rx, pack_price,
				units_per_pack, unit_name_uz, unit_name_ru, partial_sale_allowed, cold_chain)
			VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14) RETURNING id`,
			p.SKU, p.Name, p.NameRu, p.INN, p.Form, p.Manufacturer, catID, p.IsRx, p.PackPrice,
			upp, p.UnitNameUz, p.UnitNameRu, p.Partial && upp > 1, p.ColdChain).Scan(&id); err != nil {
			return err
		}
		prods = append(prods, prodRef{id: id, upp: upp})
	}

	rng := rand.New(rand.NewSource(20261108))
	now := time.Now()
	batch := &pgx.Batch{}
	for pi, p := range prods {
		batchIDs := make([]int64, 0, 3)
		for bi := 0; bi < 3; bi++ {
			var exp time.Time
			switch bi {
			case 0:
				exp = now.AddDate(0, 0, 20+rng.Intn(40)) // muddati yaqin partiya (ogohlantirishlar uchun)
			case 1:
				exp = now.AddDate(0, 6+rng.Intn(12), 0)
			default:
				exp = now.AddDate(1, 6+rng.Intn(12), 0)
			}
			var id int64
			if err := tx.QueryRow(ctx, `INSERT INTO batches(product_id, series, expiry_date) VALUES ($1, $2, $3) RETURNING id`,
				p.id, fmt.Sprintf("S%04d-%d", pi+1, bi+1), exp).Scan(&id); err != nil {
				return err
			}
			batchIDs = append(batchIDs, id)
		}
		for _, br := range branchIDs {
			if rng.Float64() > 0.85 { // ~15% filialda bu dori yo'q
				continue
			}
			for bi, bid := range batchIDs {
				if bi == 0 && rng.Float64() > 0.3 {
					continue
				}
				units := (1 + rng.Intn(10)) * p.upp
				batch.Queue(`INSERT INTO stock_balances(branch_id, batch_id, on_hand) VALUES ($1, $2, $3)`, br, bid, units)
				batch.Queue(`INSERT INTO stock_movements(branch_id, batch_id, qty, type, ref_type, created_by) VALUES ($1, $2, $3, 'receipt', 'seed', 'seed')`, br, bid, units)
			}
		}
	}
	// 30 kunlik STATIK tarix — faqat grafiklar uchun, "DEMO ma'lumot" belgisi bilan ko'rsatiladi
	for d := 30; d >= 1; d-- {
		day := now.AddDate(0, 0, -d)
		for _, br := range branchIDs {
			orders := 15 + rng.Intn(25)
			avg := int64(55000 + rng.Intn(40000))
			online := int(float64(orders) * (0.70 + rng.Float64()*0.10))
			batch.Queue(`INSERT INTO demo_daily_sales(day, branch_id, orders, revenue, online_orders) VALUES ($1, $2, $3, $4, $5)`,
				day, br, orders, int64(orders)*avg, online)
		}
	}
	batch.Queue(`INSERT INTO staff_users(username, password_hash, full_name, role, branch_id) VALUES ('admin', $1, 'Super Admin', 'super_admin', NULL)`,
		hashPassword(a.cfg.adminPassword()))
	batch.Queue(`INSERT INTO staff_users(username, password_hash, full_name, role, branch_id) VALUES ('filial01', $1, 'DG-01 filial xodimi', 'branch_staff', $2)`,
		hashPassword(a.cfg.staffPassword()), branchIDs[0])
	if err := tx.SendBatch(ctx, batch).Close(); err != nil {
		return err
	}
	if err := tx.Commit(ctx); err != nil {
		return err
	}
	log.Printf("demo ma'lumotlari yuklandi: %d filial, %d mahsulot (%s)", len(branchIDs), len(prods), time.Since(started).Round(time.Millisecond))
	return nil
}
