"use client";

import { useTranslations } from "next-intl";
import { Link, usePathname } from "@/i18n/navigation";
import { useCart } from "@/lib/cart";
import { cn } from "@/lib/cn";
import { Icon, type IconName } from "@/components/ui/Icon";
import { isPrivate } from "./private-paths";
import { useSite } from "./SiteProvider";

// Mobil pastki menyu (< 600 px) — ekranda doim ko‘rinib turadi (layout.py `bottom_nav`).
export function BottomNav() {
  const t = useTranslations("bottomNav");
  const pathname = usePathname();
  const count = useCart().length;
  const { loggedIn } = useSite();
  const items: { href: string; icon: IconName; label: string; match: (p: string) => boolean; badge?: number }[] = [
    { href: "/", icon: "mark", label: t("home"), match: (p) => p === "/" },
    { href: "/katalog", icon: "grid", label: t("catalog"), match: (p) => p.startsWith("/katalog") },
    { href: "/savat", icon: "cart", label: t("cart"), match: (p) => p.startsWith("/savat"), badge: count },
    { href: "/profil/sevimlilar", icon: "heart", label: t("favorites"), match: (p) => p.startsWith("/profil/sevimlilar") },
    {
      href: loggedIn ? "/profil" : "/kirish",
      icon: "user",
      label: t("profile"),
      match: (p) => p === "/kirish" || (p.startsWith("/profil") && !p.startsWith("/profil/sevimlilar")),
    },
  ];
  return (
    <nav
      aria-label={t("label")}
      data-bottom-nav
      className="fixed inset-x-0 bottom-0 z-30 border-t border-line bg-white pb-[env(safe-area-inset-bottom)] tab:hidden"
    >
      <ul className="grid h-[var(--bottom-nav-h)] grid-cols-5">
        {items.map((it) => {
          const on = it.match(pathname);
          return (
            <li key={it.href}>
              <Link
                href={it.href}
                prefetch={isPrivate(it.href) ? false : undefined}
                aria-current={on ? "page" : undefined}
                className={cn("flex h-full flex-col items-center justify-center gap-1.5 text-[11px]", on ? "font-bold text-primary-d" : "text-ink2")}
              >
                <span className="relative flex h-5 items-center">
                  <Icon name={it.icon} size={it.icon === "mark" ? 24 : 20} />
                  {!!it.badge && (
                    <span className="absolute -right-3 -top-1.5 flex h-4 min-w-4 items-center justify-center rounded-full bg-primary px-1 text-[10px] font-bold leading-none text-ink">
                      {it.badge > 99 ? "99+" : it.badge}
                    </span>
                  )}
                </span>
                {it.label}
              </Link>
            </li>
          );
        })}
      </ul>
    </nav>
  );
}
