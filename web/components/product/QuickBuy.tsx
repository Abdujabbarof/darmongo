"use client";

import { useQuery } from "@tanstack/react-query";
import { useLocale, useTranslations } from "next-intl";
import { useEffect, useState } from "react";
import { useRouter } from "@/i18n/navigation";
import { apiFetch, ClientApiError } from "@/lib/api/client";
import type { Me, Order, Product, Quote } from "@/lib/api/types";
import { branchDistrict } from "@/lib/catalog";
import { formatPhone, newIdempotencyKey } from "@/lib/checkout";
import { formatPrice } from "@/lib/format";
import { ProductThumb } from "@/components/catalog/ProductThumb";
import { useSite } from "@/components/site/SiteProvider";
import { Button } from "@/components/ui/Button";
import { Field, QtyStepper } from "@/components/ui/Controls";
import { Dialog } from "@/components/ui/Dialog";
import { Icon } from "@/components/ui/Icon";
import { errorText } from "@/components/checkout/errors";
import { useModeLabel, type Mode } from "./ProductBuy";

/**
 * M4 — «1 bosishda sotib olish» (D-55): faqat tanlangan filialdan olib ketish, to‘lov filialda (naqd).
 * POST /orders {source: quick, fulfillment: pickup, branch_id, payment_method: cash} + Idempotency-Key.
 */
export function QuickBuy({ p, name, mode, qty: initialQty, onClose }: { p: Product; name: string; mode: Mode; qty: number; onClose: () => void }) {
  const t = useTranslations("quickBuy");
  const te = useTranslations("orderErrors");
  const locale = useLocale();
  const router = useRouter();
  const { branch, openBranch } = useSite();
  const modeLabel = useModeLabel();
  const [qty, setQty] = useState(initialQty);
  const [erx, setErx] = useState("");
  const [erxError, setErxError] = useState<string | null>(null);
  const [submitError, setSubmitError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const [key] = useState(newIdempotencyKey);

  const me = useQuery({ queryKey: ["me"], queryFn: () => apiFetch<Me>("/me") });
  const items = [{ product_id: p.id, mode, qty }];
  const quote = useQuery({
    queryKey: ["quick-quote", p.id, mode, qty, branch?.id],
    queryFn: () => apiFetch<Quote>("/checkout/quote", { method: "POST", json: { items, fulfillment: "pickup", branch_id: branch?.id, source: "quick" } }),
    enabled: !!branch,
    retry: false,
  });

  useEffect(() => {
    if (me.error instanceof ClientApiError && me.error.status === 401) router.push(`/kirish?next=${encodeURIComponent(`/mahsulot/${p.id}?buy=1`)}`);
  }, [me.error, p.id, router]);

  const q = quote.data;
  const quoteErr = quote.error instanceof ClientApiError ? quote.error : null;
  const total = q?.total ?? (mode === "unit" ? p.unit_price : p.pack_price) * qty;

  async function submit() {
    if (!branch) return;
    setSubmitError(null);
    if (q?.requires_erx && erx.trim().length < 4) {
      setErxError(te("erx_required"));
      return;
    }
    setBusy(true);
    try {
      const order = await apiFetch<Order>("/orders", {
        method: "POST",
        headers: { "Idempotency-Key": key },
        json: { items, fulfillment: "pickup", branch_id: branch.id, payment_method: "cash", source: "quick", erx_id: erx.trim() || undefined },
      });
      router.push(`/buyurtma/${order.id}/qabul-qilindi`);
    } catch (e) {
      setBusy(false);
      if (e instanceof ClientApiError && e.status === 401) {
        router.push(`/kirish?next=${encodeURIComponent(`/mahsulot/${p.id}?buy=1`)}`);
        return;
      }
      setSubmitError(errorText(te, e));
    }
  }

  return (
    <Dialog open onClose={onClose} labelledBy="quick-title" width={520}>
      <div className="overflow-y-auto" data-testid="quick-buy">
        <h2 id="quick-title" className="pr-10 text-[22px] font-extrabold leading-7">
          {t("title")}
        </h2>
        <div className="mt-4 flex gap-3.5">
          <ProductThumb src={p.image_url} className="size-16 rounded-[14px]" />
          <div className="min-w-0">
            <p className="line-clamp-2 text-[15px] font-semibold leading-[19px]">{name}</p>
            <p className="mt-1 text-[13px] text-ink2">{modeLabel(p, mode)}</p>
          </div>
        </div>
        <div className="mt-5 flex items-center justify-between gap-3">
          <QtyStepper value={qty} onChange={setQty} label={t("qty")} className="w-[120px]" />
          <p className="text-xl font-semibold" aria-live="polite">
            {formatPrice(total, locale)}
          </p>
        </div>

        <dl className="mt-5 space-y-3.5">
          <div className="flex items-start justify-between gap-3">
            <div className="min-w-0">
              <dt className="text-xs text-ink2">{t("pickup")}</dt>
              <dd className="mt-0.5 text-sm font-medium">
                {branch ? t("pickupValue", { branch: branchDistrict(branch.name), minutes: q?.eta_minutes ?? 10 }) : "—"}
              </dd>
            </div>
            <button type="button" onClick={openBranch} className="min-h-11 shrink-0 text-[13px] font-semibold text-primary-d hover:underline">
              {t("change")}
            </button>
          </div>
          <div>
            <dt className="text-xs text-ink2">{t("phone")}</dt>
            <dd className="mt-0.5 text-sm font-medium">{me.data ? formatPhone(me.data.phone) : "…"}</dd>
          </div>
          <div>
            <dt className="text-xs text-ink2">{t("payment")}</dt>
            <dd className="mt-0.5 text-sm font-medium">{t("payAtBranch")}</dd>
          </div>
        </dl>

        {q?.requires_erx && (
          <Field
            className="mt-4"
            label={t("erx")}
            placeholder={t("erxPlaceholder")}
            value={erx}
            onChange={(e) => {
              setErx(e.target.value);
              setErxError(null);
            }}
            error={erxError}
            autoComplete="off"
          />
        )}

        {quoteErr && (
          <p role="alert" className="mt-4 flex gap-2 rounded-xl bg-danger-t p-3 text-[13px] text-ink">
            <Icon name="alert" size={16} className="mt-0.5 shrink-0 text-danger" />
            {quoteErr.code === "insufficient_stock" ? t("notEnoughHere") : errorText(te, quoteErr)}
          </p>
        )}
        {submitError && (
          <p role="alert" className="mt-4 flex gap-2 rounded-xl bg-danger-t p-3 text-[13px] text-ink">
            <Icon name="alert" size={16} className="mt-0.5 shrink-0 text-danger" />
            {submitError}
          </p>
        )}

        <Button size="lg" className="mt-5 w-full" onClick={submit} disabled={busy || !branch || !!quoteErr || quote.isPending} data-testid="quick-buy-submit">
          {busy ? t("sending") : t("submit", { total: formatPrice(total, locale) })}
        </Button>
        <p className="mt-4 text-xs text-ink2">{t("note", { hours: q?.pickup_hold_hours ?? 24 })}</p>
      </div>
    </Dialog>
  );
}
