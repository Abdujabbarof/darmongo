import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import type { Category } from "@/lib/api/types";
import { getCategories, listingRobots } from "@/lib/catalog-server";
import { catName } from "@/lib/format";
import { alternates } from "@/lib/seo";
import { ListingPage } from "@/components/catalog/ListingPage";
import { Icon } from "@/components/ui/Icon";
import { PageTop } from "@/components/ui/PageTop";
import { CategoryRow } from "./parts";

// S02 — Katalog: GET /categories. Desktop/planshet — kartalar (4/4/2 ustun), mobil — ichiga kirib boriladigan ro‘yxat.
// `?collection=hits|new|partial` — bosh sahifa bannerlari uchun to‘plam listingi (S03 shablonida).
type P = { params: Promise<{ locale: string }>; searchParams: Promise<Record<string, string | string[] | undefined>> };
const COLLECTIONS = ["hits", "new", "partial"] as const;

export async function generateMetadata({ params, searchParams }: P): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "catalog" });
  return { title: t("title"), description: t("description"), alternates: alternates("/katalog", locale), robots: listingRobots(await searchParams) };
}

function CategoryCard({ c, locale, moreLabel }: { c: Category; locale: string; moreLabel: (n: number) => string }) {
  const subs = c.children.slice(0, 4);
  const more = c.children.length - subs.length;
  return (
    <li className="relative flex flex-col rounded-[20px] border border-line p-[18px] transition-colors hover:border-line2">
      <div className="flex items-center gap-3.5">
        <div className="img-placeholder size-16 shrink-0 rounded-2xl" aria-hidden />
        <h2 className="line-clamp-2 text-[17px] font-bold leading-[22px]">
          <Link href={`/katalog/${c.slug}`} className="hover:text-primary-d">
            {catName(c, locale)}
          </Link>
        </h2>
      </div>
      {subs.length > 0 && (
        <ul className="mt-4 flex flex-col gap-0.5">
          {subs.map((s) => (
            <li key={s.slug}>
              <Link href={`/katalog/${s.slug}`} className="flex min-h-[26px] items-center text-sm text-ink2 hover:text-ink">
                {catName(s, locale)}
              </Link>
            </li>
          ))}
        </ul>
      )}
      {more > 0 && (
        <Link href={`/katalog/${c.slug}`} className="mt-auto pt-3 text-[13px] font-bold text-primary-d hover:underline">
          {moreLabel(more)}
        </Link>
      )}
    </li>
  );
}

export default async function CatalogPage({ params, searchParams }: P) {
  const { locale } = await params;
  setRequestLocale(locale);
  const [sp, cats, t, tc] = await Promise.all([searchParams, getCategories(), getTranslations("catalog"), getTranslations("common")]);

  const collection = typeof sp.collection === "string" ? (COLLECTIONS as readonly string[]).find((c) => c === sp.collection) : undefined;
  if (collection) {
    const title = t(`collection_${collection}` as "collection_hits");
    return (
      <ListingPage
        crumbs={[{ href: "/", label: tc("home") }, { href: "/katalog", label: t("title") }, { label: title }]}
        title={title}
        base={{ collection }}
        sp={sp}
        keep={{ collection }}
      />
    );
  }

  return (
    <div className="container-dg pb-16">
      <PageTop crumbs={[{ href: "/", label: tc("home") }, { label: t("title") }]} title={t("title")} note={t("sectionsCount", { count: cats.length })} />
      {cats.length === 0 ? (
        <p className="flex items-center gap-2 text-ink2">
          <Icon name="alert" size={18} />
          {tc("networkErrorText")}
        </p>
      ) : (
        <>
          <ul className="hidden grid-cols-2 gap-3.5 tab:grid desk:grid-cols-4 desk:gap-5">
            {cats.map((c) => (
              <CategoryCard key={c.slug} c={c} locale={locale} moreLabel={(n) => t("moreSections", { count: n })} />
            ))}
          </ul>
          <ul className="flex flex-col gap-2.5 tab:hidden">
            {cats.map((c) => (
              <CategoryRow
                key={c.slug}
                slug={c.slug}
                name={catName(c, locale)}
                sub={c.children.length ? t("sectionsCount", { count: c.children.length }) : t("productsShort", { count: c.products })}
                items={c.children.map((s) => ({ slug: s.slug, name: catName(s, locale), products: s.products }))}
                allLabel={t("allProducts")}
              />
            ))}
          </ul>
        </>
      )}
    </div>
  );
}
