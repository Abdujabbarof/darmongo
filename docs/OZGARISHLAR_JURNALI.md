# DarmonGo — o‘zgarishlar jurnali (dizayn → backend)

Yangilangan: 09.11.2026 · Dizayn: v3.2 · Backend: v0.2.1
Maqsad: dizayn tugagach backend’ni yangilashda hech narsa unutilmasligi. Har bir o‘zgarish shu yerga yoziladi.

## 1. Qarorlar (dizayn bosqichi)
| ID | Sana | Qaror | Holat |
|---|---|---|---|
| D-49 | 08.11 | Apple Developer hisobi yo‘q: iPhone’ga bepul Apple ID bilan, imzo 7 kun; iOS’da haqiqiy push yo‘q | Tasdiqlangan |
| D-50 | 08.11 | Veb-sayt tuzilmasi rigla.ru asosida 1:1, ko‘rinish DarmonGo’niki | Tasdiqlangan |
| D-51 | 08.11 | 4 o‘lcham (1440, 1280, 768, 390), matnlar o‘zbekcha, SVG → Figma (bepul) | Tasdiqlangan |
| D-52 | 08.11 | rigla.ru’dagi barcha bo‘limlar skeletga kiradi, bosqich belgisi bilan | Tasdiqlangan |
| D-53 | 08.11 | Brend: logotip va Outfit «DarmonGo2.pdf»dan, asosiy rang #4DD0E1, minimal uslub | Tasdiqlangan |
| D-54 | 09.11 | Kuryer buyurtmasi — faqat onlayn to‘lov; naqd — faqat filialdan olib ketishda (keyin qayta ko‘rilishi mumkin) | Tasdiqlangan |
| D-56 | 09.11 | Qamrov: hozir — admin panel (A01–A12) va zarur kichik sahifalar (M1, M5, M6, S37, S38, S39, S40); aksiyalar, maqolalar, sharhlar (S30–S36) va 4-to‘plam (S41–S63) keyinga qoldi, xaritada saqlanadi. D-52 shu tarzda o‘zgardi | Tasdiqlangan |
| D-57 | 09.11 | Hozircha: savatda retseptli dori bo‘lsa, buyurtma faqat olib ketish (demo’da bu qoida shart emas). Maqsad: mijoz JSHSHIR orqali shaxsini tasdiqlasa, retseptli dorini ham yetkazish — qonun ruxsat bergach (yuridik tekshiruv kerak) | Tasdiqlangan |
| D-58 | 09.11 | Moslashuvchan o‘lchamlar: 1440, 1280, 768, 390 — dizayn namunalari; sayt 360–1440 px oralig‘idagi istalgan kenglikda buzilmaydi. Kontent kengligi ko‘pi bilan 1440 px. Tuzilma chegaralari: < 600 mobil, 600–1023 planshet, ≥ 1024 desktop. Tekshiruv: 360, 390, 480, 590, 620, 768, 900, 1024, 1280, 1366, 1440, 1920 px — gorizontal aylantirish va ustma-ust tushish yo‘q | Tasdiqlangan |
| D-59 | 09.11 | Veb-sayt: Next.js, TypeScript va Tailwind CSS. Mijoz va admin tokenlari himoyalangan (httpOnly) cookie’da, API so‘rovlari Next.js serveri orqali | Tasdiqlangan |
| P-02 | — | Och fondagi logotip rangi: A (#4DD0E1) amalda, B (#0097A7) tavsiya qilingan | Javob kutilmoqda |
| D-60 | 09.11 | Birinchi tashrifdagi filial: joylashuv avtomatik so‘ralmaydi; sahifa DG-01 bilan ochiladi, panelda «Filialni tanlang». M2’da «Joylashuvimni aniqlash» bosilsa — eng yaqin faol filial belgilanadi. Foydalanuvchi tanlamaguncha `dg_branch` yozilmaydi (WEB_TZ §8.1) | Tasdiqlangan |
| D-55 | 09.11 | «1 bosishda sotib olish» — faqat tanlangan filialdan olib ketish, to‘lov filialda, telefon profildan, buyurtma darhol yaratiladi; yetkazish bu oqimga kirmaydi | Tasdiqlangan |
| D-61 | 10.11 | Mobil ilova — **mijoz ilovasi** (kuryer ilovasi keyin). Qamrov: saytning barcha mobil ekranlari, S05 (alifbo bo‘yicha dorilar) dan tashqari; D-56 dagi yashirin bo‘limlar ilovada ham yo‘q (APP_TZ §1) | Tasdiqlangan |
| D-62 | 10.11 | Flutter, bitta kod — iOS va Android; faqat telefon, portret. API’ga to‘g‘ridan-to‘g‘ri `Authorization: Bearer` bilan; token — telefonning himoyalangan xotirasida (D-34, D-41 davomi) | Tasdiqlangan |
| D-63 | 11.11 | Bildirishnomalar: ~~Android’da haqiqiy push (FCM)~~ — foydalanuvchi qarori (11.11): **ikkala platformada ham faqat ilova ichida** — S27b ro‘yxati, qo‘ng‘iroqchadagi son va lokal bildirishnoma (ilova ochiq bo‘lganda holat yangilansa). Firebase, BE-39 (FCM yuborish), BE-40 (`DELETE /devices`) va APP_TZ §11 dagi 5-bosqich hozircha qilinmaydi; keyin kerak bo‘lsa qo‘shiladi | Tasdiqlangan |
| D-64 | 11.11 | Kod joylashuvi: bitta repozitoriy; ilova — alohida `app/` papkasida (`backend/` va `web/` yonida). Keyin kerak bo‘lsa, `app/` tarixi bilan alohida repozitoriyga ajratiladi | Tasdiqlangan |

## 2. Backend vazifalari
| ID | Turi | Nima qilish kerak | Sabab | Ustuvorlik |
|---|---|---|---|---|
| BE-01 | Yangi endpoint | PATCH /me — ism va tilni saqlash | S22 | Yuqori |
| BE-02 | Yangi endpoint | /me/addresses — ro‘yxat, qo‘shish, tahrirlash, o‘chirish, asosiy manzil | S22b, S22c, S17 | Yuqori |
| BE-03 | Yangi endpoint | /me/favorites — qo‘shish, olib tashlash, ro‘yxat | S25, mahsulot kartasi | O‘rta |
| BE-04 | Yangi endpoint | /me/prescriptions — DMED’dan elektron retseptlar | S26 | Past (yurist va DMED integratsiyasi) |
| BE-05 | Yangi endpoint | /me/receipts — fiskal chek havolalari | S27 | O‘rta (kassa integratsiyasidan keyin, D-47) |
| BE-06 | Yangi endpoint | /me/settings — SMS, push va reklama roziligi, til | S27c, S21c | O‘rta |
| BE-07 | O‘zgartirish | /auth/otp/verify — oferta va shaxsiy ma’lumotlar roziligi (majburiy) va reklama roziligi (ixtiyoriy) saqlanadi | S21, S21c | Yuqori (huquqiy) |
| BE-08 | Yangi maydon | Buyurtmada olish kodi (pickup_code) va kuryerga topshirish kodi (handover_code); topshirishda tekshiriladi | S19, S20, S24 | Yuqori |
| BE-09 | Qoida | Yetkazishda faqat onlayn to‘lov, naqd — faqat olib ketishda; /checkout/quote va POST /orders tekshiradi, xato kodi payment_method_not_allowed | D-54, S18 | Yuqori |
| BE-10 | Qoida | Savatda retseptli dori bo‘lsa yetkazish taqiqlanadi, xato kodi rx_delivery_not_allowed | D-57, S16 | Demo’dan keyin |
| BE-11 | Yangi endpoint | Bildirishnomani o‘qilgan deb belgilash: bittasini va hammasini | S27b | O‘rta |
| BE-12 | O‘zgartirish | GET /orders — holat filtri (faol, yakunlangan, bekor qilingan) va sahifalash | S23 | O‘rta |
| BE-13 | Yangi endpoint | GET /branches/{id} — bitta filial ma’lumoti | S29 | Past |
| BE-14 | Yangi endpoint | Ma’lumotnomalar: /brands, /manufacturers, /forms, /substances (mahsulot soni bilan); /products filtrlari: brand, manufacturer, form, inn, letter, sort=price | S05–S12 | O‘rta |
| BE-15 | Ma’lumot modeli | Mahsulotga brand va ishlab chiqaruvchi mamlakati maydonlari | S06–S09 | O‘rta |
| BE-16 | Mavjudidan foydalanish | «1 bosishda sotib olish» uchun yangi endpoint shart emas: POST /orders — olib ketish, tanlangan filial, filialda to‘lash. Filialda qoldiq yetmasa — insufficient_stock (S40b). Mijoz tizimga kirmagan bo‘lsa, avval S21 ochiladi | D-55, S13, M4 | O‘rta |
| BE-17 | Yangi endpoint | Sharhlar, aksiyalar, maqolalar, ma’lumot sahifalari (CMS) | 3-to‘plam | Past |
| BE-18 | O‘zgartirish | POST /devices — brauzer push obunasi (web push) | M9 | Past |
| BE-19 | Yangi endpoint | POST /feedback — murojaat formasi (ism, telefon, mavzu, buyurtma raqami, xabar, rozilik) | S38 | O‘rta |
| BE-20 | Yangi maydon | Buyurtmada e-retsept tekshirilganligi: kim va qachon tekshirgan | A10 | Yuqori (Rx bilan ishlash uchun) |
| BE-21 | O‘zgartirish | GET /admin/dashboard — o‘rtacha chek, onlayn ulushi, kechikayotgan buyurtmalar, filiallar reytingi, ogohlantirishlar (muddati yaqin, kam qoldiq, narx tasdig‘i) | A02 | O‘rta |
| BE-22 | O‘zgartirish | GET /admin/products — qidiruv, filtrlar (toifa, Rx, bo‘lib sotish, nofaol) va sahifalash | A03 | O‘rta |
| BE-23 | O‘zgartirish | POST /admin/goods-receipts — yetkazib beruvchi, hujjat raqami va sanasi, xarid narxi | A08 | O‘rta (D-40 xarid moduli bilan) |
| BE-24 | O‘zgartirish | GET /admin/audit — filtrlar: turi, xodim, sana | A12 | Past |
| BE-25 | Yangi sozlama | Yetkazishda naqd to‘lov (standart: o‘chiq); BE-09 qoidasi shu sozlamaga tayanadi | A11, D-54 | Yuqori |
| BE-26 | O‘zgartirish | Buyurtmani topshirishda olish yoki topshirish kodi tekshiriladi (BE-08 davomi) | A10 | Yuqori |
| BE-27 | Tavsiya (chizilmagan) | Xodimlar va rollar boshqaruvi: hozir faqat 2 ta demo hisob bor, 24 ta filial uchun xodim qo‘shish kerak bo‘ladi — mantiqni tasdiqlash kerak | — | O‘rta |
| BE-28 | Keyin | Shtrix-kod va markirovka skaneri («Asl Belgisi» integratsiyasi) | A08 | Past |
| BE-29 | Kelajak | JSHSHIR orqali shaxsni tasdiqlash va tasdiqlangan mijozga retseptli dorini yetkazish (BE-10 qoidasini shu holatda yumshatish); qaysi identifikatsiya xizmati — keyin tanlanadi | D-57 | Qonun ruxsat bergach |

O‘zgarish talab qilmaydiganlar (backend allaqachon shunday ishlaydi): o‘zbek va rus tillari (til almashtirgich uchun); narx barcha filiallarda bir xil va buyurtmada qotiriladi; bekor qilish yig‘ish boshlanguncha; insufficient_stock xatosi analoglar bilan qaytadi; olib ketish 24 soat saqlanadi.

## 3. Dizayn o‘zgarishlari tarixi
| Versiya | Sana | O‘zgarish |
|---|---|---|
| v1 | 08.11 | Kulrang pilot — S01 (SVG → Figma) |
| v2 | 08.11 | rigla.ru tuzilmasi, 4 o‘lcham, 1-to‘plam (12 ta ekran) |
| v3 | 08.11 | Brend: logotip, Outfit, #4DD0E1, minimal uslub |
| v3 + 2A | 09.11 | Kirish, kabinet, filiallar, oynalar, xato holatlari (20 ta ekran). Footer matni tuzatildi: narx bir xil. Bekor qilish, bildirishnomalar va push ruxsati qo‘shildi |
| Backend v0.2.1 | 09.11 | Kompilyatsiya xatosi tuzatildi: filialni tahrirlash funksiyasiga mahsulot maydonlari tekshiruvi adashib qo‘shilgan edi |
| Backend v0.2 | 09.11 | Figma bilan 1:1: 64 ta endpoint, 002_figma.sql migratsiyasi, demo ma’lumotlar, OpenAPI 0.2, docs/API_FIGMA.md |
| v3.2 | 09.11 | Admin panel A01–A12 (desktop, laptop, planshet; planshetda — filial xodimi ekrani). Zarur kichik sahifalar: M1, M5, M6, S37, S38, S39, S40. Har bir sahifaga til almashtirgich (O‘z / Ру) qo‘shildi — backend uz/ru’ni qo‘llaydi, saytda esa almashtirgich yo‘q edi |
| v3.1 (jurnal 2-tahrir) | 09.11 | D-55 tasdiqlandi: M4 oynasi o‘zgarishsiz qoladi |
| v3.1 | 09.11 | D-54 qo‘llandi (S17, S18). 2B to‘plam — ma’lumotnomalar (S05–S12). Namunaviy ma’lumotlardan savdo belgilari olib tashlandi. Moddalar sahifasi narx bo‘yicha saralanadi |

## 4. MVP’da yashiriladigan havolalar (D-56)
- Bosh sahifadagi «Maqolalar» va «Mijozlar sharhlari» bloklari.
- Footer va yuqori menyudagi keyinga qolgan sahifalarga havolalar: aksiyalar ro‘yxati, bonus dasturi, hamkorlik, vakansiyalar.
- «Chegirmalar» — toifa sahifasi shablonida ishlaydi, yashirilmaydi; aksiya bannerlari toifa yoki qidiruv sahifasiga olib boradi.

## 5. Backend v0.2 — bajarilish holati
| Holat | Vazifalar |
|---|---|
| ✅ Bajarildi | BE-01, BE-02, BE-03, BE-06, BE-07, BE-08, BE-09, BE-10 (sozlama bilan, standart — o‘chiq), BE-11, BE-12, BE-13, BE-14, BE-15, BE-16 (yangi endpoint kerak bo‘lmadi), BE-19, BE-20, BE-21, BE-22, BE-23, BE-24, BE-25, BE-26 |
| ✅ Demo ko‘rinishida | BE-04 — DMED’gacha namunaviy retseptlar; BE-05 — cheklar ro‘yxati bor, fiskal havola kassa dasturi ulangach |
| ⏳ Keyin | BE-17 (sharhlar, aksiyalar, maqolalar — D-56), BE-18 (brauzer push), BE-27 (xodimlar boshqaruvi — mantiq kelishilmagan), BE-28 (markirovka — «Asl Belgisi» integratsiyasi; oddiy shtrix-kod skaneri 6-bosqichda BE-36 bilan qilindi), BE-29 (JSHSHIR) |
| ✅ 6-bosqichda (10.11) | BE-35 (audit narxi va logini, buyurtma qatorida partiya, filial telefoni va ish vaqti), BE-36 (shtrix-kod, USB skaner) — §12 |

Backend’da qo‘shimcha tuzatilgan joylar:
- Olish va topshirish kodlari endi xodimga ko‘rsatilmaydi — xodim kodni mijozdan so‘raydi (avval admin javobida ko‘rinib turardi).
- Admin ro‘yxatida mijoz telefoni niqoblanadi.
- Sozlamalar sahifasi yangi kalitlarni qabul qiladi, ichki belgilarni ko‘rsatmaydi.

Dizaynga kiritilgan aniqliklar (UI’da hisobga olinadi):
- A02: «Narx tasdig‘ini kutmoqda» o‘rniga «So‘nggi 7 kunda katta narx o‘zgarishlari» — narx tasdig‘i navbat emas, saqlashda darhol so‘raladi.
- S13: mahsulot sharhlari bloki MVP’da yashiriladi (D-56 bilan bir xil yondashuv).

## 6. Yangilanishi kerak bo‘lgan loyiha hujjatlari
- 08 — Risk and Decision Register: D-49…D-57 va P-02.
- 03 — Texnik topshiriq va 06 — Backlog: BE-01…BE-29.
- 10 — Talablar kuzatuv matritsasi: yangi ekranlar.

## 7. Veb-sayt — 1-bosqich (poydevor), 09.11.2026

Texnik qarorlar:
- Next.js 16.4: `middleware.ts` endi `proxy.ts` deb ataladi (vazifasi o‘sha) — `web/proxy.ts`.
- `cacheComponents` o‘chiq: sahifalar `dg_branch` cookie’siga bog‘liq; ochiq ma’lumotnomalar (`/categories`, `/settings/public`, `/pages`, `/branches`) 5 daqiqa keshlanadi.
- Tailwind v4 PostCSS plagini orqali; `magic-string` 0.30 ga qotirildi (`overrides`) — Node 22.11 da ES modulni `require` qilib bo‘lmaydi.
- Himoyalangan yo‘llar (`/profil`, `/kirish`, `/rasmiylashtirish`, `/buyurtma`) fonda oldindan yuklanmaydi (prefetch).

Dizayn aniqligi:
| № | Joy | O‘zgarish | Sabab |
|---|---|---|---|
| W-01 | Shrift | Rus matni uchun Outfit’ga zaxira — Onest (kirill) | Outfit’da kirill harflari yo‘q |
| W-02 | Header, tezkor havolalar | «Aksiyalar» yashirin; «Chegirmalar», «Bepul yetkazish», keyin dori bo‘limlari — `GET /categories` dan | D-56; dizayndagi ro‘yxat namunaviy, API’da «DarmonGo tavsiya qiladi», «Teri parvarishi» yo‘q |
| W-03 | Footer | «Hamkorlik va ish» ustuni, Maqolalar, Sharhlar, Tarix va jamoa, «Elektron cheklar» havolasi yashirin; havolalar `GET /pages` va `GET /categories` dan. App Store / Google Play — havolasiz belgi («tez orada») | D-56; ilova havolalari yo‘q |
| W-04 | M1 | Desktop bannerida «Narxi tushgan dorilar» → `/chegirmalar` (≥ 1280 px) | Aksiya bannerlari toifa sahifasiga olib boradi (§4) |
| W-05 | M2 | «Yetkazib berish» tabida — xarita (Leaflet) va `GET /geo/check`: hududda bo‘lsa eng yaqin filial tanlanadi, aks holda «Olib ketishga o‘tish» | Dizaynda faqat olib ketish tabi chizilgan |
| W-06 | S37 | «Kuchga kirgan sana» o‘rniga «Yangilangan sana» (`updated_at`); «PDF yuklab olish» hozircha yo‘q, «Chop etish» bor | API’da kuchga kirish sanasi va PDF yo‘q |
| W-07 | S38 | Telegram, e-pochta, bosh ofis kartalari yashirin; xaritada barcha faol filiallar | Ma’lumot hali yo‘q (dizaynda `[bot nomi]` kabi joy egallovchilar) |

Backend kuzatuvi (o‘zgartirilmadi): `GET /pages/{slug}?lang=ru` — `body_ru` bo‘sh bo‘lsa sarlavha ham o‘zbekcha qaytadi; sayt `GET /pages` dagi `title_ru` ni ishlatadi. Sahifalarning rus matni bazada yo‘q.

| ID | Turi | Nima qilish kerak | Sabab | Ustuvorlik |
|---|---|---|---|---|
| BE-30 | Ma’lumot | `pages` jadvalidagi `body_ru` ustunini rus matnlari bilan to‘ldirish (yurist matni tayyor bo‘lgach). Kod o‘zgarishi shart emas: matn qo‘shilishi bilan `/ru/sahifa/...` avtomatik ruscha ko‘rsatadi | 09.11 — foydalanuvchi tasdiqladi: keyinroq qo‘shiladi | Past (CMS — BE-17 bilan) |

## 8. Veb-sayt — 2-bosqich (katalog), 09.11.2026

Doira: S01–S12, S32 (`/chegirmalar`), M6, S40 (bo‘sh, xato va yuklanish holatlari).

Texnik qarorlar:
- Filtrlar URL’da, API parametrlari bilan bir xil nomda: `in_branch`, `delivery`, `rx`, `partial`, `tag`, `form`, `brand`, `country`, `price_min`, `price_max`, `sort`, `page`. Filtrlangan sahifa indekslanmaydi (`noindex`), kanonik — filtrsiz manzil.
- **Disjunktiv facet:** backend facet’larni barcha filtrlar bilan hisoblaydi, shuning uchun bitta brend tanlansa, boshqa brendlar ro‘yxatdan yo‘qoladi. Sayt har bir faol ko‘p tanlovli guruh (simptom, shakl, brend, mamlakat, retsept) uchun shu guruhsiz qo‘shimcha `limit=1` so‘rov yuboradi. Variantlar ro‘yxati va narx oralig‘i — filtrsiz kontekstdan. Backend o‘zgartirilmadi.
- Filtr paneli «qoralama» bilan ishlaydi (dizayndagi «Ko‘rsatish — N ta» tugmasi): har o‘zgarishda natija soni oldindan so‘raladi (300 ms). Faol filtr chiplari (×), tezkor chiplar va saralash — darhol qo‘llanadi.
- «Yana 24 ta ko‘rsatish» mahsulotlarni shu sahifaga qo‘shadi (URL o‘zgarmaydi). Sahifa raqamlari esa `?page=N` havolalari (planshet va desktop).
- Kontekst sahifalarida (brend, ishlab chiqaruvchi, modda, shakl) shu guruh filtri yashiriladi; modda sahifasida standart saralash — `price_asc` (S12 «Avval arzonlari»).
- Ko‘rinish (plitka / ro‘yxat) — brauzer xotirasida (`dg_view`), har bir mijozga alohida.
- API ma’lumotnomalari dori shakli va mamlakatni faqat o‘zbekcha beradi. Rus tili uchun `web/lib/labels.ts` dagi lug‘at ishlatiladi; lug‘atda yo‘q qiymat asl nomi bilan ko‘rsatiladi.

Dizayn aniqligi:
| № | Joy | O‘zgarish | Sabab |
|---|---|---|---|
| W-08 | S03, S07, S09, S12 | «{nom} haqida» matn bloki yashirin | API’da toifa, brend va modda tavsifi yo‘q (soxta matn qo‘yilmaydi) |
| W-09 | S03 | Tezkor chiplar: ota toifada — ichki bo‘limlar, ichki toifada — simptom teglari (filtr). S07/S09 — brend yoki ishlab chiqaruvchining toifalari, S12 — dori shakllari | Dizayndagi chiplar namunaviy; API’da shu ma’lumotlar bor |
| W-10 | Mahsulot kartasi | Mavjudlik: «{tuman}da bor» (`available_in_branch > 0`), «Boshqa filiallarda bor», «Mavjud emas» (tugma o‘chiq). Yurak: mehmon — `/kirish?next=…`, kirgan mijoz — `PUT/DELETE /me/favorites/{id}` | Dizaynda faqat «bor» holati chizilgan |
| W-11 | Mahsulot kartasi | «1 bosishda sotib olish» → `/mahsulot/{id}?buy=1`; M4 3-bosqichda shu yerda ochiladi | M4 — 3-bosqich doirasi |
| W-12 | S04 | So‘rov bo‘yicha tavsiya chiplari («Paratsetamol sirop» kabi) yashirin; o‘rnida simptom teglari. Modda kartasi — `GET /substances?q` dagi eng mos modda. «Maqolalar» tabi yashirin | API’da qidiruv tavsiyalari yo‘q; D-56 |
| W-13 | S01 | Aksiya bannerlari — `promo_banners` (sarlavha va izoh bilan). Brend plitkalarida logotip o‘rniga nom. «Brend liniyalari» chipi, Maqolalar va Sharhlar yashirin. SEO matni API’dagi shartlar asosida | API’da logotip va brend liniyalari yo‘q; D-56 |
| W-14 | S06, S11 | Alifboda «Barchasi» katagi bor va standart holatda barcha nomlar ko‘rsatiladi; bo‘sh harflar o‘chiq | Brendlar va moddalar soni kam — harf tanlamasdan ham ko‘rinadi |
| W-15 | S05 | «Yana N ta nom» o‘rniga «Keyingi N ta nom» (`?page=`). Sahifada 120 ta nom | Ro‘yxat server tomonda sahifalanadi |
| W-16 | S02 mobil | Ichki bo‘limlar shu yerning o‘zida ochiladi (akkordeon), «Bo‘limdagi barcha mahsulotlar» havolasi bilan | Dizayn izohi: «bosilganda ichki bo‘limlar ochiladi» |
| W-17 | Katalog | `/katalog?collection=hits|new|partial` — bosh sahifa bannerlari va «Barchasi» havolasi uchun to‘plam listingi (S03 shablonida) | Bannerning `link_type: collection` turi uchun sahifa kerak |

Backend o‘zgarishlari (09.11 — foydalanuvchi ruxsati bilan):
| ID | Turi | O‘zgarish | Sabab | Holat |
|---|---|---|---|---|
| BE-31 | Xato | `GET /products?brand=` vergul bilan ro‘yxatni qabul qiladi (`p.brand = ANY`), `form` va `country` kabi | Avval faqat bitta qiymat ishlardi: filtrda ikki brend tanlansa 0 natija chiqardi | Bajarildi (`catalog2.go`, `openapi.yaml`) |
| BE-32 | Yangi | `GET /products?ids=1,5,9` — aniq mahsulotlar, ko‘pi bilan 200 ta | Savat (S15) mahsulot nomi, rasmi, Rx va blister ma’lumotini bitta so‘rovda oladi | Bajarildi |

S37: «PDF yuklab olish» — brauzerning chop etish oynasi («PDF sifatida saqlash»), fayl nomi — hujjat nomi; «Chop etish» — planshet va desktopda (W-06 yangilandi, 09.11 foydalanuvchi tasdiqladi). Mahsulot kartasidagi yurak: mehmon → `/kirish?next=` (W-10, tasdiqlandi).

## 9. Veb-sayt — 3-bosqich (xarid yo‘li), 10.11.2026

Doira: S13 (mahsulot), S14 (filiallardagi qoldiq), S15 (savat), S16/S17 (olib ketish / yetkazish), S18 (to‘lov), S19 (qabul qilindi), S20 (kuzatish), M4 (1 bosishda), M7 (bekor qilish), S40b (xato holatlari), S21/S21b/S21c (kirish — E2E uchun shu bosqichda).

Texnik qarorlar:
- Savat — brauzer xotirasida (`lib/cart.ts`), mahsulot ma’lumotlari `GET /products?ids=` (BE-32) dan. Rasmiylashtirish qoralamasi — `sessionStorage` (`dg_checkout`); tab yopilsa yo‘qoladi.
- Hisob-kitob faqat `POST /checkout/quote` dan (narx, yetkazish, filial, to‘lov usullari, Rx/sovuq zanjir). Savatda: yetkazish manzili hali yo‘q bo‘lsa — tanlangan filialdan olib ketish bo‘yicha taxminiy hisob; tanlangan filialda hammasi bo‘lmasa (`insufficient_stock`) — filialsiz so‘rov, backend «hammasi bor» eng yaqin filialni beradi (D-38).
- `POST /orders` — `Idempotency-Key` bilan; tarmoq uzilsa «Qayta urinish» o‘sha kalit bilan yuboriladi (ikki marta buyurtma bo‘lmaydi). Muvaffaqiyatda savatdan faqat buyurtma qilingan qatorlar o‘chadi.
- Qabul qiluvchi: standart — mijozning o‘zi (`GET /me`); «Boshqa odam oladi» belgilansa ism va telefon tahrirlanadi.
- S20 har 10 soniyada yangilanadi, yakuniy holatda (topshirildi, bekor qilindi) to‘xtaydi.
- Kirish: `window.location.assign` bilan to‘liq yuklash — server qobig‘i (header, filial) yangi httpOnly cookie bilan chiziladi. `?next=` faqat sayt ichidagi yo‘l (`lib/next-path.ts`).
- Rus tilida blister miqdori «× блистер» shaklida (ko‘plik shakllari o‘rniga), API birligi bilan mos.
- Mobil: pastki sticky panel (S13, S15–S18) bo‘lgan sahifada pastki menyu yashiriladi.

Dizayn aniqligi:
| № | Joy | O‘zgarish | Sabab |
|---|---|---|---|
| W-18 | S20 | «Buyurtmani bekor qilish» tugmasi → M7 (dizaynda S20 da tugma chizilmagan, M7 matnlari ishlatildi). Filial yig‘ishni boshlagan bo‘lsa (`invalid_status_transition`) — S40b «endi bekor qilib bo‘lmaydi» + Yordam | M7 qayerdan ochilishi dizaynda ko‘rsatilmagan |
| W-19 | S14 | Chiplar — faqat «24/7»; «Hozir ochiq» va «Yetkazish mumkin» yashirin. Filial telefoni ko‘rsatilmaydi | API’da ish vaqti jadvali va filial telefoni yo‘q |
| W-20 | S13 | Sharhlar va reyting yashirin; «Dozasi», «Farmakologik ta’siri» bo‘limlari — API’da bo‘lsagina. Bo‘sh yo‘riqnoma bo‘limlari yashiriladi. Foto — joy egallovchi | D-56; API’da bu maydonlar yo‘q |
| W-21 | M4 | Retseptli dori uchun e-retsept raqami maydoni (S18 dagidek) | Backend Rx buyurtmada `erx_required` qaytaradi |
| W-22 | S19 | Ilova bloki — havolasiz, «tez orada» | Ilova havolalari hali yo‘q (W-03 kabi) |
| W-23 | S16 | Koordinatasi yo‘q filiallar masofasiz, ro‘yxat oxirida | Ba’zi filiallarda `lat/lng` yo‘q |

Backend o‘zgartirilmadi.

## 10. Veb-sayt — 4-bosqich (kirish va kabinet), 10.11.2026

Doira: S22 (profil), S22b/S22c (manzillar), S23 (buyurtmalarim), S24 (tafsilot) + M7, S25 (sevimlilar), S26 (retseptlar), S27 (cheklar), S27b (bildirishnomalar), S27c (sozlamalar), S28 (dorixonalar), S29 (dorixona sahifasi). S21 — 3-bosqichda.

Texnik qarorlar:
- Kabinet sahifalari server komponentlari: `GET /me` bir so‘rovda bir marta (`lib/account-server.ts`), token eskirgan bo‘lsa — `/kirish?next=…`. Menyudagi sonlar — `me.counts` (0 bo‘lsa ko‘rsatilmaydi, 99 dan ko‘pi «99+»).
- Ramka (`AccountFrame`): desktopda chap menyu, planshetda chiplar qatori, mobilda «‹ orqaga» havolasi; S22 mobilda — profil kartasi va menyu ro‘yxati.
- Til almashtirish (S22, S27c, S21c): `PATCH /me {lang}` + `NEXT_LOCALE` cookie + to‘liq yuklash. Cookie yangilanmasa next-intl `/profil` ni yana `/ru/profil` ga qaytarardi (S21c da ham shu xato bor edi — tuzatildi).
- Qayta buyurtma: `GET /orders/{id}` qatorlari savatga qo‘shiladi, narx savatda qayta hisoblanadi (§8.9).
- S26 «Dorini savatga qo‘shish»: har bir retsept qatoridan sotuvdagi eng arzon dori (`products[]` — arzonidan), `packs` qadoq; e-retsept raqami rasmiylashtirish qoralamasiga yoziladi (S18 da tayyor turadi).
- S24 10 soniyada yangilanadi (yakuniy holatgacha), S20 bilan bir xil kesh kaliti — M7 natijasi darhol ko‘rinadi.
- Sevimlidan olib tashlanganda kabinetda ro‘yxat va son yangilanadi (`router.refresh`).
- S28/S29 ochiq sahifalar: sitemap’ga filiallar qo‘shildi, S29 da `Pharmacy` JSON-LD.

Dizayn aniqligi:
| № | Joy | O‘zgarish | Sabab |
|---|---|---|---|
| W-19 (yangilandi) | S14 / S29 | Filial telefoni S29 da bor (`GET /branches/{id}`), S14 da — yo‘q | `/products/{id}/availability` telefonni bermaydi |
| W-24 | S22 | Mobilda qalam bosilganda shakl ochiladi; mobilda «Faol buyurtmalar» bloki yo‘q (dizayndagidek). Faol buyurtma bo‘lmasa — «Katalogga o‘tish» | Dizaynda tahrirlash joyi ko‘rsatilmagan |
| W-25 | S23 | Yakunlangan kartada «Chek» → `/profil/cheklar`; buyurtma raqami — tafsilotga havola. Sahifalash: 20 tadan, «Oldingi / Keyingi» | Alohida chek sahifasi yo‘q |
| W-26 | S24 | To‘lov kartasida «Kuzatish» (yo‘ldagi yetkazish) va «Qayta buyurtma» (yakunlangan) tugmalari; «Yordam» → `/kontaktlar` | §8.9; dizaynda faqat «qabul qilindi» holati chizilgan |
| W-27 | S22b / S22c | O‘chirishdan oldin tasdiq oynasi; hududdan tashqaridagi manzilda «Hududdan tashqarida» belgisi; bunday manzilni saqlash mumkin (izoh bilan) | API `in_zone` qaytaradi; tasodifiy o‘chirishdan himoya |
| W-28 | S26 | «Ishlatilgan» sanasiz; muddati o‘tgan retsept — «Muddati o‘tgan — sana» | API’da `used_at` yo‘q; `expired` holati bor |
| W-29 | S27b | Ikonka: buyurtma — quti, boshqasi — hujjat; sarlavha va matn API’dan (buyurtma raqamisiz) | API bildirishnoma turini va raqamini bermaydi |
| W-30 | S28 | «Yetkazish hududi» chipi yashirin; «Eng yaqini» — joylashuv so‘raladi va masofa bo‘yicha saralanadi; «Tuman» — ro‘yxatdan tanlash | Barcha filiallar yetkazadi, hudud ma’lumoti yo‘q |
| W-31 | S29 | «Yo‘nalish olish» — Google Maps yo‘nalishi (yangi oynada); «Mo‘ljal» yo‘q | API’da mo‘ljal maydoni yo‘q |

Backend’da topilgan xatolar (10.11 — foydalanuvchi ruxsati bilan tuzatildi):
| ID | Turi | Muammo | Holat |
|---|---|---|---|
| BE-33 | Xato | `GET /me/prescriptions` — yangi mijozning birinchi parallel so‘rovlarida demo retseptlar ikki marta yaratiladi → `prescriptions_customer_id_number_key` → 500 | Bajarildi: tranzaksiyada mijoz qatori qulflanadi (`SELECT … FOR UPDATE`), so‘ng sanaladi (`me.go`) |
| BE-34 | Xato | `POST /me/addresses` (`is_default: true`) parallel so‘rovlarda → `customer_addresses_default_idx` → 500 | Bajarildi: yaratish va tahrirlashda mijoz qatori qulflanadi — so‘rovlar navbat bilan, asosiy manzil bitta (`me.go`) |

## 11. Veb-sayt — 5-bosqich (admin panel A01–A12), 10.11.2026

Qilingan ishlar:
- `/admin` — saytdan alohida root layout (`app/admin/layout.tsx`, `[locale]` segmentisiz). Til — `NEXT_LOCALE` cookie’sidan (`i18n/request.ts`), barcha matnlar `admin` i18n namespace’ida (uz/ru, ~390 kalit). Shriftlar `lib/fonts.ts` ga ko‘chirildi.
- Kirish (A01): BFF `POST /api/auth/admin/login` → httpOnly `dg_staff`; «Shu qurilmada eslab qolish» o‘chirilsa — sessiya cookie’si. Super Admin → Dashboard, filial xodimi → Buyurtmalar. Chiqish (`scope: staff`) `dg_admin_branch` ni ham o‘chiradi.
- Qobiq (`components/admin/AdminShell`, `PageHead`): siyoh menyu — ≥ 1440 px 248, 1024–1439 px 216, 600–1023 px 76 (faqat ikonkalar), < 600 px — tepada gorizontal ikonka menyusi. Filial xodimi menyusi: Buyurtmalar, Qoldiq, Tovar qabul qilish; Super Admin sahifalari serverda `requireSuper` bilan yopiq (xodim → Buyurtmalar).
- Filial tanlovi (Super Admin): tepadagi chip → `dg_admin_branch` cookie (0 — barcha filiallar); Dashboard, Buyurtmalar, Qoldiq shu filial bo‘yicha. Filial xodimi — faqat o‘z filiali (o‘zgartirib bo‘lmaydi).
- Ma’lumotlar mijoz tomonida React Query bilan (BFF orqali); Buyurtmalar 15 s, buyurtma kartasi 10 s, Dashboard 60 s da yangilanadi. 401 → `/admin/kirish`.
- A04: narx ±30% dan ko‘p o‘zgarsa — ogohlantirish va «O‘zgarishni tasdiqlayman» (`confirm_large_change`), sabab — `price_change_reason`; server `approval_required` qaytarsa ham shu belgi so‘raladi. Blister narxi backend formulasi bilan (`ceil(narx / blister / 100) × 100`).
- A08: qatorlar avval brauzerda (bo‘sh maydonlar), so‘ng serverda tekshiriladi; `details.lines[]` dagi xato qator raqami bilan qatorda va umumiy blokda ko‘rsatiladi, hech narsa yozilmaydi; tuzatib qayta yuborilganda — «Kirim qilindi».
- A09/A10: holat tugmalari backend holatlar mashinasiga mos; topshirishda mijoz aytgan 4 xonali kod (kodlar xodimga ko‘rsatilmaydi); retseptli buyurtmada avval «Farmatsevt retseptni tekshirdi» (`verify-erx`); bekor qilish — tasdiq oynasi va sabab.
- Testlar: `tests/admin.spec.ts` (6 ta: A01; (5) kirim; (6) narx +40%; holatlar; (9) filial xodimi va planshet doskasi; ro‘yxatlar/filtrlar/sozlamalar), `routes.ts` ga 14 ta admin marshruti (12 kenglikda overflow + dizayn bilan yonma-yon).

Dizayn aniqligi:
| № | Joy | O‘zgarish | Sabab |
|---|---|---|---|
| W-32 | Qobiq | Qo‘ng‘iroqcha va «Buyurtmalar» nishoni — «Yangi» (tasdiqlangan, yig‘ilmagan) buyurtmalar soni, qo‘ng‘iroqcha bosilganda Buyurtmalar. Avatar — menyu (ism, rol, «Saytga o‘tish», «Chiqish») | Xodim bildirishnomalari API’si yo‘q; dizaynda chiqish joyi yo‘q |
| W-33 | A02 | «Kechagiga nisbatan» foizlari demo rejimda «—» | Demo grafik tarixi statik (`demo_daily_sales` 08.11 da tugaydi) — bugungi haqiqiy son bilan solishtirish noto‘g‘ri foiz beradi |
| W-34 | A02 | «Narx tasdig‘ini kutmoqda» o‘rniga «Katta narx o‘zgarishlari — oxirgi 7 kun»; ogohlantirish kartalari tegishli sahifaga olib boradi; filiallar reytingi — 5 ta | API `large_price_changes_7d` — tasdiqlangan o‘zgarishlar soni, kutayotganlar navbati yo‘q |
| W-35 | A04 | «Qadoqdagi birlik / Blisterda» o‘rniga bitta maydon — «Qadoqdagi blisterlar soni» (`units_per_pack`); yangi mahsulotda SKU (ixtiyoriy); narx tarixida eski → yangi narx | API’da blister ichidagi dona soni yo‘q |
| W-36 | A05 / A06 | «Pozitsiya» o‘rniga «Qoldiq, birlik» (ro‘yxatda); ~~«Telefon» va «Ish vaqti» o‘rniga «Har kuni, 24 soat» belgisi~~ (6-bosqichda BE-35 bilan qo‘shildi); holat o‘zgarishi tasdiq oynasi va sabab bilan; «Faollashtirish» (yopiq/arxiv/rejalashtirilgan filial uchun) | API filial telefoni va ish vaqtini saqlamaydi; `allowed_transitions` |
| W-37 | A07 | «Belgi» ustunida faqat «Muddati yaqin / Yaroqli»; Super Admin «Barcha filiallar» rejimida — filial tanlash so‘raladi | API `branch_id` siz qoldiq bermaydi; kam qoldiq chegarasi xodimga ochiq emas |
| W-38 | A08 | ~~«Shtrix-kod skaneri» tugmasi yo‘q~~ (6-bosqichda BE-36 bilan qo‘shildi); mahsulot — nom/SKU/shtrix-kod bo‘yicha qidiruvdan tanlanadi; qator o‘chirish tugmasi | — |
| W-39 | A09 | Jadvalga qidiruv (raqam yoki telefon oxiri) qo‘shildi; filtrlarda soni ko‘rsatiladi; filial xodimiga < 1024 px — doska, ≥ 1024 px — jadval (filial ustunisiz). Doskada «Tayyor» yetkazish buyurtmasi — «Kuryerga topshirish», olib ketish — kartaga o‘tib kod bilan topshirish | API `q` qo‘llaydi; kod faqat kartada kiritiladi |
| W-40 | A10 | ~~«Partiya (FEFO)» ustuni o‘rniga «Summa»~~ — 6-bosqichda BE-35 bilan dizayndagidek «Partiya» ustuni | — |
| W-41 | A12 | ~~«Kim» — rol va raqam; narx qiymatlarisiz~~ — 6-bosqichda BE-35 bilan: «Kim» — xodim logini, narx o‘zgarishida «eski → yangi» | — |

## 12. Veb-sayt — 6-bosqich (yakuniy tekshiruv), 10.11.2026

Foydalanuvchi qarorlari (10.11):
- «BE-35 ni ham qil, backend’ni o‘zgartirishga ruxsat beraman» — audit eski/yangi narx va login, buyurtma qatorida partiya, filial telefoni va ish vaqti.
- Shtrix-kod skaneri — **USB skaner** (klaviatura kabi yozadi, oxirida Enter). Algoritm kelishildi (BE-36): mahsulot formasida «Shtrix-kod» maydoni (8–14 raqam, takrorlanmaydi); kirimda mahsulot maydoniga skanerlansa aniq kod bo‘yicha topiladi → mahsulot tanlanadi, kursor seriyaga o‘tadi; topilmasa — xabar va (Super Admin uchun) shu kod bilan yangi mahsulot yaratish havolasi; nom bo‘yicha qo‘lda qidirish ham ishlaydi; mahsulotlar ro‘yxati qidiruvi ham shtrix-kodni topadi.

Backend o‘zgarishlari (foydalanuvchi ruxsati bilan, API v0.2.2, migratsiya `003_be35_be36.sql`):
| ID | Turi | Muammo / talab | Holat |
|---|---|---|---|
| BE-35 | Yetishmaydi | Audit: eski → yangi narx va xodim logini; `details` da «col = $N» o‘rniga maydon nomlari | Bajarildi: `audit_log.meta` (JSONB, eski yozuvlar narx tarixidan to‘ldirildi); `GET /admin/audit` — `actor_login`, `actor_name`, `meta`, `old_price`, `new_price`; `actor` filtri login bo‘yicha ham; `kind=prices` — faqat narx o‘zgarishlari (`meta.old_price`) va yangi mahsulotlar; eski yozuvlardagi «col = $N» javobda maydon nomlariga aylantiriladi |
| BE-35 | Yetishmaydi | Buyurtma qatorlarida partiya (A10 «Partiya (FEFO)») | Bajarildi: xodim API’sida (`GET /admin/orders/{id}`, holat va e-retsept javoblari) `items[].batches[]` — `series`, `expiry_date`, `qty` (bekor qilinmagan rezervlar) |
| BE-35 | Yetishmaydi | Filial telefoni va ish vaqti (A06, S29) | Bajarildi: `branches.phone`, `branches.hours`; `POST/PATCH /admin/branches` (`phone` — +998XXXXXXXXX yoki bo‘sh), barcha filial javoblarida; `GET /branches/{id}` — filial telefoni (bo‘sh bo‘lsa umumiy raqam) va `hours` (24/7 bo‘lmasa) |
| BE-35 | Xato | `PATCH /admin/orders/{id}/status` javobida mijozning olish va topshirish kodlari qaytardi (BE-26 ga zid) | Bajarildi: javob `writeStaffOrder` orqali — kodlarsiz |
| BE-36 | Yetishmaydi | Mahsulot shtrix-kodi (USB skaner) | Bajarildi: `products.barcode` (bo‘sh yoki 8–14 raqam, noyob indeks), `POST/PATCH /admin/products` (`barcode`; band bo‘lsa 409 `barcode_taken`), `GET /admin/products?barcode=` (aniq) va `q` shtrix-kodni aniq moslikda topadi; qoldiq qidiruvi ham |

Veb o‘zgarishlari:
- A04: «Shtrix-kod» maydoni (faqat raqam, Enter formani yubormaydi); `/admin/mahsulotlar/yangi?barcode=` — kod oldindan to‘ldiriladi.
- A08: «Shtrix-kod skaneri» tugmasi (birinchi bo‘sh qatorga yoki yangi qatorga kursor qo‘yadi va ko‘rsatma chiqaradi); mahsulot maydonida 8–14 raqam + Enter → `?barcode=`; topilmasa — xabar, Super Admin’ga «Shu kod bilan yangi mahsulot yaratish», filial xodimiga «administratorga murojaat qiling».
- A06: «Telefon» (+998 formatlanadi) va «Ish vaqti» (24/7 yoqilgan bo‘lsa — «Har kuni, 24 soat», o‘chirilsa majburiy). S29 — filial telefoni formatlangan, ish vaqti bo‘sh bo‘lsa «—».
- A10: dizayndagidek «Mahsulotlar va partiyalar (FEFO)» — Mahsulot, Soni, Partiya («seriya, dd.mm.yyyy»; bir nechta partiya — har biri soni bilan).
- A12: «Kim» — xodim logini (ismi — sichqoncha ustida), narx o‘zgarishi — «20 500 → 21 700» va boshqa o‘zgargan maydonlar.
- A04 va A06 saqlashda endi faqat o‘zgargan maydonlarni yuboradi (avval hammasi yuborilardi va auditda barcha maydonlar «o‘zgargan» ko‘rinardi); o‘zgarish bo‘lmasa — «O‘zgarish yo‘q».
- Xatolar (tekshiruvda topildi): A08 qator kalitlari server va brauzerda har xil edi (modul hisoblagichi → hydration mismatch, `id`/fokus mos kelmasdi) — birinchi qator kaliti doim 0; A10 «Farmatsevt retseptni tekshirdi» belgisi so‘rov ketayotganda darhol belgilanadi.
- Kirish imkoniyati (§11): yangi `tests/a11y.spec.ts` — har bir marshrut 390 va 1440 px da: `html[lang]`, bitta ko‘rinadigan `h1`, nomsiz tugma/havola/maydon yo‘q, `alt`, mobilda bosiladigan joy ≥ 44 px. Tuzatildi: header filial tugmasi (bosish maydoni 42 → 44 px), bosh sahifa karusel nuqtalari (24 → 44 px), admin mobil logotipi (18 → 44 px).
- E2E 3 (§13): admin qismi endi UI orqali (Super Admin, A10): e-retsept tekshiruvisiz topshirib bo‘lmaydi → tekshiruv → mijoz kodi bilan topshirish → mijoz sahifasida «Yetkazildi».
- Testlar: `tests/admin.spec.ts` ga 3 ta (BE-36 shtrix-kod va skaner, xodimga «administratorga murojaat», BE-35 filial telefoni/ish vaqti va audit narxi) va A10 partiya tekshiruvi.
- Demo ma’lumot: testlar yaratgan «Tayyor»/«Yig‘ilmoqda» buyurtmalar DG-01 dagi qoldiqni band qilib qo‘yadi (olib ketish 24 soat saqlanadi). 10.11 da Aspirin’ning hamma qoldig‘i band bo‘lib, S15 savat testi `insufficient_stock` olgan — DG-01 ga demo kirim qilindi (Aspirin, Paratsetamol, Nurofen — 50 qadoqdan, hujjat «DEMO-…»). Toza baza uchun: `docker compose down -v && docker compose up --build`.

## 13. Serverga joylash (darmongo.uz, UzCloud), 10.11.2026

Foydalanuvchi: «UzCloud’ga joylaymiz, domen darmongo.uz»; backend o‘zgarishiga ruxsat berildi.

| ID | Turi | Muammo | Holat |
|---|---|---|---|
| BE-37 | Xavfsizlik | Admin parollari va JWT kaliti kodda qotirilgan (repozitoriyda ochiq) | Bajarildi: `ADMIN_PASSWORD`, `STAFF_PASSWORD` muhit o‘zgaruvchilari (seed va har ishga tushishda bazadagi parolni yangilash); `APP_ENV=production` da demo `JWT_SECRET` (yoki < 32 belgi) va demo/qisqa (< 12) parollar bilan API ishga tushmaydi (`config.go`, `app.go`, `seed.go`). Lokal demo o‘zgarmadi |

Qo‘shilgan fayllar: `docker-compose.prod.yml` (db, api, web, Caddy; tashqariga faqat 80/443, `restart: unless-stopped`), `deploy/Caddyfile` (Let’s Encrypt HTTPS, www → asosiy domen, HSTS), `deploy/setup-server.sh` (Docker, ufw, tasodifiy `.env.prod`, ishga tushirish), `deploy/README.md`, `.env.prod.example`. `web/Dockerfile` — `NEXT_PUBLIC_SITE_URL` build argumenti (sitemap/robots uchun).

Xato (10.11, serverda topildi): xaritalar ko‘rinmasdi — faqat fon rangi. Sabab: `MapView` o‘rami (`div[role=region]`) balandliksiz edi, `MapContainer` (`size-full`) 0 px bo‘lib qolardi (faqat «Kontaktlar» o‘lcham berardi). Tuzatildi: o‘ram `absolute inset-0` (ota blok — `relative`, o‘lchamli; S29 desktopdagi `min-height` holati ham), barcha 10 ta xarita joyi tekshirildi. Test: `shell.spec.ts` «xarita: balandligi 0 px emas».

Xarita belgilari (10.11, foydalanuvchi so‘rovi): `MapPin.kind` — `branch` (tomchi, ichida «+»), `home` (tomchi, ichida uy — yetkazish manzili: S16, S19, S20, S22c), `courier` (siyoh doira va oq skuter — dizayn `map_box` `courier`, boshqa belgilar ustida), `point` (oddiy nuqta — M2 joylashuv). Standart — `branch`.

## 14. Mobil ilova — tayyorgarlik, 11.11.2026

Foydalanuvchi: «ha, Caddyfile'ga qo'sh».

| ID | Turi | Muammo | Holat |
|---|---|---|---|
| BE-38 | Joylash | Go API tashqariga ochiq emas edi (hamma so‘rov saytga ketardi, `/api/v1/*` → Next.js 404) — mobil ilova API’ga ulana olmaydi | Bajarildi: `deploy/Caddyfile` — `/api/v1/*` va `/healthz` → `api:8080`, qolgani → `web:3000`; Swagger yopiq. Sayt yo‘llari (`/api/proxy`, `/api/auth`) bilan to‘qnashmaydi. Server nginx’da bo‘lsa — `deploy/README.md` dagi `location` bloki. Go kodi o‘zgarmadi |

Qarorlar: D-61…D-64 (§1). D-63 11.11 da o‘zgardi — bildirishnomalar faqat ilova ichida, push/Firebase (BE-39, BE-40, APP_TZ 5-bosqich) hozircha yo‘q.

## 15. Mobil ilova — 1-bosqich (poydevor), 11.11.2026

Bajarildi: `app/` (Flutter 3.47, `uz.darmongo.app`, Android 8+, iOS 15+, faqat portret). Mavzu — brend tokenlari, Outfit + Onest (ilova ichida);
matnlar saytdan (`tool/gen_l10n.py`, 914 kalit, uz/ru) va ilovaga xos (`tool/app_strings.json`); ikonkalar saytdan (`tool/gen_icons.py`);
API mijozi (dio, `Authorization: Bearer`, 401 → token o‘chiriladi, GET aloqa uzilsa 2 marta qayta), token — secure storage;
qobiq: 5 ta tab (har biri o‘z stekida), I02, I03; I01 (til, `/settings/public`, `/me`, standart DG-01), I06, «Aloqa uzildi» xabari, I07 (o‘chiq);
M2 + I08 (D-60), I04b (I04 — kirishdan keyin), til almashtirish (`PATCH /me {lang}`), I05 + S37, S38 (forma — `POST /feedback`).
Katalog, savat, sevimlilar, qidiruv, bildirishnomalar va kabinet bo‘limlari — vaqtinchalik «keyingi bosqichda» ekrani.

Testlar: 78 (birlik, oqimlar, overflow — 320/360/390/430 × shrift 1,0/1,3 × uz/ru, golden — 11 ta ekran 390×844).

| ID | Ekran | Aniqlik (dizayn / topshiriqdan farq) | Sabab |
|---|---|---|---|
| A-01 | S37 | «PDF yuklab olish» tugmasi yo‘q | APP_TZ §7: sahifani ulashish yo‘q; saytdagi PDF — brauzer chop etish funksiyasi |
| A-02 | — | Modellar qo‘lda yozilgan (`fromJson`), `freezed`/`json_serializable` ishlatilmadi | Kod generatsiyasisiz sodda; modellar ko‘paysa (2–3-bosqich) qayta ko‘riladi |
| A-03 | Tablar | Tab yozuvi tizim shriftiga qarab ko‘pi bilan 1,15 marta kattalashadi (boshqa matnlar — 1,3) | 320 px kenglikda 5 ta tab yozuvi sig‘ishi uchun |
| A-04 | M2 / I08 | «Joylashuvimni aniqlash» va qidiruv ro‘yxat bilan birga aylanadi | 320×568 ekranda varaq sig‘maydi (overflow testi topdi) |
| A-05 | S38 | Telegram, e-pochta, bosh ofis kartalari yo‘q — faqat aloqa markazi (saytdagidek) | Ma’lumot API’da yo‘q (dizaynda «[bot nomi]» kabi joy egallovchilar) |
| A-06 | Ikonka, ochilish | Ilova ikonkasi — favicon kompozitsiyasi (siyoh fon, asosiy rangdagi belgi; Android — adaptiv + monoxrom). Native ochilish ekrani: iOS va Android 8–11 — oq fonda logotip I01 dagi joyida (Flutter I01 ga sakrashsiz o‘tadi); Android 12+ — oq fonda ilova ikonkasi | Dizaynda ilova ikonkasi yo‘q — brendning tayyor kichik belgisi (favicon) olindi; Android 12+ tizimi ochilish ekranida faqat doiradagi ikonkani ko‘rsatadi |

Qurilmada tekshiruv (11.11): Android 16 emulyatori (Pixel, API 36) va iOS 27 simulyatori (iPhone 17) — ilova ochiladi, lokal API’ga ulanadi,
filial (M2) va til (uz → ru) almashadi. Topilgan va tuzatilgan xatolar: varaqlar (M2, til, murojaat mavzusi) tab paneli ostida ochilardi —
endi butun ekran ustida (dizayndagidek, `useRootNavigator`); profil menyusida qiymat («24/7», «O‘zbekcha») o‘ng chetga yopishmasdi
(test qo‘shildi); I01 logotipi dizayndan 4–5 px siljigan edi; «24/7» i18n kalitiga o‘tkazildi. Android yig‘ishi uchun `compileSdk 37`
va desugaring (`flutter_local_notifications`). Testlar: 80.


## 16. Mobil ilova — 2-bosqich (katalog), 12.11.2026

Bajarildi (`app/lib/features/catalog`, `cart`, `home`):
- **S01** — bosh sahifa: tezkor chiplar, banner slayderi, afzalliklar, «Maxsus toifalar» tablari, aksiya bannerlari, brendlar, SEO matni.
- **Katalog sahifalari:**
  - S02 — akkordeon;
  - S03 — toifa: teg chiplari, qotib turuvchi «Filtrlar / saralash» paneli, «Yana 24 ta ko‘rsatish»;
  - to‘plamlar (xitlar, yangilar, bo‘lib sotish) va S32 (chegirmalar);
  - S06–S12 — brendlar, ishlab chiqaruvchilar, dori shakllari, moddalar va ularning sahifalari.
- **S04** — qidiruv: tavsiyalar 250 ms dan keyin chiqadi, tablar, modda kartasi (W-12).
- **M6** — filtrlar: qoralama, oldindan hisob «Ko‘rsatish — N ta», disjunktiv facet (saytdagidek).
- **Savat** — `dg_cart`, saytdagi `cart.ts` formati; tab nishoni va M5 xabari.
- **Sevimlilar** — mehmon kirish sahifasiga o‘tadi, mijoz uchun `PUT/DELETE /me/favorites/{id}` (optimistik).

So‘rovlar saytdagi `apiProductQuery` va `parseFilters` bilan bir xil (birlik testlari bor). 401 bo‘lsa, katalog so‘rovi tokensiz qayta yuboriladi (sayt `getProducts`).
S05 ilovada yo‘q (APP_TZ), D-56 bo‘limlari yashirin.

**Testlar: 139.**
- 2-bosqich oqimlari — 22 ta.
- Overflow: 15 ta katalog yo‘li, M6, saralash varag‘i va S38 mavzu varag‘i × 320/360/390/430 × shrift 1,0/1,3 × uz/ru.
- Golden: S02, S03, M6, S04, S06 (390×844).

| ID | Ekran | Aniqlik (dizayn / topshiriqdan farq) | Sabab |
|---|---|---|---|
| A-07 | Katalog sahifalari | Non bo‘laklari yo‘q — I03 orqaga tugmasi; sarlavha app bar’da va sahifada (S37 kabi) | I03 — ichki sahifa shabloni; ilovada orqaga qaytish app bar orqali |
| A-08 | S02 | App bar’da qidiruv ikonkasi; sahifa pastida 4 ta ma’lumotnoma qatori (Brendlar, Ishlab chiqaruvchilar, Dori shakllari, Moddalar) | Ilovada saytdagi sarlavha menyusi va footer yo‘q — ma’lumotnomalarga kirish yo‘li shu |
| A-09 | Chiplar | Ko‘rinishi 34 px (dizayndagidek), bosiladigan joyi 44 px | Mobil qurilmada bosish maydoni kamida 44 px |
| A-10 | S03, M6 | Saralash — pastki varaq (radio ro‘yxat); M6 — butun ekranli oyna, tab paneli ustida | Saytdagi ochiluvchi ro‘yxat o‘rniga mobil naqsh |
| A-11 | S04 | Tepada qidiruv maydoni, yozish paytida tavsiyalar paneli; Enter bosilsa — natijalar. Ma’lumotnomalardagi qidiruv ham Enter bilan qo‘llanadi (saytdagidek) | Ilovada saytdagi sarlavha qidiruvi yo‘q |
| A-12 | S01 | «Barchasi ›» havolasi sarlavhada, «Barchasini ko‘rish» tugmasi ro‘yxat ostida — ikkalasi ham bor | I02 va S01 dizayni |
| A-13 | S01 | «Dorilar alifbo bo‘yicha» sarlavhasi yo‘q, uning ostidagi tugmalar qoldi: «Dori shakli bo‘yicha qidirish» → S10, «Katalogga o‘tish» → S02. SEO matni bor | S05 APP_TZ doirasidan tashqarida |
| A-14 | Mahsulot kartalari | Sevimlilar holati sessiya bo‘yicha umumiy: mahsulotning barcha kartalarida birdaniga o‘zgaradi | Ilovada tablar o‘z stekini saqlaydi — bitta mahsulotning bir nechta kartasi bir vaqtda ochiq turadi |
| A-15 | S13 | Karta `/product/:id` ga olib boradi — hozircha «keyingi bosqichda» ekrani | S13 — 3-bosqichda |
| A-16 | S06 | Harf tanlanganda sahifa tepaga qaytadi | «Mashhur brendlar» bloki yashirinadi, aks holda ro‘yxatning o‘rtasi ko‘rinib qoladi; saytda havola sahifani tepadan ochadi |

**Topilgan va tuzatilgan xatolar:**
- 320×568 ekranda saralash varag‘i va S38 mavzu varag‘i sig‘masdi: standart varaq balandligi ekranning 9/16 qismi bilan cheklangan. Endi varaq kontent balandligida, kerak bo‘lsa aylanadi.
- Mashhur brend va dori shakli plitkalari shrift 1,3 da 1–3 px ga toshardi. Endi qatordagi plitkalar teng balandlikda (saytdagi `h-full` kabi).
- S04 qidiruv maydonida mavzudagi oq fon va chegara ko‘rinardi.
- Test yordamchisi (`pumpApp`) bitta test ichida qayta chaqirilganda sahifa almashmasdi. Shu sabab 1-bosqich overflow testi aslida faqat bosh sahifani tekshirgan. Tuzatildi — endi barcha yo‘llar tekshiriladi va o‘tadi.

Kuzatuv (backend seed, o‘zgartirilmadi): «Diklofenak gel 1% 40 g» uchun chegirma −1% (15 100 → 15 000 so‘m).

## 17. Mobil ilova — 3-bosqich (xarid yo‘li), 12.11.2026

Bajarildi (`app/lib/features/product`, `cart`, `checkout`, `order`, `auth`):
- **S13** — mahsulot sahifasi: galereya, belgilar, faktlar, qadoq/blister rejimi, xarid bloki (filialdagi qoldiq, olib ketish va yetkazish), akkordeonlar, analoglar, pastki panel.
- **S14** — filiallarda mavjudlik: ro‘yxat yoki xarita (≥ 600 px — yonma-yon), 24/7, qidiruv, «Shu filialdan olish».
- **M4** — 1 bosishda sotib olish (D-55), **M5** — «Savatga qo‘shildi».
- **S15** — savat: narx faqat `POST /checkout/quote` dan; olish usuli, yig‘uvchi filial, S40b kartalari (Rx va sovuq zanjir yetkazishda, hududdan tashqari, yetishmovchilik → analog, aloqa yo‘q), «Siz uchun».
- **S16/S17** — filiallar (hammasi borlari avval), saqlangan manzillar, xaritada nuqta, «Joylashuvim», qo‘shimcha maydonlar, boshqa qabul qiluvchi.
- **S18** — to‘lov (D-54, D-57), tekshirish, `POST /orders` + `Idempotency-Key` (qayta urinishda o‘sha kalit).
- **S19**, **S20** (har 10 soniyada va ilova qayta ochilganda yangilanadi, yakuniy holatda to‘xtaydi), **M7** (kech qolinsa — ma’lumot kartasi).
- **S21–S21c** — telefon, SMS kod (avtomatik tekshirish, 60 soniyada qayta yuborish), «Tanishib olaylik».
- S21 va M7 rejada 4-bosqichda edi — xarid yo‘li (integratsiya 1) ularsiz yopilmaydi, shu bosqichga olindi.

**Testlar: 278 + integratsiya 3.**
- 3-bosqich oqimlari va birlik testlari — 23 ta.
- Overflow: S13–S21, M4, M5, M7, S40b kartalari va xato holatlari; har sahifa boshidan oxirigacha aylantiriladi × 320/360/390/430 × shrift 1,0/1,3 × uz/ru + planshet 768 (108 ta).
- Golden: S13, M4, S15, S16, S18, S19, S20, M7, S21 (390×844).
- Integratsiya — Android emulyator va lokal backend: 1) mehmon → savat → kirish → olib ketish → olish kodi → S20; 2) yetkazish → xaritada nuqta → Payme (demo) → kuzatish; 3) Rx → yetkazish taqiqlangan → olib ketish, e-retsept → olish kodi.

| ID | Ekran | Aniqlik (dizayn / topshiriqdan farq) | Sabab |
|---|---|---|---|
| A-17 | S13, S14, S19, S20 | Mahsulot va buyurtma sahifalari ochilgan tab ichida qoladi (`/cart/product/1`, `/profile/order/5`) | Tab o‘z stekini saqlaydi (A-07 kabi) |
| A-18 | S15 | Savat — tab ildizi: tablar ko‘rinadi, pastki panel («Jami», «Rasmiylashtirish») tab paneli ustida | APP_TZ §4 da xarid ekranlari tablarsiz; tab ildizida tablarni yashirsak, foydalanuvchi savatdan chiqa olmaydi |
| A-19 | S13, S16–S19 | Tablar yashirin; S14 va S20 da tablar bor | I03 va APP_TZ §4 |
| A-20 | S21 | Kirish — tablarsiz alohida ekran; kirilsa chaqirgan joyga qaytadi (savat → S16, M4 → oyna qayta ochiladi, S20 → buyurtma qayta so‘raladi). Oferta havolasi — `/doc/offer` | Saytda `?next=` |
| A-21 | S16–S18 | Qoralama xotirada (saytda sessionStorage), kirish va savat tekshiruvi — `CheckoutGuard` (saytda middleware) | Ilova yopilsa qoralama tozalanadi |
| A-22 | S14 | «Shu filialdan olish» — filial tanlanadi va S13 ga qaytiladi | Stekda S13 takrorlanmasin |
| A-23 | S19 | «Ilovani yuklab oling» bloki yo‘q; M9 — 4-bosqichda | Ilovaning o‘zi |
| A-24 | S14 | Qoldiq so‘rovi xato bersa — «Qayta urinish» (sayt jim o‘tkazib yuboradi) | Mobil tarmoq uzilishi tez-tez |
| A-25 | S40b | 2 tugma yonma-yon; yozuv yarmiga sig‘masa — ustma-ust, to‘liq kenglikda | Tor ekran va katta shrift |
| A-26 | S20 | Rus tilida mahsulot nomlari `GET /products?ids=` dan | Buyurtma qatorida `name_ru` yo‘q |
| A-27 | S21b | SMS kod — 4 katak ko‘rinishidagi bitta maydon (SMS’dan avtomatik to‘ldirish, iOS `oneTimeCode`) | Mobil klaviatura |
| A-28 | M4 | Mehmon bossa — S21, kirgach oyna o‘zi ochiladi | Saytda kirish sahifasidan qaytish |
| A-29 | S15 | Telefonda analog qatori ikki qavatli (nom; narx va «Almashtirish»). Narx miqdor yoniga sig‘masa — uning ostida, o‘ngda; qaror savatdagi eng uzun narx bo‘yicha (barcha qatorlar bir xil). Miqdor va narx orasi 8 px — 390 px da 5 xonali narx yonida sig‘adi | Miqdor tanlagichi 112 px (tugmalar 44 px), dizaynda 100 px; aks holda narx so‘z o‘rtasidan bo‘linardi |
| A-30 | S13 | «Savatga» miqdor yoniga sig‘masa — uning ostida, to‘liq kenglikda | 320 px, shrift 1,3 |
| A-31 | S13, S15 | M5 xabari sahifa pastki paneli ustida (sahifaning o‘z `ScaffoldMessenger`i) | Dizayn: «mobilda pastki menyu ustida»; avval panelni 4 soniya yopardi |
| A-32 | S13, S15, M4 | Narx va jami summa doim bir qatorda: sig‘masa — biroz kichrayadi, «…» bilan qisqarmaydi | 320 px, shrift 1,3 |
| A-33 | S17 | Xarita sahifa ichida barmoq harakatini oladi | Saytdagi Leaflet bilan bir xil |

**Topilgan va tuzatilgan xatolar:**
- Rus tilida ko‘plik shakllarida `#` son bilan almashmasdi («# товара», «Ещё # филиалов»): Flutter gen_l10n ICU `#` ni qo‘llamaydi. `tool/gen_l10n.py` endi `#` ni `{count}` ga o‘giradi. 1–2-bosqich ekranlariga ham tegishli edi (katalog, bosh sahifa). Test qo‘shildi.
- `DGButton` `bottomNavigationBar` ichida butun balandlikka cho‘zilib, S13 tanasini yopardi.
- S15: yetishmovchilik kartasi 320–360 px da 12–57 px toshardi; savat qatorida narx so‘z o‘rtasidan bo‘linardi («8 000 so‘» / «m»), 390 px da ham.
- S13: «В корзину» 320 px da so‘z o‘rtasidan bo‘linardi. Pastki panel summasi «27 000 …» bo‘lib qisqarardi.
- M5 xabari S13 va S15 pastki panelini yopardi — integratsiya testida «Rasmiylashtirish» bosilmadi.
- Test soxta API’si `GET /products?ids=` ga doim bir xil ro‘yxat qaytarardi — sovuq zanjir holati sinalmasdi. Endi so‘ralgan id’lar bo‘yicha.

Kuzatuv (backend ma’lumoti, o‘zgartirilmadi): yo‘riqnoma (`instruction`) API’da bitta tilda — rus tilida ham o‘zbekcha ko‘rinadi (saytda ham shunday).


## 18. Veb-sayt — tuzatishlar, 12.11.2026

Foydalanuvchi: «saytda headerda search input bor, ushanga yozaman deganda borderi active holatda to‘rtburchak bo‘lib paydo bo‘lyapti»; «saytni tekshirib tuzat» (savat qatori 360 px da).

**Topilgan va tuzatilgan xatolar:**
- Qidiruv maydoniga yozganda yumaloq forma ichida to‘rtburchak ramka chiqardi. Sabab: `globals.css` dagi umumiy `:focus-visible` qoidasi qatlamsiz edi. Tailwind v4 utilitalari `@layer utilities` ichida, shuning uchun qatlamsiz qoidani bosib keta olmaydi — `outline-none` ishlamasdi. Qoida `@layer base` ga ko‘chirildi. Xuddi shu xato boshqa joylarda ham bor edi: S39 qidiruvi, M2 filial qidiruvi, S14 qidiruvi, S16 manzil qidiruvi, S21 telefon maydoni, S38 forma maydonlari, S03 filtri. Oynalar va `main` ham dasturiy fokusda butun blok atrofida ramka olardi.
- Sarlavha va S39 qidiruvida fokus endi formaning o‘zida: 1,5 px `primary-d` chegara, tabletka shaklida. Tozalash «×» tugmasining fokus halqasi — doira.
- Qatlam o‘zgargach fokus halqasini yo‘qotadigan joylar tuzatildi:
  - admin select’lari (sarlavhadagi filial tanlovi, A07 filial tanlovi, A03 toifa filtri) — `outline-none` olib tashlandi: select’ning o‘zi `rounded-full`, halqa tabletka shaklida chiziladi;
  - S28 «Tuman» chipi — halqa chipning o‘zida;
  - `Field` — fokus ramka rangi bilan, boshqa maydonlar kabi; ishlamaydigan `focus-visible:outline-*` olib tashlandi.
- Qidiruv maydonlaridagi brauzer «×» tugmasi ko‘k standart belgi edi — endi sarlavhadagi kabi `ink3` ikonka.
- S15: telefonda savat qatorining narxi 360–389 px da (o‘zbekcha «so‘m» bilan) qator chegarasidan 7–31 px chiqib ketardi. 360 px da 6 xonali summa bilan gorizontal aylantirish paydo bo‘lardi. `responsive.spec` namunaviy savatida summa 5 xonali, shuning uchun sezilmagan. Endi narx miqdor yoniga sig‘masa — uning ostida, o‘ngda (ilovadagi A-29 kabi). Miqdor bilan narx orasidagi eng kichik oraliq 8 px — 390 px da 6 xonali narx ham yonida sig‘adi.
- Qo‘shimcha tekshiruv: xarid yo‘li va kabinetning 12 ta sahifasi 360/375/390 px da, uz/ru, 6 xonali summalar bilan ochildi — boshqa toshib chiqish yo‘q.
- S20 va S24 da olib ketish buyurtmasining shkalasi dizayndan farq qilardi (ilovaning 4-bosqich golden solishtiruvida topildi): «Tayyor», «Berildi», taxminiy vaqt oxirgi qadam yonida edi. Dizayn S24: «Olishga tayyor» (taxminiy vaqt shu qadamda — u tayyor bo‘lish vaqti), «Topshirildi». `OrderParts.tsx` (`Timeline`) tuzatildi; yetkazish shkalasi o‘zgarmadi. Ilovada ham xuddi shunday.

| ID | Ekran | Dizayn aniqligi | Sabab |
|---|---|---|---|
| W-42 | S15 (< 600 px) | Narx miqdor yoniga sig‘masa — miqdor ostida, o‘ngda | Dizayn 390 px va 5 xonali narx uchun; 360 px va 6 xonali summa sig‘maydi |
| W-43 | Header, S39 | Qidiruv fokusida forma chegarasi 1,5 px `primary-d`; dizaynda fokus holati yo‘q | Fokus ko‘rinishi kerak (WEB_TZ §11) |

Testlar: `shell.spec.ts` — «qidiruv: fokusda ichki to‘rtburchak ramka yo‘q»; `checkout.spec.ts` — «S15: 360–390 px da 6 xonali narx qatordan chiqmaydi».


## 19. Mobil ilova — 4-bosqich (kirish va kabinet), 12–13.11.2026

Bajarildi (`app/lib/features/account`, `branch`, `notify`, `profile`):
- **I04** — kabinet menyusi: sonlar (faol buyurtmalar, retseptlar, o‘qilmagan bildirishnomalar) `GET /me` dan.
- **S22** — shaxsiy ma’lumotlar (`PATCH /me`: ism, til), **S22b** — manzillar (asosiy, hududdan tashqarida, o‘chirish tasdiq bilan), **S22c** — yangi manzil / tahrirlash (xaritada nuqta, «Joylashuvim», hudud tekshiruvi `GET /geo/check`, 10 ta chegara).
- **S23** — buyurtmalar (Faol / Yakunlangan / Bekor qilingan, sonlar, sahifalash), **S24** — tafsilot (holat, shkala, olish kodi, to‘lov, «Kuzatish», «Qayta buyurtma», bekor qilish → M7).
- **S25** — sevimlilar (tab), «Hammasini savatga»; **S26** — retseptlar (DMED), «Dorini savatga qo‘shish» (e-retsept raqami qoralamaga yoziladi); **S27** — elektron cheklar.
- **S27b** — bildirishnomalar (Bugun / Kecha / sana, o‘qilgan deb belgilash), **S27c** — sozlamalar (til, SMS/push/aksiyalar, chiqish).
- **S28** — dorixonalar (qidiruv, «Eng yaqini», «Tuman», ro‘yxat / xarita), **S29** — dorixona sahifasi («Shu filialni tanlash», «Yo‘nalish olish», yaqin filiallar).
- **M9** va ilova ichidagi bildirishnomalar (D-63, 11.11): `flutter_local_notifications`, Firebase va `POST /devices` yo‘q.
- 5-bosqich (push) D-63 bo‘yicha bajarilmaydi.

**Testlar: 444 + integratsiya 6.**
- 4-bosqich oqimlari va birlik testlari — 25 ta (`stage4_test.dart`): sonlar, `PATCH /me` tanasi va til, tablar, qayta buyurtma, M7 dan keyin ro‘yxat va menyu, manzil tekshiruvi / saqlash / chegara, sevimlilar, retseptdan savatga, cheklar, bildirishnomalar (kunlar, o‘qish, hammasini o‘qish), kuzatuvchi (boshlang‘ich holat, yangi xabar → lokal bildirishnoma, «push» o‘chiq, bosilganda S24), S27c (darhol saqlash, xatoda qaytarish, chiqish), M9 (bir marta, ruxsat bor bo‘lsa — yo‘q), S28 (qidiruv, tuman, eng yaqini, xarita), S29 (tanlash).
- Overflow (`layout4_test.dart`): I04, S22–S29, M7, M9, bo‘sh holatlar va xatolar; har sahifa boshidan oxirigacha × 320/360/390/430 × shrift 1,0/1,3 × uz/ru + planshet 768 (126 ta).
- Golden: I04, S22 (uz/ru), S22b, S22c, S23, S24, S25, S26, S27, S27b, S27c, S28, S29, M9 — dizayn bilan yonma-yon (`tool/golden_report.mjs`).
- Integratsiya (Android emulyator, lokal backend): 4) kirish → buyurtma (`auto_demo: false`) → S23 → S24 → M7 → «Bekor qilingan» tabi; 5) S27c da rus tili → ilova va `GET /me` → qaytib o‘zbek; 6) S28 → S29 «Shu filialni tanlash» → S13 dagi mavjudlik matni shu filial bo‘yicha (ikki filial).
- Integratsiya yordamchilari `integration_test/support.dart` ga ko‘chirildi; testlar M9 ni so‘ramaydi (tizim oynasi — widget testlarida).

| ID | Ekran | Aniqlik (dizayn / topshiriqdan farq) | Sabab |
|---|---|---|---|
| A-34 | S27b | Bildirishnomalar — tablarsiz alohida stek (`/notifications`), qo‘ng‘iroqchadan ochiladi; ichidan buyurtma (S24) va mahsulot shu stekda | Qo‘ng‘iroqcha har tab sarlavhasida — qaysi tabdan ochilsa ham bir xil joy |
| A-35 | S27b, D-63 | Kirgan mijoz uchun ilova ochiq turganda `GET /notifications` har 30 soniyada va ilova qayta ochilganda. Birinchi javob — boshlang‘ich holat (eski xabarlar qayta chiqmaydi). Yangi o‘qilmagan xabar: qo‘ng‘iroqcha va I04 sonlari, ochiq buyurtma sahifalari yangilanadi, lokal bildirishnoma chiqadi (S27c «push» yoqiq bo‘lsa; bir vaqtda ko‘pi bilan 3 ta). Bosilsa — o‘qilgan deb belgilanadi va buyurtma ochiladi: yetkazish yo‘lda — S20, aks holda S24 | D-63 (11.11): push yo‘q; APP_TZ §7.1 |
| A-36 | M9 | Birinchi buyurtmadan keyin S19 da bir marta; tizim ruxsati allaqachon bo‘lsa — ko‘rsatilmaydi. «Keyinroq» — S27c da «push» yoqilganda tizim ruxsati so‘raladi. `POST /devices` chaqirilmaydi | D-63: qurilma tokeni yo‘q |
| A-37 | S22 | Shaxsiy ma’lumotlar — alohida ekran (I04 dagi qalamcha). Saqlangach sahifada qoladi, «Saqlandi» yoziladi; til o‘zgarsa ilova shu tilga o‘tadi | Saytda S22 — menyu + forma; ilovada menyu — I04 |
| A-38 | S25 | Tab ildizi; mehmonga — kirish taklifi kartasi. Yurakcha olinsa mahsulot darhol ro‘yxatdan chiqadi; tabga qaytilganda ro‘yxat yangilanadi | Boshqa ekranlarda qo‘shilgan sevimlilar ham ko‘rinsin |
| A-39 | S28 | «Tuman» chipi — pastdan oyna (ro‘yxat); qator bosilsa S29 | Telefonda; saytda select |
| A-40 | S27b | Xabar matni 2 qatorgacha (dizaynda 1 qator, «…») | Kuryer va olish kodi matni qisqarmasin |
| A-41 | I04 | Sonlar I04 ga qaytilganda va ilova qayta ochilganda `GET /me` bilan yangilanadi | Kabinetdagi o‘zgarish darhol ko‘rinsin |
| A-42 | S24 | «Yordam» — S38 (kontaktlar) | Saytdagidek |
| A-43 | S23 | Karta tugmalari yonma-yon; yozuv yarmiga sig‘masa — ustma-ust, to‘liq kenglikda | A-25 kabi |
| A-44 | Android | Holat qatoridagi bildirishnoma belgisi — brend belgisining oq silueti (`ic_stat_notify`) | Android bu yerda faqat bir rangli siluet ko‘rsatadi; logotip fayllari o‘zgarmadi |
| A-45 | S22b | Manzil to‘liq ko‘rinadi (dizaynda 1 qator, «…») | Saytdagidek; kuryer manzili to‘liq tekshirilsin |

**Topilgan va tuzatilgan xatolar:**
- Ilova ochilganda `GET /notifications` ikki marta so‘ralardi (ro‘yxat va kuzatuvchi). Endi birinchi yuklanish tugashi kutiladi.
- «Rx» belgisi (I04, S16, S18, S26) SVG matnida shrift `inherit` edi — qurilmada tizim shrifti bilan, testda to‘rtburchak bo‘lib chiqardi. Endi Outfit.
- `AlertLine` kaliti `ValueKey<String?>` turida edi — testlar xato blokini (S22c, M4) topa olmasdi.
- Golden solishtiruvida dizaynga moslandi: S22c «Joylashuvim» va izoh — xarita ichida, pastki chapda; S25 — son sarlavha ostida, «Hammasini savatga» 240 px; S27c «Tizimdan chiqish» — 240 px, chapda; S20/S24 olib ketish shkalasi — «Olishga tayyor» (taxminiy vaqt), «Topshirildi» (saytda ham, §18).

Kuzatuv: emulyatorda OSM plitkalari ba’zan «Connection reset by peer» bilan yuklanmaydi (tarmoq) — xarita foni bo‘sh qoladi, pinlar ishlaydi.

## 20. Mobil ilova — 6-bosqich (yakun), 13.11.2026

5-bosqich (push, Firebase) D-63 bo‘yicha bajarilmadi — bildirishnomalar faqat ilova ichida (§19, A-35).

Bajarildi:
- Release APK: `flutter build apk --release --dart-define=API_BASE_URL=https://darmongo.uz` (demo uchun debug imzosi, APP_TZ §10) — `app-release.apk`, 63,2 MB (arm64, armv7, x86_64).
- Belgi va ochilish ekrani tekshirildi (1-bosqichda yaratilgan: adaptiv belgi, monoxrom, iOS belgilari, native splash).
- iOS: `AppDelegate` ga `UNUserNotificationCenter` delegati qo‘shildi — `flutter_local_notifications` talabi; usiz iPhone’da ilova ochiq turganda
  bildirishnoma ko‘rinmaydi va bosilganda ilovaga qaytmaydi.
- Demo ssenariysi, o‘rnatish (Android APK, iPhone — Xcode va bepul Apple ID) va hisoblar — `docs/APP_DEMO.md`.

Ochiq:
- iPhone’ga o‘rnatish foydalanuvchi Mac’i, Apple ID va iPhone’i bilan (`docs/APP_DEMO.md` §1).
- Avto-demo tezligi (`demo_ready_seconds`) admin A11 shaklida yo‘q — bekor qilishni namoyish qilish uchun vaqt ≈3 soniya.
- Serverda (darmongo.uz) `/api/v1/*` hali 404 (13.11 tekshiruvi): oldida nginx turibdi, BE-38 bloki qo‘shilmagan. APK serverga ulanishi uchun
  `deploy/README.md` dagi nginx `location` blokini qo‘shish kerak. Sayt tuzatishlari (§18) ham hali serverga joylanmagan — foydalanuvchi avval localhost’da tekshiradi.
- 1–3 integratsiya testlari yordamchilar `support.dart` ga ko‘chirilgandan keyin emulyatorda qayta ishlatilmadi (emulyator juda sekin, batareya).

## 21. Sayt va ilova — S16 filial xaritasi, 13.11.2026

Foydalanuvchi (localhost’da tekshiruv): «kartada xatolik bor, va faqat eng yaqin apteka tanlangan default, agar mijoz boshqasidan olaman desa boshqasini ham
tanlay olsin, faqat tada qotib turmasin — boshqa aptekani ustiga bosib tanlasin».

**Topilgan va tuzatilgan xato:**
- S16 (olib ketish) xaritasi butun sahifani — header, qadamlar va filiallar ro‘yxatini — qoplardi, ro‘yxatdagi bosishlarni ham to‘sardi.
  Sabab: `MapView` o‘rami `absolute inset-0`, ota blok esa `relative` emasdi (xarita 0 px tuzatishida — `1ba55b8` — shu blok tushib qolgan).
  Ota blokka `relative` qo‘shildi. Qolgan 10 ta xarita (S14, S17, S19, S20, S22c, S28, S29, S38, A05, A06) tekshirildi — ularda bor.
  Shu turdagi xato qaytmasligi uchun test: barcha xaritali sahifalarda xarita o‘z blokidan chiqmaydi (12 holat, `shell.spec.ts`).

**Xaritadan filial tanlash (foydalanuvchi talabi; sayt va ilova bir xil):**
- Standart — avvalgidek: tanlangan filial (header) hammasi bor bo‘lsa — u, aks holda hammasi bor eng yaqini (D-38).
- Xaritadagi belgini bosish shu filialni tanlaydi (ro‘yxat, «Tanlangan filial» bloki va narx yangilanadi). Hamma dori bo‘lmagan filial
  tanlanmaydi: belgisi och kulrang (ink3, ro‘yxatdagi kabi), yorlig‘ida sababi — «Ko‘kcha · 1 ta mahsulot yo‘q». Tanlangan filial
  ro‘yxatning yashirin qismida bo‘lsa, ro‘yxat ochiladi.
- Xaritadan tanlanganda xarita joyida qoladi (masshtab saqlanadi); ro‘yxatdan tanlanganda — shu filialga markazlashadi.
- Dizayn aniqligi: xarita tanlangan filial va unga eng yaqin 4 ta tanlasa bo‘ladigan filial ko‘rinadigan qilib ochiladi (avval faqat
  bitta filial ko‘rinardi, zoom 14). Dori kam filialda bo‘lsa, ular uzoqroq — xarita kengroq ochiladi. Tanlangan belgi ustida nomi doim ko‘rinadi — dizayndagi oq «tabletka» yorliq (12/700, 1 px chegara). Yorliq uslubi barcha sayt
  xaritalarida bir xil (avval Leaflet’ning Helvetica shrifti va strelkasi edi).
- Ikkinchi xato (tekshiruvda topildi): yuklanishda xarita ba’zan butun shaharda qolib ketardi. Sabab — Leaflet masshtab animatsiyasi
  paytida kelgan keyingi `setView`/`fitBounds` ni tashlab yuboradi: avval «hamma belgi», darhol keyin «tanlangan filial» kelardi.
  `fitBounds` endi animatsiyasiz (`animate: false`) — oxirgi buyruq doim bajariladi (barcha sayt xaritalarida); bosilgan nuqtaga
  `setView` avvalgidek silliq.
- Ilova: xarita S16 da faqat planshetda (≥ 600 px), sayt bilan bir xil — `AppMap` ga `onPinTap`, `labelActive`, `focusNear`, belgi `muted`.

Testlar: Playwright — S16 belgini bosib tanlash (yangi) va xarita o‘z blokida (12 holat) — 3 marta takror, barqaror; checkout + shell +
account 33/33; xaritali sahifalar moslashuvchanligi 144/144; Flutter — S16 planshet testi (yangi), `flutter analyze` toza.

## 22. Admin — «Avto-demo» sozlamalari (A11), 13.11.2026

Foydalanuvchi: «ha, ikkalasini qo‘sh» — §20 dagi ochiq masala (bekor qilishni namoyish qilish uchun vaqt ≈3 soniya) yopildi.

- A11 ga yangi «Avto-demo» kartasi (Qoidalar’dan keyin): «Buyurtma tayyor bo‘lish vaqti, soniya» (`demo_ready_seconds`, standart 10) va
  «Kuryer yo‘li, soniya» (`demo_travel_seconds`, standart 60). Backend kalitlarni allaqachon qabul qiladi (`defaultSettings`) —
  backend o‘zgarmadi; simulyator (`sim.go`) har qadamda sozlamani o‘qiydi, shuning uchun saqlangach darhol, jarayondagi buyurtmalarga ham ishlaydi.
- Mantiq (backend’dagidek): «Yig‘ilmoqda» — tayyor bo‘lish vaqtining 1/3 qismida, «Tayyor» — to‘liq vaqtda; yetkazishda «Yo‘lda» dan
  «Yetkazildi» gacha — kuryer yo‘li. Bekor qilish faqat «Qabul qilindi» holatida — demak, oyna ≈ vaqtning 1/3 qismi.
- Tekshiruv: 5–3600 oralig‘idagi butun son («5 dan 3600 gacha butun son kiriting»); backend chegarani tekshirmaydi — forma tekshiradi.
- «Tayyor bo‘lish vaqti» izohi kiritilgan qiymatdan hisoblanadi: 120 → «Yig‘ilmoqda» ≈40 soniyada — shu vaqtgacha bekor qilish mumkin.
- Dizayn aniqligi: A11 dizaynida bunday guruh yo‘q — kartalar uslubi (sarlavha, izoh, maydonlar) mavjud guruhlardagidek; uz/ru matnlari.
- `docs/APP_DEMO.md`: namoyishdan oldin 120 ga qo‘yish, keyin 10 ga qaytarish.

Testlar: Playwright `admin.spec.ts` — yangi A11 «Avto-demo» testi (izoh, chegara xatosi, saqlash → API, qayta yuklash; oxirida asl qiymat
qaytariladi), admin 10/10; A11 moslashuvchanligi 12/12; a11y 126/126.

## 23. Mobil ilova — telefonda lokal sinov (LAN APK), 13.11.2026

Foydalanuvchi: «android qurilmamda apk olib install qb test qlb korsam boladimi keyn IOSda test qlamiz».

- Muammo: Android release yig‘masi shifrlanmagan HTTP’ni bloklaydi (Android 9+; ruxsat faqat `src/debug` manifestida) — telefon Mac’dagi lokal
  backend’ga (`http://<Mac manzili>:8080`) ulana olmasdi. §20 dagi APK esa `https://darmongo.uz` ga ulanadi, server hali eski (§20 ochiq masala).
- Yechim: `android/app/build.gradle.kts` Flutter’ning `dart-defines` xossasidan `API_BASE_URL=http://…` ni aniqlaydi — shunda release uchun
  `src/lanHttp/AndroidManifest.xml` (`usesCleartextTraffic=true`) ishlatiladi. `https://` bilan yig‘ishda hech narsa o‘zgarmaydi.
- Tekshiruv: LAN yig‘masining birlashtirilgan manifestida `usesCleartextTraffic="true"`; `libapp.so` da `http://192.168.100.111:8080` bor,
  `darmongo.uz` yo‘q; `-Pdart-defines=<API_BASE_URL=https://darmongo.uz>` bilan manifestda ruxsat yo‘q.
- APK telefonga Mac’dagi vaqtinchalik fayl serveri orqali berildi (bitta Wi‑Fi). Qadamlar — `docs/APP_DEMO.md` §1 «Lokal sinov», `app/README.md`.
- iOS: `Info.plist` da `NSAllowsLocalNetworking` bor — iPhone sinovida tekshiriladi.

## 24. Sayt va ilova — S28 «Eng yaqini»: xaritada joylashuv va eng yaqin filial, 13.11.2026

Foydalanuvchi (telefonda, S28 xarita): «joylashuvni bossam meni joylashuvimni ko‘rsatmayapti».

- Sabab: «Eng yaqini» joylashuvni olib, ro‘yxatni masofa bo‘yicha saralardi, lekin xarita uni ishlatmasdi — na joylashuv belgisi, na eng yaqin filial
  (sayt va ilova bir xil). Dizayn S28 da «Eng yaqini» yoqilganda eng yaqin filial belgisi faol va nomi yozilgan — bu bajarilmagan edi.
- Tuzatildi (sayt `Branches.tsx`, ilova `pharmacies_screen.dart`): joylashuv aniqlansa — «siz shu yerdasiz» nuqtasi; ro‘yxatda «Eng yaqin» belgisi
  turgan filial xaritada faol, nomi doim ko‘rinadi (tuman yoki qidiruv tanlansa — ro‘yxatdagidek, ajratilmaydi); xarita nuqta va eng yaqin 3 ta
  filialni birga ko‘rsatadi (`focusNear`, S16 dagidek). Saytda kursor ostidagi qator filiali ustun.
- Dizayn aniqligi: dizaynda foydalanuvchi belgisi yo‘q. `point` turi (avval M2 da tomchi) xaritalardagi odatiy doiraga almashtirildi — to‘q firuza
  `#00838F`, oq hoshiya, och firuza halqa; filial tomchilaridan ajralib turadi. M2 (filial tanlash) ham shu belgini ishlatadi.
- Yangi matn: `branches.youAreHere` — «Siz shu yerdasiz» / «Вы здесь».
- O‘xshash joylar: joylashuv olinadigan boshqa ekranlar (M2, S16/S17 manzil, S22c) uni xaritada allaqachon ko‘rsatadi.
- Ilova `AppMap`: `focusNear` rejimida xarita kaliti ko‘rinadigan nuqtalardan — tuman o‘zgarsa xarita qayta moslashadi; barcha belgilarda
  `map-pin-<id>` kaliti (testlar uchun).

Testlar: Playwright — yangi «S28: «Eng yaqini» — xaritada joylashuv nuqtasi va eng yaqin filial nomi» (1440 va 390 px, 3 marta), S28/S29,
S28 moslashuvchanlik va a11y 40/40, xaritalar (shell) 15/15, checkout S15/S16/S21/M4 7/7; Flutter — yangi S28 xarita testi, 446/446;
lint, typecheck, analyze toza. Avto-demo 120 soniyada turgani uchun (foydalanuvchi sinovi) buyurtma holatini 30–45 soniya kutadigan 4 ta test
(E2E 2, E2E 3, S23/S24/M7, S27b) yiqildi — sozlama 10 ga qaytgach qayta ishga tushiriladi.

Ochiq:
- S20: dizayndagi kuryer yo‘li chizig‘i (`map_box(route=…)`, filialdan uygacha ko‘chalar bo‘ylab) sayt va ilovada chizilmagan; kuryer belgisi
  backend simulyatsiyasida filial→uy to‘g‘ri chiziq bo‘yicha siljiydi (`attachCourier`, `lerp`). Yo‘l bo‘ylab chizish — marshrut xizmati kerak,
  foydalanuvchi bilan kelishiladi.
- S14 (desktop) dizayn izohi «Pin bosilganda filial kartasi ochiladi» — hali bajarilmagan (dastlab xato «S28» deb yozilgan edi; bajarildi — §28).

## 25. Ilova — S27b «Hammasini o‘qilgan deb belgilash»: sarlavhada ✓✓ tugma va tasdiq oynasi, 13.11.2026

Foydalanuvchi (telefonda): «bildirishnomalar pageda … barchasini bittada ko‘rdim qiladigan tugmani tepaga kichikroq qilib qo‘yish kerak,
double checkmark … ushani bossa modal chiqadi hammasini o‘qidim qilasizmi deb, katta button kerak emas pastda».

- Ilova S27b: pastdagi katta «Hammasini o‘qilgan deb belgilash» tugmasi olib tashlandi. O‘rniga sarlavha qatorida (o‘ngda) ✓✓ belgili tugma
  (48×48, izoh va ekran o‘quvchi uchun — shu matn); faqat o‘qilmagan bildirishnoma bo‘lsa ko‘rinadi.
- Bosilganda pastdan tasdiq oynasi (uslub — manzilni o‘chirish oynasi): «Hammasini o‘qilgan deb belgilaysizmi?», «Barcha yangi bildirishnomalar
  o‘qilgan bo‘ladi.», «Ha, belgilash» / «Ortga». «Ha» → `POST /notifications/read-all`; muvaffaqiyatda oyna yopiladi va ✓✓ yo‘qoladi; xato bo‘lsa
  oynada «Belgilab bo‘lmadi. Qayta urinib ko‘ring.», qayta urinish mumkin. «Ortga» hech narsa yubormaydi.
- Dizayn aniqligi (foydalanuvchi talabi): dizaynda mobil S27b — pastda outline tugma, desktop — sarlavha o‘ngida matnli havola, tasdiq oynasi yo‘q.
  Sayt hozircha dizayndagidek (mobil — pastki tugma, planshet va desktop — havola).
- Yangi belgi `check-double` — sayt `Icon.tsx` va ilova `icon_paths.dart` (bitta manba, `app/tool/gen_icons.py`). `gen_icons.py` tuzatildi:
  endi joriy `icon_paths.dart` ni aynan qayta yaratadi (avval «rx» belgisi boshqa shrift bilan chiqardi).
- Yangi matnlar (ilova, uz/ru): `appReadAllTitle`, `appReadAllText`, `appReadAllYes`, `appReadAllFailed`.

Testlar: Flutter — S27b testi qayta yozildi (✓✓ sarlavhada, katta tugma yo‘q, «Ortga» so‘rov yubormaydi, «Ha» — bitta POST, ✓✓ yo‘qoladi),
yangi xato testi (birinchi POST tarmoq xatosi → xabar, qayta urinishda bitta POST yana), golden S27b yangilandi, yangi `S27b_readall`;
448/448, analyze toza. Sayt: typecheck va lint toza.

## 26. Sayt va ilova — S20 kuryer yo‘li ko‘chalar bo‘ylab, 13.11.2026

Foydalanuvchi A variantni tanladi (marshrut xizmati — OSRM). §24 dagi ochiq masala («S20: kuryer yo‘li chizig‘i») yopildi.

- Dizayn S20 (`map_box(route=…)`): filialdan uygacha ko‘chalar bo‘ylab firuza chiziq, kuryer shu chiziq ustida. Endi sayt va ilovada «Yo‘lda»
  holatida chiziladi. Marshrut — OSRM `route/v1/driving` (`overview=full`, GeoJSON); OSRM eng yaqin ko‘chadan boshlaydi, shuning uchun filial va
  uy nuqtalari chiziq chetlariga qo‘shiladi.
- Sayt: brauzer `GET /api/order-route/{id}` ga (Next serveri) murojaat qiladi. Server buyurtmani mijoz tokeni bilan oladi — faqat o‘z yetkazish
  buyurtmasi (tokensiz — 401; boshqa mijozniki, olib ketish, noto‘g‘ri id — 404), so‘ng OSRM’ga so‘raydi. Javob server xotirasida 24 soat
  keshlanadi (filial→manzil bo‘yicha), xato keshlanmaydi. Brauzer koordinata yubormaydi, OSRM mijoz IP manzilini ko‘rmaydi.
  Xizmat manzili — `ROUTING_URL` (runtime; standart — OSRM demo serveri).
- Ilova: OSRM’ga to‘g‘ridan-to‘g‘ri (`core/routing.dart`, `--dart-define=ROUTING_URL`), ekran ochiq turganda bir marta.
- Kuryer nuqtasi: backend simulyatsiyasi (`attachCourier`) filial→uy to‘g‘ri chiziq bo‘yicha `lat/lng` va `progress` (0..1) beradi.
  `simulated: true` bo‘lsa, xaritada kuryer yo‘l bo‘ylab `progress` ulushidagi nuqtada (`pointAlong`, masofa bo‘yicha); haqiqiy kuryer (GPS)
  ulanganda — backend nuqtasi. Backend o‘zgarmadi.
- Yo‘l faqat «Yo‘lda» holatida va bir marta so‘raladi (10 soniyalik yangilanishda qayta so‘ralmaydi). Xizmat javob bermasa (internet yo‘q, xato,
  8 soniya) — chiziqsiz, kuryer backend nuqtasida (avvalgidek).
- Dizayn aniqligi:
  - chiziq — firuza `#4DD0E1` 5 px va to‘q firuza `#00838F` hoshiya (jami 8 px): dizayndagi 4 px firuza chiziq haqiqiy OSM fonida (oq ko‘chalar)
    deyarli ko‘rinmasdi;
  - «Filial» va «Uy» yorliqlari saytda ham doim ko‘rinadi (dizayn S20; ilovada shunday edi) — avval saytda faqat kursor ostida chiqardi;
  - xarita mualliflik qatorida «OSRM» (demo server foydalanish shartlari).
- O‘xshash joy tuzatildi: sayt xaritasi kuryer har 10 soniyada siljiganda xaritani qayta moslardi (foydalanuvchi kattalashtirgan bo‘lsa ham
  joyiga qaytarardi) — endi kuryer belgisi moslashga kirmaydi (ilovada shunday edi), yo‘l chizig‘i esa kiradi.
- Ishga tushirish: OSRM demo serveri faqat sinov uchun (soniyasiga 1 so‘rov, koordinatalar uchinchi tomonga boradi). `deploy/README.md` —
  o‘zimizning OSRM (O‘zbekiston xaritasi, Geofabrik) va `ROUTING_URL`; `docker-compose.prod.yml` uni saytga uzatadi, `.env.prod.example` da
  bo‘sh qator; `web/.env.example`, `app/README.md`, `docs/APP_DEMO.md` yangilandi.

Testlar: Playwright — yangi `order-route.spec.ts` 5/5: `routeFromOsrm`/`pointAlong`; `/api/order-route` ruxsatlari (401; 404 — boshqa mijoz,
olib ketish, noto‘g‘ri id; o‘z buyurtmasi — 200, OSRM bo‘lmasa 503); 1440 va 390 px da soxta «L» yo‘l bilan — 2 ta chiziq, «Filial»/«Uy»
yorliqlari, «OSRM», kuryer piksel bo‘yicha yo‘l o‘rtasida (±4 px, `progress` 0.5), yo‘l bir marta so‘raladi; xizmat 503 — chiziqsiz, kuryer
ko‘rinadi. To‘liq to‘plam: 1183 o‘tdi; Avto-demo 120 soniyada turgani uchun E2E 2 va S23/S24/M7 yiqildi (ularga bog‘liq E2E 3 va S27b ham) —
sozlama 10 ga qaytgach qayta ishga tushiriladi; checkout va account’dagi qolgan testlar alohida 9/9 va 6/6. Lint, typecheck, build toza.
Flutter 453/453 (yangi: `routeFromOsrm`/`pointAlong`; S20 — chiziq nuqtalari, kuryer `pointAlong(route, 0.5)` da, 10 soniyalik yangilanishda
qayta so‘ralmaydi; xizmat javob bermasa — chiziqsiz; golden `S20_route`), analyze toza. Haqiqiy OSRM bilan skrinshotlar olindi; LAN APK yangilandi.

## 27. Sayt — S27b «Hammasini o‘qilgan deb belgilash»: tasdiq oynasi, mobilda ✓✓, 14.11.2026

Foydalanuvchi: «ha» — §25 dagi savolga (saytning mobil ko‘rinishi ham ilovadagidek bo‘lsinmi; tavsiya: planshet va desktopdagi havolaga ham
tasdiq oynasi).

- Sayt S27b, mobil (< 600 px): pastdagi katta outline tugma olib tashlandi; sarlavha qatorining o‘ngida ✓✓ tugma (44×44, ekran o‘quvchi nomi —
  «Hammasini o‘qilgan deb belgilash»). Planshet va desktopda — dizayndagi matnli havola (joyi o‘zgarmadi). Ikkalasi faqat o‘qilmagan
  bildirishnoma bo‘lsa ko‘rinadi.
- Ikkalasi ham tasdiq oynasini ochadi (umumiy `Dialog`: mobilda pastdan varaq, ≥ 600 px — markazda; uslub — manzilni o‘chirish oynasi):
  «Hammasini o‘qilgan deb belgilaysizmi?», «Barcha yangi bildirishnomalar o‘qilgan bo‘ladi.», «Ha, belgilash» / «Ortga». Xato bo‘lsa oyna ochiq
  qoladi — «Belgilab bo‘lmadi. Qayta urinib ko‘ring.»; «Ortga», Esc va fon hech narsa yubormaydi.
- `AccountFrame` ga `titleAction` qo‘shildi (faqat mobilda, sarlavha o‘ngida); boshqa kabinet sahifalarining ko‘rinishi o‘zgarmadi.
- Matnlar endi umumiy: `account.readAllTitle`, `readAllText`, `readAllYes`, `readAllFailed` (`web/messages`, uz/ru). Ilova ham shulardan
  foydalanadi (ARB qayta yaratildi), ilovaga xos `appReadAll*` kalitlari olib tashlandi — matnlar o‘zgarmadi.
- Dizayn aniqligi (foydalanuvchi talabi): mobil dizayndagi pastki tugma o‘rniga sarlavha yonida ✓✓; tasdiq oynasi dizaynda yo‘q (§25 bilan bir xil).
- Test mustahkamlandi: saytdagi S27b testi endi o‘qilmagan bildirishnomani o‘zi yaratadi (yangi buyurtma `auto_demo: false` va bekor qilish) —
  S23 testiga va Avto-demo vaqtiga bog‘liq emas (§24 dagi vaqtga bog‘liq 4 ta testdan biri).

Testlar: Playwright — S27b (1440: havola → tasdiq oynasi → hammasi o‘qilgan, ✓✓ ko‘rinmaydi); yangi «S27b mobil» (390: ✓✓ sarlavha qatorida va
o‘ng chetda, 44 px, pastki tugma yo‘q; «Ortga» — so‘rov yo‘q; birinchi so‘rov 500 → xabar, oyna ochiq; qayta urinish → hammasi o‘qilgan, ✓✓
yo‘qoladi, jami 2 ta POST); account 8/8 (S23 dan tashqari — Avto-demo 120 soniyada), S27b a11y, moslashuvchanlik va skrinshotlar 18/18;
lint, typecheck, build toza. Flutter 453/453 (S27b goldenlari o‘zgarmadi), analyze toza.

## 28. Sayt va ilova — S14, S28: xaritada belgi bosilsa filial kartasi; mobil «Xarita» tabidagi xarita xatosi, 14.11.2026

Foydalanuvchi: «ha, filial kartasini qil» (S28 «Dorixonalar» uchun ham).

- Aniqlik: «Pin bosilganda filial kartasi ochiladi» izohi — S14 «Filiallarda mavjudlik» desktop dizaynida (`screens_b.py`, `s14`); mobilda —
  «„Xarita“ tabida — filiallar xaritada, pastda tanlangan filial kartasi». §24 da xato «S28» deb yozilgan edi — tuzatildi. S28 dizaynida bunday
  izoh yo‘q: u yerda karta foydalanuvchi talabi bilan, S14 bilan bir xil ishlaydi.
- Karta — ro‘yxat qatorining o‘zi: nom, «Eng yaqin», masofa, manzil, ish vaqti, qoldiq yoki xizmatlar, «Shu filialdan olish». Faol (firuza)
  belgi — kartadagi filial.
  - Desktop (≥ 1024): belgi bosilganda karta xarita ustida, pastda chiqadi (mualliflik qatori ochiq qoladi). × yoki xaritaning bo‘sh joyini
    bosish uni yopadi. Xarita bosilgan belgiga markazlanadi (qatorga kursor olib borilgandagi kabi), shuning uchun belgi karta ostida qolmaydi.
    Karta ochiq turganda ro‘yxat qatoriga kursor olib borilsa — karta o‘sha filialga o‘tadi.
  - Planshet (600–1023): belgi bosilganda karta xarita ostida chiqadi, × bilan yopiladi.
  - Mobil «Xarita» tabi: xarita ostida doim faol filial kartasi turadi. S14 da — bosilgan belgi, aks holda tanlangan filial; S28 da — bosilgan
    belgi, aks holda «Eng yaqini» yoqilganda eng yaqin filial. Faol filial bo‘lmasa (yoki u qidiruv/filtrdan chiqib qolsa) — izoh
    «Filial ma’lumoti uchun xaritadagi belgini bosing» (`common.mapPinHint`, uz/ru). Mobilda × yo‘q.
  - S28 kartasi bosilsa — S29 (qatordagi kabi). «Shu filialdan olish» kartada ham ishlaydi.
- Ilova (`lib/core/widgets/map_card.dart`): telefonda mobil saytdagi kabi (S14 va S28 «Xarita» tablari). Planshetda S14 kartasi belgi
  bosilganda xarita ostida chiqadi, × bilan yopiladi; S28 ilovada planshetda ham tablar bilan ishlaydi. Ilovada xarita belgi bosilganda joyida
  qoladi: karta har doim xarita ostida bo‘lgani uchun belgini yopmaydi, `AppMap` esa qayta yaratilib sakrab ketmaydi.
- Topilgan va tuzatilgan xato (sayt, avvaldan bor edi): mobilda S14/S28 sahifasi ochilib, «Xarita» tabi bir necha soniyadan keyin bosilsa,
  xarita bitta plitka va belgilarsiz chiqardi. Sababi: xarita yashirin blokda (0×0) ishga tushardi, Leaflet esa o‘lchamni faqat oyna
  o‘zgarganda qayta o‘qiydi. Tuzatish `MapView` da, shuning uchun barcha xaritalarga taalluqli: blok o‘lchami o‘zgarsa `invalidateSize`,
  yashirin turganda moslash qilinmaydi, ko‘ringanda xarita qayta moslanadi. Avvalgi testlar tabni darhol bosgani uchun xatoni ushlamagan
  (xarita hali yuklanmagan bo‘lardi).
- `MapView` belgilariga `data-pin-id` qo‘shildi (testlar uchun).

Testlar:
- Playwright, yangi testlar:
  - «S14: belgi bosilsa — filial kartasi» (1440): karta xarita ichida, pastda, mualliflik qatori ochiq; × va xarita bo‘shlig‘i yopadi;
    kartadagi «Shu filialdan olish» filialni tanlaydi.
  - «S14 mobil» (390): tanlangan filial kartasi xarita ostida, × yo‘q; filial qidiruvdan chiqib qolsa — izoh; belgi bosilsa — karta.
  - «S28: belgi bosilsa — filial kartasi» (1440 va 390): karta bosilsa — S29.
  - «S28 Eng yaqini» testiga mobil karta va izoh tekshiruvi qo‘shildi.
  - «xarita: mobil tabda yashirin yuklansa ham…»: eski kodda yiqiladi, yangisida o‘tadi.
- Playwright natijalari: S14/S28 testlari 5 marta ketma-ket — 25/25; to‘liq to‘plam — 1204/1204; lint, typecheck, build toza.
- Flutter, yangi testlar:
  - S14 telefon: standart DG-01 kartasi; belgi bosilsa — karta; qidiruvdan keyin — izoh; kartadan tanlash → S13.
  - S14 planshet: karta faqat belgi bosilganda chiqadi, × 44×44.
  - S28: izoh → belgi bosilsa karta va faol belgi nomi → karta bosilsa S29.
  - S28 «Eng yaqini» testiga karta tekshiruvi qo‘shildi.
- Flutter natijalari: 456/456, analyze toza.

## 29. Sayt va ilova — S20: buyurtma yetkazilganda «Rahmat!» bloki va «Xaridni davom ettirish», 14.11.2026

Foydalanuvchi: buyurtma «Yetkazildi» bo‘lgach S20 kuzatish sahifasi o‘sha holicha turib qoladi — yakun ko‘rsatkichi va xaridni davom
ettirish yo‘li kerak. Tanlov: «Blok va tugmalar».

- Dizayn aniqligi: S20 dizaynida faqat jarayondagi holat bor, yakuniy holatning ko‘rinishi — foydalanuvchi qarori.
- Holat `delivered` bo‘lganda (yetkazishda «Buyurtma yetkazildi», olib ketishda «Buyurtma berildi») holat kartasining tepasida:
  - ✓ — firuza doira, S19 uslubida, kichikroq (56 px);
  - sarlavha va «Rahmat! Sog‘ bo‘ling.» (`order.thanks`, ru «Спасибо! Будьте здоровы!»);
  - «Xaridni davom ettirish» (asosiy tugma, `order.continue`) → bosh sahifa;
  - «Buyurtmalarim» (chiziqli, `account.orders`) → buyurtmalar ro‘yxati (sayt `/profil/buyurtmalar`, ilova `/profile/orders`).
  Bosqichlar shkalasi blok ostida, chiziq bilan ajratilgan.
- Mobil va planshetda (< 1024) yetkazilgan buyurtmada karta xaritadan oldin turadi, blok birinchi ekranda ko‘rinadi, xarita sahifa oxiriga
  tushadi (ilovada ham). Desktop’da joylashuv o‘zgarmaydi: karta chapda, xarita o‘ngda.
- Avtomatik o‘tish yo‘q. Sahifa ochiq turganda holat «Yetkazildi»ga o‘tsa (10 soniyalik yangilanish), 6 soniyalik qisqa xabar chiqadi:
  siyoh fonda ✓ va sarlavha, `CartToast` uslubida, saytda pastki menyu ustida. Ilovada — SnackBar va yengil tebranish
  (`HapticFeedback.lightImpact`). Sahifa allaqachon yetkazilgan buyurtma bilan ochilsa, xabar chiqmaydi. Saytda xabar ekran o‘quvchidan
  yashirilgan, chunki holat kartasining o‘zi `aria-live`.
- Bekor qilingan, qaytarilgan va yetkazilmagan buyurtmalarning ko‘rinishi o‘zgarmadi (keyin — §30).
- Shu sahifada topilgan va tuzatilgan o‘xshash xatolar (sayt, avvaldan bor edi):
  - sarlavha ostidagi holat belgisi server render’ida qotib qolardi: ochiq sahifada holat o‘zgarsa ham eski holat («Yo‘lda») ko‘rinib
    turardi. Endi belgi `OrderTracker` ichida va so‘rov bilan birga yangilanadi (ilovada avvaldan to‘g‘ri edi);
  - olib ketish buyurtmasida belgi «Olishga tayyor» / «Topshirildi» o‘rniga «Tayyor» / «Yetkazildi» ko‘rsatardi (S23/S24 da to‘g‘ri edi),
    chunki `fulfillment` uzatilmagan edi. E2E 3 testi yangilandi;
  - yakuniy holatda xaritadagi «Kuryer joylashuvi xaritada jonli ko‘rsatiladi» izohi endi ko‘rsatilmaydi.
- Demo ma’lumot: test buyurtmalari zaxirani kamaytirib boradi. 14.11 da shu sababli ikki test yiqildi: S15 savat testi
  (`insufficient_stock`) va S14 xarita testi (Aspirin 9 ta filialda qolgan, test kamida 10 ta belgi kutadi). §12 tartibida demo kirim
  qilindi: DG-01 ga Aspirin, Paratsetamol va Nurofen 50 qadoqdan, Aspirin tugagan 15 filialga 10 qadoqdan (hujjat «DEMO-…»).
  Buyurtmalar bekor qilinmadi.

Testlar:
- Playwright, `order-route.spec.ts`:
  - «S20 yakun: yetkazilgan buyurtma…» (1440 va 390): blok va matnlar (uz/ru), havolalar `/` va `/profil/buyurtmalar` (ruschada `/ru` va
    `/ru/profil/buyurtmalar`), bosqichlar bor, kuryer, kod va xabar yo‘q. Mobilda karta xaritadan oldin va birinchi ekranda, desktop’da
    xarita o‘ngda. Tugmalar ≥ 44 px, gorizontal aylantirish yo‘q. «Xaridni davom ettirish» → bosh sahifa.
  - «S20 yakun: sahifa ochiq turganda «Yetkazildi»…» (390): xabar chiqadi, holat belgisi «Yetkazildi»ga o‘tadi, blok paydo bo‘ladi, karta
    xaritadan oldinga o‘tadi; xabar pastki menyu ustida turadi va ~6 soniyada yo‘qoladi.
- Playwright, `checkout.spec.ts`: E2E 3 (olib ketish, topshirildi) — blok bor, belgi «Topshirildi»; E2E 4 (bekor qilingan) — blok yo‘q.
- Flutter, `stage3_test.dart` ('S20 va M7'):
  - yetkazilgan buyurtma: blok, matnlar va tugmalar; karta xaritadan oldin, xarita oxirida; «Xaridni davom ettirish» → `/`;
  - «Buyurtmalarim» → `/profile/orders`; ruscha matnlar;
  - ochiq ekranda «Yo‘lda» → «Yetkazildi»: SnackBar, bitta tebranish, blok va belgi yangilanadi; yakuniy holatda yangilanish to‘xtaydi,
    xabar takrorlanmaydi.
- Flutter, `layout3_test.dart`: S20 `order_delivered` barcha o‘lchamlarda tekshiriladi.
- Natijalar: Playwright to‘liq to‘plami — 1207/1207; lint, typecheck, build toza. Flutter — 459/459, analyze toza; S20 goldenlari
  (`S20.png`, `S20_route.png`) o‘zgarmadi.

## 30. Sayt va ilova — S20: bekor qilingan buyurtmada ✕ bloki va «Xaridni davom ettirish»; to‘lov qatori, 14.11.2026

Foydalanuvchi (§29 dan keyingi taklifga javob): bekor qilingan buyurtma sahifasiga ham shunday blok qo‘shilsin.

- Holat `cancelled`, `returned` yoki `failed` bo‘lganda (sarlavha «Buyurtma bekor qilindi», ru «Заказ отменён») holat kartasining tepasida:
  - ✕ — och qizil doirada qizil belgi (`danger-t` / `danger`, M7 oynasi va holat belgisi uslubida), 56 px;
  - sarlavha («Rahmat!» matni yo‘q);
  - §29 dagi tugmalar: «Xaridni davom ettirish» → bosh sahifa, «Buyurtmalarim» → buyurtmalar ro‘yxati.
  Bosqichlar shkalasi bekor qilinganda avvalgidek ko‘rsatilmaydi.
- Mobil va planshetda karta xaritadan oldin, xarita sahifa oxirida (ilovada ham): §29 dagi tartib endi barcha yakuniy holatlarga tegishli.
  Desktop’da joylashuv o‘zgarmaydi.
- Sahifa ochiq turganda holat bekor qilinganga o‘tsa — filial bekor qilganda ham, mijozning o‘zi M7 orqali bekor qilganda ham — 6 soniyalik
  qisqa xabar chiqadi: siyoh fonda ✕ va «Buyurtma bekor qilindi». Ilovada yengil tebranish ham bor. Mijozning o‘zi bekor qilganda xabar
  natijani tasdiqlaydi: bekor qilish tugmasi sahifa pastida, holat kartasi esa tepada. Sahifa allaqachon bekor qilingan buyurtma bilan
  ochilsa, xabar chiqmaydi.
- Shu sahifada topilgan va tuzatilgan o‘xshash xato (sayt, ilova va admin; avvaldan bor edi). Bekor qilinganda backend to‘lov holatini
  o‘zgartiradi: onlayn `paid` → `refunded`, naqd `cash_on_delivery` → `not_charged`. «Buyurtma tafsilotlari»dagi to‘lov qatori buni
  hisobga olmasdi:
  - onlayn to‘lovli bekor qilingan buyurtma «To‘lanmagan — Payme» deb ko‘rsatilardi, endi «Pul qaytarildi — Payme» (`order.refunded`,
    ru «Деньги возвращены — Payme»);
  - naqd to‘lovli bekor qilingan buyurtma «Filialda to‘lanadi — naqd» deb ko‘rsatilardi, endi «To‘lanmagan — Naqd»;
  - admin buyurtma kartasida qaytarilgan onlayn to‘lov «Payme — to‘lanmagan» edi, endi «Payme — pul qaytarilgan» (`admin.refunded`,
    ru «деньги возвращены»).
- Dizayn aniqligi: dizaynda «pul qaytarildi» matni yo‘q. Matn M7 oynasidagi «Onlayn to‘langan pul kartangizga qaytariladi» va mavjud
  «To‘langan — …» qatori uslubida yozildi.
- Backend o‘zgarmadi. Filial bekor qilganda backend sababni (`cancel_reason`) ham qaytaradi, lekin u xodim yozgan erkin matn
  (bir tilda). Mijozga ko‘rsatilmaydi — foydalanuvchi qarori (14.11): hozircha kerak emas.

Testlar:
- Playwright, `order-route.spec.ts`:
  - «S20 yakun: bekor qilingan buyurtma…» (1440 va 390): mijozning o‘zi bekor qilgan yetkazish buyurtmasi. Tekshiriladi:
    - blok, ✕, matnlar (uz/ru) va havolalar;
    - «Rahmat!», bosqichlar, kod, bekor qilish tugmasi va xabar yo‘q;
    - to‘lov qatori «Pul qaytarildi — Payme» / «Деньги возвращены — Payme»;
    - mobilda karta xaritadan oldin va birinchi ekranda, desktop’da xarita o‘ngda;
    - tugmalar ≥ 44 px, gorizontal aylantirish yo‘q;
    - «Xaridni davom ettirish» → bosh sahifa;
    - 1440 da admin kartasida «Payme — pul qaytarilgan».
  - «S20 yakun: sahifa ochiq turganda filial bekor qilsa…» (390): xabar chiqadi, belgi «Bekor qilindi»ga o‘tadi, blok paydo bo‘ladi,
    karta xaritadan oldinga o‘tadi; xabar pastki menyu ustida turadi va ~6 soniyada yo‘qoladi.
- Playwright, `checkout.spec.ts`: E2E 4 (mijozning o‘zi bekor qiladi) — blok, tugma va qisqa xabar bor, ✓ bloki yo‘q, to‘lov qatori
  «To‘lanmagan — Naqd».
- Flutter, `stage3_test.dart` ('S20 va M7'):
  - bekor qilingan naqd buyurtma: blok, ✕ va tugmalar bor; bosqichlar, «Rahmat!», kod va xabar yo‘q; to‘lov qatori «To‘lanmagan — Naqd»;
    karta xaritadan oldin; «Xaridni davom ettirish» → `/`;
  - onlayn to‘lovi qaytarilgan buyurtma: «Pul qaytarildi — Payme»; «Buyurtmalarim» → `/profile/orders`; ruscha matnlar;
  - ochiq ekranda «Qabul qilindi» → «Bekor qilindi»: qisqa xabar, bitta tebranish, blok paydo bo‘ladi; yangilanish to‘xtaydi, xabar
    takrorlanmaydi;
  - M7: bekor qilgandan keyin blok, qisqa xabar va tebranish.
- Flutter, `layout3_test.dart`: S20 `order_cancelled` (ro‘yxatda avvaldan bor) yangi blok bilan barcha o‘lchamlarda o‘tadi.
- Natijalar: Playwright to‘liq to‘plami — 1210/1210; lint, typecheck, build toza. Flutter — 462/462, analyze toza; S20, S20_route
  va S24 goldenlari o‘zgarmadi.

## 31. Serverga joylash: darmongo.uz yangilandi, mobil ilova uchun `/api/v1` ochildi, 15.11.2026

Foydalanuvchi joylashni so‘radi: sayt va telefondagi ilova server bilan ishlashi kerak. Serverdagi buyruqlarni foydalanuvchi o‘zi bajardi
(`sudo` bilan); buyruqlar oldindan Mac’da sinab ko‘rildi.

- Kod: `ec4bd93` → `2f6a25a` (§18–§30). Backend o‘zgarmagan — migratsiya yo‘q, API tasviri keshdan yig‘ildi; baza qayta ishga tushmadi.
- Repo yopiq (private), serverda GitHub kirish huquqi aniq emas edi, shuning uchun kod Mac’dan git bundle bilan yuborildi (`scp`, so‘ng
  `git pull --ff-only ~/darmongo.bundle main`). Serverdagi `origin/main` eski commitda qoladi; keyingi oddiy `git pull` uni yangilaydi.
- Server tuzilmasi `deploy/README.md` dagi Caddy variantidan farq qiladi: 80/443 ni host nginx egallagan (serverda boshqa saytlar ham bor),
  Caddy ishga tushirilmaydi. Portlar serverdagi `docker-compose.server.yml` da (git’da yo‘q): sayt `127.0.0.1:3100`, API — yangi
  `127.0.0.1:3101`. nginx’ga `/etc/nginx/snippets/darmongo-api.conf` (`/api/v1/` va `/healthz` → 3101) qo‘shilib, darmongo.uz sozlamasiga
  `include` qatori bilan ulandi. Tahrir avval Mac’da nginx konteynerida sinaldi: bo‘sh joy yoki tab bilan yozilgan fayl, takroriy ishga
  tushirish, `nginx -t` xatosida eski faylning avtomatik qaytishi. `deploy/README.md` dagi «Server nginx’da bo‘lsa» bo‘limi shu holatga
  yangilandi (yangilash buyruqlari, bundle usuli).
- Nusxalar serverda, foydalanuvchi uy papkasida: baza `darmongo_backup_2026-11-14.sql` (11 MB), `darmongo.uz.nginx.bak`,
  `docker-compose.server.yml.bak`.
- Tekshiruv (tashqaridan): `/healthz`, `/api/v1/settings/public`, `/api/v1/branches`, `/api/v1/home` — 200 JSON; sayt yangi versiyada;
  `/swagger` tashqaridan yopiq (404); serverdagi boshqa saytlar odatdagidek javob beradi.
- Ilova: iOS release `--dart-define=API_BASE_URL=https://darmongo.uz` bilan yig‘ilib, foydalanuvchining iPhone’iga o‘rnatildi; Android APK
  ham yig‘ildi (repoga kirmaydi). §20 dagi «APK serverga ulanmaydi» muammosi yopildi.
- Integratsiya testlari (Android emulyator, lokal backend) qayta ishga tushirildi: `purchase_test.dart` 1–3 — 3/3 (§20 dagi ochiq
  masala yopildi: yordamchilar `support.dart` ga ko‘chirilgandan keyin birinchi marta), `cabinet_test.dart` 4–6 — 3/3.
- Ochiq: `ROUTING_URL` bo‘sh — S20 marshruti OSRM demo serveridan (faqat sinov uchun). Haqiqiy SMS va to‘lov hozircha kerak emas
  (foydalanuvchi qarori). Server OS yangilanishlari va qayta yuklashni server egasi hal qiladi.

## 32. Sayt — mobil o‘lchamlar, kartalar va xarid yo‘lidagi tuzatishlar, 19.11.2026

Foydalanuvchi (11 ta skrinshot bilan):
- mobilda input, select va tugmalar juda «semiz», boshqa elementlarga nisbatan katta;
- mahsulot kartalarida ramka ham, soya ham yo‘q — kartalar bir-biridan ajralmaydi;
- S01 da brend kataklarining yuqori ichki joyi katta, afzalliklar tasmasidagi matn tor;
- «Xitlar / Yangi / Kun mahsuloti» tablari va ma’lumotnoma chiplari tepadagi tezkor havolalardan semiz;
- planshet va desktop’da S02 kartalarining balandligi o‘ynaydi;
- S17 da manzil bo‘sh bo‘lsa, «To‘lovga o‘tish» maydonni qizil qiladi, lekin sahifa unga qaytmaydi;
- S18 da to‘lov usullari ekranning yarmini egallaydi;
- S19 da kod markazda emas va katta, belgi bilan sarlavha orasi keng.

O‘zgarishlar faqat saytda; ilova keyin shu asosda moslashtiriladi (foydalanuvchi qarori).

**Sabab — mobil o‘lchamlar.** WEB_TZ’dagi «tugmalar mobilda kamida 44 px» talabi ko‘rinadigan o‘lchamga qo‘llangan edi. Natijada mobilda
chip va tugmalar planshetdagidan ham baland bo‘lgan: chip 44 px (planshetda 32–36 px), katta tugma 48 px, matn maydoni 48 px.
Standartlarda (Apple HIG 44 pt, Material 48 dp, WCAG 2.5.5) 44–48 px — *bosish maydoni*; ko‘rinishi ixcham bo‘lishi mumkin.

Mobil o‘lchamlar shkalasi (< 600 px; planshet va desktop o‘zgarmadi):

| Element | Oldin, px | Endi, px |
|---|---|---|
| Matn maydoni: `Field`, sahifa qidiruvlari (S06, S08, S11, S14, S28, M2, S39), S38 formasi | 46–50 | 44 |
| Tugma `lg` / `md` / `sm` | 48 / 44 / 44 | 44 / 40 / 38 |
| Segment `lg` / `md` | 46 / 44 | 44 / 40 |
| Miqdor tanlagich `lg` / `md` / `sm` | 48 / 44 / 44 | 44 / 40 / 38 |
| Chip va tablar: S01 «Maxsus toifalar», S01 ma’lumotnoma chiplari, S03 teg chiplari | 44 | 34 (tezkor havolalar bilan bir xil) |
| S03 «Filtrlar» va saralash | 44 | 40 |
| S21 telefon maydoni / S21b SMS kod katagi | 54 / 72 | 48 / 64 |

- `tap-44` utilitasi (`globals.css`). Mobilda ko‘rinmas `::before` qatlami bosish maydonini 44 px gacha kengaytiradi; 34–40 px li
  tugma, chip va miqdor tugmalarida ishlatiladi.
  - Gorizontal aylanadigan chip qatorlariga 5 px vertikal ichki joy berilgan, manfiy chekka bilan, shuning uchun joylashuv o‘zgarmaydi.
    Aks holda bosish qatlami qatorni pastga ham aylantiradi.
  - Saralash select’ining ko‘rinishi 40 px, ko‘rinmas select’ning o‘zi esa 44 px.
  - `a11y.spec` dagi 44 px tekshiruvi o‘zgarmadi va o‘tadi.
- Mahsulot kartasi (barcha ro‘yxat va karusellarda):
  - 1 px `line` ramka (S13 sotib olish blokidagidek), radius 18 px, ichki joy 8–10 px, rasm radiusi 12 px;
  - ustiga kelganda ramka quyuqroq bo‘ladi va yengil soya chiqadi;
  - haqiqiy foto (`image_url`) oq fonda;
  - skeleton ham shu shaklda.
- S02 (≥ 600 px): kartadan ichki bo‘lim chiplari va «Yana N ta bo‘lim» olib tashlandi.
  - Karta: rasm o‘rni, nom, «N ta bo‘lim · N ta mahsulot» va «›». Butun karta bosiladi, hammasi bir balandlikda.
  - Ustunlar: planshet 2, desktop 3, ≥ 1280 px 4 (oldin desktop’da 4).
  - Sabab: haqiqiy ma’lumotda ichki bo‘limlar soni toifadan toifaga 0 dan 7 gacha farq qiladi. Chiplar 1–3 qator egallardi, qatordagi
    kartalar esa eng balandiga cho‘zilib, bo‘sh joy qolardi.
  - Ichki bo‘limlar S03 tepasida chip bo‘lib chiqadi va sarlavhadagi «Katalog» menyusida bor. Mobil ro‘yxat o‘zgarmadi.
- S01:
  - afzalliklar tasmasidagi karta 236 px → `min(300px, 82vw)` (matn ikki qatorga sig‘adi);
  - «Mashhur brendlar» kataklari 64 → 48 px (planshetda 84 → 64); uzun nom («Прокладки») kesilmaydi, kerak bo‘lsa ikkinchi qatorga o‘tadi.
- S16 (mobil):
  - filial kartasi ixchamroq: ichki joy 16 → 12–14 px, nomi 15 px;
  - tanlangan filial blokining ichki joyi 20 → 16 px;
  - saqlangan manzil chiplari 36 px (`tap-44`).
- S17: xaritadagi ko‘rsatma yozuvi Leaflet mualliflik qatorini yopardi — yuqoriroqqa ko‘chirildi.
- S18 (mobil): to‘lov usuli kartasi 74 → 56 px, oraliq 14 → 8 px, yozuv 14 px, belgi kichikroq.
- S19:
  - olish kodi markazda va kichikroq (katak 52×62 → 40×48 px);
  - ✓ doirasi mobilda 80 → 64 px;
  - doira bilan sarlavha orasi 36 → 16 px (planshet va desktop’da 24 px).
- Xatoga qaytish (xato edi): S16/S17 «To‘lovga o‘tish» (filial, manzil, xaritadagi nuqta, boshqa qabul qiluvchi), S18 e-retsept,
  S22c manzil formasi.
  - Endi tekshiruvdan o‘tmasa, birinchi xato maydon ekran o‘rtasiga aylantiriladi va fokus oladi (`lib/focus-error.ts`).
  - Sabab: maydon React xato holatini DOM’ga yozishidan oldin qidirilardi. U topilmasdi va sahifa joyida qolardi; mobilda xato maydon
    tugmadan uzoqda bo‘ladi.
- O‘xshash joy: xato maydonning ramkasi fokusda ko‘kka aylanardi, endi qizil qoladi (`Field`, S21 telefon, S38 formasi).
- Matnlar:
  - `catalog.moreSections` olib tashlandi (ishlatilmaydi);
  - uz `catalog.productsShort` ICU plural bo‘ldi (`#`, ruschadagidek), shuning uchun son bo‘sh joy bilan guruhlanadi («12 135 ta mahsulot»);
  - ilova ARB’lari qayta yaratilmadi; ilova `catalogMoreSections` ni ishlatmaydi.

| ID | Ekran | Dizayn aniqligi | Sabab |
|---|---|---|---|
| W-44 | Barcha (< 600 px) | Mobil o‘lchamlar shkalasi (yuqoridagi jadval); 44 px — bosish maydoni (`tap-44`) | Foydalanuvchi talabi; standartlarda 44 px bosish maydoni uchun |
| W-45 | Mahsulot kartasi | 1 px ramka va ichki joy; dizaynda ramka yo‘q | Kartalar bir-biridan ajralmasdi (foydalanuvchi) |
| W-46 | S02 (≥ 600 px) | Ichki bo‘lim chiplarisiz bir xil kartalar; 2 / 3 / 4 ustun | Haqiqiy ma’lumotda balandlik o‘ynab, bo‘sh joy qolardi |
| W-47 | S01 | Afzalliklar kartasi kengroq; brend kataklari pastroq | Foydalanuvchi talabi |
| W-48 | S16, S18 (< 600 px) | Filial va to‘lov usuli kartalari ixcham | To‘lov usullari ekranning yarmini egallardi (foydalanuvchi) |
| W-49 | S19 | Kod markazda, katak 40×48; ✓ doirasi 64 px; sarlavha bilan oraliq 16 px | Foydalanuvchi talabi |

Testlar:
- Playwright, `checkout.spec.ts`: «S17 @360/390/768: bo‘sh manzil — xato maydonga aylantiriladi, fokus va qizil ramka».
- Qo‘lda:
  - 18 ta skrinshot (DPR 2, oldin va keyin);
  - haqiqiy ma’lumot bilan 6 ta sahifa (darmongo.uz API’si, faqat o‘qish);
  - 360–1440 px da gorizontal aylantirish yo‘q.
- Natijalar: Playwright to‘liq to‘plami — 1213/1213; lint, typecheck, build toza.

## 33. Sayt — mahsulot kartasi shakli, karta tugmasi, brendlar va savat qatori (mobil), 19.11.2026

Foydalanuvchi (§32 dan keyin lokal tekshiruvda, 5 ta skrinshot bilan):
- desktop karuselida kartalar «juda uzun va ingichka» bo‘lib qolgan; kontentni kengaytirish kerakmi, 4 tadan qilsak kam bo‘ladimi;
- karta pastidagi joy («1 bosishda sotib olish» dan ramkagacha) tepa va yonlardagidan katta — desktopdan mobilgacha teng bo‘lsin;
- karta tugmasi sahifadagi boshqa tugmalardan past — planshet va desktop’da teng bo‘lsin, mobil o‘zgarmasin;
- «Mashhur brendlar»: desktopda 8 ta, mobilda 4 ta — qolganini ko‘rib bo‘lmaydi;
- S15 mobil: savat qatorida rasm ostida bo‘sh joy qoladi.

Qarorlar:
- Kontent kengligi (1240 px, dizayn to‘ri) o‘zgarmadi. Sabab:
  - mahsulot fotolari kvadrat (1000×1000, quti markazda, tepa-pastda oq joy) — karta kengaysa, rasm ham shuncha balandlashadi va nisbat
    deyarli o‘zgarmaydi;
  - 4 ta kartada ro‘yxat siyraklashadi (foydalanuvchi ham shunday dedi).
- Shuning uchun karta pastroq qilindi:
  - rasm maydoni ≥ 180 px kartada 5:4 (oldin qat’iy 164 / 196 px); kichik (mobil) kartada 140 px — o‘zgarmadi;
  - 1440 px da karta 440 → 412 px, nisbati 1,9 → 1,78.
- Ichki joy hamma tomonda bir xil: 8 px, ≥ 180 px kartada 10 px.
  - Matn va tugmadagi qo‘shimcha 4 px olib tashlandi.
  - «1 bosishda sotib olish» 32 → 24 px, matn pastda — ostidagi joy tepa va yonlardagi bilan teng.
- Karta tugmasi ≥ 600 px da 47 px (dizaynda 38; avval 50 px qilingan edi, lokal tekshiruvdan keyin foydalanuvchi 47 px ni tanladi).
  Mobilda 38 px (bosish maydoni 44) — o‘zgarmadi.
- Karusel strelkalari rasm markazida: balandlik karta kengligidan (`cqw`) hisoblanadi (oldin qat’iy 98 px).
- S01 «Mashhur brendlar»: 8 tasi hamma o‘lchamda — mobil va planshetda 4×2, desktop’da 8 ustun (oldin 4 / 6 / 8, qolgani yashirin).
  360–389 px da yozuv 11 px, ichki joy 4 px: «Akvadetrim», «Amoksiklav» so‘z o‘rtasidan bo‘linmaydi.
- S15 (< 600 px): savat qatori 2 qatorli to‘r.
  - Yuqorida belgi, rasm va matn; pastda miqdor va narx rasm chetidan butun kenglikda.
  - Rasm ostida bo‘sh joy qolmaydi. 6 xonali narx ham 360 px da miqdor yonida sig‘adi; W-42 dagi «miqdor ostida» endi faqat zaxira.
  - Planshet va desktop o‘zgarmadi.

| ID | Ekran | Dizayn aniqligi | Sabab |
|---|---|---|---|
| W-50 | Mahsulot kartasi | Rasm ≥ 180 px kartada 5:4; ichki joy hamma tomonda teng; «1 bosishda sotib olish» 24 px | Karta juda uzun va ingichka ko‘rinardi (foydalanuvchi) |
| W-51 | Mahsulot kartasi (≥ 600 px) | Tugma 47 px (dizaynda 38) | Sahifadagi boshqa tugmalardan past ko‘rinardi; o‘lcham — foydalanuvchi qarori |
| W-52 | S01 | «Mashhur brendlar» 8 tasi: < 1024 px — 4×2, ≥ 1024 px — 8 ustun | Mobilda qolgan brendlarni ko‘rib bo‘lmasdi |
| W-53 | S15 (< 600 px) | Miqdor va narx rasm ostidan butun kenglikda | Rasm ostida bo‘sh joy qolardi (foydalanuvchi) |

Ikkinchi lokal tekshiruv (o‘sha kuni):
- Karta matnlari orasidagi joy kattaligi aytildi:
  - nomga 2 qator oldindan band qilinardi (bir qatorli nomda ostida bo‘sh qator qolardi);
  - ishlab chiqaruvchi bo‘lmasa, uning o‘rni bo‘sh qolardi.
  - Endi ikkalasi olib tashlandi, nom rasmdan 8 / 10 px pastda.
  - Narx va tugma kartaning pastiga qotirildi: qatordagi kartalarda narxlar va tugmalar bir chiziqda turadi.
    Qisqa matnli kartada qolgan joy matn bilan narx orasida bo‘ladi.
  - 1440 px da karta 412 → ~383 px.
- Kirish (S21b): SMS kod kataklari forma markazida. Sarlavha va matnlar chapda qoldi.
- Alifbo (S01, S05, S06, S11 — umumiy `AlphabetNav`):
  - kataklar to‘rda (`repeat(auto-fit, katak)`), blok markazda: qatorga sig‘magan qoldiq joy ikki chetga teng bo‘linadi
    (oldin hammasi o‘ngda qolardi, 360 px da 34 px);
  - kataklar chapdan o‘ngga to‘ladi, oxirgi qator birinchi ustundan boshlanadi;
  - «Barchasi» — 2 katak (mobilda 94 px, ≥ 600 px da 80 px).

Uchinchi lokal tekshiruv (20.11): alifbo markazda, lekin konteyner chetlariga taqalmaydi — chetdan chetga bo‘lsin.
- Kataklar ustun kengligiga cho‘ziladi: `repeat(auto-fill, minmax(44px, 1fr))`; ≥ 600 px da `minmax(38px | 36px, 1fr)`.
- Kataklar kvadrat. Blok kontent kengligini to‘liq egallaydi: pastdagi tugmalar va sarlavha bilan bir chiziqda.
- O‘lchamlar:
  - mobilda 46–52 px (kamida 44 — bosish maydoni);
  - planshetda 38–41 px;
  - desktop’da 37–38 px (dizayndagidek).
- Harflar chapdan o‘ngga to‘ladi, oxirgi qator birinchi ustundan; «Barchasi» — 2 katak, qator balandligida.

| ID | Ekran | Dizayn aniqligi | Sabab |
|---|---|---|---|
| W-54 | Mahsulot kartasi | Nomga 2 qator band qilinmaydi, ishlab chiqaruvchi bo‘lmasa joy qoldirilmaydi; narx va tugma kartaning pastida | Matnlar orasidagi joy juda katta ko‘rinardi (foydalanuvchi) |
| W-55 | S21b | SMS kod kataklari markazda (dizaynda chapda) | Foydalanuvchi talabi |
| W-56 | S01, S05, S06, S11 | Alifbo bloki chetdan chetga: kataklar `1fr` bilan cho‘ziladi, kvadrat (dizaynda qat’iy 44 / 38 / 36 px, qoldiq joy o‘ngda) | O‘ng tomonda ortiqcha joy qolardi; markazlashdan keyin foydalanuvchi chetdan chetga bo‘lishini so‘radi |

Testlar:
- `catalog.spec.ts`:
  - «S01: «Mashhur brendlar» — 360–1440 px da 8 tasi ko‘rinadi, nom bir qatorda»;
  - «S01/S06: alifbo — chetdan chetga, kvadrat kataklar, oxirgi qator chapdan, 360–1440 px»;
  - «Mahsulot kartasi: matnlar zich, narx va tugma bir chiziqda, tugma 38 / 47 px».
- `checkout.spec.ts`:
  - «S15: mobilda miqdor va narx rasm ostida, planshetda — bir qatorda»;
  - «S21b: SMS kod kataklari markazda — 390 va 1440 px».
- Test zaxirasi (foydalanuvchi qarori):
  - Sabab: har bir to‘liq yurish buyurtma yaratadi, band qilingan va yetkazilgan buyurtmalar qoldiqni kamaytiradi.
    19.11 da «Paratsetamol 500 mg №20» 24 filialdan faqat bittasida qolgan edi:
    A09/A10 (409), M5 (savat xabarida narx yo‘q) va S16 (xaritada tanlasa bo‘ladigan boshqa filial yo‘q) yiqildi.
  - Yechim — `tests/global-setup.ts` (Playwright `globalSetup`): har yurishdan oldin 1, 6, 9, 10-mahsulotlar qoldig‘i
    20 donadan kam bo‘lgan faol filiallarga A08 kirim hujjati yoziladi (`POST /admin/goods-receipts`):
    - 30 qadoq, seriya `E2E-YYYYMMDD`, muddat — 2 yildan keyingi 31 dekabr, kirim narxi 0;
    - faqat lokal API’da (localhost / 127.0.0.1); faol buyurtmalarga tegilmaydi.
  - Birinchi ishga tushirishda 24 filialga 79 ta qator kirim qilindi.
- Natijalar: lint, typecheck, build — toza; Playwright 1218/1218 (20.11).

## 34. Sayt — olib ketish: «Yandex’da yo‘l», 20.11.2026

Foydalanuvchi: olib ketish sahifasida mijoz filialgacha yo‘lni Yandex orqali ocha olsin — saytdagi xarita bilan yo‘l topib bo‘lmaydi.

Qaror (foydalanuvchi tanlovi — «Yandex Xaritalar»):
- Havola: `https://yandex.uz/maps/?rtext=~{lat},{lng}&rtt=auto` — joriy joydan filialgacha marshrut.
  - Telefonda Yandex Xaritalar ilovasi bo‘lsa — ilovada, bo‘lmasa — brauzerda; kompyuterda ham ishlaydi.
  - Yangi oynada (`target=_blank`, `rel="noopener noreferrer"`), ekran o‘quvchiga «(yangi oynada)».
- Joylar (faqat olib ketish buyurtmasi):
  - S19 — filial manzili ostida;
  - S20 — buyurtma yakunlanmagan bo‘lsa, «Buyurtma tafsilotlari»dagi filial ostida.
  - Yetkazishda ko‘rsatilmaydi.
- S29 «Yo‘nalish olish» — Google Maps o‘rniga shu Yandex havolasi: saytda yo‘l uchun bitta xizmat.
- Matnlar: `order.yandexRoute` («Yandex’da yo‘l» / «Маршрут в Яндексе»), `order.newTab`.
- Ilova (`app/`) uchun: keyingi bosqichda xuddi shu havola tashqi ilovada (`url_launcher`).

| ID | Ekran | Dizayn aniqligi | Sabab |
|---|---|---|---|
| W-57 | S19, S20 (olib ketish) | «Yandex’da yo‘l» havolasi (dizaynda yo‘q) | Foydalanuvchi talabi |
| W-58 | S29 | «Yo‘nalish olish» — Yandex Xaritalar (oldin Google Maps) | W-57 bilan bir xil xizmat |

Serverdagi mahsulot nomlari (ochiq savol):
- darmongo.uz katalogida (17 458 ta, hamkor yuklagan) `name` va `name_ru` bir xil — ruscha.
  Shuning uchun o‘zbekcha sahifada ham dori nomi ruscha chiqadi; lokal demo ma’lumotda nomlar alohida.
- Kod emas, ma’lumot masalasi: `name` ga o‘zbekcha nom yozilsa, sayt uni darhol ko‘rsatadi.
- Tavsiya: hozircha shunday qoldirish; o‘zbekcha nomlar kerak bo‘lsa — hamkor bilan kelishiladi.

Testlar:
- `checkout.spec.ts`: «S19/S20/S29: «Yandex’da yo‘l» — olib ketishda bor, yetkazishda yo‘q, yangi oynada».
- Natijalar: lint, typecheck, build — toza; Playwright 1219/1219.

## 35. Sayt — mahsulot fotosi ramkani to‘ldiradi; S24 da «Yandex’da yo‘l», 20.11.2026

Foydalanuvchi (darmongo.uz skrinshotlari bilan):
- S13 da foto hali ham ramkani to‘ldirmaydi — chap va o‘ngda kulrang bo‘shliq, ostida 4 ta bo‘sh miniatyura;
- «Mening buyurtmalarim» → buyurtma sahifasida (S24) ham «Yandex’da yo‘l» bo‘lsin.

Sabab:
- Serverdagi fotolar kvadrat (1000×1000, oq fon), S13 ramkasi esa 5:4 (mobil) va 1:0,86 (planshet, desktop).
  `object-contain` va kulrang fon (`bg-img`) — chap va o‘ngda kulrang yo‘laklar.
- Miniatyuralar har doim joy egallovchi edi: API’da mahsulotning bitta fotosi bor.
- §34 da havola S19 va S20 ga qo‘shilgan, kabinet ichidagi buyurtma sahifasi (S24) qolib ketgan.

Qaror:
- S13: foto `object-fit: cover`, oq fon, ingichka chegara (`line`); radius va ramka nisbati o‘zgarmagan.
  - O‘lchandi: darmongo.uz dagi 17 ta fotoda mahsulot atrofida tepa va pastda kamida 11,2% oq joy bor.
    Cover tepa va pastdan 10% (mobil) yoki 7% (desktop) kesadi — mahsulot kesilmaydi.
  - Foto bo‘lsa, joy egallovchi miniatyuralar va nuqtalar ko‘rsatilmaydi; foto bo‘lmasa — dizayndagidek.
- O‘xshash joylar — umumiy `ProductThumb` (foto bo‘lsa — oq fon, chegara, cover; bo‘lmasa — joy egallovchi):
  - S15 savat qatori (oldin kulrang fonda contain) va «yetarli emas» kartasidagi «Analoglar»;
  - S14 mahsulot boshi, S18 tasdiqlash ro‘yxati, M4 «1 bosishda sotib olish», M5 «Savatga qo‘shildi»;
  - S22, S23 buyurtma kartasi va S24 qatorlari. Buyurtmada `image_url` yo‘q, shuning uchun foto serverda
    `/products?ids=` (BE-32) dan olinadi (`lib/order-names.ts`). Backend o‘zgarmadi.
- Mahsulot kartasi (katalog, bosh sahifa) — `contain` qoldi:
  - fon oq, foto cheti ham oq (254–255) — chok ko‘rinmaydi;
  - burchakdagi «Yangi» / «Rx» belgisi va ♡ tugmasi mahsulotni yopmaydi.
- S24: «Yandex’da yo‘l» — olib ketishda, buyurtma yakunlanmagan bo‘lsa, filial manzili ostida (S19 dagi havola).

| ID | Ekran | Dizayn aniqligi | Sabab |
|---|---|---|---|
| W-59 | S13; S14, S15, S18, S22–S24, M4, M5 | Foto ramkani to‘ldiradi (cover, oq fon, chegara); foto bo‘lsa, joy egallovchi miniatyuralar yo‘q | Foydalanuvchi talabi; mahsulotda bitta foto |
| W-60 | S24 (olib ketish) | «Yandex’da yo‘l» havolasi (dizaynda yo‘q) | W-57 ning davomi |

Testlar:
- `photos.spec.ts` (yangi): S13 (390, 1440), S14, S15, M4, S23, S24.
  - Lokal bazada foto yo‘q: test vaqtida 57-mahsulotga sayt ichidagi rasm (`/brand/favicon.svg`) yoziladi, oxirida qaytariladi.
  - Alohida mijoz (+998 90 111 00 57) va DG-03 dagi buyurtma — boshqa testlarning buyurtmalariga tegmaydi.
- `checkout.spec.ts`: «Yandex’da yo‘l» testi S24 bilan (olib ketishda bor, yetkazishda yo‘q).
- Natijalar: lint, typecheck, build — toza; Playwright 1220/1220.

## 36. Ilova — saytdagi o‘zgarishlardan tanlanganlari: bosh sahifa, S13 fotosi, S15, S19, S21b, «Yandex’da yo‘l», 21.11.2026

Foydalanuvchi (Android telefon, 360 px, darmongo.uz ma’lumotlari bilan 6 ta skrinshot):
- bosh sahifadagi «Bepul yetkazish» tasmasi: karta kengroq, keyingi karta ~10% ko‘rinsin — saytdagi mobil versiya kabi;
- «Mashhur brendlar»: hammasi ko‘rinsin, saytdagidek 2 qator, kataklar pastroq; «Прокладки» so‘z o‘rtasidan bo‘linmasin;
- S13: foto qo‘yilganda ramkani to‘ldirsin (cover), saytdagidek chetlari ko‘rinib qolmasin;
- S15: savat qatori ixchamroq, «− 1 +» chapga — saytdagidek;
- S19: kod markazda; S21b: SMS kod kataklari markazda;
- olib ketishda «Yandex’da yo‘l» — saytdagi mobil versiyadagidek.
- «Qolgan narsalarga umuman o‘zgartirish kiritish kerak emas». §32–§35 dagi boshqa sayt o‘zgarishlari ilovaga o‘tkazilmadi:
  mahsulot kartasi, mobil o‘lchamlar shkalasi, alifbo, S16/S18 kartalari, xato maydonga qaytish, S29 «Yo‘nalish olish».

Qarorlar (saytdagi qiymatlar bilan):
- I02, afzalliklar tasmasi: karta `min(300, ekran × 0,82)` (oldin 236 px).
  - 360 px da karta 295 px, keyingi karta 37 px (10%) ko‘rinadi; matn 2 qatorga sig‘adi (W-47).
- I02, «Mashhur brendlar»: 8 tasi 4×2, oraliq 8 px; katak 48 px (oldin 64 px va 4 tasi) (W-52).
  - 390 px dan tor ekranda yozuv 11 px, ichki joy 4 px: 360 px da «Прокладки» (61,7 px) 66 px li joyga sig‘adi.
- S13: foto bo‘lsa — `BoxFit.cover`, oq fon, `line` chegara, radius 24, nisbat 1:0,8; nuqtalar ko‘rsatilmaydi (W-59).
  - Oldin ilova S13 da fotoni umuman ko‘rsatmasdi — har doim joy egallovchi edi.
  - Mahsulot kartasi, savat va boshqa miniatyuralar o‘zgarmadi (foydalanuvchi qarori).
- S15: qator ikki qismli (W-53).
  - Yuqorida belgi, rasm va matn; pastda miqdor va narx rasmning chap chetidan butun kenglikda.
  - 360 px da narx endi miqdor ostiga tushmaydi. Miqdor tanlagich (112×44) o‘zgarmadi.
- S19: kod kataklari va «Olish kodi / Kuryer kodi» yozuvi markazda (W-49); katak o‘lchami (52×62) o‘zgarmadi.
- S21b: 4 ta katak forma markazida (W-55); sarlavha va matnlar chapda.
- «Yandex’da yo‘l» (W-57, W-60) — umumiy `RouteLink` (`checkout/parts.dart`), bosish maydoni 44 px.
  - Havola: `https://yandex.uz/maps/?rtext=~{lat},{lng}&rtt=auto`, `url_launcher` (`externalApplication`).
    Yandex Xaritalar ilovasi o‘rnatilgan bo‘lsa — unda, aks holda brauzerda.
  - Faqat olib ketishda:
    - S19 — filial manzili ostida;
    - S20 — «Buyurtma tafsilotlari»da filial ostida, buyurtma yakunlanmagan bo‘lsa;
    - S24 — filial manzili ostida, buyurtma yakunlanmagan bo‘lsa.
  - Matn `orderYandexRoute` (saytdagi `order.yandexRoute`) ARB’ga qo‘lda qo‘shildi. `tool/gen_l10n.py` ishga tushirilmadi:
    u saytdagi boshqa matn o‘zgarishlarini ham ilovaga olib kelardi.

| ID | Ekran | Dizayn aniqligi | Sabab |
|---|---|---|---|
| A-46 | I02 | Afzalliklar kartasi `min(300, 82%)` (dizaynda 236 px) | Saytdagidek (W-47); foydalanuvchi talabi |
| A-47 | I02 | «Mashhur brendlar» 8 tasi 4×2, katak 48 px | Saytdagidek (W-52) |
| A-48 | S13 | Foto ramkani to‘ldiradi (cover, oq fon, chegara), nuqtalarsiz | Saytdagidek (W-59) |
| A-49 | S15 | Miqdor va narx rasm ostidan butun kenglikda | Saytdagidek (W-53) |
| A-50 | S19 | Kod va uning yozuvi markazda | Saytdagidek (W-49) |
| A-51 | S21b | SMS kod kataklari markazda | Saytdagidek (W-55) |
| A-52 | S19, S20, S24 | «Yandex’da yo‘l» (olib ketish, dizaynda yo‘q) | Saytdagidek (W-57, W-60) |

Testlar:
- `test/site_parity_test.dart` (yangi, 9 ta):
  - Yandex havolasi;
  - tasma kengligi (360, 390, 430 px);
  - brendlar 4×2, «Прокладки» 360 px da bir qatorda;
  - S13 — foto bilan va fotosiz;
  - S15 — miqdor va narx;
  - S19 — kod markazda, havola olib ketishda bor, yetkazishda yo‘q;
  - S20, S24 — havola (yakunlangan buyurtmada yo‘q);
  - S21b — kataklar markazda (360, 430 px).
- Goldenlar yangilandi: I02, S15, S19, S24, M7 (S20 ustida). Farqlar ko‘rib chiqildi — faqat shu o‘zgarishlar.
- Ko‘rinish 360 px da vaqtinchalik test bilan tekshirildi (S13 — haqiqiy mahsulot fotosi bilan).
- Natijalar: `flutter analyze` toza; `flutter test` 471/471.

Ochiq:
- S29 «Yo‘nalish olish» ilovada Google Maps bo‘lib qoldi (saytda W-58 — Yandex).
- Mahsulot kartasida foto kulrang fonda (`contain`), saytda — oq fonda (W-45). Ikkalasi foydalanuvchi tanlovisiz o‘zgartirilmadi.
