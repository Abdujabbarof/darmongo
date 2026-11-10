import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { requireSuper } from "@/lib/admin-server";
import { Dashboard } from "@/components/admin/Dashboard";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin"))("nav_dashboard") };
}

// A02 — Dashboard (faqat Super Admin).
export default async function DashboardPage() {
  await requireSuper();
  return <Dashboard />;
}
