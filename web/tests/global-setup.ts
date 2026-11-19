import { request } from "@playwright/test";
import { API } from "./helpers";

// Test zaxirasi (19.11, jurnal §33). Har bir to‘liq yurish buyurtma yaratadi: band qilingan va yetkazilgan buyurtmalar
// qoldiqni kamaytiradi, vaqt o‘tib testlar «yetarli emas» (409) bilan yiqiladi. Shuning uchun yurishdan oldin testlar
// ishlatadigan mahsulotlarning qoldig‘i kam qolgan filiallarga A08 kirim hujjati yoziladi (POST /admin/goods-receipts).
// Faqat lokal API’da (localhost / 127.0.0.1): server bazasiga hech qachon yozilmaydi. Buyurtmalarga tegilmaydi.
const PRODUCTS = [1, 6, 9, 10]; // tests/*.ts dagi product_id lar
const MIN_UNITS = 20; // filialda shundan kam qolsa — to‘ldiriladi
const PACKS = 30; // bitta kirimda qadoq soni

type Availability = { items: { id: number; status: string; available_units: number }[] };

export default async function globalSetup() {
  const host = new URL(API).hostname;
  if (!["localhost", "127.0.0.1", "[::1]"].includes(host)) {
    console.log(`[zaxira] API lokal emas (${host}) — kirim qilinmaydi`);
    return;
  }
  const ctx = await request.newContext();
  try {
    // Filial → qoldig‘i kam mahsulotlar (arxivlangan filialga kirim qilinmaydi)
    const low = new Map<number, number[]>();
    for (const id of PRODUCTS) {
      const r = await ctx.get(`${API}/products/${id}/availability`);
      if (!r.ok()) continue;
      for (const b of ((await r.json()) as Availability).items)
        if (b.status === "active" && b.available_units < MIN_UNITS) low.set(b.id, [...(low.get(b.id) ?? []), id]);
    }
    if (low.size === 0) return;

    const login = await ctx.post(`${API}/admin/auth/login`, { data: { username: "admin", password: "DarmonGo2026!" } });
    if (!login.ok()) {
      console.warn(`[zaxira] admin kirishi: ${login.status()} — kirim qilinmadi`);
      return;
    }
    const { access_token } = (await login.json()) as { access_token: string };
    // Bir kunda bitta seriya va bitta muddat — qayta ishga tushirishda partiya to‘qnashuvi (batch_conflict) bo‘lmaydi
    const now = new Date();
    const today = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, "0")}-${String(now.getDate()).padStart(2, "0")}`;
    const series = `E2E-${today.replace(/-/g, "")}`;
    const expiry = `${now.getFullYear() + 2}-12-31`;
    let lines = 0;
    for (const [branch, ids] of low) {
      const r = await ctx.post(`${API}/admin/goods-receipts`, {
        headers: { Authorization: `Bearer ${access_token}` },
        data: {
          branch_id: branch,
          supplier: "Playwright — test zaxirasi",
          doc_number: `E2E-${Date.now()}-${branch}`,
          doc_date: today,
          lines: ids.map((product_id) => ({ product_id, series, expiry_date: expiry, packs: PACKS, purchase_price: 0 })),
        },
      });
      if (r.ok()) lines += ids.length;
      else console.warn(`[zaxira] filial ${branch}: ${r.status()} ${(await r.text()).slice(0, 160)}`);
    }
    console.log(`[zaxira] ${low.size} ta filialga ${lines} ta qator kirim qilindi (har biri ${PACKS} qadoq)`);
  } catch (e) {
    console.warn(`[zaxira] o‘tkazib yuborildi: ${(e as Error).message}`);
  } finally {
    await ctx.dispose();
  }
}
