import { Onest, Outfit } from "next/font/google";

// Outfit (D-53) kirill harflarini qo‘llamaydi — rus matni uchun shakli yaqin Onest zaxira shrift sifatida ulanadi.
export const outfit = Outfit({ subsets: ["latin", "latin-ext"], weight: ["400", "500", "600", "700", "800"], variable: "--font-outfit", display: "swap" });
export const onest = Onest({ subsets: ["cyrillic"], weight: ["400", "500", "600", "700", "800"], variable: "--font-onest", display: "swap", preload: false });
