import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { redirect } from "@/i18n/navigation";
import { orderNames } from "@/lib/order-names";
import { getOrder } from "@/lib/order-server";
import { StatusBadge } from "@/components/order/OrderParts";
import { OrderTracker } from "@/components/order/OrderTracker";
import { PageTop } from "@/components/ui/PageTop";

// S20 — Buyurtmani kuzatish: GET /orders/{id}, 10 soniyada yangilanadi, yakuniy holatda to‘xtaydi.
type P = { params: Promise<{ locale: string; id: string }> };

export async function generateMetadata({ params }: P): Promise<Metadata> {
  const { locale, id } = await params;
  const t = await getTranslations({ locale, namespace: "order" });
  return { title: t("trackTitle", { id }), robots: { index: false, follow: false } };
}

export default async function TrackPage({ params }: P) {
  const { locale, id } = await params;
  setRequestLocale(locale);
  const order = await getOrder(/^\d+$/.test(id) ? Number(id) : 0);
  if (order === "auth") redirect({ href: `/kirish?next=${encodeURIComponent(`/buyurtma/${id}`)}`, locale });
  if (!order || order === "auth") notFound();
  const [t, names] = await Promise.all([getTranslations("order"), orderNames(order, locale)]);
  return (
    <div className="container-dg pb-12">
      <PageTop
        crumbs={[{ href: "/profil", label: t("crumbProfile") }, { href: "/profil/buyurtmalar", label: t("crumbOrders") }, { label: `№ ${order.number}` }]}
        title={t("orderNo", { number: order.number })}
      />
      <div className="-mt-3 mb-6">
        <StatusBadge status={order.status} />
      </div>
      <OrderTracker initial={order} names={names} />
    </div>
  );
}
