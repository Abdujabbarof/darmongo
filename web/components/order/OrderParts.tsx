import { useLocale, useTranslations } from "next-intl";
import type { Order, OrderStatus } from "@/lib/api/types";
import { cn } from "@/lib/cn";
import { formatPrice, formatTime, yandexRouteUrl } from "@/lib/format";
import { Icon } from "@/components/ui/Icon";

// Buyurtma bloklari (S19, S20; 4-bosqichda S24 ham) — server va brauzer komponentlari uchun umumiy.

export const FINAL: OrderStatus[] = ["delivered", "cancelled", "failed", "returned"];

/** Holat sarlavhasi (S20, S24): «Buyurtma qabul qilindi», «~12 daqiqada yetib keladi» … */
export function useOrderHead(order: Order): string {
  const t = useTranslations("order");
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
  return head;
}


/** Kod kataklari: olish kodi (filialda) yoki topshirish kodi (kuryerga). */
export function CodeBoxes({ code, size = "lg", className, testId }: { code: string; size?: "lg" | "md"; className?: string; testId?: string }) {
  return (
    <p className={cn("flex", size === "lg" ? "gap-2.5" : "gap-2", className)} data-testid={testId} aria-label={code.split("").join(" ")}>
      {code.split("").map((d, i) => (
        <span
          key={i}
          aria-hidden
          className={cn(
            "flex items-center justify-center rounded-[14px] bg-soft font-bold",
            size === "lg" ? "h-[62px] w-[52px] text-[28px]" : "h-12 w-10 text-2xl",
          )}
        >
          {d}
        </span>
      ))}
    </p>
  );
}

export function StatusBadge({ status, fulfillment }: { status: OrderStatus; fulfillment?: Order["fulfillment"] }) {
  const t = useTranslations("order");
  const key = fulfillment === "pickup" && (status === "ready" || status === "delivered") ? `status_${status}_pickup` : `status_${status}`;
  const tone = status === "cancelled" || status === "failed" || status === "returned" ? "bg-danger-t text-danger" : status === "delivered" ? "bg-neutral text-ink" : "bg-soft text-primary-d";
  return (
    <span className={cn("inline-flex h-7 items-center rounded-lg px-2.5 text-xs font-bold", tone)} data-testid="order-status">
      {t(key)}
    </span>
  );
}

/** Holatlar shkalasi (screens_b.py `timeline`). */
export function Timeline({ order }: { order: Order }) {
  const t = useTranslations("order");
  const delivery = order.fulfillment === "delivery";
  const at = (s: OrderStatus) => order.events.find((e) => e.status === s)?.created_at ?? null;
  const steps: { key: string; label: string; time: string | null }[] = [
    { key: "confirmed", label: t("stepAccepted"), time: at("confirmed") ?? order.created_at },
    { key: "picking", label: t("stepPicking"), time: at("picking") },
    { key: "ready", label: delivery ? t("stepReady") : t("status_ready_pickup"), time: order.ready_at ?? at("ready") },
    ...(delivery ? [{ key: "in_transit", label: t("stepTransit"), time: order.in_transit_at ?? at("in_transit") }] : []),
    { key: "delivered", label: delivery ? t("stepDelivered") : t("status_delivered_pickup"), time: order.delivered_at ?? at("delivered") },
  ];
  const idx = order.status === "awaiting_payment" ? 0 : steps.findIndex((s) => s.key === order.status);
  const finished = order.status === "delivered";
  // Taxminiy vaqt: yetkazishda — yetib kelish (oxirgi qadam), olib ketishda — «Olishga tayyor» (S24 dizayni).
  const etaStep = delivery ? steps.length - 1 : 2;
  const eta = new Date(new Date(order.created_at).getTime() + order.eta_minutes * 60_000);
  return (
    <ol className="space-y-0" data-testid="timeline">
      {steps.map((s, i) => {
        const done = i < idx || (finished && i === idx);
        const cur = i === idx && !finished;
        const last = i === steps.length - 1;
        return (
          <li key={s.key} className="relative flex min-h-[58px] gap-3.5" aria-current={cur ? "step" : undefined}>
            {!last && <span aria-hidden className={cn("absolute left-[11px] top-6 h-[calc(100%-24px)] w-0.5", i < idx ? "bg-primary" : "bg-line2")} />}
            <span
              aria-hidden
              className={cn(
                "relative flex size-6 shrink-0 items-center justify-center rounded-full",
                done ? "bg-primary" : cur ? "border-[3px] border-primary bg-white" : "border-2 border-line2 bg-white",
              )}
            >
              {done && <Icon name="check" size={14} strokeWidth={2.4} />}
              {cur && <span className="size-2.5 rounded-full bg-primary" />}
            </span>
            <span className="flex flex-1 justify-between gap-3 pt-0.5">
              <span className={cn("text-[15px]", cur ? "font-bold" : done ? "" : "text-ink3")}>{s.label}</span>
              <span className="text-[13px] text-ink2">
                {s.time && (done || cur) ? formatTime(s.time) : i === etaStep && !finished ? t("approx", { time: formatTime(eta) }) : ""}
              </span>
            </span>
          </li>
        );
      })}
    </ol>
  );
}

/** Filialgacha yo‘l (S19, S20 — olib ketish; foydalanuvchi talabi, jurnal W-57): Yandex Xaritalar, yangi oynada. */
export function RouteLink({ lat, lng, className }: { lat: number; lng: number; className?: string }) {
  const t = useTranslations("order");
  return (
    <a
      href={yandexRouteUrl(lat, lng)}
      target="_blank"
      rel="noopener noreferrer"
      className={cn(
        "tap-44 relative inline-flex items-center gap-1.5 text-sm font-semibold text-primary-d underline underline-offset-2 hover:text-ink",
        className,
      )}
      data-testid="route-link"
    >
      <Icon name="pin" size={16} className="shrink-0" />
      {t("yandexRoute")}
      <span className="sr-only">{t("newTab")}</span>
    </a>
  );
}

/** Buyurtma tafsilotlari: manzil / filial, to‘lov, qatorlar, jami. */
export function OrderDetails({ order, names }: { order: Order; names?: Record<number, string> }) {
  const t = useTranslations("order");
  const locale = useLocale();
  const place =
    order.fulfillment === "delivery"
      ? [order.address, order.apartment && t("apartment", { n: order.apartment })].filter(Boolean).join(", ")
      : `${order.branch.name.replace(/^DarmonGo\s*[—–-]\s*/, "DarmonGo ")}, ${order.branch.address}`;
  // Bekor qilinganda backend to‘lov holatini o‘zgartiradi: onlayn `paid` → `refunded`, naqd `cash_on_delivery` → `not_charged` (jurnal §30).
  const method = t(`pm_${order.payment_method}`);
  const pay =
    order.payment_status === "paid"
      ? t("paid", { method })
      : order.payment_status === "refunded"
        ? t("refunded", { method })
        : order.payment_method === "cash" && order.payment_status !== "not_charged"
          ? t("payAtBranch")
          : t("unpaid", { method });
  return (
    <section className="rounded-[20px] border border-line p-5 tab:p-6" aria-labelledby="details-title" data-testid="order-details">
      <h2 id="details-title" className="text-[17px] font-bold">
        {t("details")}
      </h2>
      <dl className="mt-4 space-y-3 text-sm">
        <div>
          <dt className="text-xs text-ink2">{order.fulfillment === "delivery" ? t("address") : t("branch")}</dt>
          <dd className="mt-1">{place}</dd>
          {order.fulfillment === "pickup" && !FINAL.includes(order.status) && (
            <dd className="mt-2">
              <RouteLink lat={order.branch.lat} lng={order.branch.lng} />
            </dd>
          )}
        </div>
        <div>
          <dt className="text-xs text-ink2">{t("payment")}</dt>
          <dd className="mt-1" data-testid="order-pay">
            {pay}
          </dd>
        </div>
      </dl>
      <ul className="mt-4 space-y-2 text-[13px]">
        {order.items.map((it) => (
          <li key={`${it.product_id}:${it.mode}`} className="flex justify-between gap-3">
            <span className="min-w-0 truncate">
              {names?.[it.product_id] ?? it.name} × {it.qty}
            </span>
            <span className="shrink-0 font-bold">{formatPrice(it.line_total, locale)}</span>
          </li>
        ))}
        {order.fulfillment === "delivery" && (
          <li className="flex justify-between gap-3 text-ink2">
            <span>{t("deliveryFee")}</span>
            <span className="shrink-0">{order.delivery_fee === 0 ? t("free") : formatPrice(order.delivery_fee, locale)}</span>
          </li>
        )}
      </ul>
      <p className="mt-4 flex items-baseline justify-between border-t border-line pt-4">
        <span className="text-base font-bold">{t("total")}</span>
        <span className="text-lg font-bold">{formatPrice(order.total, locale)}</span>
      </p>
    </section>
  );
}
