"use client";

import { useEffect, useRef, type ReactNode } from "react";
import { createPortal } from "react-dom";
import { useTranslations } from "next-intl";
import { cn } from "@/lib/cn";
import { Icon } from "./Icon";

const FOCUSABLE = 'a[href], button:not([disabled]), input:not([disabled]), select, textarea, [tabindex]:not([tabindex="-1"])';

/** Fokus tuzog‘i, Esc, fon bosilganda yopish va sahifa aylanishini to‘xtatish — barcha oynalar uchun. */
export function useModalBehavior(open: boolean, onClose: () => void, panel: React.RefObject<HTMLElement | null>) {
  const closeRef = useRef(onClose);
  useEffect(() => {
    closeRef.current = onClose;
  }, [onClose]);

  useEffect(() => {
    if (!open) return;
    const prev = document.activeElement as HTMLElement | null;
    const { overflow } = document.body.style;
    document.body.style.overflow = "hidden";
    const el = panel.current;
    const first = el?.querySelector<HTMLElement>("[data-autofocus]") ?? el?.querySelector<HTMLElement>(FOCUSABLE);
    (first ?? el)?.focus();

    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape") {
        e.stopPropagation();
        closeRef.current();
        return;
      }
      if (e.key !== "Tab" || !el) return;
      const items = Array.from(el.querySelectorAll<HTMLElement>(FOCUSABLE)).filter((n) => n.offsetParent !== null);
      if (!items.length) return;
      const a = items[0];
      const b = items[items.length - 1];
      if (e.shiftKey && document.activeElement === a) {
        e.preventDefault();
        b.focus();
      } else if (!e.shiftKey && document.activeElement === b) {
        e.preventDefault();
        a.focus();
      }
    };
    document.addEventListener("keydown", onKey);
    return () => {
      document.removeEventListener("keydown", onKey);
      document.body.style.overflow = overflow;
      prev?.focus?.();
    };
  }, [open, panel]);
}

/**
 * Oyna: ≥ 600 px — markazda (M2, M4, M7), < 600 px — pastdan chiqadigan varaq (dizayn `dialog()`).
 */
export function Dialog({
  open,
  onClose,
  labelledBy,
  width = 560,
  children,
  className,
}: {
  open: boolean;
  onClose: () => void;
  labelledBy: string;
  width?: number;
  children: ReactNode;
  className?: string;
}) {
  const t = useTranslations("common");
  const panel = useRef<HTMLDivElement>(null);
  useModalBehavior(open, onClose, panel);
  if (!open) return null;
  return createPortal(
    <div className="fixed inset-0 z-50 flex items-end justify-center tab:items-center tab:p-6">
      <div className="absolute inset-0 bg-ink/45" onClick={onClose} aria-hidden />
      <div
        ref={panel}
        role="dialog"
        aria-modal="true"
        aria-labelledby={labelledBy}
        tabIndex={-1}
        style={{ maxWidth: width }}
        className={cn(
          "relative flex w-full flex-col bg-white outline-none",
          "max-h-[92dvh] rounded-t-3xl px-5 pb-[calc(24px+env(safe-area-inset-bottom))] pt-[30px]",
          "tab:max-h-[min(90dvh,860px)] tab:rounded-[28px] tab:px-8 tab:pb-8 tab:pt-8",
          className,
        )}
      >
        <span aria-hidden className="absolute left-1/2 top-2.5 h-[5px] w-11 -translate-x-1/2 rounded-full bg-line2 tab:hidden" />
        <button
          type="button"
          onClick={onClose}
          aria-label={t("close")}
          className="absolute right-3 top-3 hidden size-11 items-center justify-center rounded-full text-ink2 hover:bg-neutral tab:flex"
        >
          <Icon name="close" size={18} />
        </button>
        {children}
      </div>
    </div>,
    document.body,
  );
}
