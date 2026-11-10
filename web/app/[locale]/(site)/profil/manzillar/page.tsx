import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { accountApi, requireMe } from "@/lib/account-server";
import type { Address } from "@/lib/api/types";
import { AccountFrame } from "@/components/account/AccountFrame";
import { AddressList } from "@/components/account/Addresses";
import { EmptyState } from "@/components/catalog/States";
import { buttonClass } from "@/components/ui/Button";
import { Icon } from "@/components/ui/Icon";

// S22b — Manzillarim: GET /me/addresses, o‘chirish — DELETE /me/addresses/{id}.
type P = { params: Promise<{ locale: string }> };

export async function generateMetadata({ params }: P): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "account" });
  return { title: t("addresses"), robots: { index: false, follow: false } };
}

export default async function AddressesPage({ params }: P) {
  const { locale } = await params;
  setRequestLocale(locale);
  const me = await requireMe(locale, "/profil/manzillar");
  const [t, data] = await Promise.all([getTranslations("account"), accountApi<{ items: Address[] }>("/me/addresses", locale, "/profil/manzillar")]);
  const items = data?.items ?? [];
  const add = (
    <Link href="/profil/manzillar/yangi" className={buttonClass("outline", "lg", "w-full tab:w-[300px]")} data-testid="address-add">
      <Icon name="plus" size={18} />
      {t("addAddress")}
    </Link>
  );
  return (
    <AccountFrame me={me} active="addresses" title={t("addresses")} note={items.length ? t("addressCount", { count: items.length }) : undefined} testId="s22b">
      {items.length ? (
        <>
          <AddressList items={items} />
          <div className="mt-6">{add}</div>
        </>
      ) : (
        <EmptyState kind="pin" title={t("noAddresses")} text={t("noAddressesText")} action={add} />
      )}
    </AccountFrame>
  );
}
