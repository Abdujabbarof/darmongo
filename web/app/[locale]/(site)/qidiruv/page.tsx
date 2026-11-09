import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { seg } from "@/lib/catalog";
import { getDirectory, getListing } from "@/lib/catalog-server";
import { cn } from "@/lib/cn";
import { countryLabel, substanceLabel } from "@/lib/labels";
import { alternates } from "@/lib/seo";
import { InfoCard, NameColumns } from "@/components/catalog/Directory";
import { Listing } from "@/components/catalog/Listing";
import { EmptyState } from "@/components/catalog/States";
import { buttonClass } from "@/components/ui/Button";
import { PageTop } from "@/components/ui/PageTop";

// S04 — Qidiruv natijalari: tablar Dorilar / Moddalar / Brendlar («Maqolalar» — yashirin, D-56).
// Dorilar — listing (GET /products?q, standart saralash — o‘xshashlik); moddalar va brendlar — GET /substances?q, /brands?q.
type P = { params: Promise<{ locale: string }>; searchParams: Promise<Record<string, string | string[] | undefined>> };
const TABS = ["products", "substances", "brands"] as const;
type Tab = (typeof TABS)[number];

export async function generateMetadata({ params, searchParams }: P): Promise<Metadata> {
  const { locale } = await params;
  const sp = await searchParams;
  const q = typeof sp.q === "string" ? sp.q.trim().slice(0, 100) : "";
  const t = await getTranslations({ locale, namespace: "searchPage" });
  return { title: q ? t("title", { q }) : t("titleEmpty"), alternates: alternates("/qidiruv", locale), robots: { index: false, follow: true } };
}

export default async function SearchPage({ params, searchParams }: P) {
  const { locale } = await params;
  setRequestLocale(locale);
  const [sp, t, tc] = await Promise.all([searchParams, getTranslations("searchPage"), getTranslations("common")]);
  const q = typeof sp.q === "string" ? sp.q.trim().slice(0, 100) : "";
  const tab: Tab = (TABS as readonly string[]).includes(String(sp.tab)) ? (sp.tab as Tab) : "products";
  const crumbs = [{ href: "/", label: tc("home") }, { label: t("crumb") }];

  if (q.length < 2) {
    return (
      <div className="container-dg pb-16">
        <PageTop crumbs={crumbs} title={t("titleEmpty")} />
        <EmptyState
          title={t("enterQuery")}
          text={t("enterQueryText")}
          action={
            <Link href="/katalog" className={buttonClass("primary")}>
              {t("toCatalog")}
            </Link>
          }
        />
      </div>
    );
  }

  // Listing filtrlari faqat «Dorilar» tabida; boshqa tablarda — faqat q.
  const listingSp = tab === "products" ? sp : { q };
  const [data, substances, brands] = await Promise.all([getListing({ q }, listingSp), getDirectory("substances", { q }), getDirectory("brands", { q })]);
  const counts: Record<Tab, number> = { products: data.total, substances: substances?.count ?? 0, brands: brands?.count ?? 0 };
  const total = counts.products + counts.substances + counts.brands;
  // Modda kartasi: so‘rovga eng mos modda — aynan teng, so‘ng shu bilan boshlanadigan, so‘ng eng qisqa nom.
  const ql = q.toLowerCase();
  const rank = (n: string) => (n === ql ? 0 : n.startsWith(ql) ? 1 : 2);
  const sub = [...(substances?.items ?? [])].sort((a, b) => rank(a.name) - rank(b.name) || a.name.length - b.name.length)[0];
  const tabHref = (k: Tab) => `/qidiruv?q=${encodeURIComponent(q)}${k === "products" ? "" : `&tab=${k}`}`;

  const tabs = (
    <nav aria-label={t("tabsAria")} className="no-scrollbar -mx-[var(--pad)] mb-6 overflow-x-auto px-[var(--pad)]">
      <ul className="flex gap-5 border-b border-line tab:gap-7">
        {TABS.map((k) => (
          <li key={k} className="shrink-0">
            <Link
              href={tabHref(k)}
              aria-current={tab === k ? "page" : undefined}
              className={cn(
                "-mb-px flex min-h-11 items-center gap-1.5 border-b-2 text-sm tab:text-[15px]",
                tab === k ? "border-primary font-bold" : "border-transparent text-ink2 hover:text-ink",
              )}
            >
              {t(`tab_${k}`)}
              <span className={tab === k ? "" : "text-ink3"}>{counts[k]}</span>
            </Link>
          </li>
        ))}
      </ul>
    </nav>
  );

  const card = sub && tab === "products" && (
    <InfoCard
      href={`/moddalar/${seg(sub.name)}`}
      title={t("substanceCard", { name: substanceLabel(sub.name) })}
      text={t("substanceCardText", { count: sub.products })}
    />
  );

  return (
    <div className="container-dg pb-16">
      <PageTop crumbs={crumbs} title={t("title", { q })} note={t("resultsCount", { count: total })} />
      {total === 0 ? (
        <EmptyState
          title={t("nothing", { q })}
          text={t("nothingText")}
          action={
            <Link href="/katalog" className={buttonClass("primary")}>
              {t("toCatalog")}
            </Link>
          }
        />
      ) : tab === "products" ? (
        <Listing key={JSON.stringify(sp)} data={data} base={{ q }} keep={{ q }} top={<>{tabs}{card}</>} />
      ) : (
        <>
          {tabs}
          {tab === "substances" &&
            (substances && substances.items.length ? (
              <NameColumns items={substances.items.map((s) => ({ href: `/moddalar/${seg(s.name)}`, label: substanceLabel(s.name), count: s.products }))} />
            ) : (
              <EmptyState title={t("nothing", { q })} text={t("nothingText")} />
            ))}
          {tab === "brands" &&
            (brands && brands.items.length ? (
              <NameColumns
                items={brands.items.map((b) => ({
                  href: `/brendlar/${seg(b.name)}`,
                  label: b.country ? `${b.name}, ${countryLabel(b.country, locale)}` : b.name,
                  count: b.products,
                }))}
              />
            ) : (
              <EmptyState title={t("nothing", { q })} text={t("nothingText")} />
            ))}
        </>
      )}
    </div>
  );
}
