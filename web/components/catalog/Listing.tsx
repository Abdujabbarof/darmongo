"use client";

import { useLocale, useTranslations } from "next-intl";
import { createPortal } from "react-dom";
import { useEffect, useId, useRef, useState, useSyncExternalStore, useTransition, type ReactNode } from "react";
import { Link, usePathname, useRouter } from "@/i18n/navigation";
import { apiFetch } from "@/lib/api/client";
import type { Product, ProductList } from "@/lib/api/types";
import {
  apiProductQuery,
  branchDistrict,
  countFilters,
  EMPTY_FILTERS,
  filtersToSearch,
  LIST_GROUPS,
  PAGE_SIZE,
  pageNumbers,
  SORTS,
  type BaseQuery,
  type Filters,
  type ListGroup,
  type Sort,
} from "@/lib/catalog";
import type { ListingData } from "@/lib/catalog-server";
import { cn } from "@/lib/cn";
import { catName, formatPrice } from "@/lib/format";
import { countryLabel, formLabel } from "@/lib/labels";
import { Button, buttonClass } from "@/components/ui/Button";
import { useModalBehavior } from "@/components/ui/Dialog";
import { Icon } from "@/components/ui/Icon";
import { useSite } from "@/components/site/SiteProvider";
import { FilterPanel } from "./FilterPanel";
import { ProductGrid, ProductGridSkeleton } from "./ProductCard";
import { EmptyState, ErrorState } from "./States";

// Listing shabloni — screens_a.py `listing()`: S03, S04, S07, S09, S12, S32 va shakl sahifasi.
// Filtrlar URL’da. Panel «qoralama» bilan ishlaydi: o‘zgarishda natija soni oldindan so‘raladi, «Ko‘rsatish — N ta» qo‘llaydi.
// Faol filtr chiplari (×), tezkor chiplar va saralash — darhol qo‘llanadi.

const VIEW_KEY = "dg_view";

type Props = {
  data: ListingData;
  base: BaseQuery;
  /** URL’da saqlanadigan qo‘shimcha parametrlar (masalan, qidiruvda `q`). */
  keep?: Record<string, string>;
  hide?: (ListGroup | "rx")[];
  /** Tezkor chiplar: berilmasa — simptom teglari (filtr sifatida). */
  chips?: { href: string; label: string }[];
  /** Chiplar ostidagi blok (tablar, modda yoki brend kartasi). */
  top?: ReactNode;
};

// Ko‘rinish (plitka/ro‘yxat) — har bir mijozning qulayligi, brauzer xotirasida.
const viewListeners = new Set<() => void>();
function readView(): "grid" | "list" {
  try {
    return localStorage.getItem(VIEW_KEY) === "list" ? "list" : "grid";
  } catch {
    return "grid";
  }
}
function useView(): ["grid" | "list", (v: "grid" | "list") => void] {
  const view = useSyncExternalStore(
    (l) => {
      viewListeners.add(l);
      return () => viewListeners.delete(l);
    },
    readView,
    () => "grid" as const,
  );
  return [
    view,
    (v) => {
      try {
        localStorage.setItem(VIEW_KEY, v);
      } catch {
        /* xotira yopiq */
      }
      viewListeners.forEach((l) => l());
    },
  ];
}

function SortSelect({ sort, onChange, withRelevance, compact }: { sort: Sort; onChange: (s: Sort) => void; withRelevance: boolean; compact?: boolean }) {
  const t = useTranslations("listing");
  const options: Sort[] = withRelevance ? ["relevance", ...SORTS] : [...SORTS];
  const label = (s: Sort) => t(`sort_${s}`);
  return (
    <label
      className={cn(
        "relative flex items-center gap-2 text-sm",
        compact ? "h-10 min-w-0 flex-1 justify-between rounded-full border border-line2 bg-white px-[18px] font-bold tab:h-11 tab:max-w-[220px]" : "min-h-11",
      )}
    >
      {!compact && <span className="text-ink2">{t("sortLabel")}</span>}
      <span className={cn("truncate", !compact && "font-bold")}>{compact ? t(`sortShort_${sort}`) : label(sort)}</span>
      <svg width="8" height="5" viewBox="0 0 8 5" aria-hidden className="shrink-0 fill-current">
        <path d="M0 0h8L4 5z" />
      </svg>
      <select
        aria-label={t("sortAria")}
        value={sort}
        onChange={(e) => onChange(e.target.value as Sort)}
        /* Mobilda ko‘rinish 40 px, ko‘rinmas select esa 44 px — bosish maydoni (tap-44 bilan bir xil).
           Yorliqning 1 px ramkasi ichki maydonni 38 px qiladi, shuning uchun ±3 px. */
        className={cn("absolute inset-x-0 cursor-pointer opacity-0", compact ? "-inset-y-[3px] tab:inset-y-0" : "inset-y-0")}
        data-testid="sort-select"
      >
        {options.map((s) => (
          <option key={s} value={s}>
            {label(s)}
          </option>
        ))}
      </select>
    </label>
  );
}

function ViewToggle({ view, setView }: { view: "grid" | "list"; setView: (v: "grid" | "list") => void }) {
  const t = useTranslations("listing");
  return (
    <div className="ml-auto hidden shrink-0 items-center tab:flex" role="group" aria-label={t("viewAria")}>
      {(["grid", "list"] as const).map((v) => (
        <button
          key={v}
          type="button"
          aria-pressed={view === v}
          aria-label={t(v === "grid" ? "viewGrid" : "viewList")}
          onClick={() => setView(v)}
          className={cn("flex size-11 items-center justify-center rounded-full hover:bg-neutral", view === v ? "text-primary" : "text-ink3")}
        >
          <Icon name={v} size={18} />
        </button>
      ))}
    </div>
  );
}

/** Faol filtrlar chiplari (× bilan). */
function useActiveChips(f: Filters, facets: ListingData["facets"]) {
  const t = useTranslations("filters");
  const locale = useLocale();
  const { branch } = useSite();
  const out: { key: string; label: string; next: Filters }[] = [];
  if (f.rx) out.push({ key: "rx", label: f.rx === "otc" ? t("otc") : t("rxOnly"), next: { ...f, rx: "" } });
  if (f.in_branch)
    out.push({ key: "in_branch", label: branch ? t("inBranchShort", { place: branchDistrict(branch.name) }) : t("inBranchAny"), next: { ...f, in_branch: false } });
  if (f.delivery) out.push({ key: "delivery", label: t("deliveryAllowed"), next: { ...f, delivery: false } });
  if (f.partial) out.push({ key: "partial", label: t("partialLabel"), next: { ...f, partial: false } });
  for (const g of LIST_GROUPS) {
    for (const v of f[g]) {
      let label = v;
      if (g === "tag") {
        const tag = facets.tags.find((x) => x.slug === v);
        label = tag ? catName(tag, locale) : v;
      } else if (g === "form") label = formLabel(v, locale);
      else if (g === "country") label = countryLabel(v, locale);
      out.push({ key: `${g}:${v}`, label, next: { ...f, [g]: f[g].filter((x) => x !== v) } });
    }
  }
  if (f.price_min !== null || f.price_max !== null) {
    const label =
      f.price_min !== null && f.price_max !== null
        ? `${formatPrice(f.price_min, locale)} – ${formatPrice(f.price_max, locale)}`
        : f.price_min !== null
          ? t("priceFromChip", { price: formatPrice(f.price_min, locale) })
          : t("priceToChip", { price: formatPrice(f.price_max ?? 0, locale) });
    out.push({ key: "price", label, next: { ...f, price_min: null, price_max: null } });
  }
  return out;
}

export function Listing({ data, base, keep = {}, hide = [], chips, top }: Props) {
  const t = useTranslations("listing");
  const tf = useTranslations("filters");
  const locale = useLocale();
  const router = useRouter();
  const pathname = usePathname();
  const [pending, startTransition] = useTransition();
  const [view, setView] = useView();
  const [draft, setDraft] = useState<Filters>(data.filters);
  const [preview, setPreview] = useState<{ key: string; total: number } | null>(null);
  const [sheet, setSheet] = useState(false);
  const [extra, setExtra] = useState<Product[]>([]);
  const [loadingMore, setLoadingMore] = useState(false);
  const [moreError, setMoreError] = useState(false);
  const applied = JSON.stringify(data.filters);
  const draftKey = JSON.stringify(draft);
  const dirty = draftKey !== applied;

  // Qoralama o‘zgarsa — natija sonini oldindan so‘raymiz (300 ms kechikish bilan).
  useEffect(() => {
    if (!dirty) return;
    let alive = true;
    const id = setTimeout(() => {
      apiFetch<ProductList>(apiProductQuery(base, draft, { branchId: data.branchId, limit: 1, facets: false }))
        .then((r) => alive && setPreview({ key: draftKey, total: r.total }))
        .catch(() => undefined);
    }, 300);
    return () => {
      alive = false;
      clearTimeout(id);
    };
  }, [draft, draftKey, dirty, base, data.branchId]);

  const href = (f: Filters, sort: Sort, page = 1) => `${pathname}${filtersToSearch(f, sort, data.defaultSort, { ...keep, ...(page > 1 ? { page: String(page) } : {}) })}`;
  const go = (url: string, scroll = false) => startTransition(() => router.push(url, { scroll }));
  const apply = (f: Filters) => {
    setSheet(false);
    go(href(f, data.sort));
  };
  const set = (p: Partial<Filters>) => setDraft((d) => ({ ...d, ...p }));
  const active = useActiveChips(data.filters, data.facets);
  const nFilters = countFilters(data.filters);
  const showCount = !dirty ? data.total : preview?.key === draftKey ? preview.total : null;

  async function loadMore() {
    setLoadingMore(true);
    setMoreError(false);
    try {
      const offset = (data.page - 1) * PAGE_SIZE + data.items.length + extra.length;
      const r = await apiFetch<ProductList>(apiProductQuery(base, data.filters, { sort: data.sort, branchId: data.branchId, offset, facets: false }));
      setExtra((x) => [...x, ...r.items]);
    } catch {
      setMoreError(true);
    } finally {
      setLoadingMore(false);
    }
  }

  const items = [...data.items, ...extra];
  const shownTo = (data.page - 1) * PAGE_SIZE + items.length;
  const lastPageShown = Math.ceil(shownTo / PAGE_SIZE);
  const remaining = data.total - shownTo;

  // Tezkor chiplar: simptom teglari (filtr) yoki sahifa bergan havolalar.
  const tagChips = chips
    ? null
    : data.facets.tags.filter((x) => x.count > 0 || data.filters.tag.includes(x.slug)).slice(0, 8);

  const panelButtons = (
    <div className="flex flex-col gap-2">
      <Button size="lg" className="w-full" onClick={() => apply(draft)} data-testid="filters-apply">
        {showCount === null ? t("show") : t("showCount", { count: showCount })}
      </Button>
      <button
        type="button"
        onClick={() => {
          setDraft(EMPTY_FILTERS);
          apply(EMPTY_FILTERS);
        }}
        disabled={!nFilters && !dirty}
        className="min-h-11 text-sm font-bold text-primary-d hover:underline disabled:opacity-40"
      >
        {tf("clear")}
      </button>
    </div>
  );

  return (
    <div>
      {chips && chips.length > 0 && (
        <ul className="no-scrollbar -mx-[var(--pad)] mb-5 flex gap-2 overflow-x-auto px-[var(--pad)] tab:mx-0 tab:flex-wrap tab:overflow-visible tab:px-0 desk:mb-6">
          {chips.map((c) => (
            <li key={c.href} className="shrink-0">
              <Link href={c.href} className="flex h-[34px] items-center whitespace-nowrap rounded-full border border-line2 px-[15px] text-[13px] hover:border-ink3">
                {c.label}
              </Link>
            </li>
          ))}
        </ul>
      )}
      {tagChips && tagChips.length > 0 && (
        <ul
          aria-label={tf("symptom")}
          className="no-scrollbar -mx-[var(--pad)] -mt-[5px] mb-[15px] flex gap-2 overflow-x-auto px-[var(--pad)] py-[5px] tab:mx-0 tab:mb-5 tab:mt-0 tab:flex-wrap tab:overflow-visible tab:px-0 tab:py-0 desk:mb-6"
        >
          {tagChips.map((c) => {
            const on = data.filters.tag.includes(c.slug);
            return (
              <li key={c.slug} className="shrink-0">
                <button
                  type="button"
                  aria-pressed={on}
                  onClick={() => apply({ ...data.filters, tag: on ? data.filters.tag.filter((x) => x !== c.slug) : [...data.filters.tag, c.slug] })}
                  className={cn(
                    "tap-44 relative flex h-[34px] items-center whitespace-nowrap rounded-full border px-[15px] text-[13px]",
                    on ? "border-ink bg-ink text-white" : "border-line2 hover:border-ink3",
                  )}
                >
                  {catName(c, locale)}
                </button>
              </li>
            );
          })}
        </ul>
      )}
      {top}

      <div className="desk:flex desk:items-start desk:gap-7">
        <aside aria-label={tf("title")} className="hidden w-[240px] shrink-0 desk:block wide:w-[264px]">
          <FilterPanel draft={draft} set={set} facets={data.facets} priceRange={data.priceRange} hide={hide} />
          <div className={cn("bottom-4 z-10 mt-6 bg-white", dirty && "sticky pt-2 shadow-[0_-12px_16px_-8px_white]")}>{panelButtons}</div>
        </aside>

        <div className="min-w-0 flex-1">
          {/* Desktop: saralash, faol filtr chiplari, ko‘rinish */}
          <div className="mb-5 hidden min-h-12 items-center gap-x-6 gap-y-2 desk:flex">
            <SortSelect sort={data.sort} onChange={(s) => go(href(data.filters, s))} withRelevance={!!base.q} />
            {active.length > 0 && (
              <ul className="flex min-w-0 flex-wrap gap-2">
                {active.map((c) => (
                  <li key={c.key}>
                    <button
                      type="button"
                      onClick={() => apply(c.next)}
                      aria-label={tf("removeChip", { label: c.label })}
                      className="flex h-8 items-center gap-1.5 rounded-full border border-line2 bg-white pl-3 pr-3.5 text-xs hover:border-ink3"
                    >
                      <Icon name="close" size={12} strokeWidth={2} />
                      {c.label}
                    </button>
                  </li>
                ))}
              </ul>
            )}
            <ViewToggle view={view} setView={setView} />
          </div>

          {/* Planshet va mobil: «Filtrlar (N)» + saralash; mobilda tepada qotadi */}
          <div className="sticky top-0 z-20 -mx-[var(--pad)] mb-4 bg-white px-[var(--pad)] py-2 tab:static tab:mx-0 tab:mb-5 tab:px-0 tab:py-0 desk:hidden">
            <div className="flex items-center gap-2.5">
              <button
                type="button"
                onClick={() => {
                  setDraft(data.filters);
                  setSheet(true);
                }}
                aria-haspopup="dialog"
                data-testid="filters-open"
                className="tap-44 relative flex h-10 min-w-0 flex-1 items-center gap-2.5 rounded-full border border-line2 bg-white px-5 text-sm font-bold tab:h-11 tab:max-w-[170px]"
              >
                <Icon name="filter" size={18} className="shrink-0" />
                {tf("title")}
                {nFilters > 0 && (
                  <span className="flex size-5 items-center justify-center rounded-full bg-primary text-[11px] font-bold text-ink">{nFilters}</span>
                )}
              </button>
              <SortSelect sort={data.sort} onChange={(s) => go(href(data.filters, s))} withRelevance={!!base.q} compact />
              <ViewToggle view={view} setView={setView} />
            </div>
          </div>

          <div aria-live="polite" aria-busy={pending} className={cn("transition-opacity", pending && "pointer-events-none opacity-50")}>
            <p className="sr-only">{t("resultsCount", { count: data.total })}</p>
            {data.error ? (
              <ErrorState onRetry={() => startTransition(() => router.refresh())} />
            ) : items.length === 0 ? (
              <EmptyState
                kind="search"
                title={t("emptyTitle")}
                text={nFilters ? t("emptyFiltered") : t("emptyText")}
                action={
                  nFilters ? (
                    <Button kind="outline" onClick={() => apply(EMPTY_FILTERS)}>
                      {tf("clear")}
                    </Button>
                  ) : (
                    <Link href="/katalog" className={buttonClass("primary")}>
                      {t("toCatalog")}
                    </Link>
                  )
                }
              />
            ) : (
              <ProductGrid items={items} view={view} />
            )}
            {loadingMore && <ProductGridSkeleton count={4} />}
          </div>

          {items.length > 0 && (remaining > 0 || data.pages > 1) && (
            <nav aria-label={t("pagination")} className="mt-9 flex flex-col items-center gap-5">
              {remaining > 0 && (
                <Button kind="outline" size="lg" className="w-full max-w-[320px]" onClick={loadMore} disabled={loadingMore} data-testid="load-more">
                  {loadingMore ? t("loading") : t("loadMore", { count: Math.min(PAGE_SIZE, remaining) })}
                </Button>
              )}
              {moreError && <p className="text-sm text-danger">{t("loadMoreError")}</p>}
              {data.pages > 1 && (
                <ol className="hidden items-center gap-1.5 tab:flex">
                  {pageNumbers(data.page, data.pages).map((n, i) =>
                    n === "…" ? (
                      <li key={`e${i}`} className="w-[38px] text-center text-ink2" aria-hidden>
                        …
                      </li>
                    ) : (
                      <li key={n}>
                        <Link
                          href={href(data.filters, data.sort, n)}
                          aria-current={n >= data.page && n <= lastPageShown ? "page" : undefined}
                          aria-label={t("pageAria", { n })}
                          className={cn(
                            "flex size-[38px] items-center justify-center rounded-full text-sm",
                            n >= data.page && n <= lastPageShown ? "bg-ink font-bold text-white" : "hover:bg-neutral",
                          )}
                        >
                          {n}
                        </Link>
                      </li>
                    ),
                  )}
                  {lastPageShown < data.pages && (
                    <li className="ml-1.5">
                      <Link
                        href={href(data.filters, data.sort, lastPageShown + 1)}
                        aria-label={t("nextPage")}
                        className="flex size-[38px] items-center justify-center rounded-full border border-line2 hover:border-ink3"
                      >
                        <Icon name="chev-r" size={16} />
                      </Link>
                    </li>
                  )}
                </ol>
              )}
            </nav>
          )}
        </div>
      </div>

      {sheet && (
        <FilterSheet
          onClose={() => setSheet(false)}
          onClear={() => setDraft(EMPTY_FILTERS)}
          draft={draft}
          set={set}
          data={data}
          hide={hide}
          footer={
            <Button size="lg" className="w-full" onClick={() => apply(draft)} data-testid="filters-apply-mobile">
              {showCount === null ? t("show") : t("showCount", { count: showCount })}
            </Button>
          }
        />
      )}
    </div>
  );
}

/** M6 — mobil va planshet filtrlari: to‘liq ekran, sarlavha «Filtrlar», «Tozalash», faol chiplar, panel. */
function FilterSheet({
  onClose,
  onClear,
  draft,
  set,
  data,
  hide,
  footer,
}: {
  onClose: () => void;
  onClear: () => void;
  draft: Filters;
  set: (p: Partial<Filters>) => void;
  data: ListingData;
  hide: (ListGroup | "rx")[];
  footer: ReactNode;
}) {
  const t = useTranslations("filters");
  const tc = useTranslations("common");
  const panel = useRef<HTMLDivElement>(null);
  const titleId = useId();
  useModalBehavior(true, onClose, panel);
  const chips = useActiveChips(draft, data.facets);
  return createPortal(
    <div
      ref={panel}
      role="dialog"
      aria-modal="true"
      aria-labelledby={titleId}
      tabIndex={-1}
      data-testid="filter-sheet"
      className="fixed inset-0 z-50 flex flex-col bg-white outline-none"
    >
      <div className="flex h-16 shrink-0 items-center border-b border-line px-[var(--pad)]">
        <button type="button" onClick={onClose} aria-label={tc("close")} className="-ml-2.5 flex size-11 items-center justify-center rounded-full hover:bg-neutral">
          <Icon name="close" size={20} />
        </button>
        <h2 id={titleId} className="flex-1 text-center text-lg font-semibold">
          {t("title")}
        </h2>
        <button type="button" onClick={onClear} className="-mr-2 min-h-11 px-2 text-sm font-semibold text-danger">
          {t("clearShort")}
        </button>
      </div>
      <div className="min-h-0 flex-1 overflow-y-auto overscroll-contain px-[var(--pad)] pb-6 pt-5">
        <div className="tab:max-w-[520px]">
          {chips.length > 0 && (
            <ul className="mb-5 flex flex-wrap gap-2">
              {chips.map((c) => (
                <li key={c.key}>
                  <button
                    type="button"
                    onClick={() => set(c.next)}
                    aria-label={t("removeChip", { label: c.label })}
                    className="flex h-9 items-center gap-1.5 rounded-full bg-ink pl-3 pr-3.5 text-xs text-white"
                  >
                    <Icon name="close" size={12} strokeWidth={2} />
                    {c.label}
                  </button>
                </li>
              ))}
            </ul>
          )}
          <FilterPanel draft={draft} set={set} facets={data.facets} priceRange={data.priceRange} hide={hide} />
        </div>
      </div>
      <div className="shrink-0 border-t border-line bg-white px-[var(--pad)] pb-[calc(12px+env(safe-area-inset-bottom))] pt-3">
        <div className="tab:max-w-[520px]">{footer}</div>
      </div>
    </div>,
    document.body,
  );
}
