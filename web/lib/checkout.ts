"use client";

import { useSyncExternalStore } from "react";
import type { PaymentMethod } from "./api/types";

// Rasmiylashtirish qoralamasi (S16–S18) — sessionStorage’da: sahifa yangilansa yoki orqaga qaytilsa yo‘qolmaydi,
// brauzer yopilganda o‘chadi. Narx va jami — har safar POST /checkout/quote dan (WEB_TZ §3).
export type CheckoutDraft = {
  fulfillment: "pickup" | "delivery";
  branch_id?: number;
  address?: string;
  lat?: number;
  lng?: number;
  address_id?: number;
  apartment?: string;
  entrance?: string;
  floor?: string;
  intercom?: string;
  courier_comment?: string;
  /** «Buyurtmani boshqa odam oladi» */
  other_recipient?: boolean;
  recipient_name?: string;
  recipient_phone?: string;
  payment_method?: PaymentMethod;
  erx_id?: string;
  /** POST /orders uchun — qayta urinishda o‘sha kalit (buyurtma ikki marta yaratilmaydi). */
  idempotency_key?: string;
};

const KEY = "dg_checkout";
let cache: CheckoutDraft | null = null;
const listeners = new Set<() => void>();

/** Qoralama mavjudmi (birinchi kirishda — sayt filiali rejimidan olinadi). */
export function hasDraft(): boolean {
  try {
    return sessionStorage.getItem(KEY) !== null;
  } catch {
    return false;
  }
}

export function readDraft(): CheckoutDraft {
  if (cache) return cache;
  try {
    const v = JSON.parse(sessionStorage.getItem(KEY) ?? "null") as CheckoutDraft | null;
    cache = v && (v.fulfillment === "pickup" || v.fulfillment === "delivery") ? v : { fulfillment: "pickup" };
  } catch {
    cache = { fulfillment: "pickup" };
  }
  return cache;
}

export function writeDraft(patch: Partial<CheckoutDraft>): CheckoutDraft {
  const next = { ...readDraft(), ...patch };
  cache = next;
  try {
    sessionStorage.setItem(KEY, JSON.stringify(next));
  } catch {
    /* noop */
  }
  listeners.forEach((l) => l());
  return next;
}

export function clearDraft() {
  cache = null;
  try {
    sessionStorage.removeItem(KEY);
  } catch {
    /* noop */
  }
  listeners.forEach((l) => l());
}

function subscribe(l: () => void) {
  listeners.add(l);
  return () => {
    listeners.delete(l);
  };
}

/** Qoralama (brauzerda); serverda va gidratatsiyagacha — null. */
export function useDraft(): CheckoutDraft | null {
  return useSyncExternalStore(subscribe, readDraft, () => null);
}

const noop = () => () => undefined;
/** Gidratatsiya tugadimi (localStorage/sessionStorage’ga tayangan bloklar uchun). */
export function useHydrated(): boolean {
  return useSyncExternalStore(
    noop,
    () => true,
    () => false,
  );
}

export function newIdempotencyKey(): string {
  return typeof crypto !== "undefined" && "randomUUID" in crypto
    ? crypto.randomUUID()
    : `${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 12)}`;
}

/** Telefon: «+998 90 123-45-67» ko‘rinishi; kirishda faqat 9 ta raqam. */
export function formatPhone(v: string): string {
  const d = v.replace(/\D/g, "").replace(/^998/, "").slice(0, 9);
  if (!d) return "";
  const parts = [d.slice(0, 2), d.slice(2, 5), d.slice(5, 7), d.slice(7, 9)].filter(Boolean);
  return `+998 ${parts[0]}${parts[1] ? ` ${parts[1]}` : ""}${parts[2] ? `-${parts[2]}` : ""}${parts[3] ? `-${parts[3]}` : ""}`;
}

export function phoneDigits(v: string): string {
  return v.replace(/\D/g, "").replace(/^998/, "").slice(0, 9);
}

export function isValidPhone(v: string): boolean {
  return phoneDigits(v).length === 9;
}
