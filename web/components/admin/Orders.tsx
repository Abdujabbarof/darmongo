"use client";

import { useQueryClient } from "@tanstack/react-query";
import Link from "next/link";
import { useLocale, useTranslations } from "next-intl";
import { useState } from "react";
import type { AdminOrderList, AdminOrderRow } from "@/lib/api/admin-types";
import type { OrderStatus } from "@/lib/api/types";
import { branchLabel, orderBadge, orderStatusKey } from "@/lib/admin";
import { cn } from "@/lib/cn";
import { formatDate, formatTime, groupThousands, relDay } from "@/lib/format";
import { Button, buttonClass } from "@/components/ui/Button";
import { useAdmin } from "./AdminProvider";
import { adminSend, useAdminQuery, useDebounced, useErrorText } from "./hooks";
import { PageHead } from "./PageHead";
import { Pager } from "./Products";
import { Badge, Card, FilterChip, SearchInput, Table, TableState, Td, Th } from "./ui";

type Tab = { key: string; query: string };
const TABS: Tab[] = [
  { key: "active", query: "group=active" },
  { key: "confirmed", query: "status=confirmed" },
  { key: "picking", query: "status=picking" },
  { key: "ready", query: "status=ready" },
  { key: "in_transit", query: "status=in_transit" },
  { key: "completed", query: "group=completed" },
  { key: "cancelled", query: "group=cancelled" },
];
const ACTIVE: OrderStatus[] = ["awaiting_payment", "confirmed", "picking", "ready", "in_transit", "failed"];
const LIMIT = 30;

function useWhen() {
  const locale = useLocale();
  return (iso: string) => (relDay(iso) === 0 ? formatTime(iso) : formatDate(iso, locale, { time: true }));
}

/** Holat nishoni: «Yetkazildi» / «Topshirildi» usulga qarab. */
export function OrderBadge({ status, fulfillment, testId }: { status: OrderStatus; fulfillment: "pickup" | "delivery"; testId?: string }) {
  const t = useTranslations("admin");
  return (
    <Badge kind={orderBadge(status)} testId={testId}>
      {t(orderStatusKey(status, fulfillment))}
    </Badge>
  );
}

/** Doskadagi keyingi qadam: Yangi → yig‘ish, Yig‘ilmoqda → tayyor, Tayyor → kuryerga (yetkazish) yoki tafsilotda kod bilan topshirish (olib ketish). */
function BoardCard({ o, onDone }: { o: AdminOrderRow; onDone: () => void }) {
  const t = useTranslations("admin");
  const errText = useErrorText();
  const [busy, setBusy] = useState(false);
  const [err, setErr] = useState<string | null>(null);
  const next: Partial<Record<OrderStatus, { to: OrderStatus; label: string }>> = {
    confirmed: { to: "picking", label: t("actPicking") },
    picking: { to: "ready", label: t("actReady") },
    ...(o.fulfillment === "delivery" ? { ready: { to: "in_transit" as OrderStatus, label: t("actCourier") } } : {}),
  };
  const step = next[o.status];
  async function go() {
    if (!step) return;
    setBusy(true);
    setErr(null);
    try {
      await adminSend(`/admin/orders/${o.id}/status`, "PATCH", { status: step.to });
      onDone();
    } catch (e) {
      setErr(errText(e));
      setBusy(false);
    }
  }
  return (
    <li className="rounded-[18px] bg-white p-4" data-testid="board-card">
      <Link href={`/admin/buyurtmalar/${o.id}`} className="text-[15px] font-semibold hover:text-primary-d hover:underline">
        {o.number}
      </Link>
      <p className="mt-1 text-[13px] text-ink2">{t(o.fulfillment === "delivery" ? "delivery" : "pickup")}</p>
      <p className={cn("text-[13px]", o.has_rx ? "text-danger" : "text-ink2")}>
        {t("itemsN", { count: o.items_count })}
        {o.has_rx ? `, ${t("hasRx")}` : ""}
        {o.status === "ready" && o.fulfillment === "delivery" ? `, ${t("courierWaiting")}` : ""}
      </p>
      <p className={cn("mt-1 text-xs font-medium", o.late ? "text-danger" : "text-primary-d")}>{t("waiting", { min: o.waiting_minutes })}</p>
      {step ? (
        <Button size="sm" className="mt-3 w-full" onClick={go} disabled={busy} data-testid="board-action">
          {step.label}
        </Button>
      ) : (
        <Link href={`/admin/buyurtmalar/${o.id}`} className={buttonClass("primary", "sm", "mt-3 w-full")} data-testid="board-handover">
          {t("actHandover")}
        </Link>
      )}
      {err && (
        <p role="alert" className="mt-2 text-xs text-danger">
          {err}
        </p>
      )}
    </li>
  );
}

/** A09 (planshet, filial xodimi) — doska: Yangi / Yig‘ilmoqda / Tayyor. */
function Board() {
  const t = useTranslations("admin");
  const { branchId } = useAdmin();
  const qc = useQueryClient();
  const q = useAdminQuery<AdminOrderList>(["orders-board", branchId], `/admin/orders?group=active&limit=200${branchId ? `&branch_id=${branchId}` : ""}`, { refetchInterval: 15_000 });
  const cols: OrderStatus[] = ["confirmed", "picking", "ready"];
  if (!q.data)
    return (
      <Card>
        <TableState kind={q.isError ? "error" : "loading"} text={q.isError ? t("loadError") : t("loading")} onRetry={q.isError ? () => q.refetch() : undefined} retryLabel={t("retry")} />
      </Card>
    );
  return (
    <div className="grid grid-cols-1 gap-5 tab:grid-cols-3 tab:gap-3" data-testid="orders-board">
      {cols.map((st) => {
        const items = q.data.items.filter((o) => o.status === st);
        return (
          <section key={st} aria-labelledby={`col-${st}`} data-testid={`board-${st}`}>
            <div className="mb-3 flex items-center justify-between">
              <h2 id={`col-${st}`}>
                <Badge kind={orderBadge(st)} size={12}>
                  {t(`st_${st}`)}
                </Badge>
              </h2>
              <span className="text-sm font-semibold text-ink2">{items.length}</span>
            </div>
            {items.length === 0 ? (
              <p className="rounded-[18px] border border-dashed border-line2 px-4 py-6 text-center text-[13px] text-ink3">{t("boardEmpty")}</p>
            ) : (
              <ul className="flex flex-col gap-3">
                {items.map((o) => (
                  <BoardCard key={o.id} o={o} onDone={() => qc.invalidateQueries({ queryKey: ["admin"] })} />
                ))}
              </ul>
            )}
          </section>
        );
      })}
    </div>
  );
}

/** A09 — buyurtmalar jadvali: guruh va holat filtrlari, qidiruv (raqam yoki telefon oxiri), kutish vaqti (GET /admin/orders). */
function OrdersTable() {
  const t = useTranslations("admin");
  const { branchId, isSuper } = useAdmin();
  const when = useWhen();
  const [tab, setTab] = useState("active");
  const [q, setQ] = useState("");
  const [offset, setOffset] = useState(0);
  const dq = useDebounced(q.trim());
  const base = `${TABS.find((x) => x.key === tab)!.query}&limit=${LIMIT}&offset=${offset}${branchId ? `&branch_id=${branchId}` : ""}${dq ? `&q=${encodeURIComponent(dq)}` : ""}`;
  const list = useAdminQuery<AdminOrderList>(["orders", base], `/admin/orders?${base}`, { refetchInterval: 15_000, placeholderData: (p) => p });
  const d = list.data;
  const counts = d?.status_counts ?? {};
  const countOf = (k: string) =>
    k === "active" ? ACTIVE.reduce((n, s) => n + (counts[s] ?? 0), 0) : k === "completed" ? (counts.delivered ?? 0) + (counts.returned ?? 0) : (counts[k as OrderStatus] ?? 0);

  return (
    <Card className="pt-[18px]">
      <div className="flex flex-col gap-3 px-1.5 pb-4 xl:flex-row xl:items-center xl:justify-between">
        <div className="no-scrollbar -mx-3 flex gap-2 overflow-x-auto px-3" role="group" aria-label={t("filters")}>
          {TABS.map((x) => (
            <FilterChip
              key={x.key}
              on={tab === x.key}
              onClick={() => {
                setTab(x.key);
                setOffset(0);
              }}
              count={d ? countOf(x.key) : undefined}
              testId={`orders-tab-${x.key}`}
            >
              {t(`tab_${x.key}`)}
            </FilterChip>
          ))}
        </div>
        <SearchInput
          value={q}
          onChange={(v) => {
            setQ(v);
            setOffset(0);
          }}
          placeholder={t("orderSearch")}
          className="xl:w-[260px]"
          testId="orders-search"
        />
      </div>
      {!d ? (
        <TableState kind={list.isError ? "error" : "loading"} text={list.isError ? t("loadError") : t("loading")} onRetry={list.isError ? () => list.refetch() : undefined} retryLabel={t("retry")} />
      ) : d.items.length === 0 ? (
        <TableState kind="empty" text={t("ordersEmpty")} />
      ) : (
        <>
          <Table testId="orders-table" minWidth={560}>
            <thead>
              <tr>
                <Th>{t("colNumber")}</Th>
                <Th>{t("colTime")}</Th>
                <Th className="max-desk:hidden">{t("colMethod")}</Th>
                {isSuper && <Th className="max-desk:hidden">{t("colBranch")}</Th>}
                <Th align="right">{t("colSum")}</Th>
                <Th>{t("colStatus")}</Th>
                <Th align="right">{t("colWaiting")}</Th>
              </tr>
            </thead>
            <tbody>
              {d.items.map((o) => (
                <tr key={o.id} className="hover:bg-neutral/60" data-testid="order-row">
                  <Td className="whitespace-nowrap">
                    <Link href={`/admin/buyurtmalar/${o.id}`} className="font-semibold text-primary-d hover:underline">
                      {o.number}
                    </Link>
                    {o.has_rx && <span className="ml-1.5 text-[11px] font-bold text-danger">Rx</span>}
                  </Td>
                  <Td className="whitespace-nowrap">{when(o.created_at)}</Td>
                  <Td className="max-desk:hidden">{t(o.fulfillment === "delivery" ? "delivery" : "pickup")}</Td>
                  {isSuper && <Td className="whitespace-nowrap max-desk:hidden">{branchLabel(o.branch_code, o.branch_name)}</Td>}
                  <Td align="right" className="whitespace-nowrap font-semibold">
                    {groupThousands(o.total)}
                  </Td>
                  <Td>
                    <OrderBadge status={o.status} fulfillment={o.fulfillment} />
                  </Td>
                  <Td align="right" className={cn("whitespace-nowrap text-[13px]", o.late ? "font-semibold text-danger" : "text-ink3")}>
                    {ACTIVE.includes(o.status) ? t("minutes", { count: o.waiting_minutes }) : "—"}
                  </Td>
                </tr>
              ))}
            </tbody>
          </Table>
          <Pager offset={offset} count={d.count} limit={LIMIT} onChange={setOffset} />
        </>
      )}
    </Card>
  );
}

/** A09 — sarlavha: bugungi va faol buyurtmalar soni; filial xodimiga planshetda doska, kompyuterda jadval. */
export function OrdersView() {
  const t = useTranslations("admin");
  const { branchId, isSuper, branches } = useAdmin();
  const b = branchId ? `&branch_id=${branchId}` : "";
  const today = useAdminQuery<AdminOrderList>(["orders-today", branchId], `/admin/orders?today=true&limit=1${b}`, { refetchInterval: 30_000 });
  const tc = today.data?.status_counts;
  const todayN = tc ? Object.values(tc).reduce((n, v) => n + (v ?? 0), 0) : null;
  const all = useAdminQuery<AdminOrderList>(["orders-active-n", branchId], `/admin/orders?group=active&limit=1${b}`, { refetchInterval: 30_000 });
  const ac = all.data?.status_counts;
  const activeN = ac ? ACTIVE.reduce((n, s) => n + (ac[s] ?? 0), 0) : null;
  const own = branches.find((x) => x.id === branchId);
  const sub = isSuper
    ? todayN !== null && activeN !== null
      ? t("ordersSub", { today: todayN, active: activeN })
      : " "
    : t("ordersStaffSub", { branch: own?.code ?? "" });

  return (
    <>
      <PageHead title={t("nav_orders")} sub={sub} />
      {isSuper ? (
        <OrdersTable />
      ) : (
        <>
          <div className="desk:hidden">
            <Board />
          </div>
          <div className="max-desk:hidden">
            <OrdersTable />
          </div>
        </>
      )}
    </>
  );
}
