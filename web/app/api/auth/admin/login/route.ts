import { type NextRequest, NextResponse } from "next/server";
import { API_INTERNAL_URL } from "@/lib/api/server";
import { forbiddenOrigin, jwtMaxAge, originAllowed, tokenCookie } from "@/lib/api/bff";
import { API_PREFIX, COOKIE_STAFF } from "@/lib/constants";

// Xodim kirishi: token httpOnly cookie’ga (dg_staff), brauzerga — faqat foydalanuvchi ma’lumoti.
export async function POST(req: NextRequest) {
  if (!originAllowed(req)) return forbiddenOrigin();
  let upstream: Response;
  try {
    upstream = await fetch(`${API_INTERNAL_URL}${API_PREFIX}/admin/auth/login`, {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: await req.text(),
      cache: "no-store",
    });
  } catch {
    return NextResponse.json({ error: "network_error", message: "API bilan aloqa yo‘q" }, { status: 502 });
  }
  const data = (await upstream.json().catch(() => ({}))) as Record<string, unknown>;
  if (!upstream.ok || typeof data.access_token !== "string") {
    return NextResponse.json(data, { status: upstream.ok ? 502 : upstream.status });
  }
  const token = data.access_token;
  const res = NextResponse.json({ user: data.user });
  res.cookies.set(tokenCookie(COOKIE_STAFF, token, jwtMaxAge(token, 12 * 3600)));
  return res;
}
