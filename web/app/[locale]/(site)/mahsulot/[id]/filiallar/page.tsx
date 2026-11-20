import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { apiOr } from "@/lib/api/server";
import type { Availability } from "@/lib/api/types";
import { getCurrentBranch } from "@/lib/branch-server";
import { formatPrice, productName } from "@/lib/format";
import { canSplit, unitName } from "@/lib/product";
import { getProductPage, parseId } from "@/lib/product-server";
import { alternates } from "@/lib/seo";
import { ProductThumb } from "@/components/catalog/ProductThumb";
import { BranchStockList } from "@/components/product/BranchStockList";
import { PageTop } from "@/components/ui/PageTop";

// S14 — Filiallarda mavjudlik: GET /products/{id}/availability?lat&lng (manzil tanlangan bo‘lsa — masofa bilan).
type P = { params: Promise<{ locale: string; id: string }> };

export async function generateMetadata({ params }: P): Promise<Metadata> {
  const { locale, id } = await params;
  const data = await getProductPage(parseId(id));
  if (!data) return {};
  const t = await getTranslations({ locale, namespace: "branchStock" });
  return {
    title: t("metaTitle", { name: productName(data.product, locale) }),
    alternates: alternates(`/mahsulot/${data.product.id}/filiallar`, locale),
  };
}

export default async function BranchStockPage({ params }: P) {
  const { locale, id } = await params;
  setRequestLocale(locale);
  const data = await getProductPage(parseId(id));
  if (!data) notFound();
  const p = data.product;
  const branch = await getCurrentBranch();
  const geo = branch?.lat !== undefined && branch.lng !== undefined ? `?lat=${branch.lat}&lng=${branch.lng}` : "";
  const [avail, t, tc] = await Promise.all([
    apiOr<Availability>(`/products/${p.id}/availability${geo}`, { product_id: p.id, items: [] }),
    getTranslations("branchStock"),
    getTranslations("common"),
  ]);
  const name = productName(p, locale);
  const unit = unitName(p, locale);
  const count = avail.items.filter((b) => b.available_units > 0).length;
  const split = canSplit(p);

  return (
    <div className="container-dg pb-12">
      <PageTop
        crumbs={[{ href: "/", label: tc("home") }, { href: `/mahsulot/${p.id}`, label: name }, { label: t("crumb") }]}
        title={t("title", { count })}
      />
      <div className="mb-6 flex items-center gap-3.5">
        <ProductThumb src={p.image_url} className="size-14 rounded-xl" />
        <div className="min-w-0">
          <p className="truncate text-[15px] font-bold">{name}</p>
          <p className="text-[13px] text-ink2">
            {split
              ? t("prices", { pack: formatPrice(p.pack_price, locale), unit, unitPrice: formatPrice(p.unit_price, locale) })
              : t("packPrice", { pack: formatPrice(p.pack_price, locale) })}
          </p>
        </div>
      </div>
      <BranchStockList items={avail.items} productId={p.id} upp={p.units_per_pack} unit={unit} split={split} />
    </div>
  );
}
