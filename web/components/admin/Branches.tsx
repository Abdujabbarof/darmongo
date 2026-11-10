"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useLocale, useTranslations } from "next-intl";
import { useMemo, useState, type FormEvent } from "react";
import type { AdminBranch, AdminBranchDetail, BranchStatus } from "@/lib/api/admin-types";
import type { Branch } from "@/lib/api/types";
import { branchBadge } from "@/lib/admin";
import { cn } from "@/lib/cn";
import { formatDate, formatPhone, groupThousands } from "@/lib/format";
import { Map } from "@/components/site/Map";
import { Button, buttonClass, type ButtonKind } from "@/components/ui/Button";
import { Field } from "@/components/ui/Controls";
import { Dialog } from "@/components/ui/Dialog";
import { Icon } from "@/components/ui/Icon";
import { Toggle } from "@/components/account/Settings";
import { adminSend, useActorLabel, useAdminQuery, useErrorText } from "./hooks";
import { PageHead } from "./PageHead";
import { Badge, Card, FilterChip, Table, TableState, Td, Th } from "./ui";

const STATUSES: BranchStatus[] = ["active", "closed_temp", "planned", "archived"];

/** «DarmonGo — Yunusobod (DG-01)» → «Yunusobod». */
function plainName(b: { code: string; name: string }) {
  return b.name
    .replace(/^DarmonGo\s*[—–-]\s*/, "")
    .replace(new RegExp(`\\s*\\(${b.code}\\)$`), "")
    .trim();
}

/** A05 — filiallar: holat bo‘yicha filtr, jadval (qoldiq, ochiq buyurtmalar) va xarita (GET /admin/branches). */
export function BranchesList() {
  const t = useTranslations("admin");
  const [status, setStatus] = useState<BranchStatus | "">("");
  const [focus, setFocus] = useState<number | null>(null);
  const q = useAdminQuery<{ items: AdminBranch[] }>(["branches"], "/admin/branches");
  const all = useMemo(() => q.data?.items ?? [], [q.data]);
  const count = (s: BranchStatus) => all.filter((b) => b.status === s).length;
  const rows = status ? all.filter((b) => b.status === status) : all;
  const sub = q.data
    ? [
        t("brSubActive", { count: count("active") }),
        count("closed_temp") ? t("brSubClosed", { count: count("closed_temp") }) : null,
        count("planned") ? t("brSubPlanned", { count: count("planned") }) : null,
      ]
        .filter(Boolean)
        .join(", ")
    : " ";
  const pins = rows.map((b) => ({ id: b.id, lat: b.lat, lng: b.lng, active: b.status === "active", label: focus === b.id ? `${b.code} ${plainName(b)}` : undefined }));

  return (
    <>
      <PageHead
        title={t("nav_branches")}
        sub={sub}
        actions={
          <Link href="/admin/filiallar/yangi" className={buttonClass("primary", "sm", "tab:min-h-9")} data-testid="branch-add">
            <Icon name="plus" size={16} />
            {t("branchAdd")}
          </Link>
        }
      />
      <div className="grid grid-cols-1 gap-4 xl:grid-cols-[minmax(0,62fr)_minmax(0,38fr)]">
        <Card className="pt-[18px]">
          <div className="no-scrollbar -mx-3 flex gap-2 overflow-x-auto px-[18px] pb-4">
            <FilterChip on={status === ""} onClick={() => setStatus("")} count={all.length}>
              {t("all")}
            </FilterChip>
            {STATUSES.map((s) => (
              <FilterChip key={s} on={status === s} onClick={() => setStatus(s)} count={count(s)} testId={`br-filter-${s}`}>
                {t(`br_${s}`)}
              </FilterChip>
            ))}
          </div>
          {!q.data ? (
            <TableState kind={q.isError ? "error" : "loading"} text={q.isError ? t("loadError") : t("loading")} onRetry={q.isError ? () => q.refetch() : undefined} retryLabel={t("retry")} />
          ) : rows.length === 0 ? (
            <TableState kind="empty" text={t("branchesEmpty")} />
          ) : (
            <Table testId="branches-table">
              <thead>
                <tr>
                  <Th className="max-desk:hidden">{t("colCode")}</Th>
                  <Th>{t("colBranch")}</Th>
                  <Th className="max-desk:hidden">{t("colDistrict")}</Th>
                  <Th>{t("colStatus")}</Th>
                  <Th align="right" className="max-desk:hidden">
                    {t("colStockUnits")}
                  </Th>
                  <Th align="right">{t("colOpenOrders")}</Th>
                </tr>
              </thead>
              <tbody>
                {rows.map((b) => (
                  <tr key={b.id} onMouseEnter={() => setFocus(b.id)} className="hover:bg-neutral/60" data-testid="admin-branch-row">
                    <Td className="text-[13px] text-ink3 max-desk:hidden">{b.code}</Td>
                    <Td className="min-w-[140px]">
                      <Link href={`/admin/filiallar/${b.id}`} className="font-semibold hover:text-primary-d hover:underline">
                        <span className="desk:hidden">{b.code} </span>
                        {plainName(b)}
                      </Link>
                    </Td>
                    <Td className="max-desk:hidden">{b.district}</Td>
                    <Td>
                      <Badge kind={branchBadge(b.status)}>{t(`br_${b.status}`)}</Badge>
                    </Td>
                    <Td align="right" className="whitespace-nowrap max-desk:hidden">
                      {groupThousands(b.stock_units)}
                    </Td>
                    <Td align="right">{b.open_orders}</Td>
                  </tr>
                ))}
              </tbody>
            </Table>
          )}
        </Card>
        <div className="relative h-[300px] overflow-hidden rounded-[20px] bg-map xl:sticky xl:top-6 xl:h-[560px]">
          <Map pins={pins} label={t("mapBranches")} />
        </div>
      </div>
    </>
  );
}

type BForm = { code: string; name: string; district: string; address: string; coords: string; phone: string; hours: string; is_24_7: boolean; planned: boolean };

/** BE-35: telefon bo‘sh yoki +998 va 9 raqam (backend normalizePhone bilan bir xil). */
const phoneOk = (v: string) => !v.trim() || /^(\+?998)?\d{9}$/.test(v.replace(/[\s()-]/g, ""));

function parseCoords(v: string): [number, number] | null {
  const m = v.match(/^\s*(-?\d+(?:\.\d+)?)\s*[,;\s]\s*(-?\d+(?:\.\d+)?)\s*$/);
  return m ? [Number(m[1]), Number(m[2])] : null;
}

const TRANSITION_KIND: Record<BranchStatus, ButtonKind> = { active: "primary", closed_temp: "outline", archived: "danger", planned: "outline" };

/** Holat o‘zgarishi tasdig‘i: sabab (ixtiyoriy) → PATCH /admin/branches/{id}/status. */
function StatusDialog({ id, to, onClose, onDone }: { id: number; to: BranchStatus | null; onClose: () => void; onDone: (warning?: string) => void }) {
  const t = useTranslations("admin");
  const errText = useErrorText();
  const [reason, setReason] = useState("");
  const [err, setErr] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  async function go() {
    if (!to) return;
    setBusy(true);
    setErr(null);
    try {
      const r = await adminSend<{ warning?: string }>(`/admin/branches/${id}/status`, "PATCH", { status: to, reason: reason.trim() });
      setReason("");
      onDone(r.warning);
    } catch (e) {
      setErr(errText(e));
    } finally {
      setBusy(false);
    }
  }
  return (
    <Dialog open={!!to} onClose={onClose} labelledBy="status-dlg-title" width={480}>
      <h2 id="status-dlg-title" className="pr-10 text-xl font-bold">
        {to ? t(`brAction_${to}`) : ""}
      </h2>
      <p className="mt-2 text-sm text-ink2">{to ? t(`brActionText_${to}`) : ""}</p>
      <Field className="mt-5" label={t("reason")} value={reason} onChange={(e) => setReason(e.target.value)} placeholder={t("brReasonPh")} data-autofocus data-testid="status-reason" />
      {err && (
        <p role="alert" className="mt-3 rounded-[14px] bg-danger-t px-4 py-3 text-[13px] text-danger" data-testid="status-error">
          {err}
        </p>
      )}
      <div className="mt-6 grid grid-cols-1 gap-3 tab:grid-cols-2">
        <Button kind="outline" onClick={onClose}>
          {t("cancel")}
        </Button>
        <Button kind={to ? TRANSITION_KIND[to] : "primary"} onClick={go} disabled={busy} data-testid="status-confirm">
          {t("confirm")}
        </Button>
      </div>
    </Dialog>
  );
}

/** A06 — filial kartasi: ma’lumot (POST/PATCH /admin/branches), xaritada joy, holat va uning tarixi. */
export function BranchForm({ detail }: { detail?: AdminBranchDetail }) {
  const t = useTranslations("admin");
  const locale = useLocale();
  const router = useRouter();
  const errText = useErrorText();
  const actor = useActorLabel();
  const b = detail?.branch;
  const [f, setF] = useState<BForm>({
    code: b?.code ?? "",
    name: b ? plainName(b) : "",
    district: b?.district ?? "",
    address: b?.address ?? "",
    coords: b ? `${b.lat}, ${b.lng}` : "",
    phone: b?.phone ? formatPhone(b.phone) : "",
    hours: b?.hours ?? "",
    is_24_7: b?.is_24_7 ?? true,
    planned: false,
  });
  const [errors, setErrors] = useState<Partial<Record<keyof BForm, string>>>({});
  const [msg, setMsg] = useState<{ ok: boolean; text: string } | null>(null);
  const [busy, setBusy] = useState(false);
  const [to, setTo] = useState<BranchStatus | null>(null);
  const [saved, setSaved] = useState<Branch | undefined>(undefined); // oxirgi saqlangan holat (sahifa yangilanguncha)
  const set = <K extends keyof BForm>(k: K, v: BForm[K]) => {
    setF((s) => ({ ...s, [k]: v }));
    setErrors((e) => ({ ...e, [k]: undefined }));
    setMsg(null);
  };
  const coords = parseCoords(f.coords);
  // Nom bazada «DarmonGo — Bodomzor» ko‘rinishida saqlanadi (sayt shu formatni kutadi); kod bilan yozilganlarida kod saqlanib qoladi.
  const withCode = !!b && b.name.trimEnd().endsWith(`(${b.code})`);
  const fullName = (code: string) => `DarmonGo — ${f.name.trim()}${withCode ? ` (${code})` : ""}`;

  async function submit(e: FormEvent) {
    e.preventDefault();
    const er: typeof errors = {};
    if (!f.name.trim()) er.name = t("required");
    if (!coords) er.coords = t("coordsInvalid");
    if (!phoneOk(f.phone)) er.phone = t("phoneInvalid");
    if (!f.is_24_7 && !f.hours.trim()) er.hours = t("hoursRequired");
    setErrors(er);
    if (Object.keys(er).length) return;
    setBusy(true);
    setMsg(null);
    try {
      if (!b) {
        const created = await adminSend<Branch>("/admin/branches", "POST", {
          code: f.code.trim() || undefined,
          name: fullName(""),
          district: f.district.trim(),
          address: f.address.trim(),
          lat: coords![0],
          lng: coords![1],
          is_24_7: f.is_24_7,
          phone: f.phone.trim(),
          hours: f.is_24_7 ? "" : f.hours.trim(),
          status: f.planned ? "planned" : "active",
        });
        router.push(`/admin/filiallar/${created.id}?created=1`);
        return;
      }
      const next: Record<string, unknown> = {
        code: f.code.trim() || b.code,
        name: fullName(f.code.trim() || b.code),
        district: f.district.trim(),
        address: f.address.trim(),
        is_24_7: f.is_24_7,
        phone: f.phone.replace(/[\s()-]/g, ""),
        hours: f.is_24_7 ? "" : f.hours.trim(),
      };
      const o = saved ?? b;
      const orig: Record<string, unknown> = { code: o.code, name: o.name, district: o.district, address: o.address, is_24_7: o.is_24_7, phone: o.phone ?? "", hours: o.hours ?? "" };
      // Faqat o‘zgargan maydonlar (audit jurnalida aynan nima o‘zgargani ko‘rinadi); koordinata — juft
      const body = Object.fromEntries(Object.entries(next).filter(([k, v]) => v !== orig[k]));
      if (coords![0] !== o.lat || coords![1] !== o.lng) Object.assign(body, { lat: coords![0], lng: coords![1] });
      if (Object.keys(body).length === 0) {
        setMsg({ ok: true, text: t("noChanges") });
        return;
      }
      setSaved(await adminSend<Branch>(`/admin/branches/${b.id}`, "PATCH", body));
      setMsg({ ok: true, text: t("saved") });
      router.refresh();
    } catch (e2) {
      setMsg({ ok: false, text: errText(e2) });
    } finally {
      setBusy(false);
    }
  }

  const pin = coords ? [{ id: "b", lat: coords[0], lng: coords[1], active: true, label: f.code || undefined }] : [];
  const history = detail?.status_history ?? [];

  return (
    <>
      <PageHead
        title={b ? `${b.code} ${plainName(b)}` : t("branchNew")}
        sub={b ? t("branchSub") : t("branchNewSub")}
        back={{ href: "/admin/filiallar", label: t("nav_branches") }}
        actions={
          <Button type="submit" form="branch-form" size="sm" className="tab:min-h-9" disabled={busy} data-testid="branch-save">
            {t("save")}
          </Button>
        }
      />
      <div className="grid grid-cols-1 gap-4 desk:grid-cols-[minmax(0,58fr)_minmax(0,42fr)]">
        <Card title={t("branchInfo")}>
          <form id="branch-form" onSubmit={submit} noValidate className="px-2.5 pt-2" data-testid="branch-form">
            <div className="grid grid-cols-1 gap-x-4 gap-y-[18px] tab:grid-cols-2">
              <Field label={t("colCode")} value={f.code} onChange={(e) => set("code", e.target.value.toUpperCase())} hint={b ? undefined : t("codeAuto")} data-testid="bf-code" />
              <Field label={t("colName")} value={f.name} onChange={(e) => set("name", e.target.value)} error={errors.name} data-testid="bf-name" />
              <Field label={t("colDistrict")} value={f.district} onChange={(e) => set("district", e.target.value)} data-testid="bf-district" />
              <Field label={t("coords")} value={f.coords} onChange={(e) => set("coords", e.target.value)} error={errors.coords} placeholder="41.3111, 69.2797" data-testid="bf-coords" />
              <Field
                label={t("phone")}
                type="tel"
                inputMode="tel"
                autoComplete="off"
                value={f.phone}
                onChange={(e) => set("phone", formatPhone(e.target.value))}
                error={errors.phone}
                placeholder="+998 71 200-00-01"
                data-testid="bf-phone"
              />
              <Field
                label={t("hoursLabel")}
                value={f.is_24_7 ? t("hours247") : f.hours}
                onChange={(e) => set("hours", e.target.value)}
                disabled={f.is_24_7}
                error={errors.hours}
                placeholder="08:00–22:00"
                hint={f.is_24_7 ? t("hours247Hint") : undefined}
                data-testid="bf-hours"
              />
              <Field className="tab:col-span-2" label={t("address")} value={f.address} onChange={(e) => set("address", e.target.value)} data-testid="bf-address" />
            </div>
            <div className="mt-4 flex items-start justify-between gap-3">
              <div className="pt-2">
                <p className="text-sm font-semibold">{t("open247")}</p>
                <p id="tg-247" className="mt-0.5 text-xs text-ink2">
                  {t("open247Sub")}
                </p>
              </div>
              <Toggle on={f.is_24_7} onChange={(v) => set("is_24_7", v)} label={t("open247")} describedBy="tg-247" testId="bf-247" />
            </div>
            {!b && (
              <div className="mt-2 flex items-start justify-between gap-3">
                <div className="pt-2">
                  <p className="text-sm font-semibold">{t("br_planned")}</p>
                  <p id="tg-planned" className="mt-0.5 text-xs text-ink2">
                    {t("plannedSub")}
                  </p>
                </div>
                <Toggle on={f.planned} onChange={(v) => set("planned", v)} label={t("br_planned")} describedBy="tg-planned" testId="bf-planned" />
              </div>
            )}
            <div className="relative mt-5 h-[220px] overflow-hidden rounded-2xl bg-map">
              <Map pins={pin} label={t("mapPick")} focus={coords ?? undefined} onPick={(lat, lng) => set("coords", `${lat.toFixed(5)}, ${lng.toFixed(5)}`)} />
            </div>
            <p className="mt-2 text-xs text-ink2">{t("mapPickHint")}</p>
            {msg && (
              <p role={msg.ok ? "status" : "alert"} className={cn("mt-4", msg.ok ? "text-[13px] font-semibold text-primary-d" : "rounded-[14px] bg-danger-t px-4 py-3 text-[13px] text-danger")} data-testid="branch-msg">
                {msg.text}
              </p>
            )}
          </form>
        </Card>

        {detail && b && (
          <Card title={t("colStatus")} className="self-start" testId="branch-status">
            <div className="flex flex-col gap-2.5 px-2.5 pt-2">
              <div>
                <Badge kind={branchBadge(b.status)} size={13} testId="branch-status-badge">
                  {t(`br_${b.status}`)}
                </Badge>
              </div>
              {detail.allowed_transitions.map((s) => (
                <Button
                  key={s}
                  kind={TRANSITION_KIND[s]}
                  className="mt-1 w-full"
                  disabled={s === "archived" && !detail.can_archive}
                  onClick={() => setTo(s)}
                  data-testid={`branch-to-${s}`}
                >
                  {t(`brAction_${s}`)}
                </Button>
              ))}
              {detail.allowed_transitions.includes("archived") && (
                <p className="text-xs leading-[17px] text-ink2" data-testid="archive-note">
                  {t("archiveNote", { orders: detail.open_orders, units: groupThousands(detail.stock_units) })}
                </p>
              )}
            </div>
            <div className="mt-5 border-t border-line px-2.5 pt-5">
              <h3 className="text-[15px] font-semibold">{t("statusHistory")}</h3>
              {history.length === 0 ? (
                <p className="mt-3 text-[13px] text-ink2">{t("statusHistoryEmpty")}</p>
              ) : (
                <ol className="mt-4" data-testid="status-history">
                  {history.map((h, i) => (
                    <li key={`${h.changed_at}-${i}`} className="relative flex gap-3 pb-5 last:pb-0">
                      {i < history.length - 1 && <span aria-hidden className="absolute left-[9px] top-5 h-[calc(100%-12px)] w-0.5 bg-line2" />}
                      <span aria-hidden className={cn("mt-0.5 size-5 shrink-0 rounded-full border-2", i === 0 ? "border-primary bg-primary" : "border-line2 bg-white")} />
                      <div className="min-w-0 flex-1">
                        <div className="flex flex-wrap items-baseline justify-between gap-x-3">
                          <p className={cn("text-sm", i === 0 && "font-semibold")}>{t(`br_${h.to}`)}</p>
                          <p className="text-xs text-ink2">{formatDate(h.changed_at, locale, { year: true, time: true })}</p>
                        </div>
                        <p className="text-xs text-ink2">
                          {actor(h.changed_by)}
                          {h.reason ? ` — ${h.reason}` : ""}
                        </p>
                      </div>
                    </li>
                  ))}
                </ol>
              )}
            </div>
          </Card>
        )}
      </div>
      {b && (
        <StatusDialog
          id={b.id}
          to={to}
          onClose={() => setTo(null)}
          onDone={(warning) => {
            setTo(null);
            setMsg(warning ? { ok: false, text: t("closedWarning") } : { ok: true, text: t("statusChanged") });
            router.refresh();
          }}
        />
      )}
    </>
  );
}
