import { expect, test, type APIRequestContext, type BrowserContext, type Page } from "@playwright/test";
import { API, login, prepare, seedCart, staffLogin } from "./helpers";

// 3-bosqich: xarid yo‘li — WEB_TZ §13 E2E 1–4, M4, S21 (noto‘g‘ri kod), S40b holatlari.
test.describe.configure({ mode: "serial" });

const randomPhone = () => `+99893${String(Math.floor(1_000_000 + Math.random() * 8_999_999))}`;

async function staffToken(req: APIRequestContext) {
  const r = await req.post(`${API}/admin/auth/login`, { data: { username: "admin", password: "DarmonGo2026!" } });
  return ((await r.json()) as { access_token: string }).access_token;
}

async function orderStatus(req: APIRequestContext, token: string, id: number) {
  const r = await req.get(`${API}/orders/${id}`, { headers: { Authorization: `Bearer ${token}` } });
  return (await r.json()) as { status: string; pickup_code?: string; courier?: { lat: number; lng: number; progress: number } | null };
}

async function setBranch(context: BrowserContext, page: Page, v: Record<string, unknown>) {
  await context.addCookies([{ name: "dg_branch", value: encodeURIComponent(JSON.stringify(v)), url: new URL(page.url()).origin }]);
}

const orderIdFrom = (url: string) => Number(url.match(/\/buyurtma\/(\d+)/)?.[1]);

test("E2E 1: mehmon → savat → kirish → olib ketish, naqd → olish kodi", async ({ page }) => {
  test.setTimeout(90_000);
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto("/mahsulot/10");
  await page.getByTestId("pdp-add").click();
  await expect(page.getByTestId("cart-badge").first()).toHaveText("1");

  await page.goto("/savat");
  await page.getByTestId("cart-fulfillment").getByText("Olib ketish").click();
  await expect(page.getByTestId("cart-branch")).toContainText("filiali yig‘adi");
  await page.getByTestId("summary-submit").click();

  // S21 → S21b → S21c
  await expect(page).toHaveURL(/\/kirish\?next=%2Frasmiylashtirish/);
  await page.locator("#phone").fill(randomPhone().slice(4));
  await page.getByTestId("login-request").click();
  await page.getByLabel("1-raqam").fill("1111");
  await expect(page.getByTestId("login-profile")).toBeVisible();
  await page.getByLabel("Ism").fill("Umar");
  await page.getByTestId("login-profile-save").click();

  // S16
  await expect(page).toHaveURL(/\/rasmiylashtirish$/);
  await expect(page.getByTestId("chosen-branch")).toBeVisible();
  await expect(page.getByTestId("summary-total")).not.toHaveText("…");
  await page.getByTestId("summary-submit").click();

  // S18 — naqd
  await expect(page).toHaveURL(/\/rasmiylashtirish\/tolov$/);
  await page.getByTestId("pay-methods").getByText("Naqd pul").click();
  await expect(page.getByTestId("pay-summary")).toContainText("Naqd pul");
  await page.getByTestId("pay-summary-submit").click();

  // S19 — olish kodi
  await expect(page).toHaveURL(/\/buyurtma\/\d+\/qabul-qilindi$/);
  await expect(page.getByRole("heading", { level: 1 })).toHaveText("Buyurtma qabul qilindi");
  await expect(page.getByTestId("order-code")).toHaveAttribute("aria-label", /^\d \d \d \d$/);
  // Savatdan buyurtmaga kirgan qatorlar olib tashlangan
  await expect(page.getByTestId("cart-badge")).toHaveCount(0);
});

test("E2E 2: yetkazish, onlayn to‘lov → kuzatish, kuryer harakati", async ({ page, context, baseURL }) => {
  test.setTimeout(120_000);
  await page.setViewportSize({ width: 1440, height: 900 });
  const token = await login(context, baseURL!);
  await seedCart(page, [{ product_id: 1, mode: "pack", qty: 2, selected: true }]);
  await page.goto("/");
  await setBranch(context, page, { id: 10, name: "DarmonGo — Mustaqillik maydoni", is247: true, mode: "delivery", lat: 41.3111, lng: 69.2797 });

  await page.goto("/savat");
  await expect(page.getByTestId("cart-fulfillment").getByRole("radio", { name: "Yetkazib berish" })).toBeChecked();
  await page.getByTestId("summary-submit").click();

  // S17
  await expect(page).toHaveURL(/\/rasmiylashtirish$/);
  await page.getByTestId("address-input").fill("Amir Temur ko‘chasi, 108");
  await expect(page.getByTestId("delivery-info")).toContainText("Taxminiy vaqt");
  await page.getByTestId("summary-submit").click();

  // S18 — naqd yetkazishda taqiqlangan (D-54), Payme standart
  await expect(page.getByTestId("pay-methods").getByRole("radio", { name: /Naqd pul/ })).toBeDisabled();
  await expect(page.getByTestId("pay-methods").getByRole("radio", { name: /Payme/ })).toBeChecked();
  await page.getByTestId("pay-summary-submit").click();

  await expect(page).toHaveURL(/\/qabul-qilindi$/);
  const id = orderIdFrom(page.url());
  await page.getByTestId("track-order").click();

  // S20 — holatlar shkalasi; yo‘lda bo‘lganda kuryer kartasi va daqiqalar
  await expect(page).toHaveURL(new RegExp(`/buyurtma/${id}$`));
  await expect(page.getByTestId("timeline")).toBeVisible();
  await expect(page.getByTestId("courier")).toBeVisible({ timeout: 45_000 });
  await expect(page.getByTestId("order-head")).toHaveText(/daqiqada yetib keladi/);
  await expect(page.getByTestId("track-code")).toHaveText(/^\d{4}$/);

  // Kuryer harakatlanadi (simulyatsiya): koordinata vaqt o‘tib o‘zgaradi
  const a = await orderStatus(page.request, token, id);
  await expect
    .poll(async () => (await orderStatus(page.request, token, id)).courier?.progress ?? 0, { timeout: 20_000 })
    .toBeGreaterThan(a.courier?.progress ?? 0);
});

test("E2E 3: Rx → yetkazish taqiqlanadi → olib ketish → admin: e-retsept va kod → topshirildi", async ({ page, context, baseURL }) => {
  test.setTimeout(120_000);
  await page.setViewportSize({ width: 1440, height: 900 });
  const token = await login(context, baseURL!);
  await seedCart(page, [{ product_id: 9, mode: "pack", qty: 1, selected: true }]);
  await page.goto("/savat");

  await page.getByTestId("cart-fulfillment").getByText("Yetkazib berish").click();
  await expect(page.getByTestId("delivery-blocked")).toContainText("Retseptli dori kuryer orqali yetkazilmaydi");
  await expect(page.getByTestId("summary-submit")).toBeDisabled();
  await page.getByTestId("delivery-blocked").getByRole("button", { name: "Olib ketishni tanlash" }).click();
  await page.getByTestId("summary-submit").click();

  await expect(page.getByTestId("rx-note")).toBeVisible();
  await expect(page.getByTestId("chosen-branch")).toBeVisible();
  await page.getByTestId("summary-submit").click();

  // S18 — e-retsept majburiy
  await expect(page.getByTestId("erx-block")).toBeVisible();
  await page.getByTestId("pay-summary-submit").click();
  await expect(page.getByTestId("erx-block")).toContainText("Elektron retsept raqamini kiriting");
  await page.getByTestId("erx-input").fill("2611-0045-7781");
  await page.getByTestId("pay-methods").getByText("Naqd pul").click();
  await page.getByTestId("pay-summary-submit").click();

  await expect(page).toHaveURL(/\/qabul-qilindi$/);
  await expect(page.getByTestId("rx-reminder")).toBeVisible();
  const id = orderIdFrom(page.url());

  // Admin (A10; buyurtma istalgan filialga tushishi mumkin — Super Admin): tayyor bo‘lishini kutish → e-retsept tekshiruvisiz topshirib bo‘lmaydi → tekshiruv → kod bilan topshirish
  await expect.poll(async () => (await orderStatus(page.request, token, id)).status, { timeout: 30_000 }).toBe("ready");
  const code = (await orderStatus(page.request, token, id)).pickup_code!;
  await staffLogin(context, baseURL!, "admin");
  const admin = await context.newPage();
  await admin.setViewportSize({ width: 1280, height: 900 });
  await admin.goto(`/admin/buyurtmalar/${id}`);
  await expect(admin.getByTestId("admin-order-status")).toHaveText("Tayyor");
  await expect(admin.getByTestId("erx-block")).toContainText("2611-0045-7781");
  await admin.getByTestId("handover-code").fill(code);
  await expect(admin.getByTestId("order-to-delivered")).toBeDisabled();
  await admin.getByTestId("erx-verify").check();
  await expect(admin.getByTestId("erx-verify")).toBeDisabled();
  await admin.getByTestId("order-to-delivered").click();
  await expect(admin.getByTestId("admin-order-status")).toHaveText("Topshirildi");
  await admin.close();

  await page.goto(`/buyurtma/${id}`);
  await expect(page.getByTestId("order-status")).toHaveText("Topshirildi"); // olib ketish — S23/S24 dagidek
  await expect(page.getByTestId("order-head")).toHaveText("Buyurtma berildi");
  await expect(page.getByTestId("order-done")).toContainText("Rahmat! Sog‘ bo‘ling."); // jurnal §29
  await expect(page.getByTestId("order-continue")).toBeVisible();
});

test("E2E 4: bekor qilish — qabul qilingan buyurtma; yig‘ish boshlangach — taqiqlanadi", async ({ page, context, baseURL }) => {
  test.setTimeout(60_000);
  await page.setViewportSize({ width: 390, height: 844 });
  const token = await login(context, baseURL!);
  const create = async () => {
    const r = await page.request.post(`${API}/orders`, {
      headers: { Authorization: `Bearer ${token}`, "Idempotency-Key": crypto.randomUUID() },
      data: { items: [{ product_id: 1, mode: "pack", qty: 1 }], fulfillment: "pickup", payment_method: "cash", auto_demo: false },
    });
    expect(r.status()).toBe(201);
    return ((await r.json()) as { id: number }).id;
  };

  const id = await create();
  await page.goto(`/buyurtma/${id}`);
  await page.getByTestId("cancel-open").click();
  await expect(page.getByRole("dialog")).toContainText("Buyurtma bekor qilinsinmi?");
  await page.getByTestId("cancel-confirm").click();
  await expect(page.getByTestId("order-head")).toHaveText("Buyurtma bekor qilindi");
  await expect(page.getByTestId("cancel-open")).toHaveCount(0);
  // Yakun bloki (jurnal §30): ✕ va tugmalar; o‘zi bekor qilganda ham qisqa xabar (bekor qilish tugmasi sahifa pastida edi)
  await expect(page.getByTestId("order-cancelled")).toBeVisible();
  await expect(page.getByTestId("order-continue")).toBeVisible();
  await expect(page.getByTestId("order-cancel-toast")).toHaveText("Buyurtma bekor qilindi");
  await expect(page.getByTestId("order-done")).toHaveCount(0); // ✓ bloki faqat yetkazildi / berildi holatida
  await expect(page.getByTestId("order-pay")).toHaveText("To‘lanmagan — Naqd"); // naqd: backend `not_charged`, «Filialda to‘lanadi» emas
  expect((await orderStatus(page.request, token, id)).status).toBe("cancelled");

  // Filial yig‘ishni boshlagan (sahifa ochiq turganda) — S40b «endi bekor qilib bo‘lmaydi»
  const id2 = await create();
  await page.goto(`/buyurtma/${id2}`);
  const staff = await staffToken(page.request);
  await page.request.patch(`${API}/admin/orders/${id2}/status`, { headers: { Authorization: `Bearer ${staff}` }, data: { status: "picking" } });
  await page.getByTestId("cancel-open").click();
  await page.getByTestId("cancel-confirm").click();
  await expect(page.getByTestId("cancel-error")).toContainText("Buyurtmani endi bekor qilib bo‘lmaydi");
});

test("M4: 1 bosishda sotib olish — filialdan olib ketish, to‘lov filialda", async ({ page, context, baseURL }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await login(context, baseURL!);
  // Test buyurtmalari olib ketishda zaxirani 24 soat band qiladi — zaxirasi eng ko‘p filialni tanlaymiz
  const av = (await (await page.request.get(`${API}/products/10/availability`)).json()) as { items: { id: number; name: string; available_units: number }[] };
  const best = av.items.reduce((x, y) => (y.available_units > x.available_units ? y : x));
  await context.addCookies([{ name: "dg_branch", value: encodeURIComponent(JSON.stringify({ id: best.id, name: best.name, mode: "pickup" })), url: baseURL! }]);
  await page.goto("/mahsulot/10?buy=1");
  const dlg = page.getByTestId("quick-buy");
  await expect(dlg).toContainText("Filialda to‘lash");
  await expect(page.getByTestId("quick-buy-submit")).toBeEnabled();
  await page.getByTestId("quick-buy-submit").click();
  await expect(page).toHaveURL(/\/qabul-qilindi$/);
  await expect(page.getByTestId("order-code")).toBeVisible();
});

test("M4: mehmon — avval kirish sahifasi", async ({ page }) => {
  await page.goto("/mahsulot/10");
  await page.getByTestId("quick-buy-open").click();
  await expect(page).toHaveURL(/\/kirish\?next=%2Fmahsulot%2F10%3Fbuy%3D1/);
});

test("S21: noto‘g‘ri SMS kod — xato matni; himoyalangan sahifa → kirish", async ({ page }) => {
  await page.goto("/rasmiylashtirish");
  await expect(page).toHaveURL(/\/kirish\?next=%2Frasmiylashtirish/);
  await page.locator("#phone").fill("901234567");
  await page.getByTestId("login-request").click();
  await page.getByLabel("1-raqam").fill("9999");
  await expect(page.getByTestId("login-error")).toContainText("Kod noto‘g‘ri");
});

// S21b (19.11, jurnal §33, W-55): SMS kod kataklari forma markazida — mobil va desktop
test("S21b: SMS kod kataklari markazda — 390 va 1440 px", async ({ page }) => {
  for (const w of [390, 1440]) {
    await page.setViewportSize({ width: w, height: 900 });
    await page.goto("/kirish");
    await page.locator("#phone").fill("901234567");
    await page.getByTestId("login-request").click();
    await expect(page.getByLabel("1-raqam")).toBeVisible();
    const g = await page.locator("fieldset").first().evaluate((fs) => {
      const box = fs.getBoundingClientRect();
      const inputs = [...fs.querySelectorAll("input")].map((i) => i.getBoundingClientRect());
      return { left: inputs[0].left - box.left, right: box.right - inputs[inputs.length - 1].right };
    });
    expect(Math.abs(g.left - g.right), `@${w}: chap ${g.left}, o‘ng ${g.right}`).toBeLessThanOrEqual(1);
  }
});

// Olib ketish (20.11, jurnal §34–35, W-57, W-58, W-60): filialgacha yo‘l — Yandex Xaritalar, yangi oynada.
// S19, S20 va S24 da faqat olib ketish buyurtmasida (yetkazishda yo‘q); S29 «Yo‘nalish olish» ham Yandex.
const YANDEX_ROUTE = /^https:\/\/yandex\.uz\/maps\/\?rtext=~\d+\.\d+,\d+\.\d+&rtt=auto$/;
// Sahifa → yetkazish holatida «route-link» yo‘qligini tekshirishdan oldin kutiladigan blok (S20, S24 brauzerda chiziladi)
const ROUTE_PAGES: Record<string, string> = {
  "/buyurtma/{order}/qabul-qilindi": "track-order",
  "/buyurtma/{order}": "order-details",
  "/profil/buyurtmalar/{order}": "order-place",
};
test("S19/S20/S24/S29: «Yandex’da yo‘l» — olib ketishda bor, yetkazishda yo‘q, yangi oynada", async ({ page, baseURL }) => {
  for (const w of [390, 1440]) {
    await page.setViewportSize({ width: w, height: 900 });
    for (const [path, ready] of Object.entries(ROUTE_PAGES)) {
      await page.goto(await prepare(page, "order-pickup", baseURL!, path));
      const link = page.getByTestId("route-link");
      await expect(link, `${path} @${w}`).toBeVisible();
      await expect(link).toHaveAttribute("href", YANDEX_ROUTE);
      await expect(link).toHaveAttribute("target", "_blank");
      await expect(link).toHaveAttribute("rel", /noopener/);
      await expect(link).toContainText("Yandex’da yo‘l");
      await page.goto(await prepare(page, "order-delivery", baseURL!, path));
      await expect(page.getByTestId(ready)).toBeVisible();
      await expect(page.getByTestId("route-link"), `${path} @${w}: yetkazishda yo‘q`).toHaveCount(0);
    }
  }
  await page.goto("/dorixonalar/1");
  await expect(page.getByRole("link", { name: /Yo‘nalish olish/ })).toHaveAttribute("href", YANDEX_ROUTE);
  await page.goto("/ru/dorixonalar/1");
  await expect(page.getByRole("link", { name: /Построить маршрут/ })).toHaveAttribute("href", YANDEX_ROUTE);
});

test("S15/S40b: hududdan tashqari manzil — olib ketishga o‘tish", async ({ page, context, baseURL }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await login(context, baseURL!);
  await seedCart(page, [{ product_id: 1, mode: "pack", qty: 1, selected: true }]);
  await page.goto("/");
  await setBranch(context, page, { id: 1, name: "DarmonGo — Yunusobod (DG-01)", is247: true, mode: "delivery", lat: 40.5, lng: 68.0 });
  await page.goto("/savat");
  await expect(page.getByTestId("out-of-zone")).toContainText("Bu manzilga hozircha yetkaza olmaymiz");
  await expect(page.getByTestId("summary-submit")).toBeDisabled();
  await page.getByTestId("out-of-zone").getByRole("button", { name: "Olib ketishga o‘tish" }).click();
  await expect(page.getByTestId("cart-fulfillment").getByRole("radio", { name: "Olib ketish" })).toBeChecked();
  await page.getByTestId("summary-submit").click();
  await expect(page.getByTestId("checkout-fulfillment").getByRole("radio", { name: "Olib ketish" })).toBeChecked();
});

test("S15: savat — miqdor, tanlash, o‘chirish, bo‘sh holat", async ({ page }) => {
  await seedCart(page);
  await page.goto("/savat");
  const rows = page.getByTestId("cart-row");
  await expect(rows).toHaveCount(3);
  const total = page.getByTestId("summary-total");
  await expect(total).not.toHaveText("…");
  const before = await total.innerText();
  await rows.first().getByRole("button", { name: "Ko‘paytirish" }).click();
  await expect(total).not.toHaveText(before);
  await page.getByTestId("select-all").uncheck();
  await expect(page.getByTestId("summary-submit")).toBeDisabled();
  await page.getByTestId("select-all").check();
  await page.getByRole("button", { name: "Tanlanganlarni o‘chirish" }).click();
  await expect(page.getByTestId("empty-state")).toContainText("Savat bo‘sh");
});

// S15 (19.11, jurnal §33, W-53): mobilda miqdor va narx rasm ostidan butun kenglikda — stepper chap cheti rasm cheti bilan
// bir chiziqda, rasmdan pastda; planshetda — oldingidek bir qator (stepper matn o‘ngida).
test("S15: mobilda miqdor va narx rasm ostida, planshetda — bir qatorda", async ({ page }) => {
  await seedCart(page, [{ product_id: 1, mode: "pack", qty: 2, selected: true }]);
  for (const w of [360, 390, 768]) {
    await page.setViewportSize({ width: w, height: 900 });
    await page.goto("/savat");
    await expect(page.getByTestId("summary-total")).not.toHaveText("…");
    const g = await page.getByTestId("cart-row").first().evaluate((li) => {
      const r = (sel: string) => li.querySelector(sel)!.getBoundingClientRect();
      const img = r("a[aria-hidden] > *");
      const st = r("[role=group]");
      return { imgLeft: img.left, imgRight: img.right, imgBottom: img.bottom, stLeft: st.left, stTop: st.top };
    });
    if (w < 600) {
      expect(Math.abs(g.stLeft - g.imgLeft), `@${w}: stepper rasm cheti bilan bir chiziqda`).toBeLessThanOrEqual(1);
      expect(g.stTop, `@${w}: stepper rasmdan pastda`).toBeGreaterThanOrEqual(g.imgBottom);
    } else expect(g.stLeft, `@${w}: stepper rasm o‘ngida`).toBeGreaterThan(g.imgRight);
  }
});

// Tor ekranda katta summa: narx qator ichida (sig‘masa — miqdor ostida, o‘ngda), gorizontal aylantirish yo‘q
test("S15: 360–390 px da 6 xonali narx qatordan chiqmaydi", async ({ page }) => {
  await seedCart(page, [
    { product_id: 1, mode: "pack", qty: 30, selected: true },
    { product_id: 10, mode: "unit", qty: 2, selected: true },
  ]);
  for (const w of [360, 375, 390]) {
    await page.setViewportSize({ width: w, height: 900 });
    await page.goto("/savat");
    const prices = page.getByTestId("cart-row-price");
    await expect(prices).toHaveCount(2);
    await expect(prices.first()).not.toHaveText("…");
    const r = await page.evaluate(() =>
      [...document.querySelectorAll<HTMLElement>("[data-testid=cart-row]")].map((li) => {
        const row = li.getBoundingClientRect();
        const p = li.querySelector("[data-testid=cart-row-price]")!.getBoundingClientRect();
        const st = li.querySelector("[aria-label*='miqdor'], .w-\\[112px\\]")!.getBoundingClientRect();
        return { inside: p.right <= row.right - 1 && p.left >= row.left, apart: p.left >= st.right || p.top >= st.bottom - 1, oneLine: p.height < 30 };
      }),
    );
    for (const x of r) expect(x, `@${w}`).toEqual({ inside: true, apart: true, oneLine: true });
    expect(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth), `@${w} gorizontal aylantirish`).toBe(true);
  }
});

// S16: xaritadagi belgini bosib boshqa filialni tanlash (standart — eng yaqin, lekin mijoz istalgan «hammasi bor» filialni tanlay oladi).
// Tanlangan belgi ustida nomi doim ko‘rinadi (dizayn), xarita joyida qoladi, ro‘yxat va «Tanlangan filial» bloki yangilanadi.
test("S16: xaritadagi belgini bosib boshqa filial tanlanadi", async ({ page, context, baseURL }) => {
  test.setTimeout(60_000);
  await login(context, baseURL!, randomPhone());
  await seedCart(page, [{ product_id: 1, mode: "pack", qty: 1, selected: true }]);
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto("/rasmiylashtirish");
  const map = page.getByTestId("branch-map");
  await expect(map.locator(".leaflet-marker-icon").first()).toBeVisible({ timeout: 15_000 });
  const chosen = page.getByTestId("chosen-branch").locator("p").first();
  await expect(chosen).not.toBeEmpty();
  const before = (await chosen.textContent())!.trim();
  await expect(map.locator(".dg-pin-label")).toHaveText(before);

  // Xarita tanlangan filial va eng yaqin tanlasa bo‘ladigan filiallar bilan ochiladi. Tanlab bo‘lmaydiganlari — och kulrang (ink3).
  await expect(map.locator(".leaflet-marker-icon").filter({ has: page.locator("path[fill='#52666D']") }).first()).toBeVisible();
  // Xarita ichidagi boshqa (faol bo‘lmagan, och kulrang emas) belgilarni birma-bir bosamiz — birinchisi tanlanadi
  // Belgilar ekrandagi o‘rni (tartiblangan) — xarita surilsa yoki masshtab o‘zgarsa, o‘zgaradi
  const spots = () =>
    map.evaluate((el) =>
      Array.from(el.querySelectorAll(".leaflet-marker-icon"))
        .map((m) => m.getBoundingClientRect())
        .map((r) => `${Math.round(r.x)},${Math.round(r.y)}`)
        .sort()
        .join(" "),
    );
  const spotsBefore = await spots();
  const points = await map.evaluate((el) => {
    const box = el.getBoundingClientRect();
    return Array.from(el.querySelectorAll<HTMLElement>(".leaflet-marker-icon"))
      .filter((m) => !m.innerHTML.includes("#4DD0E1") && !m.innerHTML.includes("#8FA1A7"))
      .map((m) => m.getBoundingClientRect())
      .map((r) => ({ x: r.x + r.width / 2, y: r.y + r.height / 2 }))
      .filter((p) => p.x > box.left + 50 && p.x < box.right - 50 && p.y > box.top + 50 && p.y < box.bottom - 30);
  });
  expect(points.length).toBeGreaterThan(0);
  let after = before;
  for (const p of points.slice(0, 8)) {
    await page.mouse.click(p.x, p.y);
    await page.waitForTimeout(400);
    after = (await chosen.textContent())!.trim();
    if (after !== before) break;
  }
  expect(after, "xaritadagi belgi bosilganda filial almashdi").not.toBe(before);
  await expect(page.getByTestId("branch-options").locator("label:has(input:checked)")).toContainText(after);
  await expect(map.locator(".dg-pin-label")).toHaveCount(1);
  await expect(map.locator(".dg-pin-label")).toHaveText(after);
  // Xarita joyida qoldi (masshtab o‘zgarmadi) — foydalanuvchi boshqa filialni ham shu ko‘rinishda tanlay oladi
  expect(await spots()).toBe(spotsBefore);
  await expect(page.getByTestId("summary-total")).not.toHaveText("…");
});

// S17 (19.11, jurnal §32): majburiy manzil bo‘sh — pastdagi «To‘lovga o‘tish» bosilsa, sahifa xato maydonga qaytadi.
// Oldin fokus React xato holatini yozishidan oldin qidirilardi: maydon topilmas, mobilda foydalanuvchi pastda qolardi.
// Xato maydonning ramkasi fokusda ham qizil (`danger`), ko‘k emas.
for (const w of [360, 390, 768]) {
  test(`S17 @${w}: bo‘sh manzil — xato maydonga aylantiriladi, fokus va qizil ramka`, async ({ page, baseURL }) => {
    await page.setViewportSize({ width: w, height: 844 });
    await page.goto(await prepare(page, "delivery", baseURL!, "/rasmiylashtirish"));
    const input = page.getByTestId("address-input");
    await expect(input).toHaveValue(/Amir Temur/);
    await input.fill("");
    const submit = page.getByRole("button", { name: "To‘lovga o‘tish" });
    await expect(submit).toBeEnabled();
    await submit.scrollIntoViewIfNeeded();
    if (w < 600) await expect(input).not.toBeInViewport();
    await submit.click();
    await expect(input).toHaveAttribute("aria-invalid", "true");
    await expect(input).toBeFocused();
    await expect(input).toBeInViewport({ ratio: 1 });
    await expect(page.getByText("Manzilni kiriting.", { exact: true })).toBeVisible();
    expect(await input.evaluate((e) => getComputedStyle(e).borderTopColor)).toBe("rgb(214, 69, 69)");
    await expect(page).toHaveURL(/\/rasmiylashtirish$/);
  });
}
