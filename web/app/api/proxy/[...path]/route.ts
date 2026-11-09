import { type NextRequest, NextResponse } from "next/server";
import { API_INTERNAL_URL } from "@/lib/api/server";
import { forbiddenOrigin, originAllowed } from "@/lib/api/bff";
import { API_PREFIX, COOKIE_CUSTOMER, COOKIE_STAFF } from "@/lib/constants";

// BFF (D-59): brauzer faqat shu yo‘l orqali backend’ga murojaat qiladi; token httpOnly cookie’dan qo‘shiladi.
// Token qaytaradigan yo‘llar bu yerda yopiq — ular /api/auth/* orqali ishlaydi.
const BLOCKED = new Set(["auth/otp/verify", "admin/auth/login"]);
const FORWARD_HEADERS = ["content-type", "accept", "accept-language", "idempotency-key"];

async function handle(req: NextRequest, ctx: { params: Promise<{ path: string[] }> }) {
  const { path } = await ctx.params;
  const joined = path.map(encodeURIComponent).join("/");
  if (BLOCKED.has(path.join("/"))) {
    return NextResponse.json({ error: "not_found", message: "Bu yo‘l /api/auth orqali ishlaydi" }, { status: 404 });
  }
  if (!originAllowed(req)) return forbiddenOrigin();

  const isStaff = path[0] === "admin";
  const token = req.cookies.get(isStaff ? COOKIE_STAFF : COOKIE_CUSTOMER)?.value;
  const headers = new Headers();
  for (const h of FORWARD_HEADERS) {
    const v = req.headers.get(h);
    if (v) headers.set(h, v);
  }
  if (token) headers.set("authorization", `Bearer ${token}`);

  const hasBody = !["GET", "HEAD"].includes(req.method);
  let upstream: Response;
  try {
    upstream = await fetch(`${API_INTERNAL_URL}${API_PREFIX}/${joined}${req.nextUrl.search}`, {
      method: req.method,
      headers,
      body: hasBody ? await req.arrayBuffer() : undefined,
      cache: "no-store",
    });
  } catch {
    return NextResponse.json({ error: "network_error", message: "API bilan aloqa yo‘q" }, { status: 502 });
  }

  const res = new NextResponse(upstream.status === 204 ? null : await upstream.arrayBuffer(), {
    status: upstream.status,
    headers: { "content-type": upstream.headers.get("content-type") ?? "application/json", "cache-control": "no-store" },
  });
  // Token eskirgan yoki bekor qilingan — cookie’ni tozalaymiz, UI kirish sahifasiga yo‘naltiradi.
  if (upstream.status === 401 && token) res.cookies.delete(isStaff ? COOKIE_STAFF : COOKIE_CUSTOMER);
  return res;
}

export { handle as GET, handle as POST, handle as PUT, handle as PATCH, handle as DELETE };
