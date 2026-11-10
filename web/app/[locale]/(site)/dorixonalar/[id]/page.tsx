import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { api, ApiError } from "@/lib/api/server";
import type { BranchDetail } from "@/lib/api/types";
import { branchDisplayName as displayName, formatPhone, telHref } from "@/lib/format";
import { alternates, SITE_URL } from "@/lib/seo";
import { BranchActions, BranchMap, NearbyList } from "@/components/branches/Branches";
import { Icon, type IconName } from "@/components/ui/Icon";
import { PageTop } from "@/components/ui/PageTop";

// S29 — Dorixona sahifasi: GET /branches/{id} — manzil, ish vaqti, telefon, xizmatlar, xarita, yaqin filiallar.
type P = { params: Promise<{ locale: string; id: string }> };

async function load(id: string): Promise<BranchDetail | null> {
  if (!/^\d+$/.test(id)) return null;
  try {
    return await api<BranchDetail>(`/branches/${id}`, { revalidate: 300 });
  } catch (e) {
    if (e instanceof ApiError && (e.status === 404 || e.status === 400)) return null;
    throw e;
  }
}

export async function generateMetadata({ params }: P): Promise<Metadata> {
  const { locale, id } = await params;
  const d = await load(id);
  if (!d) return {};
  const t = await getTranslations({ locale, namespace: "branches" });
  return {
    title: displayName(d.branch.name),
    description: t("branchMeta", { name: displayName(d.branch.name), address: d.branch.address }),
    alternates: alternates(`/dorixonalar/${id}`, locale),
  };
}

export default async function BranchPage({ params }: P) {
  const { locale, id } = await params;
  setRequestLocale(locale);
  const d = await load(id);
  if (!d) notFound();
  const [t, tc] = await Promise.all([getTranslations("branches"), getTranslations("common")]);
  const b = d.branch;
  // BE-35: telefon va ish vaqti — filialning o‘z qiymatlari (telefon bo‘sh bo‘lsa backend umumiy raqamni beradi)
  const hours = d.hours === "24/7" || b.is_24_7 ? t("hours247") : d.hours || "—";
  const rows: { icon: IconName; label: string; value: React.ReactNode }[] = [
    { icon: "pin", label: t("address"), value: b.address },
    { icon: "clock", label: t("hours"), value: hours },
    ...(d.phone ? [{ icon: "phone" as IconName, label: t("phone"), value: <a href={telHref(d.phone)} className="hover:text-primary-d">{formatPhone(d.phone)}</a> }] : []),
    ...(d.services.includes("delivery") ? [{ icon: "scooter" as IconName, label: t("delivery"), value: t("deliveryText") }] : []),
  ];
  const jsonLd = {
    "@context": "https://schema.org",
    "@type": "Pharmacy",
    name: displayName(b.name),
    address: { "@type": "PostalAddress", streetAddress: b.address, addressLocality: "Toshkent", addressCountry: "UZ" },
    geo: { "@type": "GeoCoordinates", latitude: b.lat, longitude: b.lng },
    telephone: d.phone || undefined,
    openingHours: b.is_24_7 ? "Mo-Su 00:00-23:59" : undefined,
    url: `${SITE_URL}${locale === "ru" ? "/ru" : ""}/dorixonalar/${b.id}`,
  };

  return (
    <div className="container-dg pb-12 desk:pb-16" data-testid="s29">
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(jsonLd).replace(/</g, "\\u003c") }} />
      <PageTop crumbs={[{ href: "/", label: tc("home") }, { href: "/dorixonalar", label: t("title") }, { label: b.district || displayName(b.name) }]} title={displayName(b.name)} />
      <p className="-mt-3 flex flex-wrap gap-2 text-xs font-bold">
        {b.is_24_7 && <span className="rounded-md bg-soft px-2 py-1 text-primary-d">{t("open247")}</span>}
        {d.services.includes("pickup") && <span className="rounded-md bg-neutral px-2 py-1">{t("pickup")}</span>}
        {d.services.includes("delivery") && <span className="rounded-md bg-neutral px-2 py-1">{t("deliveryBadge")}</span>}
      </p>
      <div className="mt-6 grid grid-cols-1 gap-5 desk:grid-cols-[minmax(0,42fr)_minmax(0,58fr)] desk:gap-6">
        <section className="rounded-3xl bg-neutral p-5 tab:p-6" aria-label={t("info")}>
          <dl className="flex flex-col gap-4">
            {rows.map((r) => (
              <div key={r.label} className="flex gap-3.5">
                <Icon name={r.icon} size={18} className="mt-0.5 shrink-0 text-primary-d" />
                <div className="min-w-0">
                  <dt className="text-[13px] text-ink2">{r.label}</dt>
                  <dd className="mt-1 text-[15px] font-medium leading-5">{r.value}</dd>
                </div>
              </div>
            ))}
          </dl>
          <BranchActions b={b} />
        </section>
        <div className="relative h-[260px] overflow-hidden rounded-[22px] bg-map tab:h-[320px] desk:h-auto desk:min-h-[356px]">
          <BranchMap b={b} nearby={d.nearby} />
        </div>
      </div>
      {d.nearby.length > 0 && (
        <section className="mt-10 desk:max-w-[744px]" aria-labelledby="nearby-title">
          <h2 id="nearby-title" className="text-[22px] font-bold tab:text-2xl">
            {t("nearby")}
          </h2>
          <div className="mt-5">
            <NearbyList items={d.nearby} />
          </div>
        </section>
      )}
    </div>
  );
}
