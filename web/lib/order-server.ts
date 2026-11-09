import "server-only";
import { api, ApiError } from "./api/server";
import type { Order } from "./api/types";

/** GET /orders/{id} — faqat o‘z buyurtmasi. null: topilmadi yoki boshqa mijozniki; "auth": token eskirgan. */
export async function getOrder(id: number): Promise<Order | null | "auth"> {
  if (!Number.isInteger(id) || id <= 0) return null;
  try {
    return await api<Order>(`/orders/${id}`, { auth: "customer" });
  } catch (e) {
    if (e instanceof ApiError && e.status === 401) return "auth";
    if (e instanceof ApiError && [400, 403, 404].includes(e.status)) return null;
    throw e;
  }
}
