import { type NextRequest, NextResponse } from "next/server";
import { forbiddenOrigin, originAllowed } from "@/lib/api/bff";
import { COOKIE_ADMIN_BRANCH, COOKIE_CUSTOMER, COOKIE_STAFF } from "@/lib/constants";

// Chiqish: { "scope": "customer" | "staff" } — mos cookie o‘chiriladi.
export async function POST(req: NextRequest) {
  if (!originAllowed(req)) return forbiddenOrigin();
  const body = (await req.json().catch(() => ({}))) as { scope?: string };
  const res = NextResponse.json({ ok: true });
  if (body.scope === "staff") {
    res.cookies.delete(COOKIE_STAFF);
    res.cookies.delete(COOKIE_ADMIN_BRANCH);
  } else res.cookies.delete(COOKIE_CUSTOMER);
  return res;
}
