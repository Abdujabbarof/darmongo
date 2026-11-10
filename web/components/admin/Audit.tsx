"use client";

import Link from "next/link";
import { useTranslations } from "next-intl";
import { useState } from "react";
import type { AuditRow } from "@/lib/api/admin-types";
import { AUDIT_KINDS, type AuditKind } from "@/lib/admin";
import { cn } from "@/lib/cn";
import { formatTime, groupThousands } from "@/lib/format";
import { useActorLabel, useAdminQuery } from "./hooks";
import { PageHead } from "./PageHead";
import { Pager } from "./Products";
import { Card, FilterChip, Table, TableState, Td, Th } from "./ui";

const LIMIT = 50;

/** «09.11 14:05» — Toshkent vaqti. */
function stamp(iso: string) {
  const d = new Intl.DateTimeFormat("en-GB", { timeZone: "Asia/Tashkent", day: "2-digit", month: "2-digit" }).format(new Date(iso)).replace("/", ".");
  return `${d} ${formatTime(iso)}`;
}

/**
 * Backend `details` matnini o‘qiladigan ko‘rinishga: «name, pack_price» (BE-35) yoki eski «name = $2; …» → maydon nomlari;
 * narx o‘zgargan bo‘lsa — «20 500 → 21 700» (BE-35 old_price/new_price); «map[a:1 b:2]» → «a: 1, b: 2».
 */
function useDetails() {
  const t = useTranslations("admin");
  const field = (k: string) => (t.has(`fld_${k}`) ? t(`fld_${k}`) : k);
  return (r: AuditRow): string => {
    const d = r.details?.trim() ?? "";
    if (r.action === "update" && (r.entity === "product" || r.entity === "branch")) {
      const priced = r.old_price != null && r.new_price != null;
      const keys = d
        .split(/[;,]/)
        .map((x) => x.split("=")[0].trim())
        .filter((k) => k && k !== "updated_at" && !(priced && k === "pack_price"));
      const names = [...new Set(keys.map(field))].join(", ");
      if (priced) return [`${groupThousands(r.old_price!)} → ${groupThousands(r.new_price!)}`, names].filter(Boolean).join("; ");
      return names || t("auditExtras");
    }
    const m = d.match(/^map\[(.*)\]$/);
    if (m) {
      return m[1]
        .split(" ")
        .map((p) => {
          const [k, ...v] = p.split(":");
          return `${field(k)}: ${v.join(":")}`;
        })
        .join(", ");
    }
    return d;
  };
}

/** A12 — audit jurnali (GET /admin/audit?kind, faqat Super Admin). */
export function AuditLog({ initialKind }: { initialKind: AuditKind }) {
  const t = useTranslations("admin");
  const actor = useActorLabel();
  const details = useDetails();
  const [kind, setKind] = useState<AuditKind>(initialKind);
  const [offset, setOffset] = useState(0);
  const qs = `limit=${LIMIT}&offset=${offset}${kind ? `&kind=${kind}` : ""}`;
  const q = useAdminQuery<{ items: AuditRow[]; count: number }>(["audit", qs], `/admin/audit?${qs}`, { placeholderData: (p) => p });

  function action(r: AuditRow): string {
    const [a] = r.action.split(":");
    if (a === "status") return t(r.entity === "branch" ? "auBranchStatus" : "auOrderStatus");
    const key = `au_${a}_${r.entity}`;
    return t.has(key) ? t(key) : r.action;
  }
  function change(r: AuditRow): string {
    const [a, to] = r.action.split(":");
    if (a === "status" && to) {
      const label = r.entity === "branch" ? (t.has(`br_${to}`) ? t(`br_${to}`) : to) : t.has(`st_${to}`) ? t(`st_${to}`) : to;
      return r.details ? `→ ${label} (${r.details})` : `→ ${label}`;
    }
    return details(r);
  }
  function object(r: AuditRow) {
    const href =
      r.entity === "order" ? `/admin/buyurtmalar/${r.entity_id}` : r.entity === "product" ? `/admin/mahsulotlar/${r.entity_id}` : r.entity === "branch" ? `/admin/filiallar/${r.entity_id}` : null;
    const label = `${t.has(`ent_${r.entity}`) ? t(`ent_${r.entity}`) : r.entity}${r.entity_id ? ` #${r.entity_id}` : ""}`;
    return href ? (
      <Link href={href} className="text-primary-d hover:underline">
        {label}
      </Link>
    ) : (
      label
    );
  }

  return (
    <>
      <PageHead title={t("nav_audit")} sub={t("auditSub")} />
      <Card className="pt-[18px]">
        <div className="no-scrollbar -mx-3 flex gap-2 overflow-x-auto px-[18px] pb-4" role="group" aria-label={t("filters")}>
          {AUDIT_KINDS.map((k) => (
            <FilterChip
              key={k || "all"}
              on={kind === k}
              onClick={() => {
                setKind(k);
                setOffset(0);
              }}
              testId={`audit-${k || "all"}`}
            >
              {t(`auKind_${k || "all"}`)}
            </FilterChip>
          ))}
        </div>
        {!q.data ? (
          <TableState kind={q.isError ? "error" : "loading"} text={q.isError ? t("loadError") : t("loading")} onRetry={q.isError ? () => q.refetch() : undefined} retryLabel={t("retry")} />
        ) : q.data.items.length === 0 ? (
          <TableState kind="empty" text={t("auditEmpty")} />
        ) : (
          <>
            <Table testId="audit-table" className={cn(q.isFetching && "opacity-70")}>
              <thead>
                <tr>
                  <Th>{t("colTime")}</Th>
                  <Th>{t("colWho")}</Th>
                  <Th>{t("colAction")}</Th>
                  <Th className="max-desk:hidden">{t("colObject")}</Th>
                  <Th className="max-desk:hidden">{t("colChange")}</Th>
                </tr>
              </thead>
              <tbody>
                {q.data.items.map((r) => (
                  <tr key={r.id} data-testid="audit-row">
                    <Td className="whitespace-nowrap">{stamp(r.created_at)}</Td>
                    <Td className="whitespace-nowrap font-semibold" title={r.actor_name || undefined}>
                      {actor(r.actor, r.actor_login)}
                    </Td>
                    <Td className="min-w-[140px]">{action(r)}</Td>
                    <Td className="whitespace-nowrap max-desk:hidden">{object(r)}</Td>
                    <Td className="max-w-[320px] text-[13px] text-ink3 max-desk:hidden">
                      <span className="line-clamp-2 break-words">{change(r)}</span>
                    </Td>
                  </tr>
                ))}
              </tbody>
            </Table>
            <Pager offset={offset} count={q.data.count} limit={LIMIT} onChange={setOffset} />
          </>
        )}
      </Card>
    </>
  );
}
