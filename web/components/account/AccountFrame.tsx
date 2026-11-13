import { getTranslations } from "next-intl/server";
import type { ReactNode } from "react";
import { Link } from "@/i18n/navigation";
import type { Me } from "@/lib/api/types";
import { cn } from "@/lib/cn";
import { formatPhone } from "@/lib/format";
import { Breadcrumbs, type Crumb } from "@/components/ui/PageTop";
import { Icon, type IconName } from "@/components/ui/Icon";
import { LogoutButton } from "./LogoutButton";

// Kabinet ramkasi (screens_c.py `account`): desktopda chap menyu (272 px), planshetda chiplar qatori,
// mobilda «‹ Profil» orqaga havolasi. Sonlar — GET /me `counts` (0 bo‘lsa ko‘rsatilmaydi).

export type AccKey = "profile" | "orders" | "addresses" | "favorites" | "prescriptions" | "receipts" | "notifications" | "settings";

export type AccItem = { key: AccKey; href: string; icon: IconName; count: number };

export function accountMenu(me: Me): AccItem[] {
  const c = me.counts;
  return [
    { key: "profile", href: "/profil", icon: "user", count: 0 },
    { key: "orders", href: "/profil/buyurtmalar", icon: "box", count: c.active_orders },
    { key: "addresses", href: "/profil/manzillar", icon: "pin", count: 0 },
    { key: "favorites", href: "/profil/sevimlilar", icon: "heart", count: c.favorites },
    { key: "prescriptions", href: "/profil/retseptlar", icon: "rx", count: c.active_prescriptions },
    { key: "receipts", href: "/profil/cheklar", icon: "doc", count: 0 },
    { key: "notifications", href: "/profil/bildirishnomalar", icon: "bell", count: c.unread_notifications },
    { key: "settings", href: "/profil/sozlamalar", icon: "gear", count: 0 },
  ];
}

export function Avatar({ me, className }: { me: Me; className?: string }) {
  const letter = me.name.trim().charAt(0).toUpperCase();
  return (
    <span aria-hidden className={cn("flex size-12 shrink-0 items-center justify-center rounded-full bg-soft text-lg font-semibold text-primary-d", className)}>
      {letter || <Icon name="user" size={20} />}
    </span>
  );
}

export async function AccountFrame({
  me,
  active,
  title,
  note,
  crumbs = [],
  actions,
  titleAction,
  children,
  testId,
}: {
  me: Me;
  active: AccKey;
  title: string;
  note?: string;
  /** Profil va sahifa nomi orasidagi qo‘shimcha bo‘g‘inlar (masalan, «Buyurtmalarim»). */
  crumbs?: Crumb[];
  actions?: ReactNode;
  /** Faqat mobilda (< 600 px): sarlavha qatorining o‘ngida (S27b — ✓✓ tugma). Planshet va desktopda — `actions`. */
  titleAction?: ReactNode;
  children: ReactNode;
  testId?: string;
}) {
  const t = await getTranslations("account");
  const tc = await getTranslations("common");
  const menu = accountMenu(me);
  const isRoot = active === "profile" && crumbs.length === 0;
  const trail: Crumb[] = [{ href: "/", label: tc("home") }, ...(isRoot ? [] : [{ href: "/profil", label: t("profile") }]), ...crumbs, { label: title }];
  const back = trail[trail.length - 2];

  return (
    <div className="container-dg pb-12 desk:pb-16" data-testid={testId}>
      <div className="pt-5 desk:pt-6">
        <div className="max-tab:hidden">
          <Breadcrumbs crumbs={trail} />
        </div>
        <Link href={back.href ?? "/profil"} className="-ml-1 inline-flex min-h-11 items-center gap-1 text-[13px] text-ink2 tab:hidden">
          <Icon name="chev-l" size={14} />
          {back.label}
        </Link>
        <div className="flex flex-col gap-3 tab:mt-5 tab:flex-row tab:items-end tab:justify-between">
          <div className="flex items-start justify-between gap-3">
            <div className="flex min-w-0 flex-col gap-1 tab:flex-row tab:items-baseline tab:gap-3.5">
              <h1 className="title-page">{title}</h1>
              {note && <p className="text-sm text-ink3 tab:text-[15px]">{note}</p>}
            </div>
            {titleAction && <div className="-mr-2.5 -mt-2 shrink-0 tab:hidden">{titleAction}</div>}
          </div>
          {actions}
        </div>
      </div>

      <nav aria-label={t("menu")} className="no-scrollbar -mx-[var(--pad)] mt-6 hidden gap-2 overflow-x-auto px-[var(--pad)] tab:flex desk:hidden">
        {menu.map((m) => (
          <Link
            key={m.key}
            href={m.href}
            aria-current={m.key === active ? "page" : undefined}
            className={cn(
              "flex h-9 shrink-0 items-center rounded-full border px-4 text-[13px]",
              m.key === active ? "border-ink bg-ink font-bold text-white" : "border-line2 bg-white hover:border-ink3",
            )}
          >
            {t(m.key)}
          </Link>
        ))}
      </nav>

      <div className="mt-6 grid grid-cols-1 gap-8 desk:mt-7 desk:grid-cols-[272px_minmax(0,1fr)]">
        <aside className="hidden self-start rounded-3xl bg-neutral px-2.5 pb-3 pt-7 desk:block" data-testid="account-menu">
          <div className="flex items-center gap-3 px-3">
            <Avatar me={me} />
            <div className="min-w-0">
              <p className="truncate text-base font-semibold">{me.name || t("noName")}</p>
              <p className="text-[13px] text-ink2">{formatPhone(me.phone)}</p>
            </div>
          </div>
          <nav aria-label={t("menu")} className="mt-5">
            <ul className="flex flex-col gap-1">
              {menu.map((m) => {
                const on = m.key === active;
                return (
                  <li key={m.key}>
                    <Link
                      href={m.href}
                      aria-current={on ? "page" : undefined}
                      className={cn("flex h-[46px] items-center gap-3 rounded-[14px] pl-[17px] pr-4 text-sm", on ? "bg-white font-semibold" : "hover:bg-white/60")}
                    >
                      <Icon name={m.icon} size={18} className={on ? "text-primary-d" : "text-ink2"} />
                      <span className="flex-1">{t(m.key)}</span>
                      {m.count > 0 && (
                        <span className={cn("flex h-[22px] min-w-[22px] items-center justify-center rounded-full px-1 text-[11px] font-semibold", on ? "bg-primary" : "bg-white")} data-testid={`count-${m.key}`}>
                          {m.count > 99 ? "99+" : m.count}
                        </span>
                      )}
                    </Link>
                  </li>
                );
              })}
            </ul>
          </nav>
          <div className="mx-2.5 mt-3 border-t border-line2 pt-2">
            <LogoutButton variant="menu" className="-mx-2.5 w-[calc(100%+20px)]" />
          </div>
        </aside>
        <div className="min-w-0">{children}</div>
      </div>
    </div>
  );
}
