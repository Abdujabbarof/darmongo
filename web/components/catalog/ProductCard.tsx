"use client";

import { useLocale, useTranslations } from "next-intl";
import { useState } from "react";
import { Link, usePathname, useRouter } from "@/i18n/navigation";
import { apiFetch, ClientApiError } from "@/lib/api/client";
import type { Product } from "@/lib/api/types";
import { cart } from "@/lib/cart";
import { branchDistrict, seg } from "@/lib/catalog";
import { cn } from "@/lib/cn";
import { formatPrice, productName } from "@/lib/format";
import { buttonClass } from "@/components/ui/Button";
import { Icon } from "@/components/ui/Icon";
import { useSite } from "@/components/site/SiteProvider";

// Mahsulot kartasi — core.py `pcard()`. O‘lcham ustun kengligidan (container query):
// < 180 px — s (rasm 140), 180–214 — m (164), ≥ 215 — l (196, «1 bosishda sotib olish» havolasi bilan).

function Badge({ p }: { p: Product }) {
  const t = useTranslations("product");
  const base = "absolute left-2 top-2 z-[1] flex h-5 items-center rounded-md px-1.5 text-[10px] font-bold leading-none";
  if (p.discount_percent > 0) return <span className={cn(base, "bg-ink text-white")}>−{p.discount_percent}%</span>;
  if (p.is_rx) return <span className={cn(base, "border border-danger bg-white text-danger")}>Rx</span>;
  if (p.is_new) return <span className={cn(base, "bg-white text-ink")}>{t("badgeNew")}</span>;
  if (p.is_hit) return <span className={cn(base, "bg-white text-ink")}>{t("badgeHit")}</span>;
  return null;
}

/** Sevimlilar: mehmon → /kirish?next=, kirgan mijoz → PUT/DELETE /me/favorites/{id} (optimistik). */
export function useFavorite(productId: number, initial: boolean) {
  const { loggedIn } = useSite();
  const router = useRouter();
  const pathname = usePathname();
  const [fav, setFav] = useState(initial);
  const [busy, setBusy] = useState(false);

  async function toggle() {
    if (!loggedIn) {
      router.push(`/kirish?next=${encodeURIComponent(pathname)}`);
      return;
    }
    const next = !fav;
    setFav(next);
    setBusy(true);
    try {
      await apiFetch(`/me/favorites/${productId}`, { method: next ? "PUT" : "DELETE" });
      // Kabinetdagi «Sevimlilar» (S25) ro‘yxati va menyu soni yangilansin
      if (pathname.startsWith("/profil")) router.refresh();
    } catch (e) {
      setFav(!next);
      if (e instanceof ClientApiError && e.status === 401) router.push(`/kirish?next=${encodeURIComponent(pathname)}`);
    } finally {
      setBusy(false);
    }
  }
  return { fav, busy, toggle };
}

export function FavoriteButton({ p, className }: { p: Product; className?: string }) {
  const t = useTranslations("product");
  const { fav, busy, toggle } = useFavorite(p.id, !!p.is_favorite);

  return (
    <button
      type="button"
      onClick={toggle}
      disabled={busy}
      aria-pressed={fav}
      aria-label={fav ? t("unfavorite") : t("favorite")}
      className={cn("group/fav flex size-11 items-center justify-center", className)}
    >
      <span className="flex size-[30px] items-center justify-center rounded-full bg-white text-ink2 shadow-[0_1px_2px_rgba(15,42,51,0.06)] group-hover/fav:text-danger">
        <Icon name="heart" size={16} className={fav ? "fill-danger text-danger" : undefined} />
      </span>
    </button>
  );
}

function Availability({ p }: { p: Product }) {
  const t = useTranslations("product");
  const { branch } = useSite();
  if (p.is_rx) {
    return (
      <span className="flex items-center gap-1 text-xs text-danger">
        <Icon name="doc" size={13} strokeWidth={1.4} className="shrink-0" />
        <span className="truncate">{t("rxInBranch")}</span>
      </span>
    );
  }
  let text: string;
  let tone: "ok" | "other" | "none";
  if (!p.in_stock) {
    text = t("outOfStock");
    tone = "none";
  } else if (p.available_in_branch === undefined || !branch) {
    text = t("inStock");
    tone = "ok";
  } else if (p.available_in_branch > 0) {
    text = t("inBranch", { place: branchDistrict(branch.name) });
    tone = "ok";
  } else {
    text = t("otherBranches");
    tone = "other";
  }
  return (
    <span className={cn("flex items-center gap-1.5 text-xs", tone === "ok" ? "text-primary-d" : "text-ink3")}>
      <span className={cn("size-2 shrink-0 rounded-full", tone === "ok" ? "bg-primary" : tone === "other" ? "bg-ink3" : "bg-line2")} />
      <span className="truncate">{text}</span>
    </span>
  );
}

function ProductImage({ p, className }: { p: Product; className?: string }) {
  return p.image_url ? (
    // Haqiqiy foto (odatda oq fonda) — oq fonda; kartaning chegarasini ramka beradi
    // eslint-disable-next-line @next/next/no-img-element
    <img src={p.image_url} alt="" loading="lazy" className={cn("w-full bg-white object-contain", className ?? "rounded-[18px]")} />
  ) : (
    <div className={cn("img-placeholder w-full", className ?? "rounded-[18px]")} aria-hidden />
  );
}

export function useAddToCart(p: Product) {
  return () =>
    cart.add(
      { product_id: p.id, mode: "pack", qty: 1 },
      { product_id: p.id, name: p.name, name_ru: p.name_ru, mode: "pack", qty: 1, image_url: p.image_url || undefined },
    );
}

export function ProductCard({ p, view = "grid", className }: { p: Product; view?: "grid" | "list"; className?: string }) {
  const t = useTranslations("product");
  const locale = useLocale();
  const add = useAddToCart(p);
  const name = productName(p, locale);
  const href = `/mahsulot/${p.id}`;
  const unitName = locale === "ru" ? p.unit_name_ru : p.unit_name_uz;
  const sub =
    p.partial_sale_allowed && p.units_per_pack > 1 && unitName
      ? t("perUnit", { unit: unitName.charAt(0).toLocaleUpperCase() + unitName.slice(1), price: formatPrice(p.unit_price, locale) })
      : null;
  const oldPrice = p.old_price && p.old_price > p.pack_price ? formatPrice(p.old_price, locale) : null;

  // Ishlab chiqaruvchi bo‘lmasa — bo‘sh joy qoldirilmaydi (matnlar zich; narx va tugma baribir kartaning pastida)
  const maker = p.manufacturer ? (
    <Link href={`/ishlab-chiqaruvchilar/${seg(p.manufacturer)}`} className="block truncate text-xs text-ink2 underline underline-offset-2 hover:text-ink">
      {p.manufacturer}
    </Link>
  ) : null;

  const cartBtn = (
    <button
      type="button"
      onClick={add}
      disabled={!p.in_stock}
      // Mobil — ixcham 38 px (bosish maydoni 44); planshet va desktop — 47 px (foydalanuvchi qarori, jurnal W-51)
      className={buttonClass("primary", "sm", "w-full @min-[180px]:text-sm tab:min-h-[47px]")}
      aria-label={t("addAria", { name })}
    >
      {p.in_stock ? t("toCart") : t("outOfStock")}
    </button>
  );

  if (view === "list") {
    return (
      <article className={cn("relative flex gap-4 rounded-2xl border border-line bg-white p-3 tab:gap-5 tab:p-4", className)} data-testid="product-card">
        <Link href={href} tabIndex={-1} aria-hidden className="relative block w-[96px] shrink-0 tab:w-[140px]">
          <ProductImage p={p} className="h-[96px] rounded-[14px] tab:h-[120px]" />
          <Badge p={p} />
        </Link>
        <div className="flex min-w-0 flex-1 flex-col gap-1.5 tab:flex-row tab:gap-5">
          <div className="min-w-0 flex-1">
            <h3 className="line-clamp-2 text-sm leading-[19px]">
              <Link href={href} className="hover:text-primary-d">
                {name}
              </Link>
            </h3>
            <div className="mt-1.5 flex flex-col gap-1.5">
              {maker}
              <Availability p={p} />
            </div>
          </div>
          <div className="flex shrink-0 flex-col gap-1 tab:w-[180px] tab:items-end tab:text-right">
            <p className="flex flex-wrap items-baseline gap-x-2.5">
              <span className="text-base font-bold tab:text-lg">{formatPrice(p.pack_price, locale)}</span>
              {oldPrice && <s className="text-xs text-ink3">{oldPrice}</s>}
            </p>
            {sub && <p className="text-xs text-ink2">{sub}</p>}
            <div className="mt-1.5 w-full max-w-[200px]">{cartBtn}</div>
          </div>
        </div>
        <FavoriteButton p={p} className="absolute right-1 top-1 tab:static tab:-mr-2 tab:-mt-2 tab:self-start" />
      </article>
    );
  }

  // Karta: ingichka ramka (sotib olish blokidagidek) — kartalar bir-biridan ajralib turadi; ustiga kelganda yengil soya.
  // O‘lcham (s/m/l) tashqi `article` kengligidan olinadi — ramka va ichki joy chegaralarni o‘zgartirmaydi.
  // Ichki joy hamma tomonda bir xil (8 / 10 px): rasm, matn, tugma va «1 bosishda sotib olish» bir chiziqda.
  // Matnlar tepadan zich (nomga 2 qator oldindan band qilinmaydi); narx va tugma kartaning pastida — qatordagi kartalarda
  // bir chiziqda turadi (jurnal W-54).
  // Rasm: kichik kartada 140 px; ≥ 180 px kartada 5:4 — fotolar kvadrat (quti markazda, tepa-pastda oq joy),
  // kvadrat maydon kartani juda cho‘zib yuborardi (jurnal W-50).
  return (
    <article className={cn("@container relative flex min-w-0 flex-col", className)} data-testid="product-card">
      <div className="flex flex-1 flex-col rounded-[18px] border border-line bg-white p-2 transition-[border-color,box-shadow] duration-150 hover:border-line2 hover:shadow-[0_6px_18px_rgba(15,42,51,0.08)] @min-[180px]:p-2.5">
        <div className="relative">
          <Link href={href} tabIndex={-1} aria-hidden className="block">
            <ProductImage p={p} className="h-[140px] rounded-[12px] @min-[180px]:aspect-[5/4] @min-[180px]:h-auto" />
          </Link>
          <Badge p={p} />
          <FavoriteButton p={p} className="absolute right-[-2px] top-[-2px]" />
        </div>
        <div className="flex flex-1 flex-col">
          <h3 className="mt-2 line-clamp-2 text-[13px] leading-[18px] @min-[180px]:mt-2.5 @min-[180px]:text-sm @min-[180px]:leading-[19px]">
            <Link href={href} className="hover:text-primary-d">
              {name}
            </Link>
          </h3>
          <div className="mt-1.5 flex flex-col gap-1">
            {maker}
            <Availability p={p} />
          </div>
          <div className="mt-auto pt-2.5">
            <p className="flex flex-wrap items-baseline gap-x-3">
              <span className="text-base font-bold @min-[180px]:text-lg">{formatPrice(p.pack_price, locale)}</span>
              {oldPrice && <s className="hidden text-xs text-ink3 @min-[180px]:inline">{oldPrice}</s>}
            </p>
            {oldPrice && <s className="block text-[11px] text-ink3 @min-[180px]:hidden">{oldPrice}</s>}
            {sub && (
              <p className="mt-0.5 flex items-center gap-1.5 text-xs text-ink2">
                <Icon name="blister" size={14} strokeWidth={1.2} className="shrink-0" />
                <span className="truncate">{sub}</span>
              </p>
            )}
            <div className="mt-2.5">
              {cartBtn}
              {p.in_stock && (
                <Link
                  href={`${href}?buy=1`}
                  className="mt-1 hidden min-h-6 items-end justify-center text-xs leading-4 text-ink2 underline underline-offset-2 hover:text-ink @min-[215px]:flex"
                >
                  {t("quickBuy")}
                </Link>
              )}
            </div>
          </div>
        </div>
      </div>
    </article>
  );
}

/** Mahsulotlar to‘ri — minimal karta kengligi bilan (mobil 160, desktop 210; WEB_TZ §5). */
export function ProductGrid({ items, view = "grid", className }: { items: Product[]; view?: "grid" | "list"; className?: string }) {
  if (view === "list") {
    return (
      <ul className={cn("flex flex-col gap-3", className)}>
        {items.map((p) => (
          <li key={p.id}>
            <ProductCard p={p} view="list" />
          </li>
        ))}
      </ul>
    );
  }
  return (
    <ul
      className={cn(
        "grid grid-cols-[repeat(auto-fill,minmax(min(160px,calc(50%-6px)),1fr))] gap-x-3 gap-y-6 tab:gap-x-3.5 desk:grid-cols-[repeat(auto-fill,minmax(210px,1fr))] desk:gap-x-5 desk:gap-y-8",
        className,
      )}
    >
      {items.map((p) => (
        <li key={p.id} className="flex">
          <ProductCard p={p} className="w-full" />
        </li>
      ))}
    </ul>
  );
}

export function ProductGridSkeleton({ count = 8 }: { count?: number }) {
  return (
    <ul
      aria-hidden
      className="grid grid-cols-[repeat(auto-fill,minmax(min(160px,calc(50%-6px)),1fr))] gap-x-3 gap-y-6 tab:gap-x-3.5 desk:grid-cols-[repeat(auto-fill,minmax(210px,1fr))] desk:gap-x-5 desk:gap-y-8"
    >
      {Array.from({ length: count }, (_, i) => (
        <li key={i} className="@container">
          <div className="flex flex-col gap-2.5 rounded-[18px] border border-line p-2 @min-[180px]:p-2.5">
            <div className="skeleton h-[140px] rounded-[12px] @min-[180px]:aspect-[5/4] @min-[180px]:h-auto" />
            <div className="skeleton h-3.5 w-[90%] rounded" />
            <div className="skeleton h-3.5 w-[60%] rounded" />
            <div className="skeleton mt-1 h-3 w-[45%] rounded" />
            <div className="skeleton mt-1.5 h-5 w-[50%] rounded" />
            <div className="skeleton mt-2 h-[38px] rounded-full tab:h-[47px]" />
          </div>
        </li>
      ))}
    </ul>
  );
}
