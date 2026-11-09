"use client";

import { useSyncExternalStore } from "react";
import { CART_STORAGE_KEY } from "./constants";

// Savat brauzerda (WEB_TZ §3): faqat mahsulot, rejim va miqdor. Narx va jami — faqat POST /checkout/quote dan.
export type CartItem = { product_id: number; mode: "pack" | "unit"; qty: number; selected?: boolean };
export type CartAddedMeta = { product_id: number; name: string; name_ru?: string; mode: "pack" | "unit"; qty: number; image_url?: string };

const EMPTY: CartItem[] = [];
let cache: CartItem[] | null = null;
const listeners = new Set<() => void>();

function read(): CartItem[] {
  if (cache) return cache;
  try {
    const raw = localStorage.getItem(CART_STORAGE_KEY);
    const v = raw ? (JSON.parse(raw) as unknown) : [];
    cache = Array.isArray(v)
      ? v.filter(
          (x): x is CartItem =>
            !!x && Number.isInteger(x.product_id) && (x.mode === "pack" || x.mode === "unit") && Number.isInteger(x.qty) && x.qty > 0,
        )
      : [];
  } catch {
    cache = [];
  }
  return cache;
}

function write(items: CartItem[]) {
  cache = items;
  try {
    localStorage.setItem(CART_STORAGE_KEY, JSON.stringify(items));
  } catch {
    /* xotira to‘lgan yoki yopiq — savat shu sahifada ishlayveradi */
  }
  listeners.forEach((l) => l());
}

function subscribe(l: () => void) {
  listeners.add(l);
  const onStorage = (e: StorageEvent) => {
    if (e.key === CART_STORAGE_KEY) {
      cache = null;
      l();
    }
  };
  window.addEventListener("storage", onStorage);
  return () => {
    listeners.delete(l);
    window.removeEventListener("storage", onStorage);
  };
}

export function useCart(): CartItem[] {
  return useSyncExternalStore(subscribe, read, () => EMPTY);
}

export const cart = {
  get: read,
  set: write,
  add(item: CartItem, meta?: CartAddedMeta) {
    const items = read();
    const i = items.findIndex((x) => x.product_id === item.product_id && x.mode === item.mode);
    const next = i >= 0 ? items.map((x, j) => (j === i ? { ...x, qty: x.qty + item.qty } : x)) : [...items, { ...item, selected: true }];
    write(next);
    if (meta) window.dispatchEvent(new CustomEvent<CartAddedMeta>("dg:cart-added", { detail: meta }));
  },
  remove(product_id: number, mode: "pack" | "unit") {
    write(read().filter((x) => !(x.product_id === product_id && x.mode === mode)));
  },
  clear() {
    write([]);
  },
};
