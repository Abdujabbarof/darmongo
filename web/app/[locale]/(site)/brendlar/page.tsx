import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { LETTERS, seg } from "@/lib/catalog";
import { getDirectory, lettersOf, listingRobots } from "@/lib/catalog-server";
import { alternates } from "@/lib/seo";
import { AlphabetNav, NameColumns, SectionTitle } from "@/components/catalog/Directory";
import { DirectorySearch } from "@/components/catalog/DirectorySearch";
import { EmptyState } from "@/components/catalog/States";
import { PageTop } from "@/components/ui/PageTop";

// S06 — Brendlar: qidiruv, «Mashhur brendlar» (GET /brands → popular), alifbo + nomlar (GET /brands?letter&q).
type P = { params: Promise<{ locale: string }>; searchParams: Promise<Record<string, string | string[] | undefined>> };
const str = (v: string | string[] | undefined) => (typeof v === "string" ? v.trim().slice(0, 80) : "");

export async function generateMetadata({ params, searchParams }: P): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "directory" });
  return { title: t("brandsTitle"), description: t("brandsDescription"), alternates: alternates("/brendlar", locale), robots: listingRobots(await searchParams) };
}

export default async function BrandsPage({ params, searchParams }: P) {
  const { locale } = await params;
  setRequestLocale(locale);
  const [sp, t, tc] = await Promise.all([searchParams, getTranslations("directory"), getTranslations("common")]);
  const q = str(sp.q);
  const rawLetter = str(sp.letter).toUpperCase();
  const letter = LETTERS.includes(rawLetter) ? rawLetter : null;
  const [all, filtered] = await Promise.all([getDirectory("brands"), q || letter ? getDirectory("brands", { q, letter: letter ?? undefined }) : null]);
  const list = filtered ?? all;
  const href = (l: string | null) => (l ? `/brendlar?letter=${l}` : "/brendlar");

  return (
    <div className="container-dg pb-16">
      <PageTop crumbs={[{ href: "/", label: tc("home") }, { label: t("brandsTitle") }]} title={t("brandsTitle")} note={all ? t("brandsCount", { count: all.count }) : undefined} />
      <DirectorySearch defaultValue={q} placeholder={t("brandSearchPh")} label={t("brandSearchPh")} />

      {!all ? (
        <EmptyState kind="alert" title={tc("networkError")} text={tc("networkErrorText")} />
      ) : (
        <>
          {!q && !letter && (all.popular?.length ?? 0) > 0 && (
            <section className="mt-8 tab:mt-10" aria-labelledby="popular">
              <SectionTitle id="popular">{t("popularBrands")}</SectionTitle>
              <ul className="grid grid-cols-2 gap-3 tab:grid-cols-3 tab:gap-3.5 desk:grid-cols-5 desk:gap-4 wide:grid-cols-6">
                {all.popular!.map((b) => (
                  <li key={b.name}>
                    <Link
                      href={`/brendlar/${seg(b.name)}`}
                      className="flex h-full flex-col items-center rounded-[20px] bg-neutral px-3 pb-4 pt-4 text-center hover:bg-soft"
                    >
                      <span className="flex h-12 w-20 items-center justify-center rounded-xl bg-white text-xs font-semibold text-ink3" aria-hidden>
                        {b.name.slice(0, 2).toUpperCase()}
                      </span>
                      <span className="mt-3 line-clamp-1 text-[15px] font-bold">{b.name}</span>
                      <span className="mt-0.5 text-xs text-ink3">{t("productsCount", { count: b.products })}</span>
                    </Link>
                  </li>
                ))}
              </ul>
            </section>
          )}

          <section className="mt-8 tab:mt-10" aria-labelledby="all-brands">
            <SectionTitle id="all-brands" note={q ? t("searchNote", { q }) : letter ? t("letterNote", { letter }) : undefined}>
              {t("allBrands")}
            </SectionTitle>
            <AlphabetNav active={letter} href={href} available={lettersOf(all.items.map((b) => b.name))} allLabel={tc("all")} label={t("alphabet")} />
            <div className="mt-6">
              {list && list.items.length > 0 ? (
                <NameColumns items={list.items.map((b) => ({ href: `/brendlar/${seg(b.name)}`, label: b.name, count: b.products }))} />
              ) : (
                <EmptyState title={t("nothingFound")} text={t("nothingFoundText")} />
              )}
            </div>
          </section>
        </>
      )}
    </div>
  );
}
