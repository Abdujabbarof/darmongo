// S20 — kuryer yo‘li (dizayn `map_box(route=…)`): filialdan uygacha ko‘chalar bo‘ylab chiziq. Nuqtalar — [lat, lng].
// Marshrutni Next serveri oladi (`/api/order-route/{id}`, OSRM); bu fayl brauzer va server uchun umumiy.
export type LatLng = [number, number];

/** OSRM javobidagi [lng, lat] lar → [lat, lng]; filial va uy nuqtalari chetlariga qo‘shiladi (OSRM eng yaqin ko‘chadan boshlaydi). */
export function routeFromOsrm(json: unknown, from: LatLng, to: LatLng): LatLng[] | null {
  const r = json as { code?: string; routes?: { geometry?: { coordinates?: unknown } }[] } | null;
  const coords = r?.code === "Ok" ? r.routes?.[0]?.geometry?.coordinates : undefined;
  if (!Array.isArray(coords) || coords.length < 2) return null;
  const pts: LatLng[] = [];
  for (const c of coords) {
    if (!Array.isArray(c) || typeof c[0] !== "number" || typeof c[1] !== "number") return null;
    pts.push([round(c[1]), round(c[0])]);
  }
  const same = (a: LatLng, b: LatLng) => a[0] === b[0] && a[1] === b[1];
  const a: LatLng = [round(from[0]), round(from[1])];
  const b: LatLng = [round(to[0]), round(to[1])];
  if (!same(pts[0], a)) pts.unshift(a);
  if (!same(pts[pts.length - 1], b)) pts.push(b);
  return pts;
}

const round = (v: number) => Math.round(v * 1e5) / 1e5; // ≈1 m

/**
 * Yo‘l bo‘ylab `f` (0..1) ulushdagi nuqta — masofa bo‘yicha. Kuryer simulyatsiyasi (backend `progress`) shu nuqtada ko‘rsatiladi:
 * backend filial→uy to‘g‘ri chiziq bo‘yicha hisoblaydi, xaritada esa kuryer ko‘chadan yuradi. Shahar ichida tekis yaqinlashuv yetarli.
 */
export function pointAlong(route: LatLng[], f: number): LatLng {
  const last = route[route.length - 1];
  if (route.length < 2 || !(f > 0)) return route[0];
  if (f >= 1) return last;
  const k = Math.cos((route[0][0] * Math.PI) / 180); // shu kenglikda uzunlik darajasi qisqaroq
  const seg: number[] = [];
  let total = 0;
  for (let i = 1; i < route.length; i++) {
    const d = Math.hypot(route[i][0] - route[i - 1][0], (route[i][1] - route[i - 1][1]) * k);
    seg.push(d);
    total += d;
  }
  let left = f * total;
  for (let i = 0; i < seg.length; i++) {
    if (left <= seg[i] && seg[i] > 0) {
      const t = left / seg[i];
      const [p, q] = [route[i], route[i + 1]];
      return [p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t];
    }
    left -= seg[i];
  }
  return last;
}
