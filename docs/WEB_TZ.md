# DarmonGo — veb-sayt va admin panel: texnik topshiriq (TZ)

Versiya 1.0 · 09.11.2026 · Asos: dizayn v3.2 (`design/`), backend v0.2.1 (`backend/`), qarorlar D-01…D-59 (`docs/OZGARISHLAR_JURNALI.md`).

## 1. Maqsad va doira
Investor demosi va MVP uchun ishlaydigan veb-sayt (mijoz) va admin panel (xodimlar). **Barcha dizayn ekranlari** yasaladi va
**barcha rejalangan API’larga** ulanadi. Demo’da soxta ma’lumot ishlatilmaydi — hamma narsa API’dan keladi.

Yasaladi: sayt — S01–S29 (S21b, S21c, S22b, S22c, S27b, S27c bilan), S32 (S03 shablonida), S37, S38, S39, S40, S40b; oynalar — M1, M2, M4, M5, M6, M7;
admin — A01–A12. **Yasalmaydi (D-56):** S30, S31, S33–S36, S41–S63, M3 (S21 sahifasi yetarli), M9 (saytda push yo‘q).

## 2. Texnologiyalar
- Next.js (App Router, so‘nggi barqaror versiya), React, **TypeScript strict**, ESLint.
- Tailwind CSS — dizayn tokenlari Tailwind mavzusida va CSS o‘zgaruvchilarida.
- `next/font` orqali **Outfit** (400, 500, 600, 800; lotin va kirill).
- `next-intl` — uz (standart, prefikssiz) va ru (`/ru/...`).
- `@tanstack/react-query` — mijoz tomonidagi so‘rovlar va kesh.
- `leaflet` + `react-leaflet` — xarita (OpenStreetMap plitkalari, kalitsiz).
- `zod` — forma va API javoblarini tekshirish. `clsx` — klasslar.
- Playwright — moslashuvchanlik, skrinshot va e2e testlari.
- Grafiklar (A02) — oddiy SVG komponent, kutubxonasiz.
Qo‘shimcha kutubxona kerak bo‘lsa — sababini ayting.

## 3. Arxitektura
**BFF (D-59).** Brauzer to‘g‘ridan-to‘g‘ri backend’ga murojaat qilmaydi:
- `web/app/api/proxy/[...path]/route.ts` — so‘rovni `API_INTERNAL_URL` ga uzatadi va cookie’dagi tokenni `Authorization: Bearer` qilib qo‘shadi.
  Mijoz yo‘llari uchun `dg_customer` cookie, `/api/v1/admin/...` uchun `dg_staff`.
- `web/app/api/auth/...` — `otp/verify` va `admin/login` javobidagi tokenni **httpOnly, SameSite=Lax** (`COOKIE_SECURE=true` da Secure) cookie’ga yozadi,
  brauzerga tokensiz javob qaytaradi; `logout` cookie’ni o‘chiradi.
- Holat o‘zgartiruvchi so‘rovlarda `Origin` sarlavhasi tekshiriladi (CSRF himoyasi).
- Server komponentlari (katalog, mahsulot, sahifalar — SEO uchun) API’ni server tomondan chaqiradi; kabinet, savat va admin — mijoz tomonida React Query bilan.
- `401` → mijozni `/kirish?next=…` ga, xodimni `/admin/kirish` ga yo‘naltirish. `/admin/*` va `/profil/*` — `middleware.ts` da cookie tekshiruvi.

**Holat:**
- **Tanlangan filial:** `dg_branch` cookie (ID va nomi) — server ham o‘qiydi (`branch_id` parametri uchun).
- **Savat:** `localStorage` (`[{product_id, mode: "pack"|"unit", qty}]`); narx, filial va yetkazish faqat `POST /checkout/quote` dan. Savat soni headerda.
- **Idempotency-Key:** har bir «Buyurtmani tasdiqlash» urinishi uchun UUID; qayta urinishda (tarmoq xatosi) **o‘sha kalit** yuboriladi.
- **Til:** URL prefiksi va `NEXT_LOCALE` cookie; `PATCH /me` orqali mijoz tiliga ham yoziladi.

## 4. Marshrutlar, ekranlar va API
Barcha API yo‘llari `/api/v1/...` (BFF orqali). `[bid]` — tanlangan filial ID’si.

### 4.1. Sayt
| Marshrut | Ekran | API | Izoh |
|---|---|---|---|
| har sahifada | Header, filial paneli, M1, M2, M5, footer, mobil pastki menyu | `GET /categories`, `GET /branches?lat&lng`, `GET /geo/check`, `GET /settings/public`, `GET /search/suggest` | Til almashtirgich O‘z / Ру |
| `/` | S01 | `GET /home?branch_id=[bid]&lang` | `hidden_blocks` dagi bloklar (maqolalar, sharhlar) ko‘rsatilmaydi |
| `/katalog` | S02 | `GET /categories` | Mobilda — ro‘yxat, ichiga kirib boriladi |
| `/katalog/[slug]` | S03, M6 | `GET /products?category=…&…&facets=true&branch_id` | Filtrlar URL’da (`?tag=fever&form=…&sort=…&page=…`) |
| `/chegirmalar` | S32 (S03 shabloni) | `GET /products?collection=price_drops` | |
| `/qidiruv?q=` | S04 | `GET /search/suggest`, `GET /products?q=` | Tablar: Dorilar, Moddalar, Brendlar (maqolalar — yashirin) |
| `/dorilar/[harf]` | S05 | `GET /products?letter=&sort=name&facets=false` | |
| `/brendlar`, `/brendlar/[nom]` | S06, S07 | `GET /brands`, `GET /brands/{name}`, `GET /products?brand=` | |
| `/ishlab-chiqaruvchilar`, `/ishlab-chiqaruvchilar/[nom]` | S08, S09 | `GET /manufacturers?country`, `GET /manufacturers/{name}`, `GET /products?manufacturer=` | |
| `/dori-shakllari` | S10 | `GET /forms` | |
| `/dori-shakllari/[shakl]` | S03 shablonida | `GET /products?form=` | S10 dagi plitka bosilganda |
| `/moddalar`, `/moddalar/[nom]` | S11, S12 | `GET /substances`, `GET /substances/{name}`, `GET /products?inn=&sort=price_asc` | |
| `/mahsulot/[id]` | S13, M4 | `GET /products/{id}?branch_id`, `PUT/DELETE /me/favorites/{id}` | Qadoq/blister tanlovi faqat `partial_sale_allowed` bo‘lsa; sharhlar tabi yashirin |
| `/mahsulot/[id]/filiallar` | S14 | `GET /products/{id}/availability?lat&lng` | «Shu filialdan olish» → filial tanlanadi va savatga |
| `/savat` | S15 | `POST /checkout/quote` | Bepul yetkazishgacha progress; Rx bo‘lsa ogohlantirish |
| `/rasmiylashtirish` | S16, S17 | `POST /checkout/quote`, `GET /me/addresses`, `GET /geo/check`, `GET /branches` | Kirmagan bo‘lsa → `/kirish?next=` |
| `/rasmiylashtirish/tolov` | S18 | `POST /orders` | To‘lov usullari faqat `plan.payment_methods` dan; Rx bo‘lsa e-retsept maydoni |
| `/buyurtma/[id]/qabul-qilindi` | S19 | `GET /orders/{id}` | `pickup_code` yoki `handover_code` |
| `/buyurtma/[id]` | S20 | `GET /orders/{id}` har 10 soniyada | Kuryer xaritada (`courier.lat/lng`), holatlar shkalasi |
| `/kirish` | S21 → S21b → S21c | `POST /auth/otp/request`, `POST /auth/otp/verify`, `PATCH /me` | `is_new` yoki `profile_complete=false` → S21c; so‘ng `next` ga |
| `/profil` | S22 | `GET /me`, `GET /orders?group=active` | Mobilda — menyu ro‘yxati |
| `/profil/manzillar`, `/profil/manzillar/yangi`, `/profil/manzillar/[id]` | S22b, S22c | `GET/POST /me/addresses`, `PATCH/DELETE /me/addresses/{id}`, `GET /geo/check` | |
| `/profil/buyurtmalar` | S23 | `GET /orders?group=` | Tab sonlari — `counts` |
| `/profil/buyurtmalar/[id]` | S24, M7 | `GET /orders/{id}`, `POST /orders/{id}/cancel` | Tugma faqat `can_cancel` |
| `/profil/sevimlilar` | S25 | `GET /me/favorites?branch_id` | |
| `/profil/retseptlar` | S26 | `GET /me/prescriptions` | «Dorini savatga» — `items[].products[0]` savatga, e-retsept raqami eslab qolinadi |
| `/profil/cheklar` | S27 | `GET /me/receipts` | `fiscal_url` bo‘sh — «Tez orada» holati |
| `/profil/bildirishnomalar` | S27b | `GET /notifications`, `POST /notifications/{id}/read`, `POST /notifications/read-all` | |
| `/profil/sozlamalar` | S27c | `PATCH /me/settings`, `PATCH /me`, `POST /api/auth/logout` | |
| `/dorixonalar`, `/dorixonalar/[id]` | S28, S29 | `GET /branches?lat&lng`, `GET /branches/{id}` | «Shu filialni tanlash» |
| `/sahifa/[slug]` | S37 | `GET /pages`, `GET /pages/{slug}?lang` | footer’dagi hujjatlar, «Bepul yetkazish» → `delivery` |
| `/kontaktlar` | S38 | `POST /feedback` | |
| 404 | S39 | — | |
| barcha ro‘yxatlar | S40 | — | Bo‘sh holatlar va skeletlar |
| barcha formalar | S40b | — | §10 jadvali |

### 4.2. Admin (`/admin`)
| Marshrut | Ekran | API | Izoh |
|---|---|---|---|
| `/admin/kirish` | A01 | `POST /api/auth/admin/login` → `POST /admin/auth/login`; `GET /admin/me` | |
| `/admin` | A02 | `GET /admin/dashboard?branch_id` | Filial tanlovi — faqat super admin |
| `/admin/mahsulotlar` | A03 | `GET /admin/products?q&category&rx&partial&active&limit&offset` | |
| `/admin/mahsulotlar/yangi`, `/admin/mahsulotlar/[id]` | A04 | `POST /admin/products`, `GET/PATCH /admin/products/{id}` | `approval_required` → tasdiq katagi → `confirm_large_change: true` |
| `/admin/filiallar` | A05 | `GET /admin/branches` | Xarita — Leaflet |
| `/admin/filiallar/yangi`, `/admin/filiallar/[id]` | A06 | `POST /admin/branches`, `GET/PATCH /admin/branches/{id}`, `PATCH /admin/branches/{id}/status` | `allowed_transitions`, `can_archive` |
| `/admin/qoldiq` | A07 | `GET /admin/stock?branch_id&q&expiring&low` | |
| `/admin/kirim` | A08 | `POST /admin/goods-receipts` | Qator xatolari `details.lines[]` |
| `/admin/buyurtmalar` | A09 | `GET /admin/orders?group&status&fulfillment&q&today` | < 1024 px: filial xodimi doskasi (Yangi / Yig‘ilmoqda / Tayyor) |
| `/admin/buyurtmalar/[id]` | A10 | `GET /admin/orders/{id}`, `POST /admin/orders/{id}/verify-erx`, `PATCH /admin/orders/{id}/status` | Topshirishda kod (`code`) |
| `/admin/sozlamalar` | A11 | `GET/PUT /admin/settings` | Faqat super admin |
| `/admin/audit` | A12 | `GET /admin/audit?kind&actor&from&to` | Faqat super admin |

Filial xodimi (`branch_staff`) menyusi: Buyurtmalar, Qoldiq, Tovar qabul qilish (A09 planshet dizayni). Holat tugmalari backend holatlar mashinasiga mos
(`confirmed → picking → ready → in_transit|delivered`, `cancelled`).

## 5. Dizayn tizimi
**Manba:** `design/source/core.py` (`K` — ranglar, `pcard`, `btn`, `input`, `chip`, `badge`, `seg`, `qty`, `summary_box`, `map_box`, `steps_bar`),
`layout.py` (`header`, `branch_band`, `footer`, `bottom_nav`, `checkout_header`), `docs/BREND_TOKENLARI.md`.

- **Ranglar:** primary `#4DD0E1`, primary-d `#00838F`, secondary `#80DEEA`, tint `#B2EBF2`, soft `#E0F7FA`, neutral `#F1F6F7`, ink `#0F2A33`,
  ink2 `#52666D`, ink3 `#8FA1A7`, line `#E3ECEE`, line2 `#CFDDE0`, danger `#D64545`, danger-t `#FDEEEE`, img `#EAF1F3`, map `#E9F2F4`.
  Banner gradienti: primary → secondary (55%) → tint, diagonal.
- **Shrift — Outfit:** sahifa sarlavhasi 800, harf oralig‘i −2,4%; bo‘lim sarlavhasi 600, −1,4%; matn 400; izoh 500, +2%.
- **O‘lchamlar silliq o‘zgaradi (D-58):** har bir qiymat 390 px’dagi va 1440 px’dagi dizayn qiymati orasida `clamp()` bilan.
  Masalan, sahifa sarlavhasi 24 px (390) → 34 px (1440): `clamp(24px, calc(20.29px + 0.952vw), 34px)`. Formulani yordamchi funksiya qilib yozing.
- **Konteyner:** kontent kengligi 1240 px’gacha, chetdagi bo‘shliq `--pad: clamp(16px, 3.125vw, 40px)`;
  `max-width: calc(1240px + 2 * var(--pad))`, markazda. Natija: 1440 → 100 px chet, 1280 → 40, 768 → 24, 390 → 16.
  Header, filial paneli va footer foni ekranning butun eniga cho‘ziladi.
- **Tuzilma chegaralari:** `< 600` mobil, `600–1023` planshet, `≥ 1024` desktop.
- **To‘rlar ustunlar soni bilan emas, minimal karta kengligi bilan:** mahsulot kartasi `repeat(auto-fill, minmax(…))` —
  mobilda kamida 160 px, desktopda kamida 210 px. Karusellar — gorizontal aylantirish (`scroll-snap`).
- **Burchaklar:** tugma va chip — to‘liq yumaloq; input 12–14 px; karta 16–22 px; katta blok 24–28 px.
- **Rasm o‘rni:** `img` rangli blok va ikki diagonal chiziq (dizayndagidek); `image_url` kelsa — rasm.
- **Logotip** — `assets/brand/*.svg`: och fonda `logo.svg`, siyoh fonda `logo-white.svg`, gradient ustida `logo-ink.svg`. Favicon — `favicon.svg`.

## 6. Umumiy komponentlar
Header (desktop: filial paneli, logotip, «Katalog», qidiruv, Sevimlilar/Savat/Kirish, tezkor havolalar; planshet: ixcham; mobil: logotip, panel, qidiruv,
**pastki menyu**), qidiruv tavsiyalari (250 ms kechikish, kamida 2 belgi), M1 (desktop — mega menyu, mobil/planshet — chap panel, til tanlovi),
M2 (desktop — oyna, mobil — pastdan varaq), M5 (desktop — savat ostidagi panel, mobil — pastki xabar, 4–5 soniya), footer (5 ustun / akkordeon),
checkout header (S16–S19), admin qobig‘i (siyoh menyu: desktop 248 px, laptop 216 px, planshet 76 px faqat ikonkalar).

UI elementlari: tugmalar (primary, dark, outline, soft, ghost, danger), chip, badge (Rx, chegirma, yangi, xit, holatlar), input, telefon inputi (+998),
OTP 4 katak, segment, miqdor tanlagich, checkbox, radio, toggle, mahsulot kartasi (l / m / s), xarita, holatlar shkalasi, buyurtma xulosasi,
qadamlar paneli, oyna va pastki varaq, xabar, skelet, admin jadvali, KPI kartasi, oddiy grafik.

## 7. Matn va formatlar
- **Barcha matnlar** — `design/source/` dagi qatorlar (i18n kalitlari bilan). Rus tilidagi variantni siz tarjima qilasiz (tibbiy atamalarni to‘g‘ri).
- Mahsulot nomi: uz — `name`, ru — `name_ru`. Toifalar: `name_uz` / `name_ru`.
- Narx: `4 500 so‘m` / `4 500 сум` (bo‘linmas bo‘shliq). Sana: `9-noyabr, 14:02` / `9 ноября, 14:02`. Vaqt mintaqasi — Toshkent.
- O‘zbekcha tutuq belgilari: `o‘`, `g‘` — U+2018 (‘); apostrof — U+2019 (’).

## 8. Asosiy oqimlar
1. **Filial tanlash (M2):** joylashuvni aniqlash (brauzer ruxsati bilan) → eng yaqin faol filial; ro‘yxatdan tanlash; `dg_branch` ga yoziladi.
   Birinchi tashrifdagi standart mantiqni **1-bosqichda foydalanuvchidan tasdiqlang** (tavsiya: joylashuv berilsa — eng yaqin filial, berilmasa — DG-01 va panelda «Filialni tanlang»).
2. **Katalog:** filtr va saralash URL’da; «Yana ko‘rsatish» — keyingi 24 ta; desktopda sahifa raqamlari ham.
3. **Savat:** qo‘shish (M5), miqdor, qadoq yoki blister, o‘chirish, «Hammasini tanlash» — faqat tanlanganlar quote’ga yuboriladi.
4. **Rasmiylashtirish:** usul (yetkazish / olib ketish) → quote; yetkazishda saqlangan manzil yoki yangisi (xarita pini, `geo/check`);
   olib ketishda filial ro‘yxati (faqat hammasi borlari faol). Rx bo‘lsa — yetkazish o‘chiriladi, sababi ko‘rsatiladi.
5. **To‘lov (S18):** usullar `plan.payment_methods` dan. Onlayn usul — **simulyatsiya**: yuborilgach to‘g‘ridan-to‘g‘ri S19.
6. **Kuzatish (S20):** 10 soniyada yangilash; `delivered` bo‘lgach to‘xtaydi.
7. **Kirish:** S21 (rozilik majburiy) → S21b (4 katak, qayta yuborish 60 soniya) → `is_new` bo‘lsa S21c → `next`.
8. **1 bosishda (M4, D-55):** kirmagan bo‘lsa S21; `POST /orders` — `source: quick`, `fulfillment: pickup`, `branch_id: [bid]`, `payment_method: cash`.
9. **Qayta buyurtma:** buyurtma mahsulotlarini savatga qo‘shish (narx — joriy).
10. **Admin:** holat tugmalari; topshirishda kod maydoni; Rx — «Farmatsevt tekshirdi» (`verify-erx`); narx ±30% tasdig‘i; kirim hujjati; sozlamalar; audit.

## 9. Doiradan tashqari va yashirin havolalar (D-56)
Bosh sahifa: «Maqolalar», «Mijozlar sharhlari» (`hidden_blocks`). Header: «Aksiyalar» havolasi yashirin («Chegirmalar» — bor).
Footer: Maqolalar, Sharhlar, Tarix va jamoa, Hamkorlarga, Ijaraga joy taklif qilish, Yetkazib beruvchilarga, Vakansiyalar, Bonus dasturi.
S13: sharhlar tabi va bloki. S04: «Maqolalar» tabi. M9 — saytda yo‘q.

## 10. Xato kodlari → UI (S40b)
| Kod | Qayerda | UI |
|---|---|---|
| `otp_invalid` | S21b | Kataklar qizil, «Kod noto‘g‘ri», qayta yuborish |
| `terms_required` | S21 | Rozilik katagi ajratiladi |
| `delivery_out_of_zone` | S17 | Ma’lumot kartasi: «Olib ketishga o‘tish», «Boshqa manzil» |
| `insufficient_stock` (quote) | S15, S16 | Mahsulot nomi, analoglar (`details`), «Savatdan olib tashlash» |
| `insufficient_stock` (buyurtma) | S18 | «Dori tugab qoldi» → quote qayta |
| `cold_chain_pickup_only` | S15–S17 | Olib ketishga o‘tish |
| `rx_delivery_not_allowed` | S15–S17 | Rx ogohlantirishi, yetkazish o‘chiq |
| `erx_required` | S18 | E-retsept maydoni xatosi |
| `payment_method_not_allowed` | S18 | Usul yashiriladi (UI’da bo‘lmasligi kerak) |
| `invalid_status_transition` | S24, M7 | «Endi bekor qilib bo‘lmaydi» |
| `limit_reached` | S22c | «Ko‘pi bilan 10 ta manzil» |
| `consent_required`, `validation_error` | formalar | Maydon ostida xato |
| `unauthorized` | hammasi | Kirish sahifasiga, keyin qaytish |
| `not_found` | sahifalar | S39 |
| tarmoq, `internal_error` | hammasi | «Aloqa uzildi», «Qayta urinish» (buyurtmada — o‘sha Idempotency-Key) |
| `approval_required` | A04 | Qizil blok + tasdiq katagi + sabab |
| `erx_not_verified`, `handover_code_invalid` | A10 | Xabar va kod maydoni xatosi |
| `receipt_lines_invalid` | A08 | Qator ostida xato |
| `branch_has_open_orders`, `branch_has_stock` | A06 | Arxivlash sababi |

## 11. SEO, kirish imkoniyati, tezlik
- Har sahifada `title` va `description` (uz/ru), `alternate hreflang`, `canonical`. `sitemap.xml`: toifalar, mahsulotlar, brendlar, moddalar, sahifalar.
  `robots.txt`: `/admin`, `/profil`, `/savat`, `/rasmiylashtirish`, `/buyurtma` — yopiq.
- Semantik HTML, ko‘rinadigan fokus, oyna va varaqlarda fokus tuzog‘i va Esc, `aria-label`, mobilda tugmalar kamida 44 px.
- Shrift yuklanishida joy siljimaydi; rasm o‘rinlari aniq nisbatda; ro‘yxatlarda skelet.

## 12. Docker va muhit
- `web/Dockerfile` — ko‘p bosqichli, `output: "standalone"`, port 3000.
- O‘zgaruvchilar: `API_INTERNAL_URL` (Docker’da `http://api:8080`, lokal `http://localhost:8080`), `NEXT_PUBLIC_SITE_URL`, `COOKIE_SECURE`.
- `web/.env.example` va `web/README.md` (o‘zbekcha: ishga tushirish, testlar).

## 13. Testlar
- **Moslashuvchanlik:** har bir marshrut 360, 390, 480, 590, 620, 768, 900, 1024, 1280, 1366, 1440, 1920 px’da ochiladi —
  `document.documentElement.scrollWidth <= innerWidth`, matn kesilmagan, elementlar ustma-ust emas.
- **Vizual:** 1440, 1280, 768, 390 px skrinshotlari `web/test-results/screens/` ga; `design/png/` bilan yonma-yon taqqoslash hisoboti.
- **E2E:** (1) mehmon → savat → kirish → olib ketish, naqd → olish kodi; (2) yetkazish, onlayn → kuzatish, kuryer harakati;
  (3) Rx → yetkazish taqiqlanadi → olib ketish → admin: e-retsept tekshiruvi va kod → topshirildi; (4) bekor qilish;
  (5) admin kirim: xato qator → tuzatish → muvaffaqiyat; (6) narx +40% → tasdiq; (7) til uz ↔ ru saqlanadi;
  (8) filial tanlovi mahsulot kartasidagi mavjudlik matniga ta’sir qiladi; (9) filial xodimi faqat o‘z filialini ko‘radi.

## 14. Bosqichlar
| № | Bosqich | Ekranlar | Tayyorlik |
|---|---|---|---|
| 1 | Poydevor | Loyiha, tokenlar, Outfit, i18n, BFF va cookie’lar, middleware, header, footer, pastki menyu, checkout header, M1, M2, M5, S37, S38, S39, Docker | Bosh sahifa qobig‘i ishlaydi; til va filial almashadi; `docker compose up --build` uchala xizmatni ko‘taradi |
| 2 | Katalog | S01–S12, S32, M6, S40 | Filtrlar va facet’lar API bilan; barcha kengliklarda buzilishsiz |
| 3 | Xarid yo‘li | S13–S20, M4, S40b | E2E 1–4 o‘tadi |
| 4 | Kirish va kabinet | S21–S27c, S28, S29, M7 | Barcha kabinet amallari API bilan |
| 5 | Admin | A01–A12 | E2E 5, 6, 9 o‘tadi; planshetda filial doskasi |
| 6 | Yakuniy tekshiruv | Hammasi | §13 testlari to‘liq yashil; hisobot; hujjatlar yangilangan |

Har bir bosqich oxirida foydalanuvchiga skrinshotlar va test natijalarini ko‘rsating, keyin keyingi bosqichga o‘ting.

## 15. Ochiq masalalar
- P-02: och fondagi logotip — hozircha `logo.svg` (belgi va «Go» — `#4DD0E1`).
- Backend’da keyinga qolganlar: BE-17 (CMS), BE-18 (brauzer push), BE-27 (xodimlar boshqaruvi), BE-28 (markirovka — «Asl Belgisi»; oddiy USB shtrix-kod skaneri BE-36 bilan qilindi), BE-29 (JSHSHIR).
