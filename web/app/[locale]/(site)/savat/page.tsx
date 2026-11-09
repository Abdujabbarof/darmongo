import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { getCurrentBranch } from "@/lib/branch-server";
import { getProducts } from "@/lib/catalog-server";
import { ProductCard } from "@/components/catalog/ProductCard";
import { CartPage } from "@/components/checkout/CartPage";
import { Carousel } from "@/components/home/Carousel";
import { PageTop } from "@/components/ui/PageTop";

// S15 — Savat (brauzerdagi savat + POST /checkout/quote). «Siz uchun» — ommabop mahsulotlar.
export async function generateMetadata({ params }: { params: Promise<{ locale: string }> }): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "cartPage" });
  return { title: t("title"), robots: { index: false, follow: true } };
}

export default async function SavatPage({ params }: { params: Promise<{ locale: string }> }) {
  const { locale } = await params;
  setRequestLocale(locale);
  const [t, tc, branch] = await Promise.all([getTranslations("cartPage"), getTranslations("common"), getCurrentBranch()]);
  const recs = await getProducts(`/products?sort=popular&limit=10${branch ? `&branch_id=${branch.id}` : ""}`).catch(() => null);
  const recommendations =
    recs && recs.items.length > 0 ? (
      <section aria-labelledby="for-you" className="mt-12 desk:mt-14">
        <h2 id="for-you" className="title-section mb-[18px]">
          {t("forYou")}
        </h2>
        <Carousel label={t("forYou")}>
          {recs.items.map((p) => (
            <ProductCard key={p.id} p={p} className="w-full" />
          ))}
        </Carousel>
      </section>
    ) : null;
  return (
    <div className="container-dg pb-12">
      <PageTop crumbs={[{ href: "/", label: tc("home") }, { label: t("title") }]} title={t("title")} />
      <CartPage recommendations={recommendations} />
    </div>
  );
}
