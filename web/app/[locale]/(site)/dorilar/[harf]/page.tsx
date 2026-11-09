import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import type { ProductList } from "@/lib/api/types";
import { DIGITS, LETTERS, parsePage } from "@/lib/catalog";
import { apiOr } from "@/lib/api/server";
import { productName } from "@/lib/format";
import { alternates } from "@/lib/seo";
import { AlphabetNav, NameColumns } from "@/components/catalog/Directory";
import { EmptyState } from "@/components/catalog/States";
import { buttonClass } from "@/components/ui/Button";
import { PageTop } from "@/components/ui/PageTop";

// S05 — Dorilar alifbo bo‘yicha: GET /products?letter={harf}&sort=name — nomlar 2 harfli guruhlarda, ustunlarda.
type P = { params: Promise<{ locale: string; harf: string }>; searchParams: Promise<Record<string, string | string[] | undefined>> };
const PER_PAGE = 120;

function parseLetter(raw: string): string | null {
  const l = decodeURIComponent(raw).toUpperCase();
  return LETTERS.includes(l) || DIGITS.includes(l) ? l : null;
}

export async function generateMetadata({ params, searchParams }: P): Promise<Metadata> {
  const { locale, harf } = await params;
  const letter = parseLetter(harf);
  if (!letter) return {};
  const t = await getTranslations({ locale, namespace: "directory" });
  const sp = await searchParams;
  return {
    title: t("letterTitle", { letter }),
    description: t("letterNoteLong", { letter }),
    alternates: alternates(`/dorilar/${letter.toLowerCase()}`, locale),
    robots: Object.keys(sp).length ? { index: false, follow: true } : undefined,
  };
}

export default async function LetterPage({ params, searchParams }: P) {
  const { locale, harf } = await params;
  setRequestLocale(locale);
  const letter = parseLetter(harf);
  if (!letter) notFound();
  const [sp, t, tc] = await Promise.all([searchParams, getTranslations("directory"), getTranslations("common")]);
  const page = parsePage(sp);
  const res = await apiOr<ProductList | null>(
    `/products?letter=${encodeURIComponent(letter)}&sort=name&facets=false&limit=${PER_PAGE}&offset=${(page - 1) * PER_PAGE}`,
    null,
    { revalidate: 300 },
  );

  // Guruhlash: «Pa», «Pi»… (lotin harflari), qolganlari — «Boshqalar».
  const items: Parameters<typeof NameColumns>[0]["items"] = [];
  let head = "";
  for (const p of res?.items ?? []) {
    const name = productName(p, locale);
    const two = name.slice(0, 2);
    const g = /^[\p{L}\d]{2}$/u.test(two) ? two.charAt(0).toUpperCase() + two.charAt(1).toLowerCase() : t("others");
    if (g !== head) {
      items.push({ head: g });
      head = g;
    }
    items.push({ href: `/mahsulot/${p.id}`, label: name });
  }
  const remaining = res ? res.total - page * PER_PAGE : 0;

  return (
    <div className="container-dg pb-16">
      <PageTop
        crumbs={[{ href: "/", label: tc("home") }, { href: "/katalog", label: t("alphabetTitle") }, { label: letter }]}
        title={t("letterTitle", { letter })}
        note={res ? t("namesCount", { count: res.total }) : undefined}
      />
      <AlphabetNav active={letter} href={(l) => `/dorilar/${(l ?? "a").toLowerCase()}`} digits label={t("alphabet")} />
      {!res ? (
        <div className="mt-8">
          <EmptyState kind="alert" title={tc("networkError")} text={tc("networkErrorText")} />
        </div>
      ) : res.items.length === 0 ? (
        <div className="mt-8">
          <EmptyState title={t("letterEmpty", { letter })} text={t("nothingFoundText")} />
        </div>
      ) : (
        <>
          <p className="mb-4 mt-7 text-[15px] text-ink2">{t("letterNoteLong", { letter })}</p>
          <NameColumns items={items} />
          {remaining > 0 && (
            <Link href={`/dorilar/${letter.toLowerCase()}?page=${page + 1}`} className={buttonClass("outline", "lg", "mt-8 w-full tab:w-[300px]")}>
              {t("moreNames", { count: Math.min(PER_PAGE, remaining) })}
            </Link>
          )}
        </>
      )}
    </div>
  );
}
