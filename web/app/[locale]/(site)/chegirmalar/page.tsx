import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { listingRobots } from "@/lib/catalog-server";
import { alternates } from "@/lib/seo";
import { ListingPage } from "@/components/catalog/ListingPage";

// S32 — Chegirmalar: S03 shablonida, GET /products?collection=price_drops.
type P = { params: Promise<{ locale: string }>; searchParams: Promise<Record<string, string | string[] | undefined>> };

export async function generateMetadata({ params, searchParams }: P): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "catalog" });
  return { title: t("discountsTitle"), description: t("discountsDescription"), alternates: alternates("/chegirmalar", locale), robots: listingRobots(await searchParams) };
}

export default async function DiscountsPage({ params, searchParams }: P) {
  const { locale } = await params;
  setRequestLocale(locale);
  const [sp, t, tc] = await Promise.all([searchParams, getTranslations("catalog"), getTranslations("common")]);
  return (
    <ListingPage
      crumbs={[{ href: "/", label: tc("home") }, { label: t("discountsTitle") }]}
      title={t("discountsTitle")}
      base={{ collection: "price_drops" }}
      sp={sp}
    />
  );
}
