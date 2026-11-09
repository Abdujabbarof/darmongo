"use client";

import { useEffect, useRef, useState, type ReactNode } from "react";
import { Link } from "@/i18n/navigation";
import { cn } from "@/lib/cn";
import { buttonClass } from "@/components/ui/Button";
import { Icon } from "@/components/ui/Icon";

export function PrintButton({ label, children }: { label: string; children?: ReactNode }) {
  return (
    <button type="button" onClick={() => window.print()} className={buttonClass("outline", "md", "h-11")}>
      {children}
      {label}
    </button>
  );
}

type Group = { group: string; label: string; items: { href: string; label: string; active: boolean }[] };

/** Planshet va mobilda yon menyu o‘rniga — «Hujjat: …» ochiluvchi ro‘yxati. */
export function DocPicker({ title, groups }: { title: string; groups: Group[] }) {
  const [open, setOpen] = useState(false);
  const ref = useRef<HTMLDivElement>(null);
  useEffect(() => {
    if (!open) return;
    const onDown = (e: MouseEvent) => ref.current && !ref.current.contains(e.target as Node) && setOpen(false);
    const onKey = (e: KeyboardEvent) => e.key === "Escape" && setOpen(false);
    document.addEventListener("mousedown", onDown);
    document.addEventListener("keydown", onKey);
    return () => {
      document.removeEventListener("mousedown", onDown);
      document.removeEventListener("keydown", onKey);
    };
  }, [open]);
  return (
    <div ref={ref} className="relative mb-6 desk:hidden">
      <button
        type="button"
        aria-expanded={open}
        onClick={() => setOpen(!open)}
        className="flex h-12 w-full items-center justify-between gap-3 rounded-[14px] border border-line2 bg-white px-[18px] text-left text-sm font-semibold"
      >
        <span className="truncate">{title}</span>
        <Icon name="chev-d" size={18} className={cn("shrink-0 transition-transform", open && "rotate-180")} />
      </button>
      {open && (
        <div className="absolute inset-x-0 top-[calc(100%+6px)] z-20 max-h-[60dvh] overflow-y-auto rounded-[18px] border border-line bg-white p-2 shadow-[0_16px_40px_rgba(15,42,51,0.12)]">
          {groups.map((g) => (
            <div key={g.group} className="mb-2">
              <p className="px-3 pt-2 text-[13px] font-semibold text-ink3">{g.label}</p>
              <ul>
                {g.items.map((it) => (
                  <li key={it.href}>
                    <Link
                      href={it.href}
                      onClick={() => setOpen(false)}
                      aria-current={it.active ? "page" : undefined}
                      className={cn("flex min-h-11 items-center rounded-xl px-3 text-sm", it.active ? "bg-neutral font-semibold" : "hover:bg-neutral")}
                    >
                      {it.label}
                    </Link>
                  </li>
                ))}
              </ul>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
