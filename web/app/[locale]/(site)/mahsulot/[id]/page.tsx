import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import type { Product, ProductPage } from "@/lib/api/types";
import { capitalize, seg } from "@/lib/catalog";
import { catName, formatPrice, productName } from "@/lib/format";
import { countryLabel, formLabel, substanceLabel } from "@/lib/labels";
import { findCategory, getCategories } from "@/lib/catalog-server";
import { canSplit } from "@/lib/product";
import { getProductPage, parseId } from "@/lib/product-server";
import { alternates, SITE_URL } from "@/lib/seo";
import { ProductCard } from "@/components/catalog/ProductCard";
import { Carousel } from "@/components/home/Carousel";
import { ProductBuy } from "@/components/product/ProductBuy";
import { ProductTabs, type InfoSection } from "@/components/product/ProductTabs";
import { Icon } from "@/components/ui/Icon";
import { Breadcrumbs } from "@/components/ui/PageTop";

// S13 — Mahsulot sahifasi: GET /products/{id}?branch_id (+ M4 `?buy=1`). Sharhlar va reyting — D-56, yashirin.
type P = { params: Promise<{ locale: string; id: string }>; searchParams: Promise<Record<string, string | string[] | undefined>> };

export async function generateMetadata({ params }: P): Promise<Metadata> {
  const { locale, id } = await params;
  const data = await getProductPage(parseId(id));
  if (!data) return {};
  const t = await getTranslations({ locale, namespace: "pdp" });
  const p = data.product;
  const name = productName(p, locale);
  return {
    title: name,
    description: t("metaDescription", { name, price: formatPrice(p.pack_price, locale) }),
    alternates: alternates(`/mahsulot/${p.id}`, locale),
  };
}

function expiryLabel(iso: string, locale: string): string {
  const d = new Date(iso);
  const uz = ["yanvar", "fevral", "mart", "aprel", "may", "iyun", "iyul", "avgust", "sentabr", "oktabr", "noyabr", "dekabr"];
  const ru = ["января", "февраля", "марта", "апреля", "мая", "июня", "июля", "августа", "сентября", "октября", "ноября", "декабря"];
  return locale === "ru" ? `до ${ru[d.getMonth()]} ${d.getFullYear()} г.` : `${d.getFullYear()}-yil ${uz[d.getMonth()]}gacha`;
}

function Gallery({ p, name }: { p: Product; name: string }) {
  // W-59: foto ramkani to‘ldiradi (cover, oq fon, ingichka chegara). Fotolar kvadrat, mahsulot atrofida ≥ 11% oq joy bor —
  // 5:4 / 1:0,86 ramkada tepa-pastdan 10% / 7% kesilsa ham quti kesilmaydi. Mahsulotda bitta foto — miniatyura va nuqtalar yo‘q.
  if (p.image_url)
    return (
      <div data-testid="pdp-gallery">
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img src={p.image_url} alt={name} className="aspect-[1/0.8] w-full rounded-3xl border border-line bg-white object-cover tab:aspect-[1/0.86]" data-testid="pdp-photo" />
      </div>
    );
  return (
    <div data-testid="pdp-gallery">
      <div className="img-placeholder aspect-[1/0.8] w-full rounded-3xl tab:aspect-[1/0.86]" aria-hidden />
      {/* Mahsulot fotosi yo‘q — dizayndagi miniatyura joylari (joy egallovchi) */}
      <ul aria-hidden className="mt-3.5 hidden grid-cols-4 gap-3 tab:grid">
        {[0, 1, 2, 3].map((i) => (
          <li key={i} className={`img-placeholder aspect-[1/0.8] rounded-[14px] ${i === 0 ? "outline outline-[1.6px] -outline-offset-1 outline-primary" : ""}`} />
        ))}
      </ul>
      <div aria-hidden className="mt-3 flex justify-center gap-1.5 tab:hidden">
        {[0, 1, 2, 3].map((i) => (
          <span key={i} className={`size-1.5 rounded-full ${i === 0 ? "bg-primary" : "bg-line2"}`} />
        ))}
      </div>
    </div>
  );
}

function Section({ id, title, more, items }: { id: string; title: string; more?: { href: string; label: string }; items: Product[] }) {
  return (
    <section aria-labelledby={id} className="mt-12 scroll-mt-24 desk:mt-14" id={id === "analogs-title" ? "analogs" : undefined}>
      <div className="mb-[18px] flex items-baseline justify-between gap-4">
        <h2 id={id} className="title-section">
          {title}
        </h2>
        {more && (
          <Link href={more.href} className="flex min-h-11 shrink-0 items-center gap-1 text-sm font-bold text-primary-d hover:underline tab:min-h-0">
            {more.label}
            <Icon name="chev-r" size={14} />
          </Link>
        )}
      </div>
      <Carousel label={title}>
        {items.map((x) => (
          <ProductCard key={x.id} p={x} className="w-full" />
        ))}
      </Carousel>
    </section>
  );
}

export default async function ProductPageRoute({ params, searchParams }: P) {
  const { locale, id } = await params;
  setRequestLocale(locale);
  const [data, cats, sp, t, tc, tcat] = await Promise.all([
    getProductPage(parseId(id)),
    getCategories(),
    searchParams,
    getTranslations("pdp"),
    getTranslations("common"),
    getTranslations("catalog"),
  ]);
  if (!data) notFound();
  const { product: p, instruction: ins, category } = data as ProductPage;
  const name = productName(p, locale);
  const unit = locale === "ru" ? p.unit_name_ru : p.unit_name_uz;

  const found = category ? findCategory(cats, category.slug) : null;
  const crumbs = [
    { href: "/", label: tc("home") },
    { href: "/katalog", label: tcat("title") },
    ...(found?.parent ? [{ href: `/katalog/${found.parent.slug}`, label: catName(found.parent, locale) }] : []),
    ...(category ? [{ href: `/katalog/${category.slug}`, label: catName(category, locale) }] : []),
    { label: name },
  ];

  const facts: { label: string; value: string; href?: string }[] = [];
  if (p.inn) facts.push({ label: t("factInn"), value: substanceLabel(p.inn), href: `/moddalar/${seg(p.inn)}` });
  if (p.manufacturer)
    facts.push({
      label: t("factMaker"),
      value: p.country ? `${p.manufacturer}, ${countryLabel(p.country, locale)}` : p.manufacturer,
      href: `/ishlab-chiqaruvchilar/${seg(p.manufacturer)}`,
    });
  if (p.brand) facts.push({ label: t("factBrand"), value: p.brand, href: `/brendlar/${seg(p.brand)}` });
  if (p.form) facts.push({ label: t("factForm"), value: capitalize(formLabel(p.form, locale)), href: `/dori-shakllari/${seg(p.form)}` });
  if (p.units_per_pack > 1 && unit) facts.push({ label: t("factPack"), value: t("factPackValue", { n: p.units_per_pack, unit }) });
  if (ins.storage) facts.push({ label: t("factStorage"), value: ins.storage });
  if (data.nearest_expiry) facts.push({ label: t("factExpiry"), value: expiryLabel(data.nearest_expiry, locale) });

  const instruction: InfoSection[] = (
    [
      ["composition", t("insComposition")],
      ["indications", t("insIndications")],
      ["contraindications", t("insContraindications")],
      ["dosage", t("insDosage")],
      ["side_effects", t("insSideEffects")],
      ["storage", t("insStorage")],
    ] as const
  )
    .filter(([k]) => ins[k].trim())
    .map(([k, title]) => ({ id: `ins-${k}`, title, body: ins[k] }));

  const badge = "inline-flex h-6 items-center rounded-md px-2 text-xs font-bold";
  const jsonLd = {
    "@context": "https://schema.org",
    "@type": "Product",
    name,
    sku: p.sku,
    brand: p.brand || undefined,
    offers: {
      "@type": "Offer",
      price: p.pack_price,
      priceCurrency: "UZS",
      availability: p.in_stock ? "https://schema.org/InStock" : "https://schema.org/OutOfStock",
      url: `${SITE_URL}${locale === "ru" ? "/ru" : ""}/mahsulot/${p.id}`,
    },
  };

  return (
    <div className="container-dg pb-10 pt-5 desk:pt-[30px]">
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(jsonLd).replace(/</g, "\\u003c") }} />
      <div className="hidden tab:block">
        <Breadcrumbs crumbs={crumbs} />
      </div>
      {category && (
        <Link href={`/katalog/${category.slug}`} className="-ml-1 flex min-h-11 items-center gap-1 text-[13px] text-ink2 tab:hidden">
          <Icon name="chev-l" size={14} />
          {catName(category, locale)}
        </Link>
      )}

      <div className="mt-2 grid grid-cols-1 gap-5 tab:mt-6 tab:grid-cols-[minmax(0,46fr)_minmax(0,54fr)] tab:gap-6 desk:grid-cols-[440fr_400fr_minmax(300px,380fr)] desk:gap-[30px]">
        <Gallery p={p} name={name} />
        <div className="min-w-0">
          <h1 className="text-[22px] font-bold leading-[30px] desk:text-[26px] desk:leading-[34px]">{name}</h1>
          <div className="mt-3 flex flex-wrap gap-2">
            {p.is_rx ? (
              <span className={`${badge} border border-danger text-danger`}>{t("badgeRx")}</span>
            ) : (
              <span className={`${badge} bg-soft text-primary-d`}>{t("badgeOtc")}</span>
            )}
            {canSplit(p) && <span className={`${badge} bg-neutral text-ink`}>{t("badgeSplit", { unit: unit || "blister" })}</span>}
            {p.cold_chain && <span className={`${badge} bg-soft text-primary-d`}>{t("badgeCold")}</span>}
            {p.discount_percent > 0 && <span className={`${badge} bg-ink text-white`}>−{p.discount_percent}%</span>}
          </div>
          <dl className="mt-6 space-y-3 text-[13px]">
            {facts.map((f) => (
              <div key={f.label} className="grid grid-cols-[minmax(110px,170px)_1fr] gap-3">
                <dt className="text-ink2">{f.label}</dt>
                <dd className="min-w-0 break-words">
                  {f.href ? (
                    <Link href={f.href} className="text-primary-d hover:underline">
                      {f.value}
                    </Link>
                  ) : (
                    f.value
                  )}
                </dd>
              </div>
            ))}
          </dl>
          {instruction.length > 0 && (
            <a href="#info" className="mt-4 inline-flex min-h-11 items-center text-sm font-bold text-primary-d underline underline-offset-2 tab:min-h-8">
              {t("readInstruction")}
            </a>
          )}
          <p className="mt-3 flex items-center gap-3 rounded-[14px] bg-neutral px-4 py-3.5 text-[13px] leading-[18px] text-ink2">
            <Icon name="doc" size={18} className="shrink-0" />
            {ins.contraindications.trim() ? t("warnContra") : t("warnConsult")}
          </p>
        </div>
        <div className="min-w-0 tab:col-span-2 desk:col-span-1">
          <ProductBuy p={p} branchesWithStock={data.branches_with_stock} quickOpen={sp.buy === "1"} />
        </div>
      </div>

      <div className="mt-10 tab:mt-12 desk:mt-14">
        <ProductTabs
          description={ins.description.trim()}
          instruction={instruction}
          analogs={data.analogs.length}
          branches={data.branches_with_stock}
          branchesHref={`/mahsulot/${p.id}/filiallar`}
        />
      </div>

      {data.analogs.length > 0 && (
        <Section
          id="analogs-title"
          title={t("analogsTitle")}
          more={p.inn ? { href: `/moddalar/${seg(p.inn)}`, label: tc("all") } : undefined}
          items={data.analogs}
        />
      )}
      {data.also_bought.length > 0 && (
        <Section
          id="also-title"
          title={t("alsoTitle")}
          more={category ? { href: `/katalog/${category.slug}`, label: tc("all") } : undefined}
          items={data.also_bought}
        />
      )}
    </div>
  );
}
