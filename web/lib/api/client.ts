"use client";

import type { ApiErrorBody } from "./types";

export class ClientApiError extends Error {
  constructor(
    public status: number,
    public code: string,
    message: string,
    public details?: Record<string, unknown>,
  ) {
    super(message);
  }
}

/** Brauzerdan backend’ga — faqat BFF orqali (/api/proxy/...). Tarmoq xatosi: code = "network_error". */
export async function apiFetch<T>(path: string, init: RequestInit & { json?: unknown } = {}): Promise<T> {
  const { json, headers, ...rest } = init;
  let res: Response;
  try {
    res = await fetch(`/api/proxy${path.startsWith("/") ? path : `/${path}`}`, {
      ...rest,
      headers: { Accept: "application/json", ...(json !== undefined ? { "Content-Type": "application/json" } : {}), ...headers },
      body: json !== undefined ? JSON.stringify(json) : rest.body,
      credentials: "same-origin",
    });
  } catch {
    throw new ClientApiError(0, "network_error", "network");
  }
  const text = await res.text();
  let data: unknown = null;
  try {
    data = text ? JSON.parse(text) : null;
  } catch {
    data = null;
  }
  if (!res.ok) {
    const e = (data ?? {}) as ApiErrorBody;
    throw new ClientApiError(res.status, e.error ?? (res.status >= 500 ? "internal_error" : "unknown"), e.message ?? "", e.details);
  }
  return data as T;
}
