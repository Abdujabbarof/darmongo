// D-58: har bir o‘lcham 390 px’dagi va 1440 px’dagi dizayn qiymati orasida silliq o‘zgaradi.
// fl(24, 34) → "clamp(24px, calc(20.29px + 0.952vw), 34px)"
const MIN_W = 390;
const MAX_W = 1440;

const r = (n: number, d = 2) => Number(n.toFixed(d));

export function fl(atMobile: number, atDesktop: number): string {
  if (atMobile === atDesktop) return `${atMobile}px`;
  const slope = (atDesktop - atMobile) / (MAX_W - MIN_W);
  const base = atMobile - slope * MIN_W;
  const lo = Math.min(atMobile, atDesktop);
  const hi = Math.max(atMobile, atDesktop);
  return `clamp(${lo}px, calc(${r(base)}px + ${r(slope * 100, 3)}vw), ${hi}px)`;
}
