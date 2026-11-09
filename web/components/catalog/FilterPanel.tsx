"use client";

import { useLocale, useTranslations } from "next-intl";
import { useId, useState, type ReactNode } from "react";
import type { Facets } from "@/lib/api/types";
import { branchDistrict, type Filters, type ListGroup } from "@/lib/catalog";
import { cn } from "@/lib/cn";
import { catName, groupThousands } from "@/lib/format";
import { countryLabel, formLabel } from "@/lib/labels";
import { Icon } from "@/components/ui/Icon";
import { useSite } from "@/components/site/SiteProvider";

// Filtr paneli — screens_a.py `filter_sidebar()`: guruhlar yig‘iladi (chev), 4 tadan ortig‘i «Yana ko‘rsatish» ostida.

const VISIBLE = 4;

function Group({ title, children, defaultOpen = true }: { title: string; children: ReactNode; defaultOpen?: boolean }) {
  const [open, setOpen] = useState(defaultOpen);
  const id = useId();
  return (
    <section className="border-b border-line py-4 first:pt-0">
      <h3>
        <button
          type="button"
          aria-expanded={open}
          aria-controls={id}
          onClick={() => setOpen(!open)}
          className="flex min-h-9 w-full items-center justify-between gap-3 text-left text-[15px] font-bold"
        >
          {title}
          <Icon name={open ? "chev-u" : "chev-d"} size={16} className="shrink-0 text-ink2" />
        </button>
      </h3>
      <div id={id} hidden={!open} className="mt-1.5">
        {children}
      </div>
    </section>
  );
}

export function Toggle({ checked, onChange, label, disabled }: { checked: boolean; onChange: (v: boolean) => void; label: string; disabled?: boolean }) {
  return (
    <label className={cn("flex min-h-11 cursor-pointer items-center gap-3 text-sm", disabled && "cursor-not-allowed opacity-50")}>
      <input type="checkbox" role="switch" className="peer sr-only" checked={checked} disabled={disabled} onChange={(e) => onChange(e.target.checked)} />
      <span
        aria-hidden
        className="relative h-6 w-10 shrink-0 rounded-full bg-line2 transition-colors peer-checked:bg-primary peer-focus-visible:outline-2 peer-focus-visible:outline-offset-2 peer-focus-visible:outline-primary-d after:absolute after:left-[3px] after:top-[3px] after:size-[18px] after:rounded-full after:bg-white after:transition-transform peer-checked:after:translate-x-4"
      />
      <span className="leading-[18px]">{label}</span>
    </label>
  );
}

export function Check({ checked, onChange, label, count, disabled }: { checked: boolean; onChange: (v: boolean) => void; label: string; count?: number; disabled?: boolean }) {
  return (
    <label className={cn("flex min-h-11 cursor-pointer items-center gap-2.5 text-sm tab:min-h-8", disabled && !checked && "text-ink3")}>
      <input type="checkbox" className="peer sr-only" checked={checked} onChange={(e) => onChange(e.target.checked)} />
      <span
        aria-hidden
        className="flex size-[18px] shrink-0 items-center justify-center rounded-[5px] border-[1.4px] border-line2 bg-white text-transparent peer-checked:border-primary peer-checked:bg-primary peer-checked:text-ink peer-focus-visible:outline-2 peer-focus-visible:outline-offset-2 peer-focus-visible:outline-primary-d"
      >
        <Icon name="check" size={14} strokeWidth={2.4} />
      </span>
      <span className="min-w-0">
        {label}
        {count !== undefined && <span className="ml-2 text-xs text-ink3">{count}</span>}
      </span>
    </label>
  );
}

function CheckList<T>({
  options,
  selected,
  value,
  label,
  count,
  onToggle,
}: {
  options: T[];
  selected: string[];
  value: (o: T) => string;
  label: (o: T) => string;
  count: (o: T) => number;
  onToggle: (v: string, on: boolean) => void;
}) {
  const t = useTranslations("filters");
  const [all, setAll] = useState(false);
  // Tanlanganlar har doim ko‘rinadi; qolganlari — soni bo‘yicha (API tartibi).
  const sorted = [...options].sort((a, b) => Number(selected.includes(value(b))) - Number(selected.includes(value(a))));
  const shown = all ? sorted : sorted.slice(0, Math.max(VISIBLE, selected.length));
  return (
    <>
      <ul>
        {shown.map((o) => {
          const v = value(o);
          return (
            <li key={v}>
              <Check checked={selected.includes(v)} onChange={(on) => onToggle(v, on)} label={label(o)} count={count(o)} disabled={count(o) === 0} />
            </li>
          );
        })}
      </ul>
      {sorted.length > Math.max(VISIBLE, selected.length) && (
        <button type="button" onClick={() => setAll(!all)} aria-expanded={all} className="mt-1 flex min-h-9 items-center text-[13px] font-bold text-primary-d hover:underline">
          {all ? t("showLess") : t("showMore", { count: sorted.length - shown.length })}
        </button>
      )}
    </>
  );
}

function PriceRange({ draft, set, range }: { draft: Filters; set: (p: Partial<Filters>) => void; range: { min: number; max: number } }) {
  const t = useTranslations("filters");
  const lo = draft.price_min ?? range.min;
  const hi = draft.price_max ?? range.max;
  const span = Math.max(1, range.max - range.min);
  const step = span > 100000 ? 1000 : 100;
  const pct = (v: number) => ((Math.min(Math.max(v, range.min), range.max) - range.min) / span) * 100;
  const norm = (v: number | null, edge: number) => (v === null || v === edge ? null : v);
  const parse = (s: string) => {
    const d = s.replace(/\D/g, "");
    return d ? Number(d) : null;
  };
  return (
    <div>
      <div className="grid grid-cols-2 gap-3">
        {(["min", "max"] as const).map((k) => {
          const v = k === "min" ? draft.price_min : draft.price_max;
          return (
            <label key={k} className="block">
              <span className="sr-only">{k === "min" ? t("priceFromAria") : t("priceToAria")}</span>
              <input
                inputMode="numeric"
                value={v === null ? "" : groupThousands(v)}
                placeholder={k === "min" ? t("priceFrom") : t("priceTo")}
                onChange={(e) => set(k === "min" ? { price_min: parse(e.target.value) } : { price_max: parse(e.target.value) })}
                className="h-11 w-full min-w-0 rounded-[10px] border border-line2 bg-white px-3.5 text-sm outline-none placeholder:text-ink3 focus:border-primary-d tab:h-10"
              />
            </label>
          );
        })}
      </div>
      {range.max > range.min && (
        <div className="relative mx-2.5 mt-4 h-5">
          <div className="absolute inset-x-0 top-1/2 h-1 -translate-y-1/2 rounded-full bg-line" />
          <div className="absolute top-1/2 h-1 -translate-y-1/2 rounded-full bg-primary" style={{ left: `${pct(lo)}%`, right: `${100 - pct(hi)}%` }} />
          <input
            type="range"
            aria-label={t("priceFromAria")}
            min={range.min}
            max={range.max}
            step={step}
            value={Math.min(lo, hi)}
            onChange={(e) => set({ price_min: norm(Math.min(Number(e.target.value), hi), range.min) })}
            className="dual-range"
          />
          <input
            type="range"
            aria-label={t("priceToAria")}
            min={range.min}
            max={range.max}
            step={step}
            value={Math.max(hi, lo)}
            onChange={(e) => set({ price_max: norm(Math.max(Number(e.target.value), lo), range.max) })}
            className="dual-range"
          />
        </div>
      )}
    </div>
  );
}

export function FilterPanel({
  draft,
  set,
  facets,
  priceRange,
  hide = [],
}: {
  draft: Filters;
  set: (p: Partial<Filters>) => void;
  facets: Facets;
  priceRange: { min: number; max: number };
  hide?: (ListGroup | "rx")[];
}) {
  const t = useTranslations("filters");
  const locale = useLocale();
  const { branch } = useSite();
  const toggleIn = (g: ListGroup) => (v: string, on: boolean) => set({ [g]: on ? [...draft[g], v] : draft[g].filter((x) => x !== v) });
  const place = branch ? branchDistrict(branch.name) : "";

  return (
    <div data-testid="filter-panel">
      <Group title={t("availability")}>
        <Toggle checked={draft.in_branch} onChange={(v) => set({ in_branch: v })} label={place ? t("inBranch", { place }) : t("inBranchAny")} disabled={!branch} />
        <Toggle checked={draft.delivery} onChange={(v) => set({ delivery: v })} label={t("deliveryAllowed")} />
      </Group>
      {!hide.includes("rx") && (
        <Group title={t("rx")}>
          <Check checked={draft.rx === "otc"} onChange={(on) => set({ rx: on ? "otc" : "" })} label={t("otc")} count={facets.rx.otc} />
          <Check checked={draft.rx === "rx"} onChange={(on) => set({ rx: on ? "rx" : "" })} label={t("rxOnly")} count={facets.rx.rx} />
        </Group>
      )}
      <Group title={t("partial")}>
        <Check checked={draft.partial} onChange={(on) => set({ partial: on })} label={t("partialLabel")} count={facets.partial_sale} />
      </Group>
      {!hide.includes("tag") && facets.tags.length > 0 && (
        <Group title={t("symptom")}>
          <CheckList options={facets.tags} selected={draft.tag} value={(o) => o.slug} label={(o) => catName(o, locale)} count={(o) => o.count} onToggle={toggleIn("tag")} />
        </Group>
      )}
      {!hide.includes("form") && facets.forms.length > 0 && (
        <Group title={t("form")}>
          <CheckList options={facets.forms} selected={draft.form} value={(o) => o.value} label={(o) => formLabel(o.value, locale)} count={(o) => o.count} onToggle={toggleIn("form")} />
        </Group>
      )}
      {priceRange.max > 0 && (
        <Group title={t("price")}>
          <PriceRange draft={draft} set={set} range={priceRange} />
        </Group>
      )}
      {!hide.includes("brand") && facets.brands.length > 0 && (
        <Group title={t("brand")}>
          <CheckList options={facets.brands} selected={draft.brand} value={(o) => o.value} label={(o) => o.value} count={(o) => o.count} onToggle={toggleIn("brand")} />
        </Group>
      )}
      {!hide.includes("country") && facets.countries.length > 0 && (
        <Group title={t("country")}>
          <CheckList options={facets.countries} selected={draft.country} value={(o) => o.value} label={(o) => countryLabel(o.value, locale)} count={(o) => o.count} onToggle={toggleIn("country")} />
        </Group>
      )}
    </div>
  );
}
