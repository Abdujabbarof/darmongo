// Kirishni talab qiladigan yo‘llar: fonda oldindan yuklanmaydi (prefetch) — mehmon uchun baribir /kirish ga yo‘naltiriladi.
const PRIVATE = ["/profil", "/kirish", "/rasmiylashtirish", "/buyurtma"];

export function isPrivate(href: string): boolean {
  return PRIVATE.some((p) => href === p || href.startsWith(`${p}/`) || href.startsWith(`${p}?`));
}
