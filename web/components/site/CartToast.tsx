"use client";

import { useLocale, useTranslations } from "next-intl";
import { useEffect, useRef, useState } from "react";
import { Link } from "@/i18n/navigation";
import { apiFetch } from "@/lib/api/client";
import type { Quote } from "@/lib/api/types";
import { cart, type CartAddedMeta } from "@/lib/cart";
import { formatPrice, productName } from "@/lib/format";
import { buttonClass } from "@/components/ui/Button";
import { Icon } from "@/components/ui/Icon";
import { useSite } from "./SiteProvider";

// M5 — «Savatga qo‘shildi». Desktop: savat belgisi yonidagi panel (5 s); planshet/mobil: pastki xabar (4 s).
// Summa va bepul yetkazishgacha qolgan — POST /checkout/quote dan (savatdagi tanlangan mahsulotlar bo‘yicha).

type State = { meta: CartAddedMeta; key: number; quote: Quote | null };

export function CartToast() {
  const t = useTranslations("cart");
  const tc = useTranslations("common");
  const locale = useLocale();
  const { branch, settings } = useSite();
  const [state, setState] = useState<State | null>(null);
  const [isDesktop, setIsDesktop] = useState(false);
  const paused = useRef(false);

  useEffect(() => {
    const mq = window.matchMedia("(min-width: 64rem)");
    const on = () => setIsDesktop(mq.matches);
    on();
    mq.addEventListener("change", on);
    return () => mq.removeEventListener("change", on);
  }, []);

  useEffect(() => {
    const onAdded = (e: Event) => {
      const meta = (e as CustomEvent<CartAddedMeta>).detail;
      const key = Date.now();
      setState({ meta, key, quote: null });
      const items = cart
        .get()
        .filter((x) => x.selected !== false)
        .map(({ product_id, mode, qty }) => ({ product_id, mode, qty }));
      if (!branch || !items.length) return;
      apiFetch<Quote>("/checkout/quote", { method: "POST", json: { items, fulfillment: "pickup", branch_id: branch.id } })
        .then((quote) => setState((s) => (s && s.key === key ? { ...s, quote } : s)))
        .catch(() => undefined);
    };
    window.addEventListener("dg:cart-added", onAdded);
    return () => window.removeEventListener("dg:cart-added", onAdded);
  }, [branch]);

  useEffect(() => {
    if (!state) return;
    const ms = isDesktop ? 5000 : 4000;
    let left = ms;
    const id = setInterval(() => {
      if (paused.current) return;
      left -= 250;
      if (left <= 0) setState(null);
    }, 250);
    return () => clearInterval(id);
  }, [state, isDesktop]);

  if (!state) return null;
  const { meta, quote } = state;
  const name = productName(meta, locale);
  const count = cart.get().length;
  const threshold = quote?.free_delivery_threshold ?? settings?.free_delivery_threshold ?? 0;
  const subtotal = quote?.subtotal;
  const line = quote?.lines.find((l) => l.mode === meta.mode && l.product_id === meta.product_id) ?? null;
  const modeLabel = meta.mode === "unit" ? t("modeUnit") : t("modePack");
  const hold = {
    onMouseEnter: () => (paused.current = true),
    onMouseLeave: () => (paused.current = false),
    onFocus: () => (paused.current = true),
    onBlur: () => (paused.current = false),
  };

  if (!isDesktop) {
    return (
      <div
        role="status"
        aria-live="polite"
        data-testid="cart-toast"
        className="fixed inset-x-[var(--pad)] bottom-[calc(16px+var(--bottom-nav-h)+env(safe-area-inset-bottom))] z-40 mx-auto max-w-[720px] tab:bottom-6"
        {...hold}
      >
        <div className="flex min-h-[60px] items-center gap-3 rounded-[18px] bg-ink px-5 py-2 text-white shadow-lg">
          <Icon name="check" size={18} strokeWidth={2.4} className="shrink-0 text-primary" />
          <span className="min-w-0 flex-1 truncate text-sm font-medium">{t("addedShort", { name })}</span>
          <Link href="/savat" className="flex min-h-11 shrink-0 items-center text-sm font-semibold text-primary">
            {t("openCart")}
          </Link>
        </div>
      </div>
    );
  }

  return (
    <div
      role="status"
      aria-live="polite"
      data-testid="cart-toast"
      className="fixed right-[max(var(--pad),calc((100vw-1240px)/2))] top-6 z-40 w-[400px] rounded-[22px] border border-line2 bg-white px-[22px] pb-[22px] pt-5 shadow-[0_16px_40px_rgba(15,42,51,0.12)]"
      {...hold}
    >
      <div className="flex items-center gap-2.5">
        <Icon name="check" size={18} strokeWidth={2.4} className="text-primary-d" />
        <p className="flex-1 text-base font-semibold">{t("added")}</p>
        <button type="button" onClick={() => setState(null)} aria-label={tc("close")} className="-mr-2.5 flex size-9 items-center justify-center rounded-full text-ink2 hover:bg-neutral">
          <Icon name="close" size={16} />
        </button>
      </div>
      <div className="mt-3 flex gap-3.5">
        {meta.image_url ? (
          // eslint-disable-next-line @next/next/no-img-element
          <img src={meta.image_url} alt="" className="size-16 shrink-0 rounded-[14px] object-cover" />
        ) : (
          <div className="img-placeholder size-16 shrink-0 rounded-[14px]" aria-hidden />
        )}
        <div className="min-w-0">
          <p className="line-clamp-2 text-sm font-medium leading-[18px]">{name}</p>
          <p className="mt-1.5 text-[13px] text-ink2">
            {line ? t("lineInfo", { mode: modeLabel, qty: line.qty, price: formatPrice(line.line_total, locale) }) : `${modeLabel}, ${meta.qty}`}
          </p>
        </div>
      </div>
      <div className="mt-4 border-t border-line pt-4">
        <div className="flex items-baseline justify-between gap-3">
          <span className="text-sm text-ink2">{t("inCart", { count })}</span>
          {subtotal !== undefined && <span className="text-[15px] font-semibold">{formatPrice(subtotal, locale)}</span>}
        </div>
        {subtotal !== undefined && threshold > 0 && (
          <>
            <div className="mt-2.5 h-2 overflow-hidden rounded-full bg-line" aria-hidden>
              <div className="h-full rounded-full bg-primary" style={{ width: `${Math.min(100, (subtotal / threshold) * 100)}%` }} />
            </div>
            <p className="mt-2.5 text-xs font-medium tracking-[0.02em] text-primary-d">
              {subtotal > threshold ? t("freeReached") : t("untilFree", { amount: formatPrice(threshold - subtotal, locale) })}
            </p>
          </>
        )}
      </div>
      <div className="mt-4 grid grid-cols-2 gap-3">
        <Link href="/savat" className={buttonClass("outline", "sm", "h-11")}>
          {t("goCart")}
        </Link>
        <Link href="/rasmiylashtirish" className={buttonClass("primary", "sm", "h-11")}>
          {t("checkout")}
        </Link>
      </div>
    </div>
  );
}
