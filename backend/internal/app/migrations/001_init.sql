-- DarmonGo demo sxemasi (03-TZ, 12-bo'limning soddalashtirilgan qismi)
CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE SEQUENCE order_number_seq START 1001;
CREATE SEQUENCE product_sku_seq START 5000;
CREATE SEQUENCE branch_code_seq START 25;

CREATE TABLE settings (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE branches (
  id BIGSERIAL PRIMARY KEY,
  code TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  district TEXT NOT NULL DEFAULT '',
  address TEXT NOT NULL DEFAULT '',
  lat DOUBLE PRECISION NOT NULL,
  lng DOUBLE PRECISION NOT NULL,
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('planned', 'active', 'closed_temp', 'archived')),
  is_24_7 BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  archived_at TIMESTAMPTZ
);

CREATE TABLE branch_status_history (
  id BIGSERIAL PRIMARY KEY,
  branch_id BIGINT NOT NULL REFERENCES branches(id) ON DELETE RESTRICT,
  from_status TEXT NOT NULL,
  to_status TEXT NOT NULL,
  reason TEXT NOT NULL DEFAULT '',
  changed_by TEXT NOT NULL DEFAULT '',
  changed_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE categories (
  id BIGSERIAL PRIMARY KEY,
  slug TEXT NOT NULL UNIQUE,
  name_uz TEXT NOT NULL,
  name_ru TEXT NOT NULL,
  sort INT NOT NULL DEFAULT 0
);

CREATE TABLE products (
  id BIGSERIAL PRIMARY KEY,
  sku TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  name_ru TEXT NOT NULL DEFAULT '',
  inn TEXT NOT NULL DEFAULT '',
  form TEXT NOT NULL DEFAULT '',
  manufacturer TEXT NOT NULL DEFAULT '',
  category_id BIGINT NOT NULL REFERENCES categories(id) ON DELETE RESTRICT,
  is_rx BOOLEAN NOT NULL DEFAULT FALSE,
  pack_price BIGINT NOT NULL CHECK (pack_price > 0),
  units_per_pack INT NOT NULL DEFAULT 1 CHECK (units_per_pack >= 1),
  unit_name_uz TEXT NOT NULL DEFAULT 'blister',
  unit_name_ru TEXT NOT NULL DEFAULT 'блистер',
  partial_sale_allowed BOOLEAN NOT NULL DEFAULT FALSE,
  cold_chain BOOLEAN NOT NULL DEFAULT FALSE,
  active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX products_inn_idx ON products (inn);

CREATE TABLE price_history (
  id BIGSERIAL PRIMARY KEY,
  product_id BIGINT NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
  old_price BIGINT NOT NULL,
  new_price BIGINT NOT NULL,
  changed_by TEXT NOT NULL DEFAULT '',
  reason TEXT NOT NULL DEFAULT '',
  changed_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE batches (
  id BIGSERIAL PRIMARY KEY,
  product_id BIGINT NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
  series TEXT NOT NULL,
  expiry_date DATE NOT NULL,
  status TEXT NOT NULL DEFAULT 'available' CHECK (status IN ('available', 'quarantine', 'blocked')),
  UNIQUE (product_id, series)
);
CREATE INDEX batches_product_expiry_idx ON batches (product_id, expiry_date);

-- Qoldiq har doim "asosiy birlik"da: bo'lib sotiladigan dorida — blister/paketcha, qolganlarida — qadoq
CREATE TABLE stock_balances (
  branch_id BIGINT NOT NULL REFERENCES branches(id) ON DELETE RESTRICT,
  batch_id BIGINT NOT NULL REFERENCES batches(id) ON DELETE RESTRICT,
  on_hand INT NOT NULL DEFAULT 0 CHECK (on_hand >= 0),
  reserved INT NOT NULL DEFAULT 0 CHECK (reserved >= 0),
  PRIMARY KEY (branch_id, batch_id),
  CHECK (reserved <= on_hand)
);

CREATE TABLE stock_movements (
  id BIGSERIAL PRIMARY KEY,
  branch_id BIGINT NOT NULL REFERENCES branches(id) ON DELETE RESTRICT,
  batch_id BIGINT NOT NULL REFERENCES batches(id) ON DELETE RESTRICT,
  qty INT NOT NULL,
  type TEXT NOT NULL CHECK (type IN ('receipt', 'sale', 'adjust', 'writeoff', 'transfer_out', 'transfer_in')),
  ref_type TEXT NOT NULL DEFAULT '',
  ref_id BIGINT,
  created_by TEXT NOT NULL DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX stock_movements_idx ON stock_movements (branch_id, batch_id, created_at);

CREATE TABLE customers (
  id BIGSERIAL PRIMARY KEY,
  phone TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL DEFAULT '',
  lang TEXT NOT NULL DEFAULT 'uz',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE staff_users (
  id BIGSERIAL PRIMARY KEY,
  username TEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  full_name TEXT NOT NULL DEFAULT '',
  role TEXT NOT NULL CHECK (role IN ('super_admin', 'branch_staff')),
  branch_id BIGINT REFERENCES branches(id) ON DELETE RESTRICT,
  active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE orders (
  id BIGSERIAL PRIMARY KEY,
  number TEXT NOT NULL UNIQUE,
  customer_id BIGINT NOT NULL REFERENCES customers(id) ON DELETE RESTRICT,
  branch_id BIGINT NOT NULL REFERENCES branches(id) ON DELETE RESTRICT,
  fulfillment TEXT NOT NULL CHECK (fulfillment IN ('pickup', 'delivery')),
  status TEXT NOT NULL,
  payment_method TEXT NOT NULL,
  payment_status TEXT NOT NULL,
  subtotal BIGINT NOT NULL,
  delivery_fee BIGINT NOT NULL DEFAULT 0,
  total BIGINT NOT NULL,
  address TEXT NOT NULL DEFAULT '',
  dest_lat DOUBLE PRECISION,
  dest_lng DOUBLE PRECISION,
  distance_km DOUBLE PRECISION NOT NULL DEFAULT 0,
  eta_minutes INT NOT NULL DEFAULT 0,
  erx_id TEXT NOT NULL DEFAULT '',
  pickup_code TEXT NOT NULL DEFAULT '',
  auto_demo BOOLEAN NOT NULL DEFAULT TRUE,
  idempotency_key TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  ready_at TIMESTAMPTZ,
  in_transit_at TIMESTAMPTZ,
  delivered_at TIMESTAMPTZ,
  cancelled_at TIMESTAMPTZ,
  cancel_reason TEXT NOT NULL DEFAULT '',
  UNIQUE (customer_id, idempotency_key)
);
CREATE INDEX orders_branch_status_idx ON orders (branch_id, status, created_at);
CREATE INDEX orders_customer_idx ON orders (customer_id, created_at);

CREATE TABLE order_items (
  id BIGSERIAL PRIMARY KEY,
  order_id BIGINT NOT NULL REFERENCES orders(id) ON DELETE RESTRICT,
  product_id BIGINT NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
  mode TEXT NOT NULL CHECK (mode IN ('pack', 'unit')),
  qty INT NOT NULL CHECK (qty > 0),
  units INT NOT NULL CHECK (units > 0),
  unit_price BIGINT NOT NULL,
  line_total BIGINT NOT NULL
);

CREATE TABLE reservations (
  id BIGSERIAL PRIMARY KEY,
  order_id BIGINT NOT NULL REFERENCES orders(id) ON DELETE RESTRICT,
  order_item_id BIGINT NOT NULL REFERENCES order_items(id) ON DELETE RESTRICT,
  branch_id BIGINT NOT NULL,
  batch_id BIGINT NOT NULL,
  qty INT NOT NULL CHECK (qty > 0),
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'consumed', 'released')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  FOREIGN KEY (branch_id, batch_id) REFERENCES stock_balances(branch_id, batch_id) ON DELETE RESTRICT
);
CREATE INDEX reservations_order_idx ON reservations (order_id, status);

CREATE TABLE order_events (
  id BIGSERIAL PRIMARY KEY,
  order_id BIGINT NOT NULL REFERENCES orders(id) ON DELETE RESTRICT,
  status TEXT NOT NULL,
  note TEXT NOT NULL DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE notifications (
  id BIGSERIAL PRIMARY KEY,
  customer_id BIGINT NOT NULL REFERENCES customers(id) ON DELETE RESTRICT,
  order_id BIGINT REFERENCES orders(id) ON DELETE RESTRICT,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  title_ru TEXT NOT NULL DEFAULT '',
  body_ru TEXT NOT NULL DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  read_at TIMESTAMPTZ
);

CREATE TABLE devices (
  id BIGSERIAL PRIMARY KEY,
  customer_id BIGINT NOT NULL REFERENCES customers(id) ON DELETE RESTRICT,
  platform TEXT NOT NULL CHECK (platform IN ('ios', 'android', 'web')),
  token TEXT NOT NULL UNIQUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Dashboard grafiklari uchun 30 kunlik STATIK tarix (DEMO ma'lumot)
CREATE TABLE demo_daily_sales (
  day DATE NOT NULL,
  branch_id BIGINT NOT NULL REFERENCES branches(id) ON DELETE RESTRICT,
  orders INT NOT NULL,
  revenue BIGINT NOT NULL,
  online_orders INT NOT NULL,
  PRIMARY KEY (day, branch_id)
);

CREATE TABLE audit_log (
  id BIGSERIAL PRIMARY KEY,
  actor TEXT NOT NULL,
  action TEXT NOT NULL,
  entity TEXT NOT NULL,
  entity_id TEXT NOT NULL DEFAULT '',
  details TEXT NOT NULL DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
