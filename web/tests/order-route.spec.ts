import { expect, test, type APIRequestContext, type Page } from "@playwright/test";
import { pointAlong, routeFromOsrm, type LatLng } from "../lib/route";
import { API, login, staffLogin } from "./helpers";

// S20 — kuryer yo‘li (jurnal §26): marshrut `/api/order-route/{id}` (OSRM), kuryer yo‘l bo‘ylab, «Filial»/«Uy» yorliqlari doim.
// S20 — yakun (jurnal §29): yetkazildi / berildi — ✓, «Rahmat!», «Xaridni davom ettirish» va «Buyurtmalarim»; ochiq sahifada — qisqa xabar.
// S20 — bekor qilindi (jurnal §30): ✕, «Buyurtma bekor qilindi», o‘sha tugmalar, bosqichlarsiz; to‘lov qatori «Pul qaytarildi».
// Marshrut xizmati testda soxtalashtiriladi (tarmoqqa bog‘liq bo‘lmasin); buyurtma qo‘lda boshqariladi (`auto_demo: false`).

const randomPhone = () => `+99894${String(Math.floor(1_000_000 + Math.random() * 8_999_999))}`;
const DEST = { lat: 41.3111, lng: 69.2797, address: "Amir Temur ko‘chasi, 108", apartment: "45" };

type Ord = { id: number; status: string; handover_code?: string; branch: { lat: number; lng: number }; dest_lat: number; dest_lng: number };

async function staffToken(req: APIRequestContext) {
  const r = await req.post(`${API}/admin/auth/login`, { data: { username: "admin", password: "DarmonGo2026!" } });
  return ((await r.json()) as { access_token: string }).access_token;
}

async function createOrder(req: APIRequestContext, token: string, fulfillment: "delivery" | "pickup"): Promise<Ord> {
  const r = await req.post(`${API}/orders`, {
    headers: { Authorization: `Bearer ${token}`, "Idempotency-Key": `${Date.now()}-${Math.random()}` },
    data: {
      items: [{ product_id: 10, mode: "unit", qty: 1 }],
      fulfillment,
      payment_method: fulfillment === "delivery" ? "payme" : "cash",
      auto_demo: false,
      ...(fulfillment === "delivery" ? DEST : { branch_id: 1 }),
    },
  });
  expect(r.status(), await r.text()).toBeLessThan(300);
  return (await r.json()) as Ord;
}

async function setStatus(req: APIRequestContext, staff: string, id: number, status: string, code?: string) {
  const r = await req.patch(`${API}/admin/orders/${id}/status`, { headers: { Authorization: `Bearer ${staff}` }, data: { status, ...(code ? { code } : {}) } });
  expect(r.status(), await r.text()).toBe(200);
}

/** Yetkazish buyurtmasi «Yo‘lda» holatida (filial xodimi qadamlari: yig‘ish → tayyor → yo‘lga). */
async function inTransitOrder(req: APIRequestContext, token: string, staff: string) {
  const o = await createOrder(req, token, "delivery");
  for (const s of ["picking", "ready", "in_transit"]) await setStatus(req, staff, o.id, s);
  return o;
}

/** Leaflet belgisining xaritadagi nuqtasi (iconAnchor): tomchi — pastki o‘rta (14, 34), kuryer — markaz (20, 20). */
async function anchor(page: Page, selector: string, ax: number, ay: number) {
  const b = await page.locator(selector).first().boundingBox();
  if (!b) throw new Error(`belgi topilmadi: ${selector}`);
  return { x: b.x + ax, y: b.y + ay };
}
const BRANCH_PIN = '.leaflet-marker-icon:has(path[fill="#52666D"])';
const HOME_PIN = '.leaflet-marker-icon:has(path[fill="#4DD0E1"])';
const COURIER_PIN = '.leaflet-marker-icon:has(circle[fill="#0F2A33"])';

test("S20 yo‘l: OSRM javobi va yo‘l bo‘ylab nuqta (routeFromOsrm, pointAlong)", () => {
  const from: LatLng = [41.31221, 69.27112];
  const to: LatLng = [41.31108, 69.27969];
  const osrm = { code: "Ok", routes: [{ geometry: { coordinates: [[69.2712, 41.3123], [69.2797, 41.3123], [69.2797, 41.3111]] } }] };
  // OSRM eng yaqin ko‘chadan boshlaydi — filial va uy nuqtalari chetlarga qo‘shiladi; [lng, lat] → [lat, lng]
  expect(routeFromOsrm(osrm, from, to)).toEqual([from, [41.3123, 69.2712], [41.3123, 69.2797], [41.3111, 69.2797], to]);
  expect(routeFromOsrm({ code: "NoRoute", routes: [] }, from, to)).toBeNull();
  expect(routeFromOsrm({ code: "Ok", routes: [{ geometry: { coordinates: [[69.27, 41.31]] } }] }, from, to)).toBeNull();
  expect(routeFromOsrm(null, from, to)).toBeNull();

  // Ekvatorda (cos = 1) «L» yo‘l: 1 + 1 birlik
  const l: LatLng[] = [[0, 0], [0, 1], [1, 1]];
  expect(pointAlong(l, 0)).toEqual([0, 0]);
  expect(pointAlong(l, 0.25)).toEqual([0, 0.5]);
  expect(pointAlong(l, 0.75)).toEqual([0.5, 1]);
  expect(pointAlong(l, 1)).toEqual([1, 1]);
  expect(pointAlong(l, 7)).toEqual([1, 1]);
  expect(pointAlong(l, Number.NaN)).toEqual([0, 0]);
  // Takroriy nuqta (nol uzunlikdagi bo‘lak) xato bermaydi
  expect(pointAlong([[0, 0], [0, 0], [0, 2]], 0.5)).toEqual([0, 1]);
});

test("S20 yo‘l: /api/order-route — faqat o‘z yetkazish buyurtmasi uchun", async ({ context, baseURL, playwright }) => {
  test.setTimeout(60_000);
  const token = await login(context, baseURL!, randomPhone());
  const own = await createOrder(context.request, token, "delivery");
  const pickup = await createOrder(context.request, token, "pickup");

  const anon = await playwright.request.newContext({ baseURL });
  expect((await anon.get(`/api/order-route/${own.id}`)).status()).toBe(401);
  await anon.dispose();

  const get = (id: string | number) => context.request.get(`${baseURL}/api/order-route/${id}`);
  expect((await get("abc")).status()).toBe(404);
  expect((await get(pickup.id)).status()).toBe(404); // olib ketishda yo‘l yo‘q

  // Boshqa mijozning buyurtmasi — 404 (koordinatalar oshkor bo‘lmaydi)
  const other = await playwright.request.newContext();
  const otherToken = await (async () => {
    const phone = randomPhone();
    await other.post(`${API}/auth/otp/request`, { data: { phone } });
    const r = await other.post(`${API}/auth/otp/verify`, { data: { phone, code: "1111", name: "Boshqa", lang: "uz", accept_terms: true } });
    return ((await r.json()) as { access_token: string }).access_token;
  })();
  const foreign = await createOrder(other, otherToken, "delivery");
  await other.dispose();
  expect((await get(foreign.id)).status()).toBe(404);

  // O‘z buyurtmasi: OSRM ga chiqa olsa — yo‘l filialdan boshlanib, uyda tugaydi; chiqa olmasa — 503 (sahifa chiziqsiz ishlaydi)
  const res = await get(own.id);
  expect([200, 503]).toContain(res.status());
  if (res.status() === 200) {
    const { points } = (await res.json()) as { points: LatLng[] };
    expect(points.length).toBeGreaterThan(2);
    expect(points[0]).toEqual([Math.round(own.branch.lat * 1e5) / 1e5, Math.round(own.branch.lng * 1e5) / 1e5]);
    expect(points[points.length - 1]).toEqual([Math.round(own.dest_lat * 1e5) / 1e5, Math.round(own.dest_lng * 1e5) / 1e5]);
  }

  const staff = await staffToken(context.request);
  for (const o of [own, pickup, foreign]) await setStatus(context.request, staff, o.id, "cancelled");
});

for (const w of [1440, 390]) {
  test(`S20 yo‘l: kuryer chiziq bo‘ylab, «Filial» va «Uy» yorliqlari — ${w}px`, async ({ page, context, baseURL }) => {
    test.setTimeout(90_000);
    await page.setViewportSize({ width: w, height: 900 });
    const token = await login(context, baseURL!, randomPhone());
    const staff = await staffToken(page.request);
    const o = await inTransitOrder(page.request, token, staff);

    // «L» shaklidagi yo‘l: filialdan sharqqa, so‘ng uyga
    const corner: LatLng = [o.branch.lat, o.dest_lng];
    const route: LatLng[] = [[o.branch.lat, o.branch.lng], corner, [o.dest_lat, o.dest_lng]];
    let routeCalls = 0;
    await page.route(`**/api/order-route/${o.id}`, (r) => {
      routeCalls++;
      return r.fulfill({ json: { points: route } });
    });
    // Kuryer yo‘lning yarmida (backend simulyatsiyasi `progress`)
    await page.route(`**/api/proxy/orders/${o.id}`, async (r) => {
      const res = await r.fetch();
      const body = (await res.json()) as { courier?: { progress: number } | null };
      if (body.courier) body.courier.progress = 0.5;
      await r.fulfill({ response: res, json: body });
    });

    await page.goto(`/buyurtma/${o.id}`);
    await expect(page.getByTestId("courier")).toBeVisible();
    await expect(page.locator("path.dg-route")).toHaveCount(2); // hoshiya va firuza chiziq
    await expect(page.locator(".dg-pin-label", { hasText: /^Filial$/ })).toBeVisible();
    await expect(page.locator(".dg-pin-label", { hasText: /^Uy$/ })).toBeVisible();
    await expect(page.locator(".leaflet-control-attribution")).toContainText("OSRM");

    // Kuryer — chiziqning o‘rtasida (piksel bo‘yicha, ±4 px): 10 soniyalik yangilanishdan keyin progress = 0.5
    await expect
      .poll(
        async () => {
          const b = await anchor(page, BRANCH_PIN, 14, 34);
          const h = await anchor(page, HOME_PIN, 14, 34);
          const c = await anchor(page, COURIER_PIN, 20, 20);
          const len1 = Math.abs(h.x - b.x);
          const len2 = Math.abs(h.y - b.y);
          const d = 0.5 * (len1 + len2);
          const exp = d <= len1 ? { x: b.x + Math.sign(h.x - b.x) * d, y: b.y } : { x: h.x, y: b.y + Math.sign(h.y - b.y) * (d - len1) };
          return Math.hypot(c.x - exp.x, c.y - exp.y);
        },
        { timeout: 25_000, message: "kuryer yo‘l o‘rtasida emas" },
      )
      .toBeLessThan(4);
    expect(routeCalls).toBe(1); // marshrut bir marta so‘raladi (har 10 soniyada emas)

    const r = await page.request.get(`${API}/orders/${o.id}`, { headers: { Authorization: `Bearer ${token}` } });
    await setStatus(page.request, staff, o.id, "delivered", ((await r.json()) as Ord).handover_code);
  });
}

test("S20 yo‘l: marshrut xizmati javob bermasa — chiziqsiz, kuryer ko‘rinadi", async ({ page, context, baseURL }) => {
  test.setTimeout(60_000);
  await page.setViewportSize({ width: 1440, height: 900 });
  const token = await login(context, baseURL!, randomPhone());
  const staff = await staffToken(page.request);
  const o = await inTransitOrder(page.request, token, staff);
  await page.route(`**/api/order-route/${o.id}`, (r) => r.fulfill({ status: 503, json: { error: "routing_unavailable" } }));

  await page.goto(`/buyurtma/${o.id}`);
  await expect(page.getByTestId("courier")).toBeVisible();
  await expect(page.locator(COURIER_PIN)).toBeVisible();
  await page.waitForTimeout(1500); // so‘rov va bitta qayta urinish
  await expect(page.locator("path.dg-route")).toHaveCount(0);
  await expect(page.locator(".dg-pin-label", { hasText: /^Uy$/ })).toBeVisible();

  const r = await page.request.get(`${API}/orders/${o.id}`, { headers: { Authorization: `Bearer ${token}` } });
  await setStatus(page.request, staff, o.id, "delivered", ((await r.json()) as Ord).handover_code);
});

/** Topshirish kodi bilan «Yetkazildi» (kuryer kodni mijozdan oladi). */
async function deliver(req: APIRequestContext, token: string, staff: string, id: number) {
  const r = await req.get(`${API}/orders/${id}`, { headers: { Authorization: `Bearer ${token}` } });
  await setStatus(req, staff, id, "delivered", ((await r.json()) as Ord).handover_code);
}

async function box(page: Page, selector: string) {
  const b = await page.locator(selector).first().boundingBox();
  if (!b) throw new Error(`topilmadi: ${selector}`);
  return b;
}

for (const w of [1440, 390]) {
  test(`S20 yakun: yetkazilgan buyurtma — ✓, «Rahmat!», davom ettirish va buyurtmalarim (uz/ru) — ${w}px`, async ({ page, context, baseURL }) => {
    test.setTimeout(60_000);
    await page.setViewportSize({ width: w, height: 900 });
    const token = await login(context, baseURL!, randomPhone());
    const staff = await staffToken(page.request);
    const o = await inTransitOrder(page.request, token, staff);
    await deliver(page.request, token, staff, o.id);

    await page.goto(`/buyurtma/${o.id}`);
    const done = page.getByTestId("order-done");
    await expect(done).toBeVisible();
    await expect(page.getByTestId("order-head")).toHaveText("Buyurtma yetkazildi");
    await expect(done).toContainText("Rahmat! Sog‘ bo‘ling.");
    await expect(page.getByTestId("order-continue")).toHaveText("Xaridni davom ettirish");
    await expect(page.getByTestId("order-continue")).toHaveAttribute("href", "/");
    await expect(page.getByTestId("order-list")).toHaveText("Buyurtmalarim");
    await expect(page.getByTestId("order-list")).toHaveAttribute("href", "/profil/buyurtmalar");
    await expect(page.getByTestId("timeline")).toBeVisible(); // bosqichlar blok ostida qoladi
    await expect(page.getByTestId("courier")).toHaveCount(0);
    await expect(page.getByTestId("track-code")).toHaveCount(0);
    await expect(page.getByTestId("order-done-toast")).toHaveCount(0); // ochilganda allaqachon yetkazilgan — xabar yo‘q

    // Joylashuv: mobilda karta xaritadan oldin (birinchi ekranda), desktop’da — chapda, xarita o‘ngda
    const card = await box(page, '[data-testid="order-done"]');
    const map = await box(page, ".leaflet-container");
    if (w < 1024) {
      expect(card.y + card.height).toBeLessThan(map.y);
      expect(card.y + card.height).toBeLessThan(900);
    } else {
      expect(card.x + card.width).toBeLessThan(map.x);
    }
    expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(w);
    for (const id of ["order-continue", "order-list"]) expect((await page.getByTestId(id).boundingBox())!.height).toBeGreaterThanOrEqual(44);

    // «Xaridni davom ettirish» — bosh sahifa
    await page.getByTestId("order-continue").click();
    await expect(page).toHaveURL(new RegExp(`^${baseURL}/?$`));

    // Ruscha (NEXT_LOCALE cookie o‘rnatiladi — shuning uchun oxirida)
    await page.goto(`/ru/buyurtma/${o.id}`);
    await expect(page.getByTestId("order-head")).toHaveText("Заказ доставлен");
    await expect(page.getByTestId("order-done")).toContainText("Спасибо! Будьте здоровы!");
    await expect(page.getByTestId("order-continue")).toHaveText("Продолжить покупки");
    await expect(page.getByTestId("order-continue")).toHaveAttribute("href", "/ru");
    await expect(page.getByTestId("order-list")).toHaveText("Мои заказы");
    await expect(page.getByTestId("order-list")).toHaveAttribute("href", "/ru/profil/buyurtmalar");

  });
}

test("S20 yakun: sahifa ochiq turganda «Yetkazildi» — qisqa xabar, blok va tugmalar paydo bo‘ladi — 390px", async ({ page, context, baseURL }) => {
  test.setTimeout(90_000);
  await page.setViewportSize({ width: 390, height: 844 });
  const token = await login(context, baseURL!, randomPhone());
  const staff = await staffToken(page.request);
  const o = await inTransitOrder(page.request, token, staff);
  await page.route(`**/api/order-route/${o.id}`, (r) => r.fulfill({ status: 503, json: { error: "routing_unavailable" } }));

  await page.goto(`/buyurtma/${o.id}`);
  await expect(page.getByTestId("courier")).toBeVisible();
  await expect(page.getByTestId("order-status")).toHaveText("Yo‘lda");
  await expect(page.getByTestId("order-done")).toHaveCount(0);
  // Yo‘lda: xarita kartadan oldin (o‘zgarmagan tartib)
  expect((await box(page, ".leaflet-container")).y).toBeLessThan((await box(page, '[data-testid="order-head"]')).y);

  await deliver(page.request, token, staff, o.id);
  const toast = page.getByTestId("order-done-toast");
  await expect(toast).toBeVisible({ timeout: 20_000 }); // 10 soniyalik yangilanish
  await expect(toast).toHaveText("Buyurtma yetkazildi");
  await expect(page.getByTestId("order-status")).toHaveText("Yetkazildi"); // sarlavha ostidagi belgi ham jonli
  await expect(page.getByTestId("order-done")).toBeVisible();
  await expect(page.getByTestId("order-continue")).toBeVisible();
  await expect(page.getByTestId("courier")).toHaveCount(0);
  const card = await box(page, '[data-testid="order-done"]');
  expect(card.y + card.height).toBeLessThan((await box(page, ".leaflet-container")).y);
  // Xabar pastki menyu ustida, tugmalarni to‘smaydi va ~6 soniyada yo‘qoladi
  const t = (await toast.boundingBox())!;
  const nav = (await page.locator("[data-bottom-nav]").boundingBox())!;
  expect(t.y + t.height).toBeLessThanOrEqual(nav.y);
  await expect(toast).toHaveCount(0, { timeout: 10_000 });
  await expect(page.getByTestId("order-done")).toBeVisible();
});

/** Mijozning o‘zi bekor qiladi (M7, faqat «Qabul qilindi» holatida). */
async function cancelByCustomer(req: APIRequestContext, token: string, id: number) {
  const r = await req.post(`${API}/orders/${id}/cancel`, { headers: { Authorization: `Bearer ${token}` } });
  expect(r.status(), await r.text()).toBe(200);
}

for (const w of [1440, 390]) {
  test(`S20 yakun: bekor qilingan buyurtma — ✕, davom ettirish va buyurtmalarim, pul qaytarildi (uz/ru) — ${w}px`, async ({ page, context, baseURL }) => {
    test.setTimeout(60_000);
    await page.setViewportSize({ width: w, height: 900 });
    const token = await login(context, baseURL!, randomPhone());
    const o = await createOrder(page.request, token, "delivery");
    await cancelByCustomer(page.request, token, o.id);

    await page.goto(`/buyurtma/${o.id}`);
    const block = page.getByTestId("order-cancelled");
    await expect(block).toBeVisible();
    await expect(page.getByTestId("order-head")).toHaveText("Buyurtma bekor qilindi");
    await expect(page.getByTestId("order-status")).toHaveText("Bekor qilindi");
    await expect(block).not.toContainText("Rahmat");
    await expect(page.getByTestId("order-continue")).toHaveText("Xaridni davom ettirish");
    await expect(page.getByTestId("order-continue")).toHaveAttribute("href", "/");
    await expect(page.getByTestId("order-list")).toHaveText("Buyurtmalarim");
    await expect(page.getByTestId("order-list")).toHaveAttribute("href", "/profil/buyurtmalar");
    await expect(page.getByTestId("order-done")).toHaveCount(0);
    await expect(page.getByTestId("timeline")).toHaveCount(0); // bekor qilinganda bosqichlar ko‘rsatilmaydi
    await expect(page.getByTestId("track-code")).toHaveCount(0);
    await expect(page.getByTestId("cancel-open")).toHaveCount(0);
    await expect(page.getByTestId("order-cancel-toast")).toHaveCount(0); // ochilganda allaqachon bekor qilingan — xabar yo‘q
    // Onlayn to‘langan buyurtma bekor qilinganda backend `refunded` — «To‘lanmagan» emas
    await expect(page.getByTestId("order-pay")).toHaveText("Pul qaytarildi — Payme");

    // Joylashuv: mobilda karta xaritadan oldin (birinchi ekranda), desktop’da — chapda, xarita o‘ngda
    const card = await box(page, '[data-testid="order-cancelled"]');
    const map = await box(page, ".leaflet-container");
    if (w < 1024) {
      expect(card.y + card.height).toBeLessThan(map.y);
      expect(card.y + card.height).toBeLessThan(900);
    } else {
      expect(card.x + card.width).toBeLessThan(map.x);
    }
    expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(w);
    for (const id of ["order-continue", "order-list"]) expect((await page.getByTestId(id).boundingBox())!.height).toBeGreaterThanOrEqual(44);

    await page.getByTestId("order-continue").click();
    await expect(page).toHaveURL(new RegExp(`^${baseURL}/?$`));

    if (w === 1440) {
      // Admin buyurtma kartasida ham: «Payme — pul qaytarilgan» («to‘lanmagan» emas)
      await staffLogin(context, baseURL!, "admin");
      const admin = await context.newPage();
      await admin.setViewportSize({ width: 1280, height: 900 });
      await admin.goto(`/admin/buyurtmalar/${o.id}`);
      await expect(admin.getByTestId("admin-order-status")).toHaveText("Bekor qilindi");
      await expect(admin.getByText("Payme — pul qaytarilgan")).toBeVisible();
      await admin.close();
    }

    // Ruscha (NEXT_LOCALE cookie o‘rnatiladi — shuning uchun oxirida)
    await page.goto(`/ru/buyurtma/${o.id}`);
    await expect(page.getByTestId("order-head")).toHaveText("Заказ отменён");
    await expect(page.getByTestId("order-status")).toHaveText("Отменён");
    await expect(page.getByTestId("order-continue")).toHaveText("Продолжить покупки");
    await expect(page.getByTestId("order-continue")).toHaveAttribute("href", "/ru");
    await expect(page.getByTestId("order-list")).toHaveText("Мои заказы");
    await expect(page.getByTestId("order-pay")).toHaveText("Деньги возвращены — Payme");
  });
}

test("S20 yakun: sahifa ochiq turganda filial bekor qilsa — qisqa xabar, ✕ bloki va tugmalar — 390px", async ({ page, context, baseURL }) => {
  test.setTimeout(90_000);
  await page.setViewportSize({ width: 390, height: 844 });
  const token = await login(context, baseURL!, randomPhone());
  const staff = await staffToken(page.request);
  const o = await createOrder(page.request, token, "delivery");

  await page.goto(`/buyurtma/${o.id}`);
  await expect(page.getByTestId("order-status")).toHaveText("Qabul qilindi");
  await expect(page.getByTestId("order-cancelled")).toHaveCount(0);
  await expect(page.getByTestId("cancel-open")).toBeVisible();
  expect((await box(page, ".leaflet-container")).y).toBeLessThan((await box(page, '[data-testid="order-head"]')).y);

  await setStatus(page.request, staff, o.id, "cancelled");
  const toast = page.getByTestId("order-cancel-toast");
  await expect(toast).toBeVisible({ timeout: 20_000 }); // 10 soniyalik yangilanish
  await expect(toast).toHaveText("Buyurtma bekor qilindi");
  await expect(page.getByTestId("order-done-toast")).toHaveCount(0);
  await expect(page.getByTestId("order-status")).toHaveText("Bekor qilindi");
  await expect(page.getByTestId("order-cancelled")).toBeVisible();
  await expect(page.getByTestId("order-continue")).toBeVisible();
  await expect(page.getByTestId("cancel-open")).toHaveCount(0);
  await expect(page.getByTestId("order-pay")).toHaveText("Pul qaytarildi — Payme");
  const card = await box(page, '[data-testid="order-cancelled"]');
  expect(card.y + card.height).toBeLessThan((await box(page, ".leaflet-container")).y);
  // Xabar pastki menyu ustida va ~6 soniyada yo‘qoladi
  const t = (await toast.boundingBox())!;
  const nav = (await page.locator("[data-bottom-nav]").boundingBox())!;
  expect(t.y + t.height).toBeLessThanOrEqual(nav.y);
  await expect(toast).toHaveCount(0, { timeout: 10_000 });
  await expect(page.getByTestId("order-cancelled")).toBeVisible();
});
