import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { seg, unseg } from "@/lib/catalog";
import { getDirectory, listingRobots } from "@/lib/catalog-server";
import { formLabel } from "@/lib/labels";
import { alternates } from "@/lib/seo";
import { ListingPage } from "@/components/catalog/ListingPage";

// Dori shakli sahifasi — S03 shablonida, GET /products?form={shakl}.
type P = { params: Promise<{ locale: string; shakl: string }>; searchParams: Promise<Record<string, string | string[] | undefined>> };

async function findForm(raw: string) {
  const name = unseg(raw);
  const forms = await getDirectory("forms");
  return forms?.items.find((f) => f.name === name) ?? null;
}

export async function generateMetadata({ params, searchParams }: P): Promise<Metadata> {
  const { locale, shakl } = await params;
  const form = await findForm(shakl);
  if (!form) return {};
  const t = await getTranslations({ locale, namespace: "directory" });
  const name = formLabel(form.name, locale);
  return {
    title: name,
    description: t("formItemDescription", { name, count: form.products }),
    alternates: alternates(`/dori-shakllari/${seg(form.name)}`, locale),
    robots: listingRobots(await searchParams),
  };
}

export default async function FormPage({ params, searchParams }: P) {
  const { locale, shakl } = await params;
  setRequestLocale(locale);
  const [form, sp, t, tc] = await Promise.all([findForm(shakl), searchParams, getTranslations("directory"), getTranslations("common")]);
  if (!form) notFound();
  const name = formLabel(form.name, locale);
  return (
    <ListingPage
      crumbs={[{ href: "/", label: tc("home") }, { href: "/dori-shakllari", label: t("formsTitle") }, { label: name }]}
      title={name}
      base={{ form: form.name }}
      sp={sp}
      hide={["form"]}
    />
  );
}
