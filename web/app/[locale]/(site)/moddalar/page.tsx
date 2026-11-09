import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { LETTERS, seg } from "@/lib/catalog";
import { getDirectory, lettersOf, listingRobots } from "@/lib/catalog-server";
import { substanceLabel } from "@/lib/labels";
import { alternates } from "@/lib/seo";
import { AlphabetNav, NameColumns } from "@/components/catalog/Directory";
import { DirectorySearch } from "@/components/catalog/DirectorySearch";
import { EmptyState } from "@/components/catalog/States";
import { PageTop } from "@/components/ui/PageTop";

// S11 — Ta’sir qiluvchi moddalar: qidiruv, alifbo, izoh, nomlar ustunlarda (GET /substances?letter&q).
type P = { params: Promise<{ locale: string }>; searchParams: Promise<Record<string, string | string[] | undefined>> };
const str = (v: string | string[] | undefined) => (typeof v === "string" ? v.trim().slice(0, 80) : "");

export async function generateMetadata({ params, searchParams }: P): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "directory" });
  return { title: t("substancesTitle"), description: t("substancesIntro"), alternates: alternates("/moddalar", locale), robots: listingRobots(await searchParams) };
}

export default async function SubstancesPage({ params, searchParams }: P) {
  const { locale } = await params;
  setRequestLocale(locale);
  const [sp, t, tc] = await Promise.all([searchParams, getTranslations("directory"), getTranslations("common")]);
  const q = str(sp.q);
  const raw = str(sp.letter).toUpperCase();
  const letter = LETTERS.includes(raw) ? raw : null;
  const [all, filtered] = await Promise.all([getDirectory("substances"), q || letter ? getDirectory("substances", { q, letter: letter ?? undefined }) : null]);
  const list = filtered ?? all;

  return (
    <div className="container-dg pb-16">
      <PageTop
        crumbs={[{ href: "/", label: tc("home") }, { label: t("substancesTitle") }]}
        title={t("substancesTitle")}
        note={all ? t("substancesCount", { count: all.count }) : undefined}
      />
      <DirectorySearch defaultValue={q} placeholder={t("substanceSearchPh")} label={t("substanceSearchPh")} />
      {!all ? (
        <EmptyState kind="alert" title={tc("networkError")} text={tc("networkErrorText")} />
      ) : (
        <>
          <div className="mt-6">
            <AlphabetNav
              active={letter}
              href={(l) => (l ? `/moddalar?letter=${l}` : "/moddalar")}
              available={lettersOf(all.items.map((s) => s.name))}
              allLabel={tc("all")}
              label={t("alphabet")}
            />
          </div>
          <p className="mt-6 max-w-[760px] text-sm text-ink2">{t("substancesIntro")}</p>
          <div className="mt-5">
            {list && list.items.length > 0 ? (
              <NameColumns items={list.items.map((s) => ({ href: `/moddalar/${seg(s.name)}`, label: substanceLabel(s.name), count: s.products }))} />
            ) : (
              <EmptyState title={t("nothingFound")} text={t("nothingFoundText")} />
            )}
          </div>
        </>
      )}
    </div>
  );
}
