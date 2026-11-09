"use client";

import { useId, useState } from "react";
import { Link } from "@/i18n/navigation";
import { Icon } from "@/components/ui/Icon";

/** S02 mobil qatori: ichki bo‘limlari bo‘lsa — shu yerda ochiladi (2-daraja), bo‘lmasa — toifa sahifasiga havola. */
export function CategoryRow({
  slug,
  name,
  sub,
  items,
  allLabel,
}: {
  slug: string;
  name: string;
  sub: string;
  items: { slug: string; name: string; products: number }[];
  allLabel: string;
}) {
  const [open, setOpen] = useState(false);
  const id = useId();
  const head = (
    <>
      <span className="img-placeholder size-10 shrink-0 rounded-xl" aria-hidden />
      <span className="min-w-0 flex-1">
        <span className="block truncate text-[15px] font-bold">{name}</span>
        <span className="block text-xs text-ink3">{sub}</span>
      </span>
      <Icon name={items.length ? (open ? "chev-u" : "chev-d") : "chev-r"} size={16} className="shrink-0 text-ink2" />
    </>
  );
  const cls = "flex min-h-16 w-full items-center gap-3.5 px-3 py-2 text-left";
  return (
    <li className="rounded-2xl border border-line">
      {items.length ? (
        <button type="button" aria-expanded={open} aria-controls={id} onClick={() => setOpen(!open)} className={cls}>
          {head}
        </button>
      ) : (
        <Link href={`/katalog/${slug}`} className={cls}>
          {head}
        </Link>
      )}
      {items.length > 0 && (
        <ul id={id} hidden={!open} className="border-t border-line px-3 py-1.5">
          <li>
            <Link href={`/katalog/${slug}`} className="flex min-h-11 items-center text-sm font-semibold text-primary-d">
              {allLabel}
            </Link>
          </li>
          {items.map((s) => (
            <li key={s.slug}>
              <Link href={`/katalog/${s.slug}`} className="flex min-h-11 items-center justify-between gap-3 text-sm">
                {s.name}
                <span className="text-xs text-ink3">{s.products}</span>
              </Link>
            </li>
          ))}
        </ul>
      )}
    </li>
  );
}
