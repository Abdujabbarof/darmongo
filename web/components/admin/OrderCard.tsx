"use client";

import { useQueryClient } from "@tanstack/react-query";
import { useLocale, useTranslations } from "next-intl";
import { useState, type FormEvent } from "react";
import type { AdminOrder, AdminOrderList } from "@/lib/api/admin-types";
import type { OrderStatus } from "@/lib/api/types";
import { branchLabel, orderStatusKey } from "@/lib/admin";
import { cn } from "@/lib/cn";
import { formatDate, formatPrice, formatTime, productName, relDay } from "@/lib/format";
import { Button, type ButtonKind } from "@/components/ui/Button";
import { Checkbox, Field } from "@/components/ui/Controls";
import { Dialog } from "@/components/ui/Dialog";
import { Icon } from "@/components/ui/Icon";
import { useAdminQuery, adminSend, useErrorText } from "./hooks";
import { OrderBadge } from "./Orders";
import { PageHead } from "./PageHead";
import { dmy } from "./Stock";
import { Card, Table, Td, Th } from "./ui";

type Step = { to: OrderStatus; label: string; kind: ButtonKind; code?: boolean };

/** Holatlar mashinasi (backend allowedTransitions) bo‘yicha xodim tugmalari. Bekor qilish — alohida. */
function steps(o: AdminOrder, t: (k: string) => string): Step[] {
  switch (o.status) {
    case "confirmed":
      return [{ to: "picking", label: t("actPicking"), kind: "primary" }];
    case "picking":
      return [{ to: "ready", label: t("actReady"), kind: "primary" }];
    case "ready":
      return o.fulfillment === "pickup"
        ? [{ to: "delivered", label: t("actHanded"), kind: "primary", code: true }]
        : [{ to: "in_transit", label: t("actCourier"), kind: "primary" }];
    case "in_transit":
      return [
        { to: "delivered", label: t("actDelivered"), kind: "primary", code: true },
        { to: "failed", label: t("actFailed"), kind: "outline" },
      ];
    case "failed":
      return [
        { to: "in_transit", label: t("actRetry"), kind: "primary" },
        { to: "returned", label: t("actReturned"), kind: "outline" },
      ];
    default:
      return [];
  }
}

const CANCELLABLE: OrderStatus[] = ["awaiting_payment", "confirmed", "picking", "ready"];

function CancelDialog({ open, onClose, onConfirm, busy, err }: { open: boolean; onClose: () => void; onConfirm: (note: string) => void; busy: boolean; err: string | null }) {
  const t = useTranslations("admin");
  const [note, setNote] = useState("");
  return (
    <Dialog open={open} onClose={onClose} labelledBy="cancel-dlg-title" width={480}>
      <h2 id="cancel-dlg-title" className="pr-10 text-xl font-bold">
        {t("cancelTitle")}
      </h2>
      <p className="mt-2 text-sm text-ink2">{t("cancelText")}</p>
      <Field className="mt-5" label={t("reason")} value={note} onChange={(e) => setNote(e.target.value)} placeholder={t("cancelReasonPh")} data-autofocus data-testid="cancel-reason" />
      {err && (
        <p role="alert" className="mt-3 rounded-[14px] bg-danger-t px-4 py-3 text-[13px] text-danger">
          {err}
        </p>
      )}
      <div className="mt-6 grid grid-cols-1 gap-3 tab:grid-cols-2">
        <Button kind="outline" onClick={onClose}>
          {t("back")}
        </Button>
        <Button kind="danger" onClick={() => onConfirm(note.trim())} disabled={busy} data-testid="admin-cancel-confirm">
          {t("cancelOrder")}
        </Button>
      </div>
    </Dialog>
  );
}

/**
 * A10 — buyurtma kartasi: mahsulotlar, e-retsept tekshiruvi (POST verify-erx), holatni o‘zgartirish (PATCH status, topshirishda
 * mijoz aytgan kod — kodlar xodimga ko‘rsatilmaydi), bekor qilish va voqealar. 10 s da yangilanadi.
 */
export function OrderCard({ initial }: { initial: AdminOrder }) {
  const t = useTranslations("admin");
  const locale = useLocale();
  const qc = useQueryClient();
  const errText = useErrorText();
  const q = useAdminQuery<AdminOrder>(["order", initial.id], `/admin/orders/${initial.id}`, { initialData: initial, refetchInterval: 10_000 });
  const o = q.data ?? initial;
  const who = useAdminQuery<AdminOrderList>(["order-customer", o.number], `/admin/orders?limit=1&q=${encodeURIComponent(o.number)}`, { staleTime: 5 * 60_000 });
  const row = who.data?.items.find((x) => x.id === o.id);
  const [code, setCode] = useState("");
  const [busy, setBusy] = useState<string | null>(null);
  const [err, setErr] = useState<string | null>(null);
  const [cancelOpen, setCancelOpen] = useState(false);
  const verified = !!o.erx_verified_at;

  async function act(path: string, method: "POST" | "PATCH", body: unknown, tag: string) {
    setBusy(tag);
    setErr(null);
    try {
      const next = await adminSend<AdminOrder>(path, method, body);
      qc.setQueryData(["admin", "order", o.id], next);
      qc.invalidateQueries({ queryKey: ["admin"], predicate: (x) => x.queryKey[1] !== "order" });
      if (tag !== "erx") setCode(""); // e-retsept tekshiruvidan keyin kiritilgan kod saqlanib qoladi
      setCancelOpen(false);
    } catch (e) {
      setErr(errText(e));
    } finally {
      setBusy(null);
    }
  }

  function submitStep(s: Step, e?: FormEvent) {
    e?.preventDefault();
    if (s.code && !/^\d{4}$/.test(code.trim())) {
      setErr(t("codeRequired"));
      return;
    }
    act(`/admin/orders/${o.id}/status`, "PATCH", { status: s.to, ...(s.code ? { code: code.trim() } : {}) }, s.to);
  }

  const all = steps(o, t);
  const codeStep = all.find((s) => s.code);
  const time = (iso: string) => (relDay(iso) === 0 ? formatTime(iso) : formatDate(iso, locale, { time: true }));
  // Bekor qilingan / qaytarilgan buyurtmada onlayn to‘lov `refunded` — «to‘lanmagan» emas (jurnal §30)
  const payState = o.payment_status === "paid" ? t("paid") : o.payment_status === "refunded" ? t("refunded") : t("unpaid");
  const pay = o.payment_method === "cash" ? t("payCash") : `${t(`pay_${o.payment_method}`)} — ${payState}`;
  const events = [...o.events].reverse();

  return (
    <>
      <PageHead
        title={t("orderTitle", { number: o.number })}
        sub={`${t(o.fulfillment === "delivery" ? "delivery" : "pickup")} — ${branchLabel(o.branch.code, o.branch.name)}, ${time(o.created_at)}`}
        back={{ href: "/admin/buyurtmalar", label: t("nav_orders") }}
      />
      <div className="grid grid-cols-1 gap-4 desk:grid-cols-[minmax(0,60fr)_minmax(0,40fr)]">
        <div className="flex min-w-0 flex-col gap-4">
          <Card title={t("orderItemsFefo")}>
            <Table testId="order-items" minWidth={420}>
              <thead>
                <tr>
                  <Th>{t("colProduct")}</Th>
                  <Th align="right">{t("colQty")}</Th>
                  <Th>{t("colBatch")}</Th>
                </tr>
              </thead>
              <tbody>
                {o.items.map((it, i) => (
                  <tr key={`${it.product_id}-${it.mode}-${i}`}>
                    <Td className="h-[52px] min-w-[180px]">
                      <span className="font-semibold">{productName(it, locale)}</span>
                      <span className="text-ink2">
                        {" "}
                        — {it.mode === "unit" ? (locale === "ru" ? it.unit_name_ru : it.unit_name_uz) : t("pack")}
                      </span>
                      {it.is_rx && <span className="ml-1.5 text-[11px] font-bold text-danger">Rx</span>}
                    </Td>
                    <Td className="h-[52px]" align="right">
                      {it.qty}
                    </Td>
                    {/* BE-35: band qilingan partiyalar (FEFO) — «seriya, muddat»; bir nechta bo‘lsa har biri alohida qatorda, soni bilan */}
                    <Td className="h-[52px] text-[13px] text-ink3" data-testid="item-batches">
                      {it.batches?.length ? (
                        <ul>
                          {it.batches.map((b) => (
                            <li key={b.series} className="whitespace-nowrap">
                              {b.series}, {dmy(b.expiry_date)}
                              {it.batches!.length > 1 && ` × ${b.qty}`}
                            </li>
                          ))}
                        </ul>
                      ) : (
                        "—"
                      )}
                    </Td>
                  </tr>
                ))}
              </tbody>
            </Table>
            {o.has_rx && (
              <div className="mx-2.5 mt-4 flex gap-3 rounded-[14px] bg-danger-t px-4 py-4" data-testid="erx-block">
                <Icon name="rx" size={18} className="mt-0.5 shrink-0 text-danger" />
                <div className="min-w-0">
                  <p className="text-sm font-semibold">{t("erxNumber", { number: o.erx_id || "—" })}</p>
                  <Checkbox
                    checked={verified || busy === "erx"} // so‘rov ketayotganda belgi darhol ko‘rinadi; xato bo‘lsa qaytadi
                    disabled={verified || busy !== null}
                    onChange={(v) => v && act(`/admin/orders/${o.id}/verify-erx`, "POST", {}, "erx")}
                    className="mt-1 text-ink2"
                    testId="erx-verify"
                  >
                    {t("erxVerified")}
                  </Checkbox>
                </div>
              </div>
            )}
            <div className="mt-4 flex flex-col gap-1 px-2.5">
              <p className="text-[15px] font-semibold" data-testid="order-total">
                {t("totalLine", { total: formatPrice(o.total, locale) })}
              </p>
              <p className="text-[13px] text-ink2">{pay}</p>
            </div>
          </Card>
          {o.fulfillment === "delivery" && (
            <Card title={t("deliveryAddress")}>
              <div className="px-2.5 text-sm">
                <p>{o.address}</p>
                <p className="mt-1 text-[13px] text-ink2">
                  {[o.apartment && t("apt", { v: o.apartment }), o.entrance && t("entrance", { v: o.entrance }), o.floor && t("floor", { v: o.floor }), o.intercom && t("intercom", { v: o.intercom })]
                    .filter(Boolean)
                    .join(", ")}
                </p>
                {o.courier_comment && <p className="mt-1 text-[13px] text-ink2">«{o.courier_comment}»</p>}
                {o.recipient_name && (
                  <p className="mt-1 text-[13px] text-ink2">
                    {t("recipient")}: {o.recipient_name} {o.recipient_phone}
                  </p>
                )}
              </div>
            </Card>
          )}
        </div>

        <Card title={t("colStatus")} className="self-start" testId="order-status-card">
          <div className="flex flex-col gap-2.5 px-2.5 pt-2">
            <div>
              <OrderBadge status={o.status} fulfillment={o.fulfillment} testId="admin-order-status" />
            </div>
            {codeStep && (
              <form onSubmit={(e) => submitStep(codeStep, e)} className="mt-2 flex flex-col gap-2.5">
                <Field
                  label={t(o.fulfillment === "pickup" ? "pickupCode" : "handoverCode")}
                  inputMode="numeric"
                  autoComplete="off"
                  maxLength={4}
                  value={code}
                  onChange={(e) => {
                    setCode(e.target.value.replace(/\D/g, ""));
                    setErr(null);
                  }}
                  placeholder={t("codePh")}
                  data-testid="handover-code"
                />
                <Button type="submit" size="lg" disabled={busy !== null || (o.has_rx && !verified)} data-testid={`order-to-${codeStep.to}`}>
                  {codeStep.label}
                </Button>
                {o.has_rx && !verified && <p className="text-xs text-danger">{t("erxFirst")}</p>}
              </form>
            )}
            {all
              .filter((s) => !s.code)
              .map((s) => (
                <Button key={s.to} kind={s.kind} size="lg" className="mt-1" onClick={() => submitStep(s)} disabled={busy !== null} data-testid={`order-to-${s.to}`}>
                  {s.label}
                </Button>
              ))}
            {CANCELLABLE.includes(o.status) && (
              <Button kind="danger" className="mt-1" onClick={() => setCancelOpen(true)} disabled={busy !== null} data-testid="admin-cancel-open">
                {t("cancelOrder")}
              </Button>
            )}
            {err && !cancelOpen && (
              <p role="alert" className="rounded-[14px] bg-danger-t px-4 py-3 text-[13px] text-danger" data-testid="order-error">
                {err}
              </p>
            )}
          </div>
          <div className="mt-5 border-t border-line px-2.5 pt-5">
            <h3 className="text-[15px] font-semibold">{t("events")}</h3>
            <ol className="mt-4" data-testid="order-events">
              {events.map((ev, i) => (
                <li key={`${ev.created_at}-${i}`} className="relative flex gap-3 pb-5 last:pb-0">
                  {i < events.length - 1 && <span aria-hidden className="absolute left-[9px] top-5 h-[calc(100%-12px)] w-0.5 bg-line2" />}
                  <span aria-hidden className={cn("mt-0.5 size-5 shrink-0 rounded-full border-2", i === 0 ? "border-primary bg-primary" : "border-line2 bg-white")} />
                  <div className="flex min-w-0 flex-1 flex-wrap items-baseline justify-between gap-x-3">
                    <p className={cn("text-sm", i === 0 && "font-semibold")}>{ev.status === "confirmed" ? t("evConfirmed") : t(orderStatusKey(ev.status, o.fulfillment))}</p>
                    <p className="text-xs text-ink2">{time(ev.created_at)}</p>
                  </div>
                </li>
              ))}
            </ol>
            {row && (
              <p className="mt-5 text-[13px] text-ink2" data-testid="order-customer">
                {t("customerLine", { name: row.customer_name || t("noName"), phone: row.customer_phone_masked })}
              </p>
            )}
          </div>
        </Card>
      </div>
      <CancelDialog
        open={cancelOpen}
        onClose={() => {
          setCancelOpen(false);
          setErr(null);
        }}
        busy={busy !== null}
        err={cancelOpen ? err : null}
        onConfirm={(note) => act(`/admin/orders/${o.id}/status`, "PATCH", { status: "cancelled", note: note || undefined }, "cancel")}
      />
    </>
  );
}
