"use client";

import { useQuery } from "@tanstack/react-query";
import { useTranslations } from "next-intl";
import { apiFetch } from "@/lib/api/client";
import type { Order } from "@/lib/api/types";
import { formatTime, telHref } from "@/lib/format";
import { Map } from "@/components/site/Map";
import { useSite } from "@/components/site/SiteProvider";
import { buttonClass } from "@/components/ui/Button";
import { Icon } from "@/components/ui/Icon";
import { CancelOrder } from "./CancelOrder";
import { FINAL, OrderDetails, Timeline } from "./OrderParts";

/** S20 — kuzatish: GET /orders/{id} har 10 soniyada; yakuniy holatda (yetkazildi, bekor…) to‘xtaydi. */
export function OrderTracker({ initial, names }: { initial: Order; names?: Record<number, string> }) {
  const t = useTranslations("order");
  const { settings } = useSite();
  const { data: order = initial } = useQuery({
    queryKey: ["order", initial.id],
    queryFn: () => apiFetch<Order>(`/orders/${initial.id}`),
    initialData: initial,
    refetchInterval: (q) => (q.state.data && FINAL.includes(q.state.data.status) ? false : 10_000),
    refetchOnWindowFocus: true,
  });
  const delivery = order.fulfillment === "delivery";
  const eta = new Date(new Date(order.created_at).getTime() + order.eta_minutes * 60_000);

  let head: string;
  if (order.status === "cancelled" || order.status === "failed" || order.status === "returned") head = t("headCancelled");
  else if (order.status === "delivered") head = delivery ? t("headDelivered") : t("headHanded");
  else if (order.status === "awaiting_payment") head = t("headAwaiting");
  else if (delivery && order.status === "in_transit")
    head = t("headMinutes", { minutes: Math.max(1, Math.round(order.courier?.remaining_minutes_estimate ?? order.eta_minutes)) });
  else if (order.status === "ready") head = delivery ? t("headReadyCourier") : t("headReadyPickup");
  else head = delivery ? t("headArrive", { time: formatTime(eta) }) : t("headReadyAt", { time: formatTime(eta) });

  const pins = [
    { id: "branch", lat: order.branch.lat, lng: order.branch.lng, label: t("pinBranch") },
    ...(delivery && order.dest_lat !== null && order.dest_lng !== null ? [{ id: "home", lat: order.dest_lat, lng: order.dest_lng, label: t("home"), active: true }] : []),
    ...(delivery && order.courier && order.status === "in_transit" ? [{ id: "courier", lat: order.courier.lat, lng: order.courier.lng, label: t("pinCourier"), active: true }] : []),
  ];
  const code = delivery ? order.handover_code : order.pickup_code;
  const final = FINAL.includes(order.status);

  return (
    <div className="grid grid-cols-1 gap-5 desk:grid-cols-[480px_minmax(0,1fr)] desk:gap-6">
      <div className="relative h-[300px] overflow-hidden rounded-[22px] bg-map tab:h-[360px] desk:order-2 desk:h-[700px]">
        <Map pins={pins} label={t("mapLabel")} />
        <p className="pointer-events-none absolute bottom-3 left-3 z-[500] hidden rounded-lg bg-white/90 px-3 py-1.5 text-xs text-ink2 desk:block">{t("mapLive")}</p>
      </div>
      <div className="flex min-w-0 flex-col gap-4 desk:order-1">
        <section className="rounded-[20px] border border-line p-5 tab:p-6" aria-live="polite">
          <h2 className="text-lg font-bold tab:text-xl" data-testid="order-head">
            {head}
          </h2>
          {!final || order.status === "delivered" ? (
            <div className="mt-6">
              <Timeline order={order} />
            </div>
          ) : null}
          {!delivery && order.status === "ready" && order.pickup_deadline && (
            <p className="mt-2 text-[13px] text-ink2">{t("holdUntil", { time: formatTime(order.pickup_deadline) })}</p>
          )}
        </section>

        {delivery && order.courier && order.status === "in_transit" && (
          <section className="flex items-center gap-4 rounded-[20px] bg-neutral p-5" data-testid="courier">
            <span className="flex size-12 shrink-0 items-center justify-center rounded-full bg-line2">
              <Icon name="scooter" size={22} />
            </span>
            <span className="min-w-0">
              <span className="block text-base font-bold">{t("courier", { name: order.courier.name })}</span>
              <span className="block text-[13px] text-ink2">{t("courierSub")}</span>
            </span>
          </section>
        )}

        {code && !final && (
          <section className="flex flex-wrap items-end justify-between gap-3 rounded-[20px] bg-soft p-5">
            <div>
              <p className="text-sm text-ink2">{delivery ? t("tellCourier") : t("tellBranch")}</p>
              <p className="mt-1 text-[32px] font-bold tracking-[0.2em]" data-testid="track-code">
                {code}
              </p>
            </div>
            <p className="text-xs text-ink2">{delivery ? t("noCodeNoOrder") : t("hold", { hours: 24 })}</p>
          </section>
        )}
        {order.has_rx && !delivery && !final && <p className="rounded-xl bg-danger-t px-4 py-3 text-[13px]">{t("rxReminder")}</p>}

        <OrderDetails order={order} names={names} />
        <CancelOrder order={order} />

        {settings?.support_phone && (
          <a href={telHref(settings.support_phone)} className={buttonClass("outline", "lg", "w-full")}>
            {t("help")}
          </a>
        )}
      </div>
    </div>
  );
}
