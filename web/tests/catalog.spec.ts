import { expect, test, type Page } from "@playwright/test";
import { shortBranchName } from "../lib/format";
import { API, emptyMapPoint, freePin } from "./helpers";

// 2-bosqich funksional tekshiruvlari: listing (filtr, facet, saralash, sahifalash), M6, karta → savat, qidiruv, ma’lumotnomalar.

const prices = async (page: Page) =>
  (await page.getByTestId("product-card").locator("p span.font-bold").allInnerTexts()).map((t) => Number(t.replace(/\D/g, "")));

test("S03: toifa — mahsulotlar soni, kartalar, chiplar", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto("/katalog/medicines");
  await expect(page.getByRole("heading", { level: 1 })).toHaveText("Dori vositalari");
  await expect(page.getByText(/^\d+ ta mahsulot$/).first()).toBeVisible();
  await expect(page.getByTestId("product-card")).toHaveCount(24);
  // Ota toifada — bolalar chiplari
  await expect(page.getByRole("link", { name: "Shamollash va yo‘tal" }).last()).toBeVisible();
});

test("S03: desktop filtri — qoralama, «Ko‘rsatish — N ta», URL, faol chip va uni olib tashlash", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto("/katalog/medicines");
  const panel = page.locator("aside").getByTestId("filter-panel");
  await panel.locator("label", { hasText: "Retseptsiz" }).click();
  const apply = page.getByTestId("filters-apply");
  await expect(apply).toHaveText(/Ko‘rsatish — \d+ ta/);
  const n = Number((await apply.innerText()).replace(/\D/g, ""));
  await apply.click();
  await expect(page).toHaveURL(/rx=otc/);
  await expect(page.getByText(`${n} ta mahsulot`, { exact: true })).toBeVisible();
  // Retseptli dori kartasi qolmagan
  await expect(page.getByText("Retsept bilan, filialda")).toHaveCount(0);
  const chip = page.getByRole("button", { name: "Filtrni olib tashlash: Retseptsiz" });
  await expect(chip).toBeVisible();
  await chip.click();
  await expect(page).not.toHaveURL(/rx=/);
});

test("S03: disjunktiv facet — bitta brend tanlansa, boshqa brendlar ro‘yxatda qoladi", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto("/katalog/pain?brand=Nurofen");
  const panel = page.locator("aside").getByTestId("filter-panel");
  await expect(panel.getByRole("checkbox", { name: /Nurofen/ })).toBeChecked();
  await expect(panel.getByRole("checkbox", { name: /Aspirin/ })).toBeAttached();
});

test("S03: ikki brend tanlansa — ikkalasining mahsulotlari (BE-31)", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto("/katalog/pain?brand=Nurofen,Panadol");
  await expect(page.getByTestId("product-card")).not.toHaveCount(0);
  const names = await page.getByTestId("product-card").locator("h3").allInnerTexts();
  expect(names.some((n) => /Nurofen/i.test(n))).toBe(true);
  expect(names.some((n) => /Panadol/i.test(n))).toBe(true);
});

test("S03: saralash — arzonidan qimmatiga", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto("/katalog/medicines");
  await page.locator("aside + div").getByTestId("sort-select").first().selectOption("price_asc");
  await expect(page).toHaveURL(/sort=price_asc/);
  await expect(async () => {
    const p = await prices(page);
    expect(p.length).toBeGreaterThan(3);
    expect([...p].sort((a, b) => a - b)).toEqual(p);
  }).toPass();
});

test("S03: «Yana 24 ta ko‘rsatish» va sahifa raqamlari", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto("/katalog/medicines");
  await expect(page.getByTestId("product-card")).toHaveCount(24);
  await page.getByTestId("load-more").click();
  await expect(page.getByTestId("product-card")).toHaveCount(48);
  await page.getByRole("link", { name: "3-sahifa" }).click();
  await expect(page).toHaveURL(/page=3/);
  await expect(page.getByRole("link", { name: "3-sahifa" })).toHaveAttribute("aria-current", "page");
});

test("M6: mobil filtrlar — ochiladi, tanlov qo‘llanadi, «Filtrlar (N)»", async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/katalog/medicines");
  await page.getByTestId("filters-open").click();
  const sheet = page.getByTestId("filter-sheet");
  await expect(sheet.getByRole("heading", { name: "Filtrlar" })).toBeVisible();
  await sheet.locator("label", { hasText: "Blister bilan sotiladi" }).click();
  await expect(sheet.getByRole("button", { name: "Filtrni olib tashlash: Blister bilan sotiladi" })).toBeVisible();
  await sheet.getByTestId("filters-apply-mobile").click();
  await expect(page).toHaveURL(/partial=1/);
  await expect(sheet).toBeHidden();
  await expect(page.getByTestId("filters-open")).toContainText("1");
  // Esc bilan yopiladi
  await page.getByTestId("filters-open").click();
  await page.keyboard.press("Escape");
  await expect(page.getByTestId("filter-sheet")).toBeHidden();
});

test("karta: «Savatga» — savat belgisi va M5", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto("/katalog/vitamins");
  const card = page.getByTestId("product-card").first();
  await card.getByRole("button", { name: /savatga qo‘shish/ }).click();
  await expect(page.getByTestId("cart-toast")).toBeVisible();
  await expect(page.getByTestId("cart-badge").first()).toHaveText("1");
});

test("karta: yurak — mehmonni kirish sahifasiga yuboradi", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto("/katalog/vitamins");
  await page.getByTestId("product-card").first().getByRole("button", { name: "Sevimlilarga qo‘shish" }).click();
  await expect(page).toHaveURL(/\/kirish\?next=%2Fkatalog%2Fvitamins/);
});

test("filial tanlovi mahsulot kartasidagi mavjudlik matniga ta’sir qiladi", async ({ page, context }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  const res = await page.request.get("http://localhost:8080/api/v1/branches");
  const branches = ((await res.json()) as { items: { id: number; name: string; is_24_7: boolean; status: string }[] }).items.filter((b) => b.status === "active");
  const b = branches.find((x) => x.name.includes("Chilonzor")) ?? branches[1];
  await page.goto("/");
  await context.addCookies([{ name: "dg_branch", value: encodeURIComponent(JSON.stringify({ id: b.id, name: b.name, is247: b.is_24_7, mode: "pickup" })), url: new URL(page.url()).origin }]);
  await page.goto("/katalog/vitamins?in_branch=1");
  const district = b.name.replace(/^DarmonGo\s*[—–-]\s*/, "").replace(/\s*\([^)]*\)\s*$/, "");
  await expect(page.getByTestId("filter-panel").first().getByText(`${district} filialida bor`)).toBeVisible();
  const cards = page.getByTestId("product-card");
  if ((await cards.count()) > 0) await expect(cards.getByText(`${district}da bor`).first()).toBeVisible();
});

// S14 dizayn izohi: «Pin bosilganda filial kartasi ochiladi»; mobil — «Xarita» tabida pastda tanlangan filial kartasi (jurnal §28).
test("S14: xaritada belgi bosilsa — filial kartasi (desktop: xarita ustida, × va xarita bo‘shlig‘i yopadi)", async ({ page }) => {
  const res = await page.request.get(`${API}/products/10/availability`);
  const names = new Map(((await res.json()) as { items: { id: number; name: string }[] }).items.map((b) => [String(b.id), shortBranchName(b.name)]));
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto("/mahsulot/10/filiallar");
  const map = page.getByRole("region", { name: /xarita/i });
  await expect(map.locator(".leaflet-marker-icon").first()).toBeVisible();
  const card = page.getByTestId("map-card");
  await expect(card).toBeHidden();
  await expect(page.getByTestId("map-hint")).toBeHidden(); // izoh faqat mobilda

  await expect.poll(() => freePin(page)).not.toBeNull();
  const a = (await freePin(page))!;
  await page.locator(`[data-pin-id="${a}"]`).click();
  await expect(card).toBeVisible();
  await expect(card).toContainText(names.get(a)!);
  await expect(card.getByRole("button", { name: "Shu filialdan olish" })).toBeVisible();
  await expect(page.locator(`[data-pin-id="${a}"] path[fill="#4DD0E1"]`)).toBeVisible(); // bosilgan belgi faol
  // Karta xarita ichida, pastda; mualliflik qatori ochiq
  const box = (await map.boundingBox())!;
  const c = (await card.boundingBox())!;
  const attr = (await map.locator(".leaflet-control-attribution").boundingBox())!;
  expect(c.y).toBeGreaterThan(box.y + box.height / 2);
  expect(c.y + c.height).toBeLessThanOrEqual(attr.y + 1);
  expect(c.x).toBeGreaterThanOrEqual(box.x);
  expect(c.x + c.width).toBeLessThanOrEqual(box.x + box.width);

  await card.getByTestId("map-card-close").click();
  await expect(card).toBeHidden();

  // Yana bosilsa — ochiladi; xaritaning bo‘sh joyi bosilsa — yopiladi
  await page.locator(`[data-pin-id="${a}"]`).click();
  await expect(card).toBeVisible();
  await expect.poll(() => emptyMapPoint(page)).not.toBeNull();
  const pt = (await emptyMapPoint(page))!;
  await page.mouse.click(pt.x, pt.y);
  await expect(card).toBeHidden();

  // «Shu filialdan olish» kartadan ham ishlaydi — filial tanlanadi va mahsulot sahifasiga qaytiladi
  await page.locator(`[data-pin-id="${a}"]`).click();
  await card.getByRole("button", { name: "Shu filialdan olish" }).click();
  await expect(page).toHaveURL(/\/mahsulot\/10$/);
  const cookie = (await page.context().cookies()).find((k) => k.name === "dg_branch");
  expect(JSON.parse(decodeURIComponent(cookie!.value)).id).toBe(Number(a));
});

test("S14 mobil: «Xarita» tabida pastda tanlangan filial kartasi (filial ro‘yxatda bo‘lmasa — izoh)", async ({ page, context }) => {
  const res = await page.request.get(`${API}/products/10/availability`);
  const items = ((await res.json()) as { items: { id: number; name: string; is_24_7: boolean; available_units: number }[] }).items.filter((b) => b.available_units > 0);
  const [a, b] = [items[0], items.find((x, i) => i > 0 && items.every((y) => y === x || !y.name.includes(x.name)))!];
  // Tanlangan filial — A (mavjud)
  await page.goto("/");
  await context.addCookies([
    { name: "dg_branch", value: encodeURIComponent(JSON.stringify({ id: a.id, name: a.name, is247: a.is_24_7, mode: "pickup" })), url: new URL(page.url()).origin },
  ]);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/mahsulot/10/filiallar");
  const view = page.getByRole("radiogroup", { name: "Ko‘rinish" });
  await view.getByText("Xarita", { exact: true }).click();
  const map = page.getByRole("region", { name: /xarita/i });
  await expect(map.locator(".leaflet-marker-icon").first()).toBeVisible();
  const card = page.getByTestId("map-card");
  const hint = page.getByTestId("map-hint");
  await expect(card).toBeVisible();
  await expect(card).toContainText(shortBranchName(a.name));
  await expect(card.getByTestId("map-card-close")).toBeHidden(); // mobilda karta doim — yopish tugmasi yo‘q
  const box = (await map.boundingBox())!;
  expect((await card.boundingBox())!.y).toBeGreaterThanOrEqual(box.y + box.height); // xarita ostida

  // Qidiruvda faqat B qoldi — tanlangan filial ro‘yxatda yo‘q: izoh; B belgisi bosilsa — B kartasi
  await page.getByRole("searchbox", { name: "Manzil yoki tuman" }).fill(b.name);
  await expect(hint).toHaveText("Filial ma’lumoti uchun xaritadagi belgini bosing");
  await expect(card).toHaveCount(0);
  await expect.poll(() => freePin(page)).toBe(String(b.id));
  await page.locator(`[data-pin-id="${b.id}"]`).click();
  await expect(card).toContainText(shortBranchName(b.name));
  await expect(hint).toHaveCount(0);

  await view.getByText("Ro‘yxat", { exact: true }).click();
  await expect(card).toBeHidden();
});

test("S04: qidiruv — tablar va natijalar", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto("/qidiruv?q=paracetamol");
  await expect(page.getByRole("heading", { level: 1 })).toHaveText("«paracetamol» bo‘yicha");
  await expect(page.getByRole("link", { name: /^Dorilar \d+$/ })).toHaveAttribute("aria-current", "page");
  await expect(page.getByTestId("info-card")).toContainText("Paracetamol");
  await page.getByRole("link", { name: /^Moddalar \d+$/ }).click();
  await expect(page).toHaveURL(/tab=substances/);
  await expect(page.getByTestId("name-columns")).toContainText("Paracetamol");
});

test("S04: hech narsa topilmadi — bo‘sh holat", async ({ page }) => {
  await page.goto("/qidiruv?q=zzzqqqxx");
  await expect(page.getByTestId("empty-state")).toContainText("hech narsa topilmadi");
});

test("S06 → S07: brend harfi va brend sahifasi", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto("/brendlar");
  await page.getByRole("navigation", { name: "Alifbo" }).getByRole("link", { name: "N", exact: true }).click();
  await expect(page).toHaveURL(/letter=N/);
  await page.getByTestId("name-columns").getByRole("link", { name: /Nurofen/ }).click();
  await expect(page.getByRole("heading", { level: 1 })).toHaveText("Nurofen");
  await expect(page.getByTestId("info-card")).toContainText("Nurofen — Buyuk Britaniya");
  await expect(page.getByTestId("product-card").first()).toBeVisible();
});

test("S05, S08, S10, S11, S12: ma’lumotnomalar ochiladi", async ({ page }) => {
  await page.goto("/dorilar/p");
  await expect(page.getByRole("heading", { level: 1 })).toHaveText("Dorilar: «P» harfi");
  await expect(page.getByTestId("name-columns").getByRole("link").first()).toBeVisible();
  await page.goto("/ishlab-chiqaruvchilar?country=Germaniya");
  await expect(page.getByTestId("name-columns")).toContainText("Bayer");
  await page.goto("/dori-shakllari");
  await page.getByRole("link", { name: /Tabletka/ }).first().click();
  await expect(page.getByRole("heading", { level: 1 })).toHaveText("Tabletka");
  await page.goto("/moddalar?letter=P");
  await page.getByTestId("name-columns").getByRole("link", { name: /^Paracetamol/ }).first().click();
  await expect(page).toHaveURL(/\/moddalar\/paracetamol/);
  await expect(page.getByTestId("info-card")).toContainText("Ta’sir qiluvchi modda: Paracetamol");
});

test("S01: bosh sahifa — banner, maxsus toifalar tablari, alifbo", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto("/");
  await expect(page.getByRole("region", { name: "Aksiya bannerlari" })).toBeVisible();
  const tab = page.getByRole("tab", { name: "Narxi tushdi" });
  await tab.click();
  await expect(tab).toHaveAttribute("aria-selected", "true");
  await expect(page.getByRole("tabpanel").getByTestId("product-card").first()).toBeVisible();
  await page.getByRole("link", { name: "P", exact: true }).click();
  await expect(page).toHaveURL(/\/dorilar\/p$/);
});

test("404: noma’lum toifa va brend", async ({ page }) => {
  for (const p of ["/katalog/yoq-toifa", "/brendlar/Yoq-brend", "/dorilar/%D0%96"]) {
    const r = await page.goto(p);
    expect(r?.status(), p).toBe(404);
  }
});
