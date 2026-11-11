// Ilova ikonkasi va native ochilish ekrani uchun PNG’lar — `assets/brand/` dagi qo‘llanma vektorlaridan (o‘zgartirilmaydi).
// Ishga tushirish (app/ ichida): node tool/gen_brand_png.mjs  →  so‘ng
//   dart run flutter_launcher_icons && dart run flutter_native_splash:create
// Playwright — web/node_modules dan (tool/golden_report.mjs bilan bir xil).
import { createRequire } from "node:module";
import fs from "node:fs";
import path from "node:path";

const require = createRequire(path.resolve("../web/package.json"));
const { chromium } = require("playwright");

const brand = (n) => fs.readFileSync(path.resolve("assets/brand", n), "utf8");
const inner = (svg) => svg.replace(/^<svg[^>]*>/, "").replace(/<\/svg>\s*$/, "");
const out = path.resolve("assets/launcher");
fs.mkdirSync(out, { recursive: true });

const MARK_W = 77.32;
const MARK_H = 40.814;
const LOGO_W = 340.0;

// Belgi favicon’dagi nisbatda: ikonka kengligining 44/64 qismi (favicon.svg: translate(10, 20.39) scale(0.5691)).
const FAV_RATIO = 44 / 64;

// Android adaptiv ikonka: 108 dp tuval, ko‘rinadigan qism — markazdagi 72 dp; belgi ko‘rinadigan qismga favicon nisbatida.
function markOnCanvas(size, markSvg, visible = 1) {
  const w = size * visible * FAV_RATIO;
  const k = w / MARK_W;
  const x = (size - w) / 2;
  const y = (size - MARK_H * k) / 2;
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${size}" height="${size}" viewBox="0 0 ${size} ${size}">` +
    `<g transform="translate(${x.toFixed(3)},${y.toFixed(3)}) scale(${k.toFixed(5)})">${inner(markSvg)}</g></svg>`;
}

const jobs = [
  // iOS va Android (eski) ikonkasi: favicon kompozitsiyasi, burchaklarsiz — burchakni tizim o‘zi kesadi.
  { file: "icon.png", w: 1024, h: 1024, svg: brand("favicon.svg").replace(/ rx="14"/, "").replace(/width="64" height="64"/, 'width="1024" height="1024"') },
  // Android adaptiv: oldingi qatlam (shaffof) va monoxrom (Android 13+ mavzuli ikonka).
  { file: "icon_fg.png", w: 1024, h: 1024, svg: markOnCanvas(1024, brand("mark.svg"), 72 / 108) },
  { file: "icon_mono.png", w: 1024, h: 1024, svg: markOnCanvas(1024, brand("mark-white.svg"), 72 / 108) },
  // Native ochilish ekrani (@4x): logotip 250×30 pt, ostida 40 pt shaffof joy — rasm markazda turganda
  // logotip markazi ekran markazidan 20 pt yuqorida bo‘ladi, ya’ni I01 (Flutter) dagi joyida.
  {
    file: "splash.png", w: 1000, h: 280,
    svg: `<svg xmlns="http://www.w3.org/2000/svg" width="1000" height="280" viewBox="0 0 1000 280">` +
      `<g transform="scale(${(1000 / LOGO_W).toFixed(5)})">${inner(brand("logo.svg"))}</g></svg>`,
  },
];

const browser = await chromium.launch();
try {
  for (const j of jobs) {
    const page = await browser.newPage({ viewport: { width: j.w, height: j.h }, deviceScaleFactor: 1 });
    await page.setContent(`<html><body style="margin:0;background:transparent">${j.svg}</body></html>`);
    await page.locator("svg").first().screenshot({ path: path.join(out, j.file), omitBackground: true });
    await page.close();
    console.log(`assets/launcher/${j.file} ${j.w}×${j.h}`);
  }
} finally {
  await browser.close();
}
