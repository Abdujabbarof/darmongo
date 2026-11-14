"use client";

import { useQuery } from "@tanstack/react-query";
import { useTranslations } from "next-intl";
import { useEffect, useState } from "react";
import { Link } from "@/i18n/navigation";
import { apiFetch } from "@/lib/api/client";
import type { Order } from "@/lib/api/types";
import { cn } from "@/lib/cn";
import { formatTime, telHref } from "@/lib/format";
import { type LatLng, pointAlong } from "@/lib/route";
import { Map } from "@/components/site/Map";
import { useSite } from "@/components/site/SiteProvider";
import { buttonClass } from "@/components/ui/Button";
import { Icon } from "@/components/ui/Icon";
import { CancelOrder } from "./CancelOrder";
import { FINAL, OrderDetails, StatusBadge, Timeline, useOrderHead } from "./OrderParts";

/**
 * S20 — kuzatish: GET /orders/{id} har 10 soniyada; yakuniy holatda (yetkazildi, bekor…) to‘xtaydi.
 * Yo‘lda: kuryer yo‘li ko‘chalar bo‘ylab (`/api/order-route/{id}`, bir marta); simulyatsiyada kuryer shu chiziq bo‘ylab
 * `progress` ulushida ko‘rsatiladi. Marshrut xizmati javob bermasa — chiziqsiz, kuryer backend bergan nuqtada.
 * Yakuniy holat (jurnal §29, §30, foydalanuvchi tanlovi): holat kartasi tepasida belgi, sarlavha, «Xaridni davom ettirish» (bosh sahifa) va
 * «Buyurtmalarim». Yetkazildi / berildi — ✓ va «Rahmat!», bosqichlar blok ostida; bekor qilindi (qaytarildi, amalga oshmadi) — ✕, bosqichlarsiz.
 * Mobilda karta xaritadan oldin. Avtomatik o‘tish yo‘q. Sahifa ochiq turganda holat yakuniyga o‘tsa — qisqa xabar.
 * Sarlavha ostidagi holat belgisi ham shu yerda — so‘rov bilan birga yangilanadi (olib ketishda «Olishga tayyor» / «Topshirildi», S23/S24 kabi).
 */
export function OrderTracker({ initial, names }: { initial: Order; names?: Record<number, string> }) {
  const t = useTranslations("order");
  const ta = useTranslations("account");
  const { settings } = useSite();
  const { data: order = initial } = useQuery({
    queryKey: ["order", initial.id],
    queryFn: () => apiFetch<Order>(`/orders/${initial.id}`),
    initialData: initial,
    refetchInterval: (q) => (q.state.data && FINAL.includes(q.state.data.status) ? false : 10_000),
    refetchOnWindowFocus: true,
  });
  const delivery = order.fulfillment === "delivery";
  const courier = delivery && order.status === "in_transit" ? order.courier : null;
  const { data: route } = useQuery({
    queryKey: ["order-route", order.id],
    queryFn: async () => {
      const res = await fetch(`/api/order-route/${order.id}`);
      if (!res.ok) throw new Error(`order-route ${res.status}`);
      return ((await res.json()) as { points: LatLng[] }).points;
    },
    enabled: !!courier,
    staleTime: Infinity,
    retry: 1,
  });
  const path = courier && route && route.length > 1 ? route : undefined;
  const courierAt: LatLng | null = courier ? (courier.simulated && path ? pointAlong(path, courier.progress) : [courier.lat, courier.lng]) : null;

  const head = useOrderHead(order);

  const pins = [
    { id: "branch", lat: order.branch.lat, lng: order.branch.lng, label: t("pinBranch") },
    ...(delivery && order.dest_lat !== null && order.dest_lng !== null ? [{ id: "home", lat: order.dest_lat, lng: order.dest_lng, label: t("home"), active: true, kind: "home" as const }] : []),
    ...(courierAt ? [{ id: "courier", lat: courierAt[0], lng: courierAt[1], label: t("pinCourier"), active: true, kind: "courier" as const }] : []),
  ];
  const code = delivery ? order.handover_code : order.pickup_code;
  const final = FINAL.includes(order.status);
  const done = order.status === "delivered";

  // Sahifa ochiq turganda yakuniy holatga o‘tsa (yetkazildi yoki bekor qilindi — filial ham, mijozning o‘zi ham) — qisqa xabar: holat bloki
  // ekrandan tashqarida bo‘lishi mumkin. Ekran o‘quvchiga holat kartasining o‘zi (aria-live) aytadi, xabar faqat ko‘rinish uchun.
  const [seen, setSeen] = useState(order.status);
  const [toast, setToast] = useState(false);
  if (seen !== order.status) {
    setSeen(order.status);
    if (final && !FINAL.includes(seen)) setToast(true);
  }
  useEffect(() => {
    if (!toast) return;
    const id = setTimeout(() => setToast(false), 6000);
    return () => clearTimeout(id);
  }, [toast]);

  return (
    <>
      <div className="-mt-3 mb-6">
        <StatusBadge status={order.status} fulfillment={order.fulfillment} />
      </div>
      <div className="grid grid-cols-1 gap-5 desk:grid-cols-[480px_minmax(0,1fr)] desk:gap-6">
        <div className={cn("relative h-[300px] overflow-hidden rounded-[22px] bg-map tab:h-[360px] desk:order-2 desk:h-[700px]", final && "order-2")}>
          <Map pins={pins} route={path} labels label={t("mapLabel")} />
          {!final && (
            <p className="pointer-events-none absolute bottom-3 left-3 z-[500] hidden rounded-lg bg-white/90 px-3 py-1.5 text-xs text-ink2 desk:block">{t("mapLive")}</p>
          )}
        </div>
        <div className={cn("flex min-w-0 flex-col gap-4 desk:order-1", final && "order-1")}>
          <section className="rounded-[20px] border border-line p-5 tab:p-6" aria-live="polite">
            {final ? (
              <div className="flex flex-col items-center text-center" data-testid={done ? "order-done" : "order-cancelled"}>
                <span
                  className={cn("flex size-14 items-center justify-center rounded-full", done ? "bg-primary" : "bg-danger-t text-danger")}
                  aria-hidden
                >
                  <Icon name={done ? "check" : "close"} size={28} strokeWidth={2.6} />
                </span>
                <h2 className="mt-4 text-lg font-bold tab:text-xl" data-testid="order-head">
                  {head}
                </h2>
                {done && <p className="mt-1 text-sm text-ink2">{t("thanks")}</p>}
                <div className="mt-5 flex w-full flex-col gap-3">
                  <Link href="/" className={buttonClass("primary", "lg", "w-full")} data-testid="order-continue">
                    {t("continue")}
                  </Link>
                  <Link href="/profil/buyurtmalar" className={buttonClass("outline", "lg", "w-full")} data-testid="order-list">
                    {ta("orders")}
                  </Link>
                </div>
              </div>
            ) : (
              <h2 className="text-lg font-bold tab:text-xl" data-testid="order-head">
                {head}
              </h2>
            )}
            {!final || done ? (
              <div className={cn("mt-6", done && "border-t border-line pt-6")}>
                <Timeline order={order} />
              </div>
            ) : null}
            {!delivery && order.status === "ready" && order.pickup_deadline && (
              <p className="mt-2 text-[13px] text-ink2">{t("holdUntil", { time: formatTime(order.pickup_deadline) })}</p>
            )}
          </section>

          {courier && (
            <section className="flex items-center gap-4 rounded-[20px] bg-neutral p-5" data-testid="courier">
              <span className="flex size-12 shrink-0 items-center justify-center rounded-full bg-line2">
                <Icon name="scooter" size={22} />
              </span>
              <span className="min-w-0">
                <span className="block text-base font-bold">{t("courier", { name: courier.name })}</span>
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
        {toast && (
          <div
            aria-hidden
            className="fixed inset-x-[var(--pad)] bottom-[calc(16px+var(--bottom-nav-h)+env(safe-area-inset-bottom))] z-40 mx-auto max-w-[480px] tab:bottom-6"
            data-testid={done ? "order-done-toast" : "order-cancel-toast"}
          >
            <div className="flex min-h-[56px] items-center gap-3 rounded-[18px] bg-ink px-5 py-2 text-white shadow-lg">
              <Icon name={done ? "check" : "close"} size={18} strokeWidth={2.4} className={cn("shrink-0", done ? "text-primary" : "text-danger")} />
              <span className="min-w-0 flex-1 text-sm font-medium">{head}</span>
            </div>
          </div>
        )}
      </div>
    </>
  );
}
