-- Figma dizayni uchun DEMO ma'lumotlar. Bir marta qo'llanadi (settings: data_figma_v1).
-- Hamma qiymatlar namunaviy: haqiqiy katalog importida almashtiriladi.

-- 1. Toifalar daraxti (S02, M1): yuqori daraja va mavjud toifalarni ularga biriktirish
INSERT INTO categories(slug, name_uz, name_ru, sort) VALUES
  ('medicines', 'Dori vositalari', 'Лекарственные препараты', 1),
  ('vitamins-bad', 'Vitaminlar va BAD', 'Витамины и БАД', 2),
  ('phyto', 'Fitopreparatlar', 'Фитопрепараты', 3),
  ('mother-child', 'Ona va bola', 'Мама и малыш', 4),
  ('family-planning', 'Oilani rejalashtirish', 'Планирование семьи', 5),
  ('medical-goods', 'Tibbiy buyumlar', 'Медицинские изделия', 6),
  ('medical-devices', 'Tibbiy asboblar', 'Медицинские приборы', 7),
  ('hygiene-care', 'Gigiyena, go‘zallik va parvarish', 'Гигиена, красота и уход', 8),
  ('sport-health', 'Sport va sog‘lom turmush', 'Спорт и здоровый образ жизни', 9),
  ('optics', 'Optika', 'Оптика', 10),
  ('vet', 'Veterinariya dorixonasi', 'Ветеринарная аптека', 11)
ON CONFLICT (slug) DO NOTHING;
INSERT INTO categories(slug, name_uz, name_ru, sort, parent_id)
  SELECT 'devices', 'Tonometr, termometr va ingalyatorlar', 'Тонометры, термометры, ингаляторы', 101, id FROM categories WHERE slug = 'medical-devices'
ON CONFLICT (slug) DO NOTHING;
UPDATE categories SET parent_id = (SELECT id FROM categories WHERE slug = 'medicines'), sort = 100 + sort
  WHERE slug IN ('pain', 'cold', 'digestive', 'allergy', 'heart', 'diabetes', 'antibiotics') AND parent_id IS NULL;
UPDATE categories SET parent_id = (SELECT id FROM categories WHERE slug = 'vitamins-bad'), sort = 100 + sort WHERE slug = 'vitamins' AND parent_id IS NULL;
UPDATE categories SET parent_id = (SELECT id FROM categories WHERE slug = 'mother-child'), sort = 100 + sort WHERE slug = 'kids' AND parent_id IS NULL;
UPDATE categories SET parent_id = (SELECT id FROM categories WHERE slug = 'hygiene-care'), sort = 100 + sort WHERE slug = 'hygiene' AND parent_id IS NULL;
UPDATE categories SET parent_id = (SELECT id FROM categories WHERE slug = 'medical-goods'), sort = 100 + sort WHERE slug = 'medical' AND parent_id IS NULL;
UPDATE products SET category_id = (SELECT id FROM categories WHERE slug = 'devices')
  WHERE category_id = (SELECT id FROM categories WHERE slug = 'medical')
    AND (name ILIKE '%termometr%' OR name ILIKE '%tonometr%' OR name ILIKE '%nebulayzer%');

-- 2. Brend va brend mamlakati (BE-15): ishlab chiqaruvchisi ma'lum mahsulotlarda brend — nomning birinchi so'zi
UPDATE products SET brand = split_part(name, ' ', 1) WHERE manufacturer <> '' AND brand = '';
UPDATE products SET country = CASE manufacturer
    WHEN 'Abbott' THEN 'AQSh' WHEN 'Bayer' THEN 'Germaniya' WHEN 'Berlin-Chemie' THEN 'Germaniya'
    WHEN 'Bosnalijek' THEN 'Bosniya va Gertsegovina' WHEN 'Dr. Reddy’s' THEN 'Hindiston' WHEN 'Egis' THEN 'Vengriya'
    WHEN 'G.L. Pharma' THEN 'Avstriya' WHEN 'Gedeon Richter' THEN 'Vengriya' WHEN 'Haleon' THEN 'Buyuk Britaniya'
    WHEN 'Ipsen' THEN 'Fransiya' WHEN 'Jadran' THEN 'Xorvatiya' WHEN 'KRKA' THEN 'Sloveniya' WHEN 'Medana' THEN 'Polsha'
    WHEN 'Merck' THEN 'Germaniya' WHEN 'Orion' THEN 'Finlyandiya' WHEN 'Pharmstandard' THEN 'Rossiya'
    WHEN 'Reckitt' THEN 'Buyuk Britaniya' WHEN 'Sandoz' THEN 'Shveytsariya' WHEN 'Sanofi' THEN 'Fransiya'
    WHEN 'Servier' THEN 'Fransiya' WHEN 'Takeda' THEN 'Yaponiya' WHEN 'Teva' THEN 'Isroil' WHEN 'UCB' THEN 'Belgiya'
    WHEN 'UPSA' THEN 'Fransiya' ELSE '' END
  WHERE country = '';
UPDATE products SET storage = CASE WHEN cold_chain THEN '2–8 °C haroratda, muzlatmang' ELSE '25 °C dan yuqori bo‘lmagan haroratda, bolalar ololmaydigan joyda' END
  WHERE storage = '';

-- 3. «Yangi» va «Xit» (S01 tablari): demo uchun qo'shilgan sana orqaga suriladi, har 9-mahsulot «yangi» qoladi
UPDATE products SET created_at = now() - (((id * 37) % 300) + 40) * interval '1 day' WHERE id % 9 <> 0;
UPDATE products SET is_hit = TRUE WHERE id % 7 = 0 OR brand IN ('Panadol', 'Nurofen', 'Smekta', 'Akvamaris', 'Magne');

-- 4. «Narxi tushdi»: so'nggi 30 kunda narx pasaygan mahsulotlar (narx tarixida eski narx yuqori)
INSERT INTO price_history(product_id, old_price, new_price, changed_by, reason, changed_at)
  SELECT id, ((pack_price * 118 / 100 + 99) / 100) * 100, pack_price, 'system', 'Demo: narx tushdi', now() - ((id % 20) + 1) * interval '1 day'
  FROM products WHERE id % 6 = 0;

-- 5. Simptom teglari (S03 filtri)
INSERT INTO tags(slug, name_uz, name_ru) VALUES
  ('fever', 'Isitma', 'Температура'), ('pain', 'Og‘riq', 'Боль'), ('headache', 'Bosh og‘rig‘i', 'Головная боль'),
  ('cough', 'Yo‘tal', 'Кашель'), ('runny-nose', 'Tumov', 'Насморк'), ('sore-throat', 'Tomoq og‘rig‘i', 'Боль в горле'),
  ('allergy', 'Allergiya', 'Аллергия'), ('heartburn', 'Jig‘ildon qaynashi', 'Изжога'), ('diarrhea', 'Ich ketishi', 'Диарея'),
  ('bloating', 'Qorin dam bo‘lishi', 'Вздутие'), ('pressure', 'Qon bosimi', 'Давление'), ('immunity', 'Immunitet', 'Иммунитет')
ON CONFLICT (slug) DO NOTHING;
INSERT INTO product_tags(product_id, tag_id)
  SELECT p.id, t.id FROM products p JOIN tags t ON (
       (t.slug IN ('fever', 'pain', 'headache') AND p.inn LIKE '%paracetamol%')
    OR (t.slug IN ('fever', 'pain') AND p.inn LIKE '%ibuprofen%')
    OR (t.slug = 'pain' AND p.inn IN ('diclofenac', 'ketorolac', 'metamizole', 'nimesulide', 'drotaverine', 'acetylsalicylic acid'))
    OR (t.slug = 'headache' AND p.inn LIKE 'acetylsalicylic acid%')
    OR (t.slug = 'cough' AND p.inn IN ('acetylcysteine', 'ambroxol'))
    OR (t.slug = 'runny-nose' AND p.inn IN ('oxymetazoline', 'xylometazoline', 'sea water'))
    OR (t.slug = 'sore-throat' AND (p.inn = 'ambazone' OR p.name ILIKE '%strepsils%' OR p.name ILIKE '%lizobakt%'))
    OR (t.slug = 'immunity' AND p.inn IN ('kagocel', 'umifenovir', 'ascorbic acid', 'multivitamin'))
    OR (t.slug = 'allergy' AND p.category_id = (SELECT id FROM categories WHERE slug = 'allergy'))
    OR (t.slug = 'heartburn' AND p.inn IN ('omeprazole', 'algeldrate+magnesium hydroxide', 'aluminium phosphate'))
    OR (t.slug = 'diarrhea' AND p.inn IN ('loperamide', 'diosmectite', 'activated charcoal', 'oral rehydration salts', 'probiotic'))
    OR (t.slug = 'bloating' AND p.inn IN ('simethicone', 'polymethylsiloxane', 'pancreatin', 'mebeverine'))
    OR (t.slug = 'pressure' AND p.inn IN ('amlodipine', 'bisoprolol', 'captopril', 'enalapril', 'indapamide', 'lisinopril', 'losartan'))
  )
ON CONFLICT DO NOTHING;

-- 6. Bannerlar (S01): rasmlar keyin yuklanadi, hozir image_url bo'sh
INSERT INTO banners(placement, title, title_ru, subtitle, subtitle_ru, link_type, link_value, sort) VALUES
  ('hero', 'Shamollash mavsumi', 'Сезон простуды', 'Tanlangan dorilarga chegirma', 'Скидки на избранные препараты', 'category', 'cold', 1),
  ('hero', 'Yetkazish bepul', 'Бесплатная доставка', '150 000 so‘mdan ortiq xaridda', 'При заказе от 150 000 сум', 'page', 'delivery', 2),
  ('hero', 'Qadoqni bo‘lib sotamiz', 'Продаём поштучно', 'Kerakli miqdorni blister bilan oling', 'Берите нужное количество блистерами', 'collection', 'partial', 3),
  ('promo', 'Vitaminlar', 'Витамины', 'Immunitet uchun', 'Для иммунитета', 'category', 'vitamins', 1),
  ('promo', 'Bolalar uchun', 'Для детей', 'Isitma va tumovga qarshi', 'От температуры и насморка', 'category', 'kids', 2),
  ('promo', 'Narxi tushdi', 'Цена снижена', 'So‘nggi 30 kunda', 'За последние 30 дней', 'collection', 'price_drops', 3),
  ('promo', 'Allergiya mavsumi', 'Сезон аллергии', 'Antigistamin dorilar', 'Антигистаминные препараты', 'category', 'allergy', 4);

-- 7. Ma'lumot va huquqiy sahifalar (S37): matnni yurist tayyorlaydi; bo'limlar «## » bilan ajratiladi
INSERT INTO pages(slug, group_name, title, title_ru, body, sort) VALUES
  ('how-to-order', 'help', 'Qanday buyurtma berish', 'Как сделать заказ', '## Qidirish va tanlash\n[matn]\n## Savat va rasmiylashtirish\n[matn]', 1),
  ('payment', 'help', 'To‘lov va band qilish', 'Оплата и бронирование', '## To‘lov usullari\nPayme, Click, Uzcard va Humo kartalari. Naqd pul faqat filialdan olib ketishda.\n## Band qilish\nDorilar to‘lov kutilayotganda 15 daqiqa, olib ketish uchun 24 soat saqlanadi.', 2),
  ('delivery', 'help', 'Yetkazib berish', 'Доставка', '## Shartlar\nYetkazish narxi 15 000 so‘m, 150 000 so‘mdan ortiq xaridda — bepul. Retseptli va sovuq zanjir dorilari faqat filialdan olinadi.', 3),
  ('returns', 'help', 'Qaytarish va almashtirish', 'Возврат и обмен', '## Qoidalar\n[matn — yurist]', 4),
  ('faq', 'help', 'Savol-javob', 'Вопросы и ответы', '## Ko‘p beriladigan savollar\n[matn]', 5),
  ('offer', 'docs', 'Ommaviy oferta', 'Публичная оферта', '## 1. Umumiy qoidalar\n[matn — yurist]\n## 2. Atamalar\n[matn]\n## 3. Buyurtma berish tartibi\n[matn]\n## 4. Narx va to‘lov\n[matn]\n## 5. Olib ketish va yetkazib berish\n[matn]\n## 6. Retseptli dorilar\n[matn]\n## 7. Qaytarish\n[matn]\n## 8. Shaxsiy ma’lumotlar\n[matn]', 10),
  ('privacy', 'docs', 'Maxfiylik siyosati', 'Политика конфиденциальности', '## [matn — yurist]', 11),
  ('personal-data', 'docs', 'Shaxsiy ma’lumotlarga rozilik', 'Согласие на обработку персональных данных', '## [matn — yurist]', 12),
  ('marketing-consent', 'docs', 'Reklama roziligi', 'Согласие на рекламные рассылки', '## [matn — yurist]', 13),
  ('license', 'docs', 'Litsenziya', 'Лицензия', '## [litsenziya raqami va sanasi — MChJ ochilgach]', 14),
  ('distance-selling', 'docs', 'Masofadan savdo ruxsati', 'Разрешение на дистанционную торговлю', '## [matn — yurist]', 15),
  ('about', 'company', 'Biz haqimizda', 'О нас', '## DarmonGo\nToshkentdagi dorixonalar tarmog‘i va eng yaqin filialdan yetkazib berish xizmati.', 20),
  ('quality', 'company', 'Sifat kafolati', 'Гарантия качества', '## [matn]', 21)
ON CONFLICT (slug) DO NOTHING;
