import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { requireSuper } from "@/lib/admin-server";
import { AUDIT_KINDS, type AuditKind } from "@/lib/admin";
import { AuditLog } from "@/components/admin/Audit";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("admin"))("nav_audit") };
}

// A12 — Audit jurnali (faqat Super Admin). ?kind=prices — Dashboard’dagi narx ogohlantirishidan.
export default async function AuditPage({ searchParams }: { searchParams: Promise<{ kind?: string }> }) {
  await requireSuper();
  const { kind } = await searchParams;
  const k = (AUDIT_KINDS as readonly string[]).includes(kind ?? "") ? (kind as AuditKind) : "";
  return <AuditLog initialKind={k} />;
}
