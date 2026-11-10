"use client";

import { useQuery } from "@tanstack/react-query";
import Image from "next/image";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { useTranslations } from "next-intl";
import type { ReactNode } from "react";
import { apiFetch } from "@/lib/api/client";
import type { AdminOrderList } from "@/lib/api/admin-types";
import { navFor, type NavKey } from "@/lib/admin";
import { cn } from "@/lib/cn";
import { Icon } from "@/components/ui/Icon";
import { Logo } from "@/components/ui/Logo";
import { useAdmin } from "./AdminProvider";

/** Yangi (tasdiqlangan, hali yig‘ilmagan) buyurtmalar soni — menyu nishoni va qo‘ng‘iroqcha (30 s da yangilanadi). */
export function useNewOrders(): number {
  const { branchId } = useAdmin();
  const q = useQuery({
    queryKey: ["admin", "new-orders", branchId],
    queryFn: () => apiFetch<AdminOrderList>(`/admin/orders?group=active&limit=1${branchId ? `&branch_id=${branchId}` : ""}`),
    refetchInterval: 30_000,
  });
  return q.data?.status_counts.confirmed ?? 0;
}

function activeKey(path: string): NavKey | null {
  if (path === "/admin") return "dashboard";
  const seg = path.split("/")[2];
  const map: Record<string, NavKey> = {
    buyurtmalar: "orders",
    mahsulotlar: "products",
    qoldiq: "stock",
    kirim: "receipt",
    filiallar: "branches",
    sozlamalar: "settings",
    audit: "audit",
  };
  return map[seg] ?? null;
}

/**
 * Admin karkasi (admin.py `admin_frame`): chapda siyoh menyu — ≥ 1440 px 248, 1024–1439 px 216, planshetda 76 px (faqat ikonkalar);
 * < 600 px — tepada siyoh panel va gorizontal ikonka menyusi.
 */
export function AdminShell({ children }: { children: ReactNode }) {
  const t = useTranslations("admin");
  const { me } = useAdmin();
  const path = usePathname();
  const active = activeKey(path);
  const items = navFor(me.role);
  const fresh = useNewOrders();

  return (
    <div className="min-h-dvh bg-neutral tab:pl-[76px] desk:pl-[216px] hd:pl-[248px]">
      <aside className="z-30 bg-ink max-tab:sticky max-tab:top-0 tab:fixed tab:inset-y-0 tab:left-0 tab:w-[76px] tab:overflow-y-auto desk:w-[216px] hd:w-[248px]" data-testid="admin-menu">
        <div className="flex items-center gap-2 px-4 max-tab:h-14 tab:h-[92px] tab:justify-center desk:justify-start desk:px-6">
          <Link href={items[0].href} aria-label="DarmonGo" className="flex min-h-11 min-w-11 shrink-0 items-center justify-center desk:justify-start">
            <Image src="/brand/mark-white.svg" alt="" width={30} height={18} unoptimized className="h-[18px] w-auto desk:hidden" />
            <Logo variant="white" height={22} className="hidden desk:block" />
          </Link>
          <nav aria-label={t("menu")} className="no-scrollbar ml-2 flex min-w-0 flex-1 gap-1 overflow-x-auto tab:hidden">
            {items.map((n) => (
              <Link
                key={n.key}
                href={n.href}
                aria-label={t(`nav_${n.key}`)}
                aria-current={active === n.key ? "page" : undefined}
                className={cn("relative flex size-11 shrink-0 items-center justify-center rounded-[14px]", active === n.key ? "bg-primary text-ink" : "text-foot-dim")}
              >
                <Icon name={n.icon} size={20} />
                {n.key === "orders" && fresh > 0 && <span className="absolute right-1.5 top-1.5 size-2 rounded-full bg-danger" />}
              </Link>
            ))}
          </nav>
        </div>
        <nav aria-label={t("menu")} className="max-tab:hidden">
          <ul className="flex flex-col gap-2.5 px-3 desk:gap-2">
            {items.map((n) => {
              const on = active === n.key;
              return (
                <li key={n.key}>
                  <Link
                    href={n.href}
                    aria-current={on ? "page" : undefined}
                    title={t(`nav_${n.key}`)}
                    data-testid={`nav-${n.key}`}
                    className={cn(
                      "relative flex h-12 items-center justify-center rounded-[14px] desk:h-11 desk:justify-start desk:gap-3 desk:pl-[17px] desk:pr-3",
                      on ? "bg-primary font-semibold text-ink" : "text-[#C9D6DA] hover:bg-foot-chip",
                    )}
                  >
                    <Icon name={n.icon} size={20} className={cn("desk:size-[18px]", !on && "text-foot-dim")} />
                    <span className="sr-only text-sm desk:not-sr-only desk:flex-1 desk:truncate">{t(`nav_${n.key}`)}</span>
                    {n.key === "orders" && fresh > 0 && (
                      <span
                        className={cn(
                          "flex h-[22px] min-w-[22px] items-center justify-center rounded-full px-1 text-[11px] font-semibold text-white max-desk:absolute max-desk:right-1.5 max-desk:top-0.5 max-desk:h-[18px] max-desk:min-w-[18px] max-desk:text-[10px]",
                          on ? "bg-ink" : "bg-foot-line",
                        )}
                        data-testid="nav-orders-count"
                      >
                        {fresh > 99 ? "99+" : fresh}
                      </span>
                    )}
                  </Link>
                </li>
              );
            })}
          </ul>
        </nav>
      </aside>
      <main id="main" className="mx-auto w-full max-w-[1192px] px-4 pb-10 pt-5 tab:px-5 tab:pt-[26px] desk:px-8">
        {children}
      </main>
    </div>
  );
}
