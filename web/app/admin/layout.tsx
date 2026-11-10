import type { Metadata, Viewport } from "next";
import { NextIntlClientProvider } from "next-intl";
import { getLocale, getTranslations } from "next-intl/server";
import { onest, outfit } from "@/lib/fonts";
import "../globals.css";

// Admin panel (A01–A12) — saytdan alohida root layout: [locale] segmentisiz, til NEXT_LOCALE cookie’sidan.
export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("admin");
  return { title: { default: t("metaTitle"), template: `%s — ${t("metaTitle")}` }, robots: { index: false, follow: false } };
}

export const viewport: Viewport = { themeColor: "#0F2A33", width: "device-width", initialScale: 1 };

export default async function AdminRootLayout({ children }: { children: React.ReactNode }) {
  const locale = await getLocale();
  const t = await getTranslations("common");
  return (
    <html lang={locale} className={`${outfit.variable} ${onest.variable}`}>
      <body className="bg-neutral">
        <a href="#main" className="sr-only focus:not-sr-only focus:fixed focus:left-4 focus:top-4 focus:z-[100] focus:rounded-full focus:bg-primary focus:px-5 focus:py-3 focus:text-ink">
          {t("skipToContent")}
        </a>
        <NextIntlClientProvider>{children}</NextIntlClientProvider>
      </body>
    </html>
  );
}
