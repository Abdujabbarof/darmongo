"use client";

import { useLocale, useTranslations } from "next-intl";
import { useState } from "react";
import { useRouter } from "@/i18n/navigation";
import { apiFetch } from "@/lib/api/client";
import type { AppNotification } from "@/lib/api/types";
import { cn } from "@/lib/cn";
import { formatDate, formatTime, relDay } from "@/lib/format";
import { Button } from "@/components/ui/Button";
import { Dialog } from "@/components/ui/Dialog";
import { Icon } from "@/components/ui/Icon";
import { useMarkRead } from "./CabinetActions";

/**
 * «Hammasini o‘qilgan deb belgilash» — tasdiq oynasidan keyin POST /notifications/read-all (foydalanuvchi talabi, jurnal §27; ilova bilan bir xil).
 * link — planshet va desktopda sarlavha o‘ngidagi havola (dizayn); icon — mobilda sarlavha yonidagi ✓✓ tugma (dizayndagi pastki katta tugma o‘rniga).
 * Xato bo‘lsa oyna yopilmaydi — xabar va qayta urinish.
 */
export function ReadAll({ variant }: { variant: "link" | "icon" }) {
  const t = useTranslations("account");
  const router = useRouter();
  const [open, setOpen] = useState(false);
  const [busy, setBusy] = useState(false);
  const [err, setErr] = useState(false);
  const titleId = `read-all-title-${variant}`;
  function show() {
    setErr(false);
    setOpen(true);
  }
  async function run() {
    setBusy(true);
    setErr(false);
    try {
      await apiFetch("/notifications/read-all", { method: "POST" });
      setOpen(false);
      router.refresh();
    } catch {
      setErr(true);
    } finally {
      setBusy(false);
    }
  }
  return (
    <>
      {variant === "link" ? (
        <button type="button" onClick={show} className="min-h-11 text-[13px] font-semibold text-primary-d hover:underline max-tab:hidden" data-testid="read-all">
          {t("readAll")}
        </button>
      ) : (
        <button
          type="button"
          onClick={show}
          aria-label={t("readAll")}
          title={t("readAll")}
          className="flex size-11 items-center justify-center rounded-full text-ink hover:bg-neutral tab:hidden"
          data-testid="read-all-icon"
        >
          <Icon name="check-double" size={24} />
        </button>
      )}
      <Dialog open={open} onClose={() => setOpen(false)} labelledBy={titleId} width={480}>
        <h2 id={titleId} className="text-[22px] font-extrabold leading-7">
          {t("readAllTitle")}
        </h2>
        <p className="mt-2 text-sm text-ink2">{t("readAllText")}</p>
        {err && (
          <p role="alert" className="mt-3 text-[13px] text-danger">
            {t("readAllFailed")}
          </p>
        )}
        <div className="mt-5 flex flex-col gap-3 tab:flex-row">
          <Button size="lg" className="flex-1" onClick={run} disabled={busy} data-testid="read-all-confirm">
            {t("readAllYes")}
          </Button>
          <Button kind="outline" size="lg" className="flex-1" onClick={() => setOpen(false)}>
            {t("back")}
          </Button>
        </div>
      </Dialog>
    </>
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
