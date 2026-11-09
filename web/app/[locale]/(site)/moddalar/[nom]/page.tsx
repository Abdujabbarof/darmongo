import type { Metadata } from "next";
import { setRequestLocale } from "next-intl/server";
import { DirectoryDetailPage, directoryMetadata } from "@/components/catalog/DirectoryDetail";

type P = { params: Promise<{ locale: string; nom: string }>; searchParams: Promise<Record<string, string | string[] | undefined>> };

export async function generateMetadata({ params, searchParams }: P): Promise<Metadata> {
  const { locale, nom } = await params;
  return directoryMetadata("substances", nom, locale, await searchParams);
}

export default async function SubstancePage({ params, searchParams }: P) {
  const { locale, nom } = await params;
  setRequestLocale(locale);
  return <DirectoryDetailPage kind="substances" rawName={nom} locale={locale} sp={await searchParams} />;
}
