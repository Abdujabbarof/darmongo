"use client";

import { useLocale, useTranslations } from "next-intl";
import { useEffect, useRef, useState } from "react";
import { createPortal } from "react-dom";
import { Link, usePathname } from "@/i18n/navigation";
import type { Category } from "@/lib/api/types";
import { cn } from "@/lib/cn";
import { catName, shortBranchName, telHref } from "@/lib/format";
import { buttonClass } from "@/components/ui/Button";
import { useModalBehavior } from "@/components/ui/Dialog";
import { Icon, type IconName } from "@/components/ui/Icon";
import { Logo } from "@/components/ui/Logo";
import { LangSegment } from "./LangSwitch";
import { isPrivate } from "./private-paths";
import { useSite } from "./SiteProvider";

// M1 — katalog menyusi. Desktop (≥ 1024): header ostidagi mega menyu; planshet va mobil: chapdan ochiladigan panel.
// Ma’lumot — GET /categories (yuqori daraja va `children`).

function useIsDesktop() {
  const [v, setV] = useState(false);
  useEffect(() => {
    const mq = window.matchMedia("(min-width: 64rem)");
    const on = () => setV(mq.matches);
    on();
    mq.addEventListener("change", on);
    return () => mq.removeEventListener("change", on);
  }, []);
  return v;
}

function MegaMenu({ cats, onClose }: { cats: Category[]; onClose: () => void }) {
  const t = useTranslations("catalogMenu");
  const tc = useTranslations("common");
  const locale = useLocale();
  const [activeId, setActiveId] = useState(cats[0]?.id);
  const active = cats.find((c) => c.id === activeId) ?? cats[0];
  const panel = useRef<HTMLDivElement>(null);
  useModalBehavior(true, onClose, panel);
  if (!active) return null;

  return (
    <div className="absolute inset-x-0 top-full z-40 hidden h-[100dvh] desk:block">
      <div className="absolute inset-0 bg-ink/35" onClick={onClose} aria-hidden />
      <div className="container-dg relative pt-2">
        <div
          ref={panel}
          role="dialog"
          aria-modal="true"
          aria-label={t("title")}
          tabIndex={-1}
          data-testid="catalog-menu"
          className="flex max-h-[min(560px,calc(100dvh-200px))] gap-10 rounded-3xl bg-white p-2 outline-none"
        >
          <ul className="w-[300px] shrink-0 overflow-y-auto rounded-[18px] bg-neutral px-2 py-3.5">
            {cats.map((c) => {
              const on = c.id === active.id;
              return (
                <li key={c.id}>
                  <Link
                    href={`/katalog/${c.slug}`}
                    onClick={onClose}
                    onMouseEnter={() => setActiveId(c.id)}
                    onFocus={() => setActiveId(c.id)}
                    className={cn(
                      "flex h-[38px] items-center justify-between gap-2 rounded-xl px-3.5 text-sm",
                      on ? "bg-white font-semibold" : "hover:bg-white/60",
                    )}
                  >
                    <span className="truncate">{catName(c, locale)}</span>
                    <Icon name="chev-r" size={12} className={on ? "text-ink" : "text-ink3"} />
                  </Link>
                </li>
              );
            })}
            <li>
              <Link href="/katalog" onClick={onClose} className="flex h-[38px] items-center px-3.5 text-sm font-semibold text-primary-d">
                {t("allSections")}
              </Link>
            </li>
          </ul>

          <div className="min-w-0 flex-1 overflow-y-auto py-6 pr-4">
            <div className="flex items-baseline gap-3.5">
              <h2 className="text-xl font-semibold tracking-[-0.014em]">{catName(active, locale)}</h2>
              <Link href={`/katalog/${active.slug}`} onClick={onClose} className="text-[13px] text-primary-d hover:underline">
                {tc("all")}
              </Link>
            </div>
            {active.children.length > 0 && (
              <ul className="mt-6 columns-3 gap-7">
                {active.children.map((s) => (
                  <li key={s.id} className="break-inside-avoid">
                    <Link
                      href={`/katalog/${s.slug}`}
                      onClick={onClose}
                      className="flex min-h-9 items-center text-sm text-ink2 hover:text-ink"
                    >
                      {catName(s, locale)}
                    </Link>
                  </li>
                ))}
              </ul>
            )}
          </div>

          <Link
            href="/chegirmalar"
            onClick={onClose}
            className="bg-banner m-2 ml-0 hidden w-[260px] shrink-0 flex-col rounded-[18px] p-[22px] wide:flex"
          >
            <span className="mt-6 text-xl font-extrabold leading-6 tracking-[-0.01em]">{t("promoTitle")}</span>
            <span className="mt-4 text-[13px]">{t("promoText")}</span>
            <span className={buttonClass("dark", "sm", "mt-auto w-full")}>{t("promoCta")}</span>
          </Link>
        </div>
      </div>
    </div>
  );
}

function Drawer({ cats, onClose }: { cats: Category[]; onClose: () => void }) {
  const t = useTranslations("catalogMenu");
  const th = useTranslations("header");
  const tl = useTranslations("lang");
  const tc = useTranslations("common");
  const tb = useTranslations("branch");
  const locale = useLocale();
  const { branch, openBranch, settings } = useSite();
  const [sub, setSub] = useState<Category | null>(null);
  const panel = useRef<HTMLDivElement>(null);
  useModalBehavior(true, onClose, panel);

  const links: { href: string; icon: IconName; label: string }[] = [
    { href: "/dorixonalar", icon: "pin", label: th("pharmacies") },
    { href: "/profil/retseptlar", icon: "doc", label: th("prescriptions") },
    { href: "/sahifa/delivery", icon: "scooter", label: th("delivery") },
    { href: "/sahifa/how-to-order", icon: "doc", label: th("help") },
  ];
  const branchLabel = branch?.chosen ? `${th("city")}, ${shortBranchName(branch.name)}${branch.is247 ? tb("around") : ""}` : tb("choose");
  const list = sub ? sub.children : cats;

  return createPortal(
    <div className="fixed inset-0 z-50 desk:hidden">
      <div className="absolute inset-0 bg-ink/45" onClick={onClose} aria-hidden />
      <div
        ref={panel}
        role="dialog"
        aria-modal="true"
        aria-label={t("title")}
        tabIndex={-1}
        data-testid="catalog-drawer"
        className="absolute inset-y-0 left-0 flex w-full flex-col overflow-y-auto bg-white outline-none tab:w-[420px]"
      >
        <div className="flex h-[72px] shrink-0 items-center justify-between px-5">
          <Logo height={22} />
          <button type="button" onClick={onClose} aria-label={tc("close")} className="-mr-2.5 flex size-11 items-center justify-center rounded-full hover:bg-neutral">
            <Icon name="close" size={20} />
          </button>
        </div>
        <button
          type="button"
          onClick={() => {
            onClose();
            openBranch();
          }}
          className="flex h-11 shrink-0 items-center gap-2 bg-soft px-5 text-left text-[13px] font-semibold"
        >
          <Icon name="pin" size={16} className="text-primary-d" />
          <span className="min-w-0 flex-1 truncate">{branchLabel}</span>
          <svg width="8" height="5" viewBox="0 0 8 5" aria-hidden className="fill-ink">
            <path d="M0 0h8L4 5z" />
          </svg>
        </button>

        <div className="px-5 pb-8">
          {sub ? (
            <button type="button" onClick={() => setSub(null)} className="mt-6 flex min-h-11 items-center gap-1.5 text-lg font-semibold">
              <Icon name="chev-l" size={18} />
              {catName(sub, locale)}
            </button>
          ) : (
            <h2 className="mt-8 text-lg font-semibold">{t("title")}</h2>
          )}
          <ul className="mt-1.5">
            {sub && (
              <li className="border-b border-line">
                <Link href={`/katalog/${sub.slug}`} onClick={onClose} className="flex min-h-[46px] items-center text-[15px] font-semibold text-primary-d">
                  {tc("all")}
                </Link>
              </li>
            )}
            {list.map((c) => (
              <li key={c.id} className="border-b border-line">
                {c.children.length > 0 && !sub ? (
                  <button type="button" onClick={() => setSub(c)} className="flex min-h-[46px] w-full items-center justify-between gap-3 text-left text-[15px]">
                    <span className="truncate">{catName(c, locale)}</span>
                    <Icon name="chev-r" size={13} className="shrink-0 text-ink3" />
                  </button>
                ) : (
                  <Link href={`/katalog/${c.slug}`} onClick={onClose} className="flex min-h-[46px] items-center justify-between gap-3 text-[15px]">
                    <span className="truncate">{catName(c, locale)}</span>
                    <Icon name="chev-r" size={13} className="shrink-0 text-ink3" />
                  </Link>
                )}
              </li>
            ))}
          </ul>
          {!sub && (
            <Link href="/katalog" onClick={onClose} className="mt-2 flex min-h-11 items-center text-sm font-semibold text-primary-d">
              {t("allSections")}
            </Link>
          )}

          <ul className="mt-5 space-y-0.5">
            {links.map((l) => (
              <li key={l.href}>
                <Link href={l.href} prefetch={isPrivate(l.href) ? false : undefined} onClick={onClose} className="flex min-h-[42px] items-center gap-3 text-[15px]">
                  <Icon name={l.icon} size={18} className="text-ink2" />
                  {l.label}
                </Link>
              </li>
            ))}
          </ul>

          <p className="mt-6 text-[13px] font-semibold text-ink2">{tl("label")}</p>
          <LangSegment className="mt-2" />
          {settings?.support_phone && (
            <a href={telHref(settings.support_phone)} className="mt-7 block text-[13px] font-semibold">
              {t("phone24", { phone: settings.support_phone })}
            </a>
          )}
        </div>
      </div>
    </div>,
    document.body,
  );
}

export function CatalogMenu() {
  const { catalogOpen, setCatalogOpen, categories } = useSite();
  const isDesktop = useIsDesktop();
  const pathname = usePathname();
  const cats = categories.filter((c) => c.parent_id === null);

  // Sahifa almashganda menyu yopiladi
  const [lastPath, setLastPath] = useState(pathname);
  if (lastPath !== pathname) {
    setLastPath(pathname);
    if (catalogOpen) setCatalogOpen(false);
  }

  if (!catalogOpen || !cats.length) return null;
  const close = () => setCatalogOpen(false);
  return isDesktop ? <MegaMenu cats={cats} onClose={close} /> : <Drawer cats={cats} onClose={close} />;
}
