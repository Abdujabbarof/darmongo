"use client";

import { useQuery } from "@tanstack/react-query";
import { useMemo } from "react";
import { apiFetch } from "@/lib/api/client";
import type { Me, Product } from "@/lib/api/types";
import { selectedItems, useCart } from "@/lib/cart";
import { useDraft, writeDraft, type CheckoutDraft } from "@/lib/checkout";
import { useSite } from "@/components/site/SiteProvider";
import { useCartProducts } from "./CartPage";

/** Rasmiylashtirish sahifalari uchun umumiy holat: qoralama (sessionStorage), belgilangan savat qatorlari, mahsulotlar, mijoz. */
export function useCheckoutBase() {
  const draft = useDraft();
  const items = useCart();
  const sel = useMemo(() => selectedItems(items), [items]);
  const { branch } = useSite();
  const products = useCartProducts(
    items.filter((x) => x.selected !== false),
    branch?.id,
  );
  const me = useQuery({ queryKey: ["me"], queryFn: () => apiFetch<Me>("/me") });

  const setDraft = (patch: Partial<CheckoutDraft>) => writeDraft(patch);

  /** Har bir mahsulot bo‘yicha kerakli birliklar (qadoq × units_per_pack + bo‘lib). */
  const needUnits = useMemo(() => {
    const m = new Map<number, number>();
    const map = products.data;
    for (const x of sel) {
      const p = map?.get(x.product_id);
      const u = x.mode === "unit" ? x.qty : x.qty * (p?.units_per_pack ?? 1);
      m.set(x.product_id, (m.get(x.product_id) ?? 0) + u);
    }
    return m;
  }, [sel, products.data]);

  const rxProducts: Product[] = products.data ? [...new Set(sel.map((x) => x.product_id))].map((id) => products.data!.get(id)).filter((p): p is Product => !!p && p.is_rx) : [];

  return { draft, setDraft, items, sel, products, me, needUnits, rxProducts, hydrated: draft !== null };
}
