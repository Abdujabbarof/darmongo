"use client";

import { useLocale, useTranslations } from "next-intl";
import { useSearchParams } from "next/navigation";
import { useTransition } from "react";
import { usePathname, useRouter } from "@/i18n/navigation";
import { apiFetch } from "@/lib/api/client";
import { cn } from "@/lib/cn";
import { useSite } from "./SiteProvider";

/** Joriy sahifani boshqa tilda ochadi (URL prefiksi + NEXT_LOCALE cookie); kirgan mijozning tili PATCH /me bilan saqlanadi. */
export function useSwitchLocale() {
  const router = useRouter();
  const pathname = usePathname();
  const search = useSearchParams();
  const { loggedIn } = useSite();
  const [pending, start] = useTransition();
  const switchTo = (locale: "uz" | "ru") => {
    if (loggedIn) apiFetch("/me", { method: "PATCH", json: { lang: locale } }).catch(() => undefined);
    const qs = search.toString();
    start(() => router.replace(qs ? `${pathname}?${qs}` : pathname, { locale, scroll: false }));
  };
  return { switchTo, pending };
}

/** Ixcham almashtirgich (filial panelida): «O‘z | Ру». */
export function LangSwitch({ className }: { className?: string }) {
  const locale = useLocale();
  const t = useTranslations("lang");
  const { switchTo } = useSwitchLocale();
  return (
    <div role="group" aria-label={t("label")} className={cn("flex h-[26px] items-center rounded-full bg-white p-[3px]", className)}>
      {(["uz", "ru"] as const).map((l) => (
        <button
          key={l}
          type="button"
          lang={l}
          aria-pressed={locale === l}
          aria-label={l === "uz" ? t("uzFull") : t("ruFull")}
          onClick={() => locale !== l && switchTo(l)}
          className={cn(
            "relative h-5 w-[38px] rounded-full text-[11px] font-semibold leading-5 transition-colors",
            "before:absolute before:-inset-x-1 before:-inset-y-3 before:content-['']",
            locale === l ? "bg-ink text-white" : "text-ink2 hover:text-ink",
          )}
        >
          {l === "uz" ? t("uz") : t("ru")}
        </button>
      ))}
    </div>
  );
}

/** Katta segment (M1 mobil menyusi va sozlamalar): «O‘zbekcha | Русский». */
export function LangSegment({ className }: { className?: string }) {
  const locale = useLocale();
  const t = useTranslations("lang");
  const { switchTo } = useSwitchLocale();
  return (
    <div role="group" aria-label={t("label")} className={cn("flex h-11 w-full max-w-[300px] gap-1 rounded-full border border-line bg-neutral p-1", className)}>
      {(["uz", "ru"] as const).map((l) => (
        <button
          key={l}
          type="button"
          lang={l}
          aria-pressed={locale === l}
          onClick={() => locale !== l && switchTo(l)}
          className={cn(
            "flex-1 rounded-full text-[13px] transition-colors",
            locale === l ? "border border-line2 bg-white font-bold text-ink" : "text-ink2",
          )}
        >
          {l === "uz" ? t("uzFull") : t("ruFull")}
        </button>
      ))}
    </div>
  );
}
