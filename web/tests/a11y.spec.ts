import { expect, test } from "@playwright/test";
import { prepare } from "./helpers";
import { ROUTES } from "./routes";

// §11: semantik HTML va kirish imkoniyati — har marshrutda mobil (390) va desktop (1440) kenglikda:
// html[lang], bitta h1, har bir tugma/havola/maydonning nomi bor, rasmlarda alt, mobilda tugma va maydonlar kamida 44 px.
for (const r of ROUTES) {
  for (const w of [390, 1440]) {
    test(`a11y: ${r.name} @${w}`, async ({ page, baseURL }) => {
      await page.setViewportSize({ width: w, height: 900 });
      const target = await prepare(page, r.setup, baseURL ?? "http://localhost:3000", r.path);
      await page.goto(target, { waitUntil: "load" });
      await page.waitForLoadState("networkidle", { timeout: 8000 }).catch(() => undefined);
      const res = await page.evaluate((mobile) => {
        const visible = (el: Element) => {
          const h = el as HTMLElement;
          const b = h.getBoundingClientRect();
          const cs = getComputedStyle(h);
          return b.width > 0 && b.height > 0 && cs.visibility !== "hidden" && h.closest("[aria-hidden=true], .leaflet-container") === null;
        };
        const name = (el: Element) => {
          const h = el as HTMLElement;
          const label = h.getAttribute("aria-label") || h.getAttribute("title") || "";
          const by = (h.getAttribute("aria-labelledby") ?? "")
            .split(" ")
            .map((id) => document.getElementById(id)?.textContent ?? "")
            .join("");
          const own = h.textContent ?? "";
          const imgAlt = Array.from(h.querySelectorAll("img")).map((i) => i.alt).join("");
          const lab = (h as HTMLInputElement).labels ? Array.from((h as HTMLInputElement).labels ?? []).map((l) => l.textContent).join("") : "";
          const ph = h.getAttribute("placeholder") ?? "";
          return (label + by + own + imgAlt + lab + ph).trim();
        };
        // Bosiladigan maydon: element, uni o‘rab turgan label/[role=group] yoki ::before kengaytmasi — eng kattasi
        const hit = (el: Element) => {
          const b = el.getBoundingClientRect();
          const wrap = el.closest("label, [role=group]")?.getBoundingClientRect();
          const pre = getComputedStyle(el, "::before");
          const ph = pre.position === "absolute" ? parseFloat(pre.height) || 0 : 0;
          return {
            w: Math.round(Math.max(b.width, wrap?.width ?? 0)),
            h: Math.round(Math.max(b.height, wrap?.height ?? 0, ph)),
          };
        };
        const sel = "a[href], button, input:not([type=hidden]), select, textarea, [role=switch], [role=combobox]";
        const items = Array.from(document.querySelectorAll(sel)).filter(visible);
        const unnamed = items.filter((el) => !name(el)).map((el) => el.outerHTML.slice(0, 140));
        // Mobilda: tugma, maydon va alohida turgan havola-tugmalar ≥ 44 px (matn ichidagi havolalar bundan mustasno)
        const small = mobile
          ? items
              .filter((el) => !(el.tagName === "A" && el.closest("p, li, footer, nav[aria-label] ol, td, h1, h2, h3, figcaption, small, dd") && !el.className.includes("rounded-full")))
              .filter((el) => !["checkbox", "radio"].includes((el as HTMLInputElement).type))
              .filter((el) => !el.closest(".sr-only") && !(el as HTMLElement).className.toString().includes("sr-only"))
              .map((el) => ({ el, ...hit(el) }))
              .filter(({ el, w, h }) => (h < 44 && w < 44) || (h < 44 && el.tagName !== "A"))
              .map(({ el, w, h }) => `${el.tagName} ${w}×${h} ${name(el).slice(0, 40)}`)
          : [];
        const noAlt = Array.from(document.images).filter((i) => visible(i) && !i.hasAttribute("alt")).map((i) => i.src);
        const h1 = Array.from(document.querySelectorAll("h1")).filter(visible).length;
        return { lang: document.documentElement.lang, unnamed, small, noAlt, h1 };
      }, w < 600);
      expect(res.lang, "html lang").toMatch(/^(uz|ru)$/);
      expect(res.h1, "bitta ko‘rinadigan h1").toBe(1);
      expect(res.unnamed, "nomsiz interaktiv elementlar").toEqual([]);
      expect(res.noAlt, "alt’siz rasmlar").toEqual([]);
      expect(res.small, "mobilda 44 px dan kichik tugmalar").toEqual([]);
    });
  }
}
