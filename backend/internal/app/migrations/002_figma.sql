-- 002: Figma dizayniga (v3.2) moslash — faqat sxema. Ma'lumotlar seeddata/figma_data.sql orqali bir marta yuklanadi.
-- Jurnal: OZGARISHLAR_JURNALI.md, BE-01…BE-26.

-- BE-01, BE-06, BE-07: profil, rozilik va bildirishnoma sozlamalari
ALTER TABLE customers
  ADD COLUMN terms_accepted_at TIMESTAMPTZ,
  ADD COLUMN marketing_opt_in BOOLEAN NOT NULL DEFAULT FALSE,
  ADD COLUMN notify_sms BOOLEAN NOT NULL DEFAULT TRUE,
  ADD COLUMN notify_push BOOLEAN NOT NULL DEFAULT TRUE;

-- BE-02: saqlangan manzillar
CREATE TABLE customer_addresses (
  id BIGSERIAL PRIMARY KEY,
  customer_id BIGINT NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
  label TEXT NOT NULL DEFAULT 'home' CHECK (label IN ('home', 'work', 'other')),
  address TEXT NOT NULL,
  lat DOUBLE PRECISION NOT NULL,
  lng DOUBLE PRECISION NOT NULL,
  apartment TEXT NOT NULL DEFAULT '',
  entrance TEXT NOT NULL DEFAULT '',
  floor TEXT NOT NULL DEFAULT '',
  intercom TEXT NOT NULL DEFAULT '',
  comment TEXT NOT NULL DEFAULT '',
  is_default BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX customer_addresses_customer_idx ON customer_addresses (customer_id);
CREATE UNIQUE INDEX customer_addresses_default_idx ON customer_addresses (customer_id) WHERE is_default;

-- BE-03: sevimlilar
CREATE TABLE favorites (
  customer_id BIGINT NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
  product_id BIGINT NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (customer_id, product_id)
);

-- BE-04: elektron retseptlar (DMED integratsiyasigacha — demo manba)
CREATE TABLE prescriptions (
  id BIGSERIAL PRIMARY KEY,
  customer_id BIGINT NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
  number TEXT NOT NULL,
  issued_at DATE NOT NULL,
  valid_until DATE NOT NULL,
  doctor TEXT NOT NULL DEFAULT '',
  clinic TEXT NOT NULL DEFAULT '',
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'used', 'expired')),
  source TEXT NOT NULL DEFAULT 'demo',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (customer_id, number)
);
CREATE TABLE prescription_items (
  id BIGSERIAL PRIMARY KEY,
  prescription_id BIGINT NOT NULL REFERENCES prescriptions(id) ON DELETE CASCADE,
  inn TEXT NOT NULL,
  title TEXT NOT NULL,
  packs INT NOT NULL DEFAULT 1 CHECK (packs > 0)
);

-- S02, M1: toifalar daraxti
ALTER TABLE categories ADD COLUMN parent_id BIGINT REFERENCES categories(id) ON DELETE RESTRICT;

-- BE-15, S13: mahsulot qo'shimcha maydonlari
ALTER TABLE products
  ADD COLUMN brand TEXT NOT NULL DEFAULT '',
  ADD COLUMN country TEXT NOT NULL DEFAULT '',
  ADD COLUMN is_hit BOOLEAN NOT NULL DEFAULT FALSE,
  ADD COLUMN image_url TEXT NOT NULL DEFAULT '',
  ADD COLUMN description TEXT NOT NULL DEFAULT '',
  ADD COLUMN composition TEXT NOT NULL DEFAULT '',
  ADD COLUMN indications TEXT NOT NULL DEFAULT '',
  ADD COLUMN contraindications TEXT NOT NULL DEFAULT '',
  ADD COLUMN dosage TEXT NOT NULL DEFAULT '',
  ADD COLUMN side_effects TEXT NOT NULL DEFAULT '',
  ADD COLUMN storage TEXT NOT NULL DEFAULT '';
CREATE INDEX products_brand_idx ON products (brand);
CREATE INDEX products_manufacturer_idx ON products (manufacturer);

-- S03: simptom teglari
CREATE TABLE tags (
  id BIGSERIAL PRIMARY KEY,
  slug TEXT NOT NULL UNIQUE,
  name_uz TEXT NOT NULL,
  name_ru TEXT NOT NULL,
  kind TEXT NOT NULL DEFAULT 'symptom'
);
CREATE TABLE product_tags (
  product_id BIGINT NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  tag_id BIGINT NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
  PRIMARY KEY (product_id, tag_id)
);

-- BE-08, BE-20, S17: kodlar, e-retsept tekshiruvi, manzil tafsilotlari, qabul qiluvchi, manba
ALTER TABLE orders
  ADD COLUMN handover_code TEXT NOT NULL DEFAULT '',
  ADD COLUMN erx_verified_by TEXT NOT NULL DEFAULT '',
  ADD COLUMN erx_verified_at TIMESTAMPTZ,
  ADD COLUMN addr_apartment TEXT NOT NULL DEFAULT '',
  ADD COLUMN addr_entrance TEXT NOT NULL DEFAULT '',
  ADD COLUMN addr_floor TEXT NOT NULL DEFAULT '',
  ADD COLUMN addr_intercom TEXT NOT NULL DEFAULT '',
  ADD COLUMN courier_comment TEXT NOT NULL DEFAULT '',
  ADD COLUMN recipient_name TEXT NOT NULL DEFAULT '',
  ADD COLUMN recipient_phone TEXT NOT NULL DEFAULT '',
  ADD COLUMN source TEXT NOT NULL DEFAULT 'checkout' CHECK (source IN ('checkout', 'quick'));
UPDATE orders SET handover_code = lpad(((id * 7919) % 9000 + 1000)::text, 4, '0') WHERE fulfillment = 'delivery' AND handover_code = '';

-- BE-23: tovar qabul qilish hujjati
CREATE TABLE goods_receipts (
  id BIGSERIAL PRIMARY KEY,
  branch_id BIGINT NOT NULL REFERENCES branches(id) ON DELETE RESTRICT,
  supplier TEXT NOT NULL DEFAULT '',
  doc_number TEXT NOT NULL DEFAULT '',
  doc_date DATE,
  created_by TEXT NOT NULL DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE TABLE goods_receipt_lines (
  id BIGSERIAL PRIMARY KEY,
  receipt_id BIGINT NOT NULL REFERENCES goods_receipts(id) ON DELETE RESTRICT,
  product_id BIGINT NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
  batch_id BIGINT NOT NULL REFERENCES batches(id) ON DELETE RESTRICT,
  packs INT NOT NULL CHECK (packs > 0),
  units INT NOT NULL CHECK (units > 0),
  purchase_price BIGINT NOT NULL DEFAULT 0 CHECK (purchase_price >= 0)
);

-- S01: bannerlar (slayder va aksiya bannerlari)
CREATE TABLE banners (
  id BIGSERIAL PRIMARY KEY,
  placement TEXT NOT NULL CHECK (placement IN ('hero', 'promo')),
  title TEXT NOT NULL,
  title_ru TEXT NOT NULL DEFAULT '',
  subtitle TEXT NOT NULL DEFAULT '',
  subtitle_ru TEXT NOT NULL DEFAULT '',
  image_url TEXT NOT NULL DEFAULT '',
  link_type TEXT NOT NULL DEFAULT 'none' CHECK (link_type IN ('none', 'category', 'product', 'search', 'collection', 'page')),
  link_value TEXT NOT NULL DEFAULT '',
  sort INT NOT NULL DEFAULT 0,
  active BOOLEAN NOT NULL DEFAULT TRUE
);

-- S37: ma'lumot va huquqiy sahifalar
CREATE TABLE pages (
  slug TEXT PRIMARY KEY,
  group_name TEXT NOT NULL CHECK (group_name IN ('help', 'docs', 'company')),
  title TEXT NOT NULL,
  title_ru TEXT NOT NULL DEFAULT '',
  body TEXT NOT NULL DEFAULT '',
  body_ru TEXT NOT NULL DEFAULT '',
  sort INT NOT NULL DEFAULT 0,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- BE-19, S38: murojaatlar
CREATE TABLE feedback (
  id BIGSERIAL PRIMARY KEY,
  customer_id BIGINT REFERENCES customers(id) ON DELETE SET NULL,
  name TEXT NOT NULL,
  phone TEXT NOT NULL,
  topic TEXT NOT NULL,
  order_number TEXT NOT NULL DEFAULT '',
  message TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'new' CHECK (status IN ('new', 'in_progress', 'closed')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
