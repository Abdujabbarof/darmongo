"use client";

import "leaflet/dist/leaflet.css";
import L from "leaflet";
import { useEffect, useState } from "react";
import { MapContainer, Marker, Polyline, TileLayer, Tooltip, useMap, useMapEvents } from "react-leaflet";

// Leaflet + OpenStreetMap (kalitsiz). Pin — dizayndagi tomchi shakli (map_box), rasm fayllarisiz.
// kind: branch — dorixona (ichida «+»), home — uy/manzil, courier — kuryer (siyoh doira va skuter, map_box `courier`),
// point — foydalanuvchi joylashuvi (xaritalardagi odatiy «siz shu yerdasiz» doirasi, tomchi emas). Standart — branch.
// muted — och kulrang belgi (S16: hamma dori bo‘lmagan, tanlab bo‘lmaydigan filial).
export type MapPinKind = "branch" | "home" | "courier" | "point";
export type MapPin = { id: string | number; lat: number; lng: number; label?: string; active?: boolean; muted?: boolean; kind?: MapPinKind };

const TASHKENT: [number, number] = [41.3111, 69.2797];

// S20 kuryer yo‘li — marshrut OSRM’dan (/api/order-route); xizmat nomi xarita mualliflik qatorida.
// Dizayn: firuza (#4DD0E1) chiziq. Haqiqiy xarita fonida (oq ko‘chalar) ko‘rinishi uchun to‘q firuza hoshiya — jurnal §26.
const OSRM_ATTRIBUTION = '<a href="https://project-osrm.org/">OSRM</a>';
const ROUTE_CASING: L.PathOptions = { color: "#00838F", weight: 8, opacity: 0.9, lineCap: "round", lineJoin: "round" };
const ROUTE_LINE: L.PathOptions = { color: "#4DD0E1", weight: 5, opacity: 1, lineCap: "round", lineJoin: "round" };

// Tomchi ichidagi belgi (markaz — 14,13): dorixona «+», uy.
const GLYPH: Record<"branch" | "home", (fill: string) => string> = {
  branch: () => `<path d="M14 7.5v11M8.5 13h11" stroke="#fff" stroke-width="3.2" stroke-linecap="round"/>`,
  home: (fill) =>
    `<path d="M8 12.6 14 7.6l6 5V19a.8.8 0 0 1-.8.8H8.8A.8.8 0 0 1 8 19z" fill="#fff"/><rect x="12.3" y="15" width="3.4" height="4.8" rx=".6" fill="${fill}"/>`,
};

const icons = new Map<string, L.DivIcon>();

function pinIcon(kind: MapPinKind, active: boolean, muted = false): L.DivIcon {
  const key = `${kind}:${active}:${muted}`;
  const hit = icons.get(key);
  if (hit) return hit;
  let icon: L.DivIcon;
  if (kind === "courier") {
    // map_box: siyoh doira (r 18) va oq skuter — yo‘lda kuryer
    icon = L.divIcon({
      className: "",
      iconSize: [40, 40],
      iconAnchor: [20, 20],
      tooltipAnchor: [0, -22],
      html: `<svg width="40" height="40" viewBox="0 0 40 40" aria-hidden="true"><circle cx="20" cy="20" r="18" fill="#0F2A33" stroke="#fff" stroke-width="2"/><g transform="translate(10 10) scale(.8333)" fill="none" stroke="#fff" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><circle cx="6.5" cy="17" r="2.6"/><circle cx="18" cy="17" r="2.6"/><path d="M6.5 17h8.5l2-10.5h3"/><rect x="3" y="7" width="8" height="5.5" rx="1.4"/></g></svg>`,
    });
  } else if (kind === "point") {
    // Foydalanuvchi joylashuvi: to‘q firuza doira (#00838F), oq hoshiya va och firuza halqa — filial tomchilaridan ajralib turadi.
    icon = L.divIcon({
      className: "dg-me",
      iconSize: [32, 32],
      iconAnchor: [16, 16],
      tooltipAnchor: [0, -16],
      html: `<svg width="32" height="32" viewBox="0 0 32 32" aria-hidden="true"><circle cx="16" cy="16" r="15" fill="#4DD0E1" fill-opacity=".3"/><circle cx="16" cy="16" r="8" fill="#00838F" stroke="#fff" stroke-width="3"/></svg>`,
    });
  } else {
    const fill = active ? "#4DD0E1" : muted ? "#8FA1A7" : "#52666D"; // primary / ink3 / ink2
    icon = L.divIcon({
      className: "",
      iconSize: [28, 34],
      iconAnchor: [14, 34],
      tooltipAnchor: [0, -34],
      html: `<svg width="28" height="34" viewBox="0 0 28 34" aria-hidden="true"><path d="M14 33C6 25 1.5 19 1.5 13a12.5 12.5 0 0 1 25 0c0 6-4.5 12-12.5 20z" fill="${fill}" stroke="#fff" stroke-width="2"/>${GLYPH[kind](fill)}</svg>`,
    });
  }
  icons.set(key, icon);
  return icon;
}

function FitAndClick({
  pins: all,
  route,
  top,
  onPick,
  focus,
  focusNear,
}: {
  pins: MapPin[];
  route?: [number, number][];
  /** Yuqoridagi bo‘sh joy (doimiy yorliqlar sig‘sin). */
  top: number;
  onPick?: (lat: number, lng: number) => void;
  focus?: [number, number];
  focusNear?: number;
}) {
  const map = useMap();
  useMapEvents({ click: (e) => onPick?.(e.latlng.lat, e.latlng.lng) });
  // Xarita yashirin blokda ham ishga tushishi mumkin (mobil «Ro‘yxat/Xarita» tablari: S14, S28) — o‘lchami 0×0.
  // Leaflet o‘lchamni faqat oyna o‘zgarganda qayta o‘qiydi: tab ochilganda xarita bitta plitka va belgilarsiz qolardi.
  // Blok o‘lchami o‘zgarsa — invalidateSize; ko‘rinmay turganda moslash qilinmaydi, ko‘ringanda qayta moslanadi.
  const [shown, setShown] = useState(() => map.getContainer().clientWidth > 0 && map.getContainer().clientHeight > 0);
  useEffect(() => {
    const el = map.getContainer();
    const ro = new ResizeObserver(() => {
      map.invalidateSize();
      setShown(el.clientWidth > 0 && el.clientHeight > 0);
    });
    ro.observe(el);
    return () => ro.disconnect();
  }, [map]);
  // Kuryer belgisi har 10 soniyada siljiydi — xarita unga qarab qayta moslashmaydi (foydalanuvchi kattalashtirgan bo‘lsa ham joyida qoladi);
  // yo‘l chizig‘i esa ko‘rinadigan sohaga kiradi.
  const fixed = all.filter((p) => p.kind !== "courier");
  const pins = fixed.length ? fixed : all;
  const key = pins.map((p) => `${p.lat},${p.lng}`).join("|") + (route?.length ? `|r${route.length}` : "");
  useEffect(() => {
    if (!shown) return;
    // fitBounds — animatsiyasiz: Leaflet masshtab animatsiyasi paytida kelgan keyingi setView/fitBounds’ni tashlab yuboradi —
    // yuklanishda «hamma belgi» dan keyin darhol «tanlangan filial» kelsa, xarita butun shaharda qolib ketardi.
    // setView (foydalanuvchi bosgan nuqtaga, ro‘yxatdagi filialga) — avvalgidek silliq.
    const now = { animate: false } as const;
    if (focus && focusNear) {
      // Tanlangan nuqta va unga eng yaqin N ta (tanlasa bo‘ladigan) belgi birga ko‘rinadi — S16: boshqa filialni xaritadan tanlash.
      // Yuqorida yorliq uchun joy qoldiriladi.
      const live = pins.filter((p) => !p.muted);
      const near = (live.length > 1 ? live : pins)
        .filter((p) => p.lat !== focus[0] || p.lng !== focus[1])
        .map((p) => ({ p, d: map.distance(focus, [p.lat, p.lng]) }))
        .sort((a, b) => a.d - b.d)
        .slice(0, focusNear)
        .map(({ p }) => [p.lat, p.lng] as [number, number]);
      if (near.length) {
        map.fitBounds(L.latLngBounds([focus, ...near]), { paddingTopLeft: [36, 72], paddingBottomRight: [36, 24], maxZoom: 14, ...now });
        return;
      }
    }
    if (focus) {
      map.setView(focus, Math.max(map.getZoom(), 14));
      return;
    }
    const pts = [...pins.map((p) => [p.lat, p.lng] as [number, number]), ...(route ?? [])];
    if (pts.length > 1) map.fitBounds(L.latLngBounds(pts), { paddingTopLeft: [28, top], paddingBottomRight: [28, 28], maxZoom: 14, ...now });
    else if (pts.length === 1) map.setView(pts[0], 14);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [key, focus?.[0], focus?.[1], shown]);
  return null;
}

export default function MapView({
  pins,
  route,
  onPick,
  onPinClick,
  labels,
  labelActive,
  focus,
  focusNear,
  label,
  className,
}: {
  pins: MapPin[];
  /** S20: kuryer yo‘li — filialdan uygacha ko‘chalar bo‘ylab ([lat, lng] lar). */
  route?: [number, number][];
  onPick?: (lat: number, lng: number) => void;
  /** Belgini bosish (S16 — xaritadan filial tanlash). */
  onPinClick?: (id: MapPin["id"]) => void;
  /** Filial va uy belgilari ustida nomi doim ko‘rinadi (dizayn S20: «Filial», «Uy»; ilova `labels`). */
  labels?: boolean;
  /** Faol belgi ustida nomi doim ko‘rinadi (dizayn S16: tanlangan filial yorlig‘i). */
  labelActive?: boolean;
  focus?: [number, number];
  /** `focus` bilan: markaz atrofidagi shuncha eng yaqin belgi ham ko‘rinadigan masshtab. */
  focusNear?: number;
  label: string;
  className?: string;
}) {
  return (
    // Ota blokni to‘liq egallaydi — ota blok ALBATTA `relative` va o‘lchamli bo‘lsin, aks holda xarita butun sahifani qoplaydi.
    // `size-full` faqat aniq balandlikda ishlardi: ota blok min-height bilan bo‘lsa xarita 0 px bo‘lib qolardi.
    <div role="region" aria-label={label} className={`absolute inset-0 isolate ${className ?? ""}`}>
      <MapContainer center={focus ?? TASHKENT} zoom={12} scrollWheelZoom={false} className="size-full rounded-[inherit]" attributionControl>
        <TileLayer
          url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
          attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
        />
        {route && route.length > 1 && (
          <>
            <Polyline positions={route} interactive={false} className="dg-route" pathOptions={ROUTE_CASING} />
            <Polyline positions={route} interactive={false} className="dg-route" attribution={OSRM_ATTRIBUTION} pathOptions={ROUTE_LINE} />
          </>
        )}
        {pins.map((p) => {
          const fixed = (!!labels && p.kind !== "courier" && p.kind !== "point") || (!!labelActive && !!p.active);
          return (
            <Marker
              key={p.id}
              position={[p.lat, p.lng]}
              icon={pinIcon(p.kind ?? "branch", !!p.active, !!p.muted)}
              zIndexOffset={p.kind === "courier" ? 1000 : p.kind === "point" ? 600 : p.active ? 500 : 0}
              keyboard={false}
              eventHandlers={{
                // Belgi elementiga filial id’si (DivIcon’lar holat bo‘yicha umumiy — atribut belgi qo‘shilganda yoziladi)
                add: (e) => (e.target as L.Marker).getElement()?.setAttribute("data-pin-id", String(p.id)),
                ...(onPinClick ? { click: () => onPinClick(p.id) } : {}),
              }}
            >
              {/* `permanent` faqat yaratilganda o‘qiladi — holat o‘zgarsa yorliq qayta yaratiladi (key) */}
              {p.label && (
                <Tooltip key={fixed ? "fixed" : "hover"} direction="top" permanent={fixed} className="dg-pin-label">
                  {p.label}
                </Tooltip>
              )}
            </Marker>
          );
        })}
        <FitAndClick pins={pins} route={route} top={labels ? 64 : 28} onPick={onPick} focus={focus} focusNear={focusNear} />
      </MapContainer>
    </div>
  );
}
