import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { requireSuper, staffApi } from "@/lib/admin-server";
import type { Settings } from "@/lib/api/admin-types";
import { SettingsForm } from "@/components/admin/SettingsForm";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin"))("nav_settings") };
}

// A11 — Sozlamalar (faqat Super Admin).
export default async function SettingsPage() {
  await requireSuper();
  const s = (await staffApi<Settings>("/admin/settings")) ?? {};
  return <SettingsForm initial={s} />;
}
