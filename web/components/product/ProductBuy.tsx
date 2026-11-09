"use client";

import { useLocale, useTranslations } from "next-intl";
import { useState } from "react";
import { Link, usePathname, useRouter } from "@/i18n/navigation";
import type { Product } from "@/lib/api/types";
import { cart } from "@/lib/cart";
import { branchDistrict } from "@/lib/catalog";
import { cn } from "@/lib/cn";
import { formatPrice, productName } from "@/lib/format";
import { canSplit, capital, modePrice, unitName, type Mode } from "@/lib/product";
import { useFavorite } from "@/components/catalog/ProductCard";
import { useSite } from "@/components/site/SiteProvider";
import { Button } from "@/components/ui/Button";
import { QtyStepper, Segment } from "@/components/ui/Controls";
import { Icon } from "@/components/ui/Icon";
import { QuickBuy } from "./QuickBuy";

export type { Mode };

/** «Qadoq» / «Blister — 1/2 qadoq» kabi rejim nomi. */
export function useModeLabel() {
  const t = useTranslations("pdp");
  const locale = useLocale();
  return (p: Product, mode: Mode) => (mode === "unit" ? capital(unitName(p, locale)) : t("pack"));
}


/**
 * S13 xarid bloki + mobil qotirilgan panel + M4.
 * Narx — katalog narxi (ma’lumot uchun); savat va buyurtmada yakuniy narx POST /checkout/quote dan.
 */
export function ProductBuy({ p, branchesWithStock, quickOpen }: { p: Product; branchesWithStock: number; quickOpen: boolean }) {
  const t = useTranslations("pdp");
  const locale = useLocale();
  const { branch, settings, loggedIn } = useSite();
  const router = useRouter();
  const pathname = usePathname();
  const modeLabel = useModeLabel();
  const split = canSplit(p);
  const [mode, setMode] = useState<Mode>("pack");
  const [qty, setQty] = useState(1);
  const [quick, setQuick] = useState(quickOpen && p.in_stock && loggedIn);
  // M4 faqat kirgan mijozga; mehmon — S21 ga, kirgandan keyin shu oyna ochiladi (?buy=1).
  const openQuick = () => (loggedIn ? setQuick(true) : router.push(`/kirish?next=${encodeURIComponent(`${pathname}?buy=1`)}`));
  const fav = useFavorite(p.id, !!p.is_favorite);
  const unit = unitName(p, locale);
  const price = modePrice(p, mode);
  const name = productName(p, locale);

  const add = () =>
    cart.add({ product_id: p.id, mode, qty }, { product_id: p.id, name: p.name, name_ru: p.name_ru, mode, qty, image_url: p.image_url || undefined });

  const inBranch = p.available_in_branch ?? 0;
  const district = branch ? branchDistrict(branch.name) : "";
  const packsInBranch = Math.floor(inBranch / Math.max(1, p.units_per_pack));
  const fee = settings?.delivery_fee ?? 0;
  const threshold = settings?.free_delivery_threshold ?? 0;
  const prep = settings?.prep_minutes ?? 10;

  const sub =
    mode === "unit"
      ? t("wholePack", { price: formatPrice(p.pack_price, locale) })
      : split
        ? t("packHas", { n: p.units_per_pack, unit, price: formatPrice(p.unit_price, locale) })
        : null;

  return (
    <>
      <section aria-label={t("buyAria")} className="rounded-[22px] border border-line bg-white p-4 tab:p-[22px]" data-testid="buy-box">
        {split && (
          <Segment<Mode>
            value={mode}
            onChange={setMode}
            label={t("modeAria")}
            className="mb-6"
            testId="mode-segment"
            items={[
              { value: "pack", label: t("pack") },
              { value: "unit", label: capital(unit) },
            ]}
          />
        )}
        <p className="flex flex-wrap items-baseline gap-x-3">
          <span className="text-[28px] font-bold leading-tight tab:text-[30px]" data-testid="pdp-price">
            {formatPrice(price, locale)}
          </span>
          <span className="text-sm text-ink2">{mode === "unit" ? t("one", { unit }) : t("onePack")}</span>
          {mode === "pack" && p.old_price && p.old_price > p.pack_price && (
            <s className="text-sm text-ink3">{formatPrice(p.old_price, locale)}</s>
          )}
        </p>
        {sub && <p className="mt-1 text-[13px] text-ink2">{sub}</p>}

        <div className="mt-5 flex gap-3">
          <QtyStepper value={qty} onChange={setQty} label={t("qtyAria")} size="lg" className="w-[124px]" />
          <Button size="lg" className="flex-1" onClick={add} disabled={!p.in_stock} data-testid="pdp-add">
            <Icon name="cart" size={18} />
            {p.in_stock ? t("toCart") : t("outOfStock")}
          </Button>
        </div>
        <Button kind="outline" size="lg" className="mt-3 w-full" onClick={openQuick} disabled={!p.in_stock} data-testid="quick-buy-open">
          {t("quickBuy")}
        </Button>

        <div className="mt-5 rounded-2xl bg-soft p-4">
          <div className="flex gap-2.5">
            <Icon name="pin" size={18} className="mt-0.5 shrink-0 text-primary-d" />
            <div className="min-w-0">
              <p className="text-sm font-bold" data-testid="pdp-branch-stock">
                {inBranch > 0 ? t("inBranch", { place: district }) : t("notInBranch", { place: district })}
              </p>
              <p className="mt-0.5 text-xs text-ink2">
                {inBranch > 0
                  ? split
                    ? t("stockSplit", { packs: packsInBranch, units: inBranch, unit })
                    : t("stockPacks", { packs: packsInBranch })
                  : p.in_stock
                    ? t("otherBranches")
                    : t("nowhere")}
              </p>
            </div>
          </div>
          <div className="mt-4 flex gap-2.5">
            <Icon name="box" size={18} className="mt-0.5 shrink-0" />
            <div className="min-w-0">
              <p className="text-[13px] font-bold">{t("pickupFree")}</p>
              <p className="mt-0.5 text-xs text-ink2">{inBranch > 0 ? t("pickupReady", { minutes: prep }) : t("pickupOther")}</p>
            </div>
          </div>
          <div className="mt-4 flex gap-2.5">
            <Icon name="scooter" size={18} className="mt-0.5 shrink-0" />
            <div className="min-w-0">
              {p.delivery_allowed ? (
                <>
                  <p className="text-[13px] font-bold">{t("deliveryFee", { fee: formatPrice(fee, locale) })}</p>
                  <p className="mt-0.5 text-xs text-ink2">{t("deliveryFree", { threshold: formatPrice(threshold, locale) })}</p>
                </>
              ) : (
                <>
                  <p className="text-[13px] font-bold">{t("noDelivery")}</p>
                  <p className="mt-0.5 text-xs text-ink2">{p.is_rx ? t("noDeliveryRx") : t("noDeliveryCold")}</p>
                </>
              )}
            </div>
          </div>
          {branchesWithStock > 0 && (
            <Link
              href={`/mahsulot/${p.id}/filiallar`}
              className="mt-3 flex min-h-11 items-center text-[13px] font-bold text-primary-d underline underline-offset-2 tab:min-h-8"
            >
              {t("branchesMap", { count: branchesWithStock })}
            </Link>
          )}
        </div>

        <button
          type="button"
          onClick={fav.toggle}
          disabled={fav.busy}
          aria-pressed={fav.fav}
          className="mt-3 flex min-h-11 items-center gap-2.5 text-sm hover:text-primary-d"
        >
          <Icon name="heart" size={18} className={cn(fav.fav && "fill-danger text-danger")} />
          {fav.fav ? t("unfavorite") : t("favorite")}
        </button>
      </section>

      {/* Mobil: pastda qotib turadigan panel (dizayn `sticky_bar`) */}
      <div
        data-sticky-bar
        className="fixed inset-x-0 bottom-0 z-30 border-t border-line bg-white pb-[env(safe-area-inset-bottom)] tab:hidden"
      >
        <div className="container-dg flex h-20 items-center gap-3">
          <div className="min-w-0 flex-1">
            <p className="truncate text-lg font-bold leading-tight">{formatPrice(price * qty, locale)}</p>
            <p className="truncate text-xs text-ink2">{t("stickySub", { mode: modeLabel(p, mode).toLocaleLowerCase(), qty })}</p>
          </div>
          <Button size="lg" className="w-[min(220px,52%)]" onClick={add} disabled={!p.in_stock}>
            {p.in_stock ? t("toCart") : t("outOfStock")}
          </Button>
        </div>
      </div>

      {quick && <QuickBuy p={p} name={name} mode={mode} qty={qty} onClose={() => setQuick(false)} />}
    </>
  );
}
