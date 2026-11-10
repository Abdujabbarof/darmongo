"use client";

import Link from "next/link";
import { useLocale, useTranslations } from "next-intl";
import { useEffect, useId, useRef, useState, type FormEvent } from "react";
import type { AdminProductList } from "@/lib/api/admin-types";
import { apiFetch, ClientApiError } from "@/lib/api/client";
import { branchLabel, parseAmount } from "@/lib/admin";
import { cn } from "@/lib/cn";
import { groupThousands, productName } from "@/lib/format";
import { Button } from "@/components/ui/Button";
import { Field } from "@/components/ui/Controls";
import { Icon } from "@/components/ui/Icon";
import { useAdmin } from "./AdminProvider";
import { adminSend, useAdminQuery, useDebounced, useErrorText } from "./hooks";
import { PageHead } from "./PageHead";
import { Alert, Card } from "./ui";

type Line = { key: number; product_id: number | null; product: string; series: string; expiry: string; packs: string; price: string };
type LineError = { line: number; error: string; message?: string; existing_expiry?: string };

// Birinchi qator kaliti doim 0 (server va brauzerda bir xil — hydration mos keladi); keyingilari — hisoblagichdan.
let seq = 0;
const emptyLine = (key = ++seq): Line => ({ key, product_id: null, product: "", series: "", expiry: "", packs: "", price: "" });

function todayISO() {
  const p = new Intl.DateTimeFormat("en-CA", { timeZone: "Asia/Tashkent", year: "numeric", month: "2-digit", day: "2-digit" }).format(new Date());
  return p; // YYYY-MM-DD
}

/** Shtrix-kod: USB skaner raqamlarni klaviatura kabi yozib, oxirida Enter yuboradi (BE-36). */
const BARCODE = /^\d{8,14}$/;

/**
 * Mahsulot tanlash: nom, xalqaro nom yoki SKU bo‘yicha qidiruv (GET /admin/products?q), ro‘yxatdan tanlanadi.
 * Shtrix-kod (8–14 raqam) + Enter — aniq kod bo‘yicha qidiriladi (GET /admin/products?barcode): topilsa mahsulot tanlanib,
 * kursor seriya maydoniga o‘tadi; topilmasa — xabar va (Super Admin uchun) shu kod bilan yangi mahsulot yaratish havolasi.
 */
function ProductPicker({ line, onPick, invalid, label }: { line: Line; onPick: (id: number | null, name: string) => void; invalid?: boolean; label: string }) {
  const t = useTranslations("admin");
  const locale = useLocale();
  const id = useId();
  const errText = useErrorText();
  const { isSuper } = useAdmin();
  const [text, setText] = useState(line.product);
  const [open, setOpen] = useState(false);
  const [hi, setHi] = useState(0);
  const [scan, setScan] = useState<{ code: string; state: "busy" | "missing" | "error"; text?: string } | null>(null);
  const blurTimer = useRef<ReturnType<typeof setTimeout> | null>(null);
  const dq = useDebounced(text.trim(), 250);
  const res = useAdminQuery<AdminProductList>(["receipt-products", dq], open && dq.length >= 2 ? `/admin/products?limit=8&q=${encodeURIComponent(dq)}` : null);
  const items = res.data?.items ?? [];
  const choose = (p: { id: number; name: string; name_ru?: string }) => {
    const name = productName(p, locale);
    setText(name);
    setOpen(false);
    setScan(null);
    onPick(p.id, name);
  };
  const pick = (i: number) => {
    const p = items[i];
    if (p) choose(p);
  };
  async function byBarcode(code: string) {
    setOpen(false);
    setScan({ code, state: "busy" });
    try {
      const r = await apiFetch<AdminProductList>(`/admin/products?limit=1&barcode=${code}`);
      const p = r.items[0];
      if (!p) {
        setScan({ code, state: "missing" });
        return;
      }
      choose(p);
      document.getElementById(`s-${line.key}`)?.focus();
    } catch (e) {
      setScan({ code, state: "error", text: errText(e) });
    }
  }
  return (
    <div className="relative">
      <label htmlFor={id} className="mb-1.5 block text-[13px] text-ink2 desk:sr-only">
        {label}
      </label>
      <input
        id={id}
        role="combobox"
        aria-expanded={open && items.length > 0}
        aria-controls={`${id}-list`}
        aria-autocomplete="list"
        aria-invalid={invalid || undefined}
        value={text}
        placeholder={t("productPickPh")}
        onChange={(e) => {
          setText(e.target.value);
          setOpen(true);
          setHi(0);
          setScan(null);
          if (line.product_id) onPick(null, e.target.value);
        }}
        onFocus={() => setOpen(true)}
        onBlur={() => {
          blurTimer.current = setTimeout(() => setOpen(false), 150);
        }}
        onKeyDown={(e) => {
          if (e.key === "Enter" && BARCODE.test(text.trim())) {
            e.preventDefault();
            void byBarcode(text.trim());
            return;
          }
          if (e.key === "Enter") e.preventDefault(); // forma yuborilib ketmasin
          if (!open || !items.length) return;
          if (e.key === "ArrowDown") {
            e.preventDefault();
            setHi((h) => Math.min(items.length - 1, h + 1));
          } else if (e.key === "ArrowUp") {
            e.preventDefault();
            setHi((h) => Math.max(0, h - 1));
          } else if (e.key === "Enter") {
            e.preventDefault();
            pick(hi);
          } else if (e.key === "Escape") setOpen(false);
        }}
        className={cn(
          "h-11 w-full rounded-xl border bg-white px-3 text-sm placeholder:text-ink3 focus:border-primary-d focus:outline-none",
          invalid ? "border-danger" : "border-line2",
          line.product_id && "font-semibold",
        )}
        data-scan-key={line.key}
        aria-describedby={scan ? `${id}-scan` : undefined}
        data-testid="line-product"
      />
      {scan && (
        <p id={`${id}-scan`} role={scan.state === "busy" ? "status" : "alert"} className={cn("mt-1.5 text-xs", scan.state === "busy" ? "text-ink2" : "text-danger")} data-testid="scan-result">
          {scan.state === "busy" ? t("scanSearching") : scan.state === "error" ? scan.text : t("scanNotFound", { code: scan.code })}
          {scan.state === "missing" &&
            (isSuper ? (
              <>
                {" "}
                <Link href={`/admin/mahsulotlar/yangi?barcode=${scan.code}`} target="_blank" className="font-semibold text-primary-d underline" data-testid="scan-create">
                  {t("scanCreate")}
                </Link>
              </>
            ) : (
              ` ${t("scanAskAdmin")}`
            ))}
        </p>
      )}
      {open && items.length > 0 && (
        <ul id={`${id}-list`} role="listbox" className="absolute left-0 right-0 top-[calc(100%+4px)] z-20 max-h-72 overflow-auto rounded-2xl bg-white p-1.5 shadow-[0_12px_40px_rgba(15,42,51,0.18)]">
          {items.map((p, i) => (
            <li
              key={p.id}
              role="option"
              aria-selected={i === hi}
              onMouseDown={(e) => e.preventDefault()}
              onClick={() => pick(i)}
              onMouseEnter={() => setHi(i)}
              className={cn("flex min-h-11 cursor-pointer items-center justify-between gap-3 rounded-xl px-3 py-2 text-sm", i === hi && "bg-neutral")}
              data-testid="line-product-option"
            >
              <span className="min-w-0">{productName(p, locale)}</span>
              <span className="shrink-0 text-xs text-ink3">{p.sku}</span>
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}

/**
 * A08 — tovar qabul qilish hujjati (POST /admin/goods-receipts). Avval barcha qatorlar tekshiriladi:
 * xato bo‘lsa hech narsa yozilmaydi, `details.lines[]` qator raqami bilan qaytadi — shu qator belgilanadi.
 */
export function ReceiptForm() {
  const t = useTranslations("admin");
  const errText = useErrorText();
  const { me, isSuper, branchId, branches } = useAdmin();
  const [branch, setBranch] = useState<number>(isSuper ? branchId : (me.branch_id ?? 0));
  const [supplier, setSupplier] = useState("");
  const [doc, setDoc] = useState("");
  const [date, setDate] = useState(todayISO);
  const [lines, setLines] = useState<Line[]>(() => [emptyLine(0)]);
  const [lineErr, setLineErr] = useState<Record<number, string>>({});
  const [err, setErr] = useState<string | null>(null);
  const [done, setDone] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const [scanTip, setScanTip] = useState(false);
  const [scanReq, setScanReq] = useState(0);
  const focusKey = useRef<number | null>(null);
  const own = branches.find((b) => b.id === (me.branch_id ?? 0));

  const upd = (key: number, patch: Partial<Line>) => {
    setLines((ls) => ls.map((l) => (l.key === key ? { ...l, ...patch } : l)));
    setLineErr((e) => {
      const i = lines.findIndex((l) => l.key === key);
      if (!(i + 1 in e)) return e;
      const n = { ...e };
      delete n[i + 1];
      return n;
    });
    setDone(null);
  };

  function lineMessage(e: LineError): string {
    if (e.error === "expired_batch") return t("lineExpired");
    if (e.error === "batch_conflict") return t("lineBatchConflict", { date: e.existing_expiry ?? "" });
    if (e.error === "not_found") return t("lineNotFound");
    return t("lineInvalid");
  }

  async function submit(ev: FormEvent) {
    ev.preventDefault();
    setErr(null);
    setDone(null);
    const local: Record<number, string> = {};
    lines.forEach((l, i) => {
      const packs = Number(l.packs);
      if (!l.product_id || !l.series.trim() || !l.expiry || !Number.isInteger(packs) || packs <= 0) local[i + 1] = t("lineIncomplete");
      else if (l.price && !(parseAmount(l.price) >= 0)) local[i + 1] = t("lineIncomplete");
    });
    if (!branch) {
      setErr(t("chooseBranch"));
      return;
    }
    if (Object.keys(local).length) {
      setLineErr(local);
      setErr(t("linesHaveErrors"));
      return;
    }
    setBusy(true);
    try {
      const r = await adminSend<{ receipt_id: number; lines: number; received_units: number }>("/admin/goods-receipts", "POST", {
        branch_id: branch,
        supplier: supplier.trim(),
        doc_number: doc.trim(),
        doc_date: date || undefined,
        lines: lines.map((l) => ({
          product_id: l.product_id,
          series: l.series.trim(),
          expiry_date: l.expiry,
          packs: Number(l.packs),
          purchase_price: l.price ? parseAmount(l.price) : 0,
        })),
      });
      setLines([emptyLine()]);
      setLineErr({});
      setSupplier("");
      setDoc("");
      setDone(t("receiptDone", { lines: r.lines, units: groupThousands(r.received_units) }));
    } catch (e) {
      if (e instanceof ClientApiError && e.code === "receipt_lines_invalid" && Array.isArray(e.details?.lines)) {
        const map: Record<number, string> = {};
        for (const x of e.details.lines as LineError[]) map[x.line] = lineMessage(x);
        setLineErr(map);
        setErr(t("linesHaveErrors"));
      } else setErr(errText(e));
    } finally {
      setBusy(false);
    }
  }

  /** «Shtrix-kod skaneri»: birinchi bo‘sh qatorning (yo‘q bo‘lsa — yangi qatorning) mahsulot maydoniga kursor qo‘yiladi. */
  function startScan() {
    const free = lines.find((l) => !l.product_id && !l.product.trim());
    const target = free ?? emptyLine();
    if (!free) setLines((ls) => [...ls, target]);
    setScanTip(true);
    focusKey.current = target.key;
    setScanReq((n) => n + 1);
  }
  // Fokus — qator DOM’ga chiqqandan keyin (yangi qator qo‘shilgan bo‘lishi mumkin)
  useEffect(() => {
    if (focusKey.current === null) return;
    (document.querySelector(`[data-scan-key="${focusKey.current}"]`) as HTMLInputElement | null)?.focus();
    focusKey.current = null;
  }, [scanReq, lines]);

  const errEntries = Object.entries(lineErr);
  const cell = "h-11 w-full rounded-xl border bg-white px-3 text-sm placeholder:text-ink3 focus:border-primary-d focus:outline-none";
  const lbl = "mb-1.5 block text-[13px] text-ink2 desk:sr-only";

  return (
    <>
      <PageHead
        title={t("nav_receipt")}
        sub={t("receiptSub")}
        actions={
          <Button type="submit" form="receipt-form" size="sm" className="tab:min-h-9" disabled={busy} data-testid="receipt-submit">
            <Icon name="check" size={16} />
            {t("receiptSubmit")}
          </Button>
        }
      />
      <form id="receipt-form" onSubmit={submit} noValidate className="flex flex-col gap-4" data-testid="receipt-form">
        <Card title={t("document")}>
          <div className="grid grid-cols-1 gap-4 px-2.5 pt-2 tab:grid-cols-2 desk:grid-cols-4">
            {isSuper ? (
              <div>
                <label htmlFor="r-branch" className="mb-1.5 block text-[13px] text-ink2">
                  {t("colBranch")}
                </label>
                <select
                  id="r-branch"
                  value={branch}
                  onChange={(e) => setBranch(Number(e.target.value))}
                  className="h-12 w-full rounded-[14px] border border-line2 bg-white px-4 text-[15px] focus:border-primary-d focus:outline-none"
                  data-testid="receipt-branch"
                >
                  <option value={0}>{t("chooseBranch")}</option>
                  {branches
                    .filter((b) => b.status !== "archived")
                    .map((b) => (
                      <option key={b.id} value={b.id}>
                        {branchLabel(b.code, b.name)}
                      </option>
                    ))}
                </select>
              </div>
            ) : (
              <Field label={t("colBranch")} value={own ? branchLabel(own.code, own.name) : ""} disabled />
            )}
            <Field label={t("supplier")} value={supplier} onChange={(e) => setSupplier(e.target.value)} placeholder={t("supplierPh")} data-testid="receipt-supplier" />
            <Field label={t("docNumber")} value={doc} onChange={(e) => setDoc(e.target.value)} data-testid="receipt-doc" />
            <Field label={t("colDate")} type="date" value={date} onChange={(e) => setDate(e.target.value)} />
          </div>
        </Card>

        <Card title={t("lines")} link={t("linesN", { count: lines.length })}>
          <div className="px-2.5 pt-1">
            <div className="hidden h-[42px] grid-cols-[minmax(0,3fr)_minmax(0,1.3fr)_minmax(0,1.5fr)_minmax(0,1fr)_minmax(0,1.2fr)_44px] items-center gap-3 rounded-xl bg-neutral px-3 text-xs font-semibold text-ink2 desk:grid" aria-hidden>
              <span>{t("colProduct")}</span>
              <span>{t("colSeries")}</span>
              <span>{t("colExpiry")}</span>
              <span className="text-right">{t("colPacks")}</span>
              <span className="text-right">{t("colPurchase")}</span>
              <span />
            </div>
            <ol className="flex flex-col" data-testid="receipt-lines">
              {lines.map((l, i) => {
                const e = lineErr[i + 1];
                return (
                  <li key={l.key} className={cn("border-b border-line py-3", e && "bg-danger-t/40")} data-testid="receipt-line">
                    <div className="grid grid-cols-2 gap-3 desk:grid-cols-[minmax(0,3fr)_minmax(0,1.3fr)_minmax(0,1.5fr)_minmax(0,1fr)_minmax(0,1.2fr)_44px] desk:items-center desk:px-3">
                      <div className="col-span-2 desk:col-span-1">
                        <ProductPicker line={l} invalid={!!e && !l.product_id} label={`${i + 1}. ${t("colProduct")}`} onPick={(id, name) => upd(l.key, { product_id: id, product: name })} />
                      </div>
                      <div>
                        <label className={lbl} htmlFor={`s-${l.key}`}>
                          {t("colSeries")}
                        </label>
                        <input id={`s-${l.key}`} value={l.series} onChange={(ev) => upd(l.key, { series: ev.target.value.toUpperCase() })} className={cn(cell, "border-line2")} data-testid="line-series" />
                      </div>
                      <div>
                        <label className={lbl} htmlFor={`e-${l.key}`}>
                          {t("colExpiry")}
                        </label>
                        <input
                          id={`e-${l.key}`}
                          type="date"
                          value={l.expiry}
                          onChange={(ev) => upd(l.key, { expiry: ev.target.value })}
                          aria-invalid={!!e || undefined}
                          className={cn(cell, e ? "border-danger text-danger" : "border-line2")}
                          data-testid="line-expiry"
                        />
                      </div>
                      <div>
                        <label className={lbl} htmlFor={`p-${l.key}`}>
                          {t("colPacks")}
                        </label>
                        <input id={`p-${l.key}`} inputMode="numeric" value={l.packs} onChange={(ev) => upd(l.key, { packs: ev.target.value.replace(/\D/g, "") })} className={cn(cell, "border-line2 desk:text-right")} data-testid="line-packs" />
                      </div>
                      <div>
                        <label className={lbl} htmlFor={`c-${l.key}`}>
                          {t("colPurchase")}
                        </label>
                        <input id={`c-${l.key}`} inputMode="numeric" value={l.price} onChange={(ev) => upd(l.key, { price: ev.target.value.replace(/[^\d\s]/g, "") })} className={cn(cell, "border-line2 desk:text-right")} data-testid="line-price" />
                      </div>
                      <div className="col-span-2 flex justify-end desk:col-span-1">
                        <button
                          type="button"
                          onClick={() => {
                            setLines((ls) => (ls.length > 1 ? ls.filter((x) => x.key !== l.key) : [emptyLine()]));
                            setLineErr({});
                          }}
                          aria-label={t("lineRemove", { n: i + 1 })}
                          className="flex size-11 items-center justify-center rounded-full text-ink2 hover:bg-danger-t hover:text-danger"
                        >
                          <Icon name="trash" size={18} />
                        </button>
                      </div>
                    </div>
                    {e && (
                      <p className="mt-2 text-xs font-medium text-danger desk:px-3" data-testid="line-error">
                        {t("lineN", { n: i + 1 })}: {e}
                      </p>
                    )}
                  </li>
                );
              })}
            </ol>
            {err && (
              <div className="mt-4">
                <Alert testId="receipt-error">
                  <p className="font-medium">{err}</p>
                  {errEntries.length > 0 && (
                    <ul className="mt-1">
                      {errEntries.map(([n, m]) => (
                        <li key={n}>
                          {t("lineN", { n })}: {m}
                        </li>
                      ))}
                    </ul>
                  )}
                </Alert>
              </div>
            )}
            {done && (
              <p role="status" className="mt-4 rounded-[14px] bg-soft px-4 py-3 text-[13px] font-semibold text-primary-d" data-testid="receipt-done">
                {done}
              </p>
            )}
            <div className="mt-4 flex flex-wrap gap-2.5">
              <Button kind="outline" onClick={() => setLines((ls) => [...ls, emptyLine()])} data-testid="line-add">
                <Icon name="plus" size={16} />
                {t("lineAdd")}
              </Button>
              <Button kind="outline" onClick={startScan} aria-describedby={scanTip ? "scan-tip" : undefined} data-testid="scan-start">
                {t("scanButton")}
              </Button>
            </div>
            {scanTip && (
              <p id="scan-tip" role="status" className="mt-2 text-xs text-ink2" data-testid="scan-tip">
                {t("scanTip")}
              </p>
            )}
          </div>
        </Card>
      </form>
    </>
  );
}
