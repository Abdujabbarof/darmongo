"use client";

import { useLocale, useTranslations } from "next-intl";
import { useState } from "react";
import { useRouter } from "@/i18n/navigation";
import { apiFetch } from "@/lib/api/client";
import type { AppNotification } from "@/lib/api/types";
import { cn } from "@/lib/cn";
import { formatDate, formatTime, relDay } from "@/lib/format";
import { Button } from "@/components/ui/Button";
import { Icon } from "@/components/ui/Icon";
import { useMarkRead } from "./CabinetActions";

/** «Hammasini o‘qilgan deb belgilash» — POST /notifications/read-all. */
export function ReadAllButton({ variant }: { variant: "link" | "button" }) {
  const t = useTranslations("account");
  const router = useRouter();
  const [busy, setBusy] = useState(false);
  async function run() {
    setBusy(true);
    try {
      await apiFetch("/notifications/read-all", { method: "POST" });
      router.refresh();
    } finally {
      setBusy(false);
    }
  }
  return variant === "link" ? (
    <button type="button" onClick={run} disabled={busy} className="min-h-11 text-[13px] font-semibold text-primary-d hover:underline max-tab:hidden" data-testid="read-all">
      {t("readAll")}
    </button>
  ) : (
    <Button kind="outline" className="mt-2 w-full tab:hidden" onClick={run} disabled={busy}>
      {t("readAll")}
    </Button>
  );
}

/** S27b — kunlar bo‘yicha guruhlar; o‘qilmagani kulrang fonda va nuqta bilan. Bosilganda o‘qilgan bo‘ladi va buyurtmaga o‘tadi. */
export function NotificationList({ items }: { items: AppNotification[] }) {
  const t = useTranslations("account");
  const locale = useLocale();
  const markRead = useMarkRead();
  const groups: { label: string; items: AppNotification[] }[] = [];
  for (const n of items) {
    const r = relDay(n.created_at);
    const label = r === 0 ? t("dayToday") : r === 1 ? t("dayYesterday") : formatDate(n.created_at, locale);
    const g = groups[groups.length - 1];
    if (g && g.label === label) g.items.push(n);
    else groups.push({ label, items: [n] });
  }
  return (
    <div className="flex flex-col gap-4" data-testid="notifications">
      {groups.map((g) => (
        <section key={g.label} aria-label={g.label}>
          <h2 className="text-sm font-semibold text-ink3">{g.label}</h2>
          <ul className="mt-2.5 flex flex-col gap-2.5">
            {g.items.map((n) => {
              const unread = !n.read_at;
              const title = locale === "ru" && n.title_ru ? n.title_ru : n.title;
              const body = locale === "ru" && n.body_ru ? n.body_ru : n.body;
              return (
                <li key={n.id}>
                  <button
                    type="button"
                    onClick={() => markRead(n.id, n.order_id ? `/profil/buyurtmalar/${n.order_id}` : undefined)}
                    className={cn("flex w-full items-center gap-3.5 rounded-[18px] p-3.5 text-left tab:px-3.5 tab:py-[18px]", unread ? "bg-neutral" : "bg-white hover:bg-neutral/60")}
                    data-testid={unread ? "notif-unread" : "notif-read"}
                  >
                    <span aria-hidden className={cn("flex size-11 shrink-0 items-center justify-center rounded-full text-primary-d", unread ? "bg-white" : "bg-neutral")}>
                      <Icon name={n.order_id ? "box" : "doc"} size={18} />
                    </span>
                    <span className="min-w-0 flex-1">
                      <span className="block truncate text-[15px] font-semibold">{title}</span>
                      <span className="mt-1 block truncate text-[13px] text-ink2">{body}</span>
                    </span>
                    <span className="flex shrink-0 flex-col items-end gap-3 self-start pr-1.5 pt-0.5">
                      <span className="text-xs text-ink3">{formatTime(n.created_at)}</span>
                      {unread && (
                        <span className="size-2.5 rounded-full bg-primary">
                          <span className="sr-only">{t("unread")}</span>
                        </span>
                      )}
                    </span>
                  </button>
                </li>
              );
            })}
          </ul>
        </section>
      ))}
    </div>
  );
}
