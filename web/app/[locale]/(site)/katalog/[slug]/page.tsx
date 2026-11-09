import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { findCategory, getCategories, listingRobots } from "@/lib/catalog-server";
import { catName } from "@/lib/format";
import { alternates } from "@/lib/seo";
import { ListingPage } from "@/components/catalog/ListingPage";

// S03 — Toifa sahifasi: GET /products?category={slug}&branch_id (ota toifa bolalarini ham qamraydi) + facet’lar.
type P = { params: Promise<{ locale: string; slug: string }>; searchParams: Promise<Record<string, string | string[] | undefined>> };

export async function generateMetadata({ params, searchParams }: P): Promise<Metadata> {
  const { locale, slug } = await params;
  const found = findCategory(await getCategories(), slug);
  if (!found) return {};
  const t = await getTranslations({ locale, namespace: "catalog" });
  const name = catName(found.cat, locale);
  return {
    title: name,
    description: t("categoryDescription", { name }),
    alternates: alternates(`/katalog/${slug}`, locale),
    robots: listingRobots(await searchParams),
  };
}

export default async function CategoryPage({ params, searchParams }: P) {
  const { locale, slug } = await params;
  setRequestLocale(locale);
  const [sp, cats, t, tc] = await Promise.all([searchParams, getCategories(), getTranslations("catalog"), getTranslations("common")]);
  const found = findCategory(cats, slug);
  if (!found) notFound();
  const { cat, parent } = found;
  const crumbs = [
    { href: "/", label: tc("home") },
    { href: "/katalog", label: t("title") },
    ...(parent ? [{ href: `/katalog/${parent.slug}`, label: catName(parent, locale) }] : []),
    { label: catName(cat, locale) },
  ];
  // Ota toifada bolalari chip bo‘lib chiqadi; bola toifada — simptom teglari (filtr).
  const chips = cat.children.length ? cat.children.filter((c) => c.products > 0).map((c) => ({ href: `/katalog/${c.slug}`, label: catName(c, locale) })) : undefined;
  return <ListingPage crumbs={crumbs} title={catName(cat, locale)} base={{ category: slug }} sp={sp} chips={chips} />;
}
