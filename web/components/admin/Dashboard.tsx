"use client";

import Link from "next/link";
import { useLocale, useTranslations } from "next-intl";
import type { Dashboard as DashboardData, Settings } from "@/lib/api/admin-types";
import type { OrderStatus } from "@/lib/api/types";
import { branchLabel, deltaPercent, formatMln, orderBadge } from "@/lib/admin";
import { cn } from "@/lib/cn";
import { formatDate } from "@/lib/format";
import { Icon } from "@/components/ui/Icon";
import { useAdmin } from "./AdminProvider";
import { useAdminQuery } from "./hooks";
import { PageHead } from "./PageHead";
import { Badge, Card, Table, TableState, Td, Th } from "./ui";

const STATUS_ROWS: OrderStatus[] = ["confirmed", "picking", "ready", "in_transit", "cancelled"];

/** Ustunlar — tushum, chiziq — buyurtmalar soni (admin.py a02). Oxirgi kun (bugun) — asosiy rangda. */
function RevenueChart({ series }: { series: DashboardData["series_30d"] }) {
  const t = useTranslations("admin");
  const locale = useLocale();
  const W = 600;
  const H = 210;
  const maxR = Math.max(1, ...series.map((p) => p.revenue)) * 1.05;
  const maxO = Math.max(1, ...series.map((p) => p.orders)) * 1.25;
  const bw = W / Math.max(1, series.length);
  const line = series.map((p, i) => `${(i * bw + bw / 2).toFixed(1)},${(H - (H * p.orders) / maxO).toFixed(1)}`).join(" ");
  const last = series[series.length - 1];
  return (
    <figure className="px-2.5">
      <div className="relative h-[180px] tab:h-[210px]">
        <svg viewBox={`0 0 ${W} ${H}`} preserveAspectRatio="none" className="absolute inset-0 size-full overflow-visible" role="img" aria-label={t("chartAria", { revenue: last ? formatMln(last.revenue, locale) : "0", orders: last?.orders ?? 0 })}>
          {[0, 1, 2, 3, 4].map((k) => (
            <line key={k} x1={0} x2={W} y1={(k * H) / 4} y2={(k * H) / 4} className="stroke-line" strokeWidth={1} vectorEffect="non-scaling-stroke" />
          ))}
          {series.map((p, i) => {
            const h = (H * p.revenue) / maxR;
            return (
              <rect key={p.day} x={i * bw + bw * 0.18} y={H - h} width={bw * 0.64} height={h} rx={3} className={i === series.length - 1 ? "fill-primary" : "fill-tint"}>
                <title>{`${formatDate(p.day, locale)}: ${formatMln(p.revenue, locale)} ${t("sum")}, ${t("ordersN", { count: p.orders })}`}</title>
              </rect>
            );
          })}
          <polyline points={line} fill="none" className="stroke-primary-d" strokeWidth={2} vectorEffect="non-scaling-stroke" strokeLinejoin="round" />
        </svg>
      </div>
      <figcaption className="mt-4 text-[11px] text-ink3">{t("chartNote")}</figcaption>
    </figure>
  );
}

function Kpi({ label, value, sub, danger, href, testId }: { label: string; value: string; sub: string; danger?: boolean; href?: string; testId: string }) {
  const body = (
    <>
      <p className="text-[13px] text-ink2">{label}</p>
      <p className={cn("mt-3 truncate text-2xl font-extrabold tracking-[-0.01em]", danger && "text-danger")} data-testid={`${testId}-value`}>
        {value}
      </p>
      <p className={cn("mt-2 truncate text-xs font-medium", danger ? "text-danger" : "text-primary-d")}>{sub}</p>
    </>
  );
  const cls = "block min-w-0 rounded-[20px] bg-white px-5 pb-5 pt-[18px]";
  return href ? (
    <Link href={href} className={cn(cls, "hover:ring-1 hover:ring-line2")} data-testid={testId}>
      {body}
    </Link>
  ) : (
    <div className={cls} data-testid={testId}>
      {body}
    </div>
  );
}

/** A02 — bugungi ko‘rsatkichlar, 30 kunlik grafik, holatlar, filiallar reytingi va ogohlantirishlar (GET /admin/dashboard). */
export function Dashboard() {
  const t = useTranslations("admin");
  const locale = useLocale();
  const { branchId } = useAdmin();
  const q = useAdminQuery<DashboardData>(["dashboard", branchId], `/admin/dashboard${branchId ? `?branch_id=${branchId}` : ""}`, { refetchInterval: 60_000 });
  const settings = useAdminQuery<Settings>(["settings"], "/admin/settings");
  const d = q.data;
  const s = d?.series_30d ?? [];
  const [prev, cur] = [s[s.length - 2], s[s.length - 1]];
  // Demo rejimida grafik tarixi statik (BE: demo_daily_sales) — bugungi haqiqiy son bilan solishtirish noto‘g‘ri bo‘ladi.
  const delta = (a?: number, b?: number) => (!q.data?.demo_data && a !== undefined && b !== undefined ? deltaPercent(a, b) : null);
  const avg = (p?: { orders: number; revenue: number }) => (p && p.orders ? p.revenue / p.orders : undefined);
  const sub = `${t("today")}, ${formatDate(new Date(), locale)}${d?.demo_data ? ` — ${t("demoData")}` : ""}`;
  const warnDays = settings.data?.expiry_warning_days ?? "60";
  const lowUnits = settings.data?.low_stock_units ?? "5";

  if (!d) {
    return (
      <>
        <PageHead title={t("nav_dashboard")} sub={sub} />
        <Card>
          <TableState kind={q.isError ? "error" : "loading"} text={q.isError ? t("loadError") : t("loading")} onRetry={q.isError ? () => q.refetch() : undefined} retryLabel={t("retry")} />
        </Card>
      </>
    );
  }

  const ordersDelta = delta(cur?.orders, prev?.orders);
  const revenueDelta = delta(cur?.revenue, prev?.revenue);
  const avgDelta = delta(avg(cur), avg(prev));
  const alerts = [
    { key: "expiring", title: t("alertExpiring"), text: t("alertExpiringText", { count: d.expiring_batches, days: warnDays }), href: "/admin/qoldiq?expiring=1", danger: true },
    { key: "low", title: t("alertLow"), text: t("alertLowText", { count: d.low_stock_items, units: lowUnits }), href: "/admin/qoldiq?low=1", danger: false },
    { key: "prices", title: t("alertPrices"), text: t("alertPricesText", { count: d.large_price_changes_7d }), href: "/admin/audit?kind=prices", danger: false },
  ];

  return (
    <>
      <PageHead title={t("nav_dashboard")} sub={sub} />
      <div className="grid grid-cols-1 gap-4 min-[420px]:grid-cols-2 desk:grid-cols-3 xl:grid-cols-5" data-testid="kpis">
        <Kpi testId="kpi-orders" label={t("kpiOrders")} value={String(d.today.orders)} sub={ordersDelta ? t("vsYesterday", { delta: ordersDelta }) : "—"} />
        <Kpi testId="kpi-revenue" label={t("kpiRevenue")} value={`${formatMln(d.today.revenue, locale)} ${t("sum")}`} sub={revenueDelta ?? "—"} />
        <Kpi testId="kpi-avg" label={t("kpiAvg")} value={`${formatMln(d.today.avg_check, locale)} ${t("sum")}`} sub={avgDelta ?? "—"} />
        <Kpi testId="kpi-online" label={t("kpiOnline")} value={`${Math.round(d.online_share_percent)}%`} sub={t("kpiOnlineGoal")} />
        <Kpi testId="kpi-late" label={t("kpiLate")} value={t("ordersN", { count: d.late_orders })} sub={t("kpiLateSub")} danger={d.late_orders > 0} href="/admin/buyurtmalar" />
      </div>

      <div className="mt-4 grid grid-cols-1 gap-4 desk:grid-cols-[minmax(0,64fr)_minmax(0,36fr)]">
        <Card title={t("chartTitle")} link={t("chartLegend")}>
          <RevenueChart series={s} />
        </Card>
        <Card title={t("statusNow")} testId="status-counts">
          <ul className="flex flex-col gap-6 px-2.5 pb-1 pt-3">
            {STATUS_ROWS.map((st) => (
              <li key={st} className="flex items-center justify-between gap-3">
                <Badge kind={orderBadge(st)} size={12}>
                  {t(`st_${st}`)}
                </Badge>
                <span className="text-lg font-semibold" data-testid={`status-${st}`}>
                  {d.status_counts[st] ?? 0}
                </span>
              </li>
            ))}
          </ul>
        </Card>
      </div>

      <div className="mt-4 grid grid-cols-1 gap-4 desk:grid-cols-[minmax(0,60fr)_minmax(0,40fr)]">
        <Card title={t("branchesToday")}>
          {d.branch_ranking_today.length === 0 ? (
            <TableState kind="empty" text={t("branchesTodayEmpty")} />
          ) : (
            <Table testId="ranking" minWidth={420}>
              <thead>
                <tr>
                  <Th>{t("colBranch")}</Th>
                  <Th align="right">{t("colOrders")}</Th>
                  <Th align="right">{t("colRevenue")}</Th>
                  <Th align="right">{t("colAvgTime")}</Th>
                </tr>
              </thead>
              <tbody>
                {d.branch_ranking_today.slice(0, 5).map((b) => (
                  <tr key={b.id}>
                    <Td className="h-12 font-semibold">{branchLabel(b.code, b.name)}</Td>
                    <Td className="h-12" align="right">
                      {b.orders}
                    </Td>
                    <Td className="h-12" align="right">
                      {formatMln(b.revenue, locale)}
                    </Td>
                    <Td className="h-12" align="right">
                      {t("minutes", { count: b.avg_minutes })}
                    </Td>
                  </tr>
                ))}
              </tbody>
            </Table>
          )}
        </Card>
        <ul className="flex flex-col gap-3">
          {alerts.map((a) => (
            <li key={a.key}>
              <Link href={a.href} className="flex min-h-24 items-center gap-4 rounded-[20px] bg-white px-5 py-4 hover:ring-1 hover:ring-line2" data-testid={`alert-${a.key}`}>
                <span className={cn("flex size-10 shrink-0 items-center justify-center rounded-full", a.danger ? "bg-danger-t text-danger" : "bg-soft text-primary-d")}>
                  <Icon name="alert" size={18} />
                </span>
                <span className="min-w-0">
                  <span className="block text-[15px] font-semibold">{a.title}</span>
                  <span className="mt-1 block text-[13px] text-ink2">{a.text}</span>
                </span>
              </Link>
            </li>
          ))}
        </ul>
      </div>
    </>
  );
}
