import { hasLocale } from "next-intl";
import { getRequestConfig } from "next-intl/server";
import { cookies } from "next/headers";
import { routing } from "./routing";

export default getRequestConfig(async ({ requestLocale }) => {
  // /admin — [locale] segmentidan tashqarida: til saytda tanlangan NEXT_LOCALE cookie’sidan olinadi.
  const requested = (await requestLocale) ?? (await cookies()).get("NEXT_LOCALE")?.value;
  const locale = hasLocale(routing.locales, requested) ? requested : routing.defaultLocale;
  return {
    locale,
    timeZone: "Asia/Tashkent",
    messages: (await import(`../messages/${locale}.json`)).default,
  };
});
