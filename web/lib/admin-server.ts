import "server-only";
import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { cache } from "react";
import { api, ApiError } from "./api/server";
import type { Staff } from "./api/admin-types";
import { COOKIE_ADMIN_BRANCH } from "./constants";

// Admin panel server yordamchilari: GET /admin/me (xodim tokeni bilan), rol tekshiruvi.

const loadStaff = cache(async (): Promise<Staff | null> => {
  try {
    return await api<Staff>("/admin/me", { auth: "staff" });
  } catch (e) {
    if (e instanceof ApiError && (e.status === 401 || e.status === 403)) return null;
    throw e;
  }
});

/** Kirgan xodim; token yo‘q yoki eskirgan bo‘lsa — /admin/kirish. */
export async function requireStaff(): Promise<Staff> {
  const me = await loadStaff();
  if (!me) redirect("/admin/kirish");
  return me;
}

/** Faqat Super Admin sahifalari (Dashboard, Mahsulotlar, Filiallar, Sozlamalar, Audit) — filial xodimi buyurtmalarga qaytadi. */
export async function requireSuper(): Promise<Staff> {
  const me = await requireStaff();
  if (me.role !== "super_admin") redirect("/admin/buyurtmalar");
  return me;
}

/** Super Admin tepada tanlagan filial (0 — barcha filiallar). Filial xodimi uchun — o‘z filiali. */
export async function scopeBranchId(me: Staff): Promise<number> {
  if (me.role === "branch_staff") return me.branch_id ?? 0;
  const v = Number((await cookies()).get(COOKIE_ADMIN_BRANCH)?.value);
  return Number.isInteger(v) && v > 0 ? v : 0;
}

/** Admin API so‘rovi serverda: 401 → kirish sahifasi; 403, 404 yoki noto‘g‘ri id (422) → null. */
export async function staffApi<T>(path: string): Promise<T | null> {
  try {
    return await api<T>(path, { auth: "staff" });
  } catch (e) {
    if (e instanceof ApiError && e.status === 401) redirect("/admin/kirish");
    if (e instanceof ApiError && (e.status === 403 || e.status === 404 || e.status === 422 || e.status === 400)) return null;
    throw e;
  }
}
