"use client";

import { useQuery } from "@tanstack/react-query";
import { useLocale, useTranslations } from "next-intl";
import { useState, type FormEvent } from "react";
import { Link, useRouter } from "@/i18n/navigation";
import { apiFetch, ClientApiError } from "@/lib/api/client";
import type { Address, GeoCheck } from "@/lib/api/types";
import { cn } from "@/lib/cn";
import { formatKm, shortBranchName } from "@/lib/format";
import { locate } from "@/lib/geo";
import { Map } from "@/components/site/Map";
import { Button, buttonClass } from "@/components/ui/Button";
import { Checkbox, Field } from "@/components/ui/Controls";
import { Dialog } from "@/components/ui/Dialog";
import { Icon } from "@/components/ui/Icon";

export const LABELS = ["home", "work", "other"] as const;
export type Label = (typeof LABELS)[number];

/** «45-xonadon, 2-podyezd, 7-qavat, domofon 45K». */
export function useAddressExtra() {
  const t = useTranslations("account");
  return (a: Pick<Address, "apartment" | "entrance" | "floor" | "intercom">) =>
    [
      a.apartment && t("apartmentN", { n: a.apartment }),
      a.entrance && t("entrance", { n: a.entrance }),
      a.floor && t("floor", { n: a.floor }),
      a.intercom && t("intercomN", { n: a.intercom }),
    ]
      .filter(Boolean)
      .join(", ");
}

/** S22b — saqlangan manzillar: asosiy belgisi, tahrirlash, o‘chirish (tasdiq bilan). */
export function AddressList({ items }: { items: Address[] }) {
  const t = useTranslations("account");
  const router = useRouter();
  const extra = useAddressExtra();
  const [del, setDel] = useState<Address | null>(null);
  const [busy, setBusy] = useState(false);
  const [err, setErr] = useState(false);

  async function remove() {
    if (!del) return;
    setBusy(true);
    setErr(false);
    try {
      await apiFetch(`/me/addresses/${del.id}`, { method: "DELETE" });
      setDel(null);
      router.refresh();
    } catch {
      setErr(true);
    } finally {
      setBusy(false);
    }
  }

  return (
    <>
      <ul className="flex flex-col gap-3.5" data-testid="address-list">
        {items.map((a) => (
          <li
            key={a.id}
            className={cn("flex gap-4 rounded-[22px] border bg-white p-5", a.is_default ? "border-[1.6px] border-primary" : "border-line")}
            data-testid="address-card"
          >
            <span aria-hidden className="flex size-10 shrink-0 items-center justify-center rounded-full bg-soft text-primary-d">
              <Icon name="pin" size={18} />
            </span>
            <div className="min-w-0 flex-1">
              <p className="flex flex-wrap items-center gap-2.5">
                <span className="text-[17px] font-semibold">{t(`label_${(LABELS as readonly string[]).includes(a.label) ? a.label : "other"}`)}</span>
                {a.is_default && <span className="rounded-md bg-soft px-2 py-0.5 text-[11px] font-bold text-primary-d">{t("default")}</span>}
                {!a.in_zone && <span className="rounded-md bg-danger-t px-2 py-0.5 text-[11px] font-bold text-danger">{t("outOfZone")}</span>}
              </p>
              <p className="mt-1.5 text-sm">{a.address}</p>
              {extra(a) && <p className="mt-1 text-[13px] text-ink3">{extra(a)}</p>}
              <div className="mt-2 flex gap-6 text-[13px]">
                <Link href={`/profil/manzillar/${a.id}`} className="flex min-h-11 items-center font-semibold text-primary-d hover:underline tab:min-h-8">
                  {t("edit")}
                </Link>
                <button type="button" onClick={() => setDel(a)} className="flex min-h-11 items-center text-danger hover:underline tab:min-h-8" data-testid="address-delete">
                  {t("delete")}
                </button>
              </div>
            </div>
          </li>
        ))}
      </ul>
      <Dialog open={!!del} onClose={() => setDel(null)} labelledBy="del-title" width={480}>
        <h2 id="del-title" className="text-[22px] font-extrabold leading-7">
          {t("deleteTitle")}
        </h2>
        <p className="mt-2 text-sm text-ink2">{del?.address}</p>
        {err && (
          <p role="alert" className="mt-3 text-[13px] text-danger">
            {t("saveFailed")}
          </p>
        )}
        <div className="mt-5 flex flex-col gap-3 tab:flex-row">
          <Button kind="danger" size="lg" className="flex-1" onClick={remove} disabled={busy} data-testid="address-delete-confirm">
            {t("deleteYes")}
          </Button>
          <Button kind="outline" size="lg" className="flex-1" onClick={() => setDel(null)}>
            {t("back")}
          </Button>
        </div>
      </Dialog>
    </>
  );
}

/**
 * S22c — yangi manzil / tahrirlash: manzil matni, xaritada pin (bosish yoki «Joylashuvim») → GET /geo/check,
 * nomi (Uy / Ish / Boshqa), xonadon, podyezd, qavat, domofon, «Asosiy manzil». POST yoki PATCH /me/addresses.
 */
export function AddressForm({ initial, first }: { initial?: Address; first?: boolean }) {
  const t = useTranslations("account");
  const locale = useLocale();
  const router = useRouter();
  const [address, setAddress] = useState(initial?.address ?? "");
  const [coords, setCoords] = useState<{ lat: number; lng: number } | null>(initial ? { lat: initial.lat, lng: initial.lng } : null);
  const [label, setLabel] = useState<Label>((LABELS as readonly string[]).includes(initial?.label ?? "") ? (initial!.label as Label) : "home");
  const [f, setF] = useState({ apartment: initial?.apartment ?? "", entrance: initial?.entrance ?? "", floor: initial?.floor ?? "", intercom: initial?.intercom ?? "" });
  const [isDefault, setIsDefault] = useState(initial ? initial.is_default : true);
  const [errors, setErrors] = useState<{ address?: string; pin?: string; form?: string }>({});
  const [geoMsg, setGeoMsg] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  const geo = useQuery({
    queryKey: ["geo-check", coords?.lat, coords?.lng],
    queryFn: () => apiFetch<GeoCheck>(`/geo/check?lat=${coords!.lat}&lng=${coords!.lng}`),
    enabled: !!coords,
  });

  async function myLocation() {
    setGeoMsg(t("locating"));
    const r = await locate();
    if (r.ok) {
      setCoords({ lat: r.lat, lng: r.lng });
      setErrors((e) => ({ ...e, pin: undefined }));
      setGeoMsg(null);
    } else setGeoMsg(r.reason === "denied" ? t("locateDenied") : t("locateUnavailable"));
  }

  async function save(e: FormEvent) {
    e.preventDefault();
    const errs: typeof errors = {};
    if (!address.trim()) errs.address = t("addressRequired");
    if (!coords) errs.pin = t("pinRequired");
    setErrors(errs);
    if (Object.keys(errs).length) {
      document.querySelector<HTMLElement>("[aria-invalid=true], [data-error]")?.focus();
      return;
    }
    setBusy(true);
    const body = { label, address: address.trim(), lat: coords!.lat, lng: coords!.lng, ...f, is_default: isDefault };
    try {
      await apiFetch(initial ? `/me/addresses/${initial.id}` : "/me/addresses", { method: initial ? "PATCH" : "POST", json: body });
      router.push("/profil/manzillar");
      router.refresh();
    } catch (err) {
      setBusy(false);
      setErrors({ form: err instanceof ClientApiError && err.code === "limit_reached" ? t("limitReached") : t("saveFailed") });
    }
  }

  const g = geo.data;
  return (
    <form onSubmit={save} noValidate data-testid="address-form">
      <Field
        icon="search"
        label={<span className="sr-only">{t("addressLabel")}</span>}
        placeholder={t("addressPlaceholder")}
        value={address}
        onChange={(e) => {
          setAddress(e.target.value);
          setErrors((x) => ({ ...x, address: undefined }));
        }}
        error={errors.address}
        autoComplete="street-address"
        maxLength={200}
        data-testid="address-text"
      />
      <div className="relative mt-3.5 h-[220px] overflow-hidden rounded-[22px] bg-map tab:h-[300px]">
        <Map
          pins={coords ? [{ id: "pin", lat: coords.lat, lng: coords.lng, label: t("here"), active: true, kind: "home" as const }] : []}
          label={t("mapLabel")}
          focus={coords ? [coords.lat, coords.lng] : undefined}
          onPick={(lat, lng) => {
            setCoords({ lat, lng });
            setErrors((x) => ({ ...x, pin: undefined }));
          }}
        />
        <div className="pointer-events-none absolute inset-x-3 bottom-3 z-[500] flex flex-col items-start gap-1.5">
          <button type="button" onClick={myLocation} className={buttonClass("outline", "sm", "pointer-events-auto shadow-sm tab:w-[200px]")}>
            <Icon name="locate" size={16} />
            {t("myLocation")}
          </button>
          <span className="rounded-md bg-white/85 px-1.5 text-[11px] text-ink3">{coords ? t("pinMove") : t("pinSet")}</span>
        </div>
      </div>
      {(geoMsg || errors.pin) && (
        <p className={cn("mt-2 text-xs", errors.pin ? "text-danger" : "text-ink2")} data-error={errors.pin ? true : undefined} tabIndex={errors.pin ? -1 : undefined}>
          {errors.pin ?? geoMsg}
        </p>
      )}
      {g && (
        <p
          className={cn("mt-4 flex items-start gap-3 rounded-[14px] px-5 py-3.5 text-[13px] font-medium", g.in_zone ? "bg-soft" : "bg-danger-t")}
          role="status"
          data-testid="zone-status"
        >
          <Icon name={g.in_zone ? "check" : "alert"} size={16} strokeWidth={2} className={cn("mt-0.5 shrink-0", g.in_zone ? "text-primary-d" : "text-danger")} />
          {g.in_zone && g.nearest_branch
            ? t("inZone", { branch: shortBranchName(g.nearest_branch.name), km: formatKm(g.nearest_branch.distance_km ?? 0, locale) })
            : t("notInZone")}
        </p>
      )}

      <p className="mt-6 text-[13px] font-semibold text-ink2" id="label-title">
        {t("addressName")}
      </p>
      <div role="radiogroup" aria-labelledby="label-title" className="mt-2.5 flex flex-wrap gap-2">
        {LABELS.map((l) => (
          <label
            key={l}
            className={cn(
              "flex h-11 cursor-pointer items-center rounded-full border px-4 text-[13px] has-[:focus-visible]:outline has-[:focus-visible]:outline-2 has-[:focus-visible]:outline-primary-d tab:h-9",
              l === label ? "border-ink bg-ink font-bold text-white" : "border-line2 hover:border-ink3",
            )}
          >
            <input type="radio" name="label" value={l} checked={l === label} onChange={() => setLabel(l)} className="sr-only" />
            {t(`label_${l}`)}
          </label>
        ))}
      </div>

      <div className="mt-6 grid grid-cols-2 gap-3.5 desk:grid-cols-4">
        <Field label={t("apartment")} placeholder="45" value={f.apartment} onChange={(e) => setF({ ...f, apartment: e.target.value })} maxLength={20} />
        <Field label={t("entranceL")} placeholder="2" value={f.entrance} onChange={(e) => setF({ ...f, entrance: e.target.value })} maxLength={10} />
        <Field label={t("floorL")} placeholder="7" value={f.floor} onChange={(e) => setF({ ...f, floor: e.target.value })} maxLength={10} />
        <Field label={t("intercom")} placeholder="45K" value={f.intercom} onChange={(e) => setF({ ...f, intercom: e.target.value })} maxLength={20} />
      </div>
      <Checkbox checked={isDefault} onChange={setIsDefault} disabled={initial?.is_default || first} className="mt-4 text-sm text-ink2">
        {t("makeDefault")}
      </Checkbox>
      {errors.form && (
        <p role="alert" className="mt-3 text-[13px] text-danger">
          {errors.form}
        </p>
      )}
      <Button type="submit" size="lg" className="mt-5 w-full tab:w-[260px]" disabled={busy} data-testid="address-save">
        {t("saveAddress")}
      </Button>
    </form>
  );
}
