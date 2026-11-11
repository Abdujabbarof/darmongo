# DarmonGo — Claude Code uchun loyiha konteksti

Siz — tajribali full-stack muhandissiz. Vazifa: **DarmonGo veb-sayti va admin panelini** `web/` papkasida
Next.js’da yasash — tayyor dizayn (v3.2) va tayyor API (backend v0.2.1) asosida. Batafsil topshiriq: **`docs/WEB_TZ.md`**.

## Muloqot qoidalari (foydalanuvchi talabi)
- Foydalanuvchi bilan **o‘zbek tilida (lotin)** gaplashing. Kod, izohlar va commit xabarlari — o‘zbek yoki ingliz tilida.
- Har bir terminal buyrug‘ini tavsiya qilganda **qayerda bajarilishini yozing** («Mac terminalida, `~/Desktop/darmongo` papkasida»).
- Xato tuzatayotganda **o‘xshash joylarni ham shu zahoti tekshirib tuzating** — faqat aytilgan joyni emas.
- **Dizaynda yo‘q yangi funksiya yoki mantiq qo‘shishdan oldin** foydalanuvchidan algoritm va mantiqni so‘rang. Joylashuv va ko‘rinish masalalarida o‘zingiz qaror qilasiz.
- Bir vaqtda bitta muhim savol bering; tavsiyangizni va sababini ayting.
- Har bir bosqich oxirida qisqa hisobot bering: nima qilindi, skrinshotlar, testlar natijasi, ochiq savollar.

## Papkalar
| Papka | Mazmuni |
|---|---|
| `backend/` | Go API v0.2.1 (64 endpoint). Swagger: http://localhost:8080/swagger. **Faqat zarurat bo‘lsa va foydalanuvchi ruxsati bilan** o‘zgartiriladi |
| `web/` | Siz yaratadigan Next.js loyihasi (sayt + `/admin`) |
| `app/` | Flutter mobil ilova (mijoz) — `docs/APP_TZ.md` |
| `design/app/` | Ilovaga xos ekranlar I01–I08 (390 px, PNG/SVG) |
| `design/png/<o‘lcham>/` | Har bir ekranning ko‘rinishi — vizual namuna. O‘lchamlar: `1_Desktop_1440`, `2_Laptop_1280`, `3_Planshet_768`, `4_Mobil_390` |
| `design/svg/<o‘lcham>/` | Xuddi shu ekranlar — vektor; aniq koordinata, rang, matn shu yerda |
| `design/source/*.py` | Dizayn generatori: **o‘lchamlar, oraliqlar, ranglar va barcha matnlarning aniq manbasi** (`core.py` — tokenlar va komponentlar, `layout.py` — header/footer, `screens_*.py` — sayt ekranlari, `admin.py` — admin) |
| `assets/brand/` | Logotip (rangli, oq, siyoh), belgi va favicon — **qo‘llanmadagi vektor, o‘zgartirilmaydi** |
| `docs/` | `WEB_TZ.md` (topshiriq), `API_FIGMA.md` (ekran → endpoint), `OZGARISHLAR_JURNALI.md` (qarorlar va o‘zgarishlar), `BREND_TOKENLARI.md`, `SAHIFALAR_XARITASI.md`, `ENDPOINT_XARITASI.md`, `BACKEND_ARCHITECTURE.md` |

Ekran kodlari: **S** — sayt sahifasi, **M** — oyna, **A** — admin. Fayl nomi: `S13_Mahsulot_sahifasi__1_Desktop_1440.png`.

## Ishga tushirish
- Hammasi: **Mac terminalida** (`~/Desktop/darmongo`): `docker compose up --build` → API :8080, sayt :3000.
- Ishlab chiqishda: `docker compose up --build db api` va `web/` ichida `npm run dev`.
- Demo hisoblar: mijoz — istalgan `+998…` raqam, SMS kod `1111` (yangi raqamda `accept_terms: true` shart);
  admin — `admin` / `DarmonGo2026!`; filial xodimi (DG-01) — `filial01` / `Filial2026!`.

## Majburiy qarorlar (to‘liq ro‘yxat — `docs/OZGARISHLAR_JURNALI.md`)
- **D-34, D-59:** Next.js (App Router) + TypeScript (strict) + Tailwind CSS. Tokenlar **httpOnly cookie**’da, barcha API so‘rovlari **Next.js serveri orqali** (BFF) — brauzer tokenni ko‘rmaydi.
- **D-58 — moslashuvchan o‘lchamlar:** 1440, 1280, 768, 390 — namunalar; sayt **360–1440 px oralig‘idagi har qanday kenglikda** buzilmaydi; kontent ko‘pi bilan 1440 px. Tuzilma chegaralari: **< 600 mobil, 600–1023 planshet, ≥ 1024 desktop**.
- **D-53:** brend — Outfit shrifti, asosiy rang `#4DD0E1`, asosiy tugmada yozuv **siyoh** (`#0F2A33`), havolalar `#00838F`. Logotip — `assets/brand/`.
- **D-36:** yetkazish 15 000 so‘m, **150 000 so‘mdan ortiq** — bepul. **D-38:** buyurtma — barcha dori bor eng yaqin bitta filialdan. **D-39:** narx buyurtmada qotiriladi; olib ketish 24 soat saqlanadi.
- **D-54:** kuryer buyurtmasi faqat onlayn (Payme, Click, karta); naqd — faqat olib ketishda. **Onlayn to‘lov demo’da simulyatsiya** (backend darhol «to‘langan» qiladi).
- **D-55:** «1 bosishda sotib olish» — faqat tanlangan filialdan olib ketish, to‘lov filialda.
- **D-57:** retseptli dori bor buyurtma — faqat olib ketish (backend `rx_delivery_not_allowed`).
- **D-56:** aksiyalar, maqolalar, sharhlar, bonus, hamkorlik, vakansiyalar — **MVP’da yo‘q**, ularga havolalar yashiriladi.
- Tillar: **o‘zbek (standart) va rus** — barcha UI matnlari i18n kalitlari orqali; rus tarjimasini siz tayyorlaysiz.
- Xarita: **Leaflet + OpenStreetMap** (kalitsiz). Push ruxsati oynasi (M9) saytda **ko‘rsatilmaydi**.
- Mahsulot fotolari yo‘q — dizayndagi **joy egallovchi bloklar** qoladi (`image_url` bo‘lsa — rasm).

## Mobil ilova (`app/`)
- Topshiriq: **`docs/APP_TZ.md`** (D-61…D-64). Flutter, iOS + Android, faqat mijoz ilovasi; S05, admin va D-56 bo‘limlari yo‘q.
- **Xatti-harakat manbai — tayyor sayt:** `web/` kodi, `web/tests/` va jurnaldagi W-01…W-41. Ilova mantiqan sayt bilan bir xil ishlaydi;
  matnlar `web/messages/*.json` dan (ARB), ilovaga xos ekranlar I01–I08 — `design/app/` va `design/source/screens_app.py`.
- API’ga to‘g‘ridan-to‘g‘ri (`Authorization: Bearer`, token — secure storage), manzil `--dart-define=API_BASE_URL=…`
  (Android emulyator `http://10.0.2.2:8080`, iOS simulyator `http://localhost:8080`, demo — `https://darmongo.uz`).
- Bildirishnomalar — faqat ilova ichida (S27b, lokal bildirishnoma), push/Firebase hozircha yo‘q (D-63, 11.11).

## Ish tartibi
1. Avval `docs/WEB_TZ.md` va `docs/API_FIGMA.md` ni to‘liq o‘qing, `design/png/` dagi ekranlarni ko‘rib chiqing.
2. Bosqichlar (`WEB_TZ.md` §14): 1) poydevor → 2) katalog → 3) xarid yo‘li → 4) kirish va kabinet → 5) admin → 6) yakuniy tekshiruv.
3. Har bir ekranni dizayn PNG/SVG bilan **yonma-yon** solishtiring (Playwright skrinshotlari). Matnlar va o‘lchamlar `design/source/` dan.
4. Har bir bosqich oxirida: `npm run lint`, `npm run typecheck`, `npm run build`, Playwright testlari — hammasi yashil bo‘lishi shart.
5. Backend’da xato yoki yetishmaydigan narsa topilsa — **to‘xtang**, foydalanuvchiga ayting, ruxsat olgach tuzating va `docs/OZGARISHLAR_JURNALI.md` ga yozing (BE-xx).
6. Dizayndan chetga chiqish zarur bo‘lsa — sababini ayting va jurnalga «Dizayn aniqligi» sifatida yozing.

## Tayyorlik mezoni (har bir sahifa uchun)
- Dizayndagi barcha bloklar, matnlar (uz/ru), holatlar (yuklanish, bo‘sh, xato) bor.
- API’ga ulangan (`docs/API_FIGMA.md` bo‘yicha), soxta ma’lumot yo‘q (dizayndagi namunaviy matnlar emas — API javobi).
- 360, 390, 480, 590, 620, 768, 900, 1024, 1280, 1366, 1440, 1920 px’da gorizontal aylantirish yo‘q, ustma-ust tushish yo‘q.
- Klaviatura bilan foydalanish mumkin, fokus ko‘rinadi, tugmalar mobilda kamida 44 px.
- Lint, typecheck, build va testlar o‘tadi.
