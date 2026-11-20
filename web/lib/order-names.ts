import "server-only";
import type { Order, OrderSummary, Product } from "./api/types";
import { getProducts } from "./catalog-server";

// Buyurtma qatorlarida mahsulotning rus nomi va fotosi yo‘q — ular mahsulotlar ro‘yxatidan (`/products?ids=`, BE-32) olinadi.
async function byIds(ids: number[]): Promise<Product[]> {
  const uniq = [...new Set(ids)];
  if (!uniq.length) return [];
  const r = await getProducts(`/products?ids=${uniq.join(",")}&limit=200`).catch(() => null);
  return r?.items ?? [];
}

const namesOf = (list: Product[]): Record<number, string> => Object.fromEntries(list.map((p) => [p.id, p.name_ru || p.name]));
/** Fotosi bor mahsulotlar: id → `image_url` (jurnal §35, W-59). */
const imagesOf = (list: Product[]): Record<number, string> => Object.fromEntries(list.filter((p) => p.image_url).map((p) => [p.id, p.image_url]));

/** S20: buyurtma qatorlari nomi faqat o‘zbekcha keladi — rus tilida ro‘yxatdan olinadi. */
export async function orderNames(order: Order, locale: string): Promise<Record<number, string> | undefined> {
  if (locale !== "ru") return undefined;
  const list = await byIds(order.items.map((i) => i.product_id));
  return list.length ? namesOf(list) : undefined;
}

/** S24: qatorlar nomi (rus tilida) va fotosi. */
export async function orderProducts(order: Order, locale: string): Promise<{ names?: Record<number, string>; images: Record<number, string> }> {
  const list = await byIds(order.items.map((i) => i.product_id));
  return { names: locale === "ru" && list.length ? namesOf(list) : undefined, images: imagesOf(list) };
}

/** S22, S23: buyurtma kartasidagi miniatyuralar (`preview_product_ids` — dastlabki 3 qator) fotosi. */
export async function previewImages(orders: OrderSummary[]): Promise<Record<number, string>> {
  return imagesOf(await byIds(orders.flatMap((o) => o.preview_product_ids ?? [])));
}
