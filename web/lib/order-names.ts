import "server-only";
import type { Order } from "./api/types";
import { getProducts } from "./catalog-server";

/** Buyurtma qatorlari nomi faqat o‘zbekcha keladi — rus tilida mahsulotlar ro‘yxatidan (ids, BE-32) olinadi. */
export async function orderNames(order: Order, locale: string): Promise<Record<number, string> | undefined> {
  if (locale !== "ru" || !order.items.length) return undefined;
  const ids = [...new Set(order.items.map((i) => i.product_id))].join(",");
  const r = await getProducts(`/products?ids=${ids}&limit=200`).catch(() => null);
  return r ? Object.fromEntries(r.items.map((p) => [p.id, p.name_ru || p.name])) : undefined;
}
