# Figma ekranlari va API (v0.2)

UI yasashda har bir ekran uchun qaysi endpoint chaqirilishi. Ekran kodlari — «DarmonGo Web skelet v3.2» dizaynidan.
Barcha so‘rovlar: `/api/v1/...`; mijoz tokeni — `Authorization: Bearer <token>`.

## Sayt va mobil ilova

| Ekran | Endpointlar | Izoh |
|---|---|---|
| Header, filial paneli, M2 | `GET /branches?lat&lng`, `GET /geo/check?lat&lng`, `GET /settings/public` | Tanlangan filial ID’si brauzerda saqlanadi va `branch_id` sifatida yuboriladi |
| S01 Bosh sahifa | `GET /home?branch_id&lang` | Tablar: hits, price_drops, new, product_of_day; `hidden_blocks` — MVP’da yashiriladigan bloklar |
| S02 Katalog, M1 | `GET /categories` | Daraxt: yuqori daraja va `children` |
| S03 Toifa, M6 | `GET /products?category&...&facets=true` | Filtrlar: tag, form, brand, country, rx, partial, delivery, price_min/max, in_branch; sort |
| S04 Qidiruv | `GET /search/suggest?q`, `GET /products?q` | Tab sonlari — `counts` |
| S05 Alifbo harfi | `GET /products?letter=P&sort=name` | |
| S06, S07 Brendlar | `GET /brands`, `GET /brands/{name}`, `GET /products?brand=` | |
| S08, S09 Ishlab chiqaruvchilar | `GET /manufacturers?country`, `GET /manufacturers/{name}`, `GET /products?manufacturer=` | |
| S10 Dori shakllari | `GET /forms` | |
| S11, S12 Moddalar | `GET /substances`, `GET /substances/{name}`, `GET /products?inn=&sort=price_asc` | |
| S13 Mahsulot | `GET /products/{id}?branch_id`, `PUT/DELETE /me/favorites/{id}` | Sharhlar MVP’dan keyin |
| S14 Filiallarda mavjudlik | `GET /products/{id}/availability?lat&lng` | |
| S15 Savat | `POST /checkout/quote` | Savat brauzerda saqlanadi; `payment_methods` — ruxsat etilgan to‘lov usullari |
| S16, S17 Rasmiylashtirish | `POST /checkout/quote`, `GET /me/addresses`, `GET /geo/check` | Xatolar S40b’da: delivery_out_of_zone, insufficient_stock, cold_chain_pickup_only, rx_delivery_not_allowed |
| S18 To‘lov | `POST /orders` (`Idempotency-Key`) | payment_method_not_allowed (D-54), erx_required |
| S19 Qabul qilindi | `POST /orders` javobi | `pickup_code` yoki `handover_code` |
| S20 Kuzatish | `GET /orders/{id}` (har 5–10 soniyada) | `courier`, `events`, `handover_code` |
| S21, S21b, S21c Kirish | `POST /auth/otp/request`, `POST /auth/otp/verify`, `PATCH /me` | Yangi raqam: `accept_terms: true`; `is_new` bo‘lsa S21c |
| S22 Profil | `GET /me`, `PATCH /me`, `GET /orders?group=active` | `counts` — menyudagi sonlar |
| S22b, S22c Manzillar | `GET/POST /me/addresses`, `PATCH/DELETE /me/addresses/{id}` | |
| S23 Buyurtmalarim | `GET /orders?group=active|completed|cancelled` | `counts` — tab sonlari |
| S24, M7 Buyurtma va bekor qilish | `GET /orders/{id}`, `POST /orders/{id}/cancel` | `can_cancel` |
| S25 Sevimlilar | `GET /me/favorites?branch_id` | |
| S26 Retseptlarim | `GET /me/prescriptions` | DMED’gacha — demo |
| S27 Elektron cheklar | `GET /me/receipts` | Fiskal havola — kassa ulangach |
| S27b Bildirishnomalar | `GET /notifications`, `POST /notifications/{id}/read`, `POST /notifications/read-all` | |
| S27c Sozlamalar | `PATCH /me/settings`, `PATCH /me` (til) | |
| S28, S29 Dorixonalar | `GET /branches?lat&lng`, `GET /branches/{id}` | |
| S37 Hujjatlar | `GET /pages`, `GET /pages/{slug}` | |
| S38 Kontaktlar | `POST /feedback` | |
| M4 1 bosishda | `POST /orders` (`source: quick`, `fulfillment: pickup`, `payment_method: cash`) | D-55 |
| M9 Push | `POST /devices` | |

## Admin panel

| Ekran | Endpointlar | Izoh |
|---|---|---|
| A01 Kirish | `POST /admin/auth/login`, `GET /admin/me` | |
| A02 Dashboard | `GET /admin/dashboard?branch_id` | status_counts, late_orders, branch_ranking_today, large_price_changes_7d |
| A03 Mahsulotlar | `GET /admin/products?q&category&rx&partial&active&limit&offset` | `q` shtrix-kodni ham aniq topadi (BE-36) |
| A04 Mahsulot | `GET /admin/products/{id}`, `POST /admin/products`, `PATCH /admin/products/{id}` | ±30% — approval_required, `confirm_large_change: true` bilan qayta yuboriladi; `barcode` (8–14 raqam, band bo‘lsa 409 `barcode_taken`, BE-36) |
| A05 Filiallar | `GET /admin/branches` | |
| A06 Filial | `GET /admin/branches/{id}`, `POST /admin/branches`, `PATCH /admin/branches/{id}`, `PATCH /admin/branches/{id}/status` | `can_archive`, `allowed_transitions`; `phone`, `hours` (BE-35) |
| A07 Qoldiq | `GET /admin/stock?branch_id&q&expiring&low` | |
| A08 Tovar qabul qilish | `GET /admin/products?barcode=` (USB skaner) yoki `?q=`, `POST /admin/goods-receipts` | Qator xatolari — `details.lines[]` |
| A09 Buyurtmalar | `GET /admin/orders?group&status&fulfillment&q&today` | Planshet doskasi: `group=active` |
| A10 Buyurtma | `GET /admin/orders/{id}`, `POST /admin/orders/{id}/verify-erx`, `PATCH /admin/orders/{id}/status` (`code`) | Kodlar xodimga ko‘rsatilmaydi; `items[].batches[]` — partiya (FEFO, BE-35) |
| A11 Sozlamalar | `GET/PUT /admin/settings` | |
| A12 Audit | `GET /admin/audit?kind&actor&from&to` | `actor_login`, `old_price`/`new_price` (BE-35) |

## Dizaynga kiritilgan bitta aniqlik
A02 dagi «Narx tasdig‘ini kutmoqda» bloki backend’da «So‘nggi 7 kunda katta (30% dan ortiq) narx o‘zgarishlari» (`large_price_changes_7d`) sifatida qaytadi:
narx tasdig‘i navbat emas, saqlashda darhol so‘raladi.
