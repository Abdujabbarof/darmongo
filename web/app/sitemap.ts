import type { MetadataRoute } from "next";
import { apiOr } from "@/lib/api/server";
import type { Category, PagesList } from "@/lib/api/types";
import { SITE_URL } from "@/lib/seo";

// sitemap.xml: bosh sahifa, katalog, toifalar, ma’lumot sahifalari (uz + ru). Mahsulot, brend, moddalar — 2-bosqichda qo‘shiladi.
export const dynamic = "force-dynamic";

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  const [cats, pages] = await Promise.all([
    apiOr<{ items: Category[] }>("/categories", { items: [] }, { revalidate: 3600 }),
    apiOr<PagesList>("/pages", { groups: {} }, { revalidate: 3600 }),
  ]);
  const flat = (c: Category[]): Category[] => c.flatMap((x) => [x, ...flat(x.children)]);
  const paths = [
    "/",
    "/katalog",
    "/kontaktlar",
    "/dorixonalar",
    ...flat(cats.items).map((c) => `/katalog/${c.slug}`),
    ...Object.values(pages.groups)
      .flat()
      .map((p) => `/sahifa/${p!.slug}`),
  ];
  return paths.map((p) => {
    const uz = `${SITE_URL}${p === "/" ? "" : p}` || SITE_URL;
    const ru = `${SITE_URL}/ru${p === "/" ? "" : p}`;
    return { url: uz, alternates: { languages: { uz, ru } } };
  });
}
