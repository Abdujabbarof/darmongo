import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { requireSuper, staffApi } from "@/lib/admin-server";
import type { AdminBranchDetail } from "@/lib/api/admin-types";
import { BranchForm } from "@/components/admin/Branches";

type Props = { params: Promise<{ id: string }> };

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { id } = await params;
  const d = await staffApi<AdminBranchDetail>(`/admin/branches/${encodeURIComponent(id)}`);
  return { title: d?.branch.code };
}

// A06 — filial kartasi (GET /admin/branches/{id}: holat tarixi, ruxsat etilgan o‘tishlar, arxivlash sharti).
export default async function BranchPage({ params }: Props) {
  await requireSuper();
  const { id } = await params;
  const d = await staffApi<AdminBranchDetail>(`/admin/branches/${encodeURIComponent(id)}`);
  if (!d) notFound();
  return <BranchForm detail={d} />;
}
