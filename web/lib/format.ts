// Narx, sana va matn formatlari (WEB_TZ §7). Bo‘linmas bo‘shliq — U+00A0.
const NBSP = " ";

export function groupThousands(n: number): string {
  const s = Math.round(n).toString();
  return s.replace(/\B(?=(\d{3})+(?!\d))/g, NBSP);
}

export function formatPrice(n: number, locale: string): string {
  return `${groupThousands(n)}${NBSP}${locale === "ru" ? "сум" : "so‘m"}`;
}

const UZ_MONTHS = ["yanvar", "fevral", "mart", "aprel", "may", "iyun", "iyul", "avgust", "sentabr", "oktabr", "noyabr", "dekabr"];
const RU_MONTHS = ["января", "февраля", "марта", "апреля", "мая", "июня", "июля", "августа", "сентября", "октября", "ноября", "декабря"];

function tashkentParts(d: Date) {
  const p = new Intl.DateTimeFormat("en-GB", {
    timeZone: "Asia/Tashkent",
    year: "numeric",
    month: "numeric",
    day: "numeric",
    hour: "2-digit",
    minute: "2-digit",
    hourCycle: "h23",
  }).formatToParts(d);
  const get = (t: string) => p.find((x) => x.type === t)?.value ?? "";
  return { y: get("year"), m: Number(get("month")), d: Number(get("day")), hh: get("hour"), mm: get("minute") };
}

/** «9-noyabr, 14:02» / «9 ноября, 14:02»; withYear — «9-noyabr 2026». */
export function formatDate(iso: string | Date, locale: string, opts: { time?: boolean; year?: boolean } = {}): string {
  const t = tashkentParts(typeof iso === "string" ? new Date(iso) : iso);
  const day = locale === "ru" ? `${t.d} ${RU_MONTHS[t.m - 1]}` : `${t.d}-${UZ_MONTHS[t.m - 1]}`;
  let out = day;
  if (opts.year) out += ` ${t.y}`;
  if (opts.time) out += `, ${t.hh}:${t.mm}`;
  return out;
}

/** Telefon havolasi uchun: «+998 71 200-00-00» → «+998712000000». */
export function telHref(phone: string): string {
  return `tel:${phone.replace(/[^\d+]/g, "")}`;
}

/** Filialgacha yo‘l — Yandex Xaritalar: joriy joydan `lat,lng` gacha (telefonda ilova bo‘lsa — ilovada; jurnal W-57). */
export function yandexRouteUrl(lat: number, lng: number): string {
  return `https://yandex.uz/maps/?rtext=~${lat},${lng}&rtt=auto`;
}

/** Kategoriya yoki mahsulot nomi tanlangan tilda. */
export function catName(c: { name_uz: string; name_ru: string }, locale: string): string {
  return locale === "ru" && c.name_ru ? c.name_ru : c.name_uz;
}

export function productName(p: { name: string; name_ru?: string }, locale: string): string {
  return locale === "ru" && p.name_ru ? p.name_ru : p.name;
}

/** Filial nomi panel uchun: «DarmonGo — Yunusobod (DG-01)» → «Yunusobod (DG-01)». */
export function shortBranchName(name: string): string {
  return name.replace(/^DarmonGo\s*[—–-]\s*/, "");
}

/** Masofa: «1,2 km» / «1,2 км» (vergul — ICU’ga bog‘liq emas). */
export function formatKm(v: number, locale: string): string {
  return `${v.toFixed(1).replace(".", ",")}\u00a0${locale === "ru" ? "км" : "km"}`;
}

/** «14:12» — Toshkent vaqti bilan. */
export function formatTime(iso: string | Date): string {
  const t = tashkentParts(typeof iso === "string" ? new Date(iso) : iso);
  return `${t.hh}:${t.mm}`;
}

/** Telefon: «+998 90 123-45-67» (server va brauzer uchun). */
export function formatPhone(v: string): string {
  const d = v.replace(/\D/g, "").replace(/^998/, "").slice(0, 9);
  if (!d) return "";
  const parts = [d.slice(0, 2), d.slice(2, 5), d.slice(5, 7), d.slice(7, 9)].filter(Boolean);
  return `+998 ${parts[0]}${parts[1] ? ` ${parts[1]}` : ""}${parts[2] ? `-${parts[2]}` : ""}${parts[3] ? `-${parts[3]}` : ""}`;
}

/** Toshkent kuni bo‘yicha: 0 — bugun, 1 — kecha, aks holda null. */
export function relDay(iso: string | Date, now: Date = new Date()): 0 | 1 | null {
  const key = (d: Date) => {
    const t = tashkentParts(d);
    return Date.UTC(Number(t.y), t.m - 1, t.d);
  };
  const diff = Math.round((key(now) - key(typeof iso === "string" ? new Date(iso) : iso)) / 86_400_000);
  return diff === 0 ? 0 : diff === 1 ? 1 : null;
}

/** «DarmonGo — Yunusobod (DG-01)» → «DarmonGo Yunusobod (DG-01)». */
export function branchDisplayName(name: string): string {
  return name.replace(/^DarmonGo\s*[—–-]\s*/, "DarmonGo ");
}
