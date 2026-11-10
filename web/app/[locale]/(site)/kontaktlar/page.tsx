import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { apiOr } from "@/lib/api/server";
import type { PublicSettings } from "@/lib/api/types";
import { getBranches } from "@/lib/branch-server";
import { shortBranchName, telHref } from "@/lib/format";
import { alternates } from "@/lib/seo";
import { Icon } from "@/components/ui/Icon";
import { PageTop } from "@/components/ui/PageTop";
import { BranchesMap, ContactForm } from "./parts";

// S38 — Kontaktlar: aloqa markazi (GET /settings/public), filiallar xaritasi (GET /branches), murojaat (POST /feedback).
export async function generateMetadata({ params }: { params: Promise<{ locale: string }> }): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "meta" });
  return { title: t("contactsTitle"), description: t("contactsDescription"), alternates: alternates("/kontaktlar", locale) };
}

export default async function ContactsPage({ params }: { params: Promise<{ locale: string }> }) {
  const { locale } = await params;
  setRequestLocale(locale);
  const t = await getTranslations("contacts");
  const tc = await getTranslations("common");
  const [settings, branches] = await Promise.all([apiOr<PublicSettings | null>("/settings/public", null, { revalidate: 300 }), getBranches()]);
  const pins = branches
    .filter((b) => b.status === "active")
    .map((b) => ({ id: b.id, lat: b.lat, lng: b.lng, label: shortBranchName(b.name) }));

  return (
    <div className="container-dg pb-16 desk:pb-20">
      <PageTop crumbs={[{ href: "/", label: tc("home") }, { label: t("title") }]} title={t("title")} />
      <div className="grid grid-cols-1 gap-8 desk:grid-cols-2">
        <div className="min-w-0">
          {settings?.support_phone && (
            <div className="grid grid-cols-1 gap-3.5 tab:grid-cols-2">
              <a href={telHref(settings.support_phone)} className="block rounded-[20px] bg-neutral px-[22px] pb-5 pt-5 hover:bg-[#e8f0f2]">
                <span className="flex items-center gap-2.5 text-[13px] text-ink2">
                  <Icon name="phone" size={18} className="text-primary-d" />
                  {t("callCenter")}
                </span>
                <span className="mt-3 block text-base font-semibold">{settings.support_phone}</span>
                <span className="mt-1 block text-xs text-ink3">{t("callCenterSub")}</span>
              </a>
            </div>
          )}
          <div className="relative mt-3.5 h-[240px] overflow-hidden rounded-2xl desk:h-[300px]">
            <BranchesMap pins={pins} label={t("mapLabel")} />
          </div>
          <Link href="/dorixonalar" className="mt-4 inline-flex min-h-11 items-center gap-1 text-sm font-semibold text-primary-d underline underline-offset-4">
            {t("allPharmacies")}
          </Link>
        </div>
        <ContactForm />
      </div>
    </div>
  );
}
