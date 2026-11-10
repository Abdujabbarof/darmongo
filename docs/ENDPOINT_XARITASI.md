# Backend endpointlari va sahifalar

## Mijoz API — hammasi sahifaga ega
| Endpoint | Vazifa | Sahifa |
|---|---|---|
| POST /auth/otp/request | Kod so‘rash | S21 |
| POST /auth/otp/verify | Kodni tekshirish, token; yangi mijozga ism va til | S21b, S21c |
| GET /me | Profil | S22, kabinet menyusi |
| GET /categories | Toifalar | S02 (M1 — 3-to‘plam) |
| GET /products | Qidiruv, katalog, ma’lumotnomalar | S03, S04, S05, S07, S09, S12 |
| GET /products/{id} | Mahsulot va analoglar | S13 |
| GET /products/{id}/availability | Filiallardagi qoldiq | S14 |
| GET /branches | Filiallar | S28, S29, M2 |
| POST /checkout/quote | Filial, narx, yetkazish, vaqt; xatolar | S15–S17, S40b |
| POST /orders | Buyurtma berish | S18, S19, M4 |
| GET /orders | Buyurtmalarim | S22, S23 |
| GET /orders/{id} | Holat, voqealar, kuryer | S20, S24 |
| POST /orders/{id}/cancel | Bekor qilish (yig‘ish boshlanguncha) | S24, M7, S40b |
| GET /notifications | Ilova ichidagi xabarlar | S27b |
| POST /devices | Push token | M9 |
| GET /healthz | Texnik tekshiruv | — |

Dizayn talab qiladigan yangi endpointlar va o‘zgarishlar — OZGARISHLAR_JURNALI.md, 2-bo‘lim (BE-01…BE-28). S38 murojaat formasi — BE-19.

## Admin API — admin panel ✅ (dizayn tayyor)
| Endpoint | Admin sahifa |
|---|---|
| POST /admin/auth/login, GET /admin/me | A01 Xodim kirishi |
| GET /admin/dashboard | A02 Dashboard |
| GET/POST /admin/products, PATCH /admin/products/{id} | A03 Mahsulotlar, A04 Mahsulot (narx ±30% tasdig‘i, narx tarixi, shtrix-kod — BE-36), A08 skaner (`?barcode=`) |
| GET/POST /admin/branches, PATCH /{id}, PATCH /{id}/status | A05 Filiallar, A06 Filial (hayot sikli, telefon va ish vaqti — BE-35) |
| GET /admin/stock | A07 Qoldiq va muddati yaqinlar |
| POST /admin/goods-receipts | A08 Tovar qabul qilish |
| GET /admin/orders, GET /{id}, PATCH /{id}/status | A09 Buyurtmalar, A10 Buyurtma |
| GET/PUT /admin/settings | A11 Sozlamalar |
| GET /admin/audit | A12 Audit jurnali (xodim logini, eski → yangi narx — BE-35) |
