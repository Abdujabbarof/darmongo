# DarmonGo — ish maydoni (Claude Code uchun)

| Papka | Mazmuni |
|---|---|
| `CLAUDE.md` | Claude Code har safar avtomatik o‘qiydigan loyiha konteksti |
| `backend/` | Go API v0.2.1 |
| `web/` | Veb-sayt va admin panel — Claude Code yaratadi |
| `design/` | Dizayn v3.2: `png/` — ko‘rinish, `svg/` — vektor, `source/` — aniq o‘lchamlar va matnlar |
| `assets/brand/` | Logotip va favicon |
| `docs/` | Topshiriq (`WEB_TZ.md`), ekran → API (`API_FIGMA.md`), qarorlar va o‘zgarishlar jurnali, birinchi so‘rov matni |
| `docker-compose.yml` | Baza, API va sayt — bitta buyruq bilan |

## Ishga tushirish
**Mac terminalida**, shu papkada:

```bash
docker compose up --build db api
```

`web/` yaratilgandan keyin hammasi birga: `docker compose up --build` → sayt http://localhost:3000, API http://localhost:8080/swagger.

Bu yangi papka bo‘lgani uchun baza yangidan yaratiladi va demo ma’lumotlar qayta yuklanadi — eski test buyurtmalari bu yerga o‘tmaydi.
