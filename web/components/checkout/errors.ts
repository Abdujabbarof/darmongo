import { ClientApiError } from "@/lib/api/client";

// Backend xato kodlari → foydalanuvchi matni (orderErrors.* kalitlari). Noma’lum kod — umumiy matn.
const KNOWN = [
  "network_error",
  "rx_delivery_not_allowed",
  "insufficient_stock",
  "delivery_out_of_zone",
  "cold_chain_pickup_only",
  "partial_sale_not_allowed",
  "erx_required",
  "payment_method_not_allowed",
  "validation_error",
  "unauthorized",
  "not_found",
  "rate_limited",
] as const;

type T = (key: string) => string;

export function errorCode(e: unknown): string {
  return e instanceof ClientApiError ? e.code : "network_error";
}

export function errorText(t: T, e: unknown): string {
  const code = errorCode(e);
  return (KNOWN as readonly string[]).includes(code) ? t(code) : t("unknown");
}
