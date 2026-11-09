# DarmonGo — Web skelet v2. Umumiy yadro: uslub, breakpointlar, primitivlar, komponentlar.
# Har bir ekran 4 breakpointda alohida SVG bo'lib chiqadi (Figma/Penpot'ga sudrab tashlanadi).
from xml.sax.saxutils import escape
from PIL import ImageFont
import os, math

from brand import LOGO, LOGO_W, LOGO_H, MARK_W, OUTFIT, OUTFIT_RATIO
FONT = "Outfit, Arial, sans-serif"  # brend shrifti (Figma'da bor)
# Palitra: brend qo'llanmasidagi tuzilma, binafsha o'rniga och ko'k #4DD0E1
K = dict(
    primary="#4DD0E1", primary_d="#00838F", secondary="#80DEEA", tint="#B2EBF2", soft="#E0F7FA",
    neutral="#F1F6F7", ink="#0F2A33", ink2="#52666D", ink3="#8FA1A7",
    line="#E3ECEE", line2="#CFDDE0", white="#FFFFFF", danger="#D64545", danger_t="#FDEEEE",
    img="#EAF1F3", img_line="#D5E2E6", map="#E9F2F4", map_block="#F6FAFB", canal="#C9EEF4",
)
# eski nomlar yangi rollarga bog'langan (komponentlar o'zgarmaydi)
K.update(firuza=K["primary"], firuza_d=K["primary_d"], firuza_t=K["soft"], lazurit=K["ink"], lazurit_t=K["neutral"],
         anor=K["danger"], anor_t=K["danger_t"], paxta=K["neutral"])
BPS = {
    "desktop": dict(key="1_Desktop_1440", W=1440, M=100),
    "laptop": dict(key="2_Laptop_1280", W=1280, M=40),
    "tablet": dict(key="3_Planshet_768", W=768, M=24),
    "mobile": dict(key="4_Mobil_390", W=390, M=16),
}
for _k, _b in BPS.items():
    _b["CW"] = _b["W"] - 2 * _b["M"]
    _b["name"] = _k


def wide(bp):
    return bp["name"] in ("desktop", "laptop")


# ------------------------------------------------------------------ matn o'lchami
_F = {}
_FD = "/usr/share/fonts/truetype/liberation/"


def _font(size, bold):
    k = (size, bold)
    if k not in _F:
        _F[k] = ImageFont.truetype(_FD + ("LiberationSans-Bold.ttf" if bold else "LiberationSans-Regular.ttf"), size)
    return _F[k]


def wt(w):
    """Outfit uslublari: 400 Regular, 500 Medium, 600 SemiBold, 800 ExtraBold."""
    return 800 if w >= 750 else 600 if w >= 600 else 500 if w >= 500 else 400


def auto_ls(size, weight):
    """Qo'llanmadagi shkala: sarlavha -2.4%, bo'lim -1.4%, izoh +2%."""
    w = wt(weight)
    if w == 800 and size >= 24:
        return -0.024
    if w == 600 and size >= 20:
        return -0.014
    if w == 500 and size <= 13:
        return 0.02
    return 0.0


def tw(s, size, weight=400, ls=None):
    w = wt(weight)
    t, k = OUTFIT[str(w)], OUTFIT_RATIO[str(w)]
    f = _font(1000, w >= 600)
    total = 0.0
    for ch in s:
        if ch in t:
            total += t[ch] * size
        else:
            total += f.getlength(ch) / 1000 * k * size
    ls = auto_ls(size, weight) if ls is None else ls
    return total + ls * size * max(len(s) - 1, 0)


def wrap(s, size, width, weight=400):
    out, cur = [], ""
    for w in s.split():
        t = (cur + " " + w).strip()
        if tw(t, size, weight) <= width or not cur:
            cur = t
        else:
            out.append(cur)
            cur = w
    if cur:
        out.append(cur)
    return out


def cols(x, w, n, gap):
    cw = (w - (n - 1) * gap) / n
    return [x + i * (cw + gap) for i in range(n)], cw


# ------------------------------------------------------------------ SVG
class Svg:
    def __init__(self, w, name):
        self.w, self.name, self.parts, self.h, self._ids = w, name, [], 0, {}

    def add(self, s):
        self.parts.append(s)

    def g(self, gid):
        n = self._ids.get(gid, 0) + 1
        self._ids[gid] = n
        self.add(f'<g id="{gid if n == 1 else f"{gid}-{n}"}">')

    def end(self):
        self.add("</g>")

    def rect(self, x, y, w, h, fill=None, stroke=None, rx=0, sw=1, dash=None, op=None):
        a = f'x="{x:.1f}" y="{y:.1f}" width="{max(w, 0):.1f}" height="{max(h, 0):.1f}" fill="{fill or K["paxta"]}"'
        if rx:
            a += f' rx="{rx}"'
        if stroke:
            a += f' stroke="{stroke}" stroke-width="{sw}"'
        if dash:
            a += f' stroke-dasharray="{dash}"'
        if op is not None:
            a += f' opacity="{op}"'
        self.add(f"<rect {a}/>")

    def line(self, x1, y1, x2, y2, col=None, sw=1, cap="round", dash=None):
        d = f' stroke-dasharray="{dash}"' if dash else ""
        self.add(f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{col or K["line"]}" stroke-width="{sw}" stroke-linecap="{cap}"{d}/>')

    def circle(self, cx, cy, r, fill="none", stroke=None, sw=1.5):
        st = f' stroke="{stroke}" stroke-width="{sw}"' if stroke else ""
        self.add(f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{r}" fill="{fill}"{st}/>')

    def path(self, d, fill="none", stroke=None, sw=1.6, extra=""):
        st = f' stroke="{stroke}" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round"' if stroke else ""
        self.add(f'<path d="{d}" fill="{fill}"{st}{extra}/>')

    def poly(self, pts, fill="none", stroke=None, sw=1.6, closed=False):
        p = " ".join(f"{a:.1f},{b:.1f}" for a, b in pts)
        tag = "polygon" if closed else "polyline"
        st = f' stroke="{stroke}" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round"' if stroke else ""
        self.add(f'<{tag} points="{p}" fill="{fill}"{st}/>')

    def text(self, x, y, s, size=14, weight=400, fill=None, anchor="start", deco=None, ls=None):
        ls = auto_ls(size, weight) if ls is None else ls
        w = tw(s, size, weight, ls)
        if anchor == "middle":
            x -= w / 2
        elif anchor == "end":
            x -= w
        fill = fill or K["ink"]
        la = f' letter-spacing="{ls * size:.2f}"' if ls else ""
        self.add(f'<text x="{x:.1f}" y="{y:.1f}" font-family="{FONT}" font-size="{size}" font-weight="{wt(weight)}" fill="{fill}"{la} data-w="{w:.1f}">{escape(s)}</text>')
        if deco == "underline":
            self.line(x, y + size * 0.18, x + w, y + size * 0.18, fill, 1, "butt")
        elif deco == "strike":
            self.line(x, y - size * 0.3, x + w, y - size * 0.3, fill, 1, "butt")
        return w

    def para(self, x, y, s, size, width, lh=None, weight=400, fill=None, max_lines=None):
        lh = lh or round(size * 1.45)
        ls = wrap(s, size, width, weight)
        if max_lines and len(ls) > max_lines:
            ls = ls[:max_lines]
            ls[-1] = ls[-1].rstrip(".,") + "…"
        for i, t in enumerate(ls):
            self.text(x, y + i * lh, t, size, weight, fill)
        return len(ls) * lh

    def bars(self, x, y, w, n, gap=20, h=9, last=0.6):
        for i in range(n):
            self.rect(x, y + i * gap, w if i < n - 1 else w * last, h, K["line"], rx=h / 2)
        return n * gap

    # --------------------------------------------------- ikonkalar (sodda chiziqli)
    def ic(self, kind, cx, cy, s=20, col=None, sw=1.7):
        c, r = col or K["ink"], s / 2
        if kind == "search":
            self.circle(cx - r * 0.15, cy - r * 0.15, r * 0.55, "none", c, sw)
            self.line(cx + r * 0.3, cy + r * 0.3, cx + r * 0.8, cy + r * 0.8, c, sw)
        elif kind == "pin":
            self.path(f"M{cx:.1f},{cy + r * 0.9:.1f} C{cx - r * 0.9:.1f},{cy - r * 0.05:.1f} {cx - r * 0.75:.1f},{cy - r * 0.9:.1f} {cx:.1f},{cy - r * 0.9:.1f} C{cx + r * 0.75:.1f},{cy - r * 0.9:.1f} {cx + r * 0.9:.1f},{cy - r * 0.05:.1f} {cx:.1f},{cy + r * 0.9:.1f} Z", "none", c, sw)
            self.circle(cx, cy - r * 0.25, r * 0.25, "none", c, sw)
        elif kind == "cart":
            self.poly([(cx - r * 0.95, cy - r * 0.7), (cx - r * 0.6, cy - r * 0.7), (cx - r * 0.35, cy + r * 0.35), (cx + r * 0.7, cy + r * 0.35), (cx + r * 0.9, cy - r * 0.35), (cx - r * 0.5, cy - r * 0.35)], "none", c, sw)
            self.circle(cx - r * 0.2, cy + r * 0.78, r * 0.13, c)
            self.circle(cx + r * 0.55, cy + r * 0.78, r * 0.13, c)
        elif kind == "heart":
            self.path(f"M{cx:.1f},{cy + r * 0.75:.1f} C{cx - r * 1.15:.1f},{cy - r * 0.05:.1f} {cx - r * 0.6:.1f},{cy - r * 1.0:.1f} {cx:.1f},{cy - r * 0.35:.1f} C{cx + r * 0.6:.1f},{cy - r * 1.0:.1f} {cx + r * 1.15:.1f},{cy - r * 0.05:.1f} {cx:.1f},{cy + r * 0.75:.1f} Z", "none", c, sw)
        elif kind == "user":
            self.circle(cx, cy - r * 0.38, r * 0.36, "none", c, sw)
            self.path(f"M{cx - r * 0.8:.1f},{cy + r * 0.85:.1f} Q{cx:.1f},{cy - r * 0.1:.1f} {cx + r * 0.8:.1f},{cy + r * 0.85:.1f}", "none", c, sw)
        elif kind == "menu":
            for k in (-0.5, 0, 0.5):
                self.line(cx - r * 0.75, cy + r * k, cx + r * 0.75, cy + r * k, c, sw)
        elif kind == "close":
            self.line(cx - r * 0.55, cy - r * 0.55, cx + r * 0.55, cy + r * 0.55, c, sw)
            self.line(cx + r * 0.55, cy - r * 0.55, cx - r * 0.55, cy + r * 0.55, c, sw)
        elif kind == "clock":
            self.circle(cx, cy, r * 0.8, "none", c, sw)
            self.poly([(cx, cy - r * 0.45), (cx, cy), (cx + r * 0.35, cy + r * 0.2)], "none", c, sw)
        elif kind == "phone":
            self.rect(cx - r * 0.42, cy - r * 0.8, r * 0.84, r * 1.6, "none", c, rx=3, sw=sw)
            self.line(cx - r * 0.12, cy + r * 0.55, cx + r * 0.12, cy + r * 0.55, c, sw)
        elif kind == "check":
            self.poly([(cx - r * 0.55, cy), (cx - r * 0.15, cy + r * 0.4), (cx + r * 0.6, cy - r * 0.45)], "none", c, sw + 0.4)
        elif kind == "star":
            pts = []
            for i in range(10):
                a = -math.pi / 2 + i * math.pi / 5
                rr = r * (0.9 if i % 2 == 0 else 0.4)
                pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
            self.poly(pts, c, None, closed=True)
        elif kind in ("chev-r", "chev-l", "chev-d"):
            if kind == "chev-d":
                self.poly([(cx - r * 0.4, cy - r * 0.2), (cx, cy + r * 0.2), (cx + r * 0.4, cy - r * 0.2)], "none", c, sw)
            else:
                d = 1 if kind == "chev-r" else -1
                self.poly([(cx - d * r * 0.2, cy - r * 0.45), (cx + d * r * 0.25, cy), (cx - d * r * 0.2, cy + r * 0.45)], "none", c, sw)
        elif kind == "filter":
            for k, p in ((-0.45, -0.3), (0, 0.35), (0.45, -0.1)):
                self.line(cx - r * 0.8, cy + r * k, cx + r * 0.8, cy + r * k, c, sw)
                self.circle(cx + r * p, cy + r * k, r * 0.18, K["white"], c, sw)
        elif kind == "scooter":
            self.circle(cx - r * 0.55, cy + r * 0.45, r * 0.3, "none", c, sw)
            self.circle(cx + r * 0.6, cy + r * 0.45, r * 0.3, "none", c, sw)
            self.poly([(cx - r * 0.55, cy + r * 0.45), (cx + r * 0.25, cy + r * 0.45), (cx + r * 0.45, cy - r * 0.55), (cx + r * 0.75, cy - r * 0.55)], "none", c, sw)
            self.rect(cx - r * 0.9, cy - r * 0.45, r * 0.8, r * 0.55, "none", c, rx=2, sw=sw)
        elif kind == "box":
            self.rect(cx - r * 0.75, cy - r * 0.55, r * 1.5, r * 1.2, "none", c, rx=3, sw=sw)
            self.line(cx - r * 0.75, cy - r * 0.15, cx + r * 0.75, cy - r * 0.15, c, sw)
        elif kind == "blister":  # DarmonGo belgisi: blister pufakchalari
            self.rect(cx - r * 0.85, cy - r * 0.62, r * 1.7, r * 1.24, "none", c, rx=4, sw=sw)
            for i in range(3):
                for j in range(2):
                    self.circle(cx - r * 0.5 + i * r * 0.5, cy - r * 0.25 + j * r * 0.5, r * 0.15, c)
        elif kind == "mark":
            k = s / MARK_W * 1.25
            self.add(f'<g transform="translate({cx - MARK_W * k / 2:.1f},{cy - LOGO_H * k / 2:.1f}) scale({k:.4f})"><path d="{LOGO["mark_capsule"]}" fill="{c}"/><path d="{LOGO["mark_d"]}" fill="{c}"/></g>')
        elif kind == "bell":
            self.path(f"M{cx - r * 0.65:.1f},{cy + r * 0.45:.1f} L{cx - r * 0.65:.1f},{cy - r * 0.1:.1f} C{cx - r * 0.65:.1f},{cy - r * 0.6:.1f} {cx - r * 0.3:.1f},{cy - r * 0.85:.1f} {cx:.1f},{cy - r * 0.85:.1f} C{cx + r * 0.3:.1f},{cy - r * 0.85:.1f} {cx + r * 0.65:.1f},{cy - r * 0.6:.1f} {cx + r * 0.65:.1f},{cy - r * 0.1:.1f} L{cx + r * 0.65:.1f},{cy + r * 0.45:.1f} L{cx + r * 0.85:.1f},{cy + r * 0.62:.1f} L{cx - r * 0.85:.1f},{cy + r * 0.62:.1f} Z", "none", c, sw)
            self.line(cx - r * 0.2, cy + r * 0.88, cx + r * 0.2, cy + r * 0.88, c, sw)
        elif kind == "gear":
            self.circle(cx, cy, r * 0.32, "none", c, sw)
            for i in range(8):
                a = i * math.pi / 4
                self.line(cx + r * 0.55 * math.cos(a), cy + r * 0.55 * math.sin(a), cx + r * 0.85 * math.cos(a), cy + r * 0.85 * math.sin(a), c, sw)
            self.circle(cx, cy, r * 0.6, "none", c, sw)
        elif kind == "logout":
            self.poly([(cx + r * 0.1, cy - r * 0.8), (cx - r * 0.7, cy - r * 0.8), (cx - r * 0.7, cy + r * 0.8), (cx + r * 0.1, cy + r * 0.8)], "none", c, sw)
            self.line(cx - r * 0.2, cy, cx + r * 0.85, cy, c, sw)
            self.poly([(cx + r * 0.5, cy - r * 0.35), (cx + r * 0.85, cy), (cx + r * 0.5, cy + r * 0.35)], "none", c, sw)
        elif kind == "edit":
            self.poly([(cx - r * 0.7, cy + r * 0.7), (cx - r * 0.6, cy + r * 0.25), (cx + r * 0.35, cy - r * 0.7), (cx + r * 0.75, cy - r * 0.3), (cx - r * 0.2, cy + r * 0.62), (cx - r * 0.7, cy + r * 0.7)], "none", c, sw)
        elif kind == "locate":
            self.circle(cx, cy, r * 0.55, "none", c, sw)
            self.circle(cx, cy, r * 0.18, c)
            for dx, dy in ((0, -1), (0, 1), (-1, 0), (1, 0)):
                self.line(cx + dx * r * 0.55, cy + dy * r * 0.55, cx + dx * r * 0.9, cy + dy * r * 0.9, c, sw)
        elif kind == "alert":
            self.poly([(cx, cy - r * 0.85), (cx + r * 0.9, cy + r * 0.75), (cx - r * 0.9, cy + r * 0.75)], "none", c, sw, closed=True)
            self.line(cx, cy - r * 0.25, cx, cy + r * 0.2, c, sw)
            self.circle(cx, cy + r * 0.48, r * 0.08, c)
        elif kind == "snow":
            for i in range(3):
                a = i * math.pi / 3
                self.line(cx - r * 0.8 * math.cos(a), cy - r * 0.8 * math.sin(a), cx + r * 0.8 * math.cos(a), cy + r * 0.8 * math.sin(a), c, sw)
        elif kind == "wifi":
            for k_ in (0.85, 0.55):
                self.path(f"M{cx - r * k_:.1f},{cy - r * k_ * 0.1:.1f} Q{cx:.1f},{cy - r * k_ * 0.9:.1f} {cx + r * k_:.1f},{cy - r * k_ * 0.1:.1f}", "none", c, sw)
            self.circle(cx, cy + r * 0.45, r * 0.12, c)
        elif kind == "rx":
            self.text(cx, cy + s * 0.18, "Rx", s * 0.55, 700, c, "middle")
        elif kind == "doc":
            self.rect(cx - r * 0.6, cy - r * 0.8, r * 1.2, r * 1.6, "none", c, rx=3, sw=sw)
            for k in (-0.35, 0, 0.35):
                self.line(cx - r * 0.3, cy + r * k, cx + r * 0.3, cy + r * k, c, sw * 0.8)
        elif kind == "plus":
            self.line(cx - r * 0.5, cy, cx + r * 0.5, cy, c, sw)
            self.line(cx, cy - r * 0.5, cx, cy + r * 0.5, c, sw)
        elif kind == "minus":
            self.line(cx - r * 0.5, cy, cx + r * 0.5, cy, c, sw)
        elif kind == "grid":
            for i in range(2):
                for j in range(2):
                    self.rect(cx - r * 0.7 + i * r * 0.8, cy - r * 0.7 + j * r * 0.8, r * 0.6, r * 0.6, "none", c, rx=2, sw=sw)
        elif kind == "list":
            for k in (-0.5, 0, 0.5):
                self.line(cx - r * 0.75, cy + r * k, cx + r * 0.75, cy + r * k, c, sw)
        elif kind == "trash":
            self.rect(cx - r * 0.5, cy - r * 0.4, r, r * 1.2, "none", c, rx=2, sw=sw)
            self.line(cx - r * 0.75, cy - r * 0.55, cx + r * 0.75, cy - r * 0.55, c, sw)
        else:
            self.circle(cx, cy, r * 0.8, "none", c, sw)

    # --------------------------------------------------- tugma va elementlar
    def btn(self, x, y, w, h, label, kind="primary", size=14, icon=None):
        fills = dict(primary=(K["primary"], None, K["ink"]), dark=(K["ink"], None, K["white"]),
                     outline=(K["white"], K["line2"], K["ink"]), soft=(K["firuza_t"], None, K["firuza_d"]),
                     ghost=("none", None, K["firuza_d"]), danger=(K["anor_t"], None, K["anor"]))
        f, st, tc = fills[kind]
        if f != "none":
            self.rect(x, y, w, h, f, st, rx=h / 2, sw=1.2)
        lw = tw(label, size, 600)
        if icon:
            gx = x + w / 2 - (lw + 26) / 2
            self.ic(icon, gx + 9, y + h / 2, 18, tc)
            self.text(gx + 26, y + h / 2 + size * 0.36, label, size, 700, tc)
        else:
            self.text(x + w / 2, y + h / 2 + size * 0.36, label, size, 700, tc, "middle")

    def input(self, x, y, w, h, ph, value=None, icon=None, rx=12, label=None):
        if label:
            self.text(x, y - 8, label, 13, 600, K["ink2"])
        self.rect(x, y, w, h, K["white"], K["line2"], rx=rx, sw=1.2)
        tx = x + 16
        if icon:
            self.ic(icon, x + 22, y + h / 2, 18, K["ink2"])
            tx = x + 42
        if value:
            self.text(tx, y + h / 2 + 5, value, 14, 400, K["ink"])
        else:
            self.text(tx, y + h / 2 + 5, ph, 14, 400, K["ink3"])

    def chip(self, x, y, label, active=False, h=34, size=13, icon=None, count=None):
        lab = label + (f"  {count}" if count is not None else "")
        w = tw(lab, size, 600 if active else 400) + 30 + (22 if icon else 0)
        if active:
            self.rect(x, y, w, h, K["ink"], rx=h / 2)
            col = K["white"]
        else:
            self.rect(x, y, w, h, K["white"], K["line2"], rx=h / 2, sw=1.2)
            col = K["ink"]
        tx = x + 15
        if icon:
            self.ic(icon, x + 22, y + h / 2, 15, col)
            tx += 22
        self.text(tx, y + h / 2 + size * 0.36, lab, size, 600 if active else 400, col)
        return w

    def badge(self, x, y, label, kind="dark", size=11):
        st = dict(dark=(K["white"], None, K["ink"]), rx=(K["white"], K["danger"], K["danger"]), sale=(K["ink"], None, K["white"]),
                  soft=(K["soft"], None, K["primary_d"]), info=(K["neutral"], None, K["ink"]))
        f, s, c = st[kind]
        w = tw(label, size, 700) + 14
        self.rect(x, y, w, 22, f, s, rx=6, sw=1.2)
        self.text(x + w / 2, y + 15, label, size, 700, c, "middle")
        return w

    def caret(self, x, y, col=None):
        self.poly([(x, y - 4), (x + 8, y - 4), (x + 4, y + 1)], col or K["ink2"], None, closed=True)

    def arrow_btn(self, cx, cy, left=True, r=20):
        self.circle(cx, cy, r, K["white"], K["line2"], 1.2)
        self.ic("chev-l" if left else "chev-r", cx, cy, 18, K["ink"])

    def dots(self, cx, y, n=5, active=0):
        x0 = cx - (n * 8 + (n - 1) * 8) / 2
        for i in range(n):
            if i == active:
                self.rect(x0 + i * 16 - 4, y - 4, 16, 8, K["firuza"], rx=4)
            else:
                self.circle(x0 + i * 16 + 4, y, 4, K["line2"])

    def checkbox(self, x, y, label, on=False, count=None, size=14):
        self.rect(x, y - 13, 18, 18, K["firuza"] if on else K["white"], None if on else K["line2"], rx=5, sw=1.4)
        if on:
            self.ic("check", x + 9, y - 4, 14, K["ink"], 2)
        self.text(x + 28, y, label, size, 400)
        if count is not None:
            self.text(x + 28 + tw(label, size) + 8, y, str(count), 12, 400, K["ink3"])

    def radio(self, cx, cy, on=False):
        self.circle(cx, cy, 10, K["white"], K["firuza"] if on else K["line2"], 1.6)
        if on:
            self.circle(cx, cy, 5, K["firuza"])

    def toggle(self, x, y, on=True):
        self.rect(x, y, 40, 24, K["firuza"] if on else K["line2"], rx=12)
        self.circle(x + (28 if on else 12), y + 12, 9, K["white"])

    def seg(self, x, y, w, items, active=0, h=40, size=13):
        self.rect(x, y, w, h, K["paxta"], K["line"], rx=h / 2)
        xs, cw = cols(x + 4, w - 8, len(items), 4)
        for i, t in enumerate(items):
            if i == active:
                self.rect(xs[i], y + 4, cw, h - 8, K["white"], K["line2"], rx=(h - 8) / 2, sw=1)
            self.text(xs[i] + cw / 2, y + h / 2 + size * 0.36, t, size, 700 if i == active else 400, K["ink"] if i == active else K["ink2"], "middle")

    def qty(self, x, y, val="1", h=40, w=116):
        self.rect(x, y, w, h, K["white"], K["line2"], rx=h / 2, sw=1.2)
        self.ic("minus", x + 22, y + h / 2, 16, K["ink"])
        self.ic("plus", x + w - 22, y + h / 2, 16, K["ink"])
        self.text(x + w / 2, y + h / 2 + 5, val, 15, 700, K["ink"], "middle")
        return w

    def stars(self, x, y, n=5, filled=4.5, s=14):
        for i in range(n):
            self.ic("star", x + i * (s + 3) + s / 2, y, s, K["ink"] if i < round(filled) else K["line2"])

    def img(self, x, y, w, h, rx=12, label=None, blister=False):
        if blister:  # katta banner: brend gradienti, X belgisiz
            self.rect(x, y, w, h, "url(#grad-banner)", rx=rx)
        else:
            self.rect(x, y, w, h, K["img"], rx=rx)
            i = rx * 0.35
            self.line(x + i, y + i, x + w - i, y + h - i, K["img_line"], 1, "butt")
            self.line(x + w - i, y + i, x + i, y + h - i, K["img_line"], 1, "butt")
        if label:
            lw = tw(label, 13, 700) + 24
            self.rect(x + w / 2 - lw / 2, y + h / 2 - 15, lw, 30, K["white"], rx=15)
            self.text(x + w / 2, y + h / 2 + 5, label, 13, 700, K["ink2"], "middle")

    def logo(self, x, cy, h=26, dark=False, mark_only=False, mono=None):
        """Brend logotipi (qo'llanmadagi vektor). x — chap chet, cy — vertikal markaz. Kenglikni qaytaradi.
        dark — siyoh fonda oq; mono — bitta rangda (masalan, och ko'k gradient ustida siyoh)."""
        k = h / LOGO_H
        accent = mono or (K["white"] if dark else K["primary"])
        word = mono or (K["white"] if dark else K["ink"])
        self.add(f'<g id="logotip" transform="translate({x:.1f},{cy - h / 2:.1f}) scale({k:.4f})">')
        self.add(f'<path d="{LOGO["mark_capsule"]}" fill="{accent}"/><path d="{LOGO["mark_d"]}" fill="{accent}"/>')
        if not mark_only:
            self.add(f'<path d="{LOGO["darmon"]}" fill="{word}"/><path d="{LOGO["go"]}" fill="{accent}"/>')
        self.add("</g>")
        return (MARK_W if mark_only else LOGO_W) * k

    def note(self, x, y, s, anchor="start"):
        """Dizayner uchun izoh (kursorga oid xatti-harakat va h.k.)."""
        self.text(x, y, s, 11, 400, K["ink3"], anchor)

    def save(self, folder):
        os.makedirs(folder, exist_ok=True)
        H = math.ceil(self.h)
        head = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{self.w}" height="{H}" viewBox="0 0 {self.w} {H}">'
                f'<title>{escape(self.name)}</title>'
                f'<defs><linearGradient id="grad-banner" x1="0" y1="0" x2="1" y2="1">'
                f'<stop offset="0" stop-color="{K["primary"]}"/><stop offset="0.55" stop-color="{K["secondary"]}"/><stop offset="1" stop-color="{K["tint"]}"/>'
                f'</linearGradient></defs>'
                f'<rect id="fon" x="0" y="0" width="{self.w}" height="{H}" fill="{K["white"]}"/>')
        p = os.path.join(folder, self.name + ".svg")
        with open(p, "w", encoding="utf-8") as f:
            f.write(head + "".join(self.parts) + "</svg>")
        return p


# ------------------------------------------------------------------ ma'lumotlar
P = [
    dict(name="Paratsetamol 500 mg, 10 ta tabletka", maker="O‘zbekfarm", price="4 500 so‘m", sub="Blister: 1 500 so‘m", badge=None, rx=False, split=True),
    dict(name="Ibuprofen 400 mg, 20 ta tabletka", maker="Ishlab chiqaruvchi", price="18 900 so‘m", old="22 000 so‘m", badge=("−15%", "sale"), rx=False),
    dict(name="Loratadin 10 mg, 10 ta tabletka", maker="Ishlab chiqaruvchi", price="12 300 so‘m", badge=("Yangi", "dark"), rx=False),
    dict(name="Amoksitsillin 500 mg, 16 ta kapsula", maker="Ishlab chiqaruvchi", price="34 000 so‘m", badge=("Rx", "rx"), rx=True),
    dict(name="Vitamin D3 2000 XB, 60 ta kapsula", maker="Ishlab chiqaruvchi", price="96 000 so‘m", badge=("Xit", "dark"), rx=False),
    dict(name="Omeprazol 20 mg, 30 ta kapsula", maker="Ishlab chiqaruvchi", price="21 700 so‘m", sub="Blister: 7 300 so‘m", badge=None, rx=False, split=True),
    dict(name="Sitramon, 10 ta tabletka", maker="Ishlab chiqaruvchi", price="3 900 so‘m", sub="Blister: 3 900 so‘m", badge=None, rx=False),
    dict(name="Akvamaris burun spreyi, 30 ml", maker="Ishlab chiqaruvchi", price="47 500 so‘m", badge=None, rx=False),
    dict(name="Bolalar uchun sirop, 100 ml", maker="Ishlab chiqaruvchi", price="29 800 so‘m", old="33 000 so‘m", badge=("−10%", "sale"), rx=False),
    dict(name="Tonometr avtomatik, yelkaga", maker="Ishlab chiqaruvchi", price="389 000 so‘m", badge=None, rx=False),
]


def pcard(s, x, y, w, p, size="l", fixed_h=None):
    """Mahsulot kartasi. size: l (katta), m (o'rta), s (mobil)."""
    pad = 0
    ih = {"l": 196, "m": 164, "s": 140}[size]
    ns = 14 if size != "s" else 13
    s.g("mahsulot-kartasi")
    s.rect(x, y, w, 0, K["white"])
    k = len(s.parts) - 1
    s.img(x + pad, y + pad, w - 2 * pad, ih, rx=18)
    if p.get("badge"):
        s.badge(x + pad + 8, y + pad + 8, p["badge"][0], p["badge"][1])
    s.circle(x + w - pad - 20, y + pad + 20, 15, K["white"])
    s.ic("heart", x + w - pad - 20, y + pad + 21, 16, K["ink2"])
    cy = y + pad + ih + 22
    for i, ln in enumerate(wrap(p["name"], ns, w - 2 * pad)[:2]):
        s.text(x + pad, cy + i * (ns + 5), ln, ns, 400)
    cy += 2 * (ns + 5) + 2
    s.text(x + pad, cy, p["maker"], 12, 400, K["ink2"], deco="underline")
    cy += 21
    if p.get("rx"):
        s.ic("doc", x + pad + 6, cy - 4, 13, K["anor"], 1.4)
        s.text(x + pad + 16, cy, "Retsept bilan, filialda", 12, 400, K["anor"])
    else:
        s.circle(x + pad + 4, cy - 4, 4, K["firuza"])
        s.text(x + pad + 14, cy, "Yunusobodda bor", 12, 400, K["firuza_d"])
    cy += 28
    s.text(x + pad, cy, p["price"], 18 if size != "s" else 16, 700)
    if p.get("old") and size != "s":
        s.text(x + pad + tw(p["price"], 18, 700) + 14, cy, p["old"], 12, 400, K["ink3"], deco="strike")
    cy += 19
    if size == "s" and p.get("old"):
        s.text(x + pad, cy, p["old"], 11, 400, K["ink3"], deco="strike")
    elif p.get("sub"):
        s.ic("blister", x + pad + 8, cy - 4, 14, K["ink2"], 1.2)
        s.text(x + pad + 20, cy, p["sub"], 12, 400, K["ink2"])
    cy += 13
    bh = 38 if size != "s" else 36
    s.btn(x + pad, cy, w - 2 * pad, bh, "Savatga", "primary", 14 if size != "s" else 13)
    cy += bh
    if size == "l":
        s.text(x + w / 2, cy + 22, "1 bosishda sotib olish", 12, 400, K["ink2"], "middle", "underline")
        cy += 32
    h = (cy + pad - y) if fixed_h is None else fixed_h
    s.parts[k] = f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" fill="{K["white"]}" rx="16"/>'
    s.end()
    return h


def pgrid(s, bp, x, y, w, n_cols, items, gap=None, size=None):
    gap = gap or (20 if wide(bp) else 14 if bp["name"] == "tablet" else 12)
    xs, cw = cols(x, w, n_cols, gap)
    size = size or ("l" if cw >= 215 else "m" if cw >= 180 else "s")
    yy, row_h = y, 0
    for i, p in enumerate(items):
        if i and i % n_cols == 0:
            yy += row_h + gap
            row_h = 0
        row_h = max(row_h, pcard(s, xs[i % n_cols], yy, cw, p, size))
    return yy + row_h - y


def section_head(s, bp, y, title, link=None, sub=None):
    x, W = bp["M"], bp["CW"]
    size = 26 if wide(bp) else 22 if bp["name"] == "tablet" else 20
    s.text(x, y, title, size, 700)
    if sub:
        s.text(x + tw(title, size, 700) + 12, y, sub, 14, 400, K["ink3"])
    if link:
        lw = s.text(x + W - 14, y - 2, link, 14, 400, K["firuza_d"], "end")
        s.ic("chev-r", x + W - 4, y - 7, 14, K["firuza_d"])
    return y + (22 if wide(bp) else 18)


def breadcrumb(s, x, y, items):
    for i, t in enumerate(items):
        last = i == len(items) - 1
        w = s.text(x, y, t, 13, 400, K["ink"] if last else K["ink2"])
        x += w
        if not last:
            s.ic("chev-r", x + 10, y - 4, 11, K["ink3"])
            x += 20
    return y


def tabs(s, x, y, items, active=0, size=15, gap=32, w_line=None):
    xx = x
    for i, t in enumerate(items):
        tw_ = s.text(xx, y, t, size, 700 if i == active else 400, K["ink"] if i == active else K["ink2"])
        if i == active:
            s.rect(xx, y + 12, tw_, 3, K["firuza"], rx=1.5)
        xx += tw_ + gap
    if w_line:
        s.line(x, y + 15, x + w_line, y + 15, K["line"], 1, "butt")
    return xx


def map_box(s, x, y, w, h, pins=(), route=None, courier=None, rx=16, label=None):
    s.g("xarita")
    s.rect(x, y, w, h, K["map"], rx=rx)
    bw, gap = 64, 16
    nx, ny = int((w - 20) // (bw + gap)), int((h - 20) // (52 + gap))
    for i in range(nx):
        for j in range(ny):
            if (i * 3 + j * 5) % 7 == 0:
                continue
            s.rect(x + 14 + i * (bw + gap), y + 14 + j * (52 + gap), bw, 52, K["map_block"], rx=6)
    s.path(f"M{x + 6:.1f},{y + h * 0.78:.1f} C{x + w * 0.3:.1f},{y + h * 0.55:.1f} {x + w * 0.55:.1f},{y + h * 0.95:.1f} {x + w - 6:.1f},{y + h * 0.62:.1f}", "none", K["canal"], 10)
    s.line(x + 6, y + h * 0.36, x + w - 6, y + h * 0.36, K["white"], 9, "butt")
    s.line(x + w * 0.44, y + 6, x + w * 0.44, y + h - 6, K["white"], 9, "butt")
    if route:
        pts = [(x + a * w, y + b * h) for a, b in route]
        s.poly(pts, "none", K["firuza"], 4)
    for (fx, fy, lab, act) in pins:
        px, py = x + fx * w, y + fy * h
        col = K["firuza"] if act else K["ink2"]
        s.path(f"M{px:.1f},{py:.1f} C{px - 13:.1f},{py - 14:.1f} {px - 11:.1f},{py - 30:.1f} {px:.1f},{py - 30:.1f} C{px + 11:.1f},{py - 30:.1f} {px + 13:.1f},{py - 14:.1f} {px:.1f},{py:.1f} Z", col)
        s.circle(px, py - 19, 4.5, K["white"])
        if lab:
            lw = tw(lab, 12, 700) + 16
            s.rect(px - lw / 2, py - 58, lw, 24, K["white"], K["line"], rx=12)
            s.text(px, py - 41, lab, 12, 700, K["ink"], "middle")
    if courier:
        cx, cy = x + courier[0] * w, y + courier[1] * h
        s.circle(cx, cy, 18, K["ink"])
        s.ic("scooter", cx, cy, 20, K["white"], 1.5)
    if label:
        s.note(x + 12, y + h - 10, label)
    # masshtab tugmalari
    s.rect(x + w - 44, y + 14, 32, 64, K["white"], K["line"], rx=10)
    s.ic("plus", x + w - 28, y + 30, 14)
    s.ic("minus", x + w - 28, y + 62, 14)
    s.end()


def summary_box(s, x, y, w, rows, total, button, note=None, progress=None, extra=None):
    s.g("buyurtma-xulosasi")
    s.rect(x, y, w, 0, K["white"])
    k = len(s.parts) - 1
    cy = y + 34
    s.text(x + 20, cy, "Buyurtmangiz", 18, 700)
    cy += 30
    for a, b in rows:
        s.text(x + 20, cy, a, 14, 400, K["ink2"])
        s.text(x + w - 20, cy, b, 14, 400, K["ink"], "end")
        cy += 26
    if progress:
        cy += 2
        s.rect(x + 20, cy, w - 40, 8, K["line"], rx=4)
        s.rect(x + 20, cy, (w - 40) * progress[0], 8, K["firuza"], rx=4)
        cy += 26
        cy += s.para(x + 20, cy, progress[1], 12, w - 40, 17, 400, K["firuza_d"])
    s.line(x + 20, cy, x + w - 20, cy, K["line2"], 1, "butt")
    cy += 32
    s.text(x + 20, cy, "Jami", 18, 700)
    s.text(x + w - 20, cy, total, 20, 700, K["ink"], "end")
    cy += 22
    if extra:
        cy += extra(cy)
    s.btn(x + 20, cy, w - 40, 50, button, "primary", 15)
    cy += 50
    if note:
        cy += 22
        cy += s.para(x + 20, cy, note, 12, w - 40, 17, 400, K["ink2"])
    h = cy + 20 - y
    s.parts[k] = f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" fill="{K["neutral"]}" rx="24"/>'
    s.end()
    return h


def steps_bar(s, x, y, w, items, active):
    xs, cw = cols(x, w, len(items), 8)
    if cw < 120:  # tor ekranda faqat joriy qadam yoziladi
        for i in range(len(items)):
            s.rect(xs[i], y, cw, 4, K["firuza"] if i <= active else K["line"], rx=2)
        s.text(x, y + 26, f"{active + 1}-qadam: {items[active]}", 13, 700, K["ink"])
        s.text(x + w, y + 26, f"{len(items)} qadamdan", 13, 400, K["ink3"], "end")
        return 40
    for i, t in enumerate(items):
        done, cur = i < active, i == active
        s.rect(xs[i], y, cw, 4, K["firuza"] if (done or cur) else K["line"], rx=2)
        col = K["ink"] if cur else K["ink2"] if done else K["ink3"]
        s.text(xs[i], y + 26, f"{i + 1}. {t}", 13, 700 if cur else 400, col)
    return 40
