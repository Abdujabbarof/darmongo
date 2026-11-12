"use client";

import { useQuery } from "@tanstack/react-query";
import { useLocale, useTranslations } from "next-intl";
import { useSearchParams } from "next/navigation";
import { useEffect, useId, useRef, useState } from "react";
import { Link, useRouter } from "@/i18n/navigation";
import { apiFetch } from "@/lib/api/client";
import type { SearchSuggest } from "@/lib/api/types";
import { cn } from "@/lib/cn";
import { catName, formatPrice, productName } from "@/lib/format";
import { Icon } from "@/components/ui/Icon";

/** Qidiruv maydoni va tavsiyalar (250 ms kechikish, kamida 2 belgi). */
export function SearchBox({ variant }: { variant: "desktop" | "tablet" | "mobile" }) {
  const t = useTranslations("header");
  const ts = useTranslations("search");
  const locale = useLocale();
  const router = useRouter();
  const params = useSearchParams();
  const [q, setQ] = useState(() => params.get("q") ?? "");
  const [debounced, setDebounced] = useState(q);
  const [open, setOpen] = useState(false);
  const [active, setActive] = useState(-1);
  const box = useRef<HTMLDivElement>(null);
  const listId = useId();

  useEffect(() => {
    const id = setTimeout(() => setDebounced(q.trim()), 250);
    return () => clearTimeout(id);
  }, [q]);

  useEffect(() => {
    const onDown = (e: MouseEvent) => {
      if (box.current && !box.current.contains(e.target as Node)) setOpen(false);
    };
    document.addEventListener("mousedown", onDown);
    return () => document.removeEventListener("mousedown", onDown);
  }, []);

  const enabled = debounced.length >= 2;
  const { data, isFetching, isError } = useQuery({
    queryKey: ["suggest", debounced],
    queryFn: () => apiFetch<SearchSuggest>(`/search/suggest?q=${encodeURIComponent(debounced)}`),
    enabled,
    staleTime: 30_000,
  });

  const products = (data?.products ?? []).slice(0, 6);
  const cats = (data?.categories ?? []).slice(0, 3);
  const links: { href: string; key: string }[] = [
    ...products.map((p) => ({ href: `/mahsulot/${p.id}`, key: `p${p.id}` })),
    ...cats.map((c) => ({ href: `/katalog/${c.slug}`, key: `c${c.slug}` })),
  ];

  const submit = (e?: React.FormEvent) => {
    e?.preventDefault();
    const v = q.trim();
    if (!v) return;
    setOpen(false);
    if (active >= 0 && links[active]) router.push(links[active].href);
    else router.push(`/qidiruv?q=${encodeURIComponent(v)}`);
  };

  const onKey = (e: React.KeyboardEvent) => {
    if (e.key === "ArrowDown") {
      e.preventDefault();
      setOpen(true);
      setActive((i) => Math.min(i + 1, links.length - 1));
    } else if (e.key === "ArrowUp") {
      e.preventDefault();
      setActive((i) => Math.max(i - 1, -1));
    } else if (e.key === "Escape") {
      setOpen(false);
    }
  };

  const ph = variant === "desktop" ? t("searchPlaceholder") : variant === "tablet" ? t("searchPlaceholderTablet") : t("searchPlaceholderMobile");
  const showPanel = open && q.trim().length > 0;

  return (
    <div ref={box} className="relative w-full">
      <form role="search" onSubmit={submit} className={cn(
          "flex items-center rounded-full bg-neutral has-[input:focus]:shadow-[inset_0_0_0_1.5px_var(--color-primary-d)]",
          variant === "mobile" ? "h-11" : "h-[46px]",
        )}>
        {variant === "mobile" && <Icon name="search" size={18} className="ml-4 shrink-0 text-ink2" />}
        <input
          type="search"
          value={q}
          onChange={(e) => {
            setQ(e.target.value);
            setOpen(true);
            setActive(-1);
          }}
          onFocus={() => setOpen(true)}
          onKeyDown={onKey}
          placeholder={ph}
          aria-label={t("search")}
          role="combobox"
          aria-expanded={showPanel}
          aria-controls={listId}
          aria-autocomplete="list"
          aria-activedescendant={active >= 0 ? `${listId}-${active}` : undefined}
          className={cn(
            "h-full min-w-0 flex-1 bg-transparent text-[15px] text-ink outline-none placeholder:text-[14px] placeholder:text-ink3",
            "[&::-webkit-search-cancel-button]:hidden",
            variant === "mobile" ? "pl-2.5 pr-2" : "pl-[22px] pr-2",
          )}
        />
        {q && (
          <button
            type="button"
            onClick={() => {
              setQ("");
              setActive(-1);
            }}
            aria-label={t("clear")}
            className="flex size-11 shrink-0 items-center justify-center rounded-full text-ink3 hover:text-ink"
          >
            <Icon name="close" size={14} strokeWidth={2} />
          </button>
        )}
        {variant !== "mobile" && (
          <button
            type="submit"
            aria-label={t("search")}
            className="mr-1 flex size-[38px] shrink-0 items-center justify-center rounded-full bg-primary text-ink hover:bg-[#3fc3d4]"
          >
            <Icon name="search" size={18} strokeWidth={2} />
          </button>
        )}
      </form>

      {showPanel && (
        <div
          id={listId}
          role="listbox"
          className="absolute inset-x-0 top-[calc(100%+8px)] z-40 max-h-[70dvh] overflow-auto rounded-[20px] border border-line bg-white py-2 shadow-[0_16px_40px_rgba(15,42,51,0.12)]"
        >
          {!enabled && <p className="px-5 py-3 text-[13px] text-ink3">{ts("minChars")}</p>}
          {enabled && isFetching && !data && (
            <div className="space-y-2 px-5 py-3" aria-hidden>
              <div className="skeleton h-4 w-3/4 rounded" />
              <div className="skeleton h-4 w-1/2 rounded" />
            </div>
          )}
          {enabled && isError && <p className="px-5 py-3 text-[13px] text-danger">{ts("nothing")}</p>}
          {enabled && data && products.length === 0 && cats.length === 0 && (
            <p className="px-5 py-3 text-[13px] text-ink2">{ts("nothing")}</p>
          )}
          {products.length > 0 && <p className="px-5 pb-1 pt-2 text-xs font-medium tracking-[0.02em] text-ink3">{ts("products")}</p>}
          {products.map((p, i) => (
            <Link
              key={p.id}
              id={`${listId}-${i}`}
              role="option"
              aria-selected={active === i}
              href={`/mahsulot/${p.id}`}
              onClick={() => setOpen(false)}
              className={cn("flex min-h-11 items-center justify-between gap-4 px-5 py-2 text-sm hover:bg-neutral", active === i && "bg-neutral")}
            >
              <span className="min-w-0 truncate">{productName(p, locale)}</span>
              <span className="shrink-0 font-semibold">{formatPrice(p.pack_price, locale)}</span>
            </Link>
          ))}
          {cats.length > 0 && <p className="px-5 pb-1 pt-3 text-xs font-medium tracking-[0.02em] text-ink3">{ts("categories")}</p>}
          {cats.map((c, j) => {
            const i = products.length + j;
            return (
              <Link
                key={c.slug}
                id={`${listId}-${i}`}
                role="option"
                aria-selected={active === i}
                href={`/katalog/${c.slug}`}
                onClick={() => setOpen(false)}
                className={cn("flex min-h-11 items-center px-5 py-2 text-sm hover:bg-neutral", active === i && "bg-neutral")}
              >
                {catName(c, locale)}
              </Link>
            );
          })}
          {enabled && data && data.counts.products > 0 && (
            <button
              type="button"
              onClick={() => submit()}
              className="mt-1 flex min-h-11 w-full items-center gap-1 border-t border-line px-5 pt-1 text-sm font-semibold text-primary-d hover:bg-neutral"
            >
              {ts("showAll")} · {data.counts.products}
              <Icon name="chev-r" size={14} />
            </button>
          )}
        </div>
      )}
    </div>
  );
}
