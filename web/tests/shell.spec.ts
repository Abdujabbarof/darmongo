import { expect, test } from "@playwright/test";
import { prepare } from "./helpers";

// 1-bosqich funksional tekshiruvlari: til, filial (M2), M1, M5, BFF va cookie’lar, himoyalangan yo‘llar, S38 formasi.

test("til: uz ↔ ru — sahifa va so‘rov parametrlari saqlanadi", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto("/sahifa/offer?x=1");
  await expect(page.locator("html")).toHaveAttribute("lang", "uz");
  await page.getByRole("button", { name: "Русский" }).click();
  await expect(page).toHaveURL(/\/ru\/sahifa\/offer\?x=1$/);
  await expect(page.locator("html")).toHaveAttribute("lang", "ru");
  await expect(page.getByRole("heading", { level: 1 })).toHaveText("Публичная оферта");
  await expect(page.getByRole("link", { name: "Главная" }).first()).toBeVisible();
  const cookies = await page.context().cookies();
  expect(cookies.find((c) => c.name === "NEXT_LOCALE")?.value).toBe("ru");
  await page.getByRole("button", { name: "O‘zbekcha" }).click();
  await expect(page).toHaveURL(/\/sahifa\/offer\?x=1$/);
  await expect(page.getByRole("heading", { level: 1 })).toHaveText("Ommaviy oferta");
});

test("filial: birinchi tashrif — «Filialni tanlang», M2 dan tanlash cookie’ga yoziladi va saqlanadi", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto("/");
  const pill = page.getByTestId("branch-pill");
  await expect(pill).toHaveText(/Filialni tanlang/);
  await pill.click();
  const modal = page.getByTestId("branch-modal");
  await expect(modal.getByRole("heading", { name: "Buyurtmani qayerdan olasiz?" })).toBeVisible();
  await modal.getByPlaceholder("Filial nomi yoki manzil").fill("Chilonzor");
  await modal.getByText("Chilonzor", { exact: true }).click();
  await modal.getByRole("button", { name: "Tanlash" }).click();
  await expect(modal).toBeHidden();
  await expect(pill).toHaveText(/Chilonzor/);
  const c = (await page.context().cookies()).find((x) => x.name === "dg_branch");
  expect(c).toBeTruthy();
  const v = JSON.parse(decodeURIComponent(c!.value));
  expect(v.id).toBeGreaterThan(0);
  expect(v.mode).toBe("pickup");
  await page.reload();
  await expect(page.getByTestId("branch-pill")).toHaveText(/Chilonzor/);
});

test("filial: joylashuv berilsa — eng yaqin filial belgilanadi", async ({ page, context }) => {
  await context.grantPermissions(["geolocation"]);
  await context.setGeolocation({ latitude: 41.36, longitude: 69.28 });
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await page.getByTestId("branch-pill").click();
  const modal = page.getByTestId("branch-modal");
  await modal.getByRole("button", { name: "Joylashuvimni aniqlash" }).click();
  await expect(modal.getByText(/2,1\u00a0km/)).toBeVisible();
  await expect(modal.getByRole("radio").first()).toBeChecked();
  await modal.getByRole("button", { name: "Tanlash" }).click();
  await expect(page.getByTestId("branch-pill")).toHaveText(/19-mavze/);
});

test("filial: Esc oynani yopadi va fokus qaytadi", async ({ page }) => {
  await page.setViewportSize({ width: 1024, height: 800 });
  await page.goto("/");
  await page.getByTestId("branch-pill").focus();
  await page.keyboard.press("Enter");
  await expect(page.getByTestId("branch-modal")).toBeVisible();
  await page.keyboard.press("Escape");
  await expect(page.getByTestId("branch-modal")).toBeHidden();
  await expect(page.getByTestId("branch-pill")).toBeFocused();
});

test("M1: desktop mega menyu va mobil panel API toifalari bilan", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto("/");
  await page.getByTestId("catalog-button").click();
  const menu = page.getByTestId("catalog-menu");
  await expect(menu.getByRole("link", { name: "Dori vositalari" })).toBeVisible();
  await expect(menu.getByRole("link", { name: "Og‘riq va isitma" })).toBeVisible();
  await page.keyboard.press("Escape");
  await expect(menu).toBeHidden();

  await page.setViewportSize({ width: 390, height: 844 });
  await page.getByRole("button", { name: "Menyu" }).first().click();
  const drawer = page.getByTestId("catalog-drawer");
  await drawer.getByRole("button", { name: "Dori vositalari" }).click();
  await expect(drawer.getByRole("link", { name: "Allergiya" })).toBeVisible();
});

test("M5: savatga qo‘shilganda xabar va headerdagi son", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto("/");
  await page.evaluate(() => {
    localStorage.setItem("dg_cart", JSON.stringify([{ product_id: 1, mode: "pack", qty: 2, selected: true }]));
  });
  await page.reload();
  await expect(page.getByTestId("cart-badge").first()).toHaveText("1");
  await page.evaluate(() =>
    window.dispatchEvent(new CustomEvent("dg:cart-added", { detail: { product_id: 1, name: "Paratsetamol 500 mg №20", mode: "pack", qty: 2 } })),
  );
  const toast = page.getByTestId("cart-toast");
  await expect(toast).toContainText("Savatga qo‘shildi");
  await expect(toast).toContainText("7 000 so‘m");
  await expect(toast).toContainText("yetkazish bepul");
  await expect(toast).toBeHidden({ timeout: 8000 });
});

test("BFF: token qaytaruvchi yo‘llar proxy’da yopiq, Origin tekshiriladi", async ({ request, baseURL }) => {
  const blocked = await request.post("/api/proxy/auth/otp/verify", { data: {}, headers: { origin: baseURL! } });
  expect(blocked.status()).toBe(404);
  const csrf = await request.post("/api/proxy/feedback", { data: {}, headers: { origin: "https://evil.example" } });
  expect(csrf.status()).toBe(403);
  const ok = await request.get("/api/proxy/settings/public");
  expect(ok.status()).toBe(200);
  expect((await ok.json()).support_phone).toBeTruthy();
});

test("auth: SMS kod tekshiruvi tokenni httpOnly cookie’ga yozadi, brauzerga bermaydi; chiqish o‘chiradi", async ({ page, baseURL }) => {
  const phone = `+99890${Math.floor(1000000 + Math.random() * 8999999)}`;
  await page.goto("/");
  const req = page.request;
  await req.post("/api/proxy/auth/otp/request", { data: { phone }, headers: { origin: baseURL! } });
  const res = await req.post("/api/auth/otp/verify", { data: { phone, code: "1111", accept_terms: true }, headers: { origin: baseURL! } });
  expect(res.status()).toBe(200);
  const body = await res.json();
  expect(body.access_token).toBeUndefined();
  expect(body.customer.phone).toBe(phone);
  const cookie = (await page.context().cookies()).find((c) => c.name === "dg_customer");
  expect(cookie?.httpOnly).toBe(true);
  expect(cookie?.sameSite).toBe("Lax");
  const me = await req.get("/api/proxy/me");
  expect(me.status()).toBe(200);
  expect(await page.evaluate(() => document.cookie)).not.toContain("dg_customer");
  await page.goto("/profil");
  await expect(page).not.toHaveURL(/kirish/);
  await req.post("/api/auth/logout", { data: { scope: "customer" }, headers: { origin: baseURL! } });
  expect((await page.context().cookies()).find((c) => c.name === "dg_customer")).toBeUndefined();
});

test("himoyalangan yo‘llar: /profil → /kirish?next, /admin → /admin/kirish", async ({ request }) => {
  const p = await request.get("/ru/profil/buyurtmalar?tab=1", { maxRedirects: 0 });
  expect(p.status()).toBe(307);
  expect(p.headers().location).toContain("/ru/kirish?next=%2Fru%2Fprofil%2Fbuyurtmalar%3Ftab%3D1");
  const a = await request.get("/admin/buyurtmalar", { maxRedirects: 0 });
  expect(a.headers().location).toContain("/admin/kirish");
});

test("S38: forma tekshiruvi va yuborish (POST /feedback)", async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto("/kontaktlar");
  await page.getByRole("button", { name: "Yuborish" }).click();
  await expect(page.getByText("Ismingizni kiriting")).toBeVisible();
  await expect(page.getByText("Davom etish uchun rozilik kerak")).toBeVisible();
  await page.getByLabel("Ism").fill("Test mijoz");
  await page.getByLabel("Telefon").fill("901234567");
  await page.getByLabel("Mavzu").selectOption("delivery");
  await page.getByLabel("Xabar").fill("Yetkazish vaqti haqida savol");
  await page.getByText("Shaxsiy ma’lumotlarimni qayta ishlashga roziman").click();
  await page.getByRole("button", { name: "Yuborish" }).click();
  await expect(page.getByRole("heading", { name: "Murojaatingiz qabul qilindi" })).toBeVisible();
});

test("S37 va S39: mavjud bo‘lmagan sahifa — 404", async ({ page }) => {
  const r1 = await page.goto("/sahifa/bunday-yoq");
  expect(r1?.status()).toBe(404);
  await expect(page.getByRole("heading", { name: "Sahifa topilmadi" })).toBeVisible();
  const r2 = await page.goto("/ru/qandaydir/yol");
  expect(r2?.status()).toBe(404);
  await expect(page.getByRole("heading", { name: "Страница не найдена" })).toBeVisible();
});

test("SEO: canonical, hreflang va robots.txt", async ({ page, request }) => {
  await page.goto("/ru/kontaktlar");
  await expect(page.locator('link[rel="canonical"]')).toHaveAttribute("href", /\/ru\/kontaktlar$/);
  await expect(page.locator('link[hreflang="uz"]')).toHaveAttribute("href", /\/kontaktlar$/);
  const robots = await (await request.get("/robots.txt")).text();
  expect(robots).toContain("Disallow: /admin");
  expect(robots).toContain("Disallow: /ru/profil");
});

test("S37: «PDF yuklab olish» — brauzerning chop etish oynasi, fayl nomi hujjat nomidan", async ({ page }) => {
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto("/sahifa/offer");
  await page.evaluate(() => {
    (window as unknown as { __printed: string[] }).__printed = [];
    window.print = () => (window as unknown as { __printed: string[] }).__printed.push(document.title);
  });
  await page.getByRole("button", { name: "PDF yuklab olish" }).click();
  const titles = await page.evaluate(() => (window as unknown as { __printed: string[] }).__printed);
  expect(titles).toEqual(["DarmonGo — Ommaviy oferta"]);
  await expect(page.getByRole("button", { name: "Chop etish" })).toBeVisible();
});

// Xarita ota blokni to‘liq egallaydi va undan chiqmaydi. Avval o‘ram balandligi 0 px edi; S16 (olib ketish) da esa ota blok
// `relative` emasdi — xarita butun sahifani (header va filiallar ro‘yxatini) qoplab, bosishlarni to‘sardi.
test("xarita: barcha sahifalarda o‘z blokida (0 px emas, blokdan chiqmaydi)", async ({ browser, baseURL }) => {
  test.setTimeout(180_000);
  const base = baseURL ?? "http://localhost:3000";
  for (const [w, path, setup] of [
    [1440, "/dorixonalar", undefined],
    [1440, "/dorixonalar/1", undefined],
    [390, "/dorixonalar/1", undefined],
    [1440, "/kontaktlar", undefined],
    [1440, "/mahsulot/10/filiallar", undefined],
    [1440, "/rasmiylashtirish", "pickup"],
    [768, "/rasmiylashtirish", "pickup"],
    [1440, "/rasmiylashtirish", "delivery"],
    [1440, "/buyurtma/{order}/qabul-qilindi", "order-pickup"],
    [1440, "/buyurtma/{order}", "order-delivery"],
    [1440, "/profil/manzillar/yangi", "account"],
    [1440, "/admin/filiallar", "admin"],
  ] as const) {
    const ctx = await browser.newContext({ baseURL: base, viewport: { width: w, height: 900 } });
    const page = await ctx.newPage();
    await page.goto(await prepare(page, setup, base, path));
    await expect(page.locator(".leaflet-container").first(), `${path} @${w}`).toBeVisible({ timeout: 15_000 });
    const maps = await page.evaluate(() =>
      Array.from(document.querySelectorAll<HTMLElement>(".leaflet-container"))
        .map((m) => ({ r: m.getBoundingClientRect(), box: m.parentElement!.parentElement!.getBoundingClientRect() })) // xarita → o‘ram → ota blok
        .filter(({ r }) => r.width > 0)
        .map(({ r, box }) => ({
          h: Math.round(r.height),
          inside: r.left >= box.left - 1 && r.top >= box.top - 1 && r.right <= box.right + 1 && r.bottom <= box.bottom + 1,
        })),
    );
    expect(maps.length, `${path} @${w}`).toBeGreaterThan(0);
    for (const m of maps) {
      expect(m.h, `${path} @${w}: balandlik`).toBeGreaterThan(150);
      expect(m.inside, `${path} @${w}: xarita o‘z blokidan chiqmasin`).toBe(true);
    }
    await ctx.close();
  }
});

// Mobil «Ro‘yxat/Xarita» tablari (S14, S28): xarita ro‘yxat ochiq turganda yashirin blokda (0×0) ishga tushadi. Avval tab keyinroq
// ochilsa xarita bitta plitka va belgilarsiz qolardi (Leaflet o‘lchamni qayta o‘qimasdi) — jurnal §28.
test("xarita: mobil tabda yashirin yuklansa ham «Xarita» ochilganda to‘liq chiziladi (S14, S28)", async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  for (const path of ["/dorixonalar", "/mahsulot/10/filiallar"]) {
    await page.goto(path);
    const map = page.locator(".leaflet-container");
    await expect(map, path).toBeAttached({ timeout: 15_000 }); // xarita yashirin blokda ishga tushdi
    await expect(map, path).toBeHidden();
    await page.getByRole("radiogroup", { name: "Ko‘rinish" }).getByText("Xarita", { exact: true }).click();
    await expect(map, path).toBeVisible();
    // Plitkalar butun blokni qoplaydi; har bir belgining uchi (pastki o‘rtasi) blok ichida
    await expect
      .poll(
        () =>
          map.evaluate((el) => {
            const box = el.getBoundingClientRect();
            const tiles = Array.from(el.querySelectorAll("img.leaflet-tile")).map((t) => t.getBoundingClientRect());
            const covered = (x: number, y: number) => tiles.some((r) => x >= r.left && x <= r.right && y >= r.top && y <= r.bottom);
            const corners = [
              [box.left + 4, box.top + 4],
              [box.right - 4, box.top + 4],
              [box.left + 4, box.bottom - 4],
              [box.right - 4, box.bottom - 4],
            ];
            const pins = Array.from(el.querySelectorAll(".leaflet-marker-icon")).map((m) => m.getBoundingClientRect());
            const inside = pins.filter((r) => {
              const x = r.left + r.width / 2;
              return x >= box.left && x <= box.right && r.bottom >= box.top && r.bottom <= box.bottom;
            });
            return { covered: corners.every(([x, y]) => covered(x, y)), pins: pins.length >= 10, inside: inside.length === pins.length };
          }),
        { message: path },
      )
      .toEqual({ covered: true, pins: true, inside: true });
  }
});

// Umumiy fokus halqasi `@layer base` da: yumaloq maydon ichidagi input to‘rtburchak ramka olmaydi, chegara — formaning o‘zida
test("qidiruv: fokusda ichki to‘rtburchak ramka yo‘q, chegara — tabletka shaklida", async ({ page }) => {
  for (const w of [1440, 390]) {
    await page.setViewportSize({ width: w, height: 900 });
    await page.goto("/");
    const input = page.locator("header input[type=search]:visible").first();
    await input.click();
    await input.pressSequentially("pa");
    const s = await input.evaluate((el) => ({ outline: getComputedStyle(el).outlineStyle, ring: getComputedStyle(el.closest("form")!).boxShadow }));
    expect(s.outline, `input @${w}`).toBe("none");
    expect(s.ring, `forma @${w}`).toContain("inset");
  }
  // Klaviatura fokusi boshqa elementlarda saqlanadi
  await page.setViewportSize({ width: 1440, height: 900 });
  await page.goto("/");
  for (let i = 0; i < 3; i++) await page.keyboard.press("Tab");
  expect(await page.evaluate(() => getComputedStyle(document.activeElement!).outlineStyle)).toBe("solid");
});
