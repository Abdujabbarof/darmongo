import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { accountApi, requireMe } from "@/lib/account-server";
import type { Address } from "@/lib/api/types";
import { AccountFrame } from "@/components/account/AccountFrame";
import { AddressForm } from "@/components/account/Addresses";

// S22c — manzilni tahrirlash: PATCH /me/addresses/{id} (ro‘yxatdan topiladi — alohida GET yo‘q).
type P = { params: Promise<{ locale: string; id: string }> };

export async function generateMetadata({ params }: P): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "account" });
  return { title: t("editAddress"), robots: { index: false, follow: false } };
}

export default async function EditAddressPage({ params }: P) {
  const { locale, id } = await params;
  setRequestLocale(locale);
  const here = `/profil/manzillar/${id}`;
  const me = await requireMe(locale, here);
  const [t, data] = await Promise.all([getTranslations("account"), accountApi<{ items: Address[] }>("/me/addresses", locale, here)]);
  const a = data?.items.find((x) => String(x.id) === id);
  if (!a) notFound();
  return (
    <AccountFrame me={me} active="addresses" title={t("editAddress")} crumbs={[{ href: "/profil/manzillar", label: t("addresses") }]} testId="s22c-edit">
      <AddressForm initial={a} />
    </AccountFrame>
  );
}
