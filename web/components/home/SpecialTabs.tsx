"use client";

import { useTranslations } from "next-intl";
import { useState } from "react";
import { Link } from "@/i18n/navigation";
import type { HomeData } from "@/lib/api/types";
import { cn } from "@/lib/cn";
import { buttonClass } from "@/components/ui/Button";
import { Icon } from "@/components/ui/Icon";
import { ProductCard } from "@/components/catalog/ProductCard";
import { Carousel } from "./Carousel";

// S01 «Maxsus toifalar»: chiplar Xitlar / Narxi tushdi / Yangi / Kun mahsuloti (GET /home → tabs),
// desktop/planshet — karusel, mobil — 2×2 to‘r va «Barchasini ko‘rish».

const KEYS = ["hits", "price_drops", "new", "product_of_day"] as const;
type Key = (typeof KEYS)[number];
const ALL_HREF: Record<Key, string> = {
  hits: "/katalog?collection=hits",
  price_drops: "/chegirmalar",
  new: "/katalog?collection=new",
  product_of_day: "/katalog?collection=hits",
};

export function SpecialTabs({ tabs }: { tabs: HomeData["tabs"] }) {
  const t = useTranslations("home");
  const keys = KEYS.filter((k) => tabs[k]?.length);
  const [active, setActive] = useState<Key>(keys[0] ?? "hits");
  if (!keys.length) return null;
  const items = tabs[active] ?? [];
  const all = active === "product_of_day" && items[0] ? `/mahsulot/${items[0].id}` : ALL_HREF[active];

  return (
    <section aria-labelledby="special" className="mt-12 desk:mt-14">
      <div className="mb-4 flex items-baseline justify-between gap-4">
        <h2 id="special" className="title-section">
          {t("special")}
        </h2>
        <Link href={all} className="hidden min-h-11 items-center gap-1 text-sm text-primary-d hover:underline tab:flex">
          {t("all")}
          <Icon name="chev-r" size={14} />
        </Link>
      </div>
      {/* Mobil: chip 34 px (tepadagi tezkor havolalar bilan bir xil), bosish maydoni 44 px — qatorda 5 px ichki joy */}
      <div
        role="tablist"
        aria-label={t("special")}
        className="no-scrollbar -mx-[var(--pad)] -mt-[5px] mb-[15px] flex gap-2 overflow-x-auto px-[var(--pad)] py-[5px] tab:mx-0 tab:mb-5 tab:mt-0 tab:px-0 tab:py-0"
      >
        {keys.map((k) => (
          <button
            key={k}
            type="button"
            role="tab"
            id={`tab-${k}`}
            aria-selected={active === k}
            aria-controls="special-panel"
            onClick={() => setActive(k)}
            className={cn(
              "tap-44 relative flex h-[34px] shrink-0 items-center whitespace-nowrap rounded-full border px-4 text-[13px] tab:h-9",
              active === k ? "border-ink bg-ink font-semibold text-white" : "border-line2 hover:border-ink3",
            )}
          >
            {t(`tab_${k}`)}
          </button>
        ))}
      </div>
      <div id="special-panel" role="tabpanel" aria-labelledby={`tab-${active}`}>
        <div className="hidden tab:block">
          <Carousel key={active} label={t(`tab_${active}`)}>
            {items.map((p) => (
              <ProductCard key={p.id} p={p} className="w-full" />
            ))}
          </Carousel>
        </div>
        <ul className="grid grid-cols-2 gap-x-3 gap-y-6 tab:hidden">
          {items.slice(0, 4).map((p) => (
            <li key={p.id} className="flex">
              <ProductCard p={p} className="w-full" />
            </li>
          ))}
        </ul>
        <Link href={all} className={buttonClass("outline", "lg", "mt-5 w-full tab:hidden")}>
          {t("seeAll")}
        </Link>
      </div>
    </section>
  );
}
