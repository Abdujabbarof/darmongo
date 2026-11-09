# DarmonGo — demo backend (Go + PostgreSQL + Swagger)

Investor demo’si uchun backend: mijoz ilovasi (Flutter) va web (Next.js) shu API’ga ulanadi.
**Hammasi DEMO rejimda:** SMS yuborilmaydi (kod — `1111`), to‘lov imitatsiya, filial joylari taxminiy,
narxlar namunaviy, dashboard’dagi 30 kunlik tarix statik (ustiga sizning test buyurtmalaringiz qo‘shiladi).

> ⚠️ Kod tayyorlangan muhitda Go va Docker bo‘lmagani uchun **kompilyatsiya qilib sinalmagan**.
> Kod tuzilmasi, importlar, marshrutlar va OpenAPI avtomatik tekshirilgan. Birinchi ishga tushirishda xato
> chiqsa — terminaldagi xabarni to‘liq yuboring, darhol tuzataman.

## v0.2 — Figma dizayni bilan 1:1 moslashtirilgan API

Endpointlar soni 30 tadan **64 taga** yetdi: kabinet (manzillar, sevimlilar, retseptlar, cheklar, sozlamalar),
bosh sahifa, filtrlar va facet’lar, ma’lumotnomalar (brendlar, ishlab chiqaruvchilar, shakllar, moddalar), qidiruv tavsiyalari,
filial sahifasi, hudud tekshiruvi, hujjatlar, murojaat formasi, admin panelning yangi ekranlari (A02–A12).
Yangi qoidalar: D-54 (kuryer buyurtmasi faqat onlayn), D-57 (retseptli dori — faqat olib ketish), BE-26 (topshirishda kod),
BE-20 (e-retsept tekshiruvi). Qaysi ekran qaysi endpointni chaqirishi — `docs/API_FIGMA.md`.

**Yangilash (v0.1 o‘rnatilgan bo‘lsa).** Baza o‘chmaydi: `002_figma.sql` migratsiyasi va demo ma’lumotlar o‘zi qo‘llanadi.

**Mac terminalida** (`darmongo-backend` papkasida):

```bash
docker compose down
docker compose up --build
```

Logda shu qatorlar chiqsa — tayyor: `migratsiya qo'llandi: 002_figma.sql` va `Figma demo ma'lumotlari yuklandi`.
Bazani butunlay tozalab qaytadan yuklash kerak bo‘lsa — **Mac terminalida**: `docker compose down -v`, keyin `docker compose up --build`.

**Hujjatlar:**

| Fayl | Mazmuni |
|---|---|
| `README.md` (ushbu) | Ishga tushirish, Swagger’da sinash, demo hisoblari, GitHub |
| `docs/API_FIGMA.md` | Figma ekrani → endpointlar jadvali (UI yasash uchun) |
| `docs/ARCHITECTURE.md` | Arxitektura: komponentlar, texnik qarorlar, ma’lumotlar modeli, oqimlar, xavfsizlik, sozlamalar, MVP’ga o‘tish |
| Swagger — `http://localhost:8080/swagger` (`internal/app/docs/openapi.yaml`) | API: endpointlar, so‘rov va javob sxemalari, misollar |

---

## 1. Mac’ga Docker Desktop o‘rnatish (bir marta)

1. https://www.docker.com/products/docker-desktop/ → **Download for Mac** (Apple chip yoki Intel — Mac’ingizga qarab).
2. O‘rnating va **Docker Desktop**ni oching. Yuqori menyuda kit belgisi paydo bo‘lib, «Engine running» bo‘lishini kuting.

Go, Node.js va boshqalarni hozircha o‘rnatish shart emas — backend Docker ichida yig‘iladi.

## 2. Ishga tushirish

**Mac terminalida** (ZIP Desktop’da deb hisoblaymiz):

```bash
cd ~/Desktop
unzip darmongo-backend.zip
cd darmongo-backend
docker compose up --build
```

Birinchi marta 2–5 daqiqa ketadi (Go kutubxonalari yuklanadi). Terminalda
`DarmonGo API ishlayapti: http://localhost:8080` va `demo ma'lumotlari yuklandi: 24 filial, 132 mahsulot`
yozuvlari chiqsa — tayyor.

## 3. Swagger orqali sinab ko‘rish

Brauzerda: **http://localhost:8080/swagger**

1. `POST /api/v1/auth/otp/request` → `{"phone": "+998901234567"}`
2. `POST /api/v1/auth/otp/verify` → `{"phone": "+998901234567", "code": "1111", "name": "Umar", "lang": "uz"}`
3. Javobdagi `access_token`ni nusxalab, yuqoridagi **Authorize** tugmasiga qo‘ying.
4. `GET /api/v1/products?q=paratsetamol` — qidiruv (xato yozsangiz ham topadi: `paratsitamol`).
5. `POST /api/v1/checkout/quote` — misoldagi JSON bilan: filial, narx, yetkazish narxi va taxminiy vaqt.
6. `POST /api/v1/orders` — `Idempotency-Key` maydoniga istalgan noyob matn (masalan, `test-001`).
7. `GET /api/v1/orders/{id}` ni har 5–10 soniyada chaqiring: `confirmed → picking → ready (≈10 s) → in_transit → delivered (≈60 s)`.
   Yetkazishda `courier` bloki kuryerning simulyatsiya qilingan koordinatasini beradi.

**Admin:** `POST /api/v1/admin/auth/login`

| Login | Parol | Rol |
|---|---|---|
| `admin` | `DarmonGo2026!` | Super Admin — barcha filiallar, sozlamalar, filial qo‘shish |
| `filial01` | `Filial2026!` | Filial xodimi — faqat DG-01 filiali |

Parollar faqat demo uchun — serverga qo‘yishdan oldin almashtiriladi.

## 4. To‘xtatish va qayta boshlash

**Mac terminalida:**

```bash
# to'xtatish: ishlayotgan terminalda Ctrl+C, so'ng:
docker compose down
# barcha ma'lumotlarni o'chirib, toza demo bilan qayta boshlash:
docker compose down -v
docker compose up --build
# xato bo'lsa — log:
docker compose logs api
```

## 5. Telefondan ulanish (Flutter ilovasi uchun keyin kerak bo‘ladi)

Mac va telefon bitta Wi-Fi’da bo‘lsin. **Mac terminalida** IP manzilni bilib oling:

```bash
ipconfig getifaddr en0
```

Telefon brauzerida `http://<shu-IP>:8080/swagger` ochilsa — ulanish ishlayapti.

## 6. GitHub’ga joylash (yopiq repozitoriy)

1. github.com → **New repository** → nomi `darmongo-backend` → **Private** → Create.
2. **Mac terminalida** (git birinchi marta so‘ralsa, Apple oynasida «Install» bosing):

```bash
cd ~/Desktop/darmongo-backend
git init
git add .
git commit -m "DarmonGo demo backend v0.1"
git branch -M main
git remote add origin https://github.com/<github-login>/darmongo-backend.git
git push -u origin main
```

Parol so‘ralsa — GitHub paroli emas, **Personal access token** kiritiladi
(GitHub → Settings → Developer settings → Personal access tokens).

## 7. Demo mantig‘i (tasdiqlangan qoidalar)

| Qoida | Qanday ishlaydi | Sozlama (`/api/v1/admin/settings`) |
|---|---|---|
| Mavjud qoldiq | qoldiq − band − muddati o‘tgan/karantin; faqat faol filiallar | — |
| Filial tanlash (BUS-21) | Buyurtma bitta filialdan: barcha dorilar yetarli bo‘lgan, mijozga eng yaqin filial. Mijoz o‘zi ham tanlashi mumkin (`branch_id`) | — |
| Yetkazish narxi (D-36) | Tovarlar 150 000 so‘mgacha (shu summa ham) — 15 000 so‘m, undan ko‘p — bepul | `delivery_fee`, `free_delivery_threshold` |
| Taxminiy vaqt | tayyorlash + masofa × 1,3 (yo‘l egriligi) ÷ 20 km/soat | `prep_minutes`, `route_detour_factor`, `courier_speed_kmh` |
| Avto-demo (D-22 javobi) | Buyurtma ≈10 soniyada tayyor, kuryer ≈60 soniyada yetib keladi; ekranda esa real taxminiy vaqt | `demo_ready_seconds`, `demo_travel_seconds` |
| Band qilish (FEFO) | Muddati eng yaqin partiyadan; parallel buyurtmada manfiy qoldiq bo‘lmaydi | `reservation_ttl_minutes`, `pickup_hold_hours` |
| Bo‘lib sotish | Faqat ruxsat etilgan dorilar (23 ta); birlik narxi = qadoq ÷ birliklar, 100 so‘mgacha yuqoriga | — |
| Retseptli dori | e-retsept ID bilan (DEMO: istalgan 4+ belgi) | `rx_online_enabled` |
| Sovuq zanjir | Faqat olib ketish (insulin namunasi) | `cold_chain_delivery_enabled` |
| Analoglar | Xalqaro nomi (INN) bir xil dorilar | — |
| Narx nazorati (BUS-27) | ±30% dan ko‘p o‘zgarish — `confirm_large_change: true` bilan; narx tarixi saqlanadi | — |
| Filial hayot sikli | faol ↔ vaqtincha yopiq → arxiv → qayta faol; ochiq buyurtma yoki qoldiq bo‘lsa arxivlanmaydi; o‘chirish yo‘q | — |
| Yetkazish hududi | Toshkent shahrining taxminiy konturi (DEMO) | — |

**24 ta filial:** shahar bo‘ylab teng taqsimlangan (eng yaqin qo‘shnigacha 2,3–4,3 km, o‘rtacha 3,2 km);
14 tasi 1,5 km ichidagi gavjum joyga (bozor, metro, savdo markazi) «tortilgan». Koordinatalar taxminiy.

## 8. Demo cheklovlari

- Haqiqiy SMS, to‘lov, fiskal chek, «Asl Belgisi», e-retsept va Yandex Delivery integratsiyalari yo‘q.
- Push bildirishnomalar: token saqlanadi (`POST /api/v1/devices`), yuborish Firebase sozlangach qo‘shiladi.
- Rx narx chegarasi (BUS-09) uchun xarid narxi va reestr ma’lumoti demo’da yo‘q.
- Transfer, qaytarish va hisobdan chiqarish endpointlari MVP’da qo‘shiladi.

## 9. Tuzilma

```
docs/ARCHITECTURE.md             — arxitektura hujjati
cmd/api/main.go                  — kirish nuqtasi
internal/app/
  app.go, config.go              — ishga tushirish, migratsiyalar, audit
  auth.go                        — telefon + kod, JWT, xodim logini (PBKDF2)
  catalog.go                     — katalog, qidiruv, analoglar, filiallar, mavjudlik
  checkout.go                    — filial tanlash, narx, yetkazish narxi, taxminiy vaqt
  orders.go                      — buyurtma, FEFO band qilish, holatlar mashinasi, kuryer simulyatsiyasi
  sim.go                         — avto-demo simulyatori
  admin.go                       — dashboard, mahsulotlar, filiallar, ombor, kirim, buyurtmalar, audit
  settings.go, geo.go, httpx.go  — sozlamalar, geografiya, HTTP yordamchilari
  migrations/001_init.sql        — baza sxemasi
  seeddata/seed.json             — demo ma’lumotlari (24 filial, 132 dori, 11 toifa)
  docs/openapi.yaml              — Swagger spetsifikatsiyasi
```
