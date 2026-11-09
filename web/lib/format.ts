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
