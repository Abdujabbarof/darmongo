"use client";

import { useLocale, useTranslations } from "next-intl";
import { useMemo, useState } from "react";
import { useRouter } from "@/i18n/navigation";
import type { BranchStock } from "@/lib/api/types";
import { cn } from "@/lib/cn";
import { formatKm, shortBranchName } from "@/lib/format";
import { Map } from "@/components/site/Map";
import { useSite } from "@/components/site/SiteProvider";
import { Button } from "@/components/ui/Button";
import { Segment } from "@/components/ui/Controls";
import { Icon } from "@/components/ui/Icon";

const PAGE = 6;

/** Filial qatori (screens_b.py `branch_row`). Qoldiq — qadoqda (bo‘lib sotilsa — qadoq va blister). */
export function stockText(t: (k: string, v?: Record<string, string | number>) => string, units: number, upp: number, unit: string, split: boolean) {
  const packs = Math.floor(units / Math.max(1, upp));
  return split ? t("stockSplit", { packs, units, unit }) : t("stockPacks", { packs });
}

/**
 * S14 — filiallarda mavjudlik: GET /products/{id}/availability?lat&lng (masofa bo‘yicha saralangan).
 * Qidiruv (nom, tuman, manzil), «24/7» chipi, ro‘yxat + xarita (mobilda Ro‘yxat/Xarita tablari), «Yana N ta filial».
 */
export function BranchStockList({ items, productId, upp, unit, split }: { items: BranchStock[]; productId: number; upp: number; unit: string; split: boolean }) {
  const t = useTranslations("branchStock");
  const tp = useTranslations("pdp");
  const locale = useLocale();
  const router = useRouter();
  const { setBranch, branch } = useSite();
  const [q, setQ] = useState("");
  const [only247, setOnly247] = useState(false);
  const [view, setView] = useState<"list" | "map">("list");
  const [limit, setLimit] = useState(PAGE);
  const [focus, setFocus] = useState<number | null>(null);

  const filtered = useMemo(() => {
    const s = q.trim().toLocaleLowerCase();
    return items.filter(
      (b) =>
        b.available_units > 0 &&
        (!only247 || b.is_24_7) &&
        (!s || `${b.name} ${b.district} ${b.address}`.toLocaleLowerCase().includes(s)),
    );
  }, [items, q, only247]);
  const shown = filtered.slice(0, limit);
  const nearestId = filtered[0]?.distance_km !== undefined ? filtered[0]?.id : undefined;

  const pick = (b: BranchStock) => {
    setBranch({ id: b.id, name: b.name, is247: b.is_24_7, mode: "pickup" });
    router.push(`/mahsulot/${productId}`);
  };

  const pins = filtered.map((b) => ({ id: b.id, lat: b.lat, lng: b.lng, label: shortBranchName(b.name), active: b.id === (focus ?? branch?.id) }));
  const focusB = filtered.find((b) => b.id === focus);

  const chip = (on: boolean) =>
    cn("flex h-11 items-center rounded-full border px-4 text-[13px] tab:h-9", on ? "border-ink bg-ink font-bold text-white" : "border-line2 hover:border-ink3");

  return (
    <div>
      <Segment
        value={view}
        onChange={setView}
        label={t("viewAria")}
        className="mb-3.5 tab:hidden"
        items={[
          { value: "list", label: t("list") },
          { value: "map", label: t("map") },
        ]}
      />
      <div className="flex flex-col gap-3 tab:flex-row tab:items-center tab:gap-4">
        <label className="flex h-[46px] items-center gap-2.5 rounded-xl border border-line2 px-3.5 focus-within:border-primary-d tab:w-[260px] desk:w-[320px]">
          <Icon name="search" size={18} className="shrink-0 text-ink2" />
          <input
            type="search"
            value={q}
            onChange={(e) => {
              setQ(e.target.value);
              setLimit(PAGE);
            }}
            placeholder={t("search")}
            aria-label={t("search")}
            className="h-full min-w-0 flex-1 bg-transparent text-sm outline-none placeholder:text-ink3"
          />
        </label>
        <div className="flex gap-2">
          <button type="button" aria-pressed={only247} onClick={() => setOnly247((v) => !v)} className={chip(only247)}>
            24/7
          </button>
        </div>
        <p className="hidden text-sm font-bold tab:ml-auto tab:block">{t("nearestFirst")}</p>
      </div>

      {filtered.length === 0 ? (
        <p className="mt-8 rounded-2xl bg-neutral p-6 text-center text-sm text-ink2" data-testid="branch-stock-empty">
          {t("empty")}
        </p>
      ) : (
        <div className="mt-5 grid grid-cols-1 gap-6 desk:grid-cols-[minmax(0,47fr)_minmax(0,53fr)]">
          <ul className={cn("flex flex-col gap-3 desk:order-1", view === "map" && "max-tab:hidden")} data-testid="branch-stock-list">
            {shown.map((b) => (
              <li key={b.id} className="rounded-[18px] border border-line bg-white p-4 tab:p-5" onMouseEnter={() => setFocus(b.id)}>
                <div className="flex items-start justify-between gap-3">
                  <p className="flex min-w-0 flex-wrap items-center gap-2 text-base font-bold">
                    {shortBranchName(b.name)}
                    {b.id === nearestId && <span className="rounded-md bg-soft px-2 py-0.5 text-[11px] font-bold text-primary-d">{t("nearest")}</span>}
                  </p>
                  {b.distance_km !== undefined && <span className="shrink-0 text-sm font-bold">{formatKm(b.distance_km, locale)}</span>}
                </div>
                <p className="mt-1 truncate text-[13px] text-ink2">{b.address}</p>
                <div className="mt-3 flex flex-col gap-3 tab:flex-row tab:items-center tab:justify-between">
                  <p className="flex flex-wrap items-center gap-x-4 gap-y-1 text-[13px]">
                    <span className="flex items-center gap-1.5 text-primary-d">
                      <Icon name="clock" size={14} />
                      {b.is_24_7 ? t("open247") : t("open")}
                    </span>
                    <span>{t("stock", { value: stockText(tp, b.available_units, upp, unit, split) })}</span>
                  </p>
                  <Button kind="outline" size="sm" className="shrink-0" onClick={() => pick(b)}>
                    {t("pickHere")}
                  </Button>
                </div>
              </li>
            ))}
            {filtered.length > limit && (
              <li className="flex justify-center pt-2">
                <Button kind="outline" className="w-full max-w-[320px]" onClick={() => setLimit((l) => l + 12)}>
                  {t("more", { count: filtered.length - limit })}
                </Button>
              </li>
            )}
          </ul>
          <div
            className={cn(
              "relative h-[360px] overflow-hidden rounded-[22px] bg-map tab:h-[320px] desk:sticky desk:top-24 desk:order-2 desk:h-[560px]",
              view === "list" && "max-tab:hidden",
              "tab:-order-1 desk:order-2",
            )}
          >
            <Map pins={pins} label={t("mapLabel")} focus={focusB ? [focusB.lat, focusB.lng] : undefined} />
          </div>
        </div>
      )}
    </div>
  );
}
