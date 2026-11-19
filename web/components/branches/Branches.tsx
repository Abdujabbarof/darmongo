"use client";

import { useQuery } from "@tanstack/react-query";
import { useLocale, useTranslations } from "next-intl";
import { useMemo, useState } from "react";
import { Link } from "@/i18n/navigation";
import { apiFetch } from "@/lib/api/client";
import type { Branch } from "@/lib/api/types";
import { cn } from "@/lib/cn";
import { branchDisplayName as displayName, formatKm, shortBranchName, yandexRouteUrl } from "@/lib/format";
import { locate } from "@/lib/geo";
import { Map } from "@/components/site/Map";
import { MapCardClose, MapHint, mapCardClass } from "@/components/site/MapCard";
import type { MapPin } from "@/components/site/MapView";
import { useSite } from "@/components/site/SiteProvider";
import { Button } from "@/components/ui/Button";
import { Segment } from "@/components/ui/Controls";
import { Icon } from "@/components/ui/Icon";


/** Filial tanlash (dg_branch cookie, olib ketish rejimi). */
export function usePickBranch() {
  const { branch, setBranch } = useSite();
  return {
    current: branch?.chosen ? branch.id : null,
    pick: (b: Branch) => setBranch({ id: b.id, name: b.name, is247: b.is_24_7, mode: "pickup", lat: b.lat, lng: b.lng }),
  };
}

/**
 * Filial qatori (screens_a.py `branch_row`): nom, «Eng yaqin», masofa, manzil, ish vaqti, xizmatlar, «Shu filialdan olish».
 * S28 xarita kartasi ham shu (`as="div"`, `onClose` — ×; `components/site/MapCard.tsx`).
 */
export function BranchRow({
  b,
  nearest,
  onHover,
  as: Tag = "li",
  className,
  testId = "branch-row",
  onClose,
}: {
  b: Branch;
  nearest?: boolean;
  onHover?: () => void;
  as?: "li" | "div";
  className?: string;
  testId?: string;
  onClose?: () => void;
}) {
  const t = useTranslations("branches");
  const locale = useLocale();
  const { current, pick } = usePickBranch();
  const chosen = current === b.id;
  return (
    <Tag className={cn("relative rounded-[18px] border border-line bg-white p-5 hover:border-line2", className)} onMouseEnter={onHover} data-testid={testId}>
      <div className="flex items-start justify-between gap-3">
        <h3 className="flex min-w-0 flex-wrap items-center gap-2 text-base font-semibold">
          <Link href={`/dorixonalar/${b.id}`} className="after:absolute after:inset-0 after:rounded-[18px] hover:text-primary-d">
            {displayName(b.name)}
          </Link>
          {nearest && <span className="rounded-md bg-soft px-2 py-0.5 text-[11px] font-bold text-primary-d">{t("nearest")}</span>}
        </h3>
        {b.distance_km !== undefined && <span className="ml-auto shrink-0 text-sm font-semibold max-tab:hidden">{formatKm(b.distance_km, locale)}</span>}
        {onClose && <MapCardClose onClose={onClose} />}
      </div>
      <p className="mt-1 truncate text-[13px] text-ink2">{b.address}</p>
      <div className="mt-3 flex items-center justify-between gap-3">
        <p className="flex min-w-0 flex-wrap items-center gap-x-6 gap-y-1 text-[13px]">
          <span className="flex items-center gap-1.5 text-primary-d">
            <Icon name="clock" size={14} />
            {b.is_24_7 ? t("open247") : t("open")}
          </span>
          <span>{t("services")}</span>
        </p>
        {b.distance_km !== undefined && <span className="shrink-0 text-[13px] font-semibold tab:hidden">{formatKm(b.distance_km, locale)}</span>}
        <Button
          kind={chosen ? "soft" : "outline"}
          size="sm"
          className="relative z-[1] shrink-0 max-tab:hidden tab:w-[172px]"
          onClick={() => pick(b)}
          disabled={chosen}
          data-testid="branch-pick"
        >
          {chosen ? t("chosen") : t("pickHere")}
        </Button>
      </div>
    </Tag>
  );
}

type Coords = { lat: number; lng: number };

/**
 * S28 — Dorixonalar: qidiruv (nom, tuman, manzil), «Eng yaqini» (joylashuv → GET /branches?lat&lng, masofa bo‘yicha),
 * «Tuman» filtri, ro‘yxat + xarita (mobilda tablar), «Yana N ta filial». Belgi bosilsa — filial kartasi (`components/site/MapCard.tsx`).
 */
export function BranchesBrowser({ initial }: { initial: Branch[] }) {
  const t = useTranslations("branches");
  const [q, setQ] = useState("");
  const [district, setDistrict] = useState("");
  const [coords, setCoords] = useState<Coords | null>(null);
  const [geoMsg, setGeoMsg] = useState<string | null>(null);
  const [limit, setLimit] = useState(6);
  const [view, setView] = useState<"list" | "map">("list");
  const [focus, setFocus] = useState<number | null>(null);
  const [card, setCard] = useState(false); // belgi bosilgan — karta ochiq (desktop, planshet)

  const near = useQuery({
    queryKey: ["branches", coords?.lat, coords?.lng],
    queryFn: () => apiFetch<{ items: Branch[] }>(`/branches?lat=${coords!.lat}&lng=${coords!.lng}`),
    enabled: !!coords,
  });
  const all = near.data?.items ?? initial;
  const districts = useMemo(() => [...new Set(initial.map((b) => b.district).filter(Boolean))].sort((a, b) => a.localeCompare(b)), [initial]);

  const filtered = useMemo(() => {
    const s = q.trim().toLocaleLowerCase();
    return all.filter(
      (b) => (!district || b.district === district) && (!s || [b.name, b.district, b.address, b.code].some((x) => x?.toLocaleLowerCase().includes(s))),
    );
  }, [all, q, district]);
  const shown = filtered.slice(0, limit);
  const sorted = !!near.data;

  async function nearest() {
    if (coords) {
      setCoords(null);
      return;
    }
    setGeoMsg(t("locating"));
    const r = await locate();
    if (r.ok) {
      setCoords({ lat: r.lat, lng: r.lng });
      setGeoMsg(null);
    } else setGeoMsg(r.reason === "denied" ? t("locateDenied") : t("locateUnavailable"));
  }

  // Xarita (dizayn S28: «Eng yaqini» yoqilganda eng yaqin filial belgisi faol va nomi yozilgan). Faol belgi — kursor ostidagi
  // qator yoki bosilgan belgi filiali, aks holda ro‘yxatda «Eng yaqin» belgisi turgan filial (karta — shu filial haqida).
  // Joylashuv aniqlansa — «siz shu yerdasiz» nuqtasi va xarita shu nuqta bilan eng yaqin 3 ta filialni birga ko‘rsatadi.
  const nearestId = sorted && !q && !district ? filtered[0]?.id : undefined;
  const activeId = focus ?? nearestId;
  const pins: MapPin[] = [
    ...filtered.map((b) => ({ id: b.id, lat: b.lat, lng: b.lng, label: activeId === b.id ? shortBranchName(b.name) : undefined, active: activeId === b.id })),
    ...(coords ? [{ id: "me", lat: coords.lat, lng: coords.lng, kind: "point" as const, label: t("youAreHere") }] : []),
  ];
  const focusB = filtered.find((b) => b.id === focus);
  const activeB = filtered.find((b) => b.id === activeId);
  const chip = (on: boolean) =>
    cn("flex h-11 shrink-0 items-center gap-1.5 rounded-full border px-4 text-[13px] tab:h-9", on ? "border-ink bg-ink font-bold text-white" : "border-line2 bg-white hover:border-ink3");

  return (
    <div data-testid="branches">
      <Segment<"list" | "map">
        value={view}
        onChange={setView}
        label={t("view")}
        className="mb-3.5 tab:hidden"
        items={[
          { value: "list", label: t("list") },
          { value: "map", label: t("map") },
        ]}
      />
      <div className="flex flex-col gap-3 tab:flex-row tab:items-center tab:gap-4">
        <label className="relative block tab:w-[min(40%,420px)]">
          <span className="sr-only">{t("search")}</span>
          <Icon name="search" size={18} className="pointer-events-none absolute left-4 top-1/2 -translate-y-1/2 text-ink2" />
          <input
            type="search"
            value={q}
            onChange={(e) => {
              setQ(e.target.value);
              setLimit(6);
            }}
            placeholder={t("search")}
            className="h-11 w-full rounded-[14px] border border-line2 bg-white pl-11 pr-4 text-[15px] placeholder:text-ink3 focus:border-primary-d focus:outline-none tab:h-12"
            data-testid="branch-search"
          />
        </label>
        <div className="flex flex-wrap items-center gap-2">
          <button type="button" onClick={nearest} aria-pressed={!!coords} className={chip(!!coords)} data-testid="chip-nearest">
            <Icon name="locate" size={14} />
            {t("nearestChip")}
          </button>
          <label className={cn(chip(!!district), "relative pr-9 has-[select:focus-visible]:outline-2 has-[select:focus-visible]:outline-offset-2 has-[select:focus-visible]:outline-primary-d")}>
            <span className="sr-only">{t("district")}</span>
            <select value={district} onChange={(e) => setDistrict(e.target.value)} className="cursor-pointer appearance-none bg-transparent outline-none" data-testid="chip-district">
              <option value="">{t("district")}</option>
              {districts.map((d) => (
                <option key={d} value={d}>
                  {d}
                </option>
              ))}
            </select>
            <Icon name="chev-d" size={14} className="pointer-events-none absolute right-3.5" />
          </label>
          {geoMsg && <span className="text-xs text-ink2">{geoMsg}</span>}
        </div>
      </div>

      {filtered.length === 0 ? (
        <p className="mt-6 rounded-[18px] border border-line p-6 text-sm text-ink2">{t("notFound")}</p>
      ) : (
        <div className="mt-5 grid grid-cols-1 gap-6 desk:grid-cols-[minmax(0,45fr)_minmax(0,55fr)]">
          <div className={cn("min-w-0", view === "map" && "max-tab:hidden")}>
            <ul className="flex flex-col gap-3" data-testid="branch-list">
              {shown.map((b, i) => (
                <BranchRow key={b.id} b={b} nearest={sorted && i === 0 && !q && !district} onHover={() => setFocus(b.id)} />
              ))}
            </ul>
            {filtered.length > limit && (
              <div className="mt-6 flex justify-center">
                <Button kind="outline" className="w-full max-w-[320px]" onClick={() => setLimit(filtered.length)} data-testid="branch-more">
                  {t("more", { count: filtered.length - limit })}
                </Button>
              </div>
            )}
          </div>
          {/* Xarita va filial kartasi (desktop’da xarita ustida). `self-start` — o‘ram ro‘yxat balandligiga cho‘zilmasin (sticky ishlasin). */}
          <div className={cn("relative min-w-0 tab:-order-1 desk:sticky desk:top-24 desk:order-none desk:self-start", view === "list" && "max-tab:hidden")}>
            <div className="relative h-[420px] overflow-hidden rounded-[22px] bg-map tab:h-[320px] desk:h-[640px]">
              <Map
                pins={pins}
                label={t("mapLabel")}
                labelActive
                focus={focusB ? [focusB.lat, focusB.lng] : coords ? [coords.lat, coords.lng] : undefined}
                focusNear={!focusB && coords ? 3 : undefined}
                onPinClick={(id) => {
                  if (typeof id !== "number") return; // «siz shu yerdasiz» nuqtasi
                  setFocus(id);
                  setCard(true);
                }}
                onPick={() => setCard(false)}
              />
            </div>
            {activeB ? (
              <BranchRow
                b={activeB}
                nearest={activeB.id === nearestId}
                as="div"
                className={mapCardClass(card)}
                testId="map-card"
                onClose={() => setCard(false)}
              />
            ) : (
              <MapHint />
            )}
          </div>
        </div>
      )}
    </div>
  );
}

/** S29 — «Shu filialni tanlash» va «Yo‘nalish olish» (tashqi xarita ilovasi). */
export function BranchActions({ b }: { b: Branch }) {
  const t = useTranslations("branches");
  const { current, pick } = usePickBranch();
  const chosen = current === b.id;
  return (
    <div className="mt-6 grid grid-cols-1 gap-3 tab:grid-cols-2">
      <Button size="lg" kind={chosen ? "soft" : "primary"} onClick={() => pick(b)} disabled={chosen} data-testid="branch-choose">
        {chosen ? t("chosen") : t("choose")}
      </Button>
      <a
        // Yandex Xaritalar — S19 / S20 dagi «Yandex’da yo‘l» bilan bir xil (oldin Google Maps edi; jurnal W-58)
        href={yandexRouteUrl(b.lat, b.lng)}
        target="_blank"
        rel="noopener noreferrer"
        className="inline-flex min-h-11 items-center justify-center gap-2 rounded-full border border-line2 bg-white px-6 text-[15px] font-bold hover:border-ink3 tab:min-h-[50px]"
      >
        {t("directions")}
        <span className="sr-only">{t("newTab")}</span>
      </a>
    </div>
  );
}

/** S29 xaritasi va «Yaqin filiallar» ro‘yxati. */
export function BranchMap({ b, nearby }: { b: Branch; nearby: Branch[] }) {
  const t = useTranslations("branches");
  const pins = [{ id: b.id, lat: b.lat, lng: b.lng, label: displayName(b.name).replace(/^DarmonGo\s*/, ""), active: true }, ...nearby.map((n) => ({ id: n.id, lat: n.lat, lng: n.lng }))];
  return <Map pins={pins} label={t("mapLabel")} focus={[b.lat, b.lng]} />;
}

export function NearbyList({ items }: { items: Branch[] }) {
  return (
    <ul className="flex flex-col gap-2.5" data-testid="nearby">
      {items.map((b) => (
        <BranchRow key={b.id} b={b} />
      ))}
    </ul>
  );
}
