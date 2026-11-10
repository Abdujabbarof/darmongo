import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { accountApi, requireMe } from "@/lib/account-server";
import type { Address } from "@/lib/api/types";
import { AccountFrame } from "@/components/account/AccountFrame";
import { AddressForm } from "@/components/account/Addresses";

// S22c — Yangi manzil: POST /me/addresses.
type P = { params: Promise<{ locale: string }> };

export async function generateMetadata({ params }: P): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "account" });
  return { title: t("newAddress"), robots: { index: false, follow: false } };
}

export default async function NewAddressPage({ params }: P) {
  const { locale } = await params;
  setRequestLocale(locale);
  const here = "/profil/manzillar/yangi";
  const me = await requireMe(locale, here);
  const [t, data] = await Promise.all([getTranslations("account"), accountApi<{ items: Address[] }>("/me/addresses", locale, here)]);
  return (
    <AccountFrame me={me} active="addresses" title={t("newAddress")} crumbs={[{ href: "/profil/manzillar", label: t("addresses") }]} testId="s22c">
      <AddressForm first={(data?.items.length ?? 0) === 0} />
    </AccountFrame>
  );
}
