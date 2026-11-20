"use client";

import { keepPreviousData, useQuery } from "@tanstack/react-query";
import { useLocale, useTranslations } from "next-intl";
import { useEffect, useState } from "react";
import { Link, useRouter } from "@/i18n/navigation";
import { apiFetch, ClientApiError } from "@/lib/api/client";
import type { Order, PaymentMethod, Quote } from "@/lib/api/types";
import { cart } from "@/lib/cart";
import { clearDraft, formatPhone, newIdempotencyKey, phoneDigits } from "@/lib/checkout";
import { cn } from "@/lib/cn";
import { focusFirstError } from "@/lib/focus-error";
import { formatPrice, productName, shortBranchName } from "@/lib/format";
import { capital, unitName } from "@/lib/product";
import { ProductThumb } from "@/components/catalog/ProductThumb";
import { useSite } from "@/components/site/SiteProvider";
import { Checkbox, Field, RadioDot } from "@/components/ui/Controls";
import { Icon } from "@/components/ui/Icon";
import { errorText } from "./errors";
import { ProblemCard, SummaryBox } from "./Parts";
import { useCheckoutBase } from "./useCheckout";

const METHODS: PaymentMethod[] = ["payme", "click", "card", "cash"];
const BADGE: Record<PaymentMethod, string> = { payme: "Payme", click: "Click", card: "Uzcard · Humo", cash: "" };

/** S18 — To‘lov va tasdiqlash: POST /orders (Idempotency-Key). Onlayn to‘lov demo’da simulyatsiya (D-54). */
export function CheckoutPayment() {
  const t = useTranslations("payment");
  const tc = useTranslations("checkout");
  const tcart = useTranslations("cartPage");
  const te = useTranslations("orderErrors");
  const locale = useLocale();
  const router = useRouter();
  const { settings } = useSite();
  const { draft, setDraft, sel, products, me, hydrated } = useCheckoutBase();
  const [agree, setAgree] = useState(true);
  const [erxError, setErxError] = useState<string | null>(null);
  const [submitErr, setSubmitErr] = useState<ClientApiError | null>(null);
  const [busy, setBusy] = useState(false);
  const [done, setDone] = useState(false);

  const f = draft?.fulfillment ?? "pickup";
  const ready = !!draft && (f === "pickup" ? !!draft.branch_id : draft.lat !== undefined && draft.lng !== undefined);

  useEffect(() => {
    if (!hydrated || done) return;
    if (sel.length === 0) router.replace("/savat");
    else if (!ready) router.replace("/rasmiylashtirish");
  }, [hydrated, ready, sel.length, router, done]);

  const body = draft
    ? {
        items: sel,
        fulfillment: f,
        ...(f === "pickup"
          ? { branch_id: draft.branch_id }
          : {
              lat: draft.lat,
              lng: draft.lng,
              address: (draft.address ?? "").trim(),
              address_id: draft.address_id,
              apartment: draft.apartment,
              entrance: draft.entrance,
              floor: draft.floor,
              intercom: draft.intercom,
              courier_comment: draft.courier_comment,
            }),
        ...(draft.other_recipient ? { recipient_name: draft.recipient_name?.trim(), recipient_phone: `+998${phoneDigits(draft.recipient_phone ?? "")}` } : {}),
        source: "checkout",
      }
    : null;

  const quote = useQuery({
    queryKey: ["pay-quote", JSON.stringify(body)],
    queryFn: () => apiFetch<Quote>("/checkout/quote", { method: "POST", json: body }),
    enabled: hydrated && ready && sel.length > 0 && !done,
    placeholderData: keepPreviousData,
    retry: false,
  });
  const q = quote.data;
  const qErr = quote.error instanceof ClientApiError ? quote.error : quote.error ? new ClientApiError(0, "network_error", "") : null;
  const allowed = q?.payment_methods ?? [];
  const method = draft?.payment_method && allowed.includes(draft.payment_method) ? draft.payment_method : allowed[0];

  async function submit() {
    if (!draft || !q || !method || !body) return;
    setSubmitErr(null);
    if (q.requires_erx && (draft.erx_id ?? "").trim().length < 4) {
      setErxError(te("erx_required"));
      focusFirstError();
      return;
    }
    let key = draft.idempotency_key;
    if (!key) {
      key = newIdempotencyKey();
      setDraft({ idempotency_key: key });
    }
    setBusy(true);
    try {
      const order = await apiFetch<Order>("/orders", {
        method: "POST",
        headers: { "Idempotency-Key": key },
        json: { ...body, payment_method: method, erx_id: q.requires_erx ? draft.erx_id?.trim() : undefined },
      });
      setDone(true);
      cart.removeLines(sel);
      clearDraft();
      router.replace(`/buyurtma/${order.id}/qabul-qilindi`);
    } catch (e) {
      setBusy(false);
      const err = e instanceof ClientApiError ? e : new ClientApiError(0, "network_error", "");
      if (err.status === 401) return router.push(`/kirish?next=${encodeURIComponent("/rasmiylashtirish/tolov")}`);
      setSubmitErr(err);
      if (err.code === "erx_required") {
        setErxError(te("erx_required"));
        focusFirstError();
      }
    }
  }

  if (!hydrated || !ready || sel.length === 0) return <div className="skeleton mt-8 h-[420px] rounded-[22px]" aria-busy />;

  const units = sel.reduce((s, x) => s + x.qty, 0);
  const methodTitle = (m: PaymentMethod) => t(`m_${m}`);
  const rows = [
    { label: tcart("goods", { count: units }), value: q ? formatPrice(q.subtotal, locale) : "…" },
    f === "pickup"
      ? { label: tc("pickup"), value: tc("free") }
      : { label: tc("delivery"), value: q ? (q.delivery_fee === 0 ? tc("free") : formatPrice(q.delivery_fee, locale)) : "…" },
    { label: t("paymentRow"), value: method ? methodTitle(method) : "…" },
  ];

  const recipient = draft?.other_recipient
    ? `${draft.recipient_name ?? ""}, ${formatPhone(draft.recipient_phone ?? "")}`
    : me.data
      ? [me.data.name, formatPhone(me.data.phone)].filter(Boolean).join(", ")
      : "…";
  const methodLine = q
    ? f === "pickup"
      ? t("pickupLine", { branch: shortBranchName(q.branch.name), minutes: q.eta_minutes })
      : t("deliveryLine", { address: draft?.address ?? "", minutes: q.eta_minutes })
    : "…";

  return (
    <div className="grid grid-cols-1 gap-8 desk:grid-cols-[minmax(0,1fr)_380px] desk:gap-10">
      <div className="min-w-0">
        <h1 className="text-[22px] font-bold tab:text-[26px] desk:text-[30px]">{t("title")}</h1>

        <h2 className="mt-6 text-xl font-bold">{t("methodTitle")}</h2>
        {/* Mobil — ixcham: karta 56 px (oldin 74), oraliq 8 px; planshet va desktop — oldingidek */}
        <div role="radiogroup" aria-label={t("methodTitle")} className="mt-3 grid grid-cols-1 gap-2 tab:mt-4 tab:grid-cols-2 tab:gap-3.5" data-testid="pay-methods">
          {METHODS.map((m) => {
            const on = m === method;
            const off = !!q && !allowed.includes(m);
            return (
              <label
                key={m}
                className={cn(
                  "flex min-h-14 cursor-pointer items-center gap-3 rounded-2xl border px-3.5 py-2 has-[:focus-visible]:outline has-[:focus-visible]:outline-2 has-[:focus-visible]:outline-primary-d tab:min-h-[74px] tab:px-4 tab:py-3",
                  on ? "border-primary bg-soft" : "border-line bg-white",
                  off && "cursor-not-allowed opacity-50",
                )}
              >
                <input type="radio" name="pay" value={m} checked={on} disabled={off} onChange={() => setDraft({ payment_method: m })} className="sr-only" />
                <RadioDot on={on} disabled={off} />
                <span className="min-w-0 flex-1">
                  <span className="block text-sm font-bold leading-[18px] tab:text-[15px] tab:leading-tight">{methodTitle(m)}</span>
                  <span className="block truncate text-xs text-ink2">{t(`s_${m}`)}</span>
                </span>
                {BADGE[m] ? (
                  <span className="shrink-0 rounded-lg border border-line bg-white px-1.5 py-1 text-[10px] font-bold tab:px-2 tab:py-1.5 tab:text-[11px]">{BADGE[m]}</span>
                ) : (
                  <Icon name="box" size={18} className="shrink-0 text-ink2 tab:size-5" />
                )}
              </label>
            );
          })}
        </div>
        <p className="mt-3 flex gap-2 text-[13px] leading-[18px] text-ink2">
          <Icon name="alert" size={16} className="mt-0.5 shrink-0" />
          {t("cashNote")}
        </p>
        {method && method !== "cash" && <p className="mt-2 text-xs text-ink3">{t("demoNote")}</p>}

        {q?.requires_erx && (
          <section className="mt-7 rounded-[18px] bg-danger-t p-5" aria-labelledby="erx-title" data-testid="erx-block">
            <h2 id="erx-title" className="flex items-center gap-2.5 text-base font-bold">
              <Icon name="rx" size={22} className="text-danger" />
              {t("erxTitle")}
            </h2>
            <p className="mt-2 text-[13px] leading-[18px]">
              {t("erxText", {
                names: q.lines
                  .filter((l) => l.is_rx)
                  .map((l) => {
                    const p = products.data?.get(l.product_id);
                    return p ? productName(p, locale) : l.name;
                  })
                  .join(", "),
              })}
            </p>
            <Field
              id="erx"
              className="mt-4"
              label={<span className="sr-only">{t("erxTitle")}</span>}
              placeholder={t("erxPlaceholder")}
              value={draft?.erx_id ?? ""}
              onChange={(e) => {
                setDraft({ erx_id: e.target.value });
                setErxError(null);
              }}
              error={erxError}
              autoComplete="off"
              data-testid="erx-input"
            />
          </section>
        )}

        <section className="mt-8" aria-labelledby="review-title">
          <h2 id="review-title" className="text-xl font-bold">
            {t("review")}
          </h2>
          <dl className="mt-4 space-y-4">
            {[
              { label: t("methodRow"), value: methodLine },
              { label: tc("recipient"), value: recipient },
            ].map((r) => (
              <div key={r.label} className="flex items-end justify-between gap-3">
                <div className="min-w-0">
                  <dt className="text-[13px] text-ink2">{r.label}</dt>
                  <dd className="mt-1 text-sm font-bold">{r.value}</dd>
                </div>
                <Link href="/rasmiylashtirish" className="flex min-h-11 shrink-0 items-end pb-0.5 text-[13px] text-primary-d hover:underline tab:min-h-0">
                  {t("change")}
                </Link>
              </div>
            ))}
          </dl>
          <ul className="mt-5 divide-y divide-line" data-testid="review-lines">
            {(q?.lines ?? []).map((l) => {
              const p = products.data?.get(l.product_id);
              const label = l.mode === "unit" && p ? capital(unitName(p, locale)) : tcart("pack");
              return (
                <li key={`${l.product_id}:${l.mode}`} className="flex items-center gap-3.5 py-3">
                  <ProductThumb src={p?.image_url} className="size-12 rounded-[10px]" />
                  <span className="min-w-0 flex-1">
                    <span className="block truncate text-sm">{p ? productName(p, locale) : l.name}</span>
                    <span className="block text-xs text-ink2">{t("lineInfo", { mode: label, qty: l.qty })}</span>
                  </span>
                  <span className="shrink-0 text-sm font-bold">{formatPrice(l.line_total, locale)}</span>
                </li>
              );
            })}
          </ul>
        </section>

        <Checkbox checked={agree} onChange={setAgree} className="mt-4" testId="agree">
          {t.rich("agree", {
            link: (c) => (
              <Link href="/sahifa/offer" className="underline underline-offset-2">
                {c}
              </Link>
            ),
          })}
        </Checkbox>

        {qErr && (
          <ProblemCard
            className="mt-6"
            kind={qErr.code === "network_error" ? "net" : "danger"}
            title={qErr.code === "insufficient_stock" ? t("goneTitle") : errorText(te, qErr)}
            text={qErr.code === "insufficient_stock" ? t("goneText") : undefined}
            actions={
              qErr.code === "insufficient_stock"
                ? [{ label: t("refreshCart"), onClick: () => router.push("/savat"), kind: "primary" }]
                : [{ label: tc("retry"), onClick: () => quote.refetch() }]
            }
          />
        )}
        {submitErr && (
          <ProblemCard
            className="mt-6"
            testId="submit-error"
            kind={submitErr.code === "network_error" ? "net" : "danger"}
            title={
              submitErr.code === "network_error" ? t("netTitle") : submitErr.code === "insufficient_stock" ? t("goneTitle") : errorText(te, submitErr)
            }
            text={submitErr.code === "network_error" ? t("netText") : submitErr.code === "insufficient_stock" ? t("goneText") : undefined}
            actions={
              submitErr.code === "insufficient_stock"
                ? [{ label: t("refreshCart"), onClick: () => router.push("/savat"), kind: "primary" }]
                : submitErr.code === "network_error"
                  ? [{ label: tc("retry"), onClick: submit, kind: "primary" }]
                  : []
            }
          />
        )}
      </div>

      <div className="desk:sticky desk:top-6 desk:self-start">
        <SummaryBox
          rows={rows}
          total={q?.total ?? null}
          button={t("confirm")}
          onSubmit={submit}
          busy={busy}
          disabled={!q || !method || !agree || !!qErr || quote.isFetching}
          note={t("ttlNote", { minutes: settings?.reservation_ttl_minutes ?? 15 })}
          testId="pay-summary"
        />
      </div>
    </div>
  );
}
