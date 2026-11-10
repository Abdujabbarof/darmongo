import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { requireSuper } from "@/lib/admin-server";
import { BranchesList } from "@/components/admin/Branches";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin"))("nav_branches") };
}

// A05 — Filiallar (faqat Super Admin).
export default async function BranchesPage() {
  await requireSuper();
  return <BranchesList />;
}
