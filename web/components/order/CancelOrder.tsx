"use client";

import { useQueryClient } from "@tanstack/react-query";
import { useTranslations } from "next-intl";
import { useState } from "react";
import { apiFetch, ClientApiError } from "@/lib/api/client";
import type { Order } from "@/lib/api/types";
import { telHref } from "@/lib/format";
import { ProblemCard } from "@/components/checkout/Parts";
import { useSite } from "@/components/site/SiteProvider";
import { Button } from "@/components/ui/Button";
import { Dialog } from "@/components/ui/Dialog";
import { Icon } from "@/components/ui/Icon";

/** M7 — buyurtmani bekor qilish (faqat can_cancel: qabul qilingan yoki to‘lov kutilayotgan). POST /orders/{id}/cancel. */
export function CancelOrder({ order, kind = "ghost" }: { order: Order; kind?: "ghost" | "danger" }) {
  const t = useTranslations("cancel");
  const { settings } = useSite();
  const qc = useQueryClient();
  const [open, setOpen] = useState(false);
  const [busy, setBusy] = useState(false);
  const [err, setErr] = useState<string | null>(null);

  async function confirm() {
    setBusy(true);
    setErr(null);
    try {
      const o = await apiFetch<Order>(`/orders/${order.id}/cancel`, { method: "POST" });
      qc.setQueryData(["order", order.id], o);
      setOpen(false);
    } catch (e) {
      setErr(e instanceof ClientApiError ? e.code : "network_error");
      setOpen(false);
      void qc.invalidateQueries({ queryKey: ["order", order.id] });
    } finally {
      setBusy(false);
    }
  }

  return (
    <>
      {order.can_cancel && (
        <Button kind={kind} className={kind === "ghost" ? "w-full text-danger hover:bg-danger-t" : "w-full"} onClick={() => setOpen(true)} data-testid="cancel-open">
          {t("button")}
        </Button>
      )}
      {err && (
        <ProblemCard
          kind={err === "invalid_status_transition" ? "info" : err === "network_error" ? "net" : "danger"}
          title={err === "invalid_status_transition" ? t("lateTitle") : err === "network_error" ? t("netTitle") : t("failTitle")}
          text={err === "invalid_status_transition" ? t("lateText") : undefined}
          actions={
            err === "invalid_status_transition" && settings?.support_phone
              ? [{ label: t("help"), onClick: () => window.open(telHref(settings.support_phone), "_self") }]
              : err === "network_error"
                ? [{ label: t("retry"), onClick: confirm }]
                : []
          }
          testId="cancel-error"
        />
      )}
      <Dialog open={open} onClose={() => setOpen(false)} labelledBy="cancel-title" width={520}>
        <span className="flex size-[52px] items-center justify-center rounded-full bg-danger-t text-danger">
          <Icon name="alert" size={24} />
        </span>
        <h2 id="cancel-title" className="mt-4 text-[22px] font-extrabold leading-7">
          {t("title")}
        </h2>
        <p className="mt-2 text-sm leading-5 text-ink2">{t(order.payment_status === "paid" ? "textPaid" : "text", { number: order.number })}</p>
        <div className="mt-5 flex flex-col gap-3 tab:flex-row">
          <Button kind="danger" size="lg" className="flex-1" onClick={confirm} disabled={busy} data-testid="cancel-confirm">
            {t("yes")}
          </Button>
          <Button kind="outline" size="lg" className="flex-1" onClick={() => setOpen(false)}>
            {t("no")}
          </Button>
        </div>
      </Dialog>
    </>
  );
}
