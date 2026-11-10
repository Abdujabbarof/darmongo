"use client";

import { useTranslations } from "next-intl";
import { useState } from "react";
import type { Settings, StockRow } from "@/lib/api/admin-types";
import { branchLabel } from "@/lib/admin";
import { cn } from "@/lib/cn";
import { groupThousands } from "@/lib/format";
import { Icon } from "@/components/ui/Icon";
import { useAdmin } from "./AdminProvider";
import { useAdminQuery, useDebounced } from "./hooks";
import { PageHead } from "./PageHead";
import { Pager } from "./Products";
import { Badge, Card, FilterChip, Note, SearchInput, Table, TableState, Td, Th } from "./ui";

const PAGE = 50;

/** «2026-12-10» → «10.12.2026». */
export function dmy(iso: string) {
  const [y, m, d] = iso.slice(0, 10).split("-");
  return `${d}.${m}.${y}`;
}

/** Super Admin «Barcha filiallar» rejimida qoldiq/kirim uchun filial tanlovi (tepadagi tanlov bilan bir xil). */
export function BranchPicker({ testId }: { testId?: string }) {
  const t = useTranslations("admin");
  const { branches, setBranchId } = useAdmin();
  return (
    <label className="relative flex h-11 w-full max-w-[320px] items-center rounded-full border border-line2 bg-white">
      <span className="sr-only">{t("colBranch")}</span>
      <select defaultValue="" onChange={(e) => e.target.value && setBranchId(Number(e.target.value))} className="h-full w-full cursor-pointer appearance-none rounded-full bg-transparent pl-4 pr-9 text-sm outline-none" data-testid={testId}>
        <option value="">{t("chooseBranch")}</option>
        {branches
          .filter((b) => b.status !== "archived")
          .map((b) => (
            <option key={b.id} value={b.id}>
              {branchLabel(b.code, b.name)}
            </option>
          ))}
      </select>
      <Icon name="chev-d" size={14} className="pointer-events-none absolute right-3.5" />
    </label>
  );
}

/** A07 — filial qoldig‘i partiyalar bo‘yicha, FEFO (GET /admin/stock?branch_id&q&expiring&low). */
export function StockView({ initial }: { initial: { expiring: boolean; low: boolean } }) {
  const t = useTranslations("admin");
  const { branchId, isSuper } = useAdmin();
  const [q, setQ] = useState("");
  const [expiring, setExpiring] = useState(initial.expiring);
  const [low, setLow] = useState(initial.low);
  const [offset, setOffset] = useState(0);
  const dq = useDebounced(q.trim());
  // Ogohlantirish chegaralari — /admin/settings (faqat Super Admin); filial xodimiga standart qiymatlar.
  const settings = useAdminQuery<Settings>(["settings"], isSuper ? "/admin/settings" : null);
  const params = new URLSearchParams({ branch_id: String(branchId) });
  if (dq) params.set("q", dq);
  if (expiring) params.set("expiring", "true");
  if (low) params.set("low", "true");
  const list = useAdminQuery<{ items: StockRow[]; count: number }>(["stock", params.toString()], branchId ? `/admin/stock?${params}` : null, { placeholderData: (p) => p });
  const rows = list.data?.items ?? [];
  const page = rows.slice(offset, offset + PAGE);
  const lowUnits = settings.data?.low_stock_units ?? "5";
  const warnDays = settings.data?.expiry_warning_days ?? "60";

  return (
    <>
      <PageHead title={t("nav_stock")} sub={t("stockSub")} />
      <Card className="pt-[18px]">
        <div className="flex flex-col gap-3 px-1.5 pb-4 desk:flex-row desk:items-center">
          <SearchInput
            value={q}
            onChange={(v) => {
              setQ(v);
              setOffset(0);
            }}
            placeholder={t("stockSearch")}
            className="desk:w-[min(36%,340px)]"
            testId="stock-search"
          />
          <div className="flex flex-wrap gap-2">
            <FilterChip
              on={expiring}
              onClick={() => {
                setExpiring(!expiring);
                setOffset(0);
              }}
              testId="filter-expiring"
            >
              {t("expiringSoon")}
            </FilterChip>
            <FilterChip
              on={low}
              onClick={() => {
                setLow(!low);
                setOffset(0);
              }}
              testId="filter-low"
            >
              {t("lowStock")}
            </FilterChip>
          </div>
        </div>
        {!branchId ? (
          <div className="flex flex-col items-center gap-3 px-4 py-10 text-center text-sm text-ink2" data-testid="stock-choose">
            <p>{t("stockChooseBranch")}</p>
            <BranchPicker testId="stock-branch" />
          </div>
        ) : !list.data ? (
          <TableState kind={list.isError ? "error" : "loading"} text={list.isError ? t("loadError") : t("loading")} onRetry={list.isError ? () => list.refetch() : undefined} retryLabel={t("retry")} />
        ) : rows.length === 0 ? (
          <TableState kind="empty" text={t("stockEmpty")} />
        ) : (
          <>
            <Table testId="stock-table" className={cn(list.isFetching && "opacity-70")}>
              <thead>
                <tr>
                  <Th>{t("colProduct")}</Th>
                  <Th className="max-desk:hidden">{t("colSeries")}</Th>
                  <Th>{t("colExpiry")}</Th>
                  <Th align="right" className="max-desk:hidden">
                    {t("colOnHand")}
                  </Th>
                  <Th align="right" className="max-desk:hidden">
                    {t("colReserved")}
                  </Th>
                  <Th align="right">{t("colAvailable")}</Th>
                  <Th className="max-desk:hidden">{t("colMark")}</Th>
                </tr>
              </thead>
              <tbody>
                {page.map((r) => (
                    <tr key={`${r.batch_id}`} data-testid="stock-row">
                      <Td className="min-w-[160px] font-semibold">{r.name}</Td>
                      <Td className="whitespace-nowrap text-[13px] text-ink3 max-desk:hidden">{r.series}</Td>
                      <Td className={cn("whitespace-nowrap", r.expiring_soon && "font-semibold text-danger")}>{dmy(r.expiry_date)}</Td>
                      <Td align="right" className="max-desk:hidden">
                        {groupThousands(r.on_hand_units)}
                      </Td>
                      <Td align="right" className="max-desk:hidden">
                        {groupThousands(r.reserved_units)}
                      </Td>
                      <Td align="right" className="font-semibold">
                        {groupThousands(r.available_units)}
                      </Td>
                      <Td className="max-desk:hidden">
                        {r.expiring_soon ? <Badge kind="rx">{t("expiringSoon")}</Badge> : <Badge kind="soft">{t("valid")}</Badge>}
                      </Td>
                    </tr>
                ))}
              </tbody>
            </Table>
            <Pager offset={offset} count={page.length} limit={PAGE} total={rows.length} onChange={setOffset} />
          </>
        )}
        <Note className="px-2.5 pt-3">{t("stockNote", { days: warnDays, units: lowUnits })}</Note>
      </Card>
    </>
  );
}
