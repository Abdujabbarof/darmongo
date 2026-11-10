import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { notFound } from "next/navigation";
import { requireStaff, staffApi } from "@/lib/admin-server";
import type { AdminOrder } from "@/lib/api/admin-types";
import { OrderCard } from "@/components/admin/OrderCard";

type Props = { params: Promise<{ id: string }> };

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { id } = await params;
  const o = await staffApi<AdminOrder>(`/admin/orders/${encodeURIComponent(id)}`);
  return { title: o ? (await getTranslations("admin"))("orderTitle", { number: o.number }) : undefined };
}

// A10 — buyurtma kartasi (filial xodimi faqat o‘z filiali buyurtmasini ochadi — boshqasi 404).
export default async function OrderPage({ params }: Props) {
  await requireStaff();
  const { id } = await params;
  const o = await staffApi<AdminOrder>(`/admin/orders/${encodeURIComponent(id)}`);
  if (!o) notFound();
  return <OrderCard initial={o} />;
}
