import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { CheckoutPayment } from "@/components/checkout/CheckoutPayment";
import { StepsBar } from "@/components/checkout/Parts";

// S18 — To‘lov va tasdiqlash: usul (quote.payment_methods), e-retsept, tekshiruv, POST /orders.
export async function generateMetadata({ params }: { params: Promise<{ locale: string }> }): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "payment" });
  return { title: t("title"), robots: { index: false, follow: false } };
}

export default async function PaymentPage({ params }: { params: Promise<{ locale: string }> }) {
  const { locale } = await params;
  setRequestLocale(locale);
  return (
    <div className="container-dg pb-12 pt-[18px] tab:pt-7">
      <StepsBar active={2} />
      <div className="mt-[30px]">
        <CheckoutPayment />
      </div>
    </div>
  );
}
