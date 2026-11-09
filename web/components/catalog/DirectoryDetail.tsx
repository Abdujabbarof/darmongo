import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { getTranslations } from "next-intl/server";
import { seg, unseg, type BaseQuery, type ListGroup, type Sort } from "@/lib/catalog";
import { categoriesByName, getCategories, getDirectoryItem, listingRobots } from "@/lib/catalog-server";
import { catName, formatPrice } from "@/lib/format";
import { countryLabel, formLabel, substanceLabel } from "@/lib/labels";
import { alternates } from "@/lib/seo";
import { InfoCard } from "./Directory";
import { ListingPage } from "./ListingPage";

// S07 (brend), S09 (ishlab chiqaruvchi), S12 (modda): GET /{kind}/{name} — ma’lumot kartasi va toifa chiplari,
// mahsulotlar — listing shabloni (`brand=`, `manufacturer=`, `inn=` konteksti bilan).

type Kind = "brands" | "manufacturers" | "substances";
type SP = Record<string, string | string[] | undefined>;

const CONF: Record<Kind, { route: string; base: keyof BaseQuery; hide: (ListGroup | "rx")[]; listKey: "brandsTitle" | "manufacturersTitle" | "substancesTitle"; sort?: Sort }> = {
  brands: { route: "/brendlar", base: "brand", hide: ["brand"], listKey: "brandsTitle" },
  manufacturers: { route: "/ishlab-chiqaruvchilar", base: "manufacturer", hide: ["country"], listKey: "manufacturersTitle" },
  substances: { route: "/moddalar", base: "inn", hide: [], listKey: "substancesTitle", sort: "price_asc" },
};

const display = (kind: Kind, name: string) => (kind === "substances" ? substanceLabel(name) : name);

export async function directoryMetadata(kind: Kind, rawName: string, locale: string, sp: SP): Promise<Metadata> {
  const name = unseg(rawName);
  const item = await getDirectoryItem(kind, name);
  if (!item) return {};
  const t = await getTranslations({ locale, namespace: "directory" });
  const title = display(kind, item.name);
  return {
    title,
    description: t(`${kind}ItemDescription`, { name: title, count: item.products }),
    alternates: alternates(`${CONF[kind].route}/${seg(item.name)}`, locale),
    robots: listingRobots(sp),
  };
}

export async function DirectoryDetailPage({ kind, rawName, locale, sp }: { kind: Kind; rawName: string; locale: string; sp: SP }) {
  const name = unseg(rawName);
  const [item, cats, t, tc] = await Promise.all([getDirectoryItem(kind, name), getCategories(), getTranslations("directory"), getTranslations("common")]);
  if (!item) notFound();
  const c = CONF[kind];
  const title = display(kind, item.name);
  const forms = item.forms.map((f) => formLabel(f, locale).toLocaleLowerCase(locale === "ru" ? "ru" : "uz")).join(", ");
  const price = item.min_price === item.max_price ? formatPrice(item.min_price, locale) : `${formatPrice(item.min_price, locale)} – ${formatPrice(item.max_price, locale)}`;

  const card =
    kind === "substances" ? (
      <InfoCard title={t("substanceCard", { name: title })} text={t("substanceCardText", { count: item.products, forms })} />
    ) : (
      <InfoCard
        icon={kind === "brands" ? "grid" : "globe"}
        title={item.country ? `${title} — ${countryLabel(item.country, locale)}` : title}
        text={t("itemCardText", { count: item.products, forms, price })}
      />
    );

  // Chiplar: modda sahifasida — dori shakllari (filtr), boshqalarida — toifalar.
  const chips =
    kind === "substances"
      ? item.forms.map((f) => ({ href: `${c.route}/${seg(item.name)}?form=${encodeURIComponent(f)}`, label: formLabel(f, locale) }))
      : categoriesByName(cats, item.categories).map((cat) => ({
          href: kind === "brands" ? `/katalog/${cat.slug}?brand=${encodeURIComponent(item.name)}` : `/katalog/${cat.slug}`,
          label: catName(cat, locale),
        }));

  return (
    <ListingPage
      crumbs={[{ href: "/", label: tc("home") }, { href: c.route, label: t(c.listKey) }, { label: title }]}
      title={title}
      base={{ [c.base]: item.name }}
      sp={sp}
      hide={c.hide}
      chips={chips}
      top={card}
      defaultSort={c.sort}
    />
  );
}
