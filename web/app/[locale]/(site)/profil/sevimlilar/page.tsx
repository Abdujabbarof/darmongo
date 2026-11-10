import type { Metadata } from "next";
import { cookies } from "next/headers";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { accountApi, requireMe } from "@/lib/account-server";
import type { Product } from "@/lib/api/types";
import { decodeBranchCookie } from "@/lib/branch";
import { COOKIE_BRANCH } from "@/lib/constants";
import { AccountFrame } from "@/components/account/AccountFrame";
import { AddAllFavorites } from "@/components/account/CabinetActions";
import { ProductCard } from "@/components/catalog/ProductCard";
import { EmptyState } from "@/components/catalog/States";
import { buttonClass } from "@/components/ui/Button";

// S25 — Sevimlilar: GET /me/favorites?branch_id (mavjudlik tanlangan filial bo‘yicha).
type P = { params: Promise<{ locale: string }> };

export async function generateMetadata({ params }: P): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "account" });
  return { title: t("favorites"), robots: { index: false, follow: false } };
}

export default async function FavoritesPage({ params }: P) {
  const { locale } = await params;
  setRequestLocale(locale);
  const here = "/profil/sevimlilar";
  const me = await requireMe(locale, here);
  const branch = decodeBranchCookie((await cookies()).get(COOKIE_BRANCH)?.value);
  const [t, data] = await Promise.all([
    getTranslations("account"),
    accountApi<{ count: number; items: Product[] }>(`/me/favorites${branch ? `?branch_id=${branch.id}` : ""}`, locale, here),
  ]);
  const items = data?.items ?? [];
  return (
    <AccountFrame me={me} active="favorites" title={t("favorites")} note={items.length ? t("productCount", { count: items.length }) : undefined} testId="s25">
      {items.length ? (
        <>
          <AddAllFavorites items={items} />
          <ul className="mt-6 grid grid-cols-2 gap-x-3 gap-y-6 tab:grid-cols-3 tab:gap-x-3.5 desk:gap-x-5 desk:gap-y-8" data-testid="fav-grid">
            {items.map((p) => (
              <li key={p.id} className="flex min-w-0">
                <ProductCard p={{ ...p, is_favorite: true }} className="w-full" />
              </li>
            ))}
          </ul>
        </>
      ) : (
        <EmptyState
          kind="heart"
          title={t("noFavorites")}
          text={t("noFavoritesText")}
          action={
            <Link href="/katalog" className={buttonClass("primary")}>
              {t("toCatalog")}
            </Link>
          }
        />
      )}
    </AccountFrame>
  );
}
