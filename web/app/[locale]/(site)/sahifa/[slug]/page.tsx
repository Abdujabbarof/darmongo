import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { notFound } from "next/navigation";
import { Link } from "@/i18n/navigation";
import { api, ApiError, apiOr } from "@/lib/api/server";
import type { PageDoc, PageGroup, PageLink, PagesList } from "@/lib/api/types";
import { cn } from "@/lib/cn";
import { formatDate } from "@/lib/format";
import { alternates } from "@/lib/seo";
import { Icon } from "@/components/ui/Icon";
import { PageTop } from "@/components/ui/PageTop";
import { DocPicker, PrintButton } from "./parts";

// S37 — ma’lumot sahifasi shabloni: GET /pages (yon menyu) va GET /pages/{slug}?lang.
type Props = { params: Promise<{ locale: string; slug: string }> };
const GROUPS: PageGroup[] = ["help", "docs", "company"];

async function load(slug: string, locale: string) {
  try {
    const [page, list] = await Promise.all([
      api<PageDoc>(`/pages/${encodeURIComponent(slug)}?lang=${locale}`, { revalidate: 300 }),
      apiOr<PagesList>("/pages", { groups: {} }, { revalidate: 300 }),
    ]);
    return { page, list };
  } catch (e) {
    if (e instanceof ApiError && e.status === 404) notFound();
    throw e;
  }
}

// Backend rus matni bo‘lmasa sarlavhani ham o‘zbekcha qaytaradi — ro‘yxatdagi title_ru’ni afzal ko‘ramiz.
function pageTitle(page: PageDoc, list: PagesList, locale: string) {
  const link = Object.values(list.groups)
    .flat()
    .find((p) => p?.slug === page.slug);
  return locale === "ru" && link?.title_ru ? link.title_ru : page.title;
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const { locale, slug } = await params;
  const { page, list } = await load(slug, locale);
  return { title: pageTitle(page, list, locale), alternates: alternates(`/sahifa/${slug}`, locale) };
}

export default async function InfoPage({ params }: Props) {
  const { locale, slug } = await params;
  setRequestLocale(locale);
  const t = await getTranslations("infoPage");
  const tc = await getTranslations("common");
  const { page, list } = await load(slug, locale);
  const title = pageTitle(page, list, locale);
  const groupLabel = { help: t("groupHelp"), docs: t("groupDocs"), company: t("groupCompany") };
  const linkTitle = (p: PageLink) => (locale === "ru" && p.title_ru ? p.title_ru : p.title);

  const nav = GROUPS.filter((g) => list.groups[g]?.length).map((g) => ({
    group: g,
    label: groupLabel[g],
    items: [
      ...(list.groups[g] ?? []).map((p) => ({ href: `/sahifa/${p.slug}`, label: linkTitle(p), active: p.slug === page.slug })),
      ...(g === "company" ? [{ href: "/kontaktlar", label: t("contacts"), active: false }] : []),
    ],
  }));

  const sections = page.sections.map((s, i) => ({ ...s, id: `bolim-${i + 1}` }));
  const seller = page.group === "docs" ? page.seller : undefined;

  return (
    <div className="container-dg pb-16 desk:pb-20">
      <PageTop
        crumbs={[{ href: "/", label: tc("home") }, { label: groupLabel[page.group] ?? "" }, { label: title }]}
        title={title}
        note={t("updated", { date: formatDate(page.updated_at, locale, { year: true }) })}
      />

      <div className="desk:flex desk:items-start desk:gap-10">
        <nav aria-label={t("navLabel")} className="hidden w-[280px] shrink-0 rounded-[22px] bg-neutral px-2.5 pb-3 pt-6 desk:block">
          {nav.map((g) => (
            <div key={g.group} className="mb-3.5">
              <p className="px-3 text-[13px] font-semibold text-ink3">{g.label}</p>
              <ul className="mt-2">
                {g.items.map((it) => (
                  <li key={it.href}>
                    <Link
                      href={it.href}
                      aria-current={it.active ? "page" : undefined}
                      className={cn("flex min-h-[38px] items-center rounded-xl px-3 text-sm", it.active ? "bg-white font-semibold" : "hover:bg-white/60")}
                    >
                      {it.label}
                    </Link>
                  </li>
                ))}
              </ul>
            </div>
          ))}
        </nav>

        <DocPicker title={t("docPicker", { title })} groups={nav} />

        <article className="min-w-0 max-w-[760px] flex-1">
          {sections.length > 0 && (
            <nav aria-labelledby="mundarija" className="rounded-[20px] bg-soft px-[22px] pb-5 pt-6">
              <h2 id="mundarija" className="text-[15px] font-semibold">
                {t("toc")}
              </h2>
              <ol className="mt-3 grid grid-cols-1 gap-x-5 gap-y-1 tab:grid-flow-col tab:grid-cols-2" style={{ gridTemplateRows: `repeat(${Math.ceil(sections.length / 2)}, auto)` }}>
                {sections.map((s) => (
                  <li key={s.id}>
                    <a href={`#${s.id}`} className="flex min-h-7 items-center text-sm text-primary-d hover:underline">
                      {s.title}
                    </a>
                  </li>
                ))}
              </ol>
            </nav>
          )}

          <div className="mt-9 space-y-8">
            {sections.map((s) => (
              <section key={s.id} id={s.id} className="scroll-mt-6">
                <h2 className="text-xl font-semibold tracking-[-0.014em]">{s.title}</h2>
                <div className="mt-3 space-y-3 text-[15px] leading-6 text-ink2">
                  {s.body.split(/\n{2,}/).map((para, i) => (
                    <p key={i} className="whitespace-pre-line">
                      {para}
                    </p>
                  ))}
                </div>
              </section>
            ))}
          </div>

          {seller && (
            <section aria-labelledby="sotuvchi" className="mt-10 rounded-[20px] bg-neutral px-[22px] pb-6 pt-6">
              <h2 id="sotuvchi" className="text-[15px] font-semibold">
                {t("seller")}
              </h2>
              <dl className="mt-3 space-y-2 text-sm">
                {(
                  [
                    [t("sellerName"), [seller.name, seller.note].filter(Boolean).join(" — ")],
                    [t("sellerTin"), seller.tin],
                    [t("sellerLicense"), seller.license],
                    [t("sellerAddress"), seller.address],
                  ] as const
                ).map(([k, v]) => (
                  <div key={k} className="grid grid-cols-[110px_1fr] gap-3 tab:grid-cols-[118px_1fr]">
                    <dt className="text-[13px] text-ink2">{k}</dt>
                    <dd className="font-medium">{v || t("empty")}</dd>
                  </div>
                ))}
              </dl>
            </section>
          )}

          <div className="no-print mt-6 flex gap-3">
            <PrintButton label={t("pdf")} fileName={`DarmonGo — ${title}`} className="w-full tab:w-auto tab:min-w-[200px]">
              <Icon name="doc" size={18} />
            </PrintButton>
            <span className="hidden tab:block">
              <PrintButton label={t("print")} kind="ghost">
                <Icon name="print" size={18} />
              </PrintButton>
            </span>
          </div>
        </article>
      </div>
    </div>
  );
}
