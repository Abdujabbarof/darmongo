import "server-only";
import { cookies } from "next/headers";
import { api, ApiError, apiOr } from "./api/server";
import type { Category, DirectoryItem, DirectoryList, Facets, ProductList } from "./api/types";
import { getCurrentBranch } from "./branch-server";
import { apiProductQuery, countFilters, EMPTY_FILTERS, LIST_GROUPS, PAGE_SIZE, parseFilters, parsePage, parseSort, type BaseQuery, type Filters, type Sort } from "./catalog";
import { COOKIE_CUSTOMER } from "./constants";

/** Mahsulotlar so‘rovi: kirgan mijozga `is_favorite` bilan; token eskirgan bo‘lsa — ochiq so‘rov. */
export async function getProducts(path: string): Promise<ProductList> {
  const jar = await cookies();
  if (jar.has(COOKIE_CUSTOMER)) {
    try {
      return await api<ProductList>(path, { auth: "customer" });
    } catch (e) {
      if (!(e instanceof ApiError && e.status === 401)) throw e;
    }
  }
  return api<ProductList>(path);
}

export type ListingData = {
  items: ProductList["items"];
  total: number;
  page: number;
  pages: number;
  filters: Filters;
  sort: Sort;
  defaultSort: Sort;
  facets: Facets;
  /** Kontekst bo‘yicha narx oralig‘i (filtrlarsiz) — slayder chegaralari. */
  priceRange: { min: number; max: number };
  branchId: number | null;
  error: boolean;
};

const EMPTY_FACETS: Facets = {
  brands: [],
  countries: [],
  forms: [],
  tags: [],
  rx: { otc: 0, rx: 0 },
  partial_sale: 0,
  delivery_allowed: 0,
  price: { min: 0, max: 0 },
};

/**
 * Listing ma’lumoti (S03, S04, S07, S09, S12, S32, shakl sahifasi).
 * Backend facet’lari barcha filtrlar bilan hisoblanadi, shuning uchun tanlangan guruh variantlari yo‘qolmasligi uchun
 * har bir faol ko‘p tanlovli guruh (va retsept) shu guruhsiz alohida so‘raladi (disjunktiv facet, faqat limit=1).
 */
export async function getListing(
  base: BaseQuery,
  searchParams: Record<string, string | string[] | undefined>,
  opts: { defaultSort?: Sort } = {},
): Promise<ListingData> {
  const branch = await getCurrentBranch();
  const branchId = branch?.id ?? null;
  const filters = parseFilters(searchParams);
  const defaultSort: Sort = opts.defaultSort ?? (base.q ? "relevance" : "popular");
  const sort = parseSort(searchParams, !!base.q, defaultSort);
  const page = parsePage(searchParams);
  const active = countFilters(filters) > 0;

  const omitGroups = [...LIST_GROUPS.filter((g) => filters[g].length && !(g !== "tag" && base[g as keyof BaseQuery])), ...(filters.rx ? (["rx"] as const) : [])];

  try {
    const [main, baseRes, ...omitted] = await Promise.all([
      getProducts(apiProductQuery(base, filters, { sort, branchId, limit: PAGE_SIZE, offset: (page - 1) * PAGE_SIZE })),
      active ? api<ProductList>(apiProductQuery(base, EMPTY_FILTERS, { branchId, limit: 1 })) : null,
      ...omitGroups.map((g) => api<ProductList>(apiProductQuery(base, filters, { branchId, limit: 1, omit: g }))),
    ]);
    const cur = main.facets ?? EMPTY_FACETS;
    const all = (baseRes ?? main).facets ?? EMPTY_FACETS;
    const byOmit = new Map(omitGroups.map((g, i) => [g, omitted[i].facets ?? EMPTY_FACETS]));

    const merge = <T extends { count: number }>(opts: T[], counts: T[], key: (x: T) => string): T[] => {
      const m = new Map(counts.map((c) => [key(c), c.count]));
      return opts.map((o) => ({ ...o, count: m.get(key(o)) ?? 0 }));
    };
    const facets: Facets = {
      ...cur,
      tags: merge(all.tags, (byOmit.get("tag") ?? cur).tags, (x) => x.slug),
      forms: merge(all.forms, (byOmit.get("form") ?? cur).forms, (x) => x.value),
      brands: merge(all.brands, (byOmit.get("brand") ?? cur).brands, (x) => x.value),
      countries: merge(all.countries, (byOmit.get("country") ?? cur).countries, (x) => x.value),
      rx: (byOmit.get("rx") ?? cur).rx,
    };
    return {
      items: main.items,
      total: main.total,
      page,
      pages: Math.max(1, Math.ceil(main.total / PAGE_SIZE)),
      filters,
      sort,
      defaultSort,
      facets,
      priceRange: all.price,
      branchId,
      error: false,
    };
  } catch (e) {
    if (e instanceof ApiError && e.status === 404) throw e;
    console.error("[listing]", e instanceof Error ? e.message : e);
    return { items: [], total: 0, page, pages: 1, filters, sort, defaultSort, facets: EMPTY_FACETS, priceRange: { min: 0, max: 0 }, branchId, error: true };
  }
}


export async function getCategories(): Promise<Category[]> {
  const r = await apiOr<{ items: Category[] }>("/categories", { items: [] }, { revalidate: 300 });
  return r.items;
}

/** Toifa va uning otasi (2-daraja). */
export function findCategory(items: Category[], slug: string): { cat: Category; parent: Category | null } | null {
  for (const c of items) {
    if (c.slug === slug) return { cat: c, parent: null };
    const ch = c.children.find((x) => x.slug === slug);
    if (ch) return { cat: ch, parent: c };
  }
  return null;
}

/** Filtrlangan yoki sahifalangan listing qidiruv tizimida indekslanmaydi (kanonik — filtrsiz sahifa). */
export function listingRobots(sp: Record<string, string | string[] | undefined>, allow: string[] = []): { index: boolean; follow: boolean } | undefined {
  const keys = Object.keys(sp).filter((k) => !allow.includes(k));
  return keys.length ? { index: false, follow: true } : undefined;
}

export type DirectoryKind = "brands" | "manufacturers" | "forms" | "substances";

/** Ma’lumotnoma ro‘yxati (ochiq, 5 daqiqa kesh). Xatoda — null (sahifa xato holatini ko‘rsatadi). */
export async function getDirectory(kind: DirectoryKind, params: Record<string, string | undefined> = {}): Promise<DirectoryList | null> {
  const p = new URLSearchParams();
  for (const [k, v] of Object.entries(params)) if (v) p.set(k, v);
  const qs = p.toString();
  return apiOr<DirectoryList | null>(`/${kind}${qs ? `?${qs}` : ""}`, null, { revalidate: 300 });
}

/** Ma’lumotnoma yozuvi: topilmasa — null (sahifa 404). */
export async function getDirectoryItem(kind: Exclude<DirectoryKind, "forms">, name: string): Promise<DirectoryItem | null> {
  try {
    return await api<DirectoryItem>(`/${kind}/${encodeURIComponent(name)}`, { revalidate: 300 });
  } catch (e) {
    if (e instanceof ApiError && (e.status === 404 || e.status === 400)) return null;
    throw e;
  }
}

/** Harflar (bosh harf) — alifboda bo‘sh harflarni o‘chirish uchun. */
export function lettersOf(names: string[]): Set<string> {
  return new Set(names.map((n) => n.charAt(0).toLocaleUpperCase("en")));
}

/** Toifa nomlari (API ma’lumotnomasi o‘zbekcha nom beradi) → toifa obyektlari. */
export function categoriesByName(all: Category[], names: string[]): Category[] {
  const flat = all.flatMap((c) => [c, ...c.children]);
  return names.map((n) => flat.find((c) => c.name_uz === n)).filter((c): c is Category => !!c);
}
