"use client";

import "leaflet/dist/leaflet.css";
import L from "leaflet";
import { useEffect } from "react";
import { MapContainer, Marker, TileLayer, Tooltip, useMap, useMapEvents } from "react-leaflet";

// Leaflet + OpenStreetMap (kalitsiz). Pin — dizayndagi tomchi shakli (map_box), rasm fayllarisiz.
export type MapPin = { id: string | number; lat: number; lng: number; label?: string; active?: boolean };

const TASHKENT: [number, number] = [41.3111, 69.2797];

function pinIcon(active: boolean) {
  const fill = active ? "#4DD0E1" : "#52666D";
  return L.divIcon({
    className: "",
    iconSize: [28, 34],
    iconAnchor: [14, 34],
    tooltipAnchor: [0, -34],
    html: `<svg width="28" height="34" viewBox="0 0 28 34" aria-hidden="true"><path d="M14 33C6 25 1.5 19 1.5 13a12.5 12.5 0 0 1 25 0c0 6-4.5 12-12.5 20z" fill="${fill}" stroke="#fff" stroke-width="2"/><circle cx="14" cy="13" r="4.5" fill="#fff"/></svg>`,
  });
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
          <Marker key={p.id} position={[p.lat, p.lng]} icon={pinIcon(!!p.active)} keyboard={false}>
            {p.label && <Tooltip direction="top">{p.label}</Tooltip>}
          </Marker>
        ))}
        <FitAndClick pins={pins} onPick={onPick} focus={focus} />
      </MapContainer>
    </div>
  );
}
