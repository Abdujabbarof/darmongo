import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Link, redirect } from "@/i18n/navigation";
import { formatTime, shortBranchName } from "@/lib/format";
import { getOrder } from "@/lib/order-server";
import { CodeBoxes, RouteLink } from "@/components/order/OrderParts";
import { StepsBar } from "@/components/checkout/Parts";
import { Map } from "@/components/site/Map";
import { buttonClass } from "@/components/ui/Button";
import { Icon } from "@/components/ui/Icon";

// S19 — Buyurtma qabul qilindi: GET /orders/{id}. Olib ketishda — olish kodi va filial xaritasi.
type P = { params: Promise<{ locale: string; id: string }> };

export async function generateMetadata({ params }: P): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "order" });
  return { title: t("acceptedTitle"), robots: { index: false, follow: false } };
}

export default async function AcceptedPage({ params }: P) {
  const { locale, id } = await params;
  setRequestLocale(locale);
  const order = await getOrder(/^\d+$/.test(id) ? Number(id) : 0);
  if (order === "auth") redirect({ href: `/kirish?next=${encodeURIComponent(`/buyurtma/${id}/qabul-qilindi`)}`, locale });
  if (!order || order === "auth") notFound();
  const t = await getTranslations("order");
  const pickup = order.fulfillment === "pickup";
  const eta = new Date(new Date(order.created_at).getTime() + order.eta_minutes * 60_000);
  const branch = shortBranchName(order.branch.name);
  const code = pickup ? order.pickup_code : order.handover_code;

  return (
    <div className="container-dg pb-12 pt-[18px] tab:pt-7">
      <StepsBar active={3} />
      <div className="mx-auto mt-8 max-w-[640px] tab:mt-10" data-testid="order-accepted">
        <div className="flex flex-col items-center text-center">
          <span className="flex size-16 items-center justify-center rounded-full bg-primary tab:size-20">
            <Icon name="check" size={40} strokeWidth={2.6} className="size-8 tab:size-10" />
          </span>
          <h1 className="mt-4 text-2xl font-bold tab:mt-6 tab:text-[30px]">{t("acceptedTitle")}</h1>
          <p className="mt-2 text-sm text-ink2">{t("acceptedText", { number: order.number })}</p>
        </div>

        <section className="mt-8 rounded-[22px] border border-line p-5 tab:p-6">
          <h2 className="text-[17px] font-bold">{pickup ? t("pickupAt", { branch }) : t("deliveryTo")}</h2>
          <p className="mt-1.5 text-[13px] text-ink2">{pickup ? order.branch.address : order.address}</p>
          {pickup && <RouteLink lat={order.branch.lat} lng={order.branch.lng} className="mt-2" />}
          <ul className="mt-4 space-y-3 text-sm">
            <li className="flex items-center gap-2.5">
              <Icon name="clock" size={16} className="text-primary-d" />
              {pickup ? t("readyAt", { time: formatTime(eta) }) : t("arriveAt", { time: formatTime(eta) })}
            </li>
            <li className="flex items-center gap-2.5">
              <Icon name={pickup ? "box" : "scooter"} size={16} className="text-primary-d" />
              {pickup ? t("hold", { hours: 24 }) : t("collectsFrom", { branch })}
            </li>
          </ul>
          {code && (
            <div className="mt-5 text-center">
              <p className="text-[13px] text-ink2">{pickup ? t("pickupCode") : t("handoverCode")}</p>
              <div className="mt-2">
                <CodeBoxes code={code} size="md" className="justify-center" testId="order-code" />
              </div>
            </div>
          )}
          {order.has_rx && (
            <p className="mt-5 rounded-xl bg-danger-t px-4 py-3 text-[13px]" data-testid="rx-reminder">
              {t("rxReminder")}
            </p>
          )}
          <div className="relative mt-5 h-[180px] overflow-hidden rounded-2xl bg-map">
            <Map
              label={t("mapLabel")}
              pins={[
                { id: "b", lat: order.branch.lat, lng: order.branch.lng, label: branch, active: pickup },
                ...(!pickup && order.dest_lat !== null && order.dest_lng !== null ? [{ id: "d", lat: order.dest_lat, lng: order.dest_lng, label: t("home"), active: true, kind: "home" as const }] : []),
              ]}
            />
          </div>
        </section>

        <div className="mt-7 flex flex-col gap-3 tab:flex-row tab:gap-3.5">
          <Link href={`/buyurtma/${order.id}`} prefetch={false} className={buttonClass("primary", "lg", "flex-1")} data-testid="track-order">
            {t("track")}
          </Link>
          <Link href="/katalog" className={buttonClass("outline", "lg", "flex-1")}>
            {t("continue")}
          </Link>
        </div>

        <aside className="mt-10 flex items-center gap-4 rounded-[18px] bg-neutral p-5">
          <Icon name="phone" size={26} className="shrink-0 text-primary-d" />
          <span>
            <span className="block text-[15px] font-bold">{t("appTitle")}</span>
            <span className="block text-xs text-ink2">{t("appSoon")}</span>
          </span>
        </aside>
      </div>
    </div>
  );
}
