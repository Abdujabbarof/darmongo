import type { ReactNode, TdHTMLAttributes, ThHTMLAttributes } from "react";
import { cn } from "@/lib/cn";
import type { BadgeKind } from "@/lib/admin";
import { Icon } from "@/components/ui/Icon";

// Admin panel bloklari — design/source/admin.py: card (oq, rx 20), table (sarlavha qatori neutral, rx 12), badge, chip.

export function Card({ title, link, children, className, testId }: { title?: ReactNode; link?: ReactNode; children: ReactNode; className?: string; testId?: string }) {
  return (
    <section className={cn("min-w-0 rounded-[20px] bg-white p-3 pb-5 tab:p-3 tab:pb-5", className)} data-testid={testId}>
      {(title || link) && (
        <div className="flex min-h-11 items-center justify-between gap-3 px-2.5 pb-1 pt-1.5">
          {title && <h2 className="text-base font-semibold">{title}</h2>}
          {link && <div className="text-right text-[13px] text-primary-d">{link}</div>}
        </div>
      )}
      {children}
    </section>
  );
}

const BADGE: Record<BadgeKind, string> = {
  info: "bg-neutral text-ink",
  soft: "bg-soft text-primary-d",
  rx: "border-[1.2px] border-danger bg-white text-danger",
};

export function Badge({ kind, children, size = 11, testId }: { kind: BadgeKind; children: ReactNode; size?: 11 | 12 | 13; testId?: string }) {
  return (
    <span
      className={cn("inline-flex h-[22px] shrink-0 items-center whitespace-nowrap rounded-md px-[7px] font-bold leading-none", BADGE[kind])}
      style={{ fontSize: size }}
      data-testid={testId}
    >
      {children}
    </span>
  );
}

/** Filtr chipi (core.py `chip`): faol — siyoh fon, oq yozuv. */
export function FilterChip({
  on,
  onClick,
  children,
  count,
  testId,
}: {
  on: boolean;
  onClick: () => void;
  children: ReactNode;
  count?: number;
  testId?: string;
}) {
  return (
    <button
      type="button"
      aria-pressed={on}
      onClick={onClick}
      data-testid={testId}
      className={cn(
        "flex h-11 shrink-0 items-center gap-1.5 whitespace-nowrap rounded-full border px-[15px] text-[13px] tab:h-[34px]",
        on ? "border-ink bg-ink font-semibold text-white" : "border-line2 bg-white hover:border-ink3",
      )}
    >
      {children}
      {count !== undefined && <span className={on ? "text-white/70" : "text-ink3"}>{count}</span>}
    </button>
  );
}

/** Qidiruv maydoni (core.py `input(icon="search")`, balandligi 44). */
export function SearchInput({ value, onChange, placeholder, className, testId }: { value: string; onChange: (v: string) => void; placeholder: string; className?: string; testId?: string }) {
  return (
    <label className={cn("relative block", className)}>
      <span className="sr-only">{placeholder}</span>
      <Icon name="search" size={18} className="pointer-events-none absolute left-4 top-1/2 -translate-y-1/2 text-ink2" />
      <input
        type="search"
        value={value}
        onChange={(e) => onChange(e.target.value)}
        placeholder={placeholder}
        data-testid={testId}
        className="h-11 w-full rounded-[14px] border border-line2 bg-white pl-11 pr-4 text-sm placeholder:text-ink3 focus:border-primary-d focus:outline-none"
      />
    </label>
  );
}

/** Jadval qobig‘i: tor ekranda karta ichida gorizontal aylanadi (sahifa emas). */
export function Table({ children, className, testId, minWidth }: { children: ReactNode; className?: string; testId?: string; minWidth?: number }) {
  return (
    <div className={cn("overflow-x-auto", className)}>
      <table className="w-full border-separate border-spacing-0 text-sm" style={minWidth ? { minWidth } : undefined} data-testid={testId}>
        {children}
      </table>
    </div>
  );
}

export function Th({ className, align, ...rest }: ThHTMLAttributes<HTMLTableCellElement> & { align?: "left" | "right" }) {
  return (
    <th
      scope="col"
      className={cn(
        "h-[42px] whitespace-nowrap bg-neutral px-[9px] text-xs font-semibold text-ink2 first:rounded-l-xl first:pl-[18px] last:rounded-r-xl last:pr-[18px]",
        align === "right" ? "text-right" : "text-left",
        className,
      )}
      {...rest}
    />
  );
}

export function Td({ className, align, ...rest }: TdHTMLAttributes<HTMLTableCellElement> & { align?: "left" | "right" }) {
  return (
    <td
      className={cn(
        "h-[54px] border-b border-line px-[9px] py-2 first:pl-[18px] last:pr-[18px]",
        align === "right" ? "text-right" : "text-left",
        className,
      )}
      {...rest}
    />
  );
}

/** Yuklanish, bo‘sh va xato holatlari — karta ichida. */
export function TableState({ kind, text, onRetry, retryLabel }: { kind: "loading" | "empty" | "error"; text: string; onRetry?: () => void; retryLabel?: string }) {
  return (
    <div className="flex min-h-40 flex-col items-center justify-center gap-3 px-4 py-8 text-center text-sm text-ink2" role={kind === "error" ? "alert" : "status"} data-testid={`state-${kind}`}>
      {kind === "loading" ? <span className="size-6 animate-spin rounded-full border-2 border-line2 border-t-primary-d" aria-hidden /> : null}
      <p>{text}</p>
      {onRetry && (
        <button type="button" onClick={onRetry} className="min-h-11 rounded-full border border-line2 bg-white px-5 font-bold text-ink hover:border-ink3">
          {retryLabel}
        </button>
      )}
    </div>
  );
}

/** Ogohlantirish bloki (A04 narx, A08 qator xatosi): danger-t fon, alert ikonkasi. */
export function Alert({ children, kind = "danger", testId }: { children: ReactNode; kind?: "danger" | "info"; testId?: string }) {
  return (
    <div role="alert" className={cn("flex gap-3 rounded-[14px] px-3.5 py-3 text-[13px] leading-[18px]", kind === "danger" ? "bg-danger-t" : "bg-soft")} data-testid={testId}>
      <Icon name="alert" size={16} className={cn("mt-px shrink-0", kind === "danger" ? "text-danger" : "text-primary-d")} />
      <div className="min-w-0">{children}</div>
    </div>
  );
}

/** Pastki izoh (core.py `note`). */
export function Note({ children, className }: { children: ReactNode; className?: string }) {
  return <p className={cn("text-[11px] leading-4 text-ink3", className)}>{children}</p>;
}
