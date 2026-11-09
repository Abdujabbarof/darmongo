import { defineRouting } from "next-intl/routing";

// O‘zbekcha — standart, prefikssiz (/katalog); ruscha — /ru/katalog.
export const routing = defineRouting({
  locales: ["uz", "ru"],
  defaultLocale: "uz",
  localePrefix: "as-needed",
  localeCookie: { name: "NEXT_LOCALE", maxAge: 60 * 60 * 24 * 365 },
});

export type Locale = (typeof routing.locales)[number];
