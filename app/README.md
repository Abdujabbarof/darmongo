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
- APK: `flutter build apk --release --dart-define=API_BASE_URL=https://darmongo.uz`.

## Tekshiruv (`app/` ichida)
| Buyruq | Nima |
|---|---|
| `flutter analyze` | lint |
| `flutter test` | birlik, vidjet, overflow (320–430 px, shrift 1,3, uz/ru) va golden testlar |
| `flutter test --update-goldens test/golden_test.dart` | golden’larni yangilash |
| `node tool/golden_report.mjs hisobot.png` | golden va dizaynni yonma-yon solishtirish |

## Matnlar va ikonkalar
- Matnlar saytdan: `python3 tool/gen_l10n.py` → `lib/l10n/app_{uz,ru}.arb` (`web/messages`, «admin» va «meta»siz) + ilovaga xos `tool/app_strings.json`; so‘ng `flutter gen-l10n`.
- Ikonkalar saytdan: `python3 tool/gen_icons.py` → `lib/core/widgets/icon_paths.dart`.
- Shriftlar: Outfit va Onest (OFL), `assets/fonts/`.

## Tuzilma
`lib/core` — API (dio, Bearer), sessiya, til, mavzu, umumiy vidjetlar; `lib/features/<nom>` — ekranlar va holat; `lib/router.dart` — 5 ta tab (har biri o‘z stekida).
