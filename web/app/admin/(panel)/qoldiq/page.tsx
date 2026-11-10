import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { requireStaff } from "@/lib/admin-server";
import { StockView } from "@/components/admin/Stock";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin"))("nav_stock") };
}

// A07 — Qoldiq (Super Admin va filial xodimi). ?expiring=1 / ?low=1 — Dashboard ogohlantirishlaridan.
export default async function StockPage({ searchParams }: { searchParams: Promise<{ expiring?: string; low?: string }> }) {
  await requireStaff();
  const sp = await searchParams;
  return <StockView initial={{ expiring: sp.expiring === "1", low: sp.low === "1" }} />;
}
