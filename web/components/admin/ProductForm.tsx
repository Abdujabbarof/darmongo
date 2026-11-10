"use client";

import { useRouter } from "next/navigation";
import { useLocale, useTranslations } from "next-intl";
import { useState, type FormEvent } from "react";
import type { AdminProduct, AdminProductDetail } from "@/lib/api/admin-types";
import { ClientApiError } from "@/lib/api/client";
import { parseAmount } from "@/lib/admin";
import { catName, formatDate, formatPrice, groupThousands } from "@/lib/format";
import { Button } from "@/components/ui/Button";
import { Checkbox, Field } from "@/components/ui/Controls";
import { Toggle } from "@/components/account/Settings";
import { adminSend, useActorLabel, useErrorText } from "./hooks";
import { PageHead } from "./PageHead";
import { useCategories } from "./Products";
import { Alert, Card, Table, Td, Th } from "./ui";

type Form = {
  sku: string;
  barcode: string;
  name: string;
  name_ru: string;
  inn: string;
  category_id: string;
  manufacturer: string;
  form: string;
  units_per_pack: string;
  pack_price: string;
  partial_sale_allowed: boolean;
  is_rx: boolean;
  cold_chain: boolean;
  active: boolean;
};

function fromProduct(p?: AdminProduct, barcode = ""): Form {
  return {
    sku: p?.sku ?? "",
    barcode: p?.barcode ?? barcode,
    name: p?.name ?? "",
    name_ru: p?.name_ru ?? "",
    inn: p?.inn ?? "",
    category_id: p ? String(p.category_id) : "",
    manufacturer: p?.manufacturer ?? "",
    form: p?.form ?? "",
    units_per_pack: String(p?.units_per_pack ?? 1),
    pack_price: p ? groupThousands(p.pack_price) : "",
    partial_sale_allowed: p?.partial_sale_allowed ?? false,
    is_rx: p?.is_rx ?? false,
    cold_chain: p?.cold_chain ?? false,
    active: p?.active ?? true,
  };
}

/** Blister narxi — backend `unitPrice` bilan bir xil: yuqoriga, 100 so‘mgacha. */
function unitPrice(pack: number, upp: number) {
  return upp <= 1 ? pack : Math.ceil(pack / upp / 100) * 100;
}

/**
 * A04 — mahsulot kartasi (POST /admin/products, PATCH /admin/products/{id}).
 * Narx ±30% dan ko‘p o‘zgarsa — ogohlantirish va «O‘zgarishni tasdiqlayman» belgisi (confirm_large_change), sabab — price_change_reason.
 */
export function ProductForm({ detail, created, barcode }: { detail?: AdminProductDetail; created?: boolean; barcode?: string }) {
  const t = useTranslations("admin");
  const locale = useLocale();
  const router = useRouter();
  const errText = useErrorText();
  const cats = useCategories();
  const actor = useActorLabel();
  const p = detail?.product;
  const [f, setF] = useState<Form>(() => fromProduct(p, barcode));
  const [confirm, setConfirm] = useState(false);
  const [reason, setReason] = useState("");
  const [errors, setErrors] = useState<Partial<Record<keyof Form | "confirm", string>>>({});
  const [msg, setMsg] = useState<{ ok: boolean; text: string } | null>(created ? { ok: true, text: t("productCreated") } : null);
  const [busy, setBusy] = useState(false);
  // Oxirgi saqlangan holat (server javobi) — sahifa yangilanguncha ham farq shu bilan hisoblanadi
  const [saved, setSaved] = useState<AdminProduct | undefined>(undefined);
  const set = <K extends keyof Form>(k: K, v: Form[K]) => {
    setF((s) => ({ ...s, [k]: v }));
    setErrors((e) => ({ ...e, [k]: undefined }));
    setMsg(null);
  };

  const price = parseAmount(f.pack_price);
  const upp = Number(f.units_per_pack);
  const limit = detail?.large_change_percent ?? 30;
  const change = p && Number.isFinite(price) && price > 0 && price !== p.pack_price ? ((price - p.pack_price) / p.pack_price) * 100 : 0;
  const large = Math.abs(change) > limit;
  const pct = Math.abs(change).toFixed(1).replace(".", ",");

  function validate(): boolean {
    const e: typeof errors = {};
    if (!f.name.trim()) e.name = t("required");
    if (!f.category_id) e.category_id = t("required");
    if (!Number.isInteger(price) || price <= 0) e.pack_price = t("pricePositive");
    if (!Number.isInteger(upp) || upp < 1) e.units_per_pack = t("uppInvalid");
    if (f.barcode && !/^\d{8,14}$/.test(f.barcode)) e.barcode = t("barcodeInvalid");
    else if (f.partial_sale_allowed && upp < 2) e.units_per_pack = t("uppPartial");
    if (large && !confirm) e.confirm = t("confirmRequired");
    setErrors(e);
    return Object.keys(e).length === 0;
  }

  async function submit(ev: FormEvent) {
    ev.preventDefault();
    setMsg(null);
    if (!validate()) return;
    setBusy(true);
    const body: Record<string, unknown> = {
      name: f.name.trim(),
      name_ru: f.name_ru.trim(),
      inn: f.inn.trim(),
      category_id: Number(f.category_id),
      manufacturer: f.manufacturer.trim(),
      form: f.form.trim(),
      pack_price: price,
      partial_sale_allowed: f.partial_sale_allowed,
      is_rx: f.is_rx,
      cold_chain: f.cold_chain,
      barcode: f.barcode,
    };
    try {
      if (!p) {
        if (f.sku.trim()) body.sku = f.sku.trim();
        body.units_per_pack = upp;
        const created = await adminSend<AdminProduct>("/admin/products", "POST", body);
        router.push(`/admin/mahsulotlar/${created.id}?created=1`);
        return;
      }
      if (upp !== (saved ?? p).units_per_pack) body.units_per_pack = upp;
      body.active = f.active;
      // Faqat o‘zgargan maydonlar yuboriladi — audit jurnalida aynan nima o‘zgargani ko‘rinadi
      const o = saved ?? p;
      const orig: Record<string, unknown> = {
        name: o.name,
        name_ru: o.name_ru ?? "",
        inn: o.inn ?? "",
        category_id: o.category_id,
        manufacturer: o.manufacturer ?? "",
        form: o.form ?? "",
        pack_price: o.pack_price,
        partial_sale_allowed: o.partial_sale_allowed,
        is_rx: o.is_rx,
        cold_chain: o.cold_chain,
        barcode: o.barcode ?? "",
        active: o.active,
      };
      for (const k of Object.keys(orig)) if (body[k] === orig[k]) delete body[k];
      if (Object.keys(body).length === 0) {
        setMsg({ ok: true, text: t("noChanges") });
        return;
      }
      if ("pack_price" in body) {
        body.price_change_reason = reason.trim();
        if (large) body.confirm_large_change = true;
      }
      setSaved(await adminSend<AdminProduct>(`/admin/products/${p.id}`, "PATCH", body));
      setConfirm(false);
      setReason("");
      setMsg({ ok: true, text: t("saved") });
      router.refresh();
    } catch (e) {
      if (e instanceof ClientApiError && e.code === "approval_required") setErrors({ confirm: t("confirmRequired") });
      else if (e instanceof ClientApiError && e.code === "barcode_taken") setErrors({ barcode: t("err_barcode_taken") });
      else setMsg({ ok: false, text: errText(e) });
    } finally {
      setBusy(false);
    }
  }

  const title = p ? p.name : t("productNew");
  const sub = p ? t("productSub", { sku: p.sku, date: formatDate(detail!.updated_at, locale, { year: true }) }) : t("productNewSub");
  const toggles: { k: "partial_sale_allowed" | "is_rx" | "cold_chain" | "active"; label: string; sub: string }[] = [
    { k: "partial_sale_allowed", label: t("tgPartial"), sub: t("tgPartialSub") },
    { k: "is_rx", label: t("tgRx"), sub: t("tgRxSub") },
    { k: "cold_chain", label: t("tgCold"), sub: t("tgColdSub") },
    ...(p ? [{ k: "active" as const, label: t("tgActive"), sub: t("tgActiveSub") }] : []),
  ];

  return (
    <>
      <PageHead
        title={title}
        sub={sub}
        back={{ href: "/admin/mahsulotlar", label: t("nav_products") }}
        actions={
          <Button type="submit" form="product-form" size="sm" className="tab:min-h-9" disabled={busy} data-testid="product-save">
            {t("save")}
          </Button>
        }
      />
      <form id="product-form" onSubmit={submit} noValidate className="grid grid-cols-1 gap-4 desk:grid-cols-[minmax(0,60fr)_minmax(0,40fr)]" data-testid="product-form">
        <Card title={t("mainInfo")}>
          <div className="grid grid-cols-1 gap-x-4 gap-y-[18px] px-2.5 pt-2 tab:grid-cols-2">
            <Field label={t("fName")} value={f.name} onChange={(e) => set("name", e.target.value)} error={errors.name} data-testid="f-name" />
            <Field label={t("fNameRu")} value={f.name_ru} onChange={(e) => set("name_ru", e.target.value)} lang="ru" data-testid="f-name-ru" />
            <Field label={t("fInn")} value={f.inn} onChange={(e) => set("inn", e.target.value)} />
            <div>
              <label htmlFor="f-category" className="mb-1.5 block text-[13px] text-ink2">
                {t("category")}
              </label>
              <select
                id="f-category"
                value={f.category_id}
                onChange={(e) => set("category_id", e.target.value)}
                aria-invalid={!!errors.category_id || undefined}
                className="h-12 w-full rounded-[14px] border border-line2 bg-white px-4 text-[15px] focus:border-primary-d focus:outline-none aria-invalid:border-danger"
                data-testid="f-category"
              >
                <option value="">{t("choose")}</option>
                {cats.map((c) => (
                  <option key={c.id} value={c.id}>
                    {" ".repeat(c.depth)}
                    {catName(c, locale)}
                  </option>
                ))}
              </select>
              {errors.category_id && <p className="mt-1.5 text-xs text-danger">{errors.category_id}</p>}
            </div>
            <Field label={t("fManufacturer")} value={f.manufacturer} onChange={(e) => set("manufacturer", e.target.value)} />
            <Field label={t("fForm")} value={f.form} onChange={(e) => set("form", e.target.value)} />
            <Field
              label={t("fUpp")}
              inputMode="numeric"
              value={f.units_per_pack}
              onChange={(e) => set("units_per_pack", e.target.value.replace(/\D/g, ""))}
              error={errors.units_per_pack}
              hint={t("fUppHint")}
              data-testid="f-upp"
            />
            <Field
              label={t("fBarcode")}
              inputMode="numeric"
              autoComplete="off"
              value={f.barcode}
              onChange={(e) => set("barcode", e.target.value.replace(/\D/g, "").slice(0, 14))}
              // USB skaner kod oxirida Enter yuboradi — forma yuborilib ketmasin
              onKeyDown={(e) => e.key === "Enter" && e.preventDefault()}
              error={errors.barcode}
              hint={t("fBarcodeHint")}
              data-testid="f-barcode"
            />
            {!p && <Field label={t("fSku")} value={f.sku} onChange={(e) => set("sku", e.target.value)} hint={t("fSkuHint")} />}
          </div>
          <div className="mt-5 grid grid-cols-1 gap-x-4 gap-y-2 px-2.5 tab:grid-cols-2">
            {toggles.map((x) => (
              <div key={x.k} className="flex items-start justify-between gap-3">
                <div className="min-w-0 pt-2">
                  <p className="text-sm font-semibold">{x.label}</p>
                  <p id={`tg-${x.k}`} className="mt-0.5 text-xs leading-4 text-ink2">
                    {x.sub}
                  </p>
                </div>
                <Toggle on={f[x.k]} onChange={(v) => set(x.k, v)} label={x.label} describedBy={`tg-${x.k}`} testId={`tg-${x.k}`} />
              </div>
            ))}
          </div>
        </Card>

        <Card title={t("price")} className="self-start">
          <div className="flex flex-col gap-3 px-2.5 pt-2">
            <Field
              label={t("fPackPrice")}
              inputMode="numeric"
              value={f.pack_price}
              onChange={(e) => {
                set("pack_price", e.target.value.replace(/[^\d\s]/g, ""));
                setConfirm(false);
                setErrors((x) => ({ ...x, confirm: undefined }));
              }}
              onBlur={() => Number.isFinite(price) && price > 0 && set("pack_price", groupThousands(price))}
              error={errors.pack_price}
              data-testid="f-price"
            />
            {large && p && (
              <>
                <Alert testId="price-warning">
                  {t(change > 0 ? "priceUp" : "priceDown", { pct, from: groupThousands(p.pack_price), to: groupThousands(price), limit })}
                </Alert>
                <Checkbox
                  checked={confirm}
                  onChange={(v) => {
                    setConfirm(v);
                    setErrors((x) => ({ ...x, confirm: undefined }));
                  }}
                  testId="price-confirm"
                  aria-invalid={!!errors.confirm || undefined}
                  className="text-ink2"
                >
                  {t("priceConfirm")}
                </Checkbox>
                {errors.confirm && (
                  <p role="alert" className="-mt-2 text-xs text-danger" data-testid="confirm-error">
                    {errors.confirm}
                  </p>
                )}
              </>
            )}
            {p && price !== p.pack_price && Number.isFinite(price) && (
              <Field label={t("reason")} value={reason} onChange={(e) => setReason(e.target.value)} placeholder={t("reasonPh")} data-testid="f-reason" />
            )}
            {Number.isFinite(price) && price > 0 && upp > 1 && (
              <p className="text-[13px] font-medium text-primary-d">{t("unitAuto", { price: formatPrice(unitPrice(price, upp), locale) })}</p>
            )}
            {msg && (
              <p role={msg.ok ? "status" : "alert"} className={msg.ok ? "text-[13px] font-semibold text-primary-d" : "rounded-[14px] bg-danger-t px-4 py-3 text-[13px] text-danger"} data-testid="product-msg">
                {msg.text}
              </p>
            )}
          </div>
          {p && (
            <div className="mt-5 border-t border-line pt-5">
              <h3 className="px-2.5 text-[15px] font-semibold">{t("priceHistory")}</h3>
              {detail!.price_history.length === 0 ? (
                <p className="px-2.5 pt-3 text-[13px] text-ink2">{t("priceHistoryEmpty")}</p>
              ) : (
                <Table className="mt-3" testId="price-history">
                  <thead>
                    <tr>
                      <Th>{t("colDate")}</Th>
                      <Th align="right">{t("price")}</Th>
                      <Th>{t("colWho")}</Th>
                    </tr>
                  </thead>
                  <tbody>
                    {detail!.price_history.map((h) => (
                      <tr key={h.changed_at}>
                        <Td className="h-11 whitespace-nowrap" title={h.reason || undefined}>
                          {formatDate(h.changed_at, locale, { year: true })}
                        </Td>
                        <Td className="h-11 whitespace-nowrap" align="right">
                          <span className="text-ink3 line-through">{groupThousands(h.old_price)}</span> <b>{groupThousands(h.new_price)}</b>
                        </Td>
                        <Td className="h-11">{actor(h.changed_by)}</Td>
                      </tr>
                    ))}
                  </tbody>
                </Table>
              )}
            </div>
          )}
        </Card>
      </form>
    </>
  );
}
