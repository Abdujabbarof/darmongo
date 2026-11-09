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
```

Skrinshotlar — `test-results/screens/`, dizayn bilan yonma-yon taqqoslash — `test-results/compare/`,
HTML hisobot — `playwright-report/` (`npx playwright show-report`).

## Tuzilma

| Yo‘l | Mazmuni |
|---|---|
| `app/[locale]/(site)/` | Sayt sahifalari (header, footer, pastki menyu bilan) |
| `app/[locale]/(checkout)/` | Rasmiylashtirish qobig‘i (S16–S19) |
| `app/api/proxy/[...path]` | BFF: brauzer → Next.js → API; token httpOnly cookie’dan qo‘shiladi |
| `app/api/auth/*` | `otp/verify`, `admin/login` (tokenni cookie’ga yozadi), `logout` |
| `proxy.ts` | Next 16 dagi «middleware»: til, `/profil` va `/admin` himoyasi |
| `components/site/` | Header, M1, M2, M5, footer, pastki menyu, checkout header, xarita |
| `components/ui/` | Tugma, ikonka, oyna, logotip, sahifa boshi |
| `lib/` | API mijozlari, filial va savat holati, formatlar, `fl()` (silliq o‘lchamlar) |
| `messages/uz.json`, `messages/ru.json` | Barcha UI matnlari |
| `tests/` | Playwright: moslashuvchanlik, skrinshotlar, funksional |

## Holat (cookie va brauzer)

- `dg_customer`, `dg_staff` — tokenlar (httpOnly, SameSite=Lax); brauzer JS ularni ko‘rmaydi.
- `dg_branch` — tanlangan filial `{id, name, mode}`; yo‘q bo‘lsa — DG-01 va panelda «Filialni tanlang».
- `NEXT_LOCALE` — til. Savat — `localStorage["dg_cart"]`.
