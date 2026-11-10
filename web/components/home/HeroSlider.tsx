"use client";

import { useTranslations } from "next-intl";
import { useCallback, useEffect, useRef, useState } from "react";
import { Link } from "@/i18n/navigation";
import type { Banner } from "@/lib/api/types";
import { bannerHref } from "@/lib/catalog";
import { cn } from "@/lib/cn";
import { Icon } from "@/components/ui/Icon";

// S01 banner slayderi: balandlik 170 (390) → 240 (768) → 320 (1280) → 360 (1440); strelkalar (≥ 600), nuqtalar.
// Avtomatik almashinadi (7 s), sichqoncha/fokus ustida yoki «kamroq harakat» sozlamasida to‘xtaydi. Surish — scroll-snap.

export function HeroSlider({ banners }: { banners: Banner[] }) {
  const t = useTranslations("home");
  const track = useRef<HTMLUListElement>(null);
  const [index, setIndex] = useState(0);
  const paused = useRef(false);
  const n = banners.length;

  const go = useCallback((i: number) => {
    const el = track.current;
    if (!el) return;
    const k = (i + n) % n;
    el.scrollTo({ left: k * el.clientWidth, behavior: "smooth" });
  }, [n]);

  useEffect(() => {
    const el = track.current;
    if (!el) return;
    const onScroll = () => setIndex(Math.round(el.scrollLeft / Math.max(1, el.clientWidth)));
    el.addEventListener("scroll", onScroll, { passive: true });
    return () => el.removeEventListener("scroll", onScroll);
  }, []);

  useEffect(() => {
    if (n < 2 || window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    const id = setInterval(() => {
      if (!paused.current && document.visibilityState === "visible") go(index + 1);
    }, 7000);
    return () => clearInterval(id);
  }, [go, index, n]);

  if (!n) return null;
  const hold = { onMouseEnter: () => (paused.current = true), onMouseLeave: () => (paused.current = false), onFocus: () => (paused.current = true), onBlur: () => (paused.current = false) };

  return (
    <section aria-roledescription="carousel" aria-label={t("bannersAria")} className="relative" {...hold}>
      <ul ref={track} className="no-scrollbar flex snap-x snap-mandatory overflow-x-auto rounded-[18px] tab:rounded-3xl">
        {banners.map((b, i) => (
          <li key={b.id} className="w-full shrink-0 snap-start" aria-roledescription="slide" aria-label={t("slideOf", { i: i + 1, n })}>
            <Link
              href={bannerHref(b)}
              tabIndex={i === index ? 0 : -1}
              className="relative flex h-[clamp(170px,calc(97.8px+18.52vw),240px)] flex-col justify-center overflow-hidden px-6 tab:h-[clamp(240px,calc(102.9px+17.86vw),360px)] tab:px-[clamp(72px,8vw,110px)]"
            >
              {b.image_url ? (
                // eslint-disable-next-line @next/next/no-img-element
                <img src={b.image_url} alt="" className="absolute inset-0 size-full object-cover" />
              ) : (
                <span className="bg-banner absolute inset-0" aria-hidden />
              )}
              <span className="relative max-w-[560px]">
                <span className="block text-[22px] font-extrabold leading-tight tracking-[-0.02em] tab:text-[32px] desk:text-[40px]">{b.title}</span>
                {b.subtitle && <span className="mt-1.5 block text-sm text-ink/80 tab:mt-3 tab:text-lg">{b.subtitle}</span>}
                <span className="mt-4 hidden h-11 items-center rounded-full bg-ink px-6 text-sm font-bold text-white tab:inline-flex">{t("bannerCta")}</span>
              </span>
            </Link>
          </li>
        ))}
      </ul>
      {n > 1 && (
        <>
          {(["prev", "next"] as const).map((d) => (
            <button
              key={d}
              type="button"
              onClick={() => go(index + (d === "prev" ? -1 : 1))}
              aria-label={t(d === "prev" ? "prevSlide" : "nextSlide")}
              className={cn(
                "absolute top-1/2 hidden size-11 -translate-y-1/2 items-center justify-center rounded-full bg-white shadow-[0_2px_8px_rgba(15,42,51,0.12)] hover:bg-neutral tab:flex",
                d === "prev" ? "left-4 desk:left-5" : "right-4 desk:right-5",
              )}
            >
              <Icon name={d === "prev" ? "chev-l" : "chev-r"} size={18} />
            </button>
          ))}
          <div className="mt-3 flex justify-center">
            {banners.map((b, i) => (
              <button
                key={b.id}
                type="button"
                onClick={() => go(i)}
                aria-label={t("slideOf", { i: i + 1, n })}
                aria-current={i === index}
                className="-my-2.5 flex h-11 items-center justify-center px-[5px]"
              >
                <span className={cn("block h-2 rounded-full transition-all", i === index ? "w-4 bg-primary" : "w-2 bg-line2")} />
              </button>
            ))}
          </div>
        </>
      )}
    </section>
  );
}
