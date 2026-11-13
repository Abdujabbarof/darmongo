import type { SVGProps } from "react";

// Sodda chiziqli ikonkalar — design/source/core.py dagi `ic()` shakllari asosida, 24×24 koordinatada.
const PATHS: Record<string, React.ReactNode> = {
  search: (
    <>
      <circle cx="10.5" cy="10.5" r="6" />
      <path d="M15 15l5 5" />
    </>
  ),
  pin: (
    <>
      <path d="M12 21.5c-4.5-4.6-6.8-8.1-6.8-11a6.8 6.8 0 0 1 13.6 0c0 2.9-2.3 6.4-6.8 11z" />
      <circle cx="12" cy="10.2" r="2.4" />
    </>
  ),
  cart: (
    <>
      <path d="M2.5 4h3l2.4 10.5h10.6l2-7H6.6" />
      <circle cx="9.6" cy="19" r="1.3" fill="currentColor" stroke="none" />
      <circle cx="17.4" cy="19" r="1.3" fill="currentColor" stroke="none" />
    </>
  ),
  heart: <path d="M12 20s-7.8-4.9-7.8-10.4A4.4 4.4 0 0 1 12 7.1a4.4 4.4 0 0 1 7.8 2.5C19.8 15.1 12 20 12 20z" />,
  user: (
    <>
      <circle cx="12" cy="8" r="3.9" />
      <path d="M4.5 20.5c1.6-4 4.4-5.8 7.5-5.8s5.9 1.8 7.5 5.8" />
    </>
  ),
  menu: <path d="M4 6.5h16M4 12h16M4 17.5h16" />,
  close: <path d="M6 6l12 12M18 6L6 18" />,
  clock: (
    <>
      <circle cx="12" cy="12" r="8.5" />
      <path d="M12 7.5V12l3.5 2" />
    </>
  ),
  phone: (
    <>
      <rect x="7" y="2.8" width="10" height="18.4" rx="2.6" />
      <path d="M10.6 17.6h2.8" />
    </>
  ),
  check: <path d="M5.5 12.5l4.2 4.2L18.5 7.5" />,
  "check-double": (
    <>
      <path d="M2.5 12.8l4.2 4.2 8.4-9.2" />
      <path d="M11.6 15.6l1.4 1.4 8.5-9.2" />
    </>
  ),
  "chev-r": <path d="M9.5 6l6 6-6 6" />,
  "chev-l": <path d="M14.5 6l-6 6 6 6" />,
  "chev-d": <path d="M7 10l5 5 5-5" />,
  locate: (
    <>
      <circle cx="12" cy="12" r="6" />
      <circle cx="12" cy="12" r="2" fill="currentColor" stroke="none" />
      <path d="M12 2.5V6M12 18v3.5M2.5 12H6M18 12h3.5" />
    </>
  ),
  doc: (
    <>
      <rect x="5.5" y="3" width="13" height="18" rx="2.6" />
      <path d="M9 9h6M9 12.5h6M9 16h4" />
    </>
  ),
  plus: <path d="M12 6v12M6 12h12" />,
  minus: <path d="M6 12h12" />,
  grid: (
    <>
      <rect x="4" y="4" width="6.5" height="6.5" rx="1.8" />
      <rect x="13.5" y="4" width="6.5" height="6.5" rx="1.8" />
      <rect x="4" y="13.5" width="6.5" height="6.5" rx="1.8" />
      <rect x="13.5" y="13.5" width="6.5" height="6.5" rx="1.8" />
    </>
  ),
  scooter: (
    <>
      <circle cx="6.5" cy="17" r="2.6" />
      <circle cx="18" cy="17" r="2.6" />
      <path d="M6.5 17h8.5l2-10.5h3" />
      <rect x="3" y="7" width="8" height="5.5" rx="1.4" />
    </>
  ),
  truck: (
    <>
      <rect x="2.5" y="6" width="11" height="10" rx="1.6" />
      <path d="M13.5 9.5h4l3 3.5v3h-7" />
      <circle cx="7" cy="17.5" r="1.8" />
      <circle cx="17" cy="17.5" r="1.8" />
    </>
  ),
  blister: (
    <>
      <rect x="3" y="5.5" width="18" height="13" rx="3" />
      <circle cx="8" cy="10" r="1.3" fill="currentColor" stroke="none" />
      <circle cx="12" cy="10" r="1.3" fill="currentColor" stroke="none" />
      <circle cx="16" cy="10" r="1.3" fill="currentColor" stroke="none" />
      <circle cx="8" cy="14" r="1.3" fill="currentColor" stroke="none" />
      <circle cx="12" cy="14" r="1.3" fill="currentColor" stroke="none" />
      <circle cx="16" cy="14" r="1.3" fill="currentColor" stroke="none" />
    </>
  ),
  box: (
    <>
      <rect x="3.5" y="5.5" width="17" height="13" rx="2.4" />
      <path d="M3.5 10h17" />
    </>
  ),
  bell: (
    <>
      <path d="M6 16.5V11a6 6 0 0 1 12 0v5.5l1.8 1.6H4.2z" />
      <path d="M10 20.5h4" />
    </>
  ),
  alert: (
    <>
      <path d="M12 3.5l9.5 16.5h-19z" />
      <path d="M12 9.5v4.5" />
      <circle cx="12" cy="17" r="0.9" fill="currentColor" stroke="none" />
    </>
  ),
  mail: (
    <>
      <rect x="3" y="5.5" width="18" height="13" rx="2.4" />
      <path d="M3.5 7l8.5 6.5L20.5 7" />
    </>
  ),
  send: <path d="M20.5 3.5L3.5 10.5l7 2.5 2.5 7z M10.5 13l10-9.5" />,
  print: (
    <>
      <path d="M7 9V3.5h10V9" />
      <rect x="3.5" y="9" width="17" height="8" rx="2" />
      <rect x="7" y="14" width="10" height="6.5" rx="1" />
    </>
  ),
  globe: (
    <>
      <circle cx="12" cy="12" r="8.5" />
      <path d="M3.5 12h17M12 3.5c2.5 2.6 3.6 5.4 3.6 8.5s-1.1 5.9-3.6 8.5c-2.5-2.6-3.6-5.4-3.6-8.5s1.1-5.9 3.6-8.5z" />
    </>
  ),
  list: <path d="M5 7h14M5 12h14M5 17h14" />,
  filter: (
    <>
      <path d="M4 7h10M18 7h2M4 17h2M10 17h10" />
      <circle cx="16" cy="7" r="2" />
      <circle cx="8" cy="17" r="2" />
    </>
  ),
  sort: <path d="M8 5v14M8 19l-3-3M8 19l3-3M16 19V5M16 5l-3 3M16 5l3 3" />,
  "chev-u": <path d="M7 14l5-5 5 5" />,
  trash: (
    <>
      <rect x="6" y="7.2" width="12" height="14.4" rx="2" />
      <path d="M3 5.4h18M9.5 5.2V3.6h5v1.6" />
    </>
  ),
  rx: (
    <text x="12" y="16.3" textAnchor="middle" fontSize="13" fontWeight="700" fill="currentColor" stroke="none" fontFamily="inherit">
      Rx
    </text>
  ),
  snow: <path d="M2.4 12h19.2M7.2 3.7l9.6 16.6M16.8 3.7l-9.6 16.6" />,
  wifi: (
    <>
      <path d="M1.8 10.8Q12 1.6 22.2 10.8M5.4 11.3Q12 5.3 18.6 11.3" />
      <circle cx="12" cy="17.4" r="1.4" fill="currentColor" stroke="none" />
    </>
  ),
  star: <path d="M12 1.2l2.9 7 7.4.6-5.6 4.9 1.7 7.3L12 17.1 5.6 21l1.7-7.3-5.6-4.9 7.4-.6z" fill="currentColor" stroke="none" />,
  gear: (
    <>
      <circle cx="12" cy="12" r="2.9" />
      <circle cx="12" cy="12" r="5.4" />
      <path d="M16.95 12h2.7M15.5 15.5l1.91 1.91M12 16.95v2.7M8.5 15.5l-1.91 1.91M7.05 12h-2.7M8.5 8.5L6.59 6.59M12 7.05v-2.7M15.5 8.5l1.91-1.91" />
    </>
  ),
  logout: (
    <>
      <path d="M12.9 4.8H5.7v14.4h7.2" />
      <path d="M10.2 12h9.45M16.5 8.85L19.65 12l-3.15 3.15" />
    </>
  ),
  edit: <path d="M3.6 20.4l1.2-5.4L16.2 3.6l4.8 4.8L9.6 19.4z" />,
};

export type IconName = keyof typeof PATHS | "mark";

/** DarmonGo belgisi (logotip «D» qismi) — pastki menyudagi «Bosh sahifa». */
function Mark(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 77.32 40.814" fill="currentColor" aria-hidden {...props}>
      <path d="M0 20.545c0-5.278 4.277-9.555 9.555-9.555h15.976L39.238 30.1H9.555C4.277 30.1 0 25.822 0 20.545z" />
      <path d="M57.047-.014C68.242-.014 77.32 9.205 77.32 20.4c0 11.195-9.078 20.414-20.273 20.414h-10.57L39.238 30.1h17.809a9.555 9.555 0 0 0 0-19.11H25.523L17.664-.014z" />
    </svg>
  );
}

export function Icon({
  name,
  size = 20,
  strokeWidth = 1.7,
  className,
  ...rest
}: { name: IconName; size?: number; strokeWidth?: number } & Omit<SVGProps<SVGSVGElement>, "name">) {
  if (name === "mark") return <Mark width={size} height={size * 0.53} className={className} {...rest} />;
  return (
    <svg
      viewBox="0 0 24 24"
      width={size}
      height={size}
      fill="none"
      stroke="currentColor"
      strokeWidth={strokeWidth}
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden
      focusable="false"
      className={className}
      {...rest}
    >
      {PATHS[name]}
    </svg>
  );
}
