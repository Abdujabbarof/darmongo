import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { accountApi, requireMe } from "@/lib/account-server";
import type { Receipt } from "@/lib/api/types";
import { formatDate, formatPrice, shortBranchName } from "@/lib/format";
import { AccountFrame } from "@/components/account/AccountFrame";
import { EmptyState } from "@/components/catalog/States";
import { buttonClass } from "@/components/ui/Button";

// S27 — Elektron cheklar: GET /me/receipts. `fiscal_url` kassa dasturi ulangach keladi — hozircha «Tez orada».
type P = { params: Promise<{ locale: string }>; searchParams: Promise<{ page?: string }> };
const LIMIT = 20;

export async function generateMetadata({ params }: P): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "account" });
  return { title: t("receipts"), robots: { index: false, follow: false } };
}

export default async function ReceiptsPage({ params, searchParams }: P) {
  const { locale } = await params;
  setRequestLocale(locale);
  const page = Math.max(1, Number.parseInt((await searchParams).page ?? "1", 10) || 1);
  const here = "/profil/cheklar";
  const me = await requireMe(locale, here);
  const [t, data] = await Promise.all([
    getTranslations("account"),
    accountApi<{ items: Receipt[]; note?: string }>(`/me/receipts?limit=${LIMIT}&offset=${(page - 1) * LIMIT}`, locale, here),
  ]);
  const items = data?.items ?? [];
  const pending = items.some((r) => !r.fiscal_url);

  const open = (r: Receipt, cls: string) =>
    r.fiscal_url ? (
      <a href={r.fiscal_url} target="_blank" rel="noopener noreferrer" className={`font-semibold text-primary-d hover:underline ${cls}`}>
        {t("openReceipt")}
      </a>
    ) : (
      <span className={`text-ink3 ${cls}`} data-testid="receipt-soon">
        {t("receiptSoon")}
      </span>
    );

  return (
    <AccountFrame me={me} active="receipts" title={t("receipts")} note={page === 1 && items.length > 0 && items.length < LIMIT ? t("receiptCount", { count: items.length }) : undefined} testId="s27">
      {items.length === 0 ? (
        <EmptyState
          kind="doc"
          title={t("noReceipts")}
          text={t("noReceiptsText")}
          action={
            <Link href="/profil/buyurtmalar" className={buttonClass("outline")}>
              {t("orders")}
            </Link>
          }
        />
      ) : (
        <>
          <table className="w-full text-sm max-tab:hidden" data-testid="receipts-table">
            <thead>
              <tr className="bg-neutral text-left text-[13px] font-semibold text-ink2">
                <th scope="col" className="rounded-l-xl py-3.5 pl-5 font-semibold">
                  {t("colDate")}
                </th>
                <th scope="col" className="font-semibold">
                  {t("colOrder")}
                </th>
                <th scope="col" className="font-semibold">
                  {t("colBranch")}
                </th>
                <th scope="col" className="font-semibold">
                  {t("colSum")}
                </th>
                <th scope="col" className="rounded-r-xl pr-5">
                  <span className="sr-only">{t("openReceipt")}</span>
                </th>
              </tr>
            </thead>
            <tbody>
              {items.map((r) => (
                <tr key={r.order_id} className="border-b border-line">
                  <td className="py-4 pl-5">{formatDate(r.date, locale, { year: true })}</td>
                  <td>
                    <Link href={`/profil/buyurtmalar/${r.order_id}`} className="hover:text-primary-d">
                      {r.order_number}
                    </Link>
                  </td>
                  <td>{shortBranchName(r.branch_name)}</td>
                  <td className="font-semibold">{formatPrice(r.total, locale)}</td>
                  <td className="pr-5 text-right">{open(r, "")}</td>
                </tr>
              ))}
            </tbody>
          </table>
          <ul className="flex flex-col gap-3 tab:hidden">
            {items.map((r) => (
              <li key={r.order_id} className="rounded-[18px] border border-line p-[18px]">
                <p className="flex justify-between gap-3 text-[15px] font-semibold">
                  <Link href={`/profil/buyurtmalar/${r.order_id}`}>№ {r.order_number}</Link>
                  <span>{formatPrice(r.total, locale)}</span>
                </p>
                <p className="mt-1.5 text-[13px] text-ink2">
                  {formatDate(r.date, locale, { year: true })}, {shortBranchName(r.branch_name)}
                </p>
                <p className="mt-1.5 text-[13px]">{open(r, "inline-flex min-h-11 items-center")}</p>
              </li>
            ))}
          </ul>
          <p className="mt-4 text-xs text-ink3">{pending ? t("receiptPendingNote") : t("receiptNote")}</p>
          {(items.length === LIMIT || page > 1) && (
            <div className="mt-6 flex justify-center gap-3">
              {page > 1 && (
                <Link href={`/profil/cheklar${page > 2 ? `?page=${page - 1}` : ""}`} className={buttonClass("outline", "md", "w-40")}>
                  {t("prev")}
                </Link>
              )}
              {items.length === LIMIT && (
                <Link href={`/profil/cheklar?page=${page + 1}`} className={buttonClass("outline", "md", "w-40")}>
                  {t("next")}
                </Link>
              )}
            </div>
          )}
        </>
      )}
    </AccountFrame>
  );
}
