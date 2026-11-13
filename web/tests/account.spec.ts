import { expect, test, type APIRequestContext } from "@playwright/test";
import { API, emptyMapPoint, freePin, login } from "./helpers";

// 4-bosqich: kabinet (S22–S27c, M7) va dorixonalar (S28, S29) — barcha amallar API bilan.
test.describe.configure({ mode: "serial" });

const PHONE = `+99894${String(Math.floor(1_000_000 + Math.random() * 8_999_999))}`;

async function staffToken(req: APIRequestContext) {
  const r = await req.post(`${API}/admin/auth/login`, { data: { username: "admin", password: "DarmonGo2026!" } });
  return ((await r.json()) as { access_token: string }).access_token;
}

async function createOrder(req: APIRequestContext, token: string, data: Record<string, unknown>) {
  const r = await req.post(`${API}/orders`, {
    headers: { Authorization: `Bearer ${token}`, "Idempotency-Key": crypto.randomUUID() },
    data: { items: [{ product_id: 1, mode: "pack", qty: 1 }], fulfillment: "pickup", payment_method: "cash", ...data },
  });
  expect(r.status()).toBe(201);
  return ((await r.json()) as { id: number }).id;
}

test("S22: ism va til — PATCH /me; menyu va faol buyurtmalar", async ({ page, context, baseURL }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await login(context, baseURL!, PHONE);
  await page.goto("/profil");
  await expect(page.getByTestId("account-menu")).toBeVisible();
  await page.getByTestId("profile-name").fill("Umar");
  await page.getByTestId("profile-save").click();
  await expect(page.getByTestId("profile-msg")).toHaveText("Saqlandi");
  await expect(page.getByTestId("account-menu")).toContainText("Umar");

  // Til: rus tiliga o‘tadi va sahifa /ru da ochiladi
  await page.getByTestId("profile-form").getByText("Русский").click();
  await page.getByTestId("profile-save").click();
  await expect(page).toHaveURL(/\/ru\/profil$/);
  await expect(page.getByRole("heading", { level: 1 })).toHaveText("Профиль");
  await page.waitForLoadState("networkidle"); // hydration tugaguncha — aks holda segment bosilishi React holatiga yetmaydi
  await page.getByTestId("profile-form").getByText("O‘zbekcha").click();
  await page.getByTestId("profile-save").click();
  await expect(page).toHaveURL(/\/\/[^/]+\/profil$/);
  await expect(page.getByRole("heading", { level: 1 })).toHaveText("Profil");
});

test("S22b/S22c: manzil qo‘shish, tahrirlash, o‘chirish", async ({ page, context, baseURL }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await context.grantPermissions(["geolocation"]);
  await context.setGeolocation({ latitude: 41.3611, longitude: 69.2851 });
  await login(context, baseURL!, PHONE);
  await page.goto("/profil/manzillar");
  await expect(page.getByTestId("empty-state")).toContainText("Saqlangan manzil yo‘q");
  await page.getByTestId("address-add").click();
  await expect(page).toHaveURL(/\/profil\/manzillar\/yangi$/);

  await page.getByTestId("address-save").click();
  await expect(page.getByTestId("address-form")).toContainText("Manzilni kiriting");
  await page.getByTestId("address-text").fill("Yunusobod tumani, Amir Temur ko‘chasi, 108");
  await page.getByRole("button", { name: "Joylashuvim" }).click();
  await expect(page.getByTestId("zone-status")).toContainText("Manzil yetkazish hududida");
  await page.getByLabel("Xonadon yoki ofis").fill("45");
  await page.getByLabel("Podyezd").fill("2");
  await page.getByTestId("address-save").click();

  await expect(page).toHaveURL(/\/profil\/manzillar$/);
  const card = page.getByTestId("address-card");
  await expect(card).toHaveCount(1);
  await expect(card).toContainText("Uy");
  await expect(card).toContainText("Asosiy");
  await expect(card).toContainText("45-xonadon, 2-podyezd");

  await card.getByRole("link", { name: "Tahrirlash" }).click();
  await page.getByText("Ish", { exact: true }).click();
  await page.getByTestId("address-save").click();
  await expect(page).toHaveURL(/\/profil\/manzillar$/);
  await expect(page.getByTestId("address-card")).toContainText("Ish");

  await page.getByTestId("address-delete").click();
  await page.getByTestId("address-delete-confirm").click();
  await expect(page.getByTestId("empty-state")).toBeVisible();
});

test("S23/S24/M7: buyurtmalar tablari, tafsilot, bekor qilish, qayta buyurtma", async ({ page, context, baseURL }) => {
  test.setTimeout(90_000);
  await page.setViewportSize({ width: 1440, height: 900 });
  const token = await login(context, baseURL!, PHONE);

  // Yakunlangan buyurtma: tayyor bo‘lishini kutib, filial kod bilan topshiradi
  const done = await createOrder(page.request, token, {});
  const staff = await staffToken(page.request);
  const status = async () =>
    (await (await page.request.get(`${API}/orders/${done}`, { headers: { Authorization: `Bearer ${token}` } })).json()) as { status: string; pickup_code?: string };
  await expect.poll(async () => (await status()).status, { timeout: 30_000 }).toBe("ready");
  const r = await page.request.patch(`${API}/admin/orders/${done}/status`, {
    headers: { Authorization: `Bearer ${staff}` },
    data: { status: "delivered", code: (await status()).pickup_code },
  });
  expect(r.ok()).toBe(true);

  // Faol buyurtma — bekor qilinadi (M7)
  const active = await createOrder(page.request, token, { auto_demo: false });
  await page.goto("/profil/buyurtmalar");
  await expect(page.getByTestId("tab-active")).toContainText("1");
  await expect(page.getByTestId("order-card")).toHaveCount(1);
  await page.getByTestId("order-card").getByRole("link", { name: "Tafsilotlar" }).click();
  await expect(page).toHaveURL(new RegExp(`/profil/buyurtmalar/${active}$`));
  await expect(page.getByTestId("order-head")).toHaveText("Buyurtma qabul qilindi");
  await page.getByTestId("cancel-open").click();
  await page.getByTestId("cancel-confirm").click();
  await expect(page.getByTestId("order-status")).toHaveText("Bekor qilindi");
  await expect(page.getByTestId("cancel-open")).toHaveCount(0);

  await page.goto("/profil/buyurtmalar?tab=cancelled");
  await expect(page.getByTestId("order-card")).toHaveCount(1);
  await page.goto("/profil/buyurtmalar?tab=completed");
  const card = page.getByTestId("order-card");
  await expect(card).toHaveCount(1);
  await expect(card.getByTestId("order-status")).toHaveText("Topshirildi");

  // Qayta buyurtma → savatda shu mahsulot
  await page.evaluate(() => localStorage.removeItem("dg_cart"));
  await card.getByTestId("reorder").click();
  await expect(page).toHaveURL(/\/savat$/);
  expect(await page.evaluate(() => JSON.parse(localStorage.getItem("dg_cart") ?? "[]"))).toEqual([expect.objectContaining({ product_id: 1, mode: "pack", qty: 1 })]);

  // S27 — topshirilgan buyurtma cheki
  await page.goto("/profil/cheklar");
  await expect(page.getByTestId("receipts-table")).toContainText("DG-");
  await expect(page.getByTestId("receipt-soon").first()).toBeVisible();
});

test("S25: sevimlilar — qo‘shish, «Hammasini savatga», olib tashlash", async ({ page, context, baseURL }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await login(context, baseURL!, PHONE);
  await page.goto("/mahsulot/6");
  await page.getByRole("button", { name: /sevimli/i }).first().click();
  await page.goto("/profil/sevimlilar");
  await expect(page.getByTestId("fav-grid").locator("li")).toHaveCount(1);
  await page.evaluate(() => localStorage.removeItem("dg_cart"));
  await page.getByTestId("fav-add-all").click();
  await expect(page.getByTestId("fav-added")).toContainText("1 ta mahsulot savatga qo‘shildi");
  await page.getByTestId("fav-grid").getByRole("button", { name: /sevimli/i }).click();
  await expect(page.getByTestId("empty-state")).toContainText("Sevimlilar ro‘yxati bo‘sh");
});

test("S26: retseptdagi dori savatga, e-retsept raqami eslab qolinadi", async ({ page, context, baseURL }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await login(context, baseURL!, PHONE);
  await page.goto("/profil/retseptlar");
  const active = page.getByTestId("rx-card").filter({ has: page.getByTestId("rx-to-cart") });
  await expect(active).toHaveCount(1);
  const number = ((await active.locator("h2").textContent()) ?? "").replace(/^\D+/, "").trim();
  await page.evaluate(() => localStorage.removeItem("dg_cart"));
  await active.getByTestId("rx-to-cart").click();
  await expect(page).toHaveURL(/\/savat$/);
  expect(await page.evaluate(() => JSON.parse(sessionStorage.getItem("dg_checkout") ?? "{}").erx_id)).toBe(number);
  await expect(page.getByTestId("cart-row").first()).toBeVisible();
});

/** O‘qilmagan bildirishnoma (avto-demo vaqtiga bog‘liq emas): yangi buyurtma — «qabul qilindi», bekor qilish — «bekor qilindi». */
async function unreadNotifications(req: APIRequestContext, token: string) {
  const id = await createOrder(req, token, { auto_demo: false });
  const r = await req.post(`${API}/orders/${id}/cancel`, { headers: { Authorization: `Bearer ${token}` } });
  expect(r.status(), await r.text()).toBe(200);
}

const READ_ALL_TITLE = "Hammasini o‘qilgan deb belgilaysizmi?";

test("S27b/S27c: bildirishnomalar (tasdiq oynasi), sozlamalar, chiqish", async ({ page, context, baseURL }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  const token = await login(context, baseURL!, PHONE);
  await unreadNotifications(page.request, token);
  await page.goto("/profil/bildirishnomalar");
  await expect(page.getByTestId("notif-unread").first()).toBeVisible();
  await expect(page.getByTestId("read-all-icon")).toBeHidden(); // ✓✓ — faqat mobilda
  // Dizayndagi havola → tasdiq oynasi (foydalanuvchi talabi, jurnal §27)
  await page.getByTestId("read-all").click();
  const dlg = page.getByRole("dialog", { name: READ_ALL_TITLE });
  await expect(dlg).toBeVisible();
  await dlg.getByTestId("read-all-confirm").click();
  await expect(dlg).toBeHidden();
  await expect(page.getByTestId("notif-unread")).toHaveCount(0);
  await expect(page.getByTestId("count-notifications")).toHaveCount(0);

  await page.goto("/profil/sozlamalar");
  const toggle = page.getByTestId("toggle-marketing_opt_in");
  await expect(toggle).toHaveAttribute("aria-checked", "false");
  const saved = page.waitForResponse((r) => r.url().includes("/me/settings") && r.request().method() === "PATCH");
  await toggle.click();
  expect((await saved).ok()).toBe(true);
  await page.reload();
  await expect(page.getByTestId("toggle-marketing_opt_in")).toHaveAttribute("aria-checked", "true");

  await page.getByTestId("settings").getByTestId("logout").click();
  await expect(page).toHaveURL(/\/$/);
  await page.goto("/profil");
  await expect(page).toHaveURL(/\/kirish\?next=%2Fprofil/);
});

test("S27b mobil: ✓✓ sarlavha yonida, «Ortga» yubormaydi, xatoda qayta urinish", async ({ page, context, baseURL }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  const token = await login(context, baseURL!, `+99894${String(Math.floor(1_000_000 + Math.random() * 8_999_999))}`);
  await unreadNotifications(page.request, token);
  const posts: string[] = [];
  page.on("request", (r) => {
    if (r.method() === "POST" && r.url().includes("/notifications/read-all")) posts.push(r.url());
  });
  await page.goto("/profil/bildirishnomalar");
  await expect(page.getByTestId("notif-unread").first()).toBeVisible();

  // Pastdagi katta tugma yo‘q: shu nomdagi yagona ko‘rinadigan tugma — sarlavha yonidagi ✓✓ (44 px, o‘ng chetda, sarlavha bilan bir qatorda)
  const icon = page.getByTestId("read-all-icon");
  await expect(page.getByRole("button", { name: "Hammasini o‘qilgan deb belgilash" })).toHaveCount(1);
  await expect(icon).toBeVisible();
  await expect(icon).toHaveAccessibleName("Hammasini o‘qilgan deb belgilash");
  await expect(page.getByTestId("read-all")).toBeHidden();
  const h1 = (await page.getByRole("heading", { level: 1 }).boundingBox())!;
  const ib = (await icon.boundingBox())!;
  expect(ib.width).toBeGreaterThanOrEqual(44);
  expect(Math.abs(ib.y + ib.height / 2 - (h1.y + h1.height / 2))).toBeLessThan(6);
  expect(ib.x).toBeGreaterThan(h1.x + h1.width);
  expect(ib.x + ib.width).toBeLessThanOrEqual(390);

  // «Ortga» — hech narsa yubormaydi
  await icon.click();
  const dlg = page.getByRole("dialog", { name: READ_ALL_TITLE });
  await expect(dlg).toBeVisible();
  await dlg.getByRole("button", { name: "Ortga" }).click();
  await expect(dlg).toBeHidden();
  expect(posts).toHaveLength(0);

  // Xato — oyna ochiq qoladi, xabar; qayta urinish — hammasi o‘qilgan, ✓✓ yo‘qoladi
  let fail = true;
  await page.route("**/api/proxy/notifications/read-all", (r) => {
    if (!fail) return r.continue();
    fail = false;
    return r.fulfill({ status: 500, json: { error: "internal_error", message: "test" } });
  });
  await icon.click();
  await dlg.getByTestId("read-all-confirm").click();
  await expect(dlg.getByRole("alert")).toHaveText("Belgilab bo‘lmadi. Qayta urinib ko‘ring.");
  await expect(dlg).toBeVisible();
  await dlg.getByTestId("read-all-confirm").click();
  await expect(dlg).toBeHidden();
  await expect(page.getByTestId("notif-unread")).toHaveCount(0);
  await expect(icon).toHaveCount(0);
  expect(posts).toHaveLength(2);
});

test("S28/S29: dorixonalar — qidiruv, tuman, filial sahifasi va tanlash", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto("/dorixonalar");
  await expect(page.getByTestId("branch-row")).toHaveCount(6);
  await page.getByTestId("branch-more").click();
  expect(await page.getByTestId("branch-row").count()).toBeGreaterThan(6);
  await page.getByTestId("branch-search").fill("Chilonzor");
  await expect(page.getByTestId("branch-row").first()).toContainText("Chilonzor");
  await page.getByTestId("branch-search").fill("");
  await page.getByTestId("chip-district").selectOption("Yunusobod");
  for (const row of await page.getByTestId("branch-row").all()) await expect(row).toContainText("Yunusobod");

  await page.getByTestId("branch-row").first().getByRole("link").click();
  await expect(page).toHaveURL(/\/dorixonalar\/\d+$/);
  await expect(page.getByTestId("s29")).toContainText("Har kuni, 24 soat");
  await expect(page.getByTestId("nearby").getByTestId("branch-row").first()).toBeVisible();
  await page.getByTestId("branch-choose").click();
  await expect(page.getByTestId("branch-choose")).toHaveText("Tanlangan");
  const cookie = (await page.context().cookies()).find((c) => c.name === "dg_branch");
  expect(decodeURIComponent(cookie!.value)).toContain('"mode":"pickup"');
});

test("S28: «Eng yaqini» — xaritada joylashuv nuqtasi va eng yaqin filial nomi", async ({ page, context }) => {
  await context.grantPermissions(["geolocation"]);
  await context.setGeolocation({ latitude: 41.34, longitude: 69.28 });
  for (const width of [1440, 390]) {
    await page.setViewportSize({ width, height: 900 });
    await page.goto("/dorixonalar");
    if (width < 600) await page.getByTestId("branches").getByText("Xarita", { exact: true }).click();
    const map = page.getByRole("region", { name: /xarita/i });
    await expect(map.locator(".leaflet-marker-icon").first()).toBeVisible();
    await expect(map.locator(".dg-me")).toHaveCount(0);

    await page.getByTestId("chip-nearest").click();
    await expect(map.locator(".dg-me")).toBeVisible();
    // Faol belgi — ro‘yxatdagi «Eng yaqin» filial, nomi doim ko‘rinadi
    const label = map.locator(".leaflet-tooltip.dg-pin-label");
    await expect(label).toHaveCount(1);
    const name = (await label.textContent())!.trim();
    if (width >= 600) await expect(page.getByTestId("branch-row").first()).toContainText(name);
    else await expect(page.getByTestId("map-card")).toContainText(name); // mobil «Xarita» tabi: pastda faol filial kartasi
    // Nuqta va eng yaqin filial xaritada ko‘rinadi (ramkadan chiqmaydi)
    const box = (await map.boundingBox())!;
    for (const el of [map.locator(".dg-me"), label]) {
      const b = (await el.boundingBox())!;
      expect(b.x).toBeGreaterThanOrEqual(box.x);
      expect(b.y).toBeGreaterThanOrEqual(box.y);
      expect(b.x + b.width).toBeLessThanOrEqual(box.x + box.width);
      expect(b.y + b.height).toBeLessThanOrEqual(box.y + box.height);
    }

    await page.getByTestId("chip-nearest").click();
    await expect(map.locator(".dg-me")).toHaveCount(0);
    await expect(label).toHaveCount(0);
    if (width < 600) await expect(page.getByTestId("map-hint")).toBeVisible();
  }
});

// S14 dagi kabi (dizayn izohi «Pin bosilganda filial kartasi ochiladi») — S28 da foydalanuvchi talabi bilan (jurnal §28).
test("S28: xaritada belgi bosilsa — filial kartasi (desktop: xarita ustida; mobil: xarita ostida, bosilsa filial sahifasi)", async ({ page }) => {
  const res = await page.request.get(`${API}/branches`);
  const names = new Map(((await res.json()) as { items: { id: number; name: string }[] }).items.map((b) => [String(b.id), b.name.replace(/^DarmonGo\s*[—–-]\s*/, "DarmonGo ")]));
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto("/dorixonalar");
  const map = page.getByRole("region", { name: /xarita/i });
  await expect(map.locator(".leaflet-marker-icon").first()).toBeVisible();
  const card = page.getByTestId("map-card");
  await expect(card).toHaveCount(0); // faol belgi yo‘q («Eng yaqini» o‘chiq)
  await expect(page.getByTestId("map-hint")).toBeHidden();

  await expect.poll(() => freePin(page)).not.toBeNull();
  const a = (await freePin(page))!;
  await page.locator(`[data-pin-id="${a}"]`).click();
  await expect(card).toBeVisible();
  await expect(card.getByRole("heading")).toHaveText(names.get(a)!);
  await expect(page.locator(`[data-pin-id="${a}"] path[fill="#4DD0E1"]`)).toBeVisible();
  await expect(map.locator(".leaflet-tooltip.dg-pin-label")).toHaveCount(1); // faol belgi nomi
  await expect(page.getByTestId("branch-row")).toHaveCount(6); // karta ro‘yxat qatorlariga qo‘shilmaydi
  const box = (await map.boundingBox())!;
  const c = (await card.boundingBox())!;
  const attr = (await map.locator(".leaflet-control-attribution").boundingBox())!;
  expect(c.y).toBeGreaterThan(box.y + box.height / 2);
  expect(c.y + c.height).toBeLessThanOrEqual(attr.y + 1);

  // Kartadan filialni tanlash (havola ustidagi tugma)
  await card.getByTestId("branch-pick").click();
  await expect(card.getByTestId("branch-pick")).toHaveText("Tanlangan");
  await card.getByTestId("map-card-close").click();
  await expect(card).toBeHidden();
  await page.locator(`[data-pin-id="${a}"]`).click();
  await expect(card).toBeVisible();
  await expect.poll(() => emptyMapPoint(page)).not.toBeNull();
  const pt = (await emptyMapPoint(page))!;
  await page.mouse.click(pt.x, pt.y);
  await expect(card).toBeHidden();

  // Mobil: «Xarita» tabida izoh → belgi bosilsa karta (× yo‘q) → karta bosilsa filial sahifasi
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/dorixonalar");
  await page.getByTestId("branches").getByText("Xarita", { exact: true }).click();
  await expect(map.locator(".leaflet-marker-icon").first()).toBeVisible();
  await expect(page.getByTestId("map-hint")).toHaveText("Filial ma’lumoti uchun xaritadagi belgini bosing");
  await expect.poll(() => freePin(page)).not.toBeNull();
  const m = (await freePin(page))!;
  await page.locator(`[data-pin-id="${m}"]`).click();
  await expect(card).toBeVisible();
  await expect(card.getByRole("heading")).toHaveText(names.get(m)!);
  await expect(page.getByTestId("map-hint")).toHaveCount(0);
  await expect(card.getByTestId("map-card-close")).toBeHidden();
  const mb = (await map.boundingBox())!;
  expect((await card.boundingBox())!.y).toBeGreaterThanOrEqual(mb.y + mb.height);
  await card.getByRole("link").click();
  await expect(page).toHaveURL(new RegExp(`/dorixonalar/${m}$`));
});
