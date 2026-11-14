# DarmonGo mobil ilovasi — demo ssenariysi

Ilova `https://darmongo.uz` API’siga ulanadi (sayt bilan bitta baza). Demo’da onlayn to‘lov simulyatsiya qilinadi, buyurtmalar o‘zi
bosqichma-bosqich o‘tadi (avto-demo): qabul qilindi → ~3 soniyada yig‘ilmoqda → ~10 soniyada tayyor → yetkazishda 2 soniyadan keyin yo‘lda →
~60 soniyada yetkazildi. Olib ketish buyurtmasi «Tayyor» holatida 24 soat saqlanadi.
Tezlikni admin panelda o‘zgartirish mumkin: **Sozlamalar → «Avto-demo»** — «Buyurtma tayyor bo‘lish vaqti» (standart 10 s) va «Kuryer yo‘li»
(standart 60 s), 5–3600 soniya. «Yig‘ilmoqda» — tayyor bo‘lish vaqtining 1/3 qismida; saqlangach darhol ishlaydi.

## 1. O‘rnatish

**Android** (8.0 va yuqori):
1. `app/build/app/outputs/flutter-apk/app-release.apk` faylini telefonga yuboring (Telegram, kabel yoki Google Drive).
2. Telefonda faylni oching → «Noma’lum manbalardan o‘rnatish»ga ruxsat bering → «O‘rnatish».
3. APK demo uchun debug kaliti bilan imzolangan (APP_TZ §10). Google Play uchun alohida release kaliti kerak bo‘ladi.
   Play Protect «xavfli ilova» desa: «Batafsil» → «Baribir o‘rnatish».

**Lokal sinov — telefon Mac’dagi serverga Wi‑Fi orqali ulanadi** (darmongo.uz yangilanmaguncha):
1. Mac va telefon bitta Wi‑Fi tarmog‘ida bo‘lsin, Mac uyquga ketmasin (qopqog‘ini yopmang). Mac terminalida, `~/Desktop/DarmonGo`
   papkasida: `docker compose up -d db api`.
2. Mac’ning tarmoqdagi manzili — Mac terminalida: `ipconfig getifaddr en0` (masalan, `192.168.100.111`). Telefon brauzerida
   `http://<manzil>:8080/healthz` ochilsa, `{"status":"ok",…}` chiqishi kerak — chiqmasa, telefon Mac’ni ko‘rmayapti (boshqa Wi‑Fi yoki
   mehmon tarmog‘i).
3. Mac terminalida, `~/Desktop/DarmonGo/app` papkasida: `flutter build apk --release --dart-define=API_BASE_URL=http://<manzil>:8080`.
   Manzil `http://` bo‘lgani uchun bu yig‘maga shifrlanmagan HTTP ruxsati o‘zi qo‘shiladi (`android/app/src/lanHttp/`);
   `https://darmongo.uz` bilan yig‘ilgan APK’da bu ruxsat yo‘q.
4. APK’ni telefonga o‘tkazib o‘rnating (yuqoridagi 2-qadam). Admin panel — Mac’da `http://localhost:3000/admin`.
   Mac’ning manzili o‘zgarsa (boshqa Wi‑Fi, router qayta yoqilgan) — APK’ni yangi manzil bilan qayta yig‘ing.

**iPhone** (iOS 17 yoki yangiroq; Mac va Xcode kerak — Xcode 27 iOS 16 va eskiroq qurilmalarga o‘rnata olmaydi; bepul Apple ID yetadi,
imzo 7 kun amal qiladi — uchrashuvdan 1–2 kun oldin qayta o‘rnating). Hozircha ilova Mac’dagi serverga Wi‑Fi orqali ulanadi: avval
yuqoridagi «Lokal sinov»ning 1–2-qadamlari (`docker compose up -d db api` va Mac manzili).
1. iPhone’ni Mac’ga kabel bilan ulang, iPhone’da «Ishonish» ni bosing. iPhone’da: Sozlamalar → Maxfiylik va xavfsizlik → Dasturchi rejimi → yoqing (qayta yuklanadi).
2. Mac terminalida, `~/Desktop/DarmonGo/app` papkasida: `open ios/Runner.xcworkspace`.
3. Xcode’da: chapda **Runner** → **Signing & Capabilities** → **Team**: Apple ID’ingizni qo‘shing (Add Account…) va tanlang.
   Bundle Identifier band deb chiqsa — oxiriga harf qo‘shing (masalan `uz.darmongo.app.demo`). Bu sozlama faqat shu Mac uchun —
   `ios/Runner.xcodeproj/project.pbxproj` dagi o‘zgarishni git’ga qo‘shmang.
4. Mac terminalida, `~/Desktop/DarmonGo/app` papkasida — yig‘ish va o‘rnatish:
   - `flutter build ios --release --dart-define=API_BASE_URL=http://<manzil>:8080`
   - `xcrun devicectl list devices` — iPhone’ning identifikatori (Identifier ustuni);
   - `xcrun devicectl device install app --device <identifikator> build/ios/iphoneos/Runner.app`
5. Birinchi ochilishda iPhone «Ishonchsiz dasturchi» desa: Sozlamalar → Umumiy → VPN va qurilma boshqaruvi → Apple ID’ingiz → «Ishonish».
6. Ilova serverga birinchi marta ulanayotganda iOS mahalliy tarmoqqa ruxsat so‘raydi → «Ruxsat berish». Rad etilgan bo‘lsa: Sozlamalar →
   Maxfiylik va xavfsizlik → Mahalliy tarmoq → DarmonGo → yoqing. HTTP manzilga ulanish `Info.plist` da ruxsat etilgan
   (`NSAllowsLocalNetworking`).
   Mac’ning manzili o‘zgarsa — 4-qadamni yangi manzil bilan qaytaring. darmongo.uz’da API ochilgach (jurnal §20) `API_BASE_URL=https://darmongo.uz`
   bilan yig‘ish mumkin.

## 2. Hisoblar

| Kim | Kirish | Qayerda |
|---|---|---|
| Mijoz | istalgan `+998 …` raqam, SMS kod **1111** (yangi raqamda shartlarga rozilik belgisi) | ilova yoki sayt |
| Administrator | `admin` / `DarmonGo2026!` | `https://darmongo.uz/admin` |
| Filial xodimi (DG-01) | `filial01` / `Filial2026!` | `https://darmongo.uz/admin` |

## 3. Namoyish (taxminan 10 daqiqa)

1. **Ochilish va bosh sahifa (I01, I02).** Yuqoridagi pill — «Filial yoki manzil» (M2): «Yunusobod (DG-01)» ni tanlang.
   Mahsulot kartalarida shu filialdagi mavjudlik ko‘rinadi.
2. **Katalog va qidiruv (S02–S04).** «Katalog» → «Og‘riq va isitma» → filtrlar (M6). Qidiruvda «para» → Paratsetamol, modda bo‘yicha natijalar.
3. **Mahsulot (S13, S14).** Paratsetamol → qadoq/blister rejimi, filialdagi qoldiq, «Qaysi filialda bor» → xarita.
4. **Olib ketish buyurtmasi (S15–S19).** «Savatga» → «Savat» → «Rasmiylashtirish» → kirish (yangi raqam, kod 1111, ism) →
   filial → «Filialda to‘lash» → «Buyurtmani tasdiqlash». S19 da 4 xonali **olish kodi**. Birinchi buyurtmadan keyin M9 —
   «Ruxsat berish» (ilova ichidagi bildirishnomalar uchun).
5. **Kuzatish (S20) va bildirishnomalar.** «Buyurtmani kuzatish» — holat o‘zi o‘zgaradi (10 soniyada «Tayyor»). Yuqoridagi qo‘ng‘iroqchada
   son paydo bo‘ladi; ilova ochiq turganda tizim bildirishnomasi ham chiqadi (30 soniyagacha kechikish bilan) — bosilsa buyurtma ochiladi.
6. **Yetkazish va onlayn to‘lov (S16–S18).** Yangi mahsulot → «Yetkazib berish» → manzil va xaritada nuqta → Payme (demo — darhol to‘langan) →
   S20 da kuryer filialdan uygacha ko‘chalar bo‘ylab chizilgan yo‘l ustida harakatlanadi (~1 daqiqa; yo‘l OSRM orqali — internet kerak,
   bo‘lmasa chiziqsiz). Kuryer buyurtmasida «Naqd» nofaol (D-54).
7. **Retseptli dori (D-57).** Azitromitsin 500 mg (Rx) savatda bo‘lsa yetkazish taqiqlanadi → «Olib ketishni tanlash» → e-retsept raqami (masalan `DMED-2026-0001`).
8. **1 bosishda sotib olish (M4, D-55).** Mahsulot sahifasida — tanlangan filialdan olib ketish, to‘lov filialda.
9. **Kabinet (I04).** Buyurtmalarim (S23: Faol / Yakunlangan / Bekor qilingan; «Qayta buyurtma»), tafsilot (S24), manzillar (S22b/S22c),
   sevimlilar (S25, «Hammasini savatga»), retseptlar (S26), cheklar (S27), bildirishnomalar (S27b), sozlamalar (S27c).
   Bekor qilish (M7) faqat «Qabul qilindi» holatida mumkin — standartda ≈3 soniya. Bekor qilishni ko‘rsatishdan oldin admin panelda
   Sozlamalar → «Avto-demo» → «Buyurtma tayyor bo‘lish vaqti» ni, masalan, **120** ga qo‘ying (bekor qilish uchun ≈40 soniya),
   namoyishdan keyin 10 ga qaytaring.
10. **Til (S27c).** «Русский» → butun ilova rus tilida, profil tili saqlanadi (SMS ham shu tilda). Qaytib «O‘zbekcha».
11. **Dorixonalar (S28, S29).** «Eng yaqini» (joylashuv ruxsati), «Tuman», xarita → filial sahifasi → «Shu filialni tanlash» →
    mahsulot sahifasidagi mavjudlik matni shu filial bo‘yicha o‘zgaradi; «Yo‘nalish olish» — Google Maps.
12. **Admin bilan birga.** Sayt admin panelida (A-ekranlar) buyurtma holatini qo‘lda o‘zgartiring — ilovada qo‘ng‘iroqcha soni va bildirishnoma
    30 soniya ichida keladi, ochiq buyurtma sahifasi yangilanadi.
13. **Internet yo‘q (I06).** Telefonda «Samolyot rejimi» → ilova «Internet yo‘q» ekrani, qayta ulansa — davom etadi.

## 4. Ma’lum cheklovlar (MVP)
- Push yo‘q (D-63): bildirishnoma faqat ilova ochiq turganda; yopiq ilovaga xabar kelmaydi.
- Aksiyalar, maqolalar, sharhlar, bonus, hamkorlik va vakansiyalar — MVP’da yo‘q (D-56).
- Mahsulot fotolari yo‘q — joy egallovchi bloklar.
- Fiskal chek havolasi kassa dasturi ulangach chiqadi («Tez orada»).
