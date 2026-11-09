import { getLocale, getTranslations } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import type { Category, PageLink, PagesList, PublicSettings } from "@/lib/api/types";
import { catName, telHref } from "@/lib/format";
import { Icon } from "@/components/ui/Icon";
import { Logo } from "@/components/ui/Logo";

// Footer — layout.py `footer()`: desktop 5 ustun, planshet 3 ustunli to‘r, mobil — akkordeon.
// «Hamkorlik va ish» ustuni, Maqolalar, Sharhlar, Tarix va jamoa — D-56 bo‘yicha yashirin.
const PAYMENTS = ["Uzcard", "Humo", "Visa", "Payme", "Click"];

type Col = { title: string; links: { href: string; label: string }[] };

export async function Footer({ categories, pages, settings }: { categories: Category[]; pages: PagesList; settings: PublicSettings | null }) {
  const t = await getTranslations("footer");
  const locale = await getLocale();
  const title = (p: PageLink) => (locale === "ru" && p.title_ru ? p.title_ru : p.title);
  const pageLinks = (g: keyof PagesList["groups"]) => (pages.groups[g] ?? []).map((p) => ({ href: `/sahifa/${p.slug}`, label: title(p) }));

  const cols: Col[] = [
    {
      title: t("catalog"),
      links: categories
        .filter((c) => c.parent_id === null && c.products > 0)
        .slice(0, 6)
        .map((c) => ({ href: `/katalog/${c.slug}`, label: catName(c, locale) })),
    },
    { title: t("help"), links: pageLinks("help") },
    { title: t("docs"), links: pageLinks("docs") },
    {
      title: t("company"),
      links: [...pageLinks("company"), { href: "/dorixonalar", label: t("pharmacies") }, { href: "/kontaktlar", label: t("contacts") }],
    },
  ].filter((c) => c.links.length > 0);

  const phone = settings?.support_phone;
  const apps = (
    <div className="flex gap-3 desk:flex-col" title={t("appsSoon")}>
      {[t("appStore"), t("googlePlay")].map((a) => (
        <span
          key={a}
          aria-label={`${a} — ${t("appsSoon")}`}
          className="flex h-[42px] flex-1 items-center justify-center rounded-full bg-white text-[13px] font-bold text-ink tab:w-40 tab:flex-none desk:w-[150px]"
        >
          {a}
        </span>
      ))}
    </div>
  );

  return (
    <footer className="bg-ink text-white">
      <div className="container-dg pb-9 pt-11 desk:pt-14">
        <div className="desk:flex desk:gap-5">
          <div className="desk:w-[210px] desk:shrink-0">
            <div className="flex flex-col gap-6 tab:flex-row tab:items-center tab:justify-between desk:block">
              <Link href="/" aria-label="DarmonGo — bosh sahifa" className="inline-flex">
                <Logo variant="white" height={20} />
              </Link>
              {phone && (
                <div className="-mt-2 tab:mt-0 desk:mt-7">
                  <a href={telHref(phone)} className="text-[17px] font-bold tab:text-lg">
                    {phone}
                  </a>
                  <p className="text-xs text-foot-dim tab:hidden desk:mt-1 desk:block desk:text-[13px]">{t("hours")}</p>
                </div>
              )}
            </div>
            <div className="mt-6 hidden desk:block">{apps}</div>
          </div>

          {/* Planshet va desktop: ustunlar */}
          <div className="mt-12 hidden gap-x-5 gap-y-10 tab:grid tab:grid-cols-3 desk:ml-5 desk:mt-0 desk:flex-1 desk:grid-cols-4">
            {cols.map((c) => (
              <nav key={c.title} aria-label={c.title}>
                <h2 className="text-[15px] font-bold">{c.title}</h2>
                <ul className="mt-4 space-y-2.5">
                  {c.links.map((l) => (
                    <li key={l.href}>
                      <Link href={l.href} className="text-[13px] leading-4 text-foot-dim hover:text-white">
                        {l.label}
                      </Link>
                    </li>
                  ))}
                </ul>
              </nav>
            ))}
          </div>

          {/* Mobil: akkordeon */}
          <div className="mt-6 border-b border-foot-line tab:hidden">
            {cols.map((c) => (
              <details key={c.title} className="group border-t border-foot-line">
                <summary className="flex min-h-[54px] cursor-pointer list-none items-center justify-between text-[15px] font-bold [&::-webkit-details-marker]:hidden">
                  {c.title}
                  <Icon name="plus" size={16} className="text-foot-dim transition-transform group-open:rotate-45" />
                </summary>
                <ul className="space-y-1 pb-4">
                  {c.links.map((l) => (
                    <li key={l.href}>
                      <Link href={l.href} className="flex min-h-9 items-center text-sm text-foot-dim hover:text-white">
                        {l.label}
                      </Link>
                    </li>
                  ))}
                </ul>
              </details>
            ))}
          </div>
          <div className="mt-5 desk:hidden">{apps}</div>
        </div>

        <div className="mt-8 border-t border-foot-line pt-6 desk:mt-10 desk:flex desk:gap-10">
          <ul aria-label={t("payments")} className="flex flex-wrap gap-2 desk:w-[380px] desk:shrink-0">
            {PAYMENTS.map((p) => (
              <li key={p} className="flex h-[30px] items-center rounded-lg border border-foot-chip-line bg-foot-chip px-3 text-xs font-bold text-foot-dim">
                {p}
              </li>
            ))}
          </ul>
          <p className="mt-5 max-w-[820px] text-xs leading-[17px] text-foot-dim desk:mt-1.5">{t("legal")}</p>
        </div>
        <p className="mt-5 text-xs text-foot-dim desk:mt-6">{t("copyright", { year: new Date().getFullYear() })}</p>
      </div>
    </footer>
  );
}
