"use client";

import { useLocale, useTranslations } from "next-intl";
import { Link, usePathname } from "@/i18n/navigation";
import { useCart } from "@/lib/cart";
import { cn } from "@/lib/cn";
import { catName, shortBranchName, telHref } from "@/lib/format";
import { Icon, type IconName } from "@/components/ui/Icon";
import { Logo } from "@/components/ui/Logo";
import { LangSwitch } from "./LangSwitch";
import { SearchBox } from "./SearchBox";
import { CatalogMenu } from "./CatalogMenu";
import { isPrivate } from "./private-paths";
import { useSite } from "./SiteProvider";

// Header — design/source/layout.py `header()` va `branch_band()`:
// desktop (≥ 1024): filial paneli 40 + asosiy qator 84 + tezkor havolalar 48;
// planshet (600–1023): panel 40 + qator 64 + qidiruv + chiplar; mobil (< 600): qator 56 + panel 36 + qidiruv.

function useQuickLinks() {
  const t = useTranslations("header");
  const locale = useLocale();
  const { categories } = useSite();
  // «Aksiyalar» — yashirin (D-56). Qolganlari — API’dagi dori bo‘limlari (soxta ro‘yxat emas).
  const med = categories.find((c) => c.slug === "medicines");
  const subs = (med?.children ?? []).filter((c) => c.products > 0);
  return [
    { href: "/chegirmalar", label: t("discounts"), strong: true },
    { href: "/sahifa/delivery", label: t("freeDelivery"), strong: true },
    ...subs.map((c) => ({ href: `/katalog/${c.slug}`, label: catName(c, locale), strong: false })),
  ];
}

export function BranchPill({ className }: { className?: string }) {
  const t = useTranslations("branch");
  const { branch, openBranch } = useSite();
  const label = branch?.chosen
    ? branch.mode === "delivery"
      ? t("selectedDelivery", { name: shortBranchName(branch.name) })
      : `${shortBranchName(branch.name)}${branch.is247 ? t("around") : ""}`
    : t("choose");
  return (
    <button
      type="button"
      onClick={openBranch}
      aria-haspopup="dialog"
      aria-label={t("changeAria", { name: label })}
      data-testid="branch-pill"
      className={cn(
        "relative flex h-[26px] min-w-0 items-center gap-2 rounded-full bg-white pl-3 pr-2.5 text-[13px] text-ink hover:bg-neutral",
        "before:absolute before:-inset-y-[9px] before:inset-x-0 before:content-['']",
        !branch?.chosen && "font-semibold text-primary-d",
        className,
      )}
    >
      <span className="truncate">{label}</span>
      <svg width="8" height="5" viewBox="0 0 8 5" aria-hidden className="shrink-0 fill-current">
        <path d="M0 0h8L4 5z" />
      </svg>
    </button>
  );
}

function BranchBand() {
  const t = useTranslations("header");
  const { settings } = useSite();
  const phone = settings?.support_phone ?? "";
  const links = [
    { href: "/dorixonalar", label: t("pharmacies") },
    { href: "/profil/retseptlar", label: t("prescriptions") },
    { href: "/sahifa/delivery", label: t("delivery") },
    { href: "/sahifa/how-to-order", label: t("help") },
  ];
  return (
    <div className="bg-soft">
      <div className="container-dg flex h-9 items-center gap-3 tab:h-10">
        <Icon name="pin" size={16} strokeWidth={1.6} className="shrink-0 text-primary-d" />
        <span className="-ml-1 shrink-0 text-[13px] font-semibold">{t("city")}</span>
        <BranchPill className="max-w-[min(60vw,320px)]" />
        <div className="ml-auto hidden items-center gap-4 tab:flex">
          <nav aria-label={t("quickLinks")} className="hidden items-center gap-6 desk:flex">
            {links.map((l) => (
              <Link key={l.href} href={l.href} prefetch={isPrivate(l.href) ? false : undefined} className="whitespace-nowrap text-[13px] text-ink2 hover:text-ink">
                {l.label}
              </Link>
            ))}
          </nav>
          {phone && (
            <a href={telHref(phone)} className="whitespace-nowrap text-[13px] font-semibold desk:ml-1">
              {phone}
            </a>
          )}
          <LangSwitch className="ml-1 desk:ml-2" />
        </div>
      </div>
    </div>
  );
}

function HeaderAction({ href, icon, label, badge, compact }: { href: string; icon: IconName; label: string; badge?: number; compact?: boolean }) {
  return (
    <Link
      href={href}
      prefetch={isPrivate(href) ? false : undefined}
      aria-label={badge ? `${label} (${badge})` : label}
      className={cn(
        "relative flex flex-col items-center justify-center rounded-xl text-ink hover:bg-neutral",
        compact ? "size-11" : "h-[60px] w-[78px] gap-1",
      )}
    >
      <span className="relative">
        <Icon name={icon} size={22} />
        {!!badge && (
          <span
            data-testid="cart-badge"
            className={cn(
              "absolute -right-2.5 -top-2 flex min-w-[17px] items-center justify-center rounded-full bg-primary px-1 font-bold leading-none text-ink",
              compact ? "h-4 text-[10px]" : "h-[18px] text-[11px]",
            )}
          >
            {badge > 99 ? "99+" : badge}
          </span>
        )}
      </span>
      {!compact && <span className="text-xs text-ink2">{label}</span>}
    </Link>
  );
}

export function Header() {
  const t = useTranslations("header");
  const tc = useTranslations("catalogMenu");
  const { loggedIn, setCatalogOpen, catalogOpen, settings } = useSite();
  const cartCount = useCart().length;
  const quick = useQuickLinks();
  const pathname = usePathname();
  const isHome = pathname === "/";
  const account = loggedIn ? { href: "/profil", label: t("profile") } : { href: "/kirish", label: t("login") };

  return (
    <header className="relative z-30 bg-white">
      {/* Mobil: logotip qatori panel ustida */}
      <div className="tab:hidden">
        <div className="container-dg flex h-14 items-center gap-2">
          <button
            type="button"
            onClick={() => setCatalogOpen(true)}
            aria-label={t("menu")}
            aria-expanded={catalogOpen}
            className="-ml-2.5 flex size-11 items-center justify-center rounded-full hover:bg-neutral"
          >
            <Icon name="menu" size={22} strokeWidth={2} />
          </button>
          <Link href="/" aria-label="DarmonGo — bosh sahifa" className="flex h-11 items-center">
            <Logo height={22} />
          </Link>
          {settings?.support_phone && (
            <a
              href={telHref(settings.support_phone)}
              aria-label={`${t("call")}: ${settings.support_phone}`}
              className="-mr-2.5 ml-auto flex size-11 items-center justify-center rounded-full hover:bg-neutral"
            >
              <Icon name="phone" size={20} />
            </a>
          )}
        </div>
      </div>

      <BranchBand />

      {/* Desktop: asosiy qator */}
      <div className="hidden desk:block">
        <div className="container-dg flex h-[84px] items-center">
          <Link href="/" aria-label="DarmonGo — bosh sahifa" className="flex shrink-0 items-center">
            <Logo height={26} />
          </Link>
          <button
            type="button"
            onClick={() => setCatalogOpen(!catalogOpen)}
            aria-expanded={catalogOpen}
            aria-label={tc("open")}
            data-testid="catalog-button"
            className="ml-7 flex h-[46px] w-[136px] shrink-0 items-center justify-center gap-2.5 rounded-full bg-ink text-[15px] font-bold text-white hover:bg-[#1b3a44]"
          >
            <Icon name={catalogOpen ? "close" : "menu"} size={18} strokeWidth={2} />
            {t("catalog")}
          </button>
          <div className="ml-4 mr-5 min-w-0 flex-1">
            <SearchBox variant="desktop" />
          </div>
          <div className="flex shrink-0">
            <HeaderAction href="/profil/sevimlilar" icon="heart" label={t("favorites")} />
            <HeaderAction href="/savat" icon="cart" label={t("cart")} badge={cartCount} />
            <HeaderAction href={account.href} icon="user" label={account.label} />
          </div>
        </div>
      </div>

      {/* Planshet: ixcham qator */}
      <div className="hidden tab:block desk:hidden">
        <div className="container-dg flex h-16 items-center">
          <button
            type="button"
            onClick={() => setCatalogOpen(true)}
            aria-label={t("menu")}
            aria-expanded={catalogOpen}
            className="-ml-2.5 flex size-11 items-center justify-center rounded-full hover:bg-neutral"
          >
            <Icon name="menu" size={22} strokeWidth={2} />
          </button>
          <Link href="/" aria-label="DarmonGo — bosh sahifa" className="ml-2 flex h-11 items-center">
            <Logo height={24} />
          </Link>
          <div className="-mr-2.5 ml-auto flex gap-2">
            <HeaderAction compact href="/profil/sevimlilar" icon="heart" label={t("favorites")} />
            <HeaderAction compact href="/savat" icon="cart" label={t("cart")} badge={cartCount} />
            <HeaderAction compact href={account.href} icon="user" label={account.label} />
          </div>
        </div>
      </div>

      {/* Planshet va mobil: qidiruv */}
      <div className="desk:hidden">
        <div className="container-dg pb-3 pt-2.5 tab:pb-3.5 tab:pt-0">
          <div className="tab:hidden">
            <SearchBox variant="mobile" />
          </div>
          <div className="hidden tab:block">
            <SearchBox variant="tablet" />
          </div>
        </div>
      </div>

      {/* Tezkor havolalar: desktop — matn qatori, planshet — chiplar, mobil — faqat bosh sahifada chiplar */}
      <nav aria-label={t("quickLinks")} className={cn("border-line desk:border-y", !isHome && "max-tab:hidden", "tab:border-b")}>
        <div className="container-dg">
          <ul className="no-scrollbar -mx-[var(--pad)] flex gap-2 overflow-x-auto px-[var(--pad)] pb-3 desk:h-12 desk:items-center desk:gap-8 desk:pb-0 tab:pb-4">
            {quick.map((q) => (
              <li key={q.href} className="shrink-0">
                <Link
                  href={q.href}
                  className={cn(
                    "flex h-[34px] items-center whitespace-nowrap rounded-full border border-line2 px-[15px] text-[13px] hover:border-ink3",
                    "desk:h-12 desk:rounded-none desk:border-0 desk:px-0 desk:text-sm desk:hover:text-primary-d",
                    q.strong && "desk:font-semibold",
                  )}
                >
                  {q.label}
                </Link>
              </li>
            ))}
          </ul>
        </div>
      </nav>
      <CatalogMenu />
    </header>
  );
}
