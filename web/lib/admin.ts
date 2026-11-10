// Admin panel — mijoz va server uchun umumiy doimiylar (holat yorliqlari, menyu, filial tanlovi cookie’si).
import type { IconName } from "@/components/ui/Icon";
import type { OrderStatus } from "./api/types";
import type { BranchStatus, StaffRole } from "./api/admin-types";
import { COOKIE_ADMIN_BRANCH } from "./constants";

export const ADMIN_LOGIN = "/admin/kirish";

export type NavKey = "dashboard" | "orders" | "products" | "stock" | "receipt" | "branches" | "settings" | "audit";

/** admin.py NAV — tartib va ikonkalar; filial xodimi faqat Buyurtmalar, Qoldiq, Tovar qabul qilishni ko‘radi. */
export const NAV: { key: NavKey; href: string; icon: IconName; staff: boolean }[] = [
  { key: "dashboard", href: "/admin", icon: "grid", staff: false },
  { key: "orders", href: "/admin/buyurtmalar", icon: "box", staff: true },
  { key: "products", href: "/admin/mahsulotlar", icon: "blister", staff: false },
  { key: "stock", href: "/admin/qoldiq", icon: "doc", staff: true },
  { key: "receipt", href: "/admin/kirim", icon: "plus", staff: true },
  { key: "branches", href: "/admin/filiallar", icon: "pin", staff: false },
  { key: "settings", href: "/admin/sozlamalar", icon: "gear", staff: false },
  { key: "audit", href: "/admin/audit", icon: "list", staff: false },
];

export function navFor(role: StaffRole) {
  return NAV.filter((n) => role === "super_admin" || n.staff);
}

export type BadgeKind = "info" | "soft" | "rx";

/** Buyurtma holati → yorliq kaliti (admin.status_*) va nishon turi (admin.py STATUS). */
export function orderStatusKey(s: OrderStatus, fulfillment?: "pickup" | "delivery"): string {
  if (s === "delivered") return fulfillment === "pickup" ? "st_handed" : "st_delivered";
  return `st_${s}`;
}

export function orderBadge(s: OrderStatus): BadgeKind {
  if (s === "cancelled" || s === "failed") return "rx";
  if (s === "confirmed" || s === "delivered" || s === "returned" || s === "awaiting_payment") return "info";
  return "soft";
}

export function branchBadge(s: BranchStatus | string): BadgeKind {
  return s === "active" ? "soft" : s === "closed_temp" ? "rx" : "info";
}

/** Super Admin filial tanlovi (0 — barcha filiallar). Server sahifalari ham o‘qiydi. */
export function writeAdminBranch(id: number) {
  document.cookie = `${COOKIE_ADMIN_BRANCH}=${id}; path=/; max-age=${60 * 60 * 24 * 180}; samesite=lax`;
}

/** «DarmonGo — Yunusobod (DG-01)» → «DG-01 Yunusobod» (admin jadvallari, dizayndagidek). */
export function branchLabel(code: string, name: string): string {
  const short = name
    .replace(/^DarmonGo\s*[—–-]\s*/, "")
    .replace(new RegExp(`\\s*\\(${code}\\)$`), "")
    .trim();
  return `${code} ${short}`;
}

/** Narx/son kiritish: «29 000» → 29000; noto‘g‘ri bo‘lsa NaN. */
export function parseAmount(v: string): number {
  const d = v.replace(/[\s ]/g, "").replace(",", ".");
  return d === "" ? NaN : Number(d);
}

/** Audit `actor`: «super_admin:1» → rol va id. */
export function parseActor(actor: string): { role: string; id: string } {
  const [role, id = ""] = actor.split(":");
  return { role, id };
}

/** Dashboard summalari: ≥ 1 mln — «27,4 mln», aks holda guruhlangan son. */
export function formatMln(n: number, locale: string): string {
  if (Math.abs(n) >= 1_000_000) return `${(n / 1_000_000).toFixed(1).replace(".", ",")} ${locale === "ru" ? "млн" : "mln"}`;
  return Math.round(n)
    .toString()
    .replace(/\B(?=(\d{3})+(?!\d))/g, " ");
}

/** Foiz o‘zgarish (kechagiga nisbatan): «+12%», «−2%»; asos 0 bo‘lsa null. */
export function deltaPercent(cur: number, prev: number): string | null {
  if (!prev) return null;
  const p = Math.round(((cur - prev) / prev) * 100);
  return p > 0 ? `+${p}%` : p < 0 ? `−${Math.abs(p)}%` : "0%";
}

/** A12 filtrlari (GET /admin/audit?kind); "" — hammasi. */
export const AUDIT_KINDS = ["", "prices", "branches", "orders", "settings", "logins"] as const;
export type AuditKind = (typeof AUDIT_KINDS)[number];
