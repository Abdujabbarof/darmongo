"use client";

import Link from "next/link";
import { useLocale, useTranslations } from "next-intl";
import { useState } from "react";
import type { AdminProductList } from "@/lib/api/admin-types";
import type { Category } from "@/lib/api/types";
import { cn } from "@/lib/cn";
import { catName, groupThousands, productName } from "@/lib/format";
import { buttonClass } from "@/components/ui/Button";
import { Icon } from "@/components/ui/Icon";
import { useAdminQuery, useDebounced } from "./hooks";
import { PageHead } from "./PageHead";
import { Badge, Card, FilterChip, SearchInput, Table, TableState, Td, Th } from "./ui";

/** Toifalar daraxti (GET /categories) — tekis ro‘yxat: ota toifa va uning bolalari. */
export function useCategories() {
  const q = useAdminQuery<{ items: Category[] }>(["categories"], "/categories", { staleTime: 10 * 60_000 });
  const flat: (Category & { depth: number })[] = [];
  const walk = (list: Category[], depth: number) => {
    for (const c of list) {
      flat.push({ ...c, depth });
      if (c.children?.length) walk(c.children, depth + 1);
    }
  };
  walk(q.data?.items ?? [], 0);
  return flat;
}

/** Sahifalash: «1–20 / 132», Oldingi / Keyingi. `total` noma’lum bo‘lsa — sahifa to‘lganiga qarab. */
export function Pager({ offset, count, limit, total, onChange }: { offset: number; count: number; limit: number; total?: number; onChange: (o: number) => void }) {
  const t = useTranslations("admin");
  const hasNext = total !== undefined ? offset + count < total : count === limit;
  if (count === 0 && offset === 0) return null;
  return (
    <div className="flex flex-wrap items-center justify-between gap-2 px-2.5 pt-4">
      <p className="text-[13px] text-ink2" data-testid="pager-range">
        {offset + 1}–{offset + count}
        {total !== undefined ? ` / ${total}` : ""}
      </p>
      <div className="flex gap-1">
        {offset > 0 && (
          <button type="button" onClick={() => onChange(Math.max(0, offset - limit))} className="min-h-11 rounded-full px-3 text-[13px] font-semibold text-primary-d hover:bg-soft">
            {t("prevPage")}
          </button>
        )}
        {hasNext && (
          <button type="button" onClick={() => onChange(offset + limit)} className="min-h-11 rounded-full px-3 text-[13px] font-semibold text-primary-d hover:bg-soft" data-testid="pager-next">
            {t("nextPage")}
          </button>
        )}
      </div>
    </div>
  );
}

const LIMIT = 20;

/** A03 — mahsulotlar: qidiruv (nom, xalqaro nom, SKU), toifa, Rx, bo‘lib sotish, nofaollar (GET /admin/products). */
export function ProductsList() {
  const t = useTranslations("admin");
  const locale = useLocale();
  const [q, setQ] = useState("");
  const [category, setCategory] = useState("");
  const [rx, setRx] = useState(false);
  const [partial, setPartial] = useState(false);
  const [inactive, setInactive] = useState(false);
  const [offset, setOffset] = useState(0);
  const cats = useCategories();
  const catById = new Map(cats.map((c) => [c.id, c]));
  const dq = useDebounced(q.trim());

  const params = new URLSearchParams({ limit: String(LIMIT), offset: String(offset) });
  if (dq) params.set("q", dq);
  if (category) params.set("category", category);
  if (rx) params.set("rx", "rx");
  if (partial) params.set("partial", "true");
  if (inactive) params.set("active", "false");
  const list = useAdminQuery<AdminProductList>(["products", params.toString()], `/admin/products?${params}`, { placeholderData: (p) => p });
  const d = list.data;
  const filtered = !!(dq || category || rx || partial || inactive);
  const reset = <T,>(fn: (v: T) => void) => (v: T) => {
    fn(v);
    setOffset(0);
  };

  return (
    <>
      <PageHead
        title={t("nav_products")}
        sub={d ? (filtered ? t("foundN", { count: d.total }) : t("productsSub", { total: d.total, inactive: d.inactive_total })) : " "}
        actions={
          <Link href="/admin/mahsulotlar/yangi" className={buttonClass("primary", "sm", "tab:min-h-9")} data-testid="product-add">
            <Icon name="plus" size={16} />
            {t("productAdd")}
          </Link>
        }
      />
      <Card className="pt-[18px]">
        <div className="flex flex-col gap-3 px-1.5 pb-4 desk:flex-row desk:items-center">
          <SearchInput value={q} onChange={reset(setQ)} placeholder={t("productSearch")} className="desk:w-[min(40%,380px)]" testId="product-search" />
          <div className="flex flex-wrap items-center gap-2">
            <label className={cn("relative flex h-11 items-center rounded-full border tab:h-[34px]", category ? "border-ink bg-ink text-white" : "border-line2 bg-white")}>
              <span className="sr-only">{t("category")}</span>
              <select
                value={category}
                onChange={(e) => reset(setCategory)(e.target.value)}
                className={cn("h-full max-w-[220px] cursor-pointer appearance-none truncate rounded-full bg-transparent pl-[15px] pr-8 text-[13px] outline-none", category && "font-semibold")}
                data-testid="product-category"
              >
                <option value="">{t("category")}</option>
                {cats.map((c) => (
                  <option key={c.id} value={c.slug}>
                    {" ".repeat(c.depth)}
                    {catName(c, locale)}
                  </option>
                ))}
              </select>
              <Icon name="chev-d" size={14} className="pointer-events-none absolute right-3" />
            </label>
            <FilterChip on={rx} onClick={() => reset(setRx)(!rx)} testId="filter-rx">
              {t("rxOnly")}
            </FilterChip>
            <FilterChip on={partial} onClick={() => reset(setPartial)(!partial)} testId="filter-partial">
              {t("partialOnly")}
            </FilterChip>
            <FilterChip on={inactive} onClick={() => reset(setInactive)(!inactive)} testId="filter-inactive">
              {t("inactiveOnly")}
            </FilterChip>
          </div>
        </div>
        {!d ? (
          <TableState kind={list.isError ? "error" : "loading"} text={list.isError ? t("loadError") : t("loading")} onRetry={list.isError ? () => list.refetch() : undefined} retryLabel={t("retry")} />
        ) : d.items.length === 0 ? (
          <TableState kind="empty" text={t("productsEmpty")} />
        ) : (
          <>
            <Table testId="products-table" className={cn(list.isFetching && "opacity-70")}>
              <thead>
                <tr>
                  <Th className="max-desk:hidden">SKU</Th>
                  <Th>{t("colName")}</Th>
                  <Th className="max-desk:hidden">{t("category")}</Th>
                  <Th className="max-desk:hidden">Rx</Th>
                  <Th className="max-desk:hidden">{t("colPartial")}</Th>
                  <Th align="right">{t("colPrice")}</Th>
                  <Th>{t("colStatus")}</Th>
                </tr>
              </thead>
              <tbody>
                {d.items.map((p) => {
                  const c = catById.get(p.category_id);
                  return (
                    <tr key={p.id} className="hover:bg-neutral/60" data-testid="product-row">
                      <Td className="whitespace-nowrap text-[13px] text-ink3 max-desk:hidden">{p.sku}</Td>
                      <Td className="min-w-[180px]">
                        <Link href={`/admin/mahsulotlar/${p.id}`} className="font-semibold hover:text-primary-d hover:underline">
                          {productName(p, locale)}
                        </Link>
                      </Td>
                      <Td className="max-desk:hidden">{c ? catName(c, locale) : p.category_slug}</Td>
                      <Td className="max-desk:hidden">{p.is_rx ? "Rx" : "—"}</Td>
                      <Td className="max-desk:hidden">{p.partial_sale_allowed ? t("yes") : t("no")}</Td>
                      <Td align="right" className="whitespace-nowrap font-semibold">
                        {groupThousands(p.pack_price)}
                      </Td>
                      <Td>
                        <Badge kind={p.active ? "soft" : "info"}>{p.active ? t("active") : t("inactive")}</Badge>
                      </Td>
                    </tr>
                  );
                })}
              </tbody>
            </Table>
            <Pager offset={offset} count={d.count} limit={LIMIT} total={d.total} onChange={setOffset} />
          </>
        )}
      </Card>
    </>
  );
}
