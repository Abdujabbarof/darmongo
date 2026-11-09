import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { CheckoutMethod } from "@/components/checkout/CheckoutMethod";
import { StepsBar } from "@/components/checkout/Parts";

// S16 / S17 — Olish usuli: olib ketish (filial tanlovi) yoki yetkazib berish (manzil). Narx — POST /checkout/quote.
export async function generateMetadata({ params }: { params: Promise<{ locale: string }> }): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "checkout" });
  return { title: t("metaMethod"), robots: { index: false, follow: false } };
}

export default async function CheckoutPage({ params }: { params: Promise<{ locale: string }> }) {
  const { locale } = await params;
  setRequestLocale(locale);
  return (
    <div className="container-dg pb-12 pt-[18px] tab:pt-7">
      <StepsBar active={1} />
      <div className="mt-[30px]">
        <CheckoutMethod />
      </div>
    </div>
  );
}
