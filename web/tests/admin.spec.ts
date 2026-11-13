import { expect, test, type APIRequestContext, type BrowserContext } from "@playwright/test";
import { API, login } from "./helpers";

// 5-bosqich: admin panel (A01–A12) — TZ §13 E2E: (5) kirim xato qator → tuzatish → muvaffaqiyat; (6) narx +40% → tasdiq;
// (9) filial xodimi faqat o‘z filialini ko‘radi, planshetda doska. Barcha amallar haqiqiy API bilan.
test.describe.configure({ mode: "serial" });

const SUPER = { username: "admin", password: "DarmonGo2026!" };
const STAFF = { username: "filial01", password: "Filial2026!" };

async function staffToken(req: APIRequestContext, who = SUPER) {
  const r = await req.post(`${API}/admin/auth/login`, { data: who });
  return ((await r.json()) as { access_token: string }).access_token;
}

async function asStaff(context: BrowserContext, baseURL: string, who = SUPER) {
  const token = await staffToken(context.request, who);
  await context.addCookies([{ name: "dg_staff", value: token, url: baseURL, httpOnly: true, sameSite: "Lax" }]);
  return token;
}

test("A01: noto‘g‘ri parol, kirish, rolga qarab yo‘naltirish va chiqish", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto("/admin/mahsulotlar");
  await expect(page).toHaveURL(/\/admin\/kirish$/);
  await page.waitForLoadState("networkidle");
  await page.getByTestId("login-username").fill("admin");
  await page.getByTestId("login-password").fill("xato-parol");
  await page.getByTestId("login-submit").click();
  await expect(page.getByTestId("login-error")).toHaveText("Login yoki parol noto‘g‘ri");

  await page.getByTestId("login-password").fill(SUPER.password);
  await page.getByTestId("login-submit").click();
  await expect(page).toHaveURL(/\/admin$/);
  await expect(page.getByTestId("admin-title")).toHaveText("Dashboard");
  await expect(page.getByTestId("kpi-orders-value")).toHaveText(/^\d+$/);
  await expect(page.getByTestId("admin-menu").getByRole("link", { name: "Audit jurnali" })).toBeVisible();

  await page.getByTestId("admin-avatar").click();
  await page.getByTestId("admin-logout").click();
  await expect(page).toHaveURL(/\/admin\/kirish$/);
  await page.goto("/admin");
  await expect(page).toHaveURL(/\/admin\/kirish$/);
});

test("A08 (5): kirim — muddati o‘tgan qator xatosi, tuzatish, muvaffaqiyat", async ({ page, context, baseURL }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await asStaff(context, baseURL!, STAFF);
  await page.goto("/admin/kirim");
  await expect(page.getByTestId("admin-title")).toHaveText("Tovar qabul qilish");
  await page.getByTestId("receipt-supplier").fill("Test distribyutor");
  await page.getByTestId("receipt-doc").fill(`E2E-${Date.now()}`);

  const line = page.getByTestId("receipt-line").first();
  await line.getByTestId("line-product").fill("Paratsetamol");
  await line.getByTestId("line-product-option").first().click();
  await line.getByTestId("line-series").fill(`E2E${Date.now() % 1_000_000}`);
  await line.getByTestId("line-expiry").fill("2020-01-31");
  await line.getByTestId("line-packs").fill("5");
  await line.getByTestId("line-price").fill("2300");
  await page.getByTestId("receipt-submit").click();

  await expect(page.getByTestId("receipt-error")).toContainText("1-qator: muddati o‘tgan partiyani qabul qilib bo‘lmaydi");
  await expect(line.getByTestId("line-error")).toBeVisible();

  await line.getByTestId("line-expiry").fill("2030-06-30");
  await expect(line.getByTestId("line-error")).toHaveCount(0);
  await page.getByTestId("receipt-submit").click();
  await expect(page.getByTestId("receipt-done")).toContainText("Kirim qilindi: 1 ta qator");
  await expect(page.getByTestId("receipt-error")).toHaveCount(0);
});

test("A04 (6): narx +40% → tasdiq talab qilinadi → tasdiqlab saqlanadi, narx tarixida ko‘rinadi", async ({ page, context, baseURL }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  const token = await asStaff(context, baseURL!);
  const id = 14;
  const before = ((await (await page.request.get(`${API}/admin/products/${id}`, { headers: { Authorization: `Bearer ${token}` } })).json()) as { product: { pack_price: number } }).product.pack_price;
  const next = Math.round((before * 1.4) / 100) * 100;
  try {
    await page.goto(`/admin/mahsulotlar/${id}`);
    await page.waitForLoadState("networkidle");
    await page.getByTestId("f-price").fill(String(next));
    await expect(page.getByTestId("price-warning")).toContainText("ga oshyapti");
    await page.getByTestId("f-reason").fill("E2E: distribyutor narxi");
    await page.getByTestId("product-save").click();
    await expect(page.getByTestId("confirm-error")).toHaveText("Saqlash uchun o‘zgarishni tasdiqlang");

    await page.getByTestId("price-confirm").check();
    await page.getByTestId("product-save").click();
    await expect(page.getByTestId("product-msg")).toHaveText("Saqlandi");
    await expect(page.getByTestId("price-history").locator("tbody tr").first()).toContainText(String(next).replace(/\B(?=(\d{3})+(?!\d))/g, " "));
    await expect(page.getByTestId("price-warning")).toHaveCount(0);
  } finally {
    // Narxni qaytaramiz (−28,6% — tasdiqsiz o‘tadi, lekin ishonch uchun confirm bilan)
    await page.request.patch(`${API}/admin/products/${id}`, {
      headers: { Authorization: `Bearer ${token}` },
      data: { pack_price: before, confirm_large_change: true, price_change_reason: "E2E: qaytarish" },
    });
  }
});

test("A09/A10: holatlar — yig‘ish, tayyor, noto‘g‘ri kod, bekor qilish", async ({ page, context, baseURL }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  const customer = await login(context, baseURL!, `+99893${String(Math.floor(1_000_000 + Math.random() * 8_999_999))}`);
  const r = await page.request.post(`${API}/orders`, {
    headers: { Authorization: `Bearer ${customer}`, "Idempotency-Key": crypto.randomUUID() },
    data: { items: [{ product_id: 1, mode: "pack", qty: 1 }], fulfillment: "pickup", payment_method: "cash", branch_id: 1, auto_demo: false },
  });
  expect(r.status()).toBe(201);
  const { id, number } = (await r.json()) as { id: number; number: string };
  await asStaff(context, baseURL!);

  await page.goto("/admin/buyurtmalar");
  await page.getByTestId("orders-tab-confirmed").click();
  await page.getByTestId("orders-search").fill(number);
  await expect(page.getByTestId("order-row")).toHaveCount(1);
  await page.getByTestId("order-row").getByRole("link", { name: number }).click();
  await expect(page).toHaveURL(new RegExp(`/admin/buyurtmalar/${id}$`));
  await expect(page.getByTestId("admin-order-status")).toHaveText("Yangi");
  await expect(page.getByTestId("order-customer")).toContainText("+998 93 ***");

  await page.getByTestId("order-to-picking").click();
  await expect(page.getByTestId("admin-order-status")).toHaveText("Yig‘ilmoqda");
  await page.getByTestId("order-to-ready").click();
  await expect(page.getByTestId("admin-order-status")).toHaveText("Tayyor");

  // BE-35: qatorda band qilingan partiya (FEFO) — «seriya, dd.mm.yyyy»
  await expect(page.getByTestId("item-batches").first()).toHaveText(/^\S+, \d{2}\.\d{2}\.\d{4}/);

  await page.getByTestId("handover-code").fill("0000");
  await page.getByTestId("order-to-delivered").click();
  await expect(page.getByTestId("order-error")).toHaveText("Kod noto‘g‘ri — mijozdan buyurtma kodini so‘rang");

  await page.getByTestId("admin-cancel-open").click();
  await page.getByTestId("cancel-reason").fill("E2E");
  await page.getByTestId("admin-cancel-confirm").click();
  await expect(page.getByTestId("admin-order-status")).toHaveText("Bekor qilindi");
  await expect(page.getByTestId("admin-cancel-open")).toHaveCount(0);
  await expect(page.getByTestId("order-events")).toContainText("Bekor qilindi");
});

test("A09 (9): filial xodimi — faqat o‘z filiali, planshetda doska, super sahifalar yopiq", async ({ page, context, baseURL }) => {
  const superToken = await staffToken(page.request);
  await asStaff(context, baseURL!, STAFF);
  await page.setViewportSize({ width: 768, height: 1024 });
  await page.goto("/admin");
  await expect(page).toHaveURL(/\/admin\/buyurtmalar$/);
  await expect(page.getByTestId("orders-board")).toBeVisible();
  await expect(page.getByTestId("orders-table")).toBeHidden();
  await expect(page.getByTestId("branch-chip")).toHaveText("DG-01 Yunusobod");
  const nav = page.getByTestId("admin-menu").locator("nav").last().getByRole("link");
  await expect(nav).toHaveCount(3);

  for (const path of ["/admin/mahsulotlar", "/admin/filiallar", "/admin/sozlamalar", "/admin/audit"]) {
    await page.goto(path);
    await expect(page).toHaveURL(/\/admin\/buyurtmalar$/);
  }

  // Boshqa filial buyurtmasi — 404; API ham boshqa filialni bermaydi
  const other = (await (await page.request.get(`${API}/admin/orders?limit=50`, { headers: { Authorization: `Bearer ${superToken}` } })).json()) as { items: { id: number; branch_id: number }[] };
  const foreign = other.items.find((o) => o.branch_id !== 1);
  if (foreign) {
    const res = await page.goto(`/admin/buyurtmalar/${foreign.id}`);
    expect(res?.status()).toBe(404);
  }
  const mine = (await (await page.request.get(`/api/proxy/admin/orders?limit=100`)).json()) as { items: { branch_id: number }[] };
  expect(mine.items.every((o) => o.branch_id === 1)).toBe(true);

  // Kompyuterda — jadval (filial ustunisiz)
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto("/admin/buyurtmalar");
  await expect(page.getByTestId("orders-table")).toBeVisible();
  await expect(page.getByTestId("orders-board")).toBeHidden();
});

test("A03/A05/A07/A11/A12: ro‘yxatlar, filtrlar va sozlamalar", async ({ page, context, baseURL }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await asStaff(context, baseURL!);

  await page.goto("/admin/mahsulotlar");
  await expect(page.getByTestId("product-row")).toHaveCount(20);
  await page.getByTestId("filter-rx").click();
  await expect(page.getByTestId("products-table")).toContainText("Rx");
  await page.getByTestId("product-search").fill("Amoksitsillin");
  await expect(page.getByTestId("product-row").first()).toContainText("Amoksitsillin");

  await page.goto("/admin/filiallar");
  await expect(page.getByTestId("admin-branch-row").first()).toBeVisible();
  await page.getByTestId("admin-branch-row").first().getByRole("link").click();
  await expect(page).toHaveURL(/\/admin\/filiallar\/\d+$/);
  await expect(page.getByTestId("branch-status-badge")).toBeVisible();

  await page.goto("/admin/qoldiq?expiring=1");
  await expect(page.getByTestId("stock-choose")).toBeVisible();
  await page.getByTestId("stock-branch").selectOption({ index: 1 });
  await expect(page.getByTestId("stock-row").first()).toBeVisible();
  await expect(page.getByTestId("stock-table")).toContainText("Muddati yaqin");
  await page.getByTestId("branch-chip").selectOption("0");

  await page.goto("/admin/sozlamalar");
  await expect(page.getByTestId("set-delivery_fee")).toHaveValue(/\d/);
  await page.getByTestId("set-prep_minutes").fill("-1");
  await page.getByTestId("settings-save").click();
  await expect(page.getByTestId("admin-settings")).toContainText("0 yoki undan katta butun son kiriting");
  await page.reload();
  await page.getByTestId("settings-save").click();
  await expect(page.getByTestId("settings-msg")).toHaveText("O‘zgarish yo‘q");

  await page.goto("/admin/audit");
  await expect(page.getByTestId("audit-row").first()).toBeVisible();
  await page.getByTestId("audit-logins").click();
  await expect(page.getByTestId("audit-row").first()).toContainText("Kirish");
});

// 6-bosqich: BE-35 (audit narxi va logini, filial telefoni va ish vaqti) va BE-36 (shtrix-kod, USB skaner).
test("A04/A08 (BE-36): shtrix-kod — saqlash, takrorlanish xatosi, kirimda skaner, topilmagan kod", async ({ page, context, baseURL }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  const token = await asStaff(context, baseURL!);
  const auth = { Authorization: `Bearer ${token}` };
  const code = `47800${String(Date.now()).slice(-8)}`; // 13 raqam, har yurishda yangi
  const missing = `29${String(Date.now()).slice(-10)}`;
  try {
    // Mahsulot formasida kod saqlanadi; Enter (skaner) formani yubormaydi
    await page.goto("/admin/mahsulotlar/14");
    await page.waitForLoadState("networkidle");
    await page.getByTestId("f-barcode").fill(code);
    await page.getByTestId("f-barcode").press("Enter");
    await expect(page.getByTestId("product-msg")).toHaveCount(0);
    await page.getByTestId("product-save").click();
    await expect(page.getByTestId("product-msg")).toHaveText("Saqlandi");
    // Faqat o‘zgargan maydon yuboriladi → auditda faqat «shtrix-kod»; qayta saqlash — «O‘zgarish yo‘q»
    await page.getByTestId("product-save").click();
    await expect(page.getByTestId("product-msg")).toHaveText("O‘zgarish yo‘q");
    const last = (await (await page.request.get(`${API}/admin/audit?entity=product&limit=1`, { headers: auth })).json()) as { items: { details: string; entity_id: string }[] };
    expect(last.items[0]).toMatchObject({ entity_id: "14", details: "barcode" });

    // Boshqa mahsulotga xuddi shu kod — xato
    await page.goto("/admin/mahsulotlar/15");
    await page.waitForLoadState("networkidle");
    await page.getByTestId("f-barcode").fill(code);
    await page.getByTestId("product-save").click();
    await expect(page.locator("#product-form")).toContainText("Bu shtrix-kod boshqa mahsulotga biriktirilgan.");

    // Mahsulotlar ro‘yxatida qidiruv shtrix-kod bo‘yicha ham topadi
    await page.goto("/admin/mahsulotlar");
    await page.getByTestId("product-search").fill(code);
    await expect(page.getByTestId("product-row")).toHaveCount(1);
    await expect(page.getByTestId("product-row").first()).toContainText("Diklofenak");

    // Kirim: «Shtrix-kod skaneri» → kursor mahsulot maydonida; skaner kodni yozib Enter bosadi → mahsulot tanlanadi, kursor seriyada
    await page.goto("/admin/kirim");
    await page.waitForLoadState("networkidle");
    await page.getByTestId("scan-start").click();
    await expect(page.getByTestId("scan-tip")).toBeVisible();
    const line = page.getByTestId("receipt-line").first();
    await expect(line.getByTestId("line-product")).toBeFocused();
    await page.keyboard.type(code, { delay: 5 });
    await page.keyboard.press("Enter");
    await expect(line.getByTestId("line-product")).toHaveValue(/Diklofenak/);
    await expect(line.getByTestId("line-series")).toBeFocused();
    await expect(page.getByTestId("receipt-error")).toHaveCount(0);

    // Topilmagan kod — xabar va (Super Admin) shu kod bilan yangi mahsulot havolasi; forma ochilganda kod to‘ldirilgan
    await page.getByTestId("line-add").click();
    const second = page.getByTestId("receipt-line").nth(1);
    await second.getByTestId("line-product").fill(missing);
    await second.getByTestId("line-product").press("Enter");
    await expect(second.getByTestId("scan-result")).toContainText(`${missing} shtrix-kodli mahsulot topilmadi.`);
    await expect(second.getByTestId("scan-create")).toHaveAttribute("href", `/admin/mahsulotlar/yangi?barcode=${missing}`);
    await page.goto(`/admin/mahsulotlar/yangi?barcode=${missing}`);
    await expect(page.getByTestId("f-barcode")).toHaveValue(missing);

    // Nom bo‘yicha qo‘lda qidirish ham ishlaydi
    await page.goto("/admin/kirim");
    await page.waitForLoadState("networkidle");
    await page.getByTestId("receipt-line").first().getByTestId("line-product").fill("Diklofenak");
    await page.getByTestId("receipt-line").first().getByTestId("line-product-option").first().click();
    await expect(page.getByTestId("receipt-line").first().getByTestId("line-product")).toHaveValue(/Diklofenak/);
  } finally {
    await page.request.patch(`${API}/admin/products/14`, { headers: auth, data: { barcode: "" } });
  }
});

test("A08 (BE-36): filial xodimiga topilmagan kodda administratorga murojaat matni", async ({ page, context, baseURL }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await asStaff(context, baseURL!, STAFF);
  await page.goto("/admin/kirim");
  await page.waitForLoadState("networkidle");
  const field = page.getByTestId("receipt-line").first().getByTestId("line-product");
  await field.fill("29000000000011");
  await field.press("Enter");
  await expect(page.getByTestId("scan-result")).toContainText("administratorga murojaat qiling");
  await expect(page.getByTestId("scan-create")).toHaveCount(0);
});

test("A06/A12 (BE-35): filial telefoni va ish vaqti; auditda eski → yangi narx va login", async ({ page, context, baseURL }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  const token = await asStaff(context, baseURL!);
  const auth = { Authorization: `Bearer ${token}` };
  const id = 3;
  const before = ((await (await page.request.get(`${API}/admin/branches/${id}`, { headers: auth })).json()) as { branch: { phone?: string; hours?: string; is_24_7: boolean } }).branch;
  try {
    await page.goto(`/admin/filiallar/${id}`);
    await page.waitForLoadState("networkidle");
    await page.getByTestId("bf-phone").fill("71 200 00 03");
    await expect(page.getByTestId("bf-phone")).toHaveValue("+998 71 200-00-03");
    await expect(page.getByTestId("bf-hours")).toBeDisabled();
    await page.getByTestId("bf-247").click();
    await page.getByTestId("branch-save").click();
    await expect(page.getByTestId("branch-form")).toContainText("Ish vaqtini kiriting");
    await page.getByTestId("bf-hours").fill("08:00–22:00");
    await page.getByTestId("branch-save").click();
    await expect(page.getByTestId("branch-form")).toContainText("Saqlandi");
    const pub = (await (await page.request.get(`${API}/branches/${id}`)).json()) as { phone: string; hours: string };
    expect(pub).toMatchObject({ phone: "+998712000003", hours: "08:00–22:00" });
    await page.reload();
    await expect(page.getByTestId("bf-phone")).toHaveValue("+998 71 200-00-03");
    await expect(page.getByTestId("bf-hours")).toHaveValue("08:00–22:00");

    // Audit: narx o‘zgarishi — «eski → yangi», kim — login
    const p = ((await (await page.request.get(`${API}/admin/products/14`, { headers: auth })).json()) as { product: { pack_price: number } }).product.pack_price;
    await page.request.patch(`${API}/admin/products/14`, { headers: auth, data: { pack_price: p + 100 } });
    await page.request.patch(`${API}/admin/products/14`, { headers: auth, data: { pack_price: p } });
    await page.goto("/admin/audit?kind=prices");
    const row = page.getByTestId("audit-row").first();
    const g = (n: number) => String(n).replace(/\B(?=(\d{3})+(?!\d))/g, " ");
    await expect(row).toContainText(`${g(p + 100)} → ${g(p)}`);
    await expect(row).toContainText("admin");
  } finally {
    await page.request.patch(`${API}/admin/branches/${id}`, { headers: auth, data: { phone: before.phone ?? "", hours: before.hours ?? "", is_24_7: before.is_24_7 } });
  }
});

// A11 «Avto-demo» (jurnal §22): demo_ready_seconds / demo_travel_seconds, chegara 5–3600, izohda bekor qilish oynasi (vaqtning 1/3 qismi).
// Boshqa testlar ham avto-demo’dan foydalanadi — qiymat standartga yaqin (11/61) saqlanadi va oxirida avvalgisiga qaytariladi.
test("A11: Avto-demo — tayyor bo‘lish vaqti va kuryer yo‘li, chegara 5–3600", async ({ page, context, baseURL }) => {
  const token = await asStaff(context, baseURL!);
  const auth = { Authorization: `Bearer ${token}` };
  const get = async () => (await (await page.request.get(`${API}/admin/settings`, { headers: auth })).json()) as Record<string, string>;
  const before = await get();
  try {
    await page.setViewportSize({ width: 1440, height: 900 });
    await page.goto("/admin/sozlamalar");
    const card = page.getByTestId("settings-demo");
    await expect(card.getByRole("heading")).toHaveText("Avto-demo");
    const ready = page.getByTestId("set-demo_ready_seconds");
    const travel = page.getByTestId("set-demo_travel_seconds");
    await expect(ready).toHaveValue(before.demo_ready_seconds);
    await expect(travel).toHaveValue(before.demo_travel_seconds);
    await expect(card).toContainText("Kuryer «Yo‘lda» dan «Yetkazildi» gacha");

    // Izoh kiritilgan qiymatdan hisoblanadi: 120 s → «Yig‘ilmoqda» ≈40 s da, shu vaqtgacha bekor qilish mumkin
    await ready.fill("120");
    await expect(card).toContainText("«Yig‘ilmoqda» ≈40 soniyada");

    await ready.fill("4");
    await travel.fill("3601");
    await page.getByTestId("settings-save").click();
    await expect(card.getByText("5 dan 3600 gacha butun son kiriting")).toHaveCount(2);
    expect((await get()).demo_ready_seconds, "xato qiymat saqlanmaydi").toBe(before.demo_ready_seconds);

    await ready.fill("11");
    await travel.fill("61");
    await page.getByTestId("settings-save").click();
    await expect(page.getByTestId("settings-msg")).toHaveText("Saqlandi: 2 ta sozlama");
    const after = await get();
    expect([after.demo_ready_seconds, after.demo_travel_seconds]).toEqual(["11", "61"]);

    await page.reload();
    await expect(ready).toHaveValue("11");
    await expect(card).toContainText("«Yig‘ilmoqda» ≈4 soniyada");
  } finally {
    await page.request.put(`${API}/admin/settings`, {
      headers: auth,
      data: { demo_ready_seconds: Number(before.demo_ready_seconds), demo_travel_seconds: Number(before.demo_travel_seconds) },
    });
  }
});
