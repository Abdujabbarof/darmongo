import createIntlMiddleware from "next-intl/middleware";
import { NextResponse, type NextRequest } from "next/server";
import { routing } from "./i18n/routing";
import { COOKIE_CUSTOMER, COOKIE_STAFF } from "./lib/constants";

// Next.js 16 da middleware.ts → proxy.ts deb nomlangan (vazifasi o‘sha).
// 1) /admin/* — xodim cookie’si bo‘lmasa /admin/kirish ga;
// 2) /profil, /rasmiylashtirish, /buyurtma (va /ru/…) — mijoz cookie’si bo‘lmasa /kirish?next=… ga;
// 3) qolganlari — next-intl (uz prefikssiz, ru — /ru).
const intl = createIntlMiddleware(routing);

export function proxy(req: NextRequest) {
  const { pathname, search } = req.nextUrl;

  if (pathname === "/admin" || pathname.startsWith("/admin/")) {
    const isLogin = pathname === "/admin/kirish";
    if (!isLogin && !req.cookies.has(COOKIE_STAFF)) {
      return NextResponse.redirect(new URL("/admin/kirish", req.url));
    }
    return NextResponse.next();
  }

  const m = pathname.match(/^(\/ru)?\/(profil|rasmiylashtirish|buyurtma)(\/|$)/);
  if (m && !req.cookies.has(COOKIE_CUSTOMER)) {
    const url = new URL(`${m[1] ?? ""}/kirish`, req.url);
    url.searchParams.set("next", pathname + search);
    return NextResponse.redirect(url);
  }

  return intl(req);
}

export const config = {
  // api, Next ichki fayllari va kengaytmali fayllar (rasm, svg, robots.txt …) bundan mustasno
  matcher: ["/((?!api|_next|_vercel|.*\\..*).*)"],
};
