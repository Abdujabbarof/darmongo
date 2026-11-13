import type { BrowserContext, Page } from "@playwright/test";

export const API = process.env.API_URL ?? "http://localhost:8080/api/v1";

/** Savatga namunaviy qatorlar (localStorage `dg_cart`): bo‘lib sotiladigan, oddiy va retseptsiz. */
export const SAMPLE_CART = [
  { product_id: 10, mode: "unit", qty: 2, selected: true },
  { product_id: 1, mode: "pack", qty: 1, selected: true },
  { product_id: 6, mode: "pack", qty: 1, selected: true },
];

export async function seedCart(page: Page, items: unknown[] = SAMPLE_CART) {
  await page.addInitScript((v) => {
    if (!sessionStorage.getItem("dg_seeded")) {
      localStorage.setItem("dg_cart", v);
      sessionStorage.setItem("dg_seeded", "1");
    }
  }, JSON.stringify(items));
}

/** Demo mijoz: SMS kod 1111 — token to‘g‘ridan-to‘g‘ri API’dan olinib, httpOnly cookie sifatida qo‘yiladi. */
export async function login(context: BrowserContext, baseURL: string, phone = "+998901110033") {
  const req = context.request;
  await req.post(`${API}/auth/otp/request`, { data: { phone } });
  const r = await req.post(`${API}/auth/otp/verify`, { data: { phone, code: "1111", name: "Test Mijoz", lang: "uz", accept_terms: true } });
  const { access_token } = (await r.json()) as { access_token: string };
  await context.addCookies([{ name: "dg_customer", value: access_token, url: baseURL, httpOnly: true, sameSite: "Lax" }]);
  return access_token;
}

export type Setup = "cart" | "login" | "login+cart" | "pickup" | "delivery" | "order-pickup" | "order-delivery" | "account" | "admin" | "staff";

/** Xodim (admin panel): token API’dan olinib, httpOnly `dg_staff` cookie sifatida qo‘yiladi. */
export async function staffLogin(context: BrowserContext, baseURL: string, who: "admin" | "staff" = "admin") {
  const data = who === "admin" ? { username: "admin", password: "DarmonGo2026!" } : { username: "filial01", password: "Filial2026!" };
  const r = await context.request.post(`${API}/admin/auth/login`, { data });
  const { access_token } = (await r.json()) as { access_token: string };
  await context.addCookies([{ name: "dg_staff", value: access_token, url: baseURL, httpOnly: true, sameSite: "Lax" }]);
  return access_token;
}

/** Sahifa holatini tayyorlash; yo‘ldagi `{order}` — yangi yaratilgan buyurtma raqami bilan almashtiriladi. */
export async function prepare(page: Page, setup: Setup | undefined, baseURL: string, path = ""): Promise<string> {
  if (!setup) return path;
  if (setup === "admin" || setup === "staff") {
    const token = await staffLogin(page.context(), baseURL, setup);
    if (path.includes("{order}")) {
      const list = (await (await page.request.get(`${API}/admin/orders?limit=1${setup === "staff" ? "" : "&branch_id=1"}`, { headers: { Authorization: `Bearer ${token}` } })).json()) as { items: { id: number }[] };
      return path.replace("{order}", String(list.items[0]?.id ?? 1));
    }
    return path;
  }
  const token = setup === "cart" ? null : await login(page.context(), baseURL);
  if (setup !== "login") await seedCart(page);
  if (setup === "pickup" || setup === "delivery") {
    const draft = setup === "pickup" ? { fulfillment: "pickup", branch_id: 1 } : { fulfillment: "delivery", lat: 41.3111, lng: 69.2797, address: "Amir Temur ko‘chasi, 108", apartment: "45" };
    await page.addInitScript((v) => {
      if (!sessionStorage.getItem("dg_checkout")) sessionStorage.setItem("dg_checkout", v);
    }, JSON.stringify(draft));
  }
  // Kabinet: kamida bitta manzil va ikkita sevimli mahsulot bo‘lsin (takroriy ishga tushirishda ko‘paymaydi).
  if (setup === "account" && token) {
    const auth = { Authorization: `Bearer ${token}` };
    const list = (await (await page.request.get(`${API}/me/addresses`, { headers: auth })).json()) as { items: unknown[] };
    if (list.items.length === 0)
      await page.request.post(`${API}/me/addresses`, {
        headers: auth,
        data: { label: "home", address: "Yunusobod tumani, Amir Temur ko‘chasi, 108", lat: 41.3611, lng: 69.2851, apartment: "45", entrance: "2", floor: "7", is_default: true },
      });
    for (const id of [10, 1, 6]) await page.request.put(`${API}/me/favorites/${id}`, { headers: auth });
  }
  if (setup.startsWith("order-") && token) {
    const delivery = setup === "order-delivery";
    // Zaxira tugab qolmasligi uchun: shu turdagi faol buyurtma bo‘lsa — o‘sha (har o‘lchamda yangi buyurtma band qilmaymiz)
    const active = (await (await page.request.get(`${API}/orders?group=active&limit=50`, { headers: { Authorization: `Bearer ${token}` } })).json()) as {
      items?: { id: number; fulfillment: string; status: string }[];
    };
    const reuse = active.items?.find((o) => o.fulfillment === (delivery ? "delivery" : "pickup") && o.status !== "awaiting_payment");
    if (reuse) return path.replace("{order}", String(reuse.id));
    const r = await page.request.post(`${API}/orders`, {
      headers: { Authorization: `Bearer ${token}`, "Idempotency-Key": `${Date.now()}-${Math.random()}` },
      data: {
        items: [
          { product_id: 10, mode: "unit", qty: 2 },
          { product_id: 1, mode: "pack", qty: 1 },
        ],
        fulfillment: delivery ? "delivery" : "pickup",
        payment_method: delivery ? "payme" : "cash",
        ...(delivery ? { lat: 41.3111, lng: 69.2797, address: "Amir Temur ko‘chasi, 108", apartment: "45" } : { branch_id: 1 }),
      },
    });
    const { id } = (await r.json()) as { id: number };
    return path.replace("{order}", String(id));
  }
  return path;
}

/** Xaritadagi filial belgisi (`data-pin-id`, MapView): markazini boshqa belgi, karta yoki ekran cheti yopmagan birinchisi. */
export async function freePin(page: Page, except: string[] = []) {
  return page.evaluate((except) => {
    for (const el of Array.from(document.querySelectorAll<HTMLElement>(".leaflet-marker-icon[data-pin-id]"))) {
      const id = el.dataset.pinId!;
      if (id === "me" || except.includes(id)) continue;
      const r = el.getBoundingClientRect();
      const hit = r.width > 0 ? document.elementFromPoint(r.left + r.width / 2, r.top + r.height / 2) : null;
      if (hit && el.contains(hit)) return id;
    }
    return null;
  }, except);
}

/** Xaritaning bo‘sh nuqtasi (belgi, boshqaruv tugmasi yoki karta emas) — ekran koordinatasi. */
export async function emptyMapPoint(page: Page) {
  return page.evaluate(() => {
    const box = document.querySelector(".leaflet-container")!.getBoundingClientRect();
    for (let y = box.top + 90; y < Math.min(box.bottom, innerHeight) - 20; y += 23)
      for (let x = box.right - 40; x > box.left + 60; x -= 37) {
        const el = document.elementFromPoint(x, y);
        if (el?.closest(".leaflet-container") && !el.closest(".leaflet-marker-icon, .leaflet-control, .leaflet-tooltip, [data-testid=map-card]")) return { x, y };
      }
    return null;
  });
}
