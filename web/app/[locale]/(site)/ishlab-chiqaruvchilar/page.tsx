import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { seg } from "@/lib/catalog";
import { getDirectory, listingRobots } from "@/lib/catalog-server";
import { cn } from "@/lib/cn";
import { countryLabel } from "@/lib/labels";
import { alternates } from "@/lib/seo";
import { NameColumns } from "@/components/catalog/Directory";
import { DirectorySearch } from "@/components/catalog/DirectorySearch";
import { EmptyState } from "@/components/catalog/States";
import { PageTop } from "@/components/ui/PageTop";

// S08 — Ishlab chiqaruvchilar: qidiruv, mamlakat chiplari (GET /manufacturers → countries), nomlar ustunlarda.
type P = { params: Promise<{ locale: string }>; searchParams: Promise<Record<string, string | string[] | undefined>> };
const str = (v: string | string[] | undefined) => (typeof v === "string" ? v.trim().slice(0, 80) : "");

export async function generateMetadata({ params, searchParams }: P): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "directory" });
  return {
    title: t("manufacturersTitle"),
    description: t("manufacturersDescription"),
    alternates: alternates("/ishlab-chiqaruvchilar", locale),
    robots: listingRobots(await searchParams),
  };
}

export default async function ManufacturersPage({ params, searchParams }: P) {
  const { locale } = await params;
  setRequestLocale(locale);
  const [sp, t, tc] = await Promise.all([searchParams, getTranslations("directory"), getTranslations("common")]);
  const q = str(sp.q);
  const country = str(sp.country);
  const [all, filtered] = await Promise.all([getDirectory("manufacturers"), q || country ? getDirectory("manufacturers", { q, country }) : null]);
  const list = filtered ?? all;
  const chip = (on: boolean) =>
    cn("flex h-11 items-center whitespace-nowrap rounded-full border px-[15px] text-[13px] tab:h-[34px]", on ? "border-ink bg-ink text-white" : "border-line2 hover:border-ink3");

  return (
    <div className="container-dg pb-16">
      <PageTop
        crumbs={[{ href: "/", label: tc("home") }, { label: t("manufacturersTitle") }]}
        title={t("manufacturersTitle")}
        note={all ? t("countShort", { count: all.count }) : undefined}
      />
      <DirectorySearch defaultValue={q} placeholder={t("manufacturerSearchPh")} label={t("manufacturerSearchPh")} />
      {!all ? (
        <EmptyState kind="alert" title={tc("networkError")} text={tc("networkErrorText")} />
      ) : (
        <>
          {(all.countries?.length ?? 0) > 0 && (
            <ul aria-label={t("countries")} className="no-scrollbar -mx-[var(--pad)] mt-6 flex gap-2 overflow-x-auto px-[var(--pad)] tab:mx-0 tab:flex-wrap tab:overflow-visible tab:px-0">
              <li className="shrink-0">
                <Link href="/ishlab-chiqaruvchilar" aria-current={!country ? "page" : undefined} className={chip(!country)}>
                  {t("allCountries")}
                </Link>
              </li>
              {all.countries!.map((c) => (
                <li key={c.name} className="shrink-0">
                  <Link
                    href={`/ishlab-chiqaruvchilar?country=${encodeURIComponent(c.name)}`}
                    aria-current={country === c.name ? "page" : undefined}
                    className={chip(country === c.name)}
                  >
                    {countryLabel(c.name, locale)}
                    <span className={cn("ml-1.5 text-xs", country === c.name ? "text-white/70" : "text-ink3")}>{c.products}</span>
                  </Link>
                </li>
              ))}
            </ul>
          )}
          <div className="mt-7">
            {list && list.items.length > 0 ? (
              <NameColumns
                items={list.items.map((m) => ({
                  href: `/ishlab-chiqaruvchilar/${seg(m.name)}`,
                  label: m.country ? `${m.name}, ${countryLabel(m.country, locale)}` : m.name,
                  count: m.products,
                }))}
              />
            ) : (
              <EmptyState title={t("nothingFound")} text={t("nothingFoundText")} />
            )}
          </div>
        </>
      )}
    </div>
  );
}
