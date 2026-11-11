# DarmonGo — mobil ilova (Flutter): texnik topshiriq

Versiya 1.2 · 11.11.2026 · Asos: dizayn v3.2 (`design/png/4_Mobil_390/`, `design/app/`), backend API v0.2.2, tayyor veb-sayt (`web/`),
qarorlar D-01…D-60 va veb aniqliklari W-01…W-41 (`docs/OZGARISHLAR_JURNALI.md`).

## 0. Yangi qarorlar (jurnalga yoziladi)
| ID | Qaror | Holat |
|---|---|---|
| D-61 | Mobil ilova — **mijoz ilovasi** (kuryer ilovasi keyin). Qamrov: saytning barcha mobil ekranlari, **S05 (alifbo bo‘yicha dorilar) dan tashqari**; D-56 dagi yashirin bo‘limlar ilovada ham yo‘q | Tasdiqlangan (10.11) |
| D-62 | Flutter, bitta kod — iOS va Android. Faqat telefon, portret. API’ga to‘g‘ridan-to‘g‘ri `Authorization: Bearer` bilan; token — telefonning himoyalangan xotirasida | Tasdiqlangan (D-34, D-41 davomi) |
| D-63 | Bildirishnomalar: **Android’da haqiqiy push** (Firebase Cloud Messaging). iOS’da hozircha ilova ichidagi ro‘yxat (S27b) va lokal bildirishnoma — Apple Developer hisobi olingach APNs qo‘shiladi (D-49) | Tasdiqlangan (10.11) |
| D-64 | Kod joylashuvi: **bitta repozitoriy**; ilova — ish maydonidagi alohida `app/` papkasida (`backend/` va `web/` yonida). Keyin kerak bo‘lsa, `app/` tarixi bilan birga alohida repozitoriyga ajratiladi | Tasdiqlangan (11.11) |

## 1. Doira
**Kiradi:** S01–S04, S06–S29 (S21b, S21c, S22b, S22c, S27b, S27c bilan), S32 (S03 shablonida), S37 (ro‘yxat va sahifa), S38, S40, S40b;
oynalar M2, M4, M5, M6, M7, M9; ilovaga xos I01–I08 (`design/app/`).
**Kirmaydi:** S05; S39 (404 — ilovada «topilmadi» holati S40 orqali); M1 (o‘rnida «Katalog» tabi); sayt header va footeri; admin panel; D-56 bo‘limlari.

## 2. Texnologiyalar
- Flutter (barqaror kanal), Dart, `flutter_lints`.
- `flutter_riverpod` (holat), `go_router` (marshrutlar, har tab o‘z stekida), `dio` (HTTP), `freezed` + `json_serializable` (modellar).
- `flutter_secure_storage` (token), `shared_preferences` (savat, tanlangan filial, til, ko‘rinish).
- `flutter_map` + `latlong2` (OpenStreetMap, kalitsiz), `geolocator` (joylashuv).
- `firebase_core`, `firebase_messaging` (Android push, D-63), `flutter_local_notifications`, `connectivity_plus`, `url_launcher`, `package_info_plus`, `flutter_svg`.
- `flutter_localizations` + ARB (uz, ru). Shriftlar ilova ichida: **Outfit** (lotin) va **Onest** (kirill, W-01).
- `flutter_launcher_icons`, `flutter_native_splash` — belgi va ochilish ekrani `assets/brand/` dan.
Qo‘shimcha paket kerak bo‘lsa — sababini ayting.

## 3. Arxitektura
```
app/
  lib/
    main.dart, app.dart          — ishga tushirish, mavzu, router
    core/                        — api (dio, xatolar), auth, storage, i18n, theme, widgets (umumiy UI)
    features/<nom>/              — data (API, modellar), state (providerlar), ui (ekranlar, vidjetlar)
  assets/fonts, assets/brand
  test/, integration_test/
```
- **API manzili** — `--dart-define=API_BASE_URL=…`. Ishlab chiqishda: Android emulyator `http://10.0.2.2:8080`, iOS simulyator `http://localhost:8080`.
  Demo va haqiqiy telefon: **`https://darmongo.uz`**.
- **1-bosqichdagi vazifa:** serverda Go API tashqariga ochiqmi — `deploy/Caddyfile` ni tekshiring. Ochiq bo‘lmasa, `/api/v1/*` va `/healthz` ni
  `api:8080` ga yo‘naltirishni taklif qiling va **foydalanuvchi ruxsati bilan** qo‘shing (jurnalga BE-38 sifatida). Ilova BFF cookie’laridan foydalanmaydi.
- **Auth:** `POST /auth/otp/verify` javobidagi token — secure storage’da; har so‘rovga `Authorization: Bearer`. `401` → token o‘chiriladi, kirish ekrani, so‘ng qaytish.
- **Holat:** savat va tanlangan filial — `shared_preferences` (sayt mantig‘i bilan bir xil); buyurtma kaliti (`Idempotency-Key`) — har urinishga UUID,
  qayta urinishda o‘sha kalit.
- **Xatti-harakat manbai — tayyor sayt:** `web/` kodi, `web/tests/` va jurnaldagi W-01…W-41. Ilova mantiqan sayt bilan bir xil ishlashi kerak.

## 4. Navigatsiya
Pastki 5 ta tab (har biri o‘z stekini saqlaydi): **Bosh sahifa · Katalog · Savat · Sevimlilar · Profil**.
Amal paneli bor ekranlarda (S13, S15–S18) va rasmiylashtirish oqimida pastki tablar ko‘rinmaydi (I03).

| Tab / oqim | Ekranlar | API (hammasi `/api/v1`) |
|---|---|---|
| Ochilish | I01 → til (qurilma tili: ru bo‘lsa ru, aks holda uz), `GET /settings/public`, token bo‘lsa `GET /me` | |
| Bosh sahifa | I02 qobig‘i + S01 mazmuni; qo‘ng‘iroqcha → S27b; qidiruv → S04; filial paneli → M2 (I08 — ruxsat yo‘q holati) | `GET /home`, `GET /search/suggest`, `GET /branches`, `GET /geo/check` |
| Katalog | S02 (akkordeon, W-16) → S03 + M6; S32; ma’lumotnomalar S06–S12 (S02 pastidagi «Brendlar», «Ishlab chiqaruvchilar», «Dori shakllari», «Moddalar» havolalari) | `GET /categories`, `GET /products`, `GET /brands…`, `GET /manufacturers…`, `GET /forms`, `GET /substances…` |
| Mahsulot | S13 (I03 qobig‘i), S14, M4, M5 | `GET /products/{id}`, `GET /products/{id}/availability`, `PUT/DELETE /me/favorites/{id}`, `POST /orders` |
| Savat | S15 → S16/S17 → S18 → S19 → S20; S40b holatlari | `GET /products?ids=`, `POST /checkout/quote`, `GET /me/addresses`, `POST /orders`, `GET /orders/{id}` |
| Sevimlilar | S25 (mehmon — kirish taklifi) | `GET /me/favorites` |
| Profil | I04 / I04b (mehmon); S21–S21c; S22 (tahrirlash), S22b, S22c, S23, S24 + M7, S26, S27, S27b, S27c; S28, S29; I05 → S37; S38 | `docs/API_FIGMA.md` bo‘yicha |
| Holatlar | I06 (internet yo‘q), I07 (yangilash — backend tayyor bo‘lgach), S40, S40b | |

## 5. Dizayn
- **Manba:** `design/png/4_Mobil_390/` va `design/svg/4_Mobil_390/` (sayt mobil freymlari), `design/app/` (I01–I08), o‘lcham va matnlar — `design/source/*.py`
  (`screens_app.py` — ilova qobig‘i). Tokenlar — `docs/BREND_TOKENLARI.md`; ularni `ThemeData` va kengaytmalarga o‘tkazing.
- **Sayt freymidan farq:** yuqoridagi sayt headeri (menyu belgisi, telefon) va footer olib tashlanadi; o‘rnida I02 (bosh sahifa paneli) yoki I03 (orqaga + sarlavha).
  «Pastki menyu» — ilovaning tablari. Footerdagi havolalar — Profil → «Yordam» bo‘limida (I04, I05).
- **Moslashuvchanlik:** kenglik 320–430, balandlik 568–932 (mantiqiy piksel); tizim shrift o‘lchami 1,3 gacha — ustma-ust tushish va kesilish yo‘q.
  Xavfsiz hududlar (kamera o‘yig‘i, uy chizig‘i) hisobga olinadi. Qorong‘i rejim yo‘q.
- **Platforma odatlari:** orqaga surish (iOS) va tizim «orqaga» tugmasi (Android), ro‘yxatlarda pastga tortib yangilash, oynalar — pastdan varaq,
  M5 — pastki xabar (4 soniya), klaviatura ochilganda maydon ko‘rinib turadi, bosiladigan joy kamida 44 px.

## 6. Mantiq — sayt bilan bir xil (asosiylari)
- **D-60:** joylashuv avtomatik so‘ralmaydi; standart DG-01, panelda «Filialni tanlang»; M2 dagi «Joylashuvimni aniqlash» bosilganda tizim ruxsati so‘raladi;
  rad etilsa — I08 («Sozlamalarni ochish» + ro‘yxatdan tanlash).
- Mahsulot kartasi mavjudligi (W-10), yurak mehmonda kirishga olib boradi; «1 bosishda» (D-55, W-21); S04 (W-12); S06/S11 «Barchasi» (W-14).
- Savat va hisob-kitob faqat `POST /checkout/quote` dan (9-bo‘lim texnik qarorlari); to‘lov usullari `payment_methods` dan (D-54); Rx — faqat olib ketish (D-57);
  onlayn to‘lov — simulyatsiya; S20 va S24 har 10 soniyada yangilanadi; bekor qilish (W-18); qayta buyurtma; S26 «Dorini savatga» (10-bo‘lim).
- Til: `PATCH /me {lang}` va ilova tili birga o‘zgaradi. Rus tilidagi nomlar: `name_ru`, shakl va mamlakat lug‘ati — `web/lib/labels.ts` dan ko‘chiriladi.
- Yashirin joylar: W-02, W-03, W-07, W-08, W-13, W-19, W-20, W-30 — ilovada ham shunday.
- Xato kodlari → UI: `docs/WEB_TZ.md` §10 jadvali.

## 7. Ilovaga xos
- **Aloqa:** ishga tushganda internet yo‘q — I06; ish paytida uzilsa — tepada «Aloqa uzildi» xabari, so‘rovlar qayta uriniladi. Oflayn rejim yo‘q.
- **Bildirishnomalar (D-63)** — §7.1. Ruxsat **birinchi buyurtmadan keyin** (S19) M9 orqali so‘raladi, ilova ochilishida emas.
- **Tashqi amallar:** `tel:` (yordam raqami), xarita yo‘nalishi (W-31), sahifani ulashish yo‘q.
- **I07:** backend eng kichik versiyani qaytarmaguncha ko‘rsatilmaydi (kod tayyor, o‘chirilgan holda).
- Profil pastida ilova versiyasi (`package_info_plus`).

### 7.1. Push bildirishnomalar (D-63)
**Yangi funksiya — amalga oshirishdan oldin quyidagi mantiqni foydalanuvchi bilan tasdiqlang.**

Android — Firebase Cloud Messaging (FCM):
- **Qachon:** buyurtma holati o‘zgarib, mijozga bildirishnoma yozilgan har safar (tasdiqlandi, tayyor, yo‘lda, topshirildi, bekor qilindi va h.k.).
  Sarlavha va matn — S27b dagi bildirishnoma bilan bir xil, mijoz tilida (uz/ru). Reklama pushlari yo‘q.
- **Kimga:** shu mijozning ro‘yxatdan o‘tgan Android qurilmalariga; sozlamalarda push o‘chiq bo‘lsa (`notify_push`, S27c) — yuborilmaydi.
- **Ilova:** `google-services.json` → `app/android/app/`. Token olinganda va yangilanganda `POST /devices {platform: "android", token}`; chiqishda token o‘chiriladi.
  Ilova ochiq bo‘lsa — xabar lokal bildirishnoma bo‘lib chiqadi, ro‘yxat va qo‘ng‘iroqchadagi son yangilanadi; fonda yoki yopiq bo‘lsa — tizim bildirishnomasi.
  Bosilganda buyurtma ochiladi (`data.order_id`): yetkazish yo‘lda bo‘lsa S20, aks holda S24.
- **Backend (BE-39):** FCM HTTP v1 (servis hisobi kaliti, OAuth 2.0). Yuborish holat o‘zgarishini to‘xtatmaydi (fonda, xato — logga);
  FCM «token yaroqsiz» desa — token o‘chiriladi; Firebase kaliti sozlanmagan bo‘lsa — push o‘chiq, tizim odatdagidek ishlaydi.
  `POST /devices` javobidagi `push_enabled` haqiqiy holatni qaytaradi.
- **BE-40:** `DELETE /devices` (token bo‘yicha) — chiqishda; backend’da bo‘lmasa qo‘shiladi.
- **Sirlar:** servis hisobi kaliti (JSON) faqat serverda (`.env.prod` yoki maxfiy fayl), **repozitoriyga qo‘shilmaydi**. `google-services.json` ochiq repozitoriyga qo‘yilmaydi.
- **Cheklov:** Google xizmatlari yo‘q Android telefonlarda FCM ishlamaydi — ularda ilova ichidagi bildirishnoma.

iOS: hozircha APNs yo‘q (D-49) — ilova ichidagi ro‘yxat va lokal bildirishnoma (ilova ochiq bo‘lganda yoki holat yangilanganda).
Kod shunday tuziladiki, Apple Developer hisobi olingach faqat sozlama qo‘shiladi.

Foydalanuvchi bajaradigan ishlar (qadamma-qadam ayting): Firebase konsolida loyiha → Android ilova (`uz.darmongo.app`) → `google-services.json`;
«Service accounts» → yangi maxfiy kalit → serverga joylash. Tekshiruv: haqiqiy Android telefon yoki Google Play’li emulyator —
ilova yopiq holatda admin buyurtma holatini o‘zgartiradi → push keladi → bosilganda buyurtma ochiladi.

## 8. Matnlar
ARB fayllar `web/messages/uz.json` va `ru.json` dan olinadi (matnlar sayt bilan bir xil), ilovaga xos matnlar — `design/source/screens_app.py` dan.
Narx, sana, tutuq belgilari — `docs/WEB_TZ.md` §7.

## 9. Testlar
- Birlik: formatlar, savat, quote xatolarini talqin qilish.
- Vidjet: asosiy komponentlar; 320, 360, 390, 430 kenglik va shrift 1,3 da «overflow» yo‘q.
- Golden: I01–I08 va S01, S03, S13, S15, S18, S20, S22 — 390×844 da dizayn bilan yonma-yon hisobot.
- Integratsiya (`integration_test`, Android emulyator, lokal backend): (1) mehmon → savat → kirish → olib ketish → olish kodi; (2) yetkazish, onlayn → kuzatish;
  (3) Rx → yetkazish taqiqlanadi → olib ketish; (4) bekor qilish; (5) til uz ↔ ru; (6) filial tanlovi mavjudlik matniga ta’sir qiladi.

## 10. Yig‘ish va demo
- Ilova nomi **DarmonGo**, identifikator **`uz.darmongo.app`**. Android 8+ (API 26), iOS 15+.
- Android: `flutter build apk --release --dart-define=API_BASE_URL=https://darmongo.uz` (demo uchun debug imzosi yetadi) → APK telefonlarga o‘rnatiladi.
- iOS: Xcode’da bepul Apple ID bilan imzolash, iPhone’ga o‘rnatish; **imzo 7 kun** — uchrashuvdan 1–2 kun oldin qayta o‘rnatiladi (D-49).
- 1-bosqich boshida `flutter doctor` natijasini ko‘rsating; Flutter, Xcode, Android SDK yoki CocoaPods yetishmasa — foydalanuvchiga qadamma-qadam ayting.

## 11. Bosqichlar
| № | Bosqich | Mazmun | Tayyorlik |
|---|---|---|---|
| 1 | Poydevor | Loyiha, mavzu va shriftlar, ARB, API mijozi, token, qobiq (I02, I03, tablar), I01, I06, M2 + I08, I04b, I05 + S37, S38; server API yo‘li | Emulyator va simulyatorda ochiladi, til va filial almashadi |
| 2 | Katalog | S01–S04, S06–S12, S32, M6, S40 | Filtrlar API bilan; 4 kenglikda buzilishsiz |
| 3 | Xarid yo‘li | S13–S20, M4, M5, S40b | Integratsiya 1–3 o‘tadi |
| 4 | Kirish va kabinet | S21–S27c, S28, S29, M7, M9, I04; iOS va umumiy lokal bildirishnoma | Integratsiya 4–6 o‘tadi |
| 5 | Push (Android) | Firebase sozlamasi, ilovada FCM, backend BE-39 va BE-40, serverga kalit | Yopiq ilovaga push keladi, bosilganda buyurtma ochiladi |
| 6 | Yakun | Testlar, belgi va ochilish ekrani, APK va iPhone’ga o‘rnatish, demo ssenariysi | APK tayyor; iPhone’da ishlaydi; hisobot |

## 12. Ochiq masalalar
- iOS push — Apple Developer hisobi olingach (APNs kaliti).
- I07 uchun eng kichik versiya (`GET /settings/public` ga maydon) — keyin.
- Kuryer ilovasi — alohida topshiriq (dizayn yo‘q).
- P-02 — logotip rangi.
