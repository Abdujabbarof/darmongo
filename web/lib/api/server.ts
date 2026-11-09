import "server-only";
import { cookies } from "next/headers";
import { API_PREFIX, COOKIE_CUSTOMER, COOKIE_STAFF } from "@/lib/constants";
import type { ApiErrorBody } from "./types";

export const API_INTERNAL_URL = process.env.API_INTERNAL_URL ?? "http://localhost:8080";

export class ApiError extends Error {
  constructor(
    public status: number,
    public code: string,
    message: string,
    public details?: Record<string, unknown>,
  ) {
    super(message);
  }
}

type Opts = {
  /** Qaysi token qo‘shiladi: mijoz yoki xodim. */
  auth?: "customer" | "staff";
  /** Soniyalarda kesh (ochiq ma’lumotnomalar uchun). Berilmasa — keshsiz. */
  revalidate?: number;
  method?: string;
  body?: unknown;
};

/** Server komponentlari uchun backend so‘rovi. Xatoda ApiError tashlaydi. */
export async function api<T>(path: string, opts: Opts = {}): Promise<T> {
  const headers: Record<string, string> = { Accept: "application/json" };
  if (opts.body !== undefined) headers["Content-Type"] = "application/json";
  if (opts.auth) {
    const jar = await cookies();
    const token = jar.get(opts.auth === "staff" ? COOKIE_STAFF : COOKIE_CUSTOMER)?.value;
    if (token) headers.Authorization = `Bearer ${token}`;
  }
  const res = await fetch(`${API_INTERNAL_URL}${API_PREFIX}${path}`, {
    method: opts.method ?? "GET",
    headers,
    body: opts.body === undefined ? undefined : JSON.stringify(opts.body),
    ...(opts.revalidate && !opts.auth ? { next: { revalidate: opts.revalidate } } : { cache: "no-store" as const }),
  });
  const text = await res.text();
  const data = text ? (JSON.parse(text) as unknown) : null;
  if (!res.ok) {
    const e = (data ?? {}) as ApiErrorBody;
    throw new ApiError(res.status, e.error ?? "internal_error", e.message ?? res.statusText, e.details);
  }
  return data as T;
}

/** Xatoni yutib, o‘rniga zaxira qiymat qaytaradi (qobiq bloklari uchun — sahifa yiqilmasin). */
export async function apiOr<T>(path: string, fallback: T, opts: Opts = {}): Promise<T> {
  try {
    return await api<T>(path, opts);
  } catch (e) {
    console.error(`[api] ${path}:`, e instanceof Error ? e.message : e);
    return fallback;
  }
}
