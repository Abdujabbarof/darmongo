import { type NextRequest, NextResponse } from "next/server";
import { API_INTERNAL_URL } from "@/lib/api/server";
import type { Order } from "@/lib/api/types";
import { API_PREFIX, COOKIE_CUSTOMER } from "@/lib/constants";
import { type LatLng, routeFromOsrm } from "@/lib/route";

// S20 — kuryer yo‘li: filialdan yetkazish manziligacha ko‘chalar bo‘ylab (OSRM `route/v1/driving`).
// Brauzer koordinata yubormaydi: server buyurtmani mijoz tokeni bilan oladi (faqat o‘z buyurtmasi) — ochiq proksi emas,
// marshrut xizmati esa mijozning IP manzilini ko‘rmaydi.
// ROUTING_URL — runtime’da o‘qiladi (qayta yig‘ishsiz o‘zgaradi). Standart — OSRM demo serveri: faqat sinov uchun
// (soniyasiga ko‘pi bilan 1 so‘rov); ishga tushirishda o‘zimizning OSRM (deploy/README.md).
const routingUrl = () => (process.env["ROUTING_URL"] || "https://router.project-osrm.org").replace(/\/+$/, "");

// Bir xil filial→manzil uchun marshrut qayta so‘ralmaydi (har 10 soniyalik yangilanishda ham, boshqa oynada ham).
const TTL = 24 * 3600_000;
const MAX = 500;
const cache = new Map<string, { at: number; route: Promise<LatLng[] | null> }>();

function cachedRoute(from: LatLng, to: LatLng): Promise<LatLng[] | null> {
  const key = `${from[0].toFixed(5)},${from[1].toFixed(5)};${to[0].toFixed(5)},${to[1].toFixed(5)}`;
  const hit = cache.get(key);
  if (hit && Date.now() - hit.at < TTL) return hit.route;
  const oldest = cache.size >= MAX ? cache.keys().next().value : undefined;
  if (oldest !== undefined) cache.delete(oldest); // eng eskisi
  const route = osrm(from, to).then((r) => {
    if (!r) cache.delete(key); // xato keshlanmaydi — keyingi so‘rov qayta urinadi
    return r;
  });
  cache.set(key, { at: Date.now(), route });
  return route;
}

async function osrm(from: LatLng, to: LatLng): Promise<LatLng[] | null> {
  const url = `${routingUrl()}/route/v1/driving/${from[1]},${from[0]};${to[1]},${to[0]}?overview=full&geometries=geojson`;
  try {
    const res = await fetch(url, {
      headers: { Accept: "application/json", "User-Agent": "DarmonGo/1.0 (darmongo.uz)" },
      cache: "no-store",
      signal: AbortSignal.timeout(8000),
    });
    if (!res.ok) {
      console.error(`[route] OSRM ${res.status}`);
      return null;
    }
    return routeFromOsrm(await res.json(), from, to);
  } catch (e) {
    console.error("[route] OSRM:", e instanceof Error ? e.message : e);
    return null;
  }
}

const json = (status: number, error: string) => NextResponse.json({ error }, { status, headers: { "cache-control": "no-store" } });

export async function GET(req: NextRequest, ctx: { params: Promise<{ id: string }> }) {
  const { id } = await ctx.params;
  if (!/^\d{1,12}$/.test(id)) return json(404, "not_found");
  const token = req.cookies.get(COOKIE_CUSTOMER)?.value;
  if (!token) return json(401, "unauthorized");

  let order: Order;
  try {
    const r = await fetch(`${API_INTERNAL_URL}${API_PREFIX}/orders/${id}`, {
      headers: { Accept: "application/json", Authorization: `Bearer ${token}` },
      cache: "no-store",
    });
    if (r.status === 401 || r.status === 403 || r.status === 404) return json(r.status, r.status === 404 ? "not_found" : "unauthorized");
    if (!r.ok) return json(502, "network_error");
    order = (await r.json()) as Order;
  } catch {
    return json(502, "network_error");
  }
  if (order.fulfillment !== "delivery" || order.dest_lat === null || order.dest_lng === null) return json(404, "no_route");

  const points = await cachedRoute([order.branch.lat, order.branch.lng], [order.dest_lat, order.dest_lng]);
  if (!points) return json(503, "routing_unavailable");
  return NextResponse.json({ points }, { headers: { "cache-control": "private, max-age=3600" } });
}
