import { type NextRequest, NextResponse } from "next/server";
import { API_INTERNAL_URL } from "@/lib/api/server";
import { forbiddenOrigin, jwtMaxAge, originAllowed, tokenCookie } from "@/lib/api/bff";
import { API_PREFIX, COOKIE_STAFF } from "@/lib/constants";

// Xodim kirishi (A01): token httpOnly cookie’ga (dg_staff), brauzerga — faqat foydalanuvchi ma’lumoti.
// «Shu qurilmada eslab qolish» (remember): belgilansa — cookie token muddatigacha, aks holda brauzer yopilguncha (sessiya cookie’si).
export async function POST(req: NextRequest) {
  if (!originAllowed(req)) return forbiddenOrigin();
  const input = (await req.json().catch(() => ({}))) as { username?: unknown; password?: unknown; remember?: unknown };
  let upstream: Response;
  try {
    upstream = await fetch(`${API_INTERNAL_URL}${API_PREFIX}/admin/auth/login`, {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({ username: input.username, password: input.password }),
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
  const cookie = tokenCookie(COOKIE_STAFF, token, jwtMaxAge(token, 12 * 3600));
  res.cookies.set(input.remember === false ? { ...cookie, maxAge: undefined } : cookie);
  return res;
}
