import type { MetadataRoute } from "next";
import { apiOr } from "@/lib/api/server";
import type { Category, DirectoryList, PagesList, ProductList } from "@/lib/api/types";
import { seg } from "@/lib/catalog";
import { SITE_URL } from "@/lib/seo";

// sitemap.xml (uz + ru): bosh sahifa, katalog, toifalar, ma’lumotnomalar (brend, ishlab chiqaruvchi, shakl, modda), ma’lumot sahifalari.
// Mahsulot sahifalari (S13) — GET /products sahifalab (200 tadan).
export const dynamic = "force-dynamic";

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  const empty: DirectoryList = { items: [], count: 0 };
  const [cats, pages, brands, makers, forms, inns] = await Promise.all([
    apiOr<{ items: Category[] }>("/categories", { items: [] }, { revalidate: 3600 }),
    apiOr<PagesList>("/pages", { groups: {} }, { revalidate: 3600 }),
    apiOr<DirectoryList>("/brands", empty, { revalidate: 3600 }),
    apiOr<DirectoryList>("/manufacturers", empty, { revalidate: 3600 }),
    apiOr<DirectoryList>("/forms", empty, { revalidate: 3600 }),
    apiOr<DirectoryList>("/substances", empty, { revalidate: 3600 }),
  ]);
  const productIds: number[] = [];
  for (let offset = 0; offset < 10_000; offset += 200) {
    const r = await apiOr<ProductList | null>(`/products?limit=200&offset=${offset}&sort=name`, null, { revalidate: 3600 });
    if (!r) break;
    productIds.push(...r.items.map((p) => p.id));
    if (r.items.length < 200 || productIds.length >= r.total) break;
  }
  const branches = await apiOr<{ items: { id: number; status: string }[] }>("/branches", { items: [] }, { revalidate: 3600 });
  const flat = (c: Category[]): Category[] => c.flatMap((x) => [x, ...flat(x.children)]);
  const paths = [
    "/",
    "/katalog",
    "/kontaktlar",
    "/dorixonalar",
    "/chegirmalar",
    "/brendlar",
    "/ishlab-chiqaruvchilar",
    "/dori-shakllari",
    "/moddalar",
    ...flat(cats.items).map((c) => `/katalog/${c.slug}`),
    ...brands.items.map((x) => `/brendlar/${seg(x.name)}`),
    ...makers.items.map((x) => `/ishlab-chiqaruvchilar/${seg(x.name)}`),
    ...forms.items.filter((x) => x.products > 0).map((x) => `/dori-shakllari/${seg(x.name)}`),
    ...inns.items.map((x) => `/moddalar/${seg(x.name)}`),
    ...productIds.map((id) => `/mahsulot/${id}`),
    ...branches.items.filter((b) => b.status === "active").map((b) => `/dorixonalar/${b.id}`),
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
