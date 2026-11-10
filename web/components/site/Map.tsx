"use client";

import dynamic from "next/dynamic";

// Leaflet faqat brauzerda ishlaydi — SSR’siz yuklanadi; yuklanguncha dizayndagi xarita foni.
export const Map = dynamic(() => import("./MapView"), {
  ssr: false,
  loading: () => <div className="absolute inset-0 animate-pulse rounded-[inherit] bg-map" />,
});
