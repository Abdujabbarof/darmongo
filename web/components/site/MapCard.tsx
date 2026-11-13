"use client";

import { useTranslations } from "next-intl";
import { cn } from "@/lib/cn";
import { Icon } from "@/components/ui/Icon";

// Xaritadagi belgi bosilganda filial kartasi (S14 dizayn izohi: «Pin bosilganda filial kartasi ochiladi»; mobil — «Xarita» tabida
// pastda tanlangan filial kartasi). S28 da ham xuddi shunday (foydalanuvchi talabi, jurnal §28).
// Karta — ro‘yxat qatorining o‘zi: desktop’da xarita ustida (pastda, mualliflik qatori ochiq qoladi), planshet va mobilda xarita ostida.
// Desktop va planshetda faqat belgi bosilganda (`open`, × bilan yopiladi); mobil «Xarita» tabida doim — faol belgi filiali, u bo‘lmasa izoh.

/** Karta joylashuvi: ota blok (xarita o‘rami) `relative` bo‘lsin. */
export function mapCardClass(open: boolean) {
  return cn(
    "mt-3 desk:absolute desk:inset-x-3 desk:bottom-7 desk:z-[1] desk:mx-auto desk:mt-0 desk:max-w-[460px] desk:shadow-[0_12px_40px_rgba(15,42,51,0.18)]",
    !open && "tab:hidden",
  );
}

/** × — kartani yopish (desktop va planshet; mobilda karta doim ko‘rinadi). Qator sarlavhasi oxirida, balandligini oshirmaydi. */
export function MapCardClose({ onClose }: { onClose: () => void }) {
  const t = useTranslations("common");
  return (
    <button
      type="button"
      onClick={onClose}
      aria-label={t("close")}
      className="relative z-[1] -my-2.5 -mr-2.5 grid size-11 shrink-0 place-items-center rounded-full text-ink2 hover:bg-neutral hover:text-ink max-tab:hidden"
      data-testid="map-card-close"
    >
      <Icon name="close" size={18} />
    </button>
  );
}

/** Mobil «Xarita» tabi: faol belgi yo‘q bo‘lsa — kartaning o‘rnida izoh. */
export function MapHint() {
  const t = useTranslations("common");
  return (
    <p className="mt-3 rounded-[18px] bg-neutral p-4 text-center text-[13px] text-ink2 tab:hidden" data-testid="map-hint">
      {t("mapPinHint")}
    </p>
  );
}
