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
