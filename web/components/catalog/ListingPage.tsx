import { getTranslations } from "next-intl/server";
import type { ReactNode } from "react";
import type { BaseQuery, ListGroup, Sort } from "@/lib/catalog";
import { getListing } from "@/lib/catalog-server";
import { PageTop } from "@/components/ui/PageTop";
import { Listing } from "./Listing";

type SP = Record<string, string | string[] | undefined>;

/** Listing sahifasi qobig‘i: non bo‘laklari, sarlavha + mahsulotlar soni, listing. */
export async function ListingPage({
  crumbs,
  title,
  base,
  sp,
  hide,
  chips,
  top,
  keep,
  defaultSort,
}: {
  crumbs: { href?: string; label: string }[];
  title: string;
  base: BaseQuery;
  sp: SP;
  hide?: (ListGroup | "rx")[];
  chips?: { href: string; label: string }[];
  top?: ReactNode;
  keep?: Record<string, string>;
  defaultSort?: Sort;
}) {
  const t = await getTranslations("listing");
  const data = await getListing(base, sp, { defaultSort });
  return (
    <div className="container-dg pb-16">
      <PageTop crumbs={crumbs} title={title} note={data.error ? undefined : t("productsCount", { count: data.total })} />
      <Listing key={JSON.stringify(sp)} data={data} base={base} hide={hide} chips={chips} top={top} keep={keep} />
    </div>
  );
}
