// Tilni almashtirib to‘liq yuklash (server qobig‘i yangi tilda chiziladi).
// NEXT_LOCALE cookie ham yangilanadi — aks holda next-intl prefikssiz yo‘lni eski tilga (/ru) qaytaradi.
export function assignWithLocale(lang: string, path: string) {
  const secure = location.protocol === "https:" ? "; Secure" : "";
  document.cookie = `NEXT_LOCALE=${lang}; Path=/; Max-Age=${60 * 60 * 24 * 365}; SameSite=Lax${secure}`;
  const p = lang === "ru" ? `/ru${path === "/" ? "" : path}` : path;
  window.location.assign(p);
}
