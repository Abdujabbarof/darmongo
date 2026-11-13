# DarmonGo — mobil ilova (Flutter)

Mijoz ilovasi, iOS + Android. Topshiriq — `docs/APP_TZ.md`; xatti-harakat manbai — tayyor sayt (`web/`).

## Ishga tushirish
Mac terminalida, `~/Desktop/darmongo` papkasida:

```bash
docker compose up -d db api          # lokal API :8080
cd app && flutter pub get
flutter run                           # emulyator yoki simulyator tanlanadi
```

- API manzili: `--dart-define=API_BASE_URL=…`. Berilmasa: Android emulyator — `http://10.0.2.2:8080`, iOS simulyator — `http://localhost:8080`.
- Haqiqiy telefon / demo: `flutter run --dart-define=API_BASE_URL=https://darmongo.uz` (serverda `/api/v1` ochiq bo‘lishi kerak — BE-38).
- Kuryer yo‘li (S20): `--dart-define=ROUTING_URL=…` (OSRM). Berilmasa — OSRM demo serveri, faqat sinov uchun (`deploy/README.md`).
- APK: `flutter build apk --release --dart-define=API_BASE_URL=https://darmongo.uz` → `build/app/outputs/flutter-apk/app-release.apk`
  (demo uchun debug kaliti bilan imzolanadi; Google Play uchun alohida release kaliti kerak). O‘rnatish va iPhone — `docs/APP_DEMO.md`.
- Telefonda lokal backend bilan (Wi‑Fi): `flutter build apk --release --dart-define=API_BASE_URL=http://<Mac manzili>:8080` —
  manzil `http://` bo‘lsa, release manifestiga shifrlanmagan HTTP ruxsati o‘zi qo‘shiladi (`build.gradle.kts` → `src/lanHttp/`).
  https yig‘masi o‘zgarmaydi. Batafsil — `docs/APP_DEMO.md` §1.
- Android: `compileSdk = 37` va core library desugaring yoqilgan — `flutter_local_notifications` talabi
  (SDK’da `platforms;android-37.0` bo‘lishi kerak). Emulyatorda debug yig‘ma 10–20 soniyada ochiladi (JIT), release — tez.

## Tekshiruv (`app/` ichida)
| Buyruq | Nima |
|---|---|
| `flutter analyze` | lint |
| `flutter test` | birlik, vidjet, overflow (320–430 px, shrift 1,3, uz/ru) va golden testlar. API javoblari — `test/fixtures/*.json` (lokal API seed’idan olingan; `test/helpers.dart` → `FakeApi`) |
| `flutter test --update-goldens test/golden_test.dart` | golden’larni yangilash |
| `node tool/golden_report.mjs hisobot.png [S13 S15 …]` | golden va dizaynni yonma-yon solishtirish (ekranlar berilmasa — hammasi) |
| `flutter test integration_test/purchase_test.dart -d emulator-5554` | integratsiya (xarid yo‘li 1–3): emulyator + lokal API (`docker compose up -d db api`) |
| `flutter test integration_test/cabinet_test.dart -d emulator-5554` | integratsiya (kabinet 4–6): bekor qilish, til, filial tanlash |
| `flutter drive --driver=test_driver/integration_test.dart --target=integration_test/purchase_test.dart -d emulator-5554` | xuddi shu, ekran rasmlari bilan → `build/integration_shots/` (`--target` — istalgan test fayli) |

## Matnlar va ikonkalar
- Matnlar saytdan: `python3 tool/gen_l10n.py` → `lib/l10n/app_{uz,ru}.arb` (`web/messages`, «admin» va «meta»siz) + ilovaga xos `tool/app_strings.json`; so‘ng `flutter gen-l10n`.
- Ikonkalar saytdan: `python3 tool/gen_icons.py` → `lib/core/widgets/icon_paths.dart`.
- Shriftlar: Outfit va Onest (OFL), `assets/fonts/`.
- Ilova ikonkasi va native ochilish ekrani: `bash tool/gen_brand.sh` — `assets/brand/` vektorlaridan PNG (`tool/gen_brand_png.mjs`, Playwright),
  so‘ng `flutter_launcher_icons` va `flutter_native_splash` (sozlamasi `pubspec.yaml` da) va `tool/tag_srgb.py` (iOS rang profili yo‘q
  PNG’ni Display P3 deb o‘qiydi — sRGB belgisi qo‘yiladi). Skript paketlar keraksiz qayta yozadigan manifest, Info.plist va pbxproj’ni qaytaradi.

## Tuzilma
`lib/core` — API (dio, Bearer), sessiya, til, mavzu, umumiy vidjetlar; `lib/features/<nom>` — ekranlar va holat; `lib/router.dart` — 5 ta tab (har biri o‘z stekida).
Katalog sahifalari (`catalogRoutes()`) har bir tab ildiziga qo‘shiladi — sahifa ochilgan tabda qoladi. `features/catalog`: `query.dart` — sayt `apiProductQuery`/`parseFilters`
nusxasi, `catalog_data.dart` — so‘rovlar va provayderlar, `listing.dart` — ro‘yxat (filtrlar, saralash, «Yana…»), `filter_sheet.dart` — M6; `features/cart` — savat (`dg_cart`, sayt formati).

Xarid yo‘li (3-bosqich): `features/product` — S13, S14, M4; `features/cart/cart_screen.dart` — S15 (narx faqat `POST /checkout/quote`);
`features/checkout` — S16/S17 (`checkout_method_screen.dart`), S18 (`payment_screen.dart`), qoralama va so‘rovlar (`checkout_data.dart`), `CheckoutGuard`;
`features/order` — S19, S20 (har 10 soniyada yangilanadi), M7; `features/auth` — S21–S21c (`push<bool>('/login')` — kirilsa `true`).
Tablar S13 va S16–S19 da yashirin (`hidesTabs`), S15 — savat tabining ildizi.

Kabinet (4-bosqich): `features/account` — I04 sonlari, S22–S27c (`account_data.dart` — so‘rovlar va provayderlar, `account_widgets.dart` — umumiy
kartalar va ro‘yxat); `features/branch/pharmacies_screen.dart` — S28, S29; `features/notify` — ilova ichidagi bildirishnomalar (D-63):
`notify_watcher.dart` (kirgan mijozda `GET /notifications` har 30 soniyada va ilova qayta ochilganda, yangi xabar → lokal bildirishnoma, bosilsa S20/S24),
`permission_sheet.dart` — M9 (birinchi buyurtmadan keyin bir marta), `local_notifications.dart` — `flutter_local_notifications` (testlarda `FakeNotifier`).
S27b (`/notifications`) — tablarsiz alohida stek.
