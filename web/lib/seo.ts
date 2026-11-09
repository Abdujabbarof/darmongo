import type { Metadata } from "next";

export const SITE_URL = process.env["NEXT_PUBLIC_SITE_URL"] ?? "http://localhost:3000";

/** canonical va hreflang: `path` — prefikssiz yo‘l ("/kontaktlar"). */
export function alternates(path: string, locale: string): Metadata["alternates"] {
  const clean = path === "/" ? "" : path;
  const uz = `${SITE_URL}${clean || "/"}`;
  const ru = `${SITE_URL}/ru${clean}`;
  return { canonical: locale === "ru" ? ru : uz, languages: { uz, ru, "x-default": uz } };
}
