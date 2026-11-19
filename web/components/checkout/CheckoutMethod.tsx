"use client";

import { keepPreviousData, useQueries, useQuery } from "@tanstack/react-query";
import { useLocale, useTranslations } from "next-intl";
import { useEffect, useMemo, useRef, useState } from "react";
import { useRouter } from "@/i18n/navigation";
import { apiFetch, ClientApiError } from "@/lib/api/client";
import type { Address, Availability, Branch, Quote, Shortage } from "@/lib/api/types";
import { formatPhone, isValidPhone } from "@/lib/checkout";
import { cn } from "@/lib/cn";
import { focusFirstError } from "@/lib/focus-error";
import { formatKm, formatPrice, productName, shortBranchName } from "@/lib/format";
import { locate } from "@/lib/geo";
import { Map as MapBox } from "@/components/site/Map";
import { useSite } from "@/components/site/SiteProvider";
import { Button } from "@/components/ui/Button";
import { Checkbox, Field, RadioDot, Segment } from "@/components/ui/Controls";
import { Icon } from "@/components/ui/Icon";
import { errorText } from "./errors";
import { ProblemCard, StepsBar, SummaryBox } from "./Parts";
import { useCheckoutBase } from "./useCheckout";

type F = "pickup" | "delivery";
type BranchOption = Branch & { missing: number };

/** Qabul qiluvchi (S16/S17): standart — mijozning o‘zi; «boshqa odam» belgilansa — ism va telefon kiritiladi. */
export function Recipient({
  meName,
  mePhone,
  other,
  name,
  phone,
  onChange,
  errors,
}: {
  meName: string;
  mePhone: string;
  other: boolean;
  name: string;
  phone: string;
  onChange: (p: { other?: boolean; name?: string; phone?: string }) => void;
  errors: { name?: string; phone?: string };
}) {
  const t = useTranslations("checkout");
  return (
    <section aria-labelledby="recipient-title" className="mt-9">
      <h2 id="recipient-title" className="text-xl font-bold">
        {t("recipient")}
      </h2>
      <div className="mt-4 grid grid-cols-1 gap-4 tab:grid-cols-2 tab:gap-3.5">
        <Field
          label={t("name")}
          value={other ? name : meName}
          disabled={!other}
          onChange={(e) => onChange({ name: e.target.value })}
          error={other ? errors.name : null}
          autoComplete="name"
          maxLength={60}
        />
        <Field
          label={t("phone")}
          type="tel"
          inputMode="tel"
          value={other ? phone : formatPhone(mePhone)}
          disabled={!other}
          placeholder="+998 90 123-45-67"
          onChange={(e) => onChange({ phone: formatPhone(e.target.value) })}
          error={other ? errors.phone : null}
          autoComplete="tel"
        />
      </div>
      <Checkbox checked={other} onChange={(v) => onChange({ other: v })} className="mt-3" testId="other-recipient">
        {t("otherRecipient")}
      </Checkbox>
    </section>
  );
}

/** S16 (olib ketish) / S17 (yetkazib berish) — «Buyurtmani qanday olasiz?». */
export function CheckoutMethod() {
  const t = useTranslations("checkout");
  const tacc = useTranslations("account");
  const tcart = useTranslations("cartPage");
  const te = useTranslations("orderErrors");
  const locale = useLocale();
  const router = useRouter();
  const { branch: site, settings } = useSite();
  const { draft, setDraft, sel, me, needUnits, rxProducts, hydrated } = useCheckoutBase();
  const [q, setQ] = useState("");
  const [limit, setLimit] = useState(6);
  // Xarita markazi: ro‘yxatdan tanlansa — shu filial; xaritadagi belgi bosilsa xarita joyida qoladi (masshtab saqlanadi).
  const [focusId, setFocusId] = useState<number>();
  const [geoMsg, setGeoMsg] = useState<string | null>(null);
  const [errors, setErrors] = useState<{ address?: string; pin?: string; name?: string; phone?: string; branch?: string }>({});
  const addressRef = useRef<HTMLInputElement>(null);

  useEffect(() => {
    if (hydrated && sel.length === 0) router.replace("/savat");
  }, [hydrated, sel.length, router]);

  const f: F = draft?.fulfillment ?? "pickup";
  const coords =
    draft?.lat !== undefined && draft.lng !== undefined
      ? { lat: draft.lat, lng: draft.lng }
      : site?.mode === "delivery" && site.lat !== undefined && site.lng !== undefined
        ? { lat: site.lat, lng: site.lng }
        : null;

  // Saqlangan manzillar (S17)
  const addresses = useQuery({ queryKey: ["addresses"], queryFn: () => apiFetch<{ items: Address[] }>("/me/addresses"), enabled: f === "delivery" });

  // Har bir mahsulotning filiallardagi qoldig‘i → hammasi bor filiallar (S16)
  const ids = [...needUnits.keys()];
  const geo = coords ? `?lat=${coords.lat}&lng=${coords.lng}` : "";
  const avail = useQueries({
    queries: ids.map((id) => ({
      queryKey: ["availability", id, geo],
      queryFn: () => apiFetch<Availability>(`/products/${id}/availability${geo}`),
      enabled: f === "pickup",
      staleTime: 30_000,
    })),
  });
  const availReady = avail.length > 0 && avail.every((a) => a.data);
  const availKey = avail.map((a) => a.dataUpdatedAt).join(",");
  const options: BranchOption[] = useMemo(() => {
    if (!availReady) return [];
    const byBranch = new Map<number, BranchOption>();
    avail.forEach((a, i) => {
      const need = needUnits.get(ids[i]) ?? 0;
      for (const b of a.data!.items) {
        const cur = byBranch.get(b.id) ?? { ...b, missing: 0 };
        if (b.available_units < need) cur.missing += 1;
        byBranch.set(b.id, cur);
      }
    });
    return [...byBranch.values()]
      .filter((b) => b.status === "active")
      .sort((a, b) => (a.missing > 0 ? 1 : 0) - (b.missing > 0 ? 1 : 0) || (a.distance_km ?? Infinity) - (b.distance_km ?? Infinity));
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [availReady, availKey, needUnits]);

  // Standart filial: qoralamadagi (savatdagi quote) → tanlangan filial → birinchi «hammasi bor»
  useEffect(() => {
    if (f !== "pickup" || !options.length || !draft) return;
    const ok = (id?: number) => options.find((b) => b.id === id && b.missing === 0);
    if (ok(draft.branch_id)) return;
    const pick = ok(site?.id) ?? options.find((b) => b.missing === 0);
    if (pick) setDraft({ branch_id: pick.id });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [f, options, draft?.branch_id]);

  const chosen = options.find((b) => b.id === draft?.branch_id && b.missing === 0);
  const focusB = options.find((b) => b.id === (focusId ?? chosen?.id));
  const filtered = options.filter((b) => {
    const s = q.trim().toLocaleLowerCase();
    return !s || `${b.name} ${b.district} ${b.address}`.toLocaleLowerCase().includes(s);
  });

  // Filial tanlash — ro‘yxatdan yoki xaritadagi belgidan. Hamma dori bo‘lmagan filial tanlanmaydi (D-38).
  function chooseBranch(id: number, fromMap = false) {
    const i = filtered.findIndex((b) => b.id === id);
    if (i < 0 || filtered[i].missing > 0) return;
    setFocusId(fromMap ? (cur) => cur ?? chosen?.id : id);
    setDraft({ branch_id: id });
    setErrors((e) => ({ ...e, branch: undefined }));
    if (i >= limit) setLimit(i + 1); // tanlangan filial ro‘yxatda ham ko‘rinsin
  }

  const quote = useQuery({
    queryKey: ["checkout-quote", JSON.stringify(sel), f, f === "pickup" ? draft?.branch_id : coords?.lat, coords?.lng, draft?.address_id],
    queryFn: () =>
      apiFetch<Quote>("/checkout/quote", {
        method: "POST",
        json:
          f === "pickup"
            ? { items: sel, fulfillment: "pickup", branch_id: draft?.branch_id }
            : { items: sel, fulfillment: "delivery", lat: coords!.lat, lng: coords!.lng, address: draft?.address ?? "" },
      }),
    enabled: hydrated && sel.length > 0 && (f === "pickup" ? !!chosen : !!coords),
    placeholderData: keepPreviousData,
    retry: false,
  });
  const qd = quote.data && quote.data.fulfillment === f ? quote.data : undefined;
  const qErr = quote.error instanceof ClientApiError ? quote.error : quote.error ? new ClientApiError(0, "network_error", "") : null;

  const units = sel.reduce((s, x) => s + x.qty, 0);
  const threshold = qd?.free_delivery_threshold ?? settings?.free_delivery_threshold ?? 0;
  const progress = f === "delivery" && qd && qd.delivery_fee > 0 && threshold > 0 ? { left: threshold - qd.subtotal, ratio: qd.subtotal / threshold } : null;

  const changeF = (v: F) => setDraft({ fulfillment: v });

  async function useMyLocation() {
    setGeoMsg(t("locating"));
    const r = await locate();
    if (r.ok) {
      setDraft({ lat: r.lat, lng: r.lng, address_id: undefined });
      setGeoMsg(null);
    } else setGeoMsg(r.reason === "denied" ? t("locateDenied") : t("locateUnavailable"));
  }

  function next() {
    if (!draft) return;
    const e: typeof errors = {};
    if (f === "pickup" && !chosen) e.branch = t("chooseBranch");
    if (f === "delivery") {
      if (!coords) e.pin = t("pinRequired");
      if (!(draft.address ?? "").trim()) e.address = t("addressRequired");
    }
    if (draft.other_recipient) {
      if (!(draft.recipient_name ?? "").trim()) e.name = t("nameRequired");
      if (!isValidPhone(draft.recipient_phone ?? "")) e.phone = t("phoneInvalid");
    }
    setErrors(e);
    if (Object.keys(e).length) {
      focusFirstError();
      return;
    }
    // Yetkazishda manzil koordinatasi qoralamaga qotiriladi (sayt cookie’sidan kelgan bo‘lsa ham).
    if (f === "delivery" && coords) setDraft({ lat: coords.lat, lng: coords.lng });
    router.push("/rasmiylashtirish/tolov");
  }

  if (!hydrated || sel.length === 0) return <div className="skeleton mt-8 h-[420px] rounded-[22px]" aria-busy />;

  const rows = [
    { label: tcart("goods", { count: units }), value: qd ? formatPrice(qd.subtotal, locale) : "…" },
    f === "pickup"
      ? { label: t("pickup"), value: t("free") }
      : { label: t("delivery"), value: qd ? (qd.delivery_fee === 0 ? t("free") : formatPrice(qd.delivery_fee, locale)) : "…" },
  ];
  const shortages = qErr?.code === "insufficient_stock" ? ((qErr.details?.items as Shortage[] | undefined) ?? []) : [];

  const pins =
    f === "pickup"
      ? filtered.slice(0, 30).map((b) => ({
          id: b.id,
          lat: b.lat,
          lng: b.lng,
          // Tanlab bo‘lmaydigan filial belgisida sababi ham ko‘rinadi
          label: b.missing > 0 ? `${shortBranchName(b.name)} · ${t("missing", { count: b.missing })}` : shortBranchName(b.name),
          active: b.id === chosen?.id,
          muted: b.missing > 0,
        }))
      : coords
        ? [
            { id: "dest", lat: coords.lat, lng: coords.lng, label: t("pinLabel"), active: true, kind: "home" as const },
            ...(qd ? [{ id: "branch", lat: qd.branch.lat, lng: qd.branch.lng, label: shortBranchName(qd.branch.name) }] : []),
          ]
        : [];

  return (
    <div className="grid grid-cols-1 gap-8 desk:grid-cols-[minmax(0,1fr)_380px] desk:gap-10">
      <div className="min-w-0">
        <h1 className="text-[22px] font-bold tab:text-[26px] desk:text-[30px]">{t("methodTitle")}</h1>
        <Segment<F>
          value={f}
          onChange={changeF}
          label={t("methodAria")}
          size="lg"
          className="mt-5 max-w-[420px]"
          testId="checkout-fulfillment"
          items={[
            { value: "delivery", label: t("delivery") },
            { value: "pickup", label: t("pickup") },
          ]}
        />

        {f === "pickup" ? (
          <>
            {rxProducts.length > 0 && (
              <p className="mt-5 flex gap-3 rounded-[14px] bg-danger-t p-4 text-[13px] leading-[18px]" data-testid="rx-note">
                <Icon name="rx" size={22} className="shrink-0 text-danger" />
                {t("rxPickupNote", { names: rxProducts.map((p) => productName(p, locale)).join(", ") })}
              </p>
            )}
            <div className="mt-8 flex flex-wrap items-baseline justify-between gap-x-4 gap-y-1">
              <h2 className="text-xl font-bold">{t("chooseBranchTitle")}</h2>
              <p className="text-xs text-ink2">{t("onlyFull")}</p>
            </div>
            <div className="relative mt-4 hidden h-[260px] overflow-hidden rounded-[22px] bg-map tab:block desk:h-[300px]" data-testid="branch-map">
              <MapBox
                pins={pins}
                label={t("mapBranches")}
                focus={focusB ? [focusB.lat, focusB.lng] : undefined}
                focusNear={4}
                onPinClick={(id) => chooseBranch(Number(id), true)}
                labelActive
              />
            </div>
            <label className="mt-4 flex h-11 items-center gap-2.5 rounded-xl border border-line2 px-3.5 focus-within:border-primary-d tab:h-[46px]">
              <Icon name="search" size={18} className="shrink-0 text-ink2" />
              <input
                type="search"
                value={q}
                onChange={(e) => setQ(e.target.value)}
                placeholder={t("branchSearch")}
                aria-label={t("branchSearch")}
                className="h-full min-w-0 flex-1 bg-transparent text-sm outline-none placeholder:text-ink3"
              />
            </label>
            {errors.branch && (
              <p className="mt-2 text-xs text-danger" data-error tabIndex={-1}>
                {errors.branch}
              </p>
            )}
            <div role="radiogroup" aria-label={t("chooseBranchTitle")} className="mt-3 flex flex-col gap-2.5" data-testid="branch-options">
              {!availReady &&
                Array.from({ length: 3 }, (_, i) => <div key={i} className="skeleton h-[92px] rounded-[18px] tab:h-[110px]" aria-hidden />)}
              {availReady && filtered.length === 0 && <p className="rounded-2xl bg-neutral p-5 text-center text-sm text-ink2">{t("noBranches")}</p>}
              {filtered.slice(0, limit).map((b, i) => {
                const on = chosen?.id === b.id;
                const off = b.missing > 0;
                return (
                  <label
                    key={b.id}
                    className={cn(
                      "flex cursor-pointer gap-3 rounded-[18px] border px-3.5 py-3 has-[:focus-visible]:outline has-[:focus-visible]:outline-2 has-[:focus-visible]:outline-primary-d tab:p-5",
                      on ? "border-primary bg-soft" : "border-line bg-white",
                      off && "cursor-not-allowed",
                    )}
                  >
                    <input
                      type="radio"
                      name="branch"
                      value={b.id}
                      checked={on}
                      disabled={off}
                      onChange={() => chooseBranch(b.id)}
                      className="sr-only"
                    />
                    <RadioDot on={on} disabled={off} />
                    <span className="min-w-0 flex-1">
                      <span className="flex items-start justify-between gap-3">
                        <span className={cn("flex flex-wrap items-center gap-2 text-[15px] font-bold tab:text-base", off && "text-ink3")}>
                          {shortBranchName(b.name)}
                          {i === 0 && !off && b.distance_km !== undefined && (
                            <span className="rounded-md bg-white px-2 py-0.5 text-[11px] font-bold text-primary-d">{t("nearest")}</span>
                          )}
                        </span>
                        {b.distance_km !== undefined && <span className={cn("shrink-0 text-sm font-bold", off && "text-ink3")}>{formatKm(b.distance_km, locale)}</span>}
                      </span>
                      <span className={cn("mt-1 block truncate text-[13px]", off ? "text-ink3" : "text-ink2")}>{b.address}</span>
                      <span className="mt-1.5 flex flex-wrap gap-x-4 gap-y-1 text-[13px] tab:mt-2">
                        <span className={cn("flex items-center gap-1.5", off ? "text-ink3" : "text-primary-d")}>
                          <Icon name="clock" size={14} />
                          {b.is_24_7 ? t("open247") : t("open")}
                        </span>
                        {off ? (
                          <span className="text-danger">{t("missing", { count: b.missing })}</span>
                        ) : (
                          <span>{t("readyIn", { minutes: settings?.prep_minutes ?? 10 })}</span>
                        )}
                      </span>
                    </span>
                  </label>
                );
              })}
              {filtered.length > limit && (
                <Button kind="outline" className="self-center" onClick={() => setLimit((l) => l + 10)}>
                  {t("moreBranches", { count: filtered.length - limit })}
                </Button>
              )}
            </div>
            {chosen && (
              <div className="mt-5 rounded-[18px] bg-neutral p-4 tab:p-5" data-testid="chosen-branch">
                <p className="text-[17px] font-bold">{shortBranchName(chosen.name)}</p>
                <p className="mt-1 text-[13px] text-ink2">{chosen.address}</p>
                <p className="mt-3 flex flex-wrap gap-x-6 gap-y-2 text-[13px]">
                  <span className="flex items-center gap-2">
                    <Icon name="clock" size={16} className="text-primary-d" />
                    {chosen.is_24_7 ? t("open247") : t("open")}
                  </span>
                  <span className="flex items-center gap-2">
                    <Icon name="box" size={16} className="text-primary-d" />
                    {t("holdHours", { hours: qd?.pickup_hold_hours ?? settings?.pickup_hold_hours ?? 24 })}
                  </span>
                </p>
              </div>
            )}
          </>
        ) : (
          <>
            <h2 className="mt-8 text-xl font-bold">{t("addressTitle")}</h2>
            {addresses.data && addresses.data.items.length > 0 && (
              <div className="mt-4 flex flex-wrap gap-2" role="group" aria-label={t("savedAddresses")}>
                {addresses.data.items.map((a) => (
                  <button
                    key={a.id}
                    type="button"
                    aria-pressed={draft?.address_id === a.id}
                    disabled={!a.in_zone}
                    onClick={() =>
                      setDraft({
                        address_id: a.id,
                        address: a.address,
                        lat: a.lat,
                        lng: a.lng,
                        apartment: a.apartment,
                        entrance: a.entrance,
                        floor: a.floor,
                        intercom: a.intercom,
                        courier_comment: a.comment,
                      })
                    }
                    className={cn(
                      "tap-44 relative flex min-h-9 items-center gap-2 rounded-full border px-4 text-[13px] disabled:opacity-50",
                      draft?.address_id === a.id ? "border-ink bg-ink text-white" : "border-line2 hover:border-ink3",
                    )}
                  >
                    <Icon name="pin" size={14} />
                    {["home", "work", "other"].includes(a.label) ? tacc(`label_${a.label}`) : a.label || a.address}
                  </button>
                ))}
              </div>
            )}
            <Field
              className="mt-4"
              icon="pin"
              ref={addressRef}
              label={<span className="sr-only">{t("addressTitle")}</span>}
              placeholder={t("addressPlaceholder")}
              value={draft?.address ?? ""}
              onChange={(e) => {
                setDraft({ address: e.target.value, address_id: undefined });
                setErrors((x) => ({ ...x, address: undefined }));
              }}
              error={errors.address}
              autoComplete="street-address"
              data-testid="address-input"
            />
            <div className="relative mt-4 h-[220px] overflow-hidden rounded-[22px] bg-map tab:h-[260px] desk:h-[300px]">
              <MapBox
                pins={pins}
                label={t("mapAddress")}
                focus={coords ? [coords.lat, coords.lng] : undefined}
                onPick={(lat, lng) => {
                  setDraft({ lat, lng, address_id: undefined });
                  setErrors((x) => ({ ...x, pin: undefined }));
                }}
              />
              <p className="pointer-events-none absolute bottom-7 left-3 right-14 z-[500] rounded-lg bg-white/90 px-3 py-1.5 text-xs text-ink2 shadow-sm">
                {coords ? t("pinMove") : t("pinSet")}
              </p>
            </div>
            <div className="mt-2 flex flex-wrap items-center gap-x-4">
              <button type="button" onClick={useMyLocation} className="flex min-h-11 items-center gap-2 text-[13px] font-semibold text-primary-d">
                <Icon name="locate" size={16} />
                {t("myLocation")}
              </button>
              {geoMsg && <span className="text-xs text-ink2">{geoMsg}</span>}
              {errors.pin && (
                <span className="text-xs text-danger" data-error tabIndex={-1}>
                  {errors.pin}
                </span>
              )}
            </div>
            <div className="mt-4 grid grid-cols-2 gap-3.5 desk:grid-cols-4">
              <Field label={t("apartment")} placeholder={t("apartmentPh")} value={draft?.apartment ?? ""} onChange={(e) => setDraft({ apartment: e.target.value })} maxLength={20} />
              <Field label={t("entrance")} placeholder="2" value={draft?.entrance ?? ""} onChange={(e) => setDraft({ entrance: e.target.value })} maxLength={10} />
              <Field label={t("floor")} placeholder="7" value={draft?.floor ?? ""} onChange={(e) => setDraft({ floor: e.target.value })} maxLength={10} />
              <Field label={t("intercom")} placeholder="45K" value={draft?.intercom ?? ""} onChange={(e) => setDraft({ intercom: e.target.value })} maxLength={20} />
            </div>
            <Field
              className="mt-4"
              multiline
              label={t("comment")}
              placeholder={t("commentPh")}
              value={draft?.courier_comment ?? ""}
              onChange={(e) => setDraft({ courier_comment: e.target.value })}
              maxLength={300}
            />
            {qd && (
              <div className="mt-6 rounded-2xl bg-soft p-5" data-testid="delivery-info">
                <p className="flex items-center gap-2.5 text-sm font-bold">
                  <Icon name="pin" size={18} className="shrink-0 text-primary-d" />
                  {t("collectsKm", { place: shortBranchName(qd.branch.name), km: formatKm(qd.distance_km, locale) })}
                </p>
                <p className="mt-3 flex items-center gap-2.5 text-[13px]">
                  <Icon name="clock" size={18} className="shrink-0" />
                  {t("eta", { minutes: qd.eta_minutes })}
                </p>
                <p className="mt-2.5 flex items-start gap-2.5 text-[13px]">
                  <Icon name="scooter" size={18} className="shrink-0" />
                  {t("feeLine", { fee: formatPrice(settings?.delivery_fee ?? qd.delivery_fee, locale), threshold: formatPrice(qd.free_delivery_threshold, locale) })}
                </p>
              </div>
            )}
          </>
        )}

        {qErr && qErr.code === "delivery_out_of_zone" && (
          <ProblemCard
            className="mt-6"
            kind="danger"
            title={t("outOfZoneTitle")}
            text={t("outOfZoneText")}
            testId="out-of-zone"
            actions={[
              { label: t("toPickup"), onClick: () => changeF("pickup"), kind: "primary" },
              { label: t("otherAddress"), onClick: () => addressRef.current?.focus() },
            ]}
          />
        )}
        {qErr && (qErr.code === "rx_delivery_not_allowed" || qErr.code === "cold_chain_pickup_only") && (
          <ProblemCard
            className="mt-6"
            kind={qErr.code === "cold_chain_pickup_only" ? "cold" : "danger"}
            title={qErr.code === "rx_delivery_not_allowed" ? tcart("rxTitle") : te("cold_chain_pickup_only")}
            text={
              qErr.code === "rx_delivery_not_allowed"
                ? tcart("rxText", { names: rxProducts.map((p) => productName(p, locale)).join(", ") || "—" })
                : undefined
            }
            testId="delivery-blocked"
            actions={[{ label: tcart("choosePickup"), onClick: () => changeF("pickup"), kind: "primary" }]}
          />
        )}
        {shortages.length > 0 && (
          <ProblemCard
            className="mt-6"
            kind="danger"
            title={tcart("shortTitle", { name: shortages.map((s) => s.name).join(", ") })}
            text={tcart("shortText")}
            actions={[{ label: t("backToCart"), onClick: () => router.push("/savat") }]}
          />
        )}
        {qErr && !["delivery_out_of_zone", "rx_delivery_not_allowed", "cold_chain_pickup_only", "insufficient_stock"].includes(qErr.code) && (
          <ProblemCard
            className="mt-6"
            kind={qErr.code === "network_error" ? "net" : "danger"}
            title={errorText(te, qErr)}
            actions={[{ label: t("retry"), onClick: () => quote.refetch() }]}
          />
        )}

        <Recipient
          meName={me.data?.name ?? ""}
          mePhone={me.data?.phone ?? ""}
          other={!!draft?.other_recipient}
          name={draft?.recipient_name ?? ""}
          phone={draft?.recipient_phone ?? ""}
          errors={errors}
          onChange={(p) => {
            setDraft({
              ...(p.other !== undefined ? { other_recipient: p.other } : {}),
              ...(p.name !== undefined ? { recipient_name: p.name } : {}),
              ...(p.phone !== undefined ? { recipient_phone: p.phone } : {}),
            });
            setErrors((e) => ({ ...e, name: undefined, phone: undefined }));
          }}
        />
      </div>

      <div className="desk:sticky desk:top-6 desk:self-start">
        <SummaryBox
          rows={rows}
          total={qd?.total ?? null}
          button={t("toPayment")}
          onSubmit={next}
          disabled={!qd || !!qErr || quote.isFetching}
          progress={progress}
          note={f === "pickup" ? (rxProducts.length ? t("rxNote") : t("pickupNote", { hours: qd?.pickup_hold_hours ?? 24 })) : t("deliveryNote")}
        />
      </div>
    </div>
  );
}

export function CheckoutSteps({ active }: { active: number }) {
  return <StepsBar active={active} />;
}
