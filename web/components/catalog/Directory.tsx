import type { ReactNode } from "react";
import { Link } from "@/i18n/navigation";
import { DIGITS, LETTERS } from "@/lib/catalog";
import { cn } from "@/lib/cn";
import { Icon, type IconName } from "@/components/ui/Icon";

// Ma’lumotnoma bloklari: alifbo kataklari (S01, S05, S06, S11), nomlar ustunlarda, ma’lumot kartasi (S04, S07, S09, S12).

/** Alifbo: faol harf — siyoh fonda; bo‘sh harf — o‘chiq (bosilmaydi). `href(null)` — «Barchasi». */
export function AlphabetNav({
  active,
  href,
  available,
  digits = false,
  allLabel,
  size = 36,
  label,
}: {
  active: string | null;
  href: (letter: string | null) => string;
  available?: Set<string>;
  digits?: boolean;
  allLabel?: string;
  size?: 36 | 38;
  label: string;
}) {
  // Katak ustun kengligini to‘liq egallaydi (harflarda — kvadrat, «Barchasi»da — qator balandligi)
  const cell = "flex w-full items-center justify-center rounded-[10px] border text-sm font-semibold";
  const idle = size === 38 ? "border-line2 bg-white hover:border-ink3" : "border-transparent bg-neutral hover:bg-line";
  const letters = digits ? [...LETTERS, ...DIGITS] : LETTERS;
  // Kataklar to‘rda, blok kontent kengligini chetdan chetga egallaydi: ustunlar soni kenglikka qarab, katak `1fr` bilan cho‘ziladi
  // (mobilda kamida 44 px — bosish maydoni; ≥ 600 px da kamida 38 / 36 px, dizayndagi o‘lcham). Chapdan o‘ngga to‘ladi,
  // oxirgi qator birinchi ustundan boshlanadi; «Barchasi» — 2 katak (jurnal W-56).
  const cols = size === 38 ? "tab:grid-cols-[repeat(auto-fill,minmax(38px,1fr))]" : "tab:grid-cols-[repeat(auto-fill,minmax(36px,1fr))]";
  return (
    <nav aria-label={label}>
      <ul className={cn("grid grid-cols-[repeat(auto-fill,minmax(44px,1fr))] gap-1.5 tab:gap-2", cols)}>
        {allLabel && (
          <li className="col-span-2">
            <Link
              href={href(null)}
              aria-current={active === null ? "page" : undefined}
              className={cn(cell, "h-full px-2", active === null ? "border-ink bg-ink text-white" : idle)}
            >
              {allLabel}
            </Link>
          </li>
        )}
        {letters.map((l) => {
          const on = active === l;
          const off = available && !available.has(l);
          return (
            <li key={l}>
              {off ? (
                <span className={cn(cell, "aspect-square", idle, "text-ink3 opacity-60")} aria-disabled>
                  {l}
                </span>
              ) : (
                <Link href={href(l)} aria-current={on ? "page" : undefined} className={cn(cell, "aspect-square", on ? "border-ink bg-ink text-white" : idle)}>
                  {l}
                </Link>
              )}
            </li>
          );
        })}
      </ul>
    </nav>
  );
}

/** Nomlar ustunlarda (4 / 3 / 2 / 1) — o‘ngda son; `head` — guruh sarlavhasi (S05: «Pa», «Pi»…). */
export function NameColumns({ items }: { items: ({ href: string; label: string; count?: number | string } | { head: string })[] }) {
  return (
    <ul className="columns-1 gap-x-7 tab:columns-2 desk:columns-3 wide:columns-4" data-testid="name-columns">
      {items.map((i) =>
        "head" in i ? (
          <li key={`h:${i.head}`} className="break-after-avoid pb-1 pt-3 text-[15px] font-semibold first:pt-0">
            {i.head}
          </li>
        ) : (
          <li key={i.href} className="break-inside-avoid">
            <Link href={i.href} className="group flex min-h-11 items-center justify-between gap-3 tab:min-h-[30px]">
              <span className="min-w-0 truncate text-sm text-primary-d group-hover:underline">{i.label}</span>
              {i.count !== undefined && <span className="shrink-0 text-[13px] text-ink3">{i.count}</span>}
            </Link>
          </li>
        ),
      )}
    </ul>
  );
}

/** Ma’lumot kartasi: «Ta’sir qiluvchi modda: Paratsetamol», «Brend 1 — Germaniya». */
export function InfoCard({ title, text, href, icon = "blister" }: { title: string; text: ReactNode; href?: string; icon?: IconName }) {
  const body = (
    <>
      <span className="flex size-10 shrink-0 items-center justify-center rounded-full bg-white text-primary-d">
        <Icon name={icon} size={20} />
      </span>
      <span className="min-w-0 flex-1">
        <span className="block text-[15px] font-bold">{title}</span>
        <span className="mt-0.5 block text-xs leading-4 text-ink2">{text}</span>
      </span>
      {href && <Icon name="chev-r" size={16} className="shrink-0 text-primary-d" />}
    </>
  );
  const cls = "mb-6 flex min-h-[76px] items-center gap-3.5 rounded-[18px] bg-neutral px-4 py-3 tab:px-[18px]";
  return href ? (
    <Link href={href} className={cn(cls, "hover:bg-soft")} data-testid="info-card">
      {body}
    </Link>
  ) : (
    <div className={cls} data-testid="info-card">
      {body}
    </div>
  );
}

export function SectionTitle({ children, note, id }: { children: ReactNode; note?: string; id?: string }) {
  return (
    <div className="mb-5 flex flex-wrap items-baseline gap-x-3 gap-y-1">
      <h2 id={id} className="title-section">
        {children}
      </h2>
      {note && <span className="text-sm text-ink3">{note}</span>}
    </div>
  );
}
