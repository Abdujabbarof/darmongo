import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { apiOr } from "@/lib/api/server";
import type { Branch } from "@/lib/api/types";
import { BranchesBrowser } from "@/components/branches/Branches";
import { PageTop } from "@/components/ui/PageTop";
import { alternates } from "@/lib/seo";

// S28 — Dorixonalar: GET /branches (joylashuv berilsa — masofa bilan, brauzerda).
type P = { params: Promise<{ locale: string }> };

export async function generateMetadata({ params }: P): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "branches" });
  return { title: t("title"), description: t("metaDescription"), alternates: alternates("/dorixonalar", locale) };
}

export default async function BranchesPage({ params }: P) {
  const { locale } = await params;
  setRequestLocale(locale);
  const [t, tc, data] = await Promise.all([
    getTranslations("branches"),
    getTranslations("common"),
    apiOr<{ items: Branch[] }>("/branches", { items: [] }, { revalidate: 300 }),
  ]);
  const items = data.items.filter((b) => b.status === "active");
  const all247 = items.length > 0 && items.every((b) => b.is_24_7);
  return (
    <div className="container-dg pb-12 desk:pb-16" data-testid="s28">
      <PageTop
        crumbs={[{ href: "/", label: tc("home") }, { label: t("title") }]}
        title={t("title")}
        note={items.length ? t(all247 ? "count247" : "count", { count: items.length }) : undefined}
      />
      <BranchesBrowser initial={items} />
    </div>
  );
}
