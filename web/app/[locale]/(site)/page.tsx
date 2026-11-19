import type { Metadata } from "next";
import { cookies } from "next/headers";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { api, ApiError } from "@/lib/api/server";
import type { HomeData } from "@/lib/api/types";
import { getCurrentBranch } from "@/lib/branch-server";
import { bannerHref, seg } from "@/lib/catalog";
import { COOKIE_CUSTOMER } from "@/lib/constants";
import { formatPrice } from "@/lib/format";
import { alternates } from "@/lib/seo";
import { AlphabetNav } from "@/components/catalog/Directory";
import { buttonClass } from "@/components/ui/Button";
import { Icon, type IconName } from "@/components/ui/Icon";
import { HeroSlider } from "@/components/home/HeroSlider";
import { SpecialTabs } from "@/components/home/SpecialTabs";

// S01 — Bosh sahifa: GET /home?branch_id&lang (bannerlar, tablar, brendlar, shartlar).
// Yashirin bloklar (D-56): «Maqolalar», «Mijozlar sharhlari», «Aksiyalar», «Brend liniyalari».
export async function generateMetadata({ params }: { params: Promise<{ locale: string }> }): Promise<Metadata> {
  const { locale } = await params;
  return { alternates: alternates("/", locale) };
}

async function getHome(locale: string): Promise<HomeData | null> {
  const branch = await getCurrentBranch();
  const path = `/home?lang=${locale}${branch ? `&branch_id=${branch.id}` : ""}`;
  const jar = await cookies();
  try {
    if (jar.has(COOKIE_CUSTOMER)) {
      try {
        return await api<HomeData>(path, { auth: "customer" });
      } catch (e) {
        if (!(e instanceof ApiError && e.status === 401)) throw e;
      }
    }
    return await api<HomeData>(path);
  } catch (e) {
    console.error("[home]", e instanceof Error ? e.message : e);
    return null;
  }
}

function SectionHead({ id, title, sub }: { id: string; title: string; sub?: string }) {
  return (
    <div className="mb-4 flex flex-wrap items-baseline gap-x-7 gap-y-1">
      <h2 id={id} className="title-section">
        {title}
      </h2>
      {sub && <span className="hidden text-[22px] text-ink3 tab:inline">{sub}</span>}
    </div>
  );
}

export default async function HomePage({ params }: { params: Promise<{ locale: string }> }) {
  const { locale } = await params;
  setRequestLocale(locale);
  const [t, tc, home] = await Promise.all([getTranslations("home"), getTranslations("common"), getHome(locale)]);
  const cond = home?.conditions;

  const benefits: { icon: IconName; title: string; text: string }[] = [];
  if (cond) {
    benefits.push({
      icon: "box",
      title: t("benefitDeliveryTitle"),
      text: t("benefitDeliveryText", { threshold: formatPrice(cond.free_delivery_threshold, locale), fee: formatPrice(cond.delivery_fee, locale) }),
    });
  }
  benefits.push({ icon: "pin", title: t("benefitNearestTitle"), text: t("benefitNearestText") });
  if (cond && cond.active_branches > 0) {
    benefits.push({ icon: "clock", title: t("benefitBranchesTitle", { count: cond.active_branches }), text: t("benefitBranchesText", { minutes: cond.prep_minutes }) });
  }
  benefits.push({ icon: "blister", title: t("benefitSplitTitle"), text: t("benefitSplitText") });

  const dirLinks = [
    { href: "/dori-shakllari", label: t("linkForms") },
    { href: "/moddalar", label: t("linkSubstances") },
    { href: "/ishlab-chiqaruvchilar", label: t("linkManufacturers") },
    { href: "/brendlar", label: t("linkBrands") },
  ];
  const advantages = [
    { href: "/sahifa/quality", label: t("advQuality") },
    { href: "/sahifa/license", label: t("advLicense") },
    { href: "/sahifa/delivery", label: t("advDelivery") },
  ];

  return (
    <div className="container-dg pb-16 pt-4 desk:pt-6">
      {home && home.hero_banners.length > 0 && <HeroSlider banners={home.hero_banners} />}

      <ul className="no-scrollbar -mx-[var(--pad)] mt-6 flex snap-x scroll-px-[var(--pad)] gap-3 overflow-x-auto px-[var(--pad)] tab:mx-0 tab:mt-7 tab:grid tab:grid-cols-2 tab:gap-3.5 tab:overflow-visible tab:px-0 desk:grid-cols-4 desk:gap-5">
        {benefits.map((b) => (
          <li key={b.title} className="flex min-h-[86px] w-[min(300px,82vw)] shrink-0 snap-start items-center gap-3.5 rounded-[18px] bg-soft px-3.5 py-3 tab:w-auto">
            <span className="flex size-10 shrink-0 items-center justify-center rounded-full bg-white text-primary-d">
              <Icon name={b.icon} size={20} />
            </span>
            <span className="min-w-0">
              <span className="block text-[15px] font-bold">{b.title}</span>
              <span className="mt-0.5 block text-xs leading-4 text-ink2">{b.text}</span>
            </span>
          </li>
        ))}
      </ul>

      {!home ? (
        <p className="mt-12 flex items-center gap-2 text-ink2">
          <Icon name="alert" size={18} />
          {tc("networkErrorText")}
        </p>
      ) : (
        <>
          <SpecialTabs tabs={home.tabs} />

          {home.promo_banners.length > 0 && (
            <section aria-label={t("promosAria")} className="mt-12 desk:mt-14">
              <ul className="no-scrollbar -mx-[var(--pad)] flex snap-x scroll-px-[var(--pad)] gap-3 overflow-x-auto px-[var(--pad)] tab:mx-0 tab:grid tab:grid-cols-2 tab:gap-3.5 tab:overflow-visible tab:px-0 desk:grid-cols-4 desk:gap-5">
                {home.promo_banners.slice(0, 4).map((b) => (
                  <li key={b.id} className="w-[280px] shrink-0 snap-start tab:w-auto">
                    <Link href={bannerHref(b)} className="relative flex h-[130px] flex-col justify-end overflow-hidden rounded-[16px] p-4 tab:h-[150px] tab:rounded-[18px] tab:p-5">
                      {b.image_url ? (
                        // eslint-disable-next-line @next/next/no-img-element
                        <img src={b.image_url} alt="" className="absolute inset-0 size-full object-cover" />
                      ) : (
                        <span className="bg-banner absolute inset-0 opacity-70" aria-hidden />
                      )}
                      <span className="relative text-lg font-bold leading-tight">{b.title}</span>
                      {b.subtitle && <span className="relative mt-1 text-[13px] text-ink/80">{b.subtitle}</span>}
                    </Link>
                  </li>
                ))}
              </ul>
            </section>
          )}

          {home.brands.length > 0 && (
            <section aria-labelledby="brands" className="mt-12 desk:mt-14">
              <SectionHead id="brands" title={t("brands")} sub={t("recommends")} />
              <ul className="no-scrollbar -mx-[var(--pad)] mb-5 flex gap-2 overflow-x-auto px-[var(--pad)] tab:mx-0 tab:flex-wrap tab:px-0">
                {dirLinks.map((l) => (
                  <li key={l.href} className="shrink-0">
                    <Link href={l.href} className="flex h-[34px] items-center whitespace-nowrap rounded-full border border-line2 px-[15px] text-xs hover:border-ink3 tab:h-8">
                      {l.label}
                    </Link>
                  </li>
                ))}
              </ul>
              {/* 8 ta brend hamma o‘lchamda: mobil va planshetda 4×2, desktop’da bir qatorda (oldin mobilda 4 tasi, qolgani yashirin edi) */}
              <ul className="grid grid-cols-4 gap-2 tab:gap-4 desk:grid-cols-8">
                {home.brands.slice(0, 8).map((b) => (
                  <li key={b.name}>
                    <Link
                      href={`/brendlar/${seg(b.name)}`}
                      className="flex h-12 items-center justify-center rounded-2xl border border-line px-1 text-center text-[11px] font-semibold text-ink2 hover:border-line2 hover:text-ink min-[390px]:px-1.5 min-[390px]:text-xs tab:h-16 tab:text-sm"
                    >
                      {/* 360–389 px da katak 76 px: 11 px yozuv bilan «Akvadetrim» sig‘adi. Juda uzun so‘z katakdan chiqmasin —
                          oxirgi chora sifatida ikkinchi qatorga o‘tadi */}
                      <span className="line-clamp-2 [overflow-wrap:anywhere]">{b.name}</span>
                    </Link>
                  </li>
                ))}
              </ul>
            </section>
          )}
        </>
      )}

      <section aria-labelledby="advantages" className="mt-12 desk:mt-14">
        <SectionHead id="advantages" title={t("advantages")} />
        <ul className="no-scrollbar -mx-[var(--pad)] flex snap-x scroll-px-[var(--pad)] gap-3 overflow-x-auto px-[var(--pad)] tab:mx-0 tab:grid tab:grid-cols-3 tab:gap-3.5 tab:overflow-visible tab:px-0 desk:gap-5">
          {advantages.map((a) => (
            <li key={a.href} className="w-[250px] shrink-0 snap-start tab:w-auto">
              <Link href={a.href} className="img-placeholder flex h-[130px] items-center justify-center rounded-[18px] px-3 desk:h-[170px] desk:rounded-[20px]">
                <span className="rounded-full bg-white px-4 py-2 text-center text-[13px] font-semibold shadow-[0_1px_2px_rgba(15,42,51,0.06)]">{a.label}</span>
              </Link>
            </li>
          ))}
        </ul>
      </section>

      <section aria-labelledby="alphabet" className="mt-12 desk:mt-14">
        <SectionHead id="alphabet" title={t("alphabet")} />
        <AlphabetNav active={null} href={(l) => `/dorilar/${(l ?? "a").toLowerCase()}`} digits size={38} label={t("alphabet")} />
        <div className="mt-6 flex flex-col gap-3 tab:flex-row">
          <Link href="/dori-shakllari" className={buttonClass("outline", "lg", "tab:min-w-[260px]")}>
            {t("searchByForm")}
          </Link>
          <Link href="/katalog" className={buttonClass("primary", "lg", "tab:min-w-[200px]")}>
            {t("catalogCta")}
          </Link>
        </div>
      </section>

      <section className="mt-14 max-w-[820px]">
        <h1 className="title-section">{t("seoTitle")}</h1>
        <div className="mt-4 space-y-3 text-sm leading-[22px] text-ink2">
          <p>{t("seoText1")}</p>
          <p>
            {cond
              ? t("seoText2", {
                  count: cond.active_branches,
                  threshold: formatPrice(cond.free_delivery_threshold, locale),
                  minutes: cond.prep_minutes,
                })
              : t("seoText2Short")}
          </p>
        </div>
      </section>
    </div>
  );
}
