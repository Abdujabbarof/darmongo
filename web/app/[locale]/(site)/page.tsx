import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { apiOr } from "@/lib/api/server";
import type { PublicSettings } from "@/lib/api/types";
import { getBranches } from "@/lib/branch-server";
import { formatPrice } from "@/lib/format";
import { alternates } from "@/lib/seo";
import { buttonClass } from "@/components/ui/Button";
import { Icon, type IconName } from "@/components/ui/Icon";

// S01 qobig‘i (1-bosqich): afzalliklar va SEO bloki. Bannerlar, tablar, karusellar — 2-bosqichda (GET /home).
export async function generateMetadata({ params }: { params: Promise<{ locale: string }> }): Promise<Metadata> {
  const { locale } = await params;
  return { alternates: alternates("/", locale) };
}

export default async function HomePage({ params }: { params: Promise<{ locale: string }> }) {
  const { locale } = await params;
  setRequestLocale(locale);
  const t = await getTranslations("home");
  const [settings, branches] = await Promise.all([apiOr<PublicSettings | null>("/settings/public", null, { revalidate: 300 }), getBranches()]);
  const active = branches.filter((b) => b.status === "active").length;

  const benefits: { icon: IconName; title: string; text: string }[] = [];
  if (settings) {
    benefits.push({
      icon: "box",
      title: t("benefitDeliveryTitle"),
      text: t("benefitDeliveryText", { threshold: formatPrice(settings.free_delivery_threshold, locale), fee: formatPrice(settings.delivery_fee, locale) }),
    });
  }
  benefits.push({ icon: "pin", title: t("benefitNearestTitle"), text: t("benefitNearestText") });
  if (active > 0 && settings) {
    benefits.push({ icon: "clock", title: t("benefitBranchesTitle", { count: active }), text: t("benefitBranchesText", { minutes: settings.prep_minutes }) });
  }
  benefits.push({ icon: "blister", title: t("benefitSplitTitle"), text: t("benefitSplitText") });

  return (
    <div className="container-dg pb-16 pt-6 desk:pt-8">
      <ul className="no-scrollbar -mx-[var(--pad)] flex snap-x scroll-px-[var(--pad)] gap-3.5 overflow-x-auto px-[var(--pad)] desk:mx-0 desk:grid desk:grid-cols-4 desk:gap-5 desk:overflow-visible desk:px-0">
        {benefits.map((b) => (
          <li key={b.title} className="flex w-[260px] shrink-0 snap-start items-start gap-3.5 rounded-2xl bg-soft p-4 tab:w-[300px] desk:w-auto desk:p-5">
            <span className="flex size-9 shrink-0 items-center justify-center rounded-full bg-white text-primary-d">
              <Icon name={b.icon} size={18} />
            </span>
            <span className="min-w-0">
              <span className="block text-sm font-semibold">{b.title}</span>
              <span className="mt-1 block text-xs leading-4 text-ink2">{b.text}</span>
            </span>
          </li>
        ))}
      </ul>

      <section className="mt-14 max-w-[820px]">
        <h1 className="title-section">{t("seoTitle")}</h1>
        <Link href="/katalog" className={buttonClass("primary", "lg", "mt-6 w-full tab:w-auto")}>
          {t("catalogCta")}
        </Link>
      </section>
    </div>
  );
}
