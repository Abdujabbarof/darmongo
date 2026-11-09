import { prepare } from "./helpers";
import { expect, test } from "@playwright/test";
import { ROUTES, WIDTHS } from "./routes";

// D-58: 360–1920 px oralig‘ida gorizontal aylantirish yo‘q, header elementlari ustma-ust tushmaydi.
for (const r of ROUTES) {
  test.describe(`moslashuvchanlik: ${r.name} ${r.path}`, () => {
    for (const w of WIDTHS) {
      test(`${w}px`, async ({ page, baseURL }) => {
        await page.setViewportSize({ width: w, height: 900 });
        const target = await prepare(page, r.setup, baseURL ?? "http://localhost:3000", r.path);
        await page.goto(target, { waitUntil: "load" });
        await page.evaluate(() => document.fonts.ready);
        const { sw, iw } = await page.evaluate(() => ({ sw: document.documentElement.scrollWidth, iw: window.innerWidth }));
        expect(sw, "gorizontal aylantirish").toBeLessThanOrEqual(iw);

        // Ko‘rinib turgan header bloklari bir-birini qoplamasligi
        const boxes = await page.evaluate(() => {
          const sel = ["header a[aria-label*='DarmonGo']", "[data-testid=branch-pill]", "[data-testid=catalog-button]", "header form[role=search]"];
          return sel
            .flatMap((s) => Array.from(document.querySelectorAll<HTMLElement>(s)))
            .filter((el) => el.offsetParent !== null && el.getBoundingClientRect().width > 0)
            .map((el) => {
              const b = el.getBoundingClientRect();
              return { x: b.x, y: b.y, r: b.right, b: b.bottom, right: b.right <= window.innerWidth + 0.5 };
            });
        });
        for (const b of boxes) expect(b.right, "element ekrandan chiqmasin").toBe(true);
        for (let i = 0; i < boxes.length; i++)
          for (let j = i + 1; j < boxes.length; j++) {
            const a = boxes[i];
            const c = boxes[j];
            const overlap = a.x < c.r - 1 && c.x < a.r - 1 && a.y < c.b - 1 && c.y < a.b - 1;
            expect(overlap, "header elementlari ustma-ust").toBe(false);
          }
      });
    }
  });
}
