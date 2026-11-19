"use client";

import { useQuery } from "@tanstack/react-query";
import { useLocale, useTranslations } from "next-intl";
import { useId, useMemo, useState } from "react";
import { apiFetch } from "@/lib/api/client";
import type { Branch, GeoCheck } from "@/lib/api/types";
import { cn } from "@/lib/cn";
import { formatKm, formatPrice, shortBranchName } from "@/lib/format";
import { locate } from "@/lib/geo";
import { Button } from "@/components/ui/Button";
import { Dialog } from "@/components/ui/Dialog";
import { Icon } from "@/components/ui/Icon";
import { Map } from "./Map";
import { useSite } from "./SiteProvider";

// M2 — «Buyurtmani qayerdan olasiz?». Olib ketish: filiallar ro‘yxati (joylashuv bo‘lsa — masofa bo‘yicha).
// Yetkazib berish: xaritada nuqta → GET /geo/check → eng yaqin filial. Natija dg_branch cookie’ga yoziladi.

type Coords = { lat: number; lng: number };

function km(v: number | undefined, locale: string) {
  return v === undefined ? "" : formatKm(v, locale);
}

function LocateButton({ onCoords, onError }: { onCoords: (c: Coords) => void; onError: (m: string) => void }) {
  const t = useTranslations("branch");
  const [busy, setBusy] = useState(false);
  return (
    <Button
      kind="outline"
      size="md"
      className="h-11 w-full tab:h-[46px]"
      disabled={busy}
      onClick={async () => {
        setBusy(true);
        const r = await locate();
        setBusy(false);
        if (r.ok) onCoords({ lat: r.lat, lng: r.lng });
        else onError(r.reason === "denied" ? t("locateDenied") : t("locateUnavailable"));
      }}
    >
      <Icon name="locate" size={18} />
      {busy ? t("locating") : t("locate")}
    </Button>
  );
}

function PickupTab({ onDone }: { onDone: () => void }) {
  const t = useTranslations("branch");
  const tc = useTranslations("common");
  const locale = useLocale();
  const { branch, setBranch } = useSite();
  const [coords, setCoords] = useState<Coords | null>(null);
  const [geoError, setGeoError] = useState("");
  const [q, setQ] = useState("");
  const [selected, setSelected] = useState<number | null>(branch?.chosen && branch.mode === "pickup" ? branch.id : null);

  const { data, isLoading, isError, refetch } = useQuery({
    queryKey: ["branches", coords?.lat, coords?.lng],
    queryFn: () => apiFetch<{ items: Branch[] }>(coords ? `/branches?lat=${coords.lat}&lng=${coords.lng}` : "/branches"),
  });

  const items = useMemo(() => {
    const all = (data?.items ?? []).filter((b) => b.status === "active");
    const s = q.trim().toLocaleLowerCase();
    if (!s) return all;
    return all.filter((b) => `${b.name} ${b.address} ${b.district} ${b.code}`.toLocaleLowerCase().includes(s));
  }, [data, q]);

  // Joylashuv aniqlanganda eng yaqin filial avtomatik belgilanadi
  const [autoPicked, setAutoPicked] = useState<string>("");
  const coordKey = coords ? `${coords.lat},${coords.lng}` : "";
  if (coords && data && autoPicked !== coordKey && data.items[0]?.distance_km !== undefined) {
    setAutoPicked(coordKey);
    const nearest = data.items.find((b) => b.status === "active");
    if (nearest) setSelected(nearest.id);
  }

  const chosen = items.find((b) => b.id === selected) ?? data?.items.find((b) => b.id === selected);
  const listName = useId();

  return (
    <>
      <div className="mt-4 shrink-0 space-y-3.5">
        <LocateButton
          onCoords={(c) => {
            setGeoError("");
            setCoords(c);
          }}
          onError={setGeoError}
        />
        {geoError && (
          <p role="status" className="text-[13px] text-danger">
            {geoError}
          </p>
        )}
        <label className="flex h-11 items-center gap-2.5 rounded-xl border border-line2 px-3.5 focus-within:border-primary-d tab:h-[46px]">
          <Icon name="search" size={18} className="shrink-0 text-ink2" />
          <input
            type="search"
            value={q}
            onChange={(e) => setQ(e.target.value)}
            placeholder={t("searchPlaceholder")}
            aria-label={t("searchPlaceholder")}
            className="h-full min-w-0 flex-1 bg-transparent text-sm outline-none placeholder:text-ink3"
          />
        </label>
      </div>

      <div role="radiogroup" aria-label={t("listLabel")} className="-mx-1 mt-3 min-h-[120px] flex-1 overflow-y-auto px-1" data-testid="branch-list">
        {isLoading &&
          Array.from({ length: 4 }, (_, i) => (
            <div key={i} className="flex gap-3 border-b border-line py-3.5" aria-hidden>
              <div className="skeleton size-5 rounded-full" />
              <div className="flex-1 space-y-2">
                <div className="skeleton h-4 w-1/2 rounded" />
                <div className="skeleton h-3 w-3/4 rounded" />
              </div>
            </div>
          ))}
        {isError && (
          <div className="py-6 text-center">
            <p className="font-semibold">{tc("networkError")}</p>
            <Button kind="outline" size="sm" className="mt-3" onClick={() => refetch()}>
              {tc("retry")}
            </Button>
          </div>
        )}
        {data && items.length === 0 && <p className="py-6 text-center text-sm text-ink2">{t("empty")}</p>}
        {items.map((b) => {
          const on = b.id === selected;
          return (
            <label key={b.id} className="flex cursor-pointer items-start gap-3 border-b border-line py-3 last:border-0">
              <input
                type="radio"
                name={listName}
                value={b.id}
                checked={on}
                onChange={() => setSelected(b.id)}
                className="peer sr-only"
              />
              <span
                aria-hidden
                className={cn(
                  "mt-0.5 flex size-5 shrink-0 items-center justify-center rounded-full border-[1.6px] bg-white peer-focus-visible:outline-2 peer-focus-visible:outline-offset-2 peer-focus-visible:outline-primary-d",
                  on ? "border-primary" : "border-line2",
                )}
              >
                {on && <span className="size-2.5 rounded-full bg-primary" />}
              </span>
              <span className="min-w-0 flex-1">
                <span className="flex items-baseline justify-between gap-3">
                  <span className="text-[15px] font-semibold">{shortBranchName(b.name)}</span>
                  {b.distance_km !== undefined && <span className="shrink-0 text-[13px] font-semibold">{km(b.distance_km, locale)}</span>}
                </span>
                <span className="mt-0.5 block truncate text-xs text-ink2">
                  {b.address}
                  {b.is_24_7 ? ` · ${t("open247")}` : ""}
                </span>
              </span>
            </label>
          );
        })}
      </div>

      <Button
        size="lg"
        className="mt-4 w-full shrink-0"
        disabled={!chosen}
        onClick={() => {
          if (!chosen) return;
          setBranch({ id: chosen.id, name: chosen.name, is247: chosen.is_24_7, mode: "pickup" });
          onDone();
        }}
      >
        {t("select")}
      </Button>
    </>
  );
}

function DeliveryTab({ onDone, toPickup }: { onDone: () => void; toPickup: () => void }) {
  const t = useTranslations("branch");
  const tc = useTranslations("common");
  const locale = useLocale();
  const { branch, setBranch } = useSite();
  const [coords, setCoords] = useState<Coords | null>(
    branch?.mode === "delivery" && branch.lat !== undefined && branch.lng !== undefined ? { lat: branch.lat, lng: branch.lng } : null,
  );
  const [geoError, setGeoError] = useState("");

  const { data, isFetching, isError, refetch } = useQuery({
    queryKey: ["geo-check", coords?.lat, coords?.lng],
    queryFn: () => apiFetch<GeoCheck>(`/geo/check?lat=${coords!.lat}&lng=${coords!.lng}`),
    enabled: !!coords,
  });

  const nearest = data?.in_zone ? data.nearest_branch : null;

  return (
    <>
      <p className="mt-4 shrink-0 text-[13px] text-ink2">{t("deliveryHint")}</p>
      <div className="mt-3 shrink-0">
        <LocateButton
          onCoords={(c) => {
            setGeoError("");
            setCoords(c);
          }}
          onError={setGeoError}
        />
        {geoError && (
          <p role="status" className="mt-2 text-[13px] text-danger">
            {geoError}
          </p>
        )}
      </div>
      <div className="relative mt-3 h-[220px] shrink-0 overflow-hidden rounded-2xl tab:h-[260px]">
        <Map
          label={t("deliveryPin")}
          pins={coords ? [{ id: "me", lat: coords.lat, lng: coords.lng, active: true, kind: "point" as const }] : []}
          focus={coords ? [coords.lat, coords.lng] : undefined}
          onPick={(lat, lng) => setCoords({ lat, lng })}
          className="size-full rounded-2xl"
        />
        {!coords && (
          <span className="pointer-events-none absolute inset-x-3 bottom-3 z-[400] rounded-xl bg-white/95 px-3 py-2 text-center text-xs text-ink2">
            {t("deliveryPin")}
          </span>
        )}
      </div>

      <div className="mt-3 min-h-[64px] shrink-0" aria-live="polite">
        {isFetching && <p className="text-sm text-ink2">{t("checking")}</p>}
        {!isFetching && isError && (
          <div className="flex items-center justify-between gap-3 rounded-2xl bg-danger-t p-3.5 text-sm">
            <span>{tc("networkError")}</span>
            <Button kind="outline" size="sm" onClick={() => refetch()}>
              {tc("retry")}
            </Button>
          </div>
        )}
        {!isFetching && data && nearest && (
          <div className="rounded-2xl bg-soft p-3.5 text-sm">
            <p className="flex items-center gap-1.5 font-semibold">
              <Icon name="check" size={16} strokeWidth={2.4} className="text-primary-d" />
              {t("inZone")}
            </p>
            <p className="mt-1 text-ink2">{t("inZoneText", { branch: shortBranchName(nearest.name), km: km(nearest.distance_km, locale) })}</p>
            <p className="mt-0.5 text-xs text-primary-d">
              {t("deliveryFee", { fee: formatPrice(data.delivery_fee, locale), threshold: formatPrice(data.free_delivery_threshold, locale) })}
            </p>
          </div>
        )}
        {!isFetching && data && !data.in_zone && (
          <div className="rounded-2xl bg-neutral p-3.5 text-sm">
            <p className="flex items-center gap-1.5 font-semibold">
              <Icon name="alert" size={16} className="text-danger" />
              {t("outOfZone")}
            </p>
            <p className="mt-1 text-ink2">{t("outOfZoneText")}</p>
            <Button kind="soft" size="sm" className="mt-2.5" onClick={toPickup}>
              {t("toPickup")}
            </Button>
          </div>
        )}
      </div>

      <Button
        size="lg"
        className="mt-3 w-full shrink-0"
        disabled={!nearest || !coords}
        onClick={() => {
          if (!nearest || !coords) return;
          setBranch({ id: nearest.id, name: nearest.name, is247: nearest.is_24_7, mode: "delivery", lat: coords.lat, lng: coords.lng });
          onDone();
        }}
      >
        {t("select")}
      </Button>
    </>
  );
}

export function BranchModal() {
  const t = useTranslations("branch");
  const { branchOpen, closeBranch, branch } = useSite();
  const [tab, setTab] = useState<"pickup" | "delivery">(branch?.mode ?? "pickup");
  const titleId = useId();

  return (
    <Dialog open={branchOpen} onClose={closeBranch} labelledBy={titleId} className="h-[min(92dvh,760px)] tab:h-[min(90dvh,760px)]">
      <div data-testid="branch-modal" className="flex min-h-0 flex-1 flex-col">
        <h2 id={titleId} className="shrink-0 pr-8 text-[22px] font-extrabold leading-7 tracking-[-0.024em]">
          {t("title")}
        </h2>
        <div role="tablist" aria-label={t("title")} className="mt-4 flex h-11 shrink-0 gap-1 rounded-full border border-line bg-neutral p-1">
          {(["pickup", "delivery"] as const).map((k) => (
            <button
              key={k}
              type="button"
              role="tab"
              aria-selected={tab === k}
              onClick={() => setTab(k)}
              className={cn("flex-1 rounded-full text-[13px]", tab === k ? "border border-line2 bg-white font-bold" : "text-ink2")}
            >
              {k === "pickup" ? t("pickup") : t("delivery")}
            </button>
          ))}
        </div>
        {tab === "pickup" ? <PickupTab onDone={closeBranch} /> : <DeliveryTab onDone={closeBranch} toPickup={() => setTab("pickup")} />}
      </div>
    </Dialog>
  );
}
