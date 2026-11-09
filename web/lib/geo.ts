"use client";

export type GeoResult = { ok: true; lat: number; lng: number } | { ok: false; reason: "denied" | "unavailable" };

/** Brauzer joylashuvi — faqat foydalanuvchi tugmani bosganda so‘raladi. */
export function locate(): Promise<GeoResult> {
  return new Promise((resolve) => {
    if (!("geolocation" in navigator)) return resolve({ ok: false, reason: "unavailable" });
    navigator.geolocation.getCurrentPosition(
      (p) => resolve({ ok: true, lat: p.coords.latitude, lng: p.coords.longitude }),
      (e) => resolve({ ok: false, reason: e.code === e.PERMISSION_DENIED ? "denied" : "unavailable" }),
      { enableHighAccuracy: false, timeout: 10_000, maximumAge: 300_000 },
    );
  });
}
