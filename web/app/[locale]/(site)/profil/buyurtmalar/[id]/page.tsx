import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { redirect } from "@/i18n/navigation";
import { requireMe } from "@/lib/account-server";
import { orderProducts } from "@/lib/order-names";
import { getOrder } from "@/lib/order-server";
import { AccountFrame } from "@/components/account/AccountFrame";
import { OrderDetail } from "@/components/account/OrderDetail";

// S24 — Buyurtma tafsiloti (kabinet ichida) + M7 bekor qilish.
type P = { params: Promise<{ locale: string; id: string }> };

export async function generateMetadata({ params }: P): Promise<Metadata> {
  const { locale, id } = await params;
  const t = await getTranslations({ locale, namespace: "order" });
  return { title: t("trackTitle", { id }), robots: { index: false, follow: false } };
}

export default async function OrderDetailPage({ params }: P) {
  const { locale, id } = await params;
  setRequestLocale(locale);
  const here = `/profil/buyurtmalar/${id}`;
  const me = await requireMe(locale, here);
  const order = await getOrder(/^\d+$/.test(id) ? Number(id) : 0);
  if (order === "auth") redirect({ href: `/kirish?next=${encodeURIComponent(here)}`, locale });
  if (!order || order === "auth") notFound();
  const [t, to, info] = await Promise.all([getTranslations("account"), getTranslations("order"), orderProducts(order, locale)]);
  return (
    <AccountFrame me={me} active="orders" title={to("orderNo", { number: order.number })} crumbs={[{ href: "/profil/buyurtmalar", label: t("orders") }]} testId="s24">
      <OrderDetail initial={order} names={info.names} images={info.images} />
    </AccountFrame>
  );
}
