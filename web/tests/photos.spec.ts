import { expect, test, type APIRequestContext } from "@playwright/test";
import { API, login, seedCart } from "./helpers";

// Mahsulot fotosi (20.11, jurnal §35, W-59). Foto bo‘lsa, u ramkani to‘ldiradi (object-fit: cover, oq fon) va
// joy egallovchi miniatyuralar ko‘rsatilmaydi. S14, S15, S23, S24 va M4 miniatyuralarida ham foto chiqadi.
// Lokal bazada fotolar yo‘q. Shuning uchun test vaqtida boshqa testlarda ishlatilmaydigan 57-mahsulotga sayt ichidagi
// rasm (`/brand/favicon.svg`) yoziladi (A04, PATCH) va oxirida asl qiymati qaytariladi.
const PRODUCT = 57;
const PHOTO = "/brand/favicon.svg";
const PHONE = "+998901110057"; // alohida mijoz: boshqa testlarning faol buyurtmalariga tegmaydi
const BRANCH = 3; // 1-filial emas: admin testlari 1-filialning oxirgi buyurtmasini oladi

async function adminToken(request: APIRequestContext) {
  const r = await request.post(`${API}/admin/auth/login`, { data: { username: "admin", password: "DarmonGo2026!" } });
  return ((await r.json()) as { access_token: string }).access_token;
}

async function setPhoto(request: APIRequestContext, token: string, url: string) {
  const r = await request.patch(`${API}/admin/products/${PRODUCT}`, { headers: { Authorization: `Bearer ${token}` }, data: { image_url: url } });
  expect(r.ok(), await r.text()).toBeTruthy();
}

test("W-59: foto ramkani to‘ldiradi (cover) — S13, S14, S15, M4, S23, S24", async ({ page, context, baseURL, request }) => {
  test.setTimeout(120_000);
  const admin = await adminToken(request);
  const raw = (await (await request.get(`${API}/products/${PRODUCT}`)).json()) as { image_url?: string; product?: { image_url?: string } };
  const before = (raw.product ?? raw).image_url ?? "";
  await setPhoto(request, admin, PHOTO);
  try {
    await test.step("S13: asosiy foto — butun ramka, oq fon, joy egallovchi miniatyuralar yo‘q", async () => {
      for (const w of [390, 1440]) {
        await page.setViewportSize({ width: w, height: 900 });
        await page.goto(`/mahsulot/${PRODUCT}`);
        const gallery = page.getByTestId("pdp-gallery");
        const photo = page.getByTestId("pdp-photo");
        await expect(photo).toHaveAttribute("src", PHOTO);
        await expect(photo).toHaveCSS("object-fit", "cover");
        await expect(photo).toHaveCSS("background-color", "rgb(255, 255, 255)");
        await expect.poll(() => photo.evaluate((i: HTMLImageElement) => (i.complete ? i.naturalWidth : 0))).toBeGreaterThan(0);
        const g = (await gallery.boundingBox())!;
        const b = (await photo.boundingBox())!;
        expect(Math.abs(b.width - g.width), `@${w}: ramka kengligi`).toBeLessThan(1);
        expect(b.height / b.width, `@${w}: ramka nisbati`).toBeCloseTo(w < 600 ? 0.8 : 0.86, 2);
        await expect(gallery.locator(".img-placeholder")).toHaveCount(0);
      }
      // Fotosiz mahsulot — dizayndagi joy egallovchi blok va miniatyuralar qoladi
      await page.goto("/mahsulot/1");
      await expect(page.getByTestId("pdp-photo")).toHaveCount(0);
      await expect(page.getByTestId("pdp-gallery").locator(".img-placeholder")).not.toHaveCount(0);
    });

    await test.step("S14: mahsulot boshidagi miniatyura", async () => {
      await page.goto(`/mahsulot/${PRODUCT}/filiallar`);
      await expect(page.locator(`main img[src="${PHOTO}"]`)).toBeVisible();
    });

    await test.step("S15: savat qatori", async () => {
      await seedCart(page, [{ product_id: PRODUCT, mode: "pack", qty: 1, selected: true }]);
      await page.goto("/savat");
      const thumb = page.getByTestId("cart-row").locator(`img[src="${PHOTO}"]`);
      await expect(thumb).toBeVisible();
      await expect(thumb).toHaveCSS("object-fit", "cover");
    });

    const token = await login(context, baseURL!, PHONE);
    const auth = { Authorization: `Bearer ${token}` };

    await test.step("M4: «1 bosishda sotib olish» oynasi", async () => {
      await page.goto(`/mahsulot/${PRODUCT}`);
      await page.getByTestId("quick-buy-open").click();
      await expect(page.getByTestId("quick-buy").locator(`img[src="${PHOTO}"]`)).toBeVisible();
    });

    // Shu mijozning 57-mahsulotli faol buyurtmasi (bo‘lmasa — DG-03 dan olib ketish, naqd)
    const active = (await (await request.get(`${API}/orders?group=active&limit=50`, { headers: auth })).json()) as {
      items?: { id: number; fulfillment: string; preview_product_ids: number[] }[];
    };
    let id = active.items?.find((o) => o.fulfillment === "pickup" && o.preview_product_ids?.includes(PRODUCT))?.id;
    if (!id) {
      const r = await request.post(`${API}/orders`, {
        headers: { ...auth, "Idempotency-Key": `${Date.now()}-${Math.random()}` },
        data: { items: [{ product_id: PRODUCT, mode: "pack", qty: 1 }], fulfillment: "pickup", payment_method: "cash", branch_id: BRANCH },
      });
      expect(r.ok(), await r.text()).toBeTruthy();
      id = ((await r.json()) as { id: number }).id;
    }

    await test.step("S24: buyurtma qatori", async () => {
      await page.goto(`/profil/buyurtmalar/${id}`);
      const thumb = page.getByTestId("order-detail").locator(`img[src="${PHOTO}"]`);
      await expect(thumb).toBeVisible();
      await expect(thumb).toHaveCSS("object-fit", "cover");
    });

    await test.step("S23: buyurtma kartasi", async () => {
      await page.goto("/profil/buyurtmalar");
      const card = page.getByTestId("order-card").filter({ has: page.locator(`a[href$="/profil/buyurtmalar/${id}"]`) });
      await expect(card.locator(`img[src="${PHOTO}"]`)).toBeVisible();
    });
  } finally {
    await setPhoto(request, admin, before);
  }
});
