#!/usr/bin/env bash
# DarmonGo — Ubuntu serverni bir marta tayyorlash (root sifatida, serverda):
#   bash /opt/darmongo/deploy/setup-server.sh
# Docker o‘rnatadi, xavfsizlik devori (22, 80, 443), .env.prod (tasodifiy maxfiy qiymatlar) va tizimni ishga tushiradi.
set -euo pipefail
cd "$(dirname "$0")/.."

if ! command -v docker >/dev/null 2>&1; then
  echo "==> Docker o‘rnatilmoqda"
  curl -fsSL https://get.docker.com | sh
fi
systemctl enable --now docker

if command -v ufw >/dev/null 2>&1; then
  echo "==> Xavfsizlik devori: SSH, 80, 443"
  ufw allow OpenSSH >/dev/null
  ufw allow 80/tcp >/dev/null
  ufw allow 443 >/dev/null
  ufw --force enable >/dev/null
fi

if [ ! -f .env.prod ]; then
  echo "==> .env.prod yaratilmoqda (maxfiy qiymatlar tasodifiy)"
  gen() { openssl rand -base64 36 | tr -d '/+=' | cut -c1-"$1"; }
  ADMIN_PW="$(gen 20)"
  STAFF_PW="$(gen 20)"
  cat > .env.prod <<ENV
DOMAIN=${DOMAIN:-darmongo.uz}
ACME_EMAIL=${ACME_EMAIL:-admin@darmongo.uz}
POSTGRES_PASSWORD=$(gen 32)
JWT_SECRET=$(gen 48)
ADMIN_PASSWORD=${ADMIN_PW}
STAFF_PASSWORD=${STAFF_PW}
ENV
  chmod 600 .env.prod
  echo "   Admin panel parollari (.env.prod ichida ham saqlangan):"
  echo "   admin    / ${ADMIN_PW}"
  echo "   filial01 / ${STAFF_PW}"
fi

echo "==> Tizim yig‘ilmoqda va ishga tushirilmoqda (birinchi marta 5–10 daqiqa)"
docker compose -f docker-compose.prod.yml --env-file .env.prod up -d --build
docker image prune -f >/dev/null
docker compose -f docker-compose.prod.yml --env-file .env.prod ps
