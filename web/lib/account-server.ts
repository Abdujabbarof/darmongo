import "server-only";
import { cache } from "react";
import { redirect } from "@/i18n/navigation";
import { api, ApiError } from "./api/server";
import type { Me } from "./api/types";

// Kabinet (S22–S27c) uchun server so‘rovlari: mijoz tokeni bilan; token eskirgan bo‘lsa — /kirish?next=… ga.

function toLogin(locale: string, here: string): never {
  redirect({ href: `/kirish?next=${encodeURIComponent(here)}`, locale });
  throw new Error("redirect");
}

/** GET /me — bitta so‘rovda bir marta (ramka va sahifa birga ishlatadi). */
const loadMe = cache(async (): Promise<Me | null> => {
  try {
    return await api<Me>("/me", { auth: "customer" });
  } catch (e) {
    if (e instanceof ApiError && e.status === 401) return null;
    throw e;
  }
});

export async function requireMe(locale: string, here: string): Promise<Me> {
  const me = await loadMe();
  return me ?? toLogin(locale, here);
}

/** Kabinet API so‘rovi: 401 → kirish sahifasi; 404 → null. */
export async function accountApi<T>(path: string, locale: string, here: string): Promise<T | null> {
  try {
    return await api<T>(path, { auth: "customer" });
  } catch (e) {
    if (e instanceof ApiError && e.status === 401) toLogin(locale, here);
    if (e instanceof ApiError && e.status === 404) return null;
    throw e;
  }
}
