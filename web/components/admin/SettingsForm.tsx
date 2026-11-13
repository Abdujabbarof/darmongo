"use client";

import { useQueryClient } from "@tanstack/react-query";
import { useTranslations } from "next-intl";
import { useState, type FormEvent } from "react";
import type { Settings } from "@/lib/api/admin-types";
import { groupThousands } from "@/lib/format";
import { Button } from "@/components/ui/Button";
import { Field } from "@/components/ui/Controls";
import { Toggle } from "@/components/account/Settings";
import { adminSend, useErrorText } from "./hooks";
import { PageHead } from "./PageHead";
import { Card } from "./ui";

type Num = { key: string; kind: "money" | "int" | "decimal"; min?: number; max?: number };
type Group = { title: string; fields: Num[] };

/** admin.py a11 guruhlari — sozlama kalitlari backend `settings` jadvalidan. */
const GROUPS: Group[] = [
  {
    title: "grpDelivery",
    fields: [
      { key: "delivery_fee", kind: "money" },
      { key: "free_delivery_threshold", kind: "money" },
      { key: "prep_minutes", kind: "int" },
      { key: "courier_speed_kmh", kind: "int" },
      { key: "route_detour_factor", kind: "decimal" },
    ],
  },
  {
    title: "grpHold",
    fields: [
      { key: "reservation_ttl_minutes", kind: "int" },
      { key: "pickup_hold_hours", kind: "int" },
      { key: "courier_accept_seconds", kind: "int" },
    ],
  },
  {
    title: "grpAlerts",
    fields: [
      { key: "expiry_warning_days", kind: "int" },
      { key: "low_stock_units", kind: "int" },
    ],
  },
];
const RULES = ["rx_online_enabled", "cold_chain_delivery_enabled", "cash_on_delivery_enabled"] as const;
/** Avto-demo tezligi (backend `sim.go`): «Yig‘ilmoqda» — vaqtning 1/3 qismida, «Tayyor» — to‘liq vaqtda; kuryer yo‘li — «Yo‘lda» dan
 *  «Yetkazildi» gacha. A11 dizaynida yo‘q — foydalanuvchi qarori (jurnal §22). Backend chegarani tekshirmaydi — 5–3600 shu yerda. */
const DEMO: Group = {
  title: "grpDemo",
  fields: [
    { key: "demo_ready_seconds", kind: "int", min: 5, max: 3600 },
    { key: "demo_travel_seconds", kind: "int", min: 5, max: 3600 },
  ],
};

const show = (v: string, kind: Num["kind"]) => (kind === "money" ? groupThousands(Number(v) || 0) : kind === "decimal" ? v.replace(".", ",") : v);

/** A11 — sozlamalar (GET/PUT /admin/settings, faqat Super Admin): faqat o‘zgargan kalitlar yuboriladi, har biri audit jurnaliga yoziladi. */
export function SettingsForm({ initial }: { initial: Settings }) {
  const t = useTranslations("admin");
  const qc = useQueryClient();
  const errText = useErrorText();
  const [saved, setSaved] = useState<Settings>(initial);
  const all = [...GROUPS, DEMO].flatMap((g) => g.fields);
  const [vals, setVals] = useState<Record<string, string>>(() => Object.fromEntries(all.map((f) => [f.key, show(initial[f.key] ?? "", f.kind)])));
  const [rules, setRules] = useState<Record<string, boolean>>(() => Object.fromEntries(RULES.map((k) => [k, initial[k] === "true"])));
  const [errors, setErrors] = useState<Record<string, string>>({});
  const [msg, setMsg] = useState<{ ok: boolean; text: string } | null>(null);
  const [busy, setBusy] = useState(false);

  function parse(f: Num): number | null {
    const raw = vals[f.key].replace(/[\s ]/g, "").replace(",", ".");
    const n = Number(raw);
    if (raw === "" || !Number.isFinite(n) || n < 0) return null;
    if (f.kind !== "decimal" && !Number.isInteger(n)) return null;
    if (f.kind === "decimal" && n < 1) return null;
    if ((f.min !== undefined && n < f.min) || (f.max !== undefined && n > f.max)) return null;
    return n;
  }

  const invalid = (f: Num) =>
    f.min !== undefined && f.max !== undefined ? t("setRangeInvalid", { min: f.min, max: f.max }) : t(f.kind === "decimal" ? "setDecimalInvalid" : "setNumberInvalid");

  function hint(f: Num): string | undefined {
    if (f.key === "free_delivery_threshold") return t("set_free_hint");
    if (f.key === "demo_travel_seconds") return t("set_demo_travel_hint");
    if (f.key !== "demo_ready_seconds") return undefined;
    // Bekor qilish faqat «Qabul qilindi» holatida — «Yig‘ilmoqda» ga o‘tguncha (vaqtning 1/3 qismi); kiritilgan qiymatdan hisoblanadi
    const n = parse(f);
    return n === null ? t("set_demo_ready_hint_any") : t("set_demo_ready_hint", { cancel: Math.max(1, Math.round(n / 3)) });
  }

  async function submit(e: FormEvent) {
    e.preventDefault();
    setMsg(null);
    const er: Record<string, string> = {};
    const body: Record<string, number | boolean> = {};
    for (const f of all) {
      const n = parse(f);
      if (n === null) er[f.key] = invalid(f);
      else if (String(n) !== saved[f.key]) body[f.key] = n;
    }
    for (const k of RULES) if (String(rules[k]) !== saved[k]) body[k] = rules[k];
    setErrors(er);
    if (Object.keys(er).length) return;
    if (Object.keys(body).length === 0) {
      setMsg({ ok: true, text: t("noChanges") });
      return;
    }
    setBusy(true);
    try {
      const next = await adminSend<Settings>("/admin/settings", "PUT", body);
      setSaved(next);
      qc.setQueryData(["admin", "settings"], next);
      setMsg({ ok: true, text: t("savedN", { count: Object.keys(body).length }) });
    } catch (e2) {
      setMsg({ ok: false, text: errText(e2) });
    } finally {
      setBusy(false);
    }
  }

  return (
    <>
      <PageHead
        title={t("nav_settings")}
        sub={t("settingsSub")}
        actions={
          <Button type="submit" form="settings-form" size="sm" className="tab:min-h-9" disabled={busy} data-testid="settings-save">
            {t("save")}
          </Button>
        }
      />
      {msg && (
        <p role={msg.ok ? "status" : "alert"} className={msg.ok ? "mb-4 rounded-[14px] bg-soft px-4 py-3 text-[13px] font-semibold text-primary-d" : "mb-4 rounded-[14px] bg-danger-t px-4 py-3 text-[13px] text-danger"} data-testid="settings-msg">
          {msg.text}
        </p>
      )}
      <form id="settings-form" onSubmit={submit} noValidate className="columns-1 gap-4 desk:columns-2" data-testid="admin-settings">
        {GROUPS.map((g) => numCard(g))}
        <Card title={t("grpRules")} className="mb-4 break-inside-avoid">
          <div className="flex flex-col gap-2 px-2.5 pt-1">
            {RULES.map((k) => (
              <div key={k} className="flex items-start justify-between gap-3">
                <div className="min-w-0 pt-2">
                  <p className="text-sm font-semibold">{t(`set_${k}`)}</p>
                  <p id={`d-${k}`} className="mt-0.5 text-xs leading-4 text-ink2">
                    {t(`set_${k}_sub`)}
                  </p>
                </div>
                <Toggle
                  on={rules[k]}
                  onChange={(v) => {
                    setRules((r) => ({ ...r, [k]: v }));
                    setMsg(null);
                  }}
                  label={t(`set_${k}`)}
                  describedBy={`d-${k}`}
                  testId={`set-${k}`}
                />
              </div>
            ))}
          </div>
        </Card>
        {numCard(DEMO, t("grpDemo_note"), "settings-demo")}
      </form>
    </>
  );

  function numCard(g: Group, note?: string, testId?: string) {
    return (
      <Card key={g.title} title={t(g.title)} className="mb-4 break-inside-avoid" testId={testId}>
        {note && <p className="px-2.5 text-xs leading-4 text-ink2">{note}</p>}
        <div className="flex flex-col gap-4 px-2.5 pt-2">
          {g.fields.map((f) => (
            <Field
              key={f.key}
              label={t(`set_${f.key}`)}
              inputMode={f.kind === "decimal" ? "decimal" : "numeric"}
              value={vals[f.key]}
              onChange={(e) => {
                setVals((v) => ({ ...v, [f.key]: e.target.value }));
                setErrors((x) => ({ ...x, [f.key]: "" }));
                setMsg(null);
              }}
              error={errors[f.key] || null}
              hint={hint(f)}
              data-testid={`set-${f.key}`}
            />
          ))}
        </div>
      </Card>
    );
  }
}
