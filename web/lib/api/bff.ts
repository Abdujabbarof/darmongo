import "server-only";
import { NextResponse, type NextRequest } from "next/server";

/** CSRF himoyasi: holat o‘zgartiruvchi so‘rovda Origin shu saytning o‘zi bo‘lishi shart. */
export function originAllowed(req: NextRequest): boolean {
  if (req.method === "GET" || req.method === "HEAD" || req.method === "OPTIONS") return true;
  const origin = req.headers.get("origin");
  if (!origin) return false;
  const host = req.headers.get("x-forwarded-host") ?? req.headers.get("host");
  try {
    const o = new URL(origin);
    if (host && o.host === host) return true;
    const site = process.env["NEXT_PUBLIC_SITE_URL"]; // runtime’da o‘qiladi (build’da qotirilmaydi)
    return !!site && o.origin === new URL(site).origin;
  } catch {
    return false;
  }
}

export function forbiddenOrigin() {
  return NextResponse.json({ error: "forbidden", message: "Origin tekshiruvidan o‘tmadi" }, { status: 403 });
}

/** JWT ichidagi exp (soniya) — cookie muddati token muddatiga teng bo‘lsin. */
export function jwtMaxAge(token: string, fallbackSec: number): number {
  try {
    const payload = JSON.parse(Buffer.from(token.split(".")[1], "base64url").toString("utf8")) as { exp?: number };
    if (payload.exp) return Math.max(60, payload.exp - Math.floor(Date.now() / 1000));
  } catch {
    /* noop */
  }
  return fallbackSec;
}

export function tokenCookie(name: string, token: string, maxAge: number) {
  return {
    name,
    value: token,
    httpOnly: true,
    sameSite: "lax" as const,
    secure: process.env.COOKIE_SECURE === "true",
    path: "/",
    maxAge,
  };
}
