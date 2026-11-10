import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { requireStaff } from "@/lib/admin-server";
import { ReceiptForm } from "@/components/admin/Receipt";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin"))("nav_receipt") };
}

// A08 — Tovar qabul qilish (Super Admin va filial xodimi).
export default async function ReceiptPage() {
  await requireStaff();
  return <ReceiptForm />;
}
