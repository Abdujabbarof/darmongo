# DarmonGo demo backend — arxitektura

Versiya: 0.2 · Sana: 09.11.2026 · Holat: DEMO (investor uchun), Figma v3.2 bilan moslashtirilgan

Bu hujjat **demo backend’ining** ichki tuzilishini tushuntiradi. Butun tizimning (MVP) arxitekturasi —
**04 — System Architecture** hujjatida. API’ning to‘liq tavsifi — Swagger’da (`/swagger`, `internal/app/docs/openapi.yaml`).
Diagrammalar Mermaid’da — GitHub ularni avtomatik chizadi.

| Hujjat | Nima uchun |
|---|---|
| `README.md` | Ishga tushirish, Swagger’da sinash, demo hisoblari, GitHub’ga joylash |
| `docs/ARCHITECTURE.md` (ushbu) | Komponentlar, qarorlar, ma’lumotlar modeli, oqimlar, xavfsizlik, sozlamalar |
| `internal/app/docs/openapi.yaml` | API kontrakti: endpointlar, so‘rov va javob sxemalari, misollar |
| 03 — TZ, 04 — System Architecture | Loyiha darajasidagi talablar va MVP arxitekturasi |

---

## 1. Doira

**Kiritilgan:** mijoz kirishi (telefon + demo kod), katalog va qidiruv, analoglar, filiallar va mavjudlik,
savatni hisoblash (filial, narx, yetkazish narxi, taxminiy vaqt), buyurtma va FEFO bo‘yicha band qilish, holatlar
mashinasi, kuryer simulyatsiyasi, bildirishnomalar (ilova ichida), admin panel API’lari (dashboard, dorilar,
filiallar, ombor, partiya kirimi, buyurtmalar, sozlamalar, audit).

**Kiritilmagan (MVP’da):** haqiqiy SMS, to‘lov, fiskal chek, «Asl Belgisi», e-retsept, kassa va Yandex Delivery
integratsiyalari; push yuborish; transfer, qaytarish va hisobdan chiqarish; refresh tokenlar; avtomatik testlar.

## 2. Umumiy ko‘rinish

```mermaid
flowchart TB
  subgraph CL["Klientlar"]
    MOB["Flutter mijoz ilovasi<br/>iOS, Android"]
    WEB["Next.js: mijoz sayti va Admin panel"]
    SW["Swagger UI"]
  end
  subgraph API["Go backend — bitta jarayon"]
    MW["Middleware: recover → log → CORS → JWT va rol"]
    H["Handlerlar: auth, catalog, checkout, orders, admin, settings"]
    SIM["Avto-demo simulyatori<br/>goroutine, har 1 soniya"]
  end
  DB[("PostgreSQL 16<br/>pg_trgm")]
  CL -->|"HTTPS / JSON, Bearer token"| MW --> H
  H --> DB
  SIM --> DB
```

Backend — **bitta Go jarayoni** (Modular Monolith’ning soddalashtirilgan ko‘rinishi). Holatni faqat PostgreSQL saqlaydi;
jarayonni qayta ishga tushirish ma’lumotga ta’sir qilmaydi.

## 3. Texnik qarorlar

| № | Qaror | Sabab | MVP’da nima o‘zgaradi |
|---|---|---|---|
| A1 | Go 1.24, standart `net/http` (metod + yo‘l namunalari) | Minimal bog‘liqlik, tez ishga tushish | Modullar alohida paketlarga (`internal/<modul>`) ajratiladi |
| A2 | PostgreSQL + `pgx/v5` | Tranzaksiyalar, qatorni qulflash, CHECK cheklovlari, `pg_trgm` qidiruvi | O‘zgarmaydi; replika va zaxira qo‘shiladi |
| A3 | Demo’da bitta paket `internal/app` | Tez yozish va o‘qish | Modul chegaralari interfeyslar bilan (04-hujjat) |
| A4 | Migratsiyalar — kodga joylangan SQL, ishga tushishda qo‘llanadi | Qo‘shimcha vosita kerak emas | Versiyalangan migratsiya vositasi va orqaga qaytarish |
| A5 | Demo ma’lumotlari — kodga joylangan JSON, baza bo‘sh bo‘lsa yuklanadi | Har safar bir xil demo | Haqiqiy katalog importi (reestr, distribyutor fayllari) |
| A6 | JWT HS256 (standart kutubxona), mijoz 30 kun, xodim 12 soat | Oddiy va yetarli | Qisqa access + refresh token, kalit almashinuvi |
| A7 | Parollar — PBKDF2-SHA256, 120 000 iteratsiya | Standart kutubxona bilan xavfsiz xesh | argon2id yoki bcrypt |
| A8 | Avto-demo — fon goroutine | Kuryer ilovasisiz jarayonni ko‘rsatish | Haqiqiy kuryer ilovasi, navbat va hodisalar |
| A9 | Swagger UI — CDN’dan, spetsifikatsiya qo‘lda yozilgan | Tez | Spetsifikatsiya kod bilan sinxron tekshiriladi |

## 4. Kod tuzilmasi

| Fayl | Mas’uliyat |
|---|---|
| `cmd/api/main.go` | Konfiguratsiya, HTTP server, simulyatorni ishga tushirish, to‘xtash signallari |
| `internal/app/app.go` | Bazaga ulanish (qayta urinish bilan), migratsiyalar, audit yozuvi |
| `internal/app/config.go` | Muhit o‘zgaruvchilari |
| `internal/app/server.go` | Barcha marshrutlar va rollar |
| `internal/app/httpx.go` | JSON javoblar, xato formati, middleware, rol tekshiruvi |
| `internal/app/auth.go` | JWT, PBKDF2, telefon + kod, xodim logini |
| `internal/app/catalog.go` | Toifalar, qidiruv, mahsulot kartasi, analoglar, filiallar, mavjudlik |
| `internal/app/checkout.go` | Savatni hisoblash: qoidalar, filial tanlash, narx, yetkazish narxi, taxminiy vaqt |
| `internal/app/orders.go` | Buyurtma, FEFO band qilish, holatlar mashinasi, ombor ta’siri, kuryer simulyatsiyasi |
| `internal/app/sim.go` | Avto-demo va muddati o‘tgan band qilishlarni bekor qilish |
| `internal/app/admin.go` | Dashboard, dorilar, filiallar, ombor, partiya kirimi, buyurtmalar, audit |
| `internal/app/settings.go` | Sozlamalarni o‘qish va o‘zgartirish |
| `internal/app/geo.go` | Masofa (haversine), yetkazish hududi (ko‘pburchak) |
| `internal/app/seed.go` | Demo ma’lumotlarini yuklash |
| `internal/app/migrations/001_init.sql` | Baza sxemasi |

## 5. So‘rov hayot sikli

1. `withRecover` — kutilmagan panikani 500 xatosiga aylantiradi.
2. `withLogging` — metod, yo‘l, holat kodi va vaqtni yozadi.
3. `withCORS` — demo’da barcha manbalarga ruxsat (serverga chiqarishda domen bilan cheklanadi).
4. `requireRole` — `Authorization: Bearer` tokenini tekshiradi, rolni **server tomonida** nazorat qiladi.
5. Handler — biznes qoidalari, baza tranzaksiyasi, JSON javob.

Xato formati hamma joyda bir xil: `{"error": "kod", "message": "matn", "details": {...}}`.

## 6. Ma’lumotlar modeli

```mermaid
erDiagram
  BRANCHES ||--o{ STOCK_BALANCES : "qoldiq"
  BRANCHES ||--o{ BRANCH_STATUS_HISTORY : "holat tarixi"
  BRANCHES ||--o{ ORDERS : "bajaradi"
  CATEGORIES ||--o{ PRODUCTS : "toifa"
  PRODUCTS ||--o{ BATCHES : "partiyalar"
  PRODUCTS ||--o{ PRICE_HISTORY : "narx tarixi"
  BATCHES ||--o{ STOCK_BALANCES : "qoldiq"
  BATCHES ||--o{ STOCK_MOVEMENTS : "harakatlar"
  CUSTOMERS ||--o{ ORDERS : "buyurtmalar"
  ORDERS ||--|{ ORDER_ITEMS : "pozitsiyalar"
  ORDER_ITEMS ||--o{ RESERVATIONS : "band qilish"
  STOCK_BALANCES ||--o{ RESERVATIONS : "qaysi partiyadan"
  ORDERS ||--o{ ORDER_EVENTS : "voqealar"
  CUSTOMERS ||--o{ NOTIFICATIONS : "xabarlar"
  CUSTOMERS ||--o{ DEVICES : "push tokenlar"
  BRANCHES {
    bigint id PK
    text code UK
    text status "planned active closed_temp archived"
    float lat
    float lng
  }
  PRODUCTS {
    bigint id PK
    text sku UK
    text inn "analoglar uchun"
    bool is_rx
    bigint pack_price
    int units_per_pack
    bool partial_sale_allowed
    bool cold_chain
  }
  BATCHES {
    bigint id PK
    bigint product_id FK
    text series
    date expiry_date
    text status
  }
  STOCK_BALANCES {
    bigint branch_id PK
    bigint batch_id PK
    int on_hand "CHECK >= 0"
    int reserved "CHECK <= on_hand"
  }
  STOCK_MOVEMENTS {
    bigint id PK
    int qty "plus yoki minus"
    text type "receipt sale"
  }
  ORDERS {
    bigint id PK
    text number UK
    text status
    text fulfillment
    bigint total
    int eta_minutes
    text idempotency_key "mijoz bo'yicha unikal"
  }
  RESERVATIONS {
    bigint id PK
    int qty
    text status "active consumed released"
  }
```

Qo‘shimcha jadvallar: `categories`, `customers`, `staff_users`, `order_items`, `order_events`, `notifications`,
`devices`, `price_history`, `branch_status_history`, `settings`, `audit_log`, `demo_daily_sales` (dashboard uchun statik tarix).

### Ombor qoidalari

- Qoldiq **asosiy birlikda** saqlanadi: bo‘lib sotiladigan dorida — blister yoki paketcha, qolganlarida — qadoq.
  Butun qadoq sotilganda `units = qty × units_per_pack`.
- **Mavjud qoldiq** = `on_hand − reserved`; faqat `available` holatdagi, muddati o‘tmagan partiyalar va faol filiallar.
- Bazadagi cheklovlar: `on_hand ≥ 0`, `reserved ≥ 0`, `reserved ≤ on_hand` — manfiy qoldiq jismonan mumkin emas.
- Har bir o‘zgarish `stock_movements` jurnaliga yoziladi (`receipt`, `sale`); balans shu tranzaksiyada yangilanadi.
- Filial, mahsulot va buyurtmalar o‘chirilmaydi (`ON DELETE RESTRICT`); filial — faqat arxivlanadi.

## 7. Asosiy oqimlar

### 7.1. Savatni hisoblash (`POST /api/v1/checkout/quote`)

```mermaid
flowchart TB
  A["So'rov: dorilar, olib ketish yoki yetkazish, koordinata"] --> B{"Yetkazish?"}
  B -->|"ha"| C{"Manzil Toshkent hududidami?"}
  C -->|"yo'q"| X1["422 delivery_out_of_zone"]
  C -->|"ha"| D
  B -->|"yo'q"| D["Takroriy pozitsiyalarni birlashtirish"]
  D --> E["Qoidalar: bo'lib sotish ruxsati, Rx sozlamasi, sovuq zanjir"]
  E --> F["Har filial bo'yicha mavjud qoldiq"]
  F --> G{"Mijoz filialni o'zi tanladimi?"}
  G -->|"ha"| H{"U filialda hammasi bormi?"}
  H -->|"yo'q"| X2["409 insufficient_stock + analoglar"]
  H -->|"ha"| J
  G -->|"yo'q"| I["Filiallar masofa bo'yicha; hammasi bor birinchisi"]
  I -->|"topilmadi"| X2
  I -->|"topildi"| J["Narx; yetkazish narxi; taxminiy vaqt"]
```

- **Yetkazish narxi:** tovarlar summasi ≤ `free_delivery_threshold` bo‘lsa — `delivery_fee`, aks holda 0.
- **Taxminiy vaqt:** `prep_minutes + ceil(masofa × route_detour_factor ÷ courier_speed_kmh × 60)`;
  olib ketishda — faqat `prep_minutes`.
- **Bo‘lib sotish narxi:** `ceil(pack_price ÷ units_per_pack ÷ 100) × 100`.

### 7.2. Buyurtma berish (`POST /api/v1/orders`)

```mermaid
sequenceDiagram
  participant C as Klient
  participant API as Backend
  participant DB as PostgreSQL
  C->>API: POST /orders + Idempotency-Key
  API->>DB: Shu kalit bilan buyurtma bormi?
  alt bor
    API-->>C: 200, avvalgi buyurtma
  else yo'q
    API->>API: Savatni hisoblash (7.1)
    API->>DB: BEGIN
    API->>DB: Buyurtma va pozitsiyalar (mahsulot ID bo'yicha tartibda)
    API->>DB: FEFO: partiyalarni FOR UPDATE bilan qulflash, reserved oshirish
    API->>DB: Voqea va bildirishnoma
    API->>DB: COMMIT
    API-->>C: 201, buyurtma
  end
```

- Bir xil kalit bilan takroriy so‘rov yangi buyurtma yaratmaydi (internet uzilsa xavfsiz qayta yuborish).
- Ikki mijoz oxirgi donani bir vaqtda olmoqchi bo‘lsa, qator qulfi tufayli faqat biri muvaffaqiyatli bo‘ladi,
  ikkinchisi `409 insufficient_stock` oladi.
- Pozitsiyalar bir xil tartibda qulflanadi — o‘zaro qulflanib qolish (deadlock) ehtimoli kamayadi.

### 7.3. Buyurtma holatlari va ombor ta’siri

```mermaid
stateDiagram-v2
  [*] --> confirmed
  confirmed --> picking
  confirmed --> cancelled
  picking --> ready
  picking --> cancelled
  ready --> in_transit: yetkazish
  ready --> delivered: olib ketish
  ready --> cancelled: 24 soatda olib ketilmadi
  in_transit --> delivered
  in_transit --> failed
  failed --> in_transit: qayta yetkazish
  failed --> returned
  delivered --> [*]
  cancelled --> [*]
  returned --> [*]
```

| O‘tish | Ombor | To‘lov holati |
|---|---|---|
| → `delivered` | Band → sotuv: `on_hand` va `reserved` kamayadi, `sale` harakati yoziladi | naqd bo‘lsa → `paid` |
| → `cancelled`, `returned` | Band yechiladi: `reserved` kamayadi | `paid` → `refunded`, naqd → `not_charged` |
| Boshqalar | O‘zgarmaydi | O‘zgarmaydi |

Har o‘tish: holatlar jadvali tekshiriladi, `order_events` va bildirishnoma (uz/ru) yoziladi, audit jurnaliga tushadi.

### 7.4. Avto-demo simulyatori

Har soniyada `auto_demo = true` bo‘lgan faol buyurtmalar tekshiriladi:

| Shart | O‘tish |
|---|---|
| Yaratilganiga `demo_ready_seconds ÷ 3` bo‘ldi | `confirmed → picking` |
| Yaratilganiga `demo_ready_seconds` (10 s) bo‘ldi | `picking → ready` |
| Yetkazish, tayyor bo‘lganiga 2 s | `ready → in_transit` |
| Yo‘lga chiqqaniga `demo_travel_seconds` (60 s) | `in_transit → delivered` |
| Olib ketish, tayyor bo‘lganiga `pickup_hold_hours` | `→ cancelled` |

Kuryer koordinatasi so‘rov paytida hisoblanadi: filial va manzil orasida to‘g‘ri chiziq bo‘ylab
`progress = o'tgan vaqt ÷ demo_travel_seconds`. `remaining_minutes_estimate` — real taxminiy vaqtning qolgan qismi.
`auto_demo: false` bilan yaratilgan buyurtmani faqat admin qo‘lda boshqaradi.

### 7.5. Filial hayot sikli

```mermaid
stateDiagram-v2
  [*] --> planned: yaratish
  [*] --> active: yaratish
  planned --> active
  planned --> archived
  active --> closed_temp: vaqtincha yopish
  closed_temp --> active: qayta ochish
  active --> archived
  closed_temp --> archived
  archived --> active: qayta faollashtirish
```

Arxivlash faqat ochiq buyurtma va qoldiq bo‘lmaganda mumkin. Har o‘tish `branch_status_history`ga yoziladi;
arxivdagi filialning barcha tarixi saqlanadi.

## 8. Xavfsizlik

| Soha | Demo’da | Serverga chiqarishdan oldin |
|---|---|---|
| Rollar | `customer`, `super_admin`, `branch_staff`; tekshiruv server tomonida | O‘zgarmaydi; MVP’da 11 ta rol (03-TZ) |
| Filial doirasi | Filial xodimi faqat o‘z filiali (`scopeBranch`); boshqa filial so‘rovi — 403 yoki 404 | O‘zgarmaydi |
| Mijoz ma’lumoti | Mijoz faqat o‘z buyurtmalarini ko‘radi | O‘zgarmaydi |
| Sirlar | `JWT_SECRET` muhit o‘zgaruvchisi | Kuchli tasodifiy qiymat; repozitoriyda saqlanmaydi |
| Parollar | PBKDF2; demo parollari README’da | Demo hisoblari o‘chiriladi yoki parollar almashtiriladi |
| CORS | Hammaga ochiq | Faqat DarmonGo domenlari |
| Audit | Login, narx, filial, buyurtma holati, sozlamalar | O‘zgarmaydi |
| Transport | Lokal HTTP | HTTPS (reverse proxy va sertifikat) |

## 9. Sozlamalar

`GET/PUT /api/v1/admin/settings` (faqat Super Admin). Qiymatlar kod o‘zgartirmasdan ta’sir qiladi.

| Kalit | Standart | Ma’nosi |
|---|---|---|
| `delivery_fee` | 15000 | Yetkazish narxi, so‘m |
| `free_delivery_threshold` | 150000 | Shundan **ko‘p** xaridda yetkazish bepul |
| `prep_minutes` | 10 | Tayyorlash vaqti (taxminiy vaqtga qo‘shiladi) |
| `courier_speed_kmh` | 20 | Kuryerning o‘rtacha tezligi |
| `route_detour_factor` | 1.3 | To‘g‘ri chiziqdan yo‘l masofasiga koeffitsient |
| `demo_ready_seconds` | 10 | Avto-demo: tayyor bo‘lish vaqti |
| `demo_travel_seconds` | 60 | Avto-demo: kuryer yo‘li |
| `reservation_ttl_minutes` | 15 | To‘lov kutilganda band muddati |
| `pickup_hold_hours` | 24 | Olib ketishni kutish muddati |
| `courier_accept_seconds` | 120 | Kuryer javobi (MVP’da ishlatiladi) |
| `rx_online_enabled` | true | Retseptli dorini onlayn buyurtma qilish |
| `cold_chain_delivery_enabled` | false | Sovuq zanjir dorisini yetkazish |
| `demo_otp_code` | 1111 | Demo kirish kodi |
| `expiry_warning_days` | 60 | «Muddati yaqin» chegarasi |
| `low_stock_units` | 5 | «Kam qoldiq» chegarasi |

## 10. Xato kodlari

`validation_error` (422), `unauthorized` (401), `forbidden` (403), `not_found` (404), `idempotency_key_required` (400),
`insufficient_stock` (409), `branch_not_active` (409), `branch_has_open_orders` (409), `branch_has_stock` (409),
`invalid_status_transition` (409), `approval_required` (409), `batch_conflict` (409), `conflict` (409),
`partial_sale_not_allowed` (422), `rx_not_allowed_online` (422), `erx_required` (422), `cold_chain_pickup_only` (422),
`delivery_out_of_zone` (422), `expired_batch` (422), `otp_invalid` (401), `internal_error` (500).

## 11. Demo’dan MVP’ga o‘tish

1. `internal/app`ni modullarga ajratish: identity, branches, catalog, pricing, inventory, orders, payments, delivery,
   procurement, prescriptions, compliance, notifications, reporting, audit (04-hujjat).
2. Integratsiya adapterlari: tayyor kassa dasturi, fiskal chek, «Asl Belgisi», to‘lov provayderlari, SMS (ikki provayder),
   Firebase push, xarita, Yandex Delivery.
3. Ombor: transferlar («yo‘lda» holati), qaytarish, hisobdan chiqarish, inventarizatsiya, karantin, markirovka kodlari.
4. Ishonchlilik: outbox, to‘lov sverkasi, monitoring, zaxira nusxa va tiklash.
5. Avtomatik testlar (07 — Test Cases asosida).

## 12. Testlar holati

Avtomatik testlar hali yo‘q. Birinchi navbatdagilar: savatni hisoblash va filial tanlash, FEFO band qilish va
parallel buyurtmalar, holatlar mashinasi, rol va filial doirasi (QA-011, QA-020, QA-026, QA-031 va boshqalar).

## 13. v0.2 — Figma dizayni bilan moslashtirish

| Qism | Fayl | Nima qo‘shildi |
|---|---|---|
| Sxema | `migrations/002_figma.sql` | customer_addresses, favorites, prescriptions, tags, product_tags, goods_receipts, banners, pages, feedback; toifalar daraxti; mahsulot va buyurtma ustunlari |
| Demo ma’lumot | `seeddata/figma_data.sql` | Toifalar daraxti, brend va mamlakat, xitlar, narx pasayishi, simptom teglari, bannerlar, sahifalar — bir marta (`data_figma_v1`) |
| Ishga tushish | `extras.go` | Yangi sozlamalarni qo‘shish, demo ma’lumotni qo‘llash, ixtiyoriy mijoz tokeni |
| Katalog v2 | `catalog2.go` | Toifalar daraxti, filtr va facet’lar, mahsulot sahifasi, bosh sahifa, ma’lumotnomalar, qidiruv tavsiyalari, filial sahifasi, hudud tekshiruvi, sahifalar, murojaat, ochiq sozlamalar |
| Kabinet | `me.go` | Profil, sozlamalar, manzillar, sevimlilar, demo retseptlar, cheklar, bildirishnomalar |
| Buyurtmalar | `orders.go`, `orders2.go` | Topshirish kodi, manzil tafsilotlari, qabul qiluvchi, manba (`quick`), tablar va sonlar |
| Rasmiylashtirish | `checkout.go` | Saqlangan manzil, D-57 qoidasi, to‘lov usullari (D-54) |
| Admin v2 | `admin2.go` | Buyurtmalar ro‘yxati va doska, kod va e-retsept tekshiruvi, mahsulot va filial kartalari, kirim hujjati, audit filtrlari, dashboard bloklari |

Yangi sozlamalar: `cash_on_delivery_enabled` (false), `rx_delivery_enabled` (false), `handover_code_required` (true),
`rx_verification_required` (true), `demo_prescriptions_enabled` (true).

Xavfsizlik: olish va topshirish kodlari faqat mijozga qaytariladi; xodim kodni mijozdan so‘raydi va `PATCH /admin/orders/{id}/status` da yuboradi.
Admin ro‘yxatida mijoz telefoni niqoblanadi (`+998 90 ***-45-67`).

Yangi xato kodlari: `terms_required`, `rx_delivery_not_allowed`, `payment_method_not_allowed`, `erx_not_verified`, `handover_code_invalid`,
`receipt_lines_invalid`, `consent_required`, `limit_reached`.
