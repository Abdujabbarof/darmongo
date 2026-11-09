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
  /** Miqdorni o‘rnatish (1…99). */
  setQty(product_id: number, mode: "pack" | "unit", qty: number) {
    const q = Math.max(1, Math.min(99, Math.round(qty)));
    write(read().map((x) => (x.product_id === product_id && x.mode === mode ? { ...x, qty: q } : x)));
  },
  /** Qadoq ↔ blister: shu rejimdagi qator bo‘lsa — miqdorlar qo‘shiladi. */
  setMode(product_id: number, from: "pack" | "unit", to: "pack" | "unit") {
    if (from === to) return;
    const items = read();
    const src = items.find((x) => x.product_id === product_id && x.mode === from);
    if (!src) return;
    const dst = items.find((x) => x.product_id === product_id && x.mode === to);
    write(
      dst
        ? items.filter((x) => x !== src).map((x) => (x === dst ? { ...x, qty: Math.min(99, x.qty + src.qty) } : x))
        : items.map((x) => (x === src ? { ...x, mode: to } : x)),
    );
  },
  setSelected(product_id: number, mode: "pack" | "unit", selected: boolean) {
    write(read().map((x) => (x.product_id === product_id && x.mode === mode ? { ...x, selected } : x)));
  },
  selectAll(selected: boolean) {
    write(read().map((x) => ({ ...x, selected })));
  },
  removeSelected() {
    write(read().filter((x) => x.selected === false));
  },
  /** Buyurtma berilgach: buyurtmaga kirgan qatorlarni olib tashlash. */
  removeLines(lines: { product_id: number; mode: "pack" | "unit" }[]) {
    write(read().filter((x) => !lines.some((l) => l.product_id === x.product_id && l.mode === x.mode)));
  },
};

/** Buyurtmaga ketadigan qatorlar — belgilanganlari. */
export function selectedItems(items: CartItem[]) {
  return items.filter((x) => x.selected !== false).map(({ product_id, mode, qty }) => ({ product_id, mode, qty }));
}
