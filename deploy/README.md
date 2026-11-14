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
Server oldida nginx turgan bo‘lsa (hozirgi darmongo.uz), Caddy ishga tushirilmaydi — «Server nginx’da bo‘lsa» bo‘limidagi buyruqlar ishlatiladi.

## Kuryer yo‘li — marshrut xizmati (OSRM)
Sayt va ilova S20 da kuryer yo‘lini ko‘chalar bo‘ylab chizadi (jurnal §26). Standart — OSRM demo serveri (`https://router.project-osrm.org`):
**faqat sinov uchun** (soniyasiga 1 so‘rov, kafolatsiz; filial va mijoz manzili koordinatalari shu serverga boradi). Haqiqiy mijozlar uchun —
o‘zimizning OSRM (serverda, bir marta; xotira ≈2 GB):
```bash
mkdir -p /opt/osrm && cd /opt/osrm
wget https://download.geofabrik.de/asia/uzbekistan-latest.osm.pbf
IMG=ghcr.io/project-osrm/osrm-backend:v5.27.1
docker run --rm -t -v /opt/osrm:/data $IMG osrm-extract -p /opt/car.lua /data/uzbekistan-latest.osm.pbf
docker run --rm -t -v /opt/osrm:/data $IMG osrm-partition /data/uzbekistan-latest.osrm
docker run --rm -t -v /opt/osrm:/data $IMG osrm-customize /data/uzbekistan-latest.osrm
# compose tarmog‘iga ulab ishga tushirish (tarmoq nomi — `docker network ls`, odatda darmongo_default)
docker run -d --restart unless-stopped --name osrm --network darmongo_default -v /opt/osrm:/data:ro $IMG osrm-routed --algorithm mld /data/uzbekistan-latest.osrm
```
So‘ng `.env.prod` da `ROUTING_URL=http://osrm:5000` va «yangilash» buyrug‘i (sayt marshrutni server orqali so‘raydi — brauzer OSRM’ni ko‘rmaydi).
Mobil ilova OSRM’ga telefondan murojaat qiladi: `--dart-define=ROUTING_URL=…` bilan yig‘iladi — buning uchun OSRM tashqaridan ochilishi kerak
(masalan, Caddy’da `handle_path /osrm/* { reverse_proxy osrm:5000 }` va `ROUTING_URL=https://darmongo.uz/osrm`).
Xarita yozuvida «OpenStreetMap, OSRM» ko‘rsatiladi. Xarita yangilanishi: `.pbf` ni qayta yuklab, yuqoridagi uch qadam va `docker restart osrm`.

## Foydali buyruqlar (serverda, `/opt/darmongo` papkasida)
| Vazifa | Buyruq |
|---|---|
| Holat | `docker compose -f docker-compose.prod.yml --env-file .env.prod ps` |
| Loglar | `docker compose -f docker-compose.prod.yml --env-file .env.prod logs -f --tail 100 api web` |
| Admin parolini almashtirish | `.env.prod` da `ADMIN_PASSWORD` ni o‘zgartirib, yuqoridagi «yangilash» buyrug‘i — API ishga tushganda parolni yangilaydi |
| Baza nusxasi | `docker compose -f docker-compose.prod.yml --env-file .env.prod exec -T db pg_dump -U darmongo darmongo > backup.sql` |

Server nginx’da bo‘lsa, bu buyruqlarga `-f docker-compose.server.yml` ham qo‘shiladi (pastdagi `dc` funksiyasi).

## Xavfsizlik
- `APP_ENV=production` da API demo `JWT_SECRET` yoki qisqa/demo parollar bilan **ishga tushmaydi** (BE-37).
- `.env.prod` git’ga kirmaydi (`.gitignore`). Swagger tashqaridan ochiq emas; API faqat `/api/v1/*` va `/healthz` orqali.
- Demo cheklovlari saqlanadi: SMS kodi `1111`, onlayn to‘lov simulyatsiya — haqiqiy mijozlar uchun SMS va to‘lov xizmatlari ulanishi kerak.

## Server nginx’da bo‘lsa (Caddy o‘rniga) — hozirgi darmongo.uz
darmongo.uz serverida 80/443 portlarni host nginx egallagan (serverda boshqa saytlar ham bor), shuning uchun Caddy ishga tushirilmaydi.
Konteyner portlari faqat server ichida ochiladi — `docker-compose.server.yml` (serverning o‘zida, git’da yo‘q):
```yaml
services:
  web:
    ports:
      - "127.0.0.1:3100:3000"
  api:
    ports:
      - "127.0.0.1:3101:8080"
```
nginx: sayt sozlamasi — `/etc/nginx/sites-available/darmongo.uz` (`location /` → `127.0.0.1:3100`). Mobil ilova yo‘llari alohida faylda —
`/etc/nginx/snippets/darmongo-api.conf`; u `location / {` dan oldingi `include snippets/darmongo-api.conf;` qatori bilan ulangan:
```nginx
location /api/v1/ {
    proxy_pass http://127.0.0.1:3101;
    proxy_http_version 1.1;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
}
location = /healthz {
    proxy_pass http://127.0.0.1:3101;
}
```
nginx fayllari o‘zgarsa: `sudo nginx -t && sudo systemctl reload nginx`.

Yangilash (serverda, `/opt/darmongo` papkasida). Caddy ishga tushmasligi uchun xizmatlar aniq ko‘rsatiladi:
```bash
dc() { sudo docker compose -f docker-compose.prod.yml -f docker-compose.server.yml --env-file .env.prod "$@"; }
sudo docker exec darmongo-db-1 pg_dump -U darmongo darmongo > ~/darmongo_backup_$(date +%F).sql
sudo git pull --ff-only
dc build api web && dc up -d db api web
```
Repo yopiq (private). Serverda GitHub kirish huquqi bo‘lmasa, kod Mac’dan bitta faylda yuboriladi: Mac’da
`git bundle create darmongo.bundle <serverdagi_commit>..main`, `scp` bilan serverga, so‘ng serverda `git pull` o‘rniga
`sudo git bundle verify ~/darmongo.bundle && sudo git pull --ff-only ~/darmongo.bundle main`.

Tekshiruv: `curl https://darmongo.uz/healthz` va `curl https://darmongo.uz/api/v1/settings/public` — JSON qaytishi kerak (HTML emas).
