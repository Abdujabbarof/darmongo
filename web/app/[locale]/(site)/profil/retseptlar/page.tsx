import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { accountApi, requireMe } from "@/lib/account-server";
import type { Prescription } from "@/lib/api/types";
import { cn } from "@/lib/cn";
import { formatDate } from "@/lib/format";
import { AccountFrame } from "@/components/account/AccountFrame";
import { PrescriptionToCart } from "@/components/account/CabinetActions";
import { EmptyState } from "@/components/catalog/States";
import { Icon } from "@/components/ui/Icon";

// S26 — Retseptlarim: GET /me/prescriptions (DMED integratsiyasigacha — namunaviy, `source: demo`).
type P = { params: Promise<{ locale: string }> };

export async function generateMetadata({ params }: P): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "account" });
  return { title: t("prescriptions"), robots: { index: false, follow: false } };
}

export default async function PrescriptionsPage({ params }: P) {
  const { locale } = await params;
  setRequestLocale(locale);
  const here = "/profil/retseptlar";
  const me = await requireMe(locale, here);
  const [t, data] = await Promise.all([getTranslations("account"), accountApi<{ items: Prescription[] }>("/me/prescriptions", locale, here)]);
  const items = data?.items ?? [];
  const active = items.filter((x) => x.status === "active").length;
  const badge = (rx: Prescription) =>
    rx.status === "active"
      ? t("rxActive", { date: formatDate(rx.valid_until, locale) })
      : rx.status === "used"
        ? t("rxUsed")
        : t("rxExpired", { date: formatDate(rx.valid_until, locale) });

  return (
    <AccountFrame me={me} active="prescriptions" title={t("prescriptions")} note={active ? t("rxCount", { count: active }) : undefined} testId="s26">
      <p className="flex items-start gap-3.5 rounded-2xl bg-soft px-5 py-3.5 text-[13px] leading-[18px]">
        <Icon name="doc" size={18} className="mt-px shrink-0 text-primary-d" />
        {t("rxInfo")}
      </p>
      {items.length === 0 ? (
        <div className="mt-5">
          <EmptyState kind="doc" title={t("noRx")} text={t("noRxText")} />
        </div>
      ) : (
        <ul className="mt-5 flex flex-col gap-4">
          {items.map((rx) => (
            <li key={rx.id} className="rounded-[22px] border border-line bg-white p-5 tab:p-6" data-testid="rx-card">
              <div className="flex flex-col gap-2 tab:flex-row tab:items-start tab:justify-between">
                <h2 className="text-base font-semibold">{t("rxNo", { number: rx.number })}</h2>
                <span
                  className={cn(
                    "order-last self-start rounded-md px-2 py-1 text-[11px] font-bold tab:order-none",
                    rx.status === "active" ? "bg-soft text-primary-d" : "bg-neutral text-ink",
                  )}
                >
                  {badge(rx)}
                </span>
                <p className="text-[13px] text-ink2 tab:hidden">{t("rxMeta", { date: formatDate(rx.issued_at, locale, { year: true }), doctor: [rx.doctor, rx.clinic].filter(Boolean).join(", ") })}</p>
              </div>
              <p className="mt-1.5 text-[13px] text-ink2 max-tab:hidden">
                {t("rxMeta", { date: formatDate(rx.issued_at, locale, { year: true }), doctor: [rx.doctor, rx.clinic].filter(Boolean).join(", ") })}
              </p>
              <ul className="mt-4 flex flex-col gap-3">
                {rx.items.map((it) => (
                  <li key={it.inn} className="flex items-center gap-3 text-sm">
                    <Icon name="rx" size={20} className="shrink-0 text-danger" />
                    <span className="min-w-0 flex-1 font-medium">{it.title}</span>
                    <span className="shrink-0 text-[13px] text-ink2">{t("packs", { count: it.packs })}</span>
                  </li>
                ))}
              </ul>
              {rx.status === "active" && <PrescriptionToCart rx={rx} />}
            </li>
          ))}
        </ul>
      )}
    </AccountFrame>
  );
}
