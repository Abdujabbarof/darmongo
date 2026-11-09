import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { seg } from "@/lib/catalog";
import { getDirectory } from "@/lib/catalog-server";
import { formLabel } from "@/lib/labels";
import { alternates } from "@/lib/seo";
import { EmptyState } from "@/components/catalog/States";
import { Icon } from "@/components/ui/Icon";
import { PageTop } from "@/components/ui/PageTop";

// S10 — Dori shakllari: plitkalar (6/4/3/2), GET /forms.
type P = { params: Promise<{ locale: string }> };
const PILL_FORMS = new Set(["tabletka", "kapsula", "draje", "chaynaladigan tabletka", "shipuchi tabletka", "pastilka"]);

export async function generateMetadata({ params }: P): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "directory" });
  return { title: t("formsTitle"), description: t("formsDescription"), alternates: alternates("/dori-shakllari", locale) };
}

export default async function FormsPage({ params }: P) {
  const { locale } = await params;
  setRequestLocale(locale);
  const [t, tc, forms] = await Promise.all([getTranslations("directory"), getTranslations("common"), getDirectory("forms")]);
  const items = (forms?.items ?? []).filter((f) => f.products > 0);
  return (
    <div className="container-dg pb-16">
      <PageTop crumbs={[{ href: "/", label: tc("home") }, { label: t("formsTitle") }]} title={t("formsTitle")} note={forms ? t("formsCount", { count: items.length }) : undefined} />
      {!forms ? (
        <EmptyState kind="alert" title={tc("networkError")} text={tc("networkErrorText")} />
      ) : (
        <ul className="grid grid-cols-2 gap-2.5 tab:grid-cols-3 tab:gap-4 desk:grid-cols-4 wide:grid-cols-6">
          {items.map((f) => (
            <li key={f.name}>
              <Link href={`/dori-shakllari/${seg(f.name)}`} className="flex h-[136px] flex-col rounded-[22px] bg-neutral p-[18px] hover:bg-soft">
                <span className="flex size-12 items-center justify-center rounded-full bg-white text-primary-d">
                  <Icon name={PILL_FORMS.has(f.name) ? "blister" : "box"} size={22} />
                </span>
                <span className="mt-auto line-clamp-1 text-base font-semibold">{formLabel(f.name, locale)}</span>
                <span className="text-xs text-ink3">{t("productsCount", { count: f.products })}</span>
              </Link>
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
