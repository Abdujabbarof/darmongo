import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { buttonClass } from "@/components/ui/Button";
import { NotFoundSearch } from "./not-found-search";

// S39 — sahifa topilmadi.
export const metadata: Metadata = { title: "404", robots: { index: false } };

const POPULAR = ["Paratsetamol", "Ibuprofen", "Vitamin D3", "Omeprazol"];

export default async function NotFound() {
  const t = await getTranslations("notFound");
  return (
    <div className="container-dg flex flex-col items-center pb-16 pt-12 text-center tab:pt-20">
      <div className="relative flex h-[100px] items-center justify-center tab:h-[130px]" aria-hidden>
        <span className="text-[88px] font-extrabold leading-none tracking-[-0.024em] text-soft tab:text-[120px]">404</span>
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img src="/brand/mark.svg" alt="" width={72} height={38} className="absolute" />
      </div>
      <h1 className="mt-4 text-2xl font-extrabold tracking-[-0.024em] tab:text-[30px]">{t("title")}</h1>
      <p className="mt-3 text-[15px] text-ink2">{t("text")}</p>
      <div className="mt-6 w-full max-w-[560px]">
        <NotFoundSearch placeholder={t("searchPh")} />
        <div className="mt-5 grid grid-cols-2 gap-3">
          <Link href="/" className={buttonClass("primary", "lg", "h-12")}>
            {t("home")}
          </Link>
          <Link href="/katalog" className={buttonClass("outline", "lg", "h-12")}>
            {t("catalog")}
          </Link>
        </div>
      </div>
      <p className="mt-10 text-[13px] font-semibold text-ink3">{t("popular")}</p>
      <ul className="mt-3 flex flex-wrap justify-center gap-2">
        {POPULAR.map((q) => (
          <li key={q}>
            <Link href={`/qidiruv?q=${encodeURIComponent(q)}`} className="flex h-[34px] items-center rounded-full border border-line2 px-[15px] text-[13px] hover:border-ink3">
              {q}
            </Link>
          </li>
        ))}
      </ul>
    </div>
  );
}
