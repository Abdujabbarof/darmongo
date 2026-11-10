import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { requireSuper } from "@/lib/admin-server";
import { ProductsList } from "@/components/admin/Products";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin"))("nav_products") };
}

// A03 — Mahsulotlar (faqat Super Admin).
export default async function ProductsPage() {
  await requireSuper();
  return <ProductsList />;
}
