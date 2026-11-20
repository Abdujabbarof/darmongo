import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { accountApi, requireMe } from "@/lib/account-server";
import type { OrderList } from "@/lib/api/types";
import { previewImages } from "@/lib/order-names";
import { AccountFrame, accountMenu } from "@/components/account/AccountFrame";
import { LogoutButton } from "@/components/account/LogoutButton";
import { OrderCard } from "@/components/account/OrderCard";
import { ProfileForm } from "@/components/account/ProfileForm";
import { Icon } from "@/components/ui/Icon";

// S22 — Profil: shaxsiy ma’lumotlar (PATCH /me) va faol buyurtmalar (GET /orders?group=active). Mobilda — menyu ro‘yxati.
type P = { params: Promise<{ locale: string }> };

export async function generateMetadata({ params }: P): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "account" });
  return { title: t("profile"), robots: { index: false, follow: false } };
}

export default async function ProfilePage({ params }: P) {
  const { locale } = await params;
  setRequestLocale(locale);
  const me = await requireMe(locale, "/profil");
  const [t, orders] = await Promise.all([getTranslations("account"), accountApi<OrderList>("/orders?group=active&limit=2", locale, "/profil")]);
  const active = orders?.items ?? [];
  const images = await previewImages(active);

  return (
    <AccountFrame me={me} active="profile" title={t("profile")} testId="s22">
      <ProfileForm me={me} />

      <nav aria-label={t("menu")} className="mt-5 tab:hidden">
        <ul>
          {accountMenu(me)
            .slice(1)
            .map((m) => (
              <li key={m.key} className="border-b border-line">
                <Link href={m.href} className="flex min-h-[52px] items-center gap-3.5 px-1.5 text-[15px]">
                  <Icon name={m.icon} size={18} className="text-ink2" />
                  <span className="flex-1">{t(m.key)}</span>
                  {m.count > 0 && <span className="flex h-[22px] min-w-[22px] items-center justify-center rounded-full bg-primary px-1 text-[11px] font-semibold">{m.count > 99 ? "99+" : m.count}</span>}
                  <Icon name="chev-r" size={14} className="text-ink3" />
                </Link>
              </li>
            ))}
          <li className="border-b border-line">
            <LogoutButton variant="row" />
          </li>
        </ul>
      </nav>

      <section className="mt-9 max-tab:hidden" aria-labelledby="active-title">
        <div className="flex items-baseline justify-between gap-4">
          <h2 id="active-title" className="text-xl font-semibold">
            {t("activeOrders")}
          </h2>
          <Link href="/profil/buyurtmalar" className="text-sm text-primary-d hover:underline">
            {t("all")}
          </Link>
        </div>
        {active.length > 0 ? (
          <div className="mt-4 grid grid-cols-1 gap-4 desk:grid-cols-2">
            {active.map((o) => (
              <OrderCard key={o.id} o={o} images={images} />
            ))}
          </div>
        ) : (
          <p className="mt-4 rounded-[22px] border border-line p-6 text-sm text-ink2">
            {t("noActive")}{" "}
            <Link href="/katalog" className="font-semibold text-primary-d underline underline-offset-2">
              {t("toCatalog")}
            </Link>
          </p>
        )}
      </section>
    </AccountFrame>
  );
}
