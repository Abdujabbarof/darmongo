import Image from "next/image";

// Logotip — assets/brand (qo‘llanmadagi vektor, o‘zgartirilmaydi). 340 × 40.814.
const SRC = { color: "/brand/logo.svg", white: "/brand/logo-white.svg", ink: "/brand/logo-ink.svg" } as const;

export function Logo({ variant = "color", height = 26, className }: { variant?: keyof typeof SRC; height?: number; className?: string }) {
  const width = Math.round((340 / 40.814) * height);
  return (
    <Image
      src={SRC[variant]}
      alt="DarmonGo"
      width={width}
      height={height}
      unoptimized
      priority
      className={className}
      style={{ height, width: "auto" }}
    />
  );
}
