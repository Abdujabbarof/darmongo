/**
 * `?next=` qiymatini xavfsiz ichki yo‘lga aylantirish (ochiq yo‘naltirish yo‘q).
 * Til prefiksi (/ru) olib tashlanadi — next-intl navigatsiyasi uni o‘zi qo‘shadi.
 */
export function safeNext(raw: string | string[] | undefined | null, fallback = "/profil"): string {
  const v = Array.isArray(raw) ? raw[0] : raw;
  if (!v || !v.startsWith("/") || v.startsWith("//") || v.includes("\\")) return fallback;
  const stripped = v.replace(/^\/ru(?=\/|\?|$)/, "") || "/";
  if (/^\/(kirish|api|admin)(\/|\?|$)/.test(stripped)) return fallback;
  return stripped.startsWith("/") ? stripped : `/${stripped}`;
}
