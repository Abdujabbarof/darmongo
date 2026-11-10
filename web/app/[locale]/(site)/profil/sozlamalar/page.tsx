import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { requireMe } from "@/lib/account-server";
import { AccountFrame } from "@/components/account/AccountFrame";
import { SettingsForm } from "@/components/account/Settings";

// S27c — Sozlamalar: til, bildirishnomalar (SMS, push, aksiyalar), tizimdan chiqish.
type P = { params: Promise<{ locale: string }> };

export async function generateMetadata({ params }: P): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "account" });
  return { title: t("settings"), robots: { index: false, follow: false } };
}

export default async function SettingsPage({ params }: P) {
  const { locale } = await params;
  setRequestLocale(locale);
  const me = await requireMe(locale, "/profil/sozlamalar");
  const t = await getTranslations("account");
  return (
    <AccountFrame me={me} active="settings" title={t("settings")} testId="s27c">
      <SettingsForm me={me} />
    </AccountFrame>
  );
}
