// Katalog yordamchilari (server va mijoz uchun umumiy): URL filtrlari, sahifalash, nomlar.
import type { Banner } from "./api/types";

export const PAGE_SIZE = 24;

export const SORTS = ["popular", "price_asc", "price_desc", "new", "name"] as const;
export type Sort = (typeof SORTS)[number] | "relevance";

/** Foydalanuvchi o‘zgartira oladigan filtrlar — URL’da shu nomlar bilan (API parametrlari bilan bir xil). */
export type Filters = {
  in_branch: boolean;
  delivery: boolean;
  rx: "" | "otc" | "rx";
  partial: boolean;
  tag: string[];
  form: string[];
  brand: string[];
  country: string[];
  price_min: number | null;
  price_max: number | null;
};

/** Sahifaning o‘zgarmas konteksti (toifa, brend, modda…) — foydalanuvchi filtri emas. */
export type BaseQuery = Partial<Record<"category" | "brand" | "manufacturer" | "form" | "inn" | "q" | "collection" | "letter", string>>;

/** «Ko‘p tanlovli» guruhlar — disjunktiv facet uchun alohida so‘rov qilinadi. */
export const LIST_GROUPS = ["tag", "form", "brand", "country"] as const;
export type ListGroup = (typeof LIST_GROUPS)[number];

export const EMPTY_FILTERS: Filters = {
  in_branch: false,
  delivery: false,
  rx: "",
  partial: false,
  tag: [],
  form: [],
  brand: [],
  country: [],
  price_min: null,
  price_max: null,
};

type SP = Record<string, string | string[] | undefined> | URLSearchParams;

function get(sp: SP, k: string): string {
  const v = sp instanceof URLSearchParams ? sp.get(k) : sp[k];
  return (Array.isArray(v) ? v[0] : v) ?? "";
}

const list = (s: string) =>
  s
    .split(",")
    .map((x) => x.trim())
    .filter(Boolean)
    .slice(0, 30);

const num = (s: string) => {
  const n = Number(s);
  return s !== "" && Number.isFinite(n) && n >= 0 ? Math.round(n) : null;
};

export function parseFilters(sp: SP): Filters {
  const rx = get(sp, "rx");
  return {
    in_branch: get(sp, "in_branch") === "1",
    delivery: get(sp, "delivery") === "1",
    rx: rx === "otc" || rx === "rx" ? rx : "",
    partial: get(sp, "partial") === "1",
    tag: list(get(sp, "tag")),
    form: list(get(sp, "form")),
    brand: list(get(sp, "brand")),
    country: list(get(sp, "country")),
    price_min: num(get(sp, "price_min")),
    price_max: num(get(sp, "price_max")),
  };
}

export function parseSort(sp: SP, hasQuery: boolean, fallback?: Sort): Sort {
  const s = get(sp, "sort");
  if ((SORTS as readonly string[]).includes(s)) return s as Sort;
  return fallback ?? (hasQuery ? "relevance" : "popular");
}

export function parsePage(sp: SP): number {
  const n = Number(get(sp, "page"));
  return Number.isInteger(n) && n > 1 && n < 10000 ? n : 1;
}

/** Faol filtrlar soni (M6 tugmasi «Filtrlar (N)»). */
export function countFilters(f: Filters): number {
  return (
    Number(f.in_branch) +
    Number(f.delivery) +
    Number(!!f.rx) +
    Number(f.partial) +
    f.tag.length +
    f.form.length +
    f.brand.length +
    f.country.length +
    Number(f.price_min !== null || f.price_max !== null)
  );
}

/** Sahifa URL’i uchun so‘rov qatori (bo‘sh qiymatlar yozilmaydi). */
export function filtersToSearch(f: Filters, sort: Sort, defaultSort: Sort, extra: Record<string, string> = {}): string {
  const p = new URLSearchParams(extra);
  if (f.in_branch) p.set("in_branch", "1");
  if (f.delivery) p.set("delivery", "1");
  if (f.rx) p.set("rx", f.rx);
  if (f.partial) p.set("partial", "1");
  for (const g of LIST_GROUPS) if (f[g].length) p.set(g, f[g].join(","));
  if (f.price_min !== null) p.set("price_min", String(f.price_min));
  if (f.price_max !== null) p.set("price_max", String(f.price_max));
  if (sort !== defaultSort) p.set("sort", sort);
  const s = p.toString();
  return s ? `?${s}` : "";
}

/**
 * Backend so‘rovi: kontekst + filtrlar. Kontekstdagi ro‘yxat (masalan, brend sahifasi) foydalanuvchi filtri bilan
 * qo‘shilmaydi — kontekst ustun turadi. `omit` — disjunktiv facet uchun bitta guruhni chiqarib tashlash.
 */
export function apiProductQuery(
  base: BaseQuery,
  f: Filters,
  o: { sort?: Sort; branchId?: number | null; limit?: number; offset?: number; facets?: boolean; omit?: ListGroup | "rx" | "price" } = {},
): string {
  const p = new URLSearchParams();
  for (const [k, v] of Object.entries(base)) if (v) p.set(k, v);
  if (o.branchId) p.set("branch_id", String(o.branchId));
  if (f.in_branch && o.branchId) p.set("in_branch", "true");
  if (f.delivery) p.set("delivery", "true");
  if (f.rx && o.omit !== "rx") p.set("rx", f.rx);
  if (f.partial) p.set("partial", "true");
  for (const g of LIST_GROUPS) {
    if (g === o.omit || !f[g].length || (g !== "tag" && base[g as keyof BaseQuery])) continue;
    p.set(g, f[g].join(","));
  }
  if (o.omit !== "price") {
    if (f.price_min !== null) p.set("price_min", String(f.price_min));
    if (f.price_max !== null) p.set("price_max", String(f.price_max));
  }
  if (o.sort && o.sort !== "popular" && o.sort !== "relevance") p.set("sort", o.sort);
  p.set("limit", String(o.limit ?? PAGE_SIZE));
  if (o.offset) p.set("offset", String(o.offset));
  if (o.facets === false) p.set("facets", "false");
  return `/products?${p.toString()}`;
}

/** Sahifa raqamlari: 1 2 3 4 … 11 (joriy atrofida). */
export function pageNumbers(current: number, total: number): (number | "…")[] {
  if (total <= 7) return Array.from({ length: total }, (_, i) => i + 1);
  const set = new Set([1, total, current - 1, current, current + 1]);
  if (current <= 4) [2, 3, 4, 5].forEach((n) => set.add(n));
  if (current >= total - 3) [total - 4, total - 3, total - 2, total - 1].forEach((n) => set.add(n));
  const nums = [...set].filter((n) => n >= 1 && n <= total).sort((a, b) => a - b);
  const out: (number | "…")[] = [];
  nums.forEach((n, i) => {
    if (i && n - nums[i - 1] > 1) out.push("…");
    out.push(n);
  });
  return out;
}

/** Bosh harf: «paracetamol» → «Paracetamol» (moddalar va dori shakllari API’da kichik harfda). */
export function capitalize(s: string): string {
  return s ? s.charAt(0).toLocaleUpperCase("uz") + s.slice(1) : s;
}

/** Alifbo kataklari (S01, S05, S06). */
export const LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ".split("");
export const DIGITS = "0123456789".split("");

/** Banner havolasi (GET /home: link_type → sayt marshruti). */
export function bannerHref(b: Pick<Banner, "link_type" | "link_value">): string {
  if (b.link_type === "category") return `/katalog/${encodeURIComponent(b.link_value)}`;
  if (b.link_type === "page") return `/sahifa/${encodeURIComponent(b.link_value)}`;
  if (b.link_value === "price_drops") return "/chegirmalar";
  return `/katalog?collection=${encodeURIComponent(b.link_value)}`;
}

/** Marshrut segmenti ↔ nom (brend, ishlab chiqaruvchi, modda, shakl nomlarida bo‘shliq va apostrof bor). */
export const seg = (name: string) => encodeURIComponent(name);
export const unseg = (s: string) => {
  try {
    return decodeURIComponent(s);
  } catch {
    return s;
  }
};

/** Filial tumani — «DarmonGo — Yunusobod (DG-01)» → «Yunusobod». */
export function branchDistrict(name: string): string {
  return name
    .replace(/^DarmonGo\s*[—–-]\s*/, "")
    .replace(/\s*\([^)]*\)\s*$/, "")
    .trim();
}
