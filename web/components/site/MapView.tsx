"use client";

import "leaflet/dist/leaflet.css";
import L from "leaflet";
import { useEffect } from "react";
import { MapContainer, Marker, TileLayer, Tooltip, useMap, useMapEvents } from "react-leaflet";

// Leaflet + OpenStreetMap (kalitsiz). Pin — dizayndagi tomchi shakli (map_box), rasm fayllarisiz.
// kind: branch — dorixona (ichida «+»), home — uy/manzil, courier — kuryer (siyoh doira va skuter, map_box `courier`),
// point — oddiy nuqta (masalan, foydalanuvchi joylashuvi). Standart — branch.
export type MapPinKind = "branch" | "home" | "courier" | "point";
export type MapPin = { id: string | number; lat: number; lng: number; label?: string; active?: boolean; kind?: MapPinKind };

const TASHKENT: [number, number] = [41.3111, 69.2797];

// Tomchi ichidagi belgi (markaz — 14,13): dorixona «+», uy, oddiy nuqta.
const GLYPH: Record<Exclude<MapPinKind, "courier">, (fill: string) => string> = {
  branch: () => `<path d="M14 7.5v11M8.5 13h11" stroke="#fff" stroke-width="3.2" stroke-linecap="round"/>`,
  home: (fill) =>
    `<path d="M8 12.6 14 7.6l6 5V19a.8.8 0 0 1-.8.8H8.8A.8.8 0 0 1 8 19z" fill="#fff"/><rect x="12.3" y="15" width="3.4" height="4.8" rx=".6" fill="${fill}"/>`,
  point: () => `<circle cx="14" cy="13" r="4.5" fill="#fff"/>`,
};

const icons = new Map<string, L.DivIcon>();

function pinIcon(kind: MapPinKind, active: boolean): L.DivIcon {
  const key = `${kind}:${active}`;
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
  } else {
    const fill = active ? "#4DD0E1" : "#52666D";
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

function FitAndClick({ pins, onPick, focus }: { pins: MapPin[]; onPick?: (lat: number, lng: number) => void; focus?: [number, number] }) {
  const map = useMap();
  useMapEvents({ click: (e) => onPick?.(e.latlng.lat, e.latlng.lng) });
  const key = pins.map((p) => `${p.lat},${p.lng}`).join("|");
  useEffect(() => {
    if (focus) {
      map.setView(focus, Math.max(map.getZoom(), 14));
      return;
    }
    if (pins.length > 1) map.fitBounds(L.latLngBounds(pins.map((p) => [p.lat, p.lng])), { padding: [28, 28], maxZoom: 14 });
    else if (pins.length === 1) map.setView([pins[0].lat, pins[0].lng], 14);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [key, focus?.[0], focus?.[1]]);
  return null;
}

export default function MapView({
  pins,
  onPick,
  focus,
  label,
  className,
}: {
  pins: MapPin[];
  onPick?: (lat: number, lng: number) => void;
  focus?: [number, number];
  label: string;
  className?: string;
}) {
  return (
    // Ota blokni to‘liq egallaydi (ota — `relative` va o‘lchamli). `size-full` faqat aniq balandlikda ishlardi:
    // ota blok min-height bilan bo‘lsa xarita 0 px bo‘lib qolardi.
    <div role="region" aria-label={label} className={`absolute inset-0 isolate ${className ?? ""}`}>
      <MapContainer center={focus ?? TASHKENT} zoom={12} scrollWheelZoom={false} className="size-full rounded-[inherit]" attributionControl>
        <TileLayer
          url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
          attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
        />
        {pins.map((p) => (
          <Marker key={p.id} position={[p.lat, p.lng]} icon={pinIcon(p.kind ?? "branch", !!p.active)} zIndexOffset={p.kind === "courier" ? 1000 : 0} keyboard={false}>
            {p.label && <Tooltip direction="top">{p.label}</Tooltip>}
          </Marker>
        ))}
        <FitAndClick pins={pins} onPick={onPick} focus={focus} />
      </MapContainer>
    </div>
  );
}
