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

// Planshet/desktop kartasi — ixcham, hammasi bir xil balandlikda: rasm o‘rni, nom va «N ta bo‘lim · N ta mahsulot».
// Butun karta bosiladi. Ichki bo‘limlar ro‘yxati kartada yo‘q: ular toifa sahifasining tepasida chip bo‘lib chiqadi (S03)
// va sarlavhadagi «Katalog» menyusida bor. Dizayndagi 4 qatorli ro‘yxat haqiqiy ma’lumotda (ko‘p toifada 0–1 ichki bo‘lim)
// kartalarni har xil balandlikka va bo‘sh joyga olib kelgan edi (jurnal W-46).
function CategoryCard({ c, locale, meta }: { c: Category; locale: string; meta: string }) {
  return (
    <li
      className="group relative flex items-center gap-3.5 rounded-[20px] border border-line p-4 transition-[border-color,box-shadow] duration-150 hover:border-line2 hover:shadow-[0_6px_18px_rgba(15,42,51,0.06)] has-[a:focus-visible]:outline has-[a:focus-visible]:outline-2 has-[a:focus-visible]:outline-offset-2 has-[a:focus-visible]:outline-primary-d desk:p-[18px]"
      data-testid="category-card"
    >
      <div className="img-placeholder size-14 shrink-0 rounded-2xl" aria-hidden />
      <div className="min-w-0 flex-1">
        <h2 className="line-clamp-2 text-[17px] font-bold leading-[22px]">
          <Link href={`/katalog/${c.slug}`} className="outline-none after:absolute after:inset-0 after:rounded-[20px] group-hover:text-primary-d">
            {catName(c, locale)}
          </Link>
        </h2>
        {meta && <p className="mt-1 truncate text-[13px] text-ink3">{meta}</p>}
      </div>
      <Icon name="chev-r" size={18} className="shrink-0 text-ink3 transition-colors group-hover:text-primary-d" />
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
          <ul className="hidden auto-rows-fr grid-cols-2 gap-3.5 tab:grid desk:grid-cols-3 desk:gap-5 wide:grid-cols-4">
            {cats.map((c) => (
              <CategoryCard
                key={c.slug}
                c={c}
                locale={locale}
                meta={[
                  c.children.length > 0 ? t("sectionsCount", { count: c.children.length }) : null,
                  c.products > 0 ? t("productsShort", { count: c.products }) : null,
                ]
                  .filter(Boolean)
                  .join(" · ")}
              />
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
