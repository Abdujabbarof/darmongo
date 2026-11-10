import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { requireSuper, staffApi } from "@/lib/admin-server";
import type { AdminProductDetail } from "@/lib/api/admin-types";
import { ProductForm } from "@/components/admin/ProductForm";

type Props = { params: Promise<{ id: string }>; searchParams: Promise<{ created?: string }> };

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { id } = await params;
  const d = await staffApi<AdminProductDetail>(`/admin/products/${encodeURIComponent(id)}`);
  return { title: d?.product.name };
}

// A04 — mahsulot kartasi (GET /admin/products/{id}: narx tarixi va ±30% chegarasi).
export default async function ProductPage({ params, searchParams }: Props) {
  await requireSuper();
  const { id } = await params;
  const { created } = await searchParams;
  const d = await staffApi<AdminProductDetail>(`/admin/products/${encodeURIComponent(id)}`);
  if (!d) notFound();
  return <ProductForm detail={d} created={created === "1"} />;
}
