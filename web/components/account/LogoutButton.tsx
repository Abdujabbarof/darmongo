"use client";

import { useLocale, useTranslations } from "next-intl";
import { useState } from "react";
import { cn } from "@/lib/cn";
import { Icon } from "@/components/ui/Icon";

/** Chiqish: BFF /api/auth/logout (httpOnly cookie o‘chiriladi) → bosh sahifa to‘liq yuklanadi. */
export function useLogout() {
  const locale = useLocale();
  const [busy, setBusy] = useState(false);
  async function logout() {
    setBusy(true);
    try {
      await fetch("/api/auth/logout", { method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify({ scope: "customer" }) });
    } finally {
      window.location.assign(locale === "ru" ? "/ru" : "/");
    }
  }
  return { logout, busy };
}

export function LogoutButton({ variant, className }: { variant: "menu" | "row" | "button"; className?: string }) {
  const t = useTranslations("account");
  const { logout, busy } = useLogout();
  const label = variant === "button" ? t("logoutFull") : t("logout");
  return (
    <button
      type="button"
      onClick={logout}
      disabled={busy}
      data-testid="logout"
      className={cn(
        "flex items-center text-danger disabled:opacity-50",
        variant === "menu" && "min-h-11 w-full gap-3 rounded-[14px] pl-[17px] text-sm hover:bg-white/60",
        variant === "row" && "min-h-[52px] w-full gap-3.5 px-1.5 text-[15px]",
        variant === "button" && "min-h-11 justify-center gap-2 rounded-full bg-danger-t px-6 text-[15px] font-bold hover:bg-[#fbdede] tab:min-h-12 tab:w-60",
        className,
      )}
    >
      <Icon name="logout" size={18} />
      {label}
    </button>
  );
}
