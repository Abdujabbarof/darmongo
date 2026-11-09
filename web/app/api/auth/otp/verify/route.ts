import { type NextRequest, NextResponse } from "next/server";
import { API_INTERNAL_URL } from "@/lib/api/server";
import { forbiddenOrigin, jwtMaxAge, originAllowed, tokenCookie } from "@/lib/api/bff";
import { API_PREFIX, COOKIE_CUSTOMER } from "@/lib/constants";

// SMS kodni tekshirish: token httpOnly cookie’ga yoziladi, brauzerga tokensiz javob qaytadi.
export async function POST(req: NextRequest) {
  if (!originAllowed(req)) return forbiddenOrigin();
  let upstream: Response;
  try {
    upstream = await fetch(`${API_INTERNAL_URL}${API_PREFIX}/auth/otp/verify`, {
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
  const { access_token: token, token_type: _t, ...rest } = data;
  void _t;
  const res = NextResponse.json(rest);
  res.cookies.set(tokenCookie(COOKIE_CUSTOMER, token as string, jwtMaxAge(token as string, 30 * 24 * 3600)));
  return res;
}
