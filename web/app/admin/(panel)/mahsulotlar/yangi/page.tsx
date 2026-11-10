import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { requireSuper } from "@/lib/admin-server";
import { ProductForm } from "@/components/admin/ProductForm";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin"))("productNew") };
}

// A04 — yangi mahsulot (POST /admin/products).
// ?barcode= — kirimda skaner topmagan kod (A08) bilan yangi mahsulot ochiladi.
export default async function NewProductPage({ searchParams }: { searchParams: Promise<{ barcode?: string }> }) {
  await requireSuper();
  const { barcode } = await searchParams;
  return <ProductForm barcode={/^\d{8,14}$/.test(barcode ?? "") ? barcode : undefined} />;
}
