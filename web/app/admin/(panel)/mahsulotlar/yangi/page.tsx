import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { requireSuper } from "@/lib/admin-server";
import { ProductForm } from "@/components/admin/ProductForm";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin"))("productNew") };
}

// A04 — yangi mahsulot (POST /admin/products).
export default async function NewProductPage() {
  await requireSuper();
  return <ProductForm />;
}
