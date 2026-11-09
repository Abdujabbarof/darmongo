"use client";

import { useLocale, useTranslations } from "next-intl";
import type { ReactNode } from "react";
import { cn } from "@/lib/cn";
import { formatPrice } from "@/lib/format";
import { Button } from "@/components/ui/Button";
import { Icon, type IconName } from "@/components/ui/Icon";

/** Buyurtma xulosasi (core.py `summary_box`): qatorlar, bepul yetkazishgacha progress, Jami, tugma, izoh. */
export function SummaryBox({
  rows,
  total,
  button,
  onSubmit,
  disabled,
  busy,
  note,
  progress,
  extra,
  className,
  testId = "summary",
}: {
  rows: { label: ReactNode; value: ReactNode }[];
  total: number | null;
  button: string;
  onSubmit: () => void;
  disabled?: boolean;
  busy?: boolean;
  note?: ReactNode;
  progress?: { left: number; ratio: number } | null;
  extra?: ReactNode;
  className?: string;
  testId?: string;
}) {
  const t = useTranslations("checkout");
  const locale = useLocale();
  return (
    <section aria-labelledby="summary-title" className={cn("rounded-3xl bg-neutral p-5", className)} data-testid={testId}>
      <h2 id="summary-title" className="text-lg font-bold">
        {t("summaryTitle")}
      </h2>
      <dl className="mt-3 space-y-2 text-sm">
        {rows.map((r, i) => (
          <div key={i} className="flex justify-between gap-3">
            <dt className="text-ink2">{r.label}</dt>
            <dd className="text-right">{r.value}</dd>
          </div>
        ))}
      </dl>
      {progress && (
        <div className="mt-3">
          <div className="h-2 overflow-hidden rounded bg-line" aria-hidden>
            <div className="h-full rounded bg-primary" style={{ width: `${Math.min(100, Math.round(progress.ratio * 100))}%` }} />
          </div>
          <p className="mt-2.5 text-xs text-primary-d">{t("untilFree", { amount: formatPrice(progress.left, locale) })}</p>
        </div>
      )}
      <div className="mt-4 flex items-baseline justify-between gap-3 border-t border-line2 pt-4">
        <span className="text-lg font-bold">{t("total")}</span>
        <span className="text-xl font-bold" data-testid={`${testId}-total`}>
          {total === null ? "…" : formatPrice(total, locale)}
        </span>
      </div>
      {extra}
      <Button size="lg" className="mt-4 w-full" onClick={onSubmit} disabled={disabled || busy} data-testid={`${testId}-submit`}>
        {busy ? t("sending") : button}
      </Button>
      {note && <p className="mt-4 text-xs leading-[17px] text-ink2">{note}</p>}
    </section>
  );
}

/** Rasmiylashtirish qadamlari (core.py `steps_bar`): < 480 px — faqat joriy qadam yoziladi. */
export function StepsBar({ active }: { active: number }) {
  const t = useTranslations("checkout");
  const items = [t("stepCart"), t("stepMethod"), t("stepPay"), t("stepDone")];
  return (
    <nav aria-label={t("stepsAria")} className="max-w-[720px]">
      <ol className="grid grid-cols-4 gap-2">
        {items.map((label, i) => (
          <li key={label} aria-current={i === active ? "step" : undefined}>
            <span className={cn("block h-1 rounded-sm", i <= active ? "bg-primary" : "bg-line")} />
            <span
              className={cn(
                "mt-2.5 hidden text-[13px] min-[480px]:block",
                i === active ? "font-bold text-ink" : i < active ? "text-ink2" : "text-ink3",
              )}
            >
              {i + 1}. {label}
            </span>
          </li>
        ))}
      </ol>
      <p className="mt-2.5 flex justify-between text-[13px] min-[480px]:hidden">
        <span className="font-bold">{t("stepOf", { n: active + 1, label: items[active] })}</span>
        <span className="text-ink3">{t("stepsTotal", { count: items.length })}</span>
      </p>
    </nav>
  );
}

const KIND: Record<"danger" | "info" | "cold" | "net", { icon: IconName; box: string; ic: string }> = {
  danger: { icon: "alert", box: "bg-danger-t", ic: "text-danger" },
  info: { icon: "alert", box: "bg-soft", ic: "text-primary-d" },
  cold: { icon: "snow", box: "bg-soft", ic: "text-primary-d" },
  net: { icon: "wifi", box: "bg-neutral", ic: "text-ink2" },
};

/** Xato va ogohlantirish kartasi (S40b `state_card`). */
export function ProblemCard({
  kind,
  title,
  text,
  actions,
  children,
  className,
  testId = "problem",
}: {
  kind: keyof typeof KIND;
  title: ReactNode;
  text?: ReactNode;
  actions?: { label: string; onClick: () => void; kind?: "primary" | "outline" }[];
  children?: ReactNode;
  className?: string;
  testId?: string;
}) {
  const k = KIND[kind];
  return (
    <div role="alert" className={cn("rounded-[22px] border border-line bg-white p-4 tab:p-5", className)} data-testid={testId}>
      <div className={cn("flex gap-3 rounded-2xl p-4", k.box)}>
        <Icon name={k.icon} size={20} className={cn("mt-0.5 shrink-0", k.ic)} />
        <div className="min-w-0">
          <p className="text-[15px] font-semibold leading-5">{title}</p>
          {text && <p className="mt-1 text-[13px] leading-[18px] text-ink2">{text}</p>}
        </div>
      </div>
      {children && <div className="mt-4">{children}</div>}
      {actions && actions.length > 0 && (
        <div className="mt-4 flex flex-col gap-2.5 min-[480px]:flex-row">
          {actions.map((a) => (
            <Button key={a.label} kind={a.kind ?? "outline"} className="flex-1" onClick={a.onClick}>
              {a.label}
            </Button>
          ))}
        </div>
      )}
    </div>
  );
}
