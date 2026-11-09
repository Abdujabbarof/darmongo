import { setRequestLocale } from "next-intl/server";
import { apiOr } from "@/lib/api/server";
import type { PagesList } from "@/lib/api/types";
import { BottomNav } from "@/components/site/BottomNav";
import { Footer } from "@/components/site/Footer";
import { Header } from "@/components/site/Header";
import { getShellData, SiteShell } from "@/components/site/SiteShell";

export default async function SiteLayout({ children, params }: { children: React.ReactNode; params: Promise<{ locale: string }> }) {
  const { locale } = await params;
  setRequestLocale(locale);
  const [data, pages] = await Promise.all([getShellData(), apiOr<PagesList>("/pages", { groups: {} }, { revalidate: 300 })]);
  return (
    <SiteShell data={data}>
      <div className="flex min-h-dvh flex-col max-tab:pb-[calc(var(--bottom-nav-h)+env(safe-area-inset-bottom))]">
        <Header />
        <main id="main" tabIndex={-1} className="flex-1 outline-none">
          {children}
        </main>
        <Footer categories={data.categories} pages={pages} settings={data.settings} />
      </div>
      <BottomNav />
    </SiteShell>
  );
}
