"use client";

import { useTranslations } from "next-intl";
import { useEffect, useRef, useState, type ReactNode } from "react";
import { cn } from "@/lib/cn";
import { Icon } from "@/components/ui/Icon";

/**
 * Gorizontal karusel (scroll-snap). Karta kengligi: ko‘rinadigan kartalar soni 5 (≥ 1280) / 4 (≥ 1024) / 3 (≥ 600) / 2.
 * Strelkalar desktopda konteyner chetidan tashqarida (dizayndagidek), chetga yetganda o‘chadi.
 * Balandligi — karta rasmining markazida: rasm 5:4, karta ichki joyi 10 px + ramka 1 px (ProductCard), karta kengligi `cqw` dan.
 */
export function Carousel({ children, label, className }: { children: ReactNode[]; label: string; className?: string }) {
  const t = useTranslations("home");
  const ref = useRef<HTMLUListElement>(null);
  const [edge, setEdge] = useState({ start: true, end: false });

  useEffect(() => {
    const el = ref.current;
    if (!el) return;
    const on = () => setEdge({ start: el.scrollLeft < 4, end: el.scrollLeft + el.clientWidth >= el.scrollWidth - 4 });
    on();
    el.addEventListener("scroll", on, { passive: true });
    window.addEventListener("resize", on);
    return () => {
      el.removeEventListener("scroll", on);
      window.removeEventListener("resize", on);
    };
  }, []);

  const step = (d: 1 | -1) => {
    const el = ref.current;
    if (el) el.scrollBy({ left: d * el.clientWidth * 0.8, behavior: "smooth" });
  };

  return (
    <div className={cn("relative @container", className)}>
      <ul
        ref={ref}
        aria-label={label}
        className="no-scrollbar -mx-[var(--pad)] flex snap-x snap-mandatory scroll-px-[var(--pad)] gap-3 overflow-x-auto px-[var(--pad)] tab:gap-3.5 desk:mx-0 desk:scroll-px-0 desk:gap-5 desk:px-0"
      >
        {children.map((c, i) => (
          <li
            key={i}
            className="flex w-[calc((100%-12px)/2)] shrink-0 snap-start tab:w-[calc((100%-28px)/3)] desk:w-[calc((100%-60px)/4)] wide:w-[calc((100%-80px)/5)]"
          >
            {c}
          </li>
        ))}
      </ul>
      {(["prev", "next"] as const).map((d) => {
        const off = d === "prev" ? edge.start : edge.end;
        return (
          <button
            key={d}
            type="button"
            onClick={() => step(d === "prev" ? -1 : 1)}
            disabled={off}
            aria-label={t(d === "prev" ? "prevItems" : "nextItems")}
            className={cn(
              "absolute top-[calc(11px+0.4*((100cqw-60px)/4-22px))] hidden size-11 -translate-y-1/2 items-center justify-center rounded-full border border-line2 bg-white hover:border-ink3 disabled:opacity-0 desk:flex wide:top-[calc(11px+0.4*((100cqw-80px)/5-22px))]",
              d === "prev" ? "-left-[clamp(22px,calc((100vw-1240px)/2-12px),56px)]" : "-right-[clamp(22px,calc((100vw-1240px)/2-12px),56px)]",
            )}
          >
            <Icon name={d === "prev" ? "chev-l" : "chev-r"} size={18} />
          </button>
        );
      })}
    </div>
  );
}
