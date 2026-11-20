"use client";

import { useQuery } from "@tanstack/react-query";
import { useLocale, useTranslations } from "next-intl";
import { Link } from "@/i18n/navigation";
import { apiFetch } from "@/lib/api/client";
import type { Order } from "@/lib/api/types";
import { formatPrice, formatTime, shortBranchName } from "@/lib/format";
import { capital, unitName } from "@/lib/product";
import { ProductThumb } from "@/components/catalog/ProductThumb";
import { CancelOrder } from "@/components/order/CancelOrder";
import { FINAL, RouteLink, StatusBadge, Timeline, useOrderHead } from "@/components/order/OrderParts";
import { Button, buttonClass } from "@/components/ui/Button";
import { useReorder } from "./OrderCard";

/**
 * S24 — buyurtma tafsiloti (screens_c.py `order_detail`): holat va shkala, olish/yetkazish bloki, mahsulotlar,
 * o‘ngda to‘lov kartasi. GET /orders/{id} — yakuniy holatgacha 10 soniyada yangilanadi; bekor qilish (M7) faqat can_cancel.
 * Olib ketishda — «Yandex’da yo‘l» (W-60); qator fotolari — serverda mahsulotlar ro‘yxatidan (`images`, W-59).
 */
export function OrderDetail({ initial, names, images }: { initial: Order; names?: Record<number, string>; images?: Record<number, string> }) {
  const t = useTranslations("account");
  const to = useTranslations("order");
  const tp = useTranslations("pdp");
  const locale = useLocale();
  const { data: order = initial } = useQuery({
    queryKey: ["order", initial.id],
    queryFn: () => apiFetch<Order>(`/orders/${initial.id}`),
    initialData: initial,
    refetchInterval: (q) => (q.state.data && FINAL.includes(q.state.data.status) ? false : 10_000),
  });
  const head = useOrderHead(order);
  const { reorder, busy, failed } = useReorder();
  const delivery = order.fulfillment === "delivery";
  const final = FINAL.includes(order.status);
  const code = delivery ? order.handover_code : order.pickup_code;
  const units = order.items.reduce((s, x) => s + x.qty, 0);
  const method = order.payment_method === "cash" ? to("payAtBranch") : to(`pm_${order.payment_method}`);
  const extra = [order.apartment && to("apartment", { n: order.apartment }), order.entrance && t("entrance", { n: order.entrance }), order.floor && t("floor", { n: order.floor })]
    .filter(Boolean)
    .join(", ");

  return (
    <div data-testid="order-detail">
      <StatusBadge status={order.status} fulfillment={order.fulfillment} />
      <div className="mt-4 grid grid-cols-1 gap-4 desk:grid-cols-[minmax(0,1fr)_340px] desk:gap-5">
        <div className="flex min-w-0 flex-col gap-4">
          <section className="rounded-[22px] border border-line p-5 tab:p-6" aria-live="polite">
            <h2 className="text-lg font-semibold" data-testid="order-head">
              {order.status === "confirmed" ? to("acceptedTitle") : head}
            </h2>
            {order.can_cancel && <p className="mt-1.5 text-[13px] text-ink2">{t("cancelHint")}</p>}
            {(!final || order.status === "delivered") && (
              <div className="mt-5">
                <Timeline order={order} />
              </div>
            )}
          </section>

          <section className="rounded-[22px] bg-neutral p-5 tab:px-6" data-testid="order-place">
            <h2 className="text-base font-semibold">
              {delivery ? t("deliveryTo", { address: order.address }) : to("pickupAt", { branch: shortBranchName(order.branch.name) })}
            </h2>
            <p className="mt-1.5 text-[13px] text-ink2">
              {delivery ? extra || t("courierFrom", { branch: shortBranchName(order.branch.name) }) : `${order.branch.address}. ${order.branch.is_24_7 ? t("open247") : ""}`}
            </p>
            {!delivery && !final && <RouteLink lat={order.branch.lat} lng={order.branch.lng} className="mt-2" />}
            {code && !final && (
              <p className="mt-3 text-[13px] font-semibold text-primary-d" data-testid="detail-code">
                {delivery
                  ? t("handoverLine", { code })
                  : order.pickup_deadline
                    ? t("pickupLineUntil", { code, time: formatTime(order.pickup_deadline) })
                    : t("pickupLine", { code, hours: 24 })}
              </p>
            )}
          </section>

          <ul className="flex flex-col gap-3.5" aria-label={t("items")}>
            {order.items.map((it) => (
              <li key={`${it.product_id}:${it.mode}`} className="flex items-start gap-3.5">
                <ProductThumb src={images?.[it.product_id]} className="size-14 rounded-xl" />
                <div className="min-w-0 flex-1">
                  <Link href={`/mahsulot/${it.product_id}`} className="line-clamp-2 text-sm hover:text-primary-d">
                    {names?.[it.product_id] ?? it.name}
                  </Link>
                  <p className="mt-1 text-xs text-ink2">
                    {t("lineMeta", { mode: it.mode === "unit" ? capital(unitName(it, locale)) : tp("pack"), qty: it.qty })}
                  </p>
                </div>
                <span className="shrink-0 pt-0.5 text-sm font-semibold">{formatPrice(it.line_total, locale)}</span>
              </li>
            ))}
          </ul>
        </div>

        <aside className="self-start rounded-3xl bg-neutral p-5 tab:p-[22px]" aria-labelledby="pay-title">
          <h2 id="pay-title" className="text-lg font-semibold">
            {t("payment")}
          </h2>
          <dl className="mt-4 space-y-2 text-sm">
            <div className="flex justify-between gap-3">
              <dt className="text-ink2">{t("goods", { count: units })}</dt>
              <dd>{formatPrice(order.subtotal, locale)}</dd>
            </div>
            <div className="flex justify-between gap-3">
              <dt className="text-ink2">{delivery ? to("deliveryFee") : t("pickup")}</dt>
              <dd>{!delivery || order.delivery_fee === 0 ? to("free") : formatPrice(order.delivery_fee, locale)}</dd>
            </div>
            <div className="flex justify-between gap-3">
              <dt className="text-ink2">{t("method")}</dt>
              <dd className="text-right">{method}</dd>
            </div>
          </dl>
          <p className="mt-4 flex items-baseline justify-between border-t border-line2 pt-4">
            <span className="text-[17px] font-semibold">{to("total")}</span>
            <span className="text-[19px] font-semibold">{formatPrice(order.total, locale)}</span>
          </p>
          <div className="mt-5 flex flex-col gap-2.5">
            {!final && delivery && (
              <Link href={`/buyurtma/${order.id}`} className={buttonClass("primary", "md", "w-full")}>
                {t("track")}
              </Link>
            )}
            {order.status === "delivered" && (
              <Button className="w-full" onClick={() => reorder(order.id, order.items)} disabled={busy} data-testid="reorder">
                {t("reorder")}
              </Button>
            )}
            <CancelOrder order={order} kind="danger" />
            <Link href="/kontaktlar" className={buttonClass("outline", "md", "w-full")}>
              {t("help")}
            </Link>
          </div>
          {failed && (
            <p role="alert" className="mt-3 text-[13px] text-danger">
              {t("reorderFailed")}
            </p>
          )}
          <p className="mt-4 text-xs leading-4 text-ink2">
            {order.status === "delivered" ? (
              <Link href="/profil/cheklar" className="font-semibold text-primary-d underline underline-offset-2">
                {t("receiptsLink")}
              </Link>
            ) : (
              t("receiptLater")
            )}
          </p>
        </aside>
      </div>
    </div>
  );
}
