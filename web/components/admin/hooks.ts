"use client";

import { useQuery, type UseQueryOptions } from "@tanstack/react-query";
import { useEffect, useState } from "react";
import { useTranslations } from "next-intl";
import { apiFetch, ClientApiError } from "@/lib/api/client";
import { ADMIN_LOGIN, parseActor } from "@/lib/admin";
import { useAdmin } from "./AdminProvider";

/** Xodim sessiyasi tugagan (401) — kirish sahifasiga. */
export function handleAuthError(e: unknown) {
  if (e instanceof ClientApiError && e.status === 401) window.location.assign(ADMIN_LOGIN);
}

/** Admin GET so‘rovi (React Query): 401 bo‘lsa kirish sahifasiga o‘tadi. */
export function useAdminQuery<T>(key: unknown[], path: string | null, opts: Omit<UseQueryOptions<T>, "queryKey" | "queryFn"> = {}) {
  return useQuery<T>({
    ...opts,
    queryKey: ["admin", ...key],
    queryFn: async () => {
      try {
        return await apiFetch<T>(path!);
      } catch (e) {
        handleAuthError(e);
        throw e;
      }
    },
    enabled: path !== null && (opts.enabled ?? true),
  });
}

/** API xato kodi → foydalanuvchi matni (admin.err_*); noma’lum bo‘lsa backend xabari yoki umumiy matn. */
export function useErrorText() {
  const t = useTranslations("admin");
  return (e: unknown): string => {
    if (e instanceof ClientApiError) {
      if (e.code === "network_error") return t("err_network");
      const key = `err_${e.code}`;
      if (t.has(key)) return t(key);
      return e.message || t("err_unknown");
    }
    return t("err_unknown");
  };
}

/** Holat o‘zgartiruvchi so‘rov (POST/PATCH/PUT) — BFF orqali. */
export async function adminSend<T>(path: string, method: "POST" | "PATCH" | "PUT", json: unknown): Promise<T> {
  try {
    return await apiFetch<T>(path, { method, json });
  } catch (e) {
    handleAuthError(e);
    throw e;
  }
}

/** Audit/narx tarixi muallifi: «super_admin:1» → joriy xodim bo‘lsa login, aks holda «Super Admin #1»; «system:demo» → «Tizim (demo)». */
export function useActorLabel() {
  const t = useTranslations("admin");
  const { me } = useAdmin();
  /** login — BE-35: audit javobidagi actor_login (bo‘lsa, shuni ko‘rsatamiz). */
  return (actor: string, login?: string): string => {
    if (!actor) return "—";
    if (login) return login;
    const { role, id } = parseActor(actor);
    if (`${role}:${id}` === `${me.role}:${me.id}`) return me.username;
    if (role === "system") return id === "demo" ? t("actorDemo") : t("actorSystem");
    if (role === "super_admin" || role === "branch_staff" || role === "customer") return `${t(`actor_${role}`)} #${id}`;
    return actor;
  };
}

/** Qidiruv maydoni uchun kechiktirilgan qiymat (har harfda so‘rov ketmasin). */
export function useDebounced<T>(value: T, ms = 300): T {
  const [v, setV] = useState(value);
  useEffect(() => {
    const id = setTimeout(() => setV(value), ms);
    return () => clearTimeout(id);
  }, [value, ms]);
  return v;
}
