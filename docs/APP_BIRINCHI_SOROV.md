# Claude Code’ga so‘rov — mobil ilova

`~/Desktop/darmongo` papkasida Claude Code’ni ishga tushirib, quyidagi matnni to‘liq nusxalab yuboring:

---

Veb-sayt tugadi, endi mobil ilovaga o‘tamiz.

1. `docs/APP_TZ.md` ni to‘liq o‘qi; `design/app/` va `design/png/4_Mobil_390/` dagi ekranlarni ko‘rib chiq.
2. `docs/OZGARISHLAR_JURNALI.md` ga APP_TZ §0 dagi D-61, D-62, D-63, D-64 qarorlarini qo‘sh; `CLAUDE.md` ga «Mobil ilova (`app/`)» bo‘limini qo‘sh
   (topshiriq — `docs/APP_TZ.md`, xatti-harakat manbai — `web/`).
3. Ilova shu repozitoriyda, `app/` papkasida bo‘ladi (D-64). `.gitignore` ga Flutter yig‘ish papkalarini va `google-services.json` ni qo‘sh.
   Serverga joylashda `app/` kerak emas — joylash skripti butun papkani ko‘chirsa, `app/` ni chetlab o‘tsin.
4. `flutter doctor` ni ishga tushirib, nima yetishmasligini menga ayt (har bir buyruq qayerda bajarilishini yoz).
5. `deploy/Caddyfile` ni tekshir: Go API (`/api/v1/*`) tashqariga ochiqmi? Ochiq bo‘lmasa — yechimni taklif qil, mendan ruxsat so‘ra.
6. Push (APP_TZ §7.1): mantiqni menga qisqa ko‘rsatib tasdiqlat; Firebase loyihasini yaratishda meni qadamma-qadam yo‘naltir.
7. 1-bosqich rejasini qisqa ko‘rsat.

Men tasdiqlaganimdan keyin 1-bosqichni boshla. Har bir bosqich oxirida skrinshotlar va test natijalari bilan hisobot ber.
Dizaynda yoki saytda yo‘q yangi mantiq kerak bo‘lsa — avval mendan so‘ra.
