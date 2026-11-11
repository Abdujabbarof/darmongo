# DarmonGo — serverga joylash (darmongo.uz, UzCloud)

Tizim bitta serverda Docker’da ishlaydi: PostgreSQL, API (Go), sayt + admin (Next.js) va Caddy (HTTPS).
Tashqariga faqat 80 va 443 portlar ochiq; baza ichki tarmoqda. Go API tashqaridan faqat `/api/v1/*` va `/healthz` yo‘llarida (mobil ilova uchun, BE-38).

## 1. DNS (UzCloud domen paneli)
| Turi | Nomi | Qiymati |
|---|---|---|
| A | `@` (darmongo.uz) | server IP manzili |
| A | `www` | server IP manzili |

## 2. Serverni tayyorlash (bir marta, serverda root sifatida)
```bash
apt-get update && apt-get install -y git
git clone git@github.com:Abdujabbarof/darmongo.git /opt/darmongo   # deploy kalit bilan
bash /opt/darmongo/deploy/setup-server.sh
```
Skript `.env.prod` ni tasodifiy parollar bilan yaratadi va admin parollarini ekranga chiqaradi.

Mobil ilova (`app/`) serverga kerak emas. Docker faqat `backend/` va `web/` papkalarini yig‘adi, shuning uchun `app/` tasvirlarga kirmaydi.
Uni server diskiga umuman yuklamaslik uchun (ixtiyoriy, serverda bir marta):
```bash
cd /opt/darmongo && git sparse-checkout set --no-cone '/*' '!/app/'
```

## 3. Yangilash (qo‘lda)
```bash
cd /opt/darmongo && git pull && docker compose -f docker-compose.prod.yml --env-file .env.prod up -d --build
```

## Foydali buyruqlar (serverda, `/opt/darmongo` papkasida)
| Vazifa | Buyruq |
|---|---|
| Holat | `docker compose -f docker-compose.prod.yml --env-file .env.prod ps` |
| Loglar | `docker compose -f docker-compose.prod.yml --env-file .env.prod logs -f --tail 100 api web` |
| Admin parolini almashtirish | `.env.prod` da `ADMIN_PASSWORD` ni o‘zgartirib, yuqoridagi «yangilash» buyrug‘i — API ishga tushganda parolni yangilaydi |
| Baza nusxasi | `docker compose -f docker-compose.prod.yml --env-file .env.prod exec -T db pg_dump -U darmongo darmongo > backup.sql` |

## Xavfsizlik
- `APP_ENV=production` da API demo `JWT_SECRET` yoki qisqa/demo parollar bilan **ishga tushmaydi** (BE-37).
- `.env.prod` git’ga kirmaydi (`.gitignore`). Swagger tashqaridan ochiq emas; API faqat `/api/v1/*` va `/healthz` orqali.
- Demo cheklovlari saqlanadi: SMS kodi `1111`, onlayn to‘lov simulyatsiya — haqiqiy mijozlar uchun SMS va to‘lov xizmatlari ulanishi kerak.

## Server nginx’da bo‘lsa (Caddy o‘rniga)
Mobil ilova uchun xuddi shu yo‘llar nginx’da ochiladi (`server { … }` blokiga, `location /` dan oldin). `127.0.0.1:8080` — API konteyneri hostga
chiqarilgan port; boshqacha bo‘lsa, o‘shani yozing:
```nginx
location /api/v1/ {
    proxy_pass http://127.0.0.1:8080;
    proxy_set_header Host $host;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
    client_max_body_size 10m;
}
location = /healthz {
    proxy_pass http://127.0.0.1:8080;
}
```
Keyin: `nginx -t && systemctl reload nginx`. Tekshiruv: `curl https://darmongo.uz/healthz` — JSON qaytishi kerak (HTML emas).
