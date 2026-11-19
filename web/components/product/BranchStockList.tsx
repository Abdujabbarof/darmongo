"use client";

import { useLocale, useTranslations } from "next-intl";
import { useMemo, useState, type ReactNode } from "react";
import { useRouter } from "@/i18n/navigation";
import type { BranchStock } from "@/lib/api/types";
import { cn } from "@/lib/cn";
import { formatKm, shortBranchName } from "@/lib/format";
import { Map } from "@/components/site/Map";
import { MapCardClose, MapHint, mapCardClass } from "@/components/site/MapCard";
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

/** S14 qatori: nom, «Eng yaqin», masofa, manzil, ish vaqti, qoldiq, «Shu filialdan olish». Xarita kartasi ham shu (`as="div"`, `close`). */
function StockRow({
  b,
  nearest,
  stock,
  onPick,
  onHover,
  as: Tag = "li",
  className,
  testId,
  close,
}: {
  b: BranchStock;
  nearest: boolean;
  stock: string;
  onPick: () => void;
  onHover?: () => void;
  as?: "li" | "div";
  className?: string;
  testId?: string;
  close?: ReactNode;
}) {
  const t = useTranslations("branchStock");
  const locale = useLocale();
  return (
    <Tag className={cn("rounded-[18px] border border-line bg-white p-4 tab:p-5", className)} onMouseEnter={onHover} data-testid={testId}>
      <div className="flex items-start justify-between gap-3">
        <p className="flex min-w-0 flex-wrap items-center gap-2 text-base font-bold">
          {shortBranchName(b.name)}
          {nearest && <span className="rounded-md bg-soft px-2 py-0.5 text-[11px] font-bold text-primary-d">{t("nearest")}</span>}
        </p>
        {b.distance_km !== undefined && <span className="ml-auto shrink-0 text-sm font-bold">{formatKm(b.distance_km, locale)}</span>}
        {close}
      </div>
      <p className="mt-1 truncate text-[13px] text-ink2">{b.address}</p>
      <div className="mt-3 flex flex-col gap-3 tab:flex-row tab:items-center tab:justify-between">
        <p className="flex flex-wrap items-center gap-x-4 gap-y-1 text-[13px]">
          <span className="flex items-center gap-1.5 text-primary-d">
            <Icon name="clock" size={14} />
            {b.is_24_7 ? t("open247") : t("open")}
          </span>
          <span>{t("stock", { value: stock })}</span>
        </p>
        <Button kind="outline" size="sm" className="shrink-0" onClick={onPick}>
          {t("pickHere")}
        </Button>
      </div>
    </Tag>
  );
}

/**
 * S14 — filiallarda mavjudlik: GET /products/{id}/availability?lat&lng (masofa bo‘yicha saralangan).
 * Qidiruv (nom, tuman, manzil), «24/7» chipi, ro‘yxat + xarita (mobilda Ro‘yxat/Xarita tablari), «Yana N ta filial».
 * Belgi bosilsa — filial kartasi (`components/site/MapCard.tsx`).
 */
export function BranchStockList({ items, productId, upp, unit, split }: { items: BranchStock[]; productId: number; upp: number; unit: string; split: boolean }) {
  const t = useTranslations("branchStock");
  const tp = useTranslations("pdp");
  const router = useRouter();
  const { setBranch, branch } = useSite();
  const [q, setQ] = useState("");
  const [only247, setOnly247] = useState(false);
  const [view, setView] = useState<"list" | "map">("list");
  const [limit, setLimit] = useState(PAGE);
  const [focus, setFocus] = useState<number | null>(null);
  const [card, setCard] = useState(false); // belgi bosilgan — karta ochiq (desktop, planshet)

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

  // Faol belgi — kursor ostidagi qator yoki bosilgan belgi filiali, aks holda tanlangan filial. Karta — shu filial haqida.
  const activeId = focus ?? branch?.id;
  const pins = filtered.map((b) => ({ id: b.id, lat: b.lat, lng: b.lng, label: shortBranchName(b.name), active: b.id === activeId }));
  const focusB = filtered.find((b) => b.id === focus);
  const activeB = filtered.find((b) => b.id === activeId);
  const row = (b: BranchStock) => ({ b, nearest: b.id === nearestId, stock: stockText(tp, b.available_units, upp, unit, split), onPick: () => pick(b) });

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
        <label className="flex h-11 items-center gap-2.5 rounded-xl border border-line2 px-3.5 focus-within:border-primary-d tab:h-[46px] tab:w-[260px] desk:w-[320px]">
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
              <StockRow key={b.id} {...row(b)} onHover={() => setFocus(b.id)} />
            ))}
            {filtered.length > limit && (
              <li className="flex justify-center pt-2">
                <Button kind="outline" className="w-full max-w-[320px]" onClick={() => setLimit((l) => l + 12)}>
                  {t("more", { count: filtered.length - limit })}
                </Button>
              </li>
            )}
          </ul>
          {/* Xarita va filial kartasi (desktop’da xarita ustida). `self-start` — o‘ram ro‘yxat balandligiga cho‘zilmasin (sticky ishlasin). */}
          <div className={cn("relative min-w-0 tab:-order-1 desk:sticky desk:top-24 desk:order-2 desk:self-start", view === "list" && "max-tab:hidden")}>
            <div className="relative h-[360px] overflow-hidden rounded-[22px] bg-map tab:h-[320px] desk:h-[560px]">
              <Map
                pins={pins}
                label={t("mapLabel")}
                focus={focusB ? [focusB.lat, focusB.lng] : undefined}
                onPinClick={(id) => {
                  if (typeof id !== "number") return;
                  setFocus(id);
                  setCard(true);
                }}
                onPick={() => setCard(false)}
              />
            </div>
            {activeB ? (
              <StockRow {...row(activeB)} as="div" className={mapCardClass(card)} testId="map-card" close={<MapCardClose onClose={() => setCard(false)} />} />
            ) : (
              <MapHint />
            )}
          </div>
        </div>
      )}
    </div>
  );
}
