"use client";

import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { useLocale, useTranslations } from "next-intl";
import { Link, useRouter } from "@/i18n/navigation";
import { apiFetch, ClientApiError } from "@/lib/api/client";
import type { Product, ProductList, QuoteLine, Shortage } from "@/lib/api/types";
import { cart, selectedItems, useCart, type CartItem } from "@/lib/cart";
import { branchDistrict } from "@/lib/catalog";
import { hasDraft, useDraft, useHydrated, writeDraft } from "@/lib/checkout";
import { cn } from "@/lib/cn";
import { formatPrice, productName } from "@/lib/format";
import { capital, modePrice, unitName } from "@/lib/product";
import { cartQuote } from "@/lib/quote";
import { useFavorite } from "@/components/catalog/ProductCard";
import { EmptyState } from "@/components/catalog/States";
import { useSite } from "@/components/site/SiteProvider";
import { Button, buttonClass } from "@/components/ui/Button";
import { Checkbox, QtyStepper, Segment } from "@/components/ui/Controls";
import { Icon } from "@/components/ui/Icon";
import { errorText } from "./errors";
import { ProblemCard, SummaryBox } from "./Parts";

type F = "pickup" | "delivery";

/** Savatdagi mahsulotlar ma’lumoti: GET /products?ids=…&branch_id (BE-32). */
export function useCartProducts(items: CartItem[], branchId?: number) {
  const ids = [...new Set(items.map((x) => x.product_id))].sort((a, b) => a - b);
  return useQuery({
    queryKey: ["cart-products", ids.join(","), branchId],
    queryFn: () => apiFetch<ProductList>(`/products?ids=${ids.join(",")}&limit=200${branchId ? `&branch_id=${branchId}` : ""}`),
    enabled: ids.length > 0,
    placeholderData: keepPreviousData,
    select: (d) => new Map<number, Product>(d.items.map((p) => [p.id, p])),
  });
}

function FavIcon({ p }: { p: Product }) {
  const t = useTranslations("product");
  const { fav, busy, toggle } = useFavorite(p.id, !!p.is_favorite);
  return (
    <button
      type="button"
      onClick={toggle}
      disabled={busy}
      aria-pressed={fav}
      aria-label={fav ? t("unfavorite") : t("favorite")}
      className="flex size-11 items-center justify-center rounded-full text-ink2 hover:bg-neutral hover:text-danger"
    >
      <Icon name="heart" size={18} className={cn(fav && "fill-danger text-danger")} />
    </button>
  );
}

function CartRow({ it, p, line, district }: { it: CartItem; p?: Product; line?: QuoteLine; district: string }) {
  const t = useTranslations("cartPage");
  const locale = useLocale();
  const name = p ? productName(p, locale) : "…";
  const unit = p ? unitName(p, locale) : "";
  const label = it.mode === "unit" ? capital(unit) : t("pack");
  const price = line?.line_total ?? (p ? modePrice(p, it.mode) * it.qty : null);
  const need = p ? (it.mode === "unit" ? it.qty : it.qty * p.units_per_pack) : 0;
  const here = p?.available_in_branch;
  const selected = it.selected !== false;

  const remove = (
    <button
      type="button"
      onClick={() => cart.remove(it.product_id, it.mode)}
      aria-label={t("removeAria", { name })}
      className="flex size-11 items-center justify-center rounded-full text-ink2 hover:bg-neutral hover:text-danger"
    >
      <Icon name="trash" size={18} />
    </button>
  );

  // Mobil (< 600) — 2 qatorli to‘r: yuqorida belgi, rasm va matn; pastda miqdor va narx rasm chetidan butun kenglikda.
  // Oldin miqdor va narx matn ustunida edi: rasm ostida bo‘sh joy qolar, narx miqdor ostiga tushardi (jurnal W-53).
  // Planshet va desktop — oldingidek bir qator (`contents` mobilda ichki blokni to‘rga yoyadi).
  return (
    <li
      className="relative grid grid-cols-[auto_72px_minmax(0,1fr)] gap-3 rounded-[18px] border border-line bg-white p-3 tab:flex tab:gap-4 tab:p-4"
      data-testid="cart-row"
    >
      <Checkbox
        checked={selected}
        onChange={(v) => cart.setSelected(it.product_id, it.mode, v)}
        aria-label={t("selectAria", { name })}
        className="-ml-1 -mt-2.5 self-start tab:-mt-1.5"
      />
      <Link href={`/mahsulot/${it.product_id}`} tabIndex={-1} aria-hidden className="shrink-0 self-start">
        {p?.image_url ? (
          // eslint-disable-next-line @next/next/no-img-element
          <img src={p.image_url} alt="" className="size-[72px] rounded-[14px] bg-img object-contain tab:size-24" />
        ) : (
          <span className="img-placeholder block size-[72px] rounded-[14px] tab:size-24" />
        )}
      </Link>
      <div className="contents tab:flex tab:min-w-0 tab:flex-1 tab:flex-row tab:gap-4">
        <div className="min-w-0 flex-1 pr-8 tab:pr-0">
          <Link href={`/mahsulot/${it.product_id}`} className="line-clamp-2 text-[15px] font-bold leading-5 hover:text-primary-d">
            {name}
          </Link>
          <p className="mt-2 flex flex-wrap gap-2">
            <span className={cn("rounded-md px-2 py-0.5 text-[11px] font-bold", it.mode === "unit" ? "bg-soft text-primary-d" : "bg-neutral text-ink")}>{label}</span>
            {p?.is_rx && <span className="rounded-md border border-danger px-2 py-0.5 text-[11px] font-bold text-danger">{t("rxBadge")}</span>}
          </p>
          <p className="mt-2 text-xs">
            {p?.is_rx ? (
              <span className="text-danger">{t("rxNeeded")}</span>
            ) : here !== undefined && district ? (
              here >= need ? (
                <span className="flex items-center gap-1.5 text-primary-d">
                  <span className="size-2 rounded-full bg-primary" />
                  {t("inPlace", { place: district })}
                </span>
              ) : (
                <span className="flex items-center gap-1.5 text-ink3">
                  <span className="size-2 rounded-full bg-ink3" />
                  {t("notEnoughPlace", { place: district })}
                </span>
              )
            ) : null}
          </p>
        </div>
        <div className="flex items-center justify-between gap-3 max-tab:col-span-2 max-tab:col-start-2 max-tab:flex-wrap max-tab:gap-x-2 max-tab:gap-y-2 tab:flex-col tab:items-end tab:justify-start">
          <div className="flex items-center gap-4">
            <QtyStepper value={it.qty} onChange={(q) => cart.setQty(it.product_id, it.mode, q)} label={t("qtyAria", { name })} size="sm" className="w-[112px]" />
            <div className="hidden min-w-[110px] text-right tab:block">
              <p className="text-lg font-bold">{price === null ? "…" : formatPrice(price, locale)}</p>
              {it.mode === "unit" && p && <p className="text-xs text-ink2">{t("perUnit", { price: formatPrice(p.unit_price, locale), unit })}</p>}
            </div>
          </div>
          <p className="ml-auto whitespace-nowrap text-base font-bold tab:hidden" data-testid="cart-row-price">{price === null ? "…" : formatPrice(price, locale)}</p>
          <div className="hidden items-center tab:flex">
            {p && <FavIcon p={p} />}
            {remove}
          </div>
        </div>
      </div>
      <div className="absolute right-1 top-1 tab:hidden">{remove}</div>
    </li>
  );
}

function ShortageCard({ s, onRemove }: { s: Shortage; onRemove: () => void }) {
  const t = useTranslations("cartPage");
  const locale = useLocale();
  return (
    <ProblemCard
      kind="danger"
      title={t("shortTitle", { name: s.name })}
      text={t("shortText")}
      actions={[{ label: t("removeFromCart"), onClick: onRemove }]}
      testId="shortage"
    >
      {s.analogs.length > 0 && (
        <>
          <p className="text-[13px] font-semibold">{t("analogsHere")}</p>
          <ul className="mt-2 divide-y divide-line">
            {s.analogs.slice(0, 3).map((a) => (
              <li key={a.id} className="flex items-center gap-3 py-2.5">
                <span className="img-placeholder size-10 shrink-0 rounded-lg" aria-hidden />
                <Link href={`/mahsulot/${a.id}`} className="min-w-0 flex-1 truncate text-[13px] hover:text-primary-d">
                  {productName(a, locale)}
                </Link>
                <span className="shrink-0 text-[13px] font-bold">{formatPrice(a.pack_price, locale)}</span>
                <Button
                  kind="soft"
                  size="sm"
                  onClick={() => {
                    cart.remove(s.product_id, "pack");
                    cart.remove(s.product_id, "unit");
                    cart.add({ product_id: a.id, mode: "pack", qty: 1 });
                  }}
                >
                  {t("replace")}
                </Button>
              </li>
            ))}
          </ul>
        </>
      )}
    </ProblemCard>
  );
}

/** S15 — Savat. Narx va jami — POST /checkout/quote; mavjudlik — GET /products?ids (BE-32). */
export function CartPage({ recommendations }: { recommendations: React.ReactNode }) {
  const t = useTranslations("cartPage");
  const tc = useTranslations("checkout");
  const te = useTranslations("orderErrors");
  const locale = useLocale();
  const router = useRouter();
  const hydrated = useHydrated();
  const items = useCart();
  const { branch, settings, loggedIn, openBranch } = useSite();
  const draft = useDraft();
  // Qoralama bo‘lmasa — sayt filiali rejimi (header’dagi «Olib ketish / Yetkazib berish»).
  const fulfillment: F = draft && hasDraft() ? draft.fulfillment : branch?.mode === "delivery" ? "delivery" : "pickup";
  const changeF = (f: F) => writeDraft({ fulfillment: f });

  const products = useCartProducts(items, branch?.id);
  const sel = selectedItems(items);
  const coords = branch?.mode === "delivery" && branch.lat !== undefined && branch.lng !== undefined ? { lat: branch.lat, lng: branch.lng } : null;
  const quote = useQuery({
    queryKey: ["cart-quote", JSON.stringify(sel), fulfillment, branch?.id, coords?.lat, coords?.lng],
    queryFn: () => cartQuote({ items: sel, fulfillment, branchId: branch?.id, coords }),
    enabled: sel.length > 0,
    placeholderData: keepPreviousData,
    retry: false,
  });

  const map = products.data;
  const district = branch ? branchDistrict(branch.name) : "";
  const q = quote.data?.quote;
  const err = quote.error instanceof ClientApiError ? quote.error : quote.error ? new ClientApiError(0, "network_error", "") : null;
  const lines = new Map((q?.lines ?? []).map((l) => [`${l.product_id}:${l.mode}`, l]));
  const units = sel.reduce((s, x) => s + x.qty, 0);
  const allSelected = items.length > 0 && items.every((x) => x.selected !== false);

  // Yetkazishda manzil hali yo‘q: narx taxminiy, cheklovlar mahsulot ma’lumotidan.
  const blockedForDelivery =
    fulfillment === "delivery" && map ? sel.map((x) => map.get(x.product_id)).filter((p): p is Product => !!p && (!p.delivery_allowed || p.is_rx)) : [];
  const rxBlocked = blockedForDelivery.filter((p) => p.is_rx);
  const coldBlocked = blockedForDelivery.filter((p) => !p.is_rx);
  const deliveryErr =
    err?.code === "rx_delivery_not_allowed" || rxBlocked.length > 0 ? "rx" : err?.code === "cold_chain_pickup_only" || coldBlocked.length > 0 ? "cold" : null;

  const fee = fulfillment === "pickup" ? 0 : q ? (quote.data?.estimated ? (q.subtotal > (settings?.free_delivery_threshold ?? 0) ? 0 : (settings?.delivery_fee ?? 0)) : q.delivery_fee) : null;
  const subtotal = q?.subtotal ?? null;
  const total = subtotal !== null && fee !== null ? subtotal + fee : null;
  const threshold = q?.free_delivery_threshold ?? settings?.free_delivery_threshold ?? 0;
  const progress = fulfillment === "delivery" && subtotal !== null && fee !== null && fee > 0 && threshold > 0 ? { left: threshold - subtotal, ratio: subtotal / threshold } : null;
  const shortages = err?.code === "insufficient_stock" ? ((err.details?.items as Shortage[] | undefined) ?? []) : [];
  const canGo = sel.length > 0 && !!q && !err && !deliveryErr && !quote.isFetching;

  const go = () => {
    writeDraft({ fulfillment, branch_id: q?.branch.id });
    router.push(loggedIn ? "/rasmiylashtirish" : `/kirish?next=${encodeURIComponent("/rasmiylashtirish")}`);
  };

  if (!hydrated) {
    return <div className="skeleton h-[320px] rounded-[22px]" aria-busy />;
  }

  if (items.length === 0) {
    return (
      <>
        <EmptyState
          kind="cart"
          title={t("emptyTitle")}
          text={t("emptyText")}
          action={
            <Link href="/katalog" className={buttonClass("primary", "lg")}>
              {t("toCatalog")}
            </Link>
          }
        />
        {recommendations}
      </>
    );
  }

  const rows = [
    { label: t("goods", { count: units }), value: subtotal === null ? "…" : formatPrice(subtotal, locale) },
    fulfillment === "pickup"
      ? { label: tc("pickup"), value: tc("free") }
      : { label: tc("delivery"), value: fee === null ? "…" : fee === 0 ? tc("free") : formatPrice(fee, locale) },
  ];

  const summary = (
    <SummaryBox
      rows={rows}
      total={total}
      button={t("toCheckout")}
      onSubmit={go}
      disabled={!canGo}
      progress={progress}
      note={
        <>
          {quote.data?.estimated && fulfillment === "delivery" && <span className="mb-1 block">{t("feeEstimated")}</span>}
          {t("priceFixed")}
        </>
      }
    />
  );

  return (
    <>
      <div className="grid grid-cols-1 gap-6 desk:grid-cols-[minmax(0,1fr)_372px] desk:gap-6">
        <div className="min-w-0">
          <Segment<F>
            value={fulfillment}
            onChange={changeF}
            label={tc("methodAria")}
            className="max-w-[420px]"
            testId="cart-fulfillment"
            items={[
              { value: "delivery", label: tc("delivery") },
              { value: "pickup", label: tc("pickup") },
            ]}
          />
          {q && !err && !deliveryErr && (
            <p className="mt-4 flex items-center gap-3 rounded-[14px] bg-soft px-4 py-3.5 text-[13px] font-bold leading-[17px]" data-testid="cart-branch">
              <Icon name="pin" size={18} className="shrink-0 text-primary-d" />
              {quote.data?.fallback ? t("collectsFallback", { place: branchDistrict(q.branch.name) }) : t("collects", { place: branchDistrict(q.branch.name) })}
            </p>
          )}
          {deliveryErr && (
            <ProblemCard
              className="mt-4"
              kind={deliveryErr === "cold" ? "cold" : "danger"}
              title={
                deliveryErr === "rx"
                  ? t("rxTitle")
                  : t("coldTitle", { name: coldBlocked[0] ? productName(coldBlocked[0], locale) : t("someItem") })
              }
              text={deliveryErr === "rx" ? t("rxText", { names: rxBlocked.map((p) => productName(p, locale)).join(", ") || "—" }) : te("cold_chain_pickup_only")}
              actions={[{ label: t("choosePickup"), onClick: () => changeF("pickup"), kind: "primary" }]}
              testId="delivery-blocked"
            />
          )}
          {err?.code === "delivery_out_of_zone" && !deliveryErr && (
            <ProblemCard
              className="mt-4"
              kind="danger"
              title={tc("outOfZoneTitle")}
              text={tc("outOfZoneText")}
              actions={[
                { label: tc("toPickup"), onClick: () => changeF("pickup"), kind: "primary" },
                { label: tc("otherAddress"), onClick: openBranch },
              ]}
              testId="out-of-zone"
            />
          )}
          {err && !deliveryErr && err.code !== "insufficient_stock" && err.code !== "delivery_out_of_zone" && (
            <ProblemCard
              className="mt-4"
              kind={err.code === "network_error" ? "net" : "danger"}
              title={err.code === "network_error" ? te("network_error") : errorText(te, err)}
              actions={[{ label: tc("retry"), onClick: () => quote.refetch() }]}
            />
          )}
          {shortages.map((s) => (
            <ShortageCard
              key={s.product_id}
              s={s}
              onRemove={() => {
                cart.remove(s.product_id, "pack");
                cart.remove(s.product_id, "unit");
              }}
            />
          ))}

          <div className="mt-5 flex items-center justify-between gap-3">
            <Checkbox checked={allSelected} onChange={(v) => cart.selectAll(v)} testId="select-all">
              {t("selectAll")}
            </Checkbox>
            <button
              type="button"
              onClick={() => cart.removeSelected()}
              disabled={sel.length === 0}
              className="min-h-11 text-[13px] text-danger hover:underline disabled:opacity-40"
            >
              {t("removeSelected")}
            </button>
          </div>
          <ul className="mt-2 flex flex-col gap-3">
            {items.map((it) => (
              <CartRow key={`${it.product_id}:${it.mode}`} it={it} p={map?.get(it.product_id)} line={lines.get(`${it.product_id}:${it.mode}`)} district={district} />
            ))}
          </ul>
        </div>
        <div className="desk:sticky desk:top-24 desk:self-start">{summary}</div>
      </div>

      {recommendations}

      <div data-sticky-bar className="fixed inset-x-0 bottom-0 z-30 border-t border-line bg-white pb-[env(safe-area-inset-bottom)] tab:hidden">
        <div className="container-dg flex h-20 items-center gap-3">
          <div className="min-w-0 flex-1">
            <p className="truncate text-lg font-bold leading-tight">{total === null ? "…" : formatPrice(total, locale)}</p>
            <p className="truncate text-xs text-ink2">
              {fulfillment === "delivery" ? t("stickyDelivery", { count: sel.length }) : t("stickyPickup", { count: sel.length })}
            </p>
          </div>
          <Button size="lg" className="w-[min(220px,52%)]" onClick={go} disabled={!canGo}>
            {t("checkoutShort")}
          </Button>
        </div>
      </div>
    </>
  );
}
