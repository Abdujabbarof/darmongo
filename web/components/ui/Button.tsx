import { cn } from "@/lib/cn";
import type { ButtonHTMLAttributes, ReactNode } from "react";

// Tugma turlari — core.py `btn()`: primary (yozuv siyoh, D-53), dark, outline, soft, ghost, danger.
export type ButtonKind = "primary" | "dark" | "outline" | "soft" | "ghost" | "danger";
export type ButtonSize = "sm" | "md" | "lg";

const KIND: Record<ButtonKind, string> = {
  primary: "bg-primary text-ink hover:bg-[#3fc3d4] active:bg-[#36b6c7]",
  dark: "bg-ink text-white hover:bg-[#1b3a44]",
  outline: "bg-white text-ink border border-line2 hover:border-ink3",
  soft: "bg-soft text-primary-d hover:bg-tint/60",
  ghost: "bg-transparent text-primary-d hover:bg-soft",
  danger: "bg-danger-t text-danger hover:bg-[#fbdede]",
};
const SIZE: Record<ButtonSize, string> = {
  sm: "min-h-11 tab:min-h-[38px] px-4 text-[13px]",
  md: "min-h-11 px-5 text-sm",
  lg: "min-h-12 tab:min-h-[50px] px-6 text-[15px]",
};

export function buttonClass(kind: ButtonKind = "primary", size: ButtonSize = "md", extra?: string) {
  return cn(
    "inline-flex items-center justify-center gap-2 rounded-full font-bold leading-tight text-center transition-colors",
    "disabled:opacity-50 disabled:pointer-events-none select-none",
    KIND[kind],
    SIZE[size],
    extra,
  );
}

export function Button({
  kind = "primary",
  size = "md",
  className,
  children,
  type = "button",
  ...rest
}: { kind?: ButtonKind; size?: ButtonSize; children: ReactNode } & ButtonHTMLAttributes<HTMLButtonElement>) {
  return (
    <button type={type} className={buttonClass(kind, size, className)} {...rest}>
      {children}
    </button>
  );
}
