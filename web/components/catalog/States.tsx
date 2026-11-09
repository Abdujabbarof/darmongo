"use client";

import { useTranslations } from "next-intl";
import type { ReactNode } from "react";
import { Button } from "@/components/ui/Button";
import { Icon, type IconName } from "@/components/ui/Icon";

// S40 / S40b — bo‘sh holat va xato kartasi (screens_e.py `empty_card()`): doira ichida ikonka, sarlavha, matn, chiplar, tugmalar.

export function EmptyState({
  kind = "search",
  title,
  text,
  action,
  chips,
}: {
  kind?: IconName;
  title: string;
  text?: string;
  action?: ReactNode;
  chips?: ReactNode;
}) {
  return (
    <div className="flex flex-col items-center rounded-[22px] border border-line px-5 py-8 text-center tab:px-8 tab:py-10" data-testid="empty-state">
      <span className="flex size-[72px] items-center justify-center rounded-full bg-soft text-primary-d">
        <Icon name={kind} size={30} />
      </span>
      <h2 className="mt-5 text-lg font-semibold">{title}</h2>
      {text && <p className="mt-2 max-w-[440px] text-sm text-ink2">{text}</p>}
      {chips && <div className="mt-5 flex flex-wrap justify-center gap-2">{chips}</div>}
      {action && <div className="mt-6 flex flex-wrap justify-center gap-2.5">{action}</div>}
    </div>
  );
}

export function ErrorState({ onRetry }: { onRetry: () => void }) {
  const t = useTranslations("common");
  return (
    <EmptyState
      kind="alert"
      title={t("networkError")}
      text={t("networkErrorText")}
      action={
        <Button kind="outline" onClick={onRetry}>
          {t("retry")}
        </Button>
      }
    />
  );
}
