"use client";

import Link from "next/link";
import { useTranslations } from "next-intl";
import { useEffect, useRef, useState, type ReactNode } from "react";
import { ADMIN_LOGIN, branchLabel } from "@/lib/admin";
import { cn } from "@/lib/cn";
import { Icon } from "@/components/ui/Icon";
import { useAdmin } from "./AdminProvider";
import { useNewOrders } from "./AdminShell";

/** Filial tanlovi: Super Admin — ro‘yxat (0 = barcha filiallar), filial xodimi — faqat o‘z filiali (o‘zgartirib bo‘lmaydi). */
function BranchChip() {
  const t = useTranslations("admin");
  const { isSuper, branches, branchId, setBranchId } = useAdmin();
  const chip = "flex h-11 max-w-full items-center rounded-full border-[1.2px] border-line2 bg-white text-[13px] font-semibold tab:h-9";
  if (!isSuper) {
    const b = branches.find((x) => x.id === branchId);
    return (
      <span className={cn(chip, "px-4 max-tab:flex-1")} data-testid="branch-chip">
        <span className="truncate">{b ? branchLabel(b.code, b.name) : "—"}</span>
      </span>
    );
  }
  return (
    <label className={cn(chip, "relative min-w-0 max-tab:flex-1")}>
      <span className="sr-only">{t("branchFilter")}</span>
      <select
        value={branchId}
        onChange={(e) => setBranchId(Number(e.target.value))}
        className="h-full w-full min-w-0 tab:max-w-[220px] cursor-pointer appearance-none truncate rounded-full bg-transparent pl-4 pr-9 outline-none focus-visible:outline-2 focus-visible:outline-primary-d"
        data-testid="branch-chip"
      >
        <option value={0}>{t("allBranches")}</option>
        {branches
          .filter((b) => b.status !== "archived")
          .map((b) => (
            <option key={b.id} value={b.id}>
              {branchLabel(b.code, b.name)}
            </option>
          ))}
      </select>
      <Icon name="chev-d" size={14} className="pointer-events-none absolute right-3.5" />
    </label>
  );
}

/** Avatar (A — Super Admin, F — filial xodimi) va menyu: ism, rol, chiqish. */
function AccountMenu() {
  const t = useTranslations("admin");
  const { me, isSuper } = useAdmin();
  const [open, setOpen] = useState(false);
  const [busy, setBusy] = useState(false);
  const box = useRef<HTMLDivElement>(null);
  useEffect(() => {
    if (!open) return;
    const close = (e: MouseEvent | KeyboardEvent) => {
      if (e instanceof KeyboardEvent ? e.key === "Escape" : !box.current?.contains(e.target as Node)) setOpen(false);
    };
    document.addEventListener("mousedown", close);
    document.addEventListener("keydown", close);
    return () => {
      document.removeEventListener("mousedown", close);
      document.removeEventListener("keydown", close);
    };
  }, [open]);

  async function logout() {
    setBusy(true);
    try {
      await fetch("/api/auth/logout", { method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify({ scope: "staff" }) });
    } finally {
      // Xodim sessiyasi butunlay tozalanishi uchun — to‘liq yuklash (React Query keshi ham yo‘qoladi).
      window.location.assign(ADMIN_LOGIN);
    }
  }

  return (
    <div className="relative" ref={box}>
      <button
        type="button"
        aria-expanded={open}
        aria-haspopup="true"
        aria-label={t("accountMenu")}
        onClick={() => setOpen((v) => !v)}
        className="flex size-11 items-center justify-center rounded-full bg-soft text-[15px] font-semibold text-primary-d"
        data-testid="admin-avatar"
      >
        {isSuper ? "A" : "F"}
      </button>
      {open && (
        <div className="absolute right-0 top-[52px] z-40 w-64 rounded-[18px] bg-white p-2 shadow-[0_12px_40px_rgba(15,42,51,0.16)]">
          <div className="px-3 py-2.5">
            <p className="truncate text-sm font-semibold">{me.full_name || me.username}</p>
            <p className="text-xs text-ink2">
              {me.username} · {t(isSuper ? "role_super_admin" : "role_branch_staff")}
            </p>
          </div>
          <Link href="/" className="flex min-h-11 items-center gap-3 rounded-xl px-3 text-sm hover:bg-neutral">
            <Icon name="globe" size={18} className="text-ink2" />
            {t("toSite")}
          </Link>
          <button
            type="button"
            onClick={logout}
            disabled={busy}
            className="flex min-h-11 w-full items-center gap-3 rounded-xl px-3 text-sm text-danger hover:bg-danger-t disabled:opacity-50"
            data-testid="admin-logout"
          >
            <Icon name="logout" size={18} />
            {t("logout")}
          </button>
        </div>
      )}
    </div>
  );
}

/**
 * Sahifa sarlavhasi (admin_frame yuqori paneli): chapda sarlavha va izoh, o‘ngda amallar, filial tanlovi, qo‘ng‘iroqcha, avatar.
 * Qo‘ng‘iroqcha — yangi buyurtmalar bo‘lsa qizil nuqta, bosilganda «Buyurtmalar».
 */
export function PageHead({ title, sub, actions, back }: { title: ReactNode; sub?: ReactNode; actions?: ReactNode; back?: { href: string; label: string } }) {
  const t = useTranslations("admin");
  const fresh = useNewOrders();
  return (
    <div className="mb-6 flex flex-col gap-4 tab:flex-row tab:items-start tab:justify-between desk:mb-7">
      <div className="min-w-0">
        {back && (
          <Link href={back.href} className="-ml-1 mb-1 inline-flex min-h-8 items-center gap-1 text-[13px] text-ink2 hover:text-ink">
            <Icon name="chev-l" size={14} />
            {back.label}
          </Link>
        )}
        <h1 className="text-[22px] font-extrabold leading-tight tracking-[-0.02em] desk:text-[28px]" data-testid="admin-title">
          {title}
        </h1>
        {sub && <p className="mt-1.5 text-[13px] text-ink2">{sub}</p>}
      </div>
      <div className="flex flex-wrap items-center gap-2.5 tab:shrink-0 tab:flex-nowrap tab:justify-end">
        {actions}
        <div className="flex min-w-0 items-center gap-2.5 max-tab:w-full">
          <BranchChip />
          <Link
            href="/admin/buyurtmalar"
            aria-label={fresh > 0 ? t("bellNew", { count: fresh }) : t("bell")}
            className="relative flex size-11 shrink-0 items-center justify-center rounded-full text-ink2 hover:bg-white"
            data-testid="admin-bell"
          >
            <Icon name="bell" size={20} />
            {fresh > 0 && <span className="absolute right-[11px] top-[9px] size-2.5 rounded-full bg-danger" />}
          </Link>
          <AccountMenu />
        </div>
      </div>
    </div>
  );
}
