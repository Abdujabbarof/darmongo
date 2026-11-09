import { getTranslations, setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { CheckoutHeader } from "@/components/site/CheckoutHeader";
import { getShellData, SiteShell } from "@/components/site/SiteShell";

// S16–S19: rasmiylashtirish qobig‘i — chalg‘ituvchi menyusiz header va qisqa pastki qism (checkout_end).
export default async function CheckoutLayout({ children, params }: { children: React.ReactNode; params: Promise<{ locale: string }> }) {
  const { locale } = await params;
  setRequestLocale(locale);
  const [data, t] = await Promise.all([getShellData(), getTranslations("checkout")]);
  return (
    <SiteShell data={data}>
      <div className="flex min-h-dvh flex-col bg-white">
        <CheckoutHeader phone={data.settings?.support_phone} />
        <main id="main" tabIndex={-1} className="flex-1 outline-none">
          {children}
        </main>
        <footer className="border-t border-line">
          <div className="container-dg flex flex-col gap-1 py-5 text-xs text-ink2 tab:flex-row tab:justify-between">
            <span>© {new Date().getFullYear()} DarmonGo</span>
            <Link href="/sahifa/offer" className="hover:text-ink">
              {t("footerLegal")}
            </Link>
          </div>
        </footer>
      </div>
    </SiteShell>
  );
}
