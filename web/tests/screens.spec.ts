import { prepare } from "./helpers";
import { test } from "@playwright/test";
import fs from "node:fs";
import path from "node:path";
import { DESIGN_SIZES, ROUTES } from "./routes";

// Vizual: 1440, 1280, 768, 390 skrinshotlari → test-results/screens/; dizayn bilan yonma-yon → test-results/compare/.
const ROOT = path.resolve(__dirname, "..");
const SCREENS = path.join(ROOT, "test-results/screens");
const COMPARE = path.join(ROOT, "test-results/compare");
const DESIGN = path.resolve(ROOT, "../design/png");

test.describe.configure({ mode: "parallel" });

for (const r of ROUTES) {
  for (const s of DESIGN_SIZES) {
    test(`skrinshot ${r.name} @${s.w}`, async ({ page, browser, baseURL }) => {
      fs.mkdirSync(SCREENS, { recursive: true });
      await page.setViewportSize({ width: s.w, height: 900 });
      const target = await prepare(page, r.setup, baseURL ?? "http://localhost:3000", r.path);
      await page.goto(target, { waitUntil: "load" });
        await page.evaluate(() => document.fonts.ready);
      await page.waitForLoadState("networkidle", { timeout: 8000 }).catch(() => undefined);
      await page.waitForTimeout(500);
      const shot = path.join(SCREENS, `${r.name}__${s.w}.png`);
      await page.screenshot({ path: shot, fullPage: true });

      const design = r.design ? path.join(DESIGN, s.key, `${r.design}__${s.key}.png`) : null;
      if (!design || !fs.existsSync(design)) return;
      fs.mkdirSync(COMPARE, { recursive: true });
      const img = (p: string) => `data:image/png;base64,${fs.readFileSync(p).toString("base64")}`;
      const cmp = await browser.newPage({ viewport: { width: s.w * 2 + 60, height: 900 } });
      await cmp.setContent(
        `<html><body style="margin:0;font:600 14px sans-serif;background:#f1f6f7">
          <div style="display:flex;gap:20px;padding:20px;align-items:flex-start">
            <figure style="margin:0"><figcaption style="padding:0 0 8px">Dizayn — ${r.design} @${s.w}</figcaption><img src="${img(design)}" style="width:${s.w}px;display:block;background:#fff"></figure>
            <figure style="margin:0"><figcaption style="padding:0 0 8px">Sayt — ${r.path} @${s.w}</figcaption><img src="${img(shot)}" style="width:${s.w}px;display:block;background:#fff"></figure>
          </div></body></html>`,
      );
      await cmp.screenshot({ path: path.join(COMPARE, `${r.name}__${s.w}.png`), fullPage: true });
      await cmp.close();
    });
  }
}
