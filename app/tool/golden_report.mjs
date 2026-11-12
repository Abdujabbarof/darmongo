// Golden’lar va dizayn freymlarini yonma-yon qo‘yib, bitta PNG hisobot yaratadi (Playwright — web/node_modules dan).
// Ishga tushirish (app/ ichida): node tool/golden_report.mjs <chiqish.png>
import { createRequire } from "node:module";
import fs from "node:fs";
import path from "node:path";

const require = createRequire(path.resolve("../web/package.json"));
const { chromium } = require("playwright");
const root = path.resolve("..");
const pairs = [
  ["I01", "design/app/png/I01_Ochilish_ekrani__App_390.png"],
  ["I02", "design/app/png/I02_Bosh_sahifa_qobigi__App_390.png"],
  ["I04b", "design/app/png/I04b_Profil_mehmon__App_390.png"],
  ["I05", "design/app/png/I05_Yordam_va_hujjatlar__App_390.png"],
  ["I06", "design/app/png/I06_Internet_yoq__App_390.png"],
  ["I07", "design/app/png/I07_Ilovani_yangilang__App_390.png"],
  ["M2", "design/png/4_Mobil_390/M2_Filial_yoki_manzil_tanlash__4_Mobil_390.png"],
  ["I08", "design/app/png/I08_Joylashuv_ruxsati_yoq__App_390.png"],
  ["S37", "design/png/4_Mobil_390/S37_Malumot_sahifasi_shabloni__4_Mobil_390.png"],
  ["S38", "design/png/4_Mobil_390/S38_Kontaktlar__4_Mobil_390.png"],
  // 2-bosqich — katalog
  ["S02", "design/png/4_Mobil_390/S02_Katalog__4_Mobil_390.png"],
  ["S03", "design/png/4_Mobil_390/S03_Toifa_sahifasi__4_Mobil_390.png"],
  ["M6", "design/png/4_Mobil_390/M6_Mobil_filtrlar__4_Mobil_390.png"],
  ["S04", "design/png/4_Mobil_390/S04_Qidiruv_natijalari__4_Mobil_390.png"],
  ["S06", "design/png/4_Mobil_390/S06_Brendlar__4_Mobil_390.png"],
  // 3-bosqich — xarid yo‘li
  ["S13", "design/png/4_Mobil_390/S13_Mahsulot_sahifasi__4_Mobil_390.png"],
  ["M4", "design/png/4_Mobil_390/M4_Bir_bosishda_sotib_olish__4_Mobil_390.png"],
  ["S15", "design/png/4_Mobil_390/S15_Savat__4_Mobil_390.png"],
  ["S16", "design/png/4_Mobil_390/S16_Rasmiylashtirish_olib_ketish__4_Mobil_390.png"],
  ["S18", "design/png/4_Mobil_390/S18_Tolov_va_tasdiqlash__4_Mobil_390.png"],
  ["S19", "design/png/4_Mobil_390/S19_Buyurtma_qabul_qilindi__4_Mobil_390.png"],
  ["S20", "design/png/4_Mobil_390/S20_Buyurtmani_kuzatish__4_Mobil_390.png"],
  ["M7", "design/png/4_Mobil_390/M7_Buyurtmani_bekor_qilish__4_Mobil_390.png"],
  ["S21", "design/png/4_Mobil_390/S21_Kirish_telefon__4_Mobil_390.png"],
];
// Faqat berilgan ekranlar: node tool/golden_report.mjs out.png S13 S15
const only = process.argv.slice(3);
const img = (p) => `data:image/png;base64,${fs.readFileSync(p).toString("base64")}`;
const cells = pairs
  .filter(([id]) => only.length === 0 || only.includes(id))
  .map(([id, d]) => `<div class="pair"><h2>${id}</h2><div class="row">
    <figure><img src="${img(path.join(root, d))}"><figcaption>dizayn</figcaption></figure>
    <figure><img src="${img(`test/goldens/${id}.png`)}"><figcaption>ilova (golden)</figcaption></figure></div></div>`)
  .join("");
const html = `<html><body style="margin:0;font:14px sans-serif;background:#dfe7ea"><div style="display:flex;flex-wrap:wrap;gap:24px;padding:24px;width:3400px">${cells}</div>
<style>.pair{background:#fff;padding:12px;border-radius:12px}.row{display:flex;gap:12px;align-items:flex-start}
figure{margin:0}img{width:390px;max-height:844px;object-fit:cover;object-position:top;display:block;border:1px solid #cfdde0}h2{margin:0 0 8px}</style></body></html>`;
const browser = await chromium.launch();
const page = await browser.newPage({ viewport: { width: 3448, height: 800 } });
await page.setContent(html);
await page.screenshot({ path: process.argv[2] ?? "golden_report.png", fullPage: true });
await browser.close();
console.log("hisobot:", process.argv[2]);
