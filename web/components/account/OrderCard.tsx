"use client";

import { useLocale, useTranslations } from "next-intl";
import { useState } from "react";
import { Link, useRouter } from "@/i18n/navigation";
import { apiFetch } from "@/lib/api/client";
import type { Order, OrderSummary } from "@/lib/api/types";
import { cart } from "@/lib/cart";
import { cn } from "@/lib/cn";
import { formatDate, formatPrice, formatTime, relDay, shortBranchName } from "@/lib/format";
import { ProductThumb } from "@/components/catalog/ProductThumb";
import { StatusBadge } from "@/components/order/OrderParts";
import { Button, buttonClass } from "@/components/ui/Button";

/** «Bugun, 14:02» / «Kecha, 18:40» / «2-noyabr, 19:20». */
export function useWhen() {
  const t = useTranslations("account");
  const locale = useLocale();
  return (iso: string) => {
    const r = relDay(iso);
    return r === 0 ? t("today", { time: formatTime(iso) }) : r === 1 ? t("yesterday", { time: formatTime(iso) }) : formatDate(iso, locale, { time: true });
  };
}

/** Qayta buyurtma (§8.9): buyurtma qatorlari savatga qo‘shiladi, narx — joriy (savatda qayta hisoblanadi). */
export function useReorder() {
  const router = useRouter();
  const [busy, setBusy] = useState(false);
  const [failed, setFailed] = useState(false);
  async function reorder(orderId: number, items?: Order["items"]) {
    setBusy(true);
    setFailed(false);
    try {
      const lines = items ?? (await apiFetch<Order>(`/orders/${orderId}`)).items;
      for (const it of lines) cart.add({ product_id: it.product_id, mode: it.mode, qty: it.qty });
      router.push("/savat");
    } catch {
      setFailed(true);
      setBusy(false);
    }
  }
  return { reorder, busy, failed };
}

/** Buyurtma kartasi (screens_c.py `order_card`): raqam, holat, sana, usul, mahsulot o‘rinlari (foto bo‘lsa — foto, W-59), jami, tugmalar. */
export function OrderCard({ o, images }: { o: OrderSummary; images?: Record<number, string> }) {
  const t = useTranslations("account");
  const locale = useLocale();
  const when = useWhen();
  const { reorder, busy, failed } = useReorder();
  const how =
    o.fulfillment === "delivery"
      ? t("cardDelivery", { address: o.address })
      : o.pickup_code && o.status === "ready"
        ? t("cardPickupCode", { branch: shortBranchName(o.branch_name), code: o.pickup_code })
        : t("cardPickup", { branch: shortBranchName(o.branch_name) });
  const thumbs = Math.min(o.items_count, 3);
  const completed = o.status === "delivered";
  const detail = `/profil/buyurtmalar/${o.id}`;

  const total = <span className="text-[17px] font-semibold tab:text-lg">{formatPrice(o.total, locale)}</span>;

  return (
    <article className="rounded-[22px] border border-line bg-white p-[22px] pt-6" data-testid="order-card">
      <div className="flex items-start justify-between gap-3">
        <h3 className="text-base font-semibold">
          <Link href={detail} className="hover:text-primary-d">
            № {o.number}
          </Link>
        </h3>
        <StatusBadge status={o.status} fulfillment={o.fulfillment} />
      </div>
      <p className="mt-1 text-[13px] text-ink3">{when(o.created_at)}</p>
      <p className="mt-2.5 line-clamp-2 text-sm text-ink2">{how}</p>
      <div className="mt-4 flex items-center justify-between gap-3">
        <div className="flex gap-2.5" aria-hidden>
          {Array.from({ length: thumbs }, (_, i) => (
            <ProductThumb key={i} src={images?.[o.preview_product_ids?.[i]]} className="size-[50px] rounded-xl" />
          ))}
          {o.items_count > 3 && <span className="flex size-[50px] items-center justify-center rounded-xl bg-neutral text-sm font-semibold text-ink2">+{o.items_count - 3}</span>}
        </div>
        <span className="max-tab:hidden">{total}</span>
      </div>
      <p className="mt-4 flex items-baseline justify-between tab:hidden">
        <span className="text-[13px] text-ink2">{t("total")}</span>
        {total}
      </p>
      <div className="mt-4 grid grid-cols-2 gap-3 tab:flex">
        {o.can_track && (
          <Link href={`/buyurtma/${o.id}`} className={buttonClass("primary", "sm", "tab:w-[170px]")}>
            {t("track")}
          </Link>
        )}
        {completed && o.can_reorder && (
          <Button size="sm" className="tab:w-[170px]" onClick={() => reorder(o.id)} disabled={busy} data-testid="reorder">
            {t("reorder")}
          </Button>
        )}
        {completed ? (
          <Link href="/profil/cheklar" className={buttonClass("outline", "sm", "tab:w-[170px]")}>
            {t("receipt")}
          </Link>
        ) : (
          <Link href={detail} className={buttonClass("outline", "sm", cn("tab:w-[170px]", !o.can_track && "col-span-2 tab:col-span-1"))}>
            {t("details")}
          </Link>
        )}
      </div>
      {failed && (
        <p role="alert" className="mt-3 text-[13px] text-danger">
          {t("reorderFailed")}
        </p>
      )}
    </article>
  );
}
