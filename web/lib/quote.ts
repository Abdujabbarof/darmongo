"use client";

import { apiFetch, ClientApiError } from "./api/client";
import type { Quote } from "./api/types";

export type QuoteItem = { product_id: number; mode: "pack" | "unit"; qty: number };

export type CartQuote = {
  quote: Quote;
  /** Yetkazish manzili hali yo‘q — narx olib ketish bo‘yicha, yetkazish narxi sozlamalardan taxminiy. */
  estimated: boolean;
  /** Tanlangan filialda hammasi yo‘q — eng yaqin «hammasi bor» filial tanlandi (D-38). */
  fallback: boolean;
};

/**
 * Savat narxi (S15, M5): yakuniy narx faqat backend’dan.
 * - yetkazish + manzil koordinatasi → delivery quote;
 * - yetkazish, manzil yo‘q → olib ketish quote (yetkazish narxi taxminiy);
 * - olib ketish → tanlangan filial; unda hammasi bo‘lmasa — filialsiz (backend eng yaqin «hammasi bor» filialni tanlaydi).
 */
export async function cartQuote(opts: {
  items: QuoteItem[];
  fulfillment: "pickup" | "delivery";
  branchId?: number;
  coords?: { lat: number; lng: number } | null;
}): Promise<CartQuote> {
  const post = (json: Record<string, unknown>) => apiFetch<Quote>("/checkout/quote", { method: "POST", json: { items: opts.items, ...json } });
  if (opts.fulfillment === "delivery") {
    if (opts.coords) return { quote: await post({ fulfillment: "delivery", lat: opts.coords.lat, lng: opts.coords.lng }), estimated: false, fallback: false };
    return { quote: await post({ fulfillment: "pickup" }), estimated: true, fallback: false };
  }
  if (opts.branchId) {
    try {
      return { quote: await post({ fulfillment: "pickup", branch_id: opts.branchId }), estimated: false, fallback: false };
    } catch (e) {
      if (!(e instanceof ClientApiError && e.code === "insufficient_stock")) throw e;
    }
  }
  return { quote: await post({ fulfillment: "pickup" }), estimated: false, fallback: !!opts.branchId };
}
