import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { accountApi, requireMe } from "@/lib/account-server";
import type { OrderGroup, OrderList } from "@/lib/api/types";
import { cn } from "@/lib/cn";
import { previewImages } from "@/lib/order-names";
import { AccountFrame } from "@/components/account/AccountFrame";
import { OrderCard } from "@/components/account/OrderCard";
import { EmptyState } from "@/components/catalog/States";
import { buttonClass } from "@/components/ui/Button";

// S23 — Buyurtmalarim: tablar (faol / yakunlangan / bekor qilingan) va sonlar — GET /orders?group= `counts`.
type P = { params: Promise<{ locale: string }>; searchParams: Promise<{ tab?: string; page?: string }> };

const GROUPS: OrderGroup[] = ["active", "completed", "cancelled"];
const LIMIT = 20;

export async function generateMetadata({ params }: P): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "account" });
  return { title: t("orders"), robots: { index: false, follow: false } };
}

export default async function OrdersPage({ params, searchParams }: P) {
  const { locale } = await params;
  const sp = await searchParams;
  setRequestLocale(locale);
  const group: OrderGroup = GROUPS.includes(sp.tab as OrderGroup) ? (sp.tab as OrderGroup) : "active";
  const page = Math.max(1, Number.parseInt(sp.page ?? "1", 10) || 1);
  const here = `/profil/buyurtmalar${group === "active" ? "" : `?tab=${group}`}`;
  const me = await requireMe(locale, here);
  const [t, list] = await Promise.all([
    getTranslations("account"),
    accountApi<OrderList>(`/orders?group=${group}&limit=${LIMIT}&offset=${(page - 1) * LIMIT}`, locale, here),
  ]);
  const counts = list?.counts ?? { active: 0, completed: 0, cancelled: 0 };
  const items = list?.items ?? [];
  const images = await previewImages(items);
  const more = counts[group] > page * LIMIT;
  const href = (g: OrderGroup, p = 1) => {
    const q = new URLSearchParams();
    if (g !== "active") q.set("tab", g);
    if (p > 1) q.set("page", String(p));
    const s = q.toString();
    return `/profil/buyurtmalar${s ? `?${s}` : ""}`;
  };

  return (
    <AccountFrame me={me} active="orders" title={t("orders")} testId="s23">
      <nav aria-label={t("orderTabs")} className="no-scrollbar -mx-[var(--pad)] overflow-x-auto px-[var(--pad)] tab:mx-0 tab:px-0">
        <ul className="flex min-w-max gap-[18px] border-b border-line tab:gap-7">
          {GROUPS.map((g) => (
            <li key={g}>
              <Link
                href={href(g)}
                aria-current={g === group ? "page" : undefined}
                className={cn(
                  "-mb-px flex min-h-11 items-center gap-1.5 border-b-2 text-sm tab:text-[15px]",
                  g === group ? "border-primary font-bold" : "border-transparent text-ink2 hover:text-ink",
                )}
                data-testid={`tab-${g}`}
              >
                {t(`tab_${g}`)} <span className={g === group ? "" : "text-ink3"}>{counts[g]}</span>
              </Link>
            </li>
          ))}
        </ul>
      </nav>

      {items.length > 0 ? (
        <div className="mt-6 flex flex-col gap-4">
          {items.map((o) => (
            <OrderCard key={o.id} o={o} images={images} />
          ))}
        </div>
      ) : (
        <div className="mt-6">
          <EmptyState
            kind="box"
            title={t(`empty_${group}`)}
            text={group === "active" ? t("emptyActiveText") : undefined}
            action={
              group === "active" ? (
                <Link href="/katalog" className={buttonClass("primary")}>
                  {t("toCatalog")}
                </Link>
              ) : undefined
            }
          />
        </div>
      )}

      {(more || page > 1) && (
        <div className="mt-6 flex justify-center gap-3">
          {page > 1 && (
            <Link href={href(group, page - 1)} className={buttonClass("outline", "md", "w-40")}>
              {t("prev")}
            </Link>
          )}
          {more && (
            <Link href={href(group, page + 1)} className={buttonClass("outline", "md", "w-40")}>
              {t("next")}
            </Link>
          )}
        </div>
      )}
    </AccountFrame>
  );
}
