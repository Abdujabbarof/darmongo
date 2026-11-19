# DarmonGo — veb-sayt va admin panel (`web/`)

Next.js (App Router) · TypeScript strict · Tailwind CSS v4 · next-intl (uz / ru) · React Query · Leaflet · Playwright.
Topshiriq: `../docs/WEB_TZ.md`, ekran → API: `../docs/API_FIGMA.md`.

## Ishga tushirish

**Hammasi Docker’da** — Mac terminalida, `~/Desktop/DarmonGo` papkasida:

```bash
docker compose up --build
```

Sayt: http://localhost:3000 · API: http://localhost:8080/swagger

**Ishlab chiqish rejimi** — Mac terminalida:

```bash
# 1) ~/Desktop/DarmonGo papkasida: baza va API
docker compose up --build db api

# 2) ~/Desktop/DarmonGo/web papkasida: sayt
cp .env.example .env.local   # bir marta
npm install                  # bir marta
npm run dev
```

## Demo hisoblar

| Kim | Qayerda | Login |
|---|---|---|
| Mijoz | http://localhost:3000/kirish | istalgan `+998…` raqam, SMS kod `1111` (yangi raqamda shartlarga rozilik) |
| Super Admin | http://localhost:3000/admin | `admin` / `DarmonGo2026!` |
| Filial xodimi (DG-01) | http://localhost:3000/admin | `filial01` / `Filial2026!` |

## Admin panel (`/admin`)

- **Super Admin:** Dashboard, Mahsulotlar, Filiallar, Qoldiq, Tovar qabul qilish, Buyurtmalar, Sozlamalar, Audit jurnali. Tepadagi chipda filial tanlanadi (yoki «Barcha filiallar»).
- **Filial xodimi:** faqat o‘z filiali — Buyurtmalar (planshetda doska), Qoldiq, Tovar qabul qilish. Boshqa sahifalar ochilmaydi.
- **USB shtrix-kod skaneri:** skaner klaviatura kabi ishlaydi — kodni yozadi va oxirida Enter bosadi.
  - Mahsulot kartasida «Shtrix-kod» maydoniga skanerlang — kod yoziladi (8–14 raqam, har mahsulotda takrorlanmaydi).
  - Tovar qabul qilishda «Shtrix-kod skaneri» tugmasini bosing (yoki mahsulot maydoniga bosing) va skanerlang: mahsulot tanlanadi, kursor seriyaga o‘tadi. Kod topilmasa — xabar va (Super Admin uchun) shu kod bilan yangi mahsulot yaratish havolasi.
  - Mahsulotni nom yoki SKU bo‘yicha qo‘lda qidirish ham ishlaydi.
- Topshirishda xodim mijozdan 4 xonali kodni so‘raydi (kod xodimga ko‘rsatilmaydi); retseptli buyurtmada avval «Farmatsevt retseptni tekshirdi».

## Muhit o‘zgaruvchilari (`.env.example`)

| O‘zgaruvchi | Ma’nosi |
|---|---|
| `API_INTERNAL_URL` | Backend manzili (lokal `http://localhost:8080`, Docker’da `http://api:8080`) |
| `NEXT_PUBLIC_SITE_URL` | Sayt manzili (canonical, hreflang, sitemap) |
| `COOKIE_SECURE` | `true` — cookie’lar faqat HTTPS orqali (serverda) |

## Tekshiruvlar

`~/Desktop/DarmonGo/web` papkasida:

```bash
npm run lint        # ESLint
npm run typecheck   # TypeScript
npm run build       # production build
npx playwright install chromium   # bir marta
npm test            # Playwright: sayt (:3000) va API (:8080) ishlab turgan bo‘lishi kerak
BASE_URL=http://localhost:3001 npx playwright test tests/admin.spec.ts   # boshqa portdagi sayt bilan
```

Testlar haqiqiy API bilan ishlaydi va bazada sinov ma’lumotlari qoldiradi (buyurtmalar, DG-01 ga sinov kirimi);
o‘zgartirgan narx, shtrix-kod va filial ma’lumotlarini o‘zi qaytaradi.
Buyurtmalar qoldiqni kamaytirgani uchun `tests/global-setup.ts` har yurishdan oldin testlardagi mahsulotlar
(1, 6, 9, 10) qoldig‘i 20 donadan kam bo‘lgan filiallarga kirim qiladi (30 qadoq, seriya `E2E-YYYYMMDD`).
Bu faqat lokal API’da (localhost) ishlaydi.

| Fayl | Nima tekshiriladi |
|---|---|
| `tests/responsive.spec.ts`, `routes.ts` | Har bir sahifa 12 kenglikda (360–1920): gorizontal aylantirish va ustma-ust tushish yo‘q |
| `tests/screens.spec.ts` | Dizayn bilan yonma-yon skrinshotlar (1440, 1280, 768, 390) |
| `tests/a11y.spec.ts` | `lang`, bitta `h1`, nomsiz tugma/havola yo‘q, `alt`, mobilda ≥ 44 px |
| `tests/checkout.spec.ts`, `admin.spec.ts`, `shell.spec.ts`, `catalog.spec.ts`, … | TZ §13 E2E 1–9 va funksional ssenariylar |

Skrinshotlar — `test-results/screens/`, dizayn bilan yonma-yon taqqoslash — `test-results/compare/`,
HTML hisobot — `playwright-report/` (`npx playwright show-report`).

## Tuzilma

| Yo‘l | Mazmuni |
|---|---|
| `app/[locale]/(site)/` | Sayt sahifalari (header, footer, pastki menyu bilan) |
| `app/[locale]/(checkout)/` | Rasmiylashtirish qobig‘i (S16–S19) |
| `app/api/proxy/[...path]` | BFF: brauzer → Next.js → API; token httpOnly cookie’dan qo‘shiladi |
| `app/api/auth/*` | `otp/verify`, `admin/login` (tokenni cookie’ga yozadi), `logout` |
| `app/admin/` | Admin panel (alohida root layout): `kirish` (A01), `(panel)/…` (A02–A12) |
| `components/admin/` | Admin qobig‘i, jadvallar, formalar (mahsulot, filial, kirim), buyurtma kartasi, audit |
| `proxy.ts` | Next 16 dagi «middleware»: til, `/profil` va `/admin` himoyasi |
| `components/site/` | Header, M1, M2, M5, footer, pastki menyu, checkout header, xarita |
| `components/ui/` | Tugma, ikonka, oyna, logotip, sahifa boshi |
| `lib/` | API mijozlari, filial va savat holati, formatlar, `fl()` (silliq o‘lchamlar) |
| `messages/uz.json`, `messages/ru.json` | Barcha UI matnlari |
| `tests/` | Playwright: moslashuvchanlik, skrinshotlar, funksional |

## Holat (cookie va brauzer)

- `dg_customer`, `dg_staff` — tokenlar (httpOnly, SameSite=Lax); brauzer JS ularni ko‘rmaydi.
- `dg_admin_branch` — Super Admin tanlagan filial (0 — barcha filiallar).
- `dg_branch` — tanlangan filial `{id, name, mode}`; yo‘q bo‘lsa — DG-01 va panelda «Filialni tanlang».
- `NEXT_LOCALE` — til. Savat — `localStorage["dg_cart"]`.
