import type { Product } from "./api/types";

// Mahsulot rejimi (qadoq / bo‘lib) bo‘yicha umumiy hisoblar — server va brauzer uchun.
export type Mode = "pack" | "unit";

export function unitName(p: Pick<Product, "unit_name_uz" | "unit_name_ru">, locale: string): string {
  return (locale === "ru" ? p.unit_name_ru : p.unit_name_uz) || (locale === "ru" ? "блистер" : "blister");
}

export const canSplit = (p: Pick<Product, "partial_sale_allowed" | "units_per_pack">) => p.partial_sale_allowed && p.units_per_pack > 1;

export function modePrice(p: Pick<Product, "unit_price" | "pack_price">, mode: Mode) {
  return mode === "unit" ? p.unit_price : p.pack_price;
}

export const capital = (s: string) => s.charAt(0).toLocaleUpperCase() + s.slice(1);
