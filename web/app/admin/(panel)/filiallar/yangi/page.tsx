import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { requireSuper } from "@/lib/admin-server";
import { BranchForm } from "@/components/admin/Branches";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin"))("branchNew") };
}

// A06 — yangi filial (POST /admin/branches, kod avtomatik).
export default async function NewBranchPage() {
  await requireSuper();
  return <BranchForm />;
}
