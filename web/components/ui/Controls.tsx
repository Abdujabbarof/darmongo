"use client";

import { useId, type InputHTMLAttributes, type ReactNode } from "react";
import { useTranslations } from "next-intl";
import { cn } from "@/lib/cn";
import { Icon } from "./Icon";

/** Segment (core.py `seg`): radio guruh — strelkalar bilan almashtiriladi. */
export function Segment<T extends string>({
  value,
  onChange,
  items,
  label,
  size = "md",
  className,
  testId,
}: {
  value: T;
  onChange: (v: T) => void;
  items: { value: T; label: ReactNode; disabled?: boolean }[];
  label: string;
  size?: "md" | "lg";
  className?: string;
  testId?: string;
}) {
  const name = useId();
  return (
    <div
      role="radiogroup"
      aria-label={label}
      data-testid={testId}
      className={cn("flex gap-1 rounded-full border border-line bg-neutral p-1", size === "lg" ? "h-11 tab:h-[46px]" : "h-10 tab:h-11", className)}
    >
      {items.map((it) => {
        const on = it.value === value;
        return (
          <label
            key={it.value}
            className={cn(
              "relative flex min-w-0 flex-1 cursor-pointer items-center justify-center rounded-full px-2 text-center text-[13px] leading-tight has-[:focus-visible]:outline has-[:focus-visible]:outline-2 has-[:focus-visible]:outline-primary-d",
              on ? "border border-line2 bg-white font-bold text-ink" : "text-ink2 hover:text-ink",
              it.disabled && "cursor-not-allowed opacity-50",
            )}
          >
            <input
              type="radio"
              name={name}
              value={it.value}
              checked={on}
              disabled={it.disabled}
              onChange={() => onChange(it.value)}
              className="sr-only"
            />
            <span className="truncate">{it.label}</span>
          </label>
        );
      })}
    </div>
  );
}

/** Miqdor tanlagich (core.py `qty`). */
export function QtyStepper({
  value,
  onChange,
  min = 1,
  max = 99,
  size = "md",
  label,
  className,
}: {
  value: number;
  onChange: (v: number) => void;
  min?: number;
  max?: number;
  size?: "sm" | "md" | "lg";
  label: string;
  className?: string;
}) {
  const t = useTranslations("common");
  // Mobil — ixcham (44 / 40 / 38), tugmalarning bosish maydoni tap-44 bilan 44 px
  const h = size === "lg" ? "h-11 tab:h-12" : size === "md" ? "h-10 tab:h-11" : "h-[38px] tab:h-10";
  return (
    <div role="group" aria-label={label} className={cn("flex shrink-0 items-center rounded-full border border-line2 bg-white", h, className)}>
      <button
        type="button"
        onClick={() => onChange(Math.max(min, value - 1))}
        disabled={value <= min}
        aria-label={t("decrease")}
        className="tap-44 relative flex h-full w-11 items-center justify-center rounded-full disabled:text-ink3"
      >
        <Icon name="minus" size={16} />
      </button>
      <span aria-live="polite" className="min-w-6 flex-1 text-center text-[15px] font-bold tabular-nums">
        {value}
      </span>
      <button
        type="button"
        onClick={() => onChange(Math.min(max, value + 1))}
        disabled={value >= max}
        aria-label={t("increase")}
        className="tap-44 relative flex h-full w-11 items-center justify-center rounded-full disabled:text-ink3"
      >
        <Icon name="plus" size={16} />
      </button>
    </div>
  );
}

/** Belgilash katagi (core.py `checkbox`). */
export function Checkbox({
  checked,
  onChange,
  children,
  className,
  testId,
  ...rest
}: {
  checked: boolean;
  onChange: (v: boolean) => void;
  children?: ReactNode;
  className?: string;
  testId?: string;
} & Omit<InputHTMLAttributes<HTMLInputElement>, "onChange" | "checked" | "type" | "children">) {
  return (
    <label className={cn("flex min-h-11 cursor-pointer items-center gap-2.5 text-[13px] tab:min-h-8", className)}>
      <span className="relative flex size-[18px] shrink-0">
        <input
          type="checkbox"
          checked={checked}
          onChange={(e) => onChange(e.target.checked)}
          data-testid={testId}
          className="peer size-[18px] cursor-pointer appearance-none rounded-[5px] border-[1.4px] border-line2 bg-white checked:border-primary checked:bg-primary focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-primary-d"
          {...rest}
        />
        <Icon name="check" size={14} strokeWidth={2.4} className="pointer-events-none absolute left-0.5 top-0.5 hidden text-ink peer-checked:block" />
      </span>
      {children && <span className="min-w-0">{children}</span>}
    </label>
  );
}

/** Radio doirasi (core.py `radio`) — faqat ko‘rinish; asl input ota elementda. */
export function RadioDot({ on, disabled }: { on: boolean; disabled?: boolean }) {
  return (
    <span
      aria-hidden
      className={cn(
        "flex size-5 shrink-0 items-center justify-center rounded-full border-2 bg-white",
        on ? "border-primary-d" : disabled ? "border-line" : "border-line2",
      )}
    >
      {on && <span className="size-2.5 rounded-full bg-primary-d" />}
    </span>
  );
}

/** Matn maydoni yorlig‘i bilan (core.py `input(label=…)`). */
export function Field({
  label,
  error,
  hint,
  className,
  inputClassName,
  icon,
  multiline,
  ...rest
}: {
  label?: ReactNode;
  error?: string | null;
  hint?: ReactNode;
  className?: string;
  inputClassName?: string;
  icon?: "search" | "pin";
  multiline?: boolean;
} & InputHTMLAttributes<HTMLInputElement> & { rows?: number; ref?: React.Ref<HTMLInputElement> }) {
  const genId = useId();
  const id = rest.id ?? genId;
  const errId = `${id}-err`;
  const base = cn(
    "w-full rounded-[14px] border bg-white px-4 text-[15px] placeholder:text-ink3 focus:outline-none disabled:bg-neutral disabled:text-ink2",
    // Xato bo‘lsa ramka fokusda ham qizil qoladi (xatoga aylantirilganda foydalanuvchi qaysi maydonligini ko‘rsin)
    error ? "border-danger" : "border-line2 focus:border-primary-d",
    icon && "pl-11",
    inputClassName,
  );
  return (
    <div className={className}>
      {label && (
        <label htmlFor={id} className="mb-1.5 block text-[13px] text-ink2">
          {label}
        </label>
      )}
      <div className="relative">
        {icon && <Icon name={icon} size={18} className="pointer-events-none absolute left-4 top-1/2 -translate-y-1/2 text-ink2" />}
        {multiline ? (
          <textarea
            id={id}
            aria-invalid={!!error || undefined}
            aria-describedby={error ? errId : undefined}
            className={cn(base, "min-h-[76px] resize-y py-3 leading-5")}
            {...(rest as unknown as InputHTMLAttributes<HTMLTextAreaElement>)}
          />
        ) : (
          <input id={id} aria-invalid={!!error || undefined} aria-describedby={error ? errId : undefined} className={cn(base, "h-11 tab:h-12")} {...rest} />
        )}
      </div>
      {error && (
        <p id={errId} className="mt-1.5 text-xs text-danger">
          {error}
        </p>
      )}
      {hint && !error && <p className="mt-1.5 text-xs text-ink2">{hint}</p>}
    </div>
  );
}
