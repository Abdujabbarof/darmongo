import { cn } from "@/lib/cn";

/**
 * Mahsulot miniatyurasi (S14, S15, S18, S22–S24, M4, M5). Foto bo‘lsa — oq fonda, ramkani to‘ldiradi (cover),
 * ingichka chegara bilan; bo‘lmasa — dizayndagi joy egallovchi blok. Fotolar kvadrat va mahsulot atrofida oq joy bor,
 * shuning uchun cover qutini kesmaydi (jurnal §35, W-59). `className` — o‘lcham va radius.
 */
export function ProductThumb({ src, className }: { src?: string | null; className: string }) {
  return src ? (
    // eslint-disable-next-line @next/next/no-img-element
    <img src={src} alt="" loading="lazy" className={cn("block shrink-0 border border-line bg-white object-cover", className)} />
  ) : (
    <span aria-hidden className={cn("img-placeholder block shrink-0", className)} />
  );
}
