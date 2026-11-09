import "server-only";
import { cache } from "react";
import { cookies } from "next/headers";
import { api, ApiError } from "./api/server";
import type { ProductPage } from "./api/types";
import { getCurrentBranch } from "./branch-server";
import { COOKIE_CUSTOMER } from "./constants";

/**
 * GET /products/{id}?branch_id — mahsulot sahifasi (S13, S14, M4).
 * Kirgan mijozga `is_favorite` bilan; 404 → null; boshqa xatolar yuqoriga (error.tsx).
 */
export const getProductPage = cache(async (id: number): Promise<ProductPage | null> => {
  if (!Number.isInteger(id) || id <= 0) return null;
  const branch = await getCurrentBranch();
  const path = `/products/${id}${branch ? `?branch_id=${branch.id}` : ""}`;
  const jar = await cookies();
  try {
    if (jar.has(COOKIE_CUSTOMER)) {
      try {
        return await api<ProductPage>(path, { auth: "customer" });
      } catch (e) {
        if (!(e instanceof ApiError && e.status === 401)) throw e;
      }
    }
    return await api<ProductPage>(path);
  } catch (e) {
    if (e instanceof ApiError && (e.status === 404 || e.status === 400)) return null;
    throw e;
  }
});

export function parseId(raw: string): number {
  return /^\d{1,9}$/.test(raw) ? Number(raw) : 0;
}
