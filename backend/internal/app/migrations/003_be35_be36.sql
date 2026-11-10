-- BE-35: filial telefoni va ish vaqti (A06, S29); audit yozuvida tuzilgan ma'lumot (eski -> yangi narx va h.k.)
ALTER TABLE branches
  ADD COLUMN phone TEXT NOT NULL DEFAULT '',
  ADD COLUMN hours TEXT NOT NULL DEFAULT '';

ALTER TABLE audit_log
  ADD COLUMN meta JSONB NOT NULL DEFAULT '{}'::jsonb;

-- Eski narx o'zgarishlari uchun audit yozuvlariga narx tarixidan meta to'ldiriladi (bir xil mahsulot va vaqt, ±5 s)
UPDATE audit_log al SET meta = jsonb_build_object('old_price', ph.old_price, 'new_price', ph.new_price)
FROM price_history ph
WHERE al.entity = 'product' AND al.action = 'update' AND al.entity_id = ph.product_id::text
  AND abs(EXTRACT(EPOCH FROM (al.created_at - ph.changed_at))) < 5;

-- BE-36: mahsulot shtrix-kodi (USB skaner, A04/A08). Bo'sh qiymat — kod yo'q; to'ldirilganlari takrorlanmaydi.
ALTER TABLE products ADD COLUMN barcode TEXT NOT NULL DEFAULT '';
CREATE UNIQUE INDEX products_barcode_uidx ON products (barcode) WHERE barcode <> '';
