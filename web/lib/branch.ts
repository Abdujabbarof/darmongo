import { COOKIE_BRANCH } from "./constants";

// Tanlangan filial (dg_branch cookie). `chosen: false` — foydalanuvchi hali tanlamagan, standart DG-01 ishlatilmoqda.
export type SelectedBranch = {
  id: number;
  name: string;
  is247: boolean;
  chosen: boolean;
  mode: "pickup" | "delivery";
  lat?: number;
  lng?: number;
};

type Stored = { id: number; name: string; is247?: boolean; mode?: "pickup" | "delivery"; lat?: number; lng?: number };

export function decodeBranchCookie(raw: string | undefined): SelectedBranch | null {
  if (!raw) return null;
  try {
    const v = JSON.parse(decodeURIComponent(raw)) as Stored;
    if (!Number.isInteger(v.id) || v.id <= 0 || typeof v.name !== "string") return null;
    return {
      id: v.id,
      name: v.name.slice(0, 120),
      is247: v.is247 !== false,
      chosen: true,
      mode: v.mode === "delivery" ? "delivery" : "pickup",
      lat: typeof v.lat === "number" ? v.lat : undefined,
      lng: typeof v.lng === "number" ? v.lng : undefined,
    };
  } catch {
    return null;
  }
}

/** Brauzerda cookie yozish (server ham o‘qiydi — `branch_id` uchun). */
export function writeBranchCookie(b: Omit<SelectedBranch, "chosen">) {
  const v: Stored = { id: b.id, name: b.name, is247: b.is247, mode: b.mode, lat: b.lat, lng: b.lng };
  const secure = location.protocol === "https:" ? "; Secure" : "";
  document.cookie = `${COOKIE_BRANCH}=${encodeURIComponent(JSON.stringify(v))}; Path=/; Max-Age=${60 * 60 * 24 * 365}; SameSite=Lax${secure}`;
}
