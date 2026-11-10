import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { requireStaff } from "@/lib/admin-server";
import { OrdersView } from "@/components/admin/Orders";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin"))("nav_orders") };
}

// A09 — Buyurtmalar (Super Admin — jadval; filial xodimi — planshetda doska, kompyuterda jadval).
export default async function OrdersPage() {
  await requireStaff();
  return <OrdersView />;
}
