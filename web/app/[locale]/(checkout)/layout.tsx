import { setRequestLocale } from "next-intl/server";
import { CheckoutHeader } from "@/components/site/CheckoutHeader";
import { getShellData, SiteShell } from "@/components/site/SiteShell";

// S16–S19: rasmiylashtirish qobig‘i (sahifalar 3-bosqichda qo‘shiladi).
export default async function CheckoutLayout({ children, params }: { children: React.ReactNode; params: Promise<{ locale: string }> }) {
  const { locale } = await params;
  setRequestLocale(locale);
  const data = await getShellData();
  return (
    <SiteShell data={data}>
      <div className="flex min-h-dvh flex-col bg-white">
        <CheckoutHeader phone={data.settings?.support_phone} />
        <main id="main" tabIndex={-1} className="flex-1 outline-none">
          {children}
        </main>
      </div>
    </SiteShell>
  );
}
