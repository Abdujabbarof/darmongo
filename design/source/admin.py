# Admin panel: A01–A12. O'lchamlar: desktop 1440, laptop 1280, planshet 768 (filial xodimi).
from core import *

ABPS = {k: BPS[k] for k in ("desktop", "laptop", "tablet")}
NAV = [("grid", "Dashboard"), ("box", "Buyurtmalar"), ("blister", "Mahsulotlar"), ("doc", "Qoldiq"),
       ("plus", "Tovar qabul qilish"), ("pin", "Filiallar"), ("gear", "Sozlamalar"), ("list", "Audit jurnali")]
BG = K["neutral"]


def side_w(bp):
    return dict(desktop=248, laptop=216, tablet=76)[bp["name"]]


def admin_frame(bp, name, active, title, sub=None, staff=False, actions=()):
    """Admin karkasi: chapda siyoh menyu, tepada sarlavha va filial tanlovi. Kontent hududini qaytaradi."""
    s = Svg(bp["W"], f"{name}__{bp['key']}")
    W, nm = bp["W"], bp["name"]
    sw = side_w(bp)
    s.rect(0, 0, W, 0, BG)
    s._bg = len(s.parts) - 1
    s.g("admin-menyu")
    s.rect(0, 0, sw, 0, K["ink"])
    s._side = len(s.parts) - 1
    if nm == "tablet":
        s.logo(14, 40, 18, dark=True, mark_only=True)
    else:
        s.logo(24, 40, 22, dark=True)
    y = 92
    items = NAV if not staff else [n for n in NAV if n[1] in ("Buyurtmalar", "Qoldiq", "Tovar qabul qilish")]
    for ic, t in items:
        on = t == NAV[active][1]
        if nm == "tablet":
            if on:
                s.rect(12, y, sw - 24, 48, K["primary"], rx=14)
            s.ic(ic, sw / 2, y + 24, 20, K["ink"] if on else "#9FB4BA")
        else:
            if on:
                s.rect(12, y, sw - 24, 44, K["primary"], rx=14)
            s.ic(ic, 38, y + 22, 18, K["ink"] if on else "#9FB4BA")
            s.text(60, y + 27, t, 14, 600 if on else 400, K["ink"] if on else "#C9D6DA")
            if t == "Buyurtmalar":
                s.circle(sw - 34, y + 22, 11, K["ink"] if on else "#21414B")
                s.text(sw - 34, y + 26, "9", 11, 600, K["white"], "middle")
        y += 52 if nm != "tablet" else 58
    s.end()
    x = sw + (32 if nm != "tablet" else 20)
    w = W - x - (32 if nm != "tablet" else 20)
    s.g("yuqori-panel")
    size = 28 if nm != "tablet" else 22
    s.text(x, 52, title, size, 800)
    if sub:
        s.text(x, 78, sub, 13, 400, K["ink2"])
    rx_ = x + w
    s.circle(rx_ - 20, 44, 20, K["soft"])
    s.text(rx_ - 20, 50, "F" if staff else "A", 15, 600, K["primary_d"], "middle")
    s.ic("bell", rx_ - 62, 44, 20, K["ink2"])
    s.circle(rx_ - 52, 34, 5, K["danger"])
    lab = "DG-01 Yunusobod" if staff else "Barcha filiallar"
    cw_ = tw(lab, 13, 600) + 48
    s.rect(rx_ - 92 - cw_, 26, cw_, 36, K["white"], K["line2"], rx=18, sw=1.2)
    s.text(rx_ - 92 - cw_ + 16, 49, lab, 13, 600)
    if not staff:
        s.caret(rx_ - 92 - 22, 46, K["ink"])
    ax = rx_ - 92 - cw_ - 12
    for t, kind, icon in reversed(actions):
        bw = tw(t, 13, 600) + (52 if icon else 36)
        ax -= bw
        s.btn(ax, 26, bw, 36, t, kind, 13, icon)
        ax -= 10
    s.end()
    return s, x, (100 if sub else 92) + 8, w


def admin_end(s, y):
    s.h = y + 40
    s.parts[s._bg] = f'<rect x="0" y="0" width="{s.w}" height="{s.h:.1f}" fill="{BG}"/>'
    s.parts[s._side] = f'<rect x="0" y="0" width="{side_w(dict(name=s._bp))}" height="{s.h:.1f}" fill="{K["ink"]}"/>'
    return s


def frame(bp, *a, **kw):
    s, x, y, w = admin_frame(bp, *a, **kw)
    s._bp = bp["name"]
    return s, x, y, w


def card(s, x, y, w, h, title=None, link=None):
    """Oq karta; balandligi keyin aniqlansa, qaytgan indeks orqali almashtiriladi."""
    s.rect(x, y, w, h, K["white"], rx=20)
    k = len(s.parts) - 1
    if title:
        s.text(x + 22, y + 36, title, 16, 600)
    if link:
        s.text(x + w - 22, y + 36, link, 13, 400, K["primary_d"], "end")
    return k


STATUS = {"Yangi": "info", "Yig‘ilmoqda": "soft", "Tayyor": "soft", "Yo‘lda": "soft", "Yetkazildi": "info", "Topshirildi": "info",
          "Bekor qilindi": "rx", "Faol": "soft", "Nofaol": "info", "Rejalashtirilgan": "info", "Vaqtincha yopiq": "rx", "Arxiv": "info",
          "Muddati yaqin": "rx", "Yaroqli": "soft"}


def table(s, x, y, w, spec, rows, rh=54):
    """spec: [(sarlavha, ulush, tekislash)]; katak: matn yoki ('badge', t), ('b', t), ('link', t), ('muted', t)."""
    tot = sum(f for _, f, _ in spec)
    xs, cx = [], x + 18
    for _, f, _ in spec:
        xs.append(cx)
        cx += (w - 36) * f / tot
    widths = [(w - 36) * f / tot for _, f, _ in spec]
    s.rect(x, y, w, 42, K["neutral"], rx=12)
    for i, (t, f, al) in enumerate(spec):
        tx = xs[i] + widths[i] - 8 if al == "r" else xs[i]
        s.text(tx, y + 26, t, 12, 600, K["ink2"], "end" if al == "r" else "start")
    cy = y + 42
    for r in rows:
        for i, cell in enumerate(r):
            al = spec[i][2]
            tx = xs[i] + widths[i] - 8 if al == "r" else xs[i]
            anc = "end" if al == "r" else "start"
            if isinstance(cell, tuple):
                kd, t = cell
                if kd == "badge":
                    bw = tw(t, 11, 700) + 14
                    s.badge(tx - (bw if al == "r" else 0), cy + rh / 2 - 11, t, STATUS.get(t, "info"), 11)
                elif kd == "b":
                    s.text(tx, cy + rh / 2 + 5, t, 14, 600, K["ink"], anc)
                elif kd == "link":
                    s.text(tx, cy + rh / 2 + 5, t, 14, 600, K["primary_d"], anc)
                elif kd == "muted":
                    s.text(tx, cy + rh / 2 + 5, t, 13, 400, K["ink3"], anc)
                elif kd == "danger":
                    s.text(tx, cy + rh / 2 + 5, t, 14, 600, K["danger"], anc)
            else:
                lines = wrap(str(cell), 14, widths[i] - 12)
                s.text(tx, cy + rh / 2 + 5, lines[0] + ("…" if len(lines) > 1 else ""), 14, 400, K["ink"], anc)
        s.line(x + 12, cy + rh, x + w - 12, cy + rh, K["line"], 1, "butt")
        cy += rh
    return cy - y


def field(s, x, y, w, label, value=None, ph="", h=46):
    s.input(x, y + 22, w, h, ph, value, label=label)
    return h + 22 + 18


def toggle_row(s, x, y, w, label, sub, on):
    s.text(x, y + 20, label, 14, 600)
    if sub:
        s.para(x, y + 40, sub, 12, w - 70, 16, 400, K["ink2"], 2)
    s.toggle(x + w - 40, y + 6, on)
    return 62


# ------------------------------------------------------------------ A01 Kirish
def a01(bp):
    s = Svg(bp["W"], f"A01_Xodim_kirishi__{bp['key']}")
    W, H = bp["W"], dict(desktop=900, laptop=800, tablet=1024)[bp["name"]]
    s.rect(0, 0, W, H, K["ink"])
    s.rect(0, 0, W, H, "url(#grad-banner)", op=0.12)
    fw = 440
    x, y = (W - fw) / 2, (H - 520) / 2
    s.logo(x + (fw - 214) / 2, y - 40, 26, dark=True)
    s.rect(x, y, fw, 520, K["white"], rx=28)
    cx, cw = x + 36, fw - 72
    cy = y + 62
    s.text(cx, cy, "Xodimlar uchun kirish", 26, 800)
    cy += 26
    s.text(cx, cy, "Admin panel va filial ekrani", 14, 400, K["ink2"])
    cy += 34
    cy += field(s, cx, cy, cw, "Login", "admin")
    cy += field(s, cx, cy, cw, "Parol", "••••••••••••")
    checkbox_y = cy + 6
    s.rect(cx, checkbox_y - 13, 18, 18, K["primary"], rx=5)
    s.ic("check", cx + 9, checkbox_y - 4, 14, K["ink"], 2)
    s.text(cx + 28, checkbox_y, "Shu qurilmada eslab qolish", 13, 400, K["ink2"])
    cy += 34
    s.btn(cx, cy, cw, 52, "Kirish", "primary", 16)
    cy += 74
    s.para(cx, cy, "Parolni unutgan bo‘lsangiz, Super Admin’ga murojaat qiling. Har bir kirish audit jurnaliga yoziladi.", 12, cw, 17, 400, K["ink2"])
    s.h = H
    return s


# ------------------------------------------------------------------ A02 Dashboard
def a02(bp):
    nm = bp["name"]
    s, x, y, w = frame(bp, "A02_Dashboard", 0, "Dashboard", "Bugun, 9-noyabr — demo ma’lumot")
    kpis = [("Bugungi buyurtmalar", "184", "+12% kechagiga nisbatan", "soft"), ("Bugungi tushum", "27,4 mln so‘m", "+8%", "soft"),
            ("O‘rtacha chek", "148 900 so‘m", "−2%", "info"), ("Onlayn ulushi", "76%", "Maqsad: 70–80%", "info"),
            ("Kechikayotgan", "3 ta buyurtma", "Taxminiy vaqtdan o‘tgan", "rx")]
    n = 5 if nm == "desktop" else 3 if nm == "laptop" else 2
    xs, cw = cols(x, w, n, 16)
    for i, (t, v, d, kd) in enumerate(kpis):
        kx, ky = xs[i % n], y + (i // n) * 132
        s.rect(kx, ky, cw, 116, K["white"], rx=20)
        s.text(kx + 20, ky + 32, t, 13, 400, K["ink2"])
        s.text(kx + 20, ky + 70, v, 24, 800, K["danger"] if kd == "rx" else K["ink"])
        s.text(kx + 20, ky + 96, d, 12, 500, K["danger"] if kd == "rx" else K["primary_d"])
    y += ((len(kpis) - 1) // n + 1) * 132 + 4
    two = nm != "tablet"
    cw1 = w * 0.64 if two else w
    card(s, x, y, cw1, 320, "Tushum, oxirgi 30 kun", "Buyurtmalar soni bilan")
    vals = [62, 70, 58, 75, 80, 66, 90, 84, 88, 95, 72, 78, 99, 104, 92, 86, 110, 118, 101, 96, 120, 126, 114, 108, 130, 138, 122, 128, 140, 146]
    gx, gy, gw, gh = x + 30, y + 70, cw1 - 60, 210
    for k in range(5):
        s.line(gx, gy + k * gh / 4, gx + gw, gy + k * gh / 4, K["line"], 1, "butt")
    bw = gw / len(vals)
    for i, v in enumerate(vals):
        bh = gh * v / 150
        s.rect(gx + i * bw + bw * 0.18, gy + gh - bh, bw * 0.64, bh, K["primary"] if i == len(vals) - 1 else K["tint"], rx=3)
    s.poly([(gx + i * bw + bw / 2, gy + gh - gh * (v * 0.8) / 150) for i, v in enumerate(vals)], "none", K["primary_d"], 2)
    s.note(gx, gy + gh + 26, "Ustunlar — tushum, chiziq — buyurtmalar soni")
    if two:
        sx, sw_ = x + cw1 + 16, w - cw1 - 16
        sy = y
    else:
        sx, sw_, sy = x, w, y + 336
    card(s, sx, sy, sw_, 320, "Hozir holatlar bo‘yicha")
    for i, (t, c) in enumerate((("Yangi", 6), ("Yig‘ilmoqda", 9), ("Tayyor", 4), ("Yo‘lda", 11), ("Bekor qilindi", 2))):
        ry = sy + 78 + i * 46
        s.badge(sx + 22, ry - 15, t, STATUS[t], 12)
        s.text(sx + sw_ - 22, ry, str(c), 18, 600, K["ink"], "end")
    y = (y + 336) if two else (sy + 336)
    if two:
        tw1 = w * 0.6
        k = card(s, x, y, tw1, 0)
        s.text(x + 22, y + 36, "Filiallar — bugun", 16, 600)
        th = table(s, x + 12, y + 56, tw1 - 24, [("Filial", 3, "l"), ("Buyurtma", 1.4, "r"), ("Tushum", 2, "r"), ("O‘rtacha vaqt", 1.8, "r")],
                   [[("b", "DG-01 Yunusobod"), "24", "3,9 mln", "31 daq"], [("b", "DG-04 Chilonzor"), "21", "3,1 mln", "36 daq"],
                    [("b", "DG-02 Minor"), "18", "2,8 mln", "29 daq"], [("b", "DG-07 Olmazor"), "15", "2,2 mln", "41 daq"],
                    [("b", "DG-03 Mirobod"), "14", "2,0 mln", "33 daq"]], 48)
        s.parts[k] = f'<rect x="{x:.1f}" y="{y:.1f}" width="{tw1:.1f}" height="{th + 76:.1f}" fill="{K["white"]}" rx="20"/>'
        ax_, aw = x + tw1 + 16, w - tw1 - 16
    else:
        th = -76
        ax_, aw = x, w
    ay = y if two else y
    for i, (t, sub, kd) in enumerate((("Muddati yaqin partiyalar", "37 ta partiya 60 kundan kam qoldi", "rx"),
                                      ("Kam qoldiq", "112 ta pozitsiya 5 birlikdan kam", "info"),
                                      ("Narx tasdig‘ini kutmoqda", "2 ta o‘zgarish ±30% dan katta", "info"))):
        s.rect(ax_, ay, aw, 96, K["white"], rx=20)
        s.circle(ax_ + 40, ay + 48, 20, K["danger_t"] if kd == "rx" else K["soft"])
        s.ic("alert", ax_ + 40, ay + 48, 18, K["danger"] if kd == "rx" else K["primary_d"])
        s.text(ax_ + 72, ay + 42, t, 15, 600)
        s.para(ax_ + 72, ay + 64, sub, 13, aw - 92, 17, 400, K["ink2"], 1)
        ay += 108
    y = max(y + th + 76, ay) + 4
    return admin_end(s, y)


# ------------------------------------------------------------------ A03 Mahsulotlar, A04 Mahsulot
def a03(bp):
    nm = bp["name"]
    s, x, y, w = frame(bp, "A03_Mahsulotlar", 2, "Mahsulotlar", "132 ta, shundan 4 tasi nofaol", actions=[("Mahsulot qo‘shish", "primary", "plus")])
    s.rect(x, y, w, 0, K["white"])
    k = len(s.parts) - 1
    s.input(x + 18, y + 18, min(w * 0.4, 380), 44, "Nomi, xalqaro nomi yoki SKU", icon="search")
    fx = x + 18 + min(w * 0.4, 380) + 12
    for i, t in enumerate(["Toifa", "Retseptli", "Bo‘lib sotiladi", "Nofaollar"] if nm != "tablet" else ["Toifa", "Filtrlar"]):
        fx += s.chip(fx, y + 23, t, False, 34, 13) + 8
    rows = [[("muted", "DG-P-0001"), ("b", "Paratsetamol 500 mg, 10 ta tabletka"), "Og‘riq qoldiruvchi", "—", "Ha", ("b", "4 500"), ("badge", "Faol")],
            [("muted", "DG-P-0014"), ("b", "Omeprazol 20 mg, 30 ta kapsula"), "Hazm qilish", "—", "Ha", ("b", "21 700"), ("badge", "Faol")],
            [("muted", "DG-P-0022"), ("b", "Amoksitsillin 500 mg, 16 ta kapsula"), "Antibiotiklar", "Rx", "Yo‘q", ("b", "34 000"), ("badge", "Faol")],
            [("muted", "DG-P-0031"), ("b", "Insulin, 10 ml"), "Endokrin tizim", "Rx", "Yo‘q", ("b", "186 000"), ("badge", "Faol")],
            [("muted", "DG-P-0047"), ("b", "Vitamin D3 2000 XB, 60 ta"), "Vitaminlar", "—", "Yo‘q", ("b", "96 000"), ("badge", "Faol")],
            [("muted", "DG-P-0063"), ("b", "Loratadin 10 mg, 10 ta tabletka"), "Allergiya", "—", "Yo‘q", ("b", "12 300"), ("badge", "Nofaol")],
            [("muted", "DG-P-0071"), ("b", "Ibuprofen 400 mg, 20 ta tabletka"), "Og‘riq qoldiruvchi", "—", "Ha", ("b", "18 900"), ("badge", "Faol")]]
    if nm == "tablet":
        spec = [("Nomi", 4, "l"), ("Narx, so‘m", 1.6, "r"), ("Holat", 1.4, "l")]
        rows = [[r[1], r[5], r[6]] for r in rows]
    else:
        spec = [("SKU", 1.3, "l"), ("Nomi", 3.6, "l"), ("Toifa", 2, "l"), ("Rx", 0.6, "l"), ("Bo‘lib sotish", 1.3, "l"), ("Narx, so‘m", 1.3, "r"), ("Holat", 1.1, "l")]
    th = table(s, x + 12, y + 80, w - 24, spec, rows, 56)
    cy = y + 80 + th + 20
    s.text(x + 22, cy + 10, "1–7 / 132", 13, 400, K["ink2"])
    s.text(x + w - 22, cy + 10, "Keyingi sahifa", 13, 600, K["primary_d"], "end")
    cy += 36
    s.parts[k] = f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{cy - y:.1f}" fill="{K["white"]}" rx="20"/>'
    return admin_end(s, cy)


def a04(bp):
    nm = bp["name"]
    s, x, y, w = frame(bp, "A04_Mahsulot_kartasi", 2, "Omeprazol 20 mg, 30 ta kapsula", "SKU DG-P-0014 — oxirgi o‘zgarish 08.11, admin",
                       actions=[("Saqlash", "primary", None)])
    two = nm != "tablet"
    lw = w * 0.6 if two else w
    k = card(s, x, y, lw, 0, "Asosiy ma’lumot")
    cy = y + 58
    xs, fw = cols(x + 22, lw - 44, 2, 16)
    pairs = [("Nomi (o‘zbekcha)", "Omeprazol 20 mg, 30 ta kapsula"), ("Nomi (ruscha)", "Омепразол 20 мг, 30 капсул"),
             ("Xalqaro nomi (modda)", "Omeprazol"), ("Toifa", "Hazm qilish tizimi"), ("Ishlab chiqaruvchi", "Ishlab chiqaruvchi, Hindiston"),
             ("Dori shakli", "Kapsula"), ("Qadoqdagi birlik", "30 kapsula"), ("Blisterda", "10 kapsula")]
    for i, (lab, val) in enumerate(pairs):
        field(s, xs[i % 2], cy + (i // 2) * 86, fw, lab, val)
    cy += 4 * 86 + 6
    for i, (t, sub, on) in enumerate((("Bo‘lib sotish", "Blister bilan sotishga ruxsat", True), ("Retseptli (Rx)", "Faqat filialda, e-retsept bilan", False),
                                      ("Sovuq zanjir", "Faqat olib ketish", False), ("Faol", "Saytda va ilovada ko‘rinadi", True))):
        toggle_row(s, xs[i % 2], cy + (i // 2) * 70, fw, t, sub, on)
    cy += 2 * 70 + 10
    s.parts[k] = f'<rect x="{x:.1f}" y="{y:.1f}" width="{lw:.1f}" height="{cy - y:.1f}" fill="{K["white"]}" rx="20"/>'
    if two:
        px, pw, py = x + lw + 16, w - lw - 16, y
    else:
        px, pw, py = x, w, cy + 16
    k = card(s, px, py, pw, 0, "Narx")
    iy = py + 58
    iy += field(s, px + 22, iy, pw - 44, "Qadoq narxi, so‘m", "29 000")
    s.rect(px + 22, iy - 12, pw - 44, 0, K["danger_t"])
    kb = len(s.parts) - 1
    hh = s.para(px + 50, iy + 16, "Narx 33,6% ga oshyapti (21 700 → 29 000). 30% dan katta o‘zgarish tasdiq talab qiladi.", 13, pw - 100, 18, 400, K["ink"])
    s.ic("alert", px + 36, iy + 12, 16, K["danger"])
    s.parts[kb] = f'<rect x="{px + 22:.1f}" y="{iy - 12:.1f}" width="{pw - 44:.1f}" height="{hh + 30:.1f}" fill="{K["danger_t"]}" rx="14"/>'
    iy += hh + 34
    s.rect(px + 22, iy - 13, 18, 18, K["white"], K["line2"], rx=5, sw=1.4)
    s.para(px + 50, iy, "O‘zgarishni tasdiqlayman (audit jurnaliga yoziladi)", 13, pw - 80, 18, 400, K["ink2"])
    iy += 30
    iy += field(s, px + 22, iy, pw - 44, "Sabab", None, "Masalan: distribyutor narxi o‘zgardi")
    s.text(px + 22, iy + 6, "Blister narxi avtomatik: 9 700 so‘m", 13, 500, K["primary_d"])
    iy += 36
    s.line(px + 22, iy, px + pw - 22, iy, K["line"], 1, "butt")
    iy += 30
    s.text(px + 22, iy, "Narx tarixi", 15, 600)
    iy += 12
    th = table(s, px + 12, iy, pw - 24, [("Sana", 1.2, "l"), ("Narx", 1, "r"), ("Kim", 1, "l")],
               [["08.11.2026", ("b", "21 700"), "admin"], ["01.10.2026", ("b", "20 500"), "admin"], ["12.08.2026", ("b", "19 900"), "admin"]], 44)
    iy += th + 20
    s.parts[k] = f'<rect x="{px:.1f}" y="{py:.1f}" width="{pw:.1f}" height="{iy - py:.1f}" fill="{K["white"]}" rx="20"/>'
    return admin_end(s, max(cy, iy))


# ------------------------------------------------------------------ A05 Filiallar, A06 Filial
BR = [("DG-01", "Yunusobod", "Yunusobod", "Faol", "1 284", "4"), ("DG-02", "Minor", "Mirzo Ulug‘bek", "Faol", "1 190", "2"),
      ("DG-03", "Mirobod", "Mirobod", "Faol", "1 075", "3"), ("DG-04", "Chilonzor", "Chilonzor", "Faol", "1 241", "5"),
      ("DG-09", "Uchtepa", "Uchtepa", "Vaqtincha yopiq", "932", "0"), ("DG-24", "Yangihayot", "Yangihayot", "Faol", "860", "1"),
      ("DG-25", "Sergeli-2", "Sergeli", "Rejalashtirilgan", "0", "0")]


def a05(bp):
    nm = bp["name"]
    s, x, y, w = frame(bp, "A05_Filiallar", 5, "Filiallar", "24 ta faol, 1 ta vaqtincha yopiq, 1 ta rejalashtirilgan", actions=[("Filial qo‘shish", "primary", "plus")])
    two = nm == "desktop"
    lw = w * 0.62 if two else w
    s.rect(x, y, lw, 0, K["white"])
    k = len(s.parts) - 1
    fx = x + 18
    for i, t in enumerate(["Hammasi", "Faol", "Vaqtincha yopiq", "Rejalashtirilgan", "Arxiv"][: 5 if nm != "tablet" else 3]):
        fx += s.chip(fx, y + 20, t, i == 0, 34, 13) + 8
    if nm == "tablet":
        spec = [("Filial", 2.6, "l"), ("Holat", 2, "l"), ("Ochiq buyurtma", 1.4, "r")]
        rows = [[("b", f"{b[0]} {b[1]}"), ("badge", b[3]), b[5]] for b in BR]
    else:
        spec = [("Kod", 0.9, "l"), ("Nomi", 1.6, "l"), ("Tuman", 1.6, "l"), ("Holat", 1.8, "l"), ("Pozitsiya", 1.1, "r"), ("Ochiq buyurtma", 1.4, "r")]
        rows = [[("muted", b[0]), ("b", b[1]), b[2], ("badge", b[3]), b[4], b[5]] for b in BR]
    th = table(s, x + 12, y + 70, lw - 24, spec, rows, 54)
    cy = y + 70 + th + 20
    s.parts[k] = f'<rect x="{x:.1f}" y="{y:.1f}" width="{lw:.1f}" height="{cy - y:.1f}" fill="{K["white"]}" rx="20"/>'
    if two:
        map_box(s, x + lw + 16, y, w - lw - 16, cy - y, [(0.4, 0.3, "DG-01", True), (0.62, 0.22, None, True), (0.55, 0.55, None, True),
                                                          (0.22, 0.62, None, False), (0.8, 0.7, None, True), (0.7, 0.42, "DG-25", False)], rx=20)
    else:
        cy += 16
        map_box(s, x, cy, w, 300, [(0.4, 0.3, "DG-01", True), (0.62, 0.22, None, True), (0.7, 0.42, "DG-25", False)], rx=20)
        cy += 300
    return admin_end(s, cy)


def a06(bp):
    nm = bp["name"]
    s, x, y, w = frame(bp, "A06_Filial_kartasi", 5, "DG-01 Yunusobod", "Ochilgan: 15.01.2027 (reja) — barcha o‘zgarishlar tarixda saqlanadi", actions=[("Saqlash", "primary", None)])
    two = nm != "tablet"
    lw = w * 0.58 if two else w
    k = card(s, x, y, lw, 0, "Filial ma’lumoti")
    cy = y + 58
    xs, fw = cols(x + 22, lw - 44, 2, 16)
    for i, (lab, val) in enumerate((("Kod", "DG-01 (avtomatik)"), ("Nomi", "Yunusobod"), ("Manzil", "Yunusobod tumani, Amir Temur ko‘chasi, 108"),
                                     ("Telefon", "+998 71 200-00-01"), ("Ish vaqti", "Har kuni, 24 soat"), ("Koordinata", "41.3754, 69.2408"))):
        field(s, xs[i % 2], cy + (i // 2) * 86, fw, lab, val)
    cy += 3 * 86
    map_box(s, x + 22, cy, lw - 44, 220, [(0.5, 0.55, "DG-01", True)], label="Pinni surib aniq joyni belgilang")
    cy += 244
    s.parts[k] = f'<rect x="{x:.1f}" y="{y:.1f}" width="{lw:.1f}" height="{cy - y:.1f}" fill="{K["white"]}" rx="20"/>'
    if two:
        px, pw, py = x + lw + 16, w - lw - 16, y
    else:
        px, pw, py = x, w, cy + 16
    k = card(s, px, py, pw, 0, "Holat")
    iy = py + 58
    s.badge(px + 22, iy, "Faol", "soft", 13)
    iy += 44
    s.btn(px + 22, iy, pw - 44, 44, "Vaqtincha yopish", "outline", 14)
    iy += 54
    s.btn(px + 22, iy, pw - 44, 44, "Arxivlash", "danger", 14)
    iy += 56
    iy += s.para(px + 22, iy, "Arxivlash faqat ochiq buyurtma va qoldiq bo‘lmaganda mumkin. Hozir: 4 ta ochiq buyurtma, 1 284 pozitsiya qoldiq.", 12, pw - 44, 17, 400, K["ink2"]) + 16
    s.line(px + 22, iy, px + pw - 22, iy, K["line"], 1, "butt")
    iy += 30
    s.text(px + 22, iy, "Holatlar tarixi", 15, 600)
    iy += 22
    iy += timeline(s, px + 22, iy + 10, pw - 44, [("Faol", "15.01.2027"), ("Rejalashtirilgan", "02.12.2026")], 0) + 24
    s.parts[k] = f'<rect x="{px:.1f}" y="{py:.1f}" width="{pw:.1f}" height="{iy - py:.1f}" fill="{K["white"]}" rx="20"/>'
    return admin_end(s, max(cy, iy))


def timeline(s, x, y, w, items, current):
    for i, (t, tm) in enumerate(items):
        cy = y + i * 52
        if i < len(items) - 1:
            s.line(x + 10, cy + 10, x + 10, cy + 52, K["line2"], 2, "butt")
        s.circle(x + 10, cy, 10, K["primary"] if i == current else K["white"], None if i == current else K["line2"], 2)
        s.text(x + 32, cy + 5, t, 14, 600 if i == current else 400)
        s.text(x + w, cy + 5, tm, 12, 400, K["ink2"], "end")
    return len(items) * 52 - 20


# ------------------------------------------------------------------ A07 Qoldiq, A08 Tovar qabul qilish
def a07(bp):
    nm = bp["name"]
    staff = nm == "tablet"
    s, x, y, w = frame(bp, "A07_Qoldiq", 3, "Qoldiq", "Partiyalar bo‘yicha, FEFO tartibida", staff=staff)
    s.rect(x, y, w, 0, K["white"])
    k = len(s.parts) - 1
    s.input(x + 18, y + 18, min(w * 0.36, 340), 44, "Mahsulot nomi yoki seriya", icon="search")
    fx = x + 18 + min(w * 0.36, 340) + 12
    for i, t in enumerate(["Muddati yaqin", "Kam qoldiq"]):
        fx += s.chip(fx, y + 23, t, i == 0, 34, 13) + 8
    rows = [[("b", "Omeprazol 20 mg, 30 ta"), ("muted", "OM2408A"), ("danger", "10.12.2026"), "36", "6", ("b", "30"), ("badge", "Muddati yaqin")],
            [("b", "Omeprazol 20 mg, 30 ta"), ("muted", "OM2502C"), "31.03.2028", "60", "0", ("b", "60"), ("badge", "Yaroqli")],
            [("b", "Ibuprofen 400 mg, 20 ta"), ("muted", "IB2405K"), ("danger", "28.12.2026"), "14", "2", ("b", "12"), ("badge", "Muddati yaqin")],
            [("b", "Insulin, 10 ml"), ("muted", "IN2509S"), "30.06.2027", "8", "1", ("b", "7"), ("badge", "Yaroqli")],
            [("b", "Paratsetamol 500 mg, 10 ta"), ("muted", "PR2410D"), "31.10.2028", "120", "9", ("b", "111"), ("badge", "Yaroqli")]]
    if nm == "tablet":
        spec = [("Mahsulot", 3, "l"), ("Muddat", 1.6, "l"), ("Mavjud", 1, "r")]
        rows = [[r[0], r[2], r[5]] for r in rows]
    else:
        spec = [("Mahsulot", 3, "l"), ("Seriya", 1.3, "l"), ("Yaroqlilik muddati", 1.6, "l"), ("Bor", 0.8, "r"), ("Band", 0.8, "r"), ("Mavjud", 0.9, "r"), ("Belgi", 1.6, "l")]
    th = table(s, x + 12, y + 80, w - 24, spec, rows, 54)
    cy = y + 80 + th + 18
    s.note(x + 22, cy + 8, "Birlik — qadoq yoki blister (mahsulot sozlamasiga ko‘ra). Mavjud = bor − band. Muddati yaqin: 60 kundan kam")
    cy += 30
    s.parts[k] = f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{cy - y:.1f}" fill="{K["white"]}" rx="20"/>'
    return admin_end(s, cy)


def a08(bp):
    nm = bp["name"]
    staff = nm == "tablet"
    s, x, y, w = frame(bp, "A08_Tovar_qabul_qilish", 4, "Tovar qabul qilish", "Partiya va yaroqlilik muddati bilan", staff=staff, actions=[("Qabul qilish", "primary", "check")])
    k = card(s, x, y, w, 0, "Hujjat")
    n = 4 if nm != "tablet" else 2
    xs, fw = cols(x + 22, w - 44, n, 16)
    for i, (lab, val) in enumerate((("Filial", "DG-01 Yunusobod"), ("Yetkazib beruvchi", "Distribyutor nomi"), ("Hujjat raqami", "YuX-0458"), ("Sana", "09.11.2026"))):
        field(s, xs[i % n], y + 58 + (i // n) * 86, fw, lab, val)
    cy = y + 58 + ((3 // n) + 1) * 86 + 4
    s.parts[k] = f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{cy - y:.1f}" fill="{K["white"]}" rx="20"/>'
    y = cy + 16
    k = card(s, x, y, w, 0, "Qatorlar", "3 ta qator")
    rows = [[("b", "Omeprazol 20 mg, 30 ta"), ("muted", "OM2511B"), "31.05.2028", "40 qadoq", "15 200"],
            [("b", "Ibuprofen 400 mg, 20 ta"), ("muted", "IB2511A"), "30.11.2027", "60 qadoq", "11 400"],
            [("b", "Paratsetamol 500 mg, 10 ta"), ("muted", "PR2309X"), ("danger", "01.11.2026 — muddati o‘tgan"), "100 qadoq", "2 300"]]
    if nm == "tablet":
        spec = [("Mahsulot", 2.4, "l"), ("Muddat", 2, "l"), ("Soni", 1.1, "r")]
        rows = [[r[0], r[2], r[3]] for r in rows]
    else:
        spec = [("Mahsulot", 3, "l"), ("Seriya", 1.3, "l"), ("Yaroqlilik muddati", 2.3, "l"), ("Soni", 1.2, "r"), ("Xarid narxi", 1.2, "r")]
    th = table(s, x + 12, y + 56, w - 24, spec, rows, 54)
    cy = y + 56 + th + 18
    s.rect(x + 22, cy, w - 44, 54, K["danger_t"], rx=14)
    s.ic("alert", x + 46, cy + 27, 16, K["danger"])
    s.para(x + 68, cy + 32, "3-qator: muddati o‘tgan partiyani qabul qilib bo‘lmaydi (expired_batch).", 13, w - 110, 17, 500, K["ink"], 1)
    cy += 70
    s.btn(x + 22, cy, 200, 44, "Qator qo‘shish", "outline", 14, "plus")
    s.btn(x + 234, cy, 240 if nm != "tablet" else 200, 44, "Shtrix-kod skaneri", "outline", 14)
    cy += 64
    s.parts[k] = f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{cy - y:.1f}" fill="{K["white"]}" rx="20"/>'
    return admin_end(s, cy)


# ------------------------------------------------------------------ A09 Buyurtmalar, A10 Buyurtma
ORD = [("DG-240123", "14:09", "Yetkazish", "DG-07 Olmazor", "312 000", "Yangi", "2 daq"),
       ("DG-240122", "14:06", "Olib ketish", "DG-01 Yunusobod", "23 400", "Yig‘ilmoqda", "5 daq"),
       ("DG-240121", "14:02", "Yetkazish", "DG-01 Yunusobod", "144 500", "Yo‘lda", "13 daq"),
       ("DG-240118", "13:47", "Olib ketish", "DG-01 Yunusobod", "67 500", "Tayyor", "22 daq"),
       ("DG-240117", "13:40", "Yetkazish", "DG-12 Sergeli", "58 200", "Yetkazildi", "—"),
       ("DG-240115", "13:21", "Olib ketish", "DG-05 Minor", "9 800", "Bekor qilindi", "—")]


def a09(bp):
    nm = bp["name"]
    if nm == "tablet":
        s, x, y, w = frame(bp, "A09_Buyurtmalar", 1, "Buyurtmalar", "Filial ekrani — faqat DG-01", staff=True)
        cols_ = [("Yangi", [("DG-240124", "Olib ketish", "2 ta mahsulot", "1 daq")]),
                 ("Yig‘ilmoqda", [("DG-240122", "Olib ketish", "3 ta mahsulot", "5 daq")]),
                 ("Tayyor", [("DG-240118", "Olib ketish", "4 ta, Rx bor", "22 daq"), ("DG-240120", "Yetkazish", "2 ta, kuryer kutilmoqda", "8 daq")])]
        xs, cw = cols(x, w, 3, 12)
        hmax = 0
        for i, (t, items) in enumerate(cols_):
            cy = y
            s.badge(xs[i], cy, t, STATUS[t], 12)
            s.text(xs[i] + cw, cy + 16, str(len(items)), 14, 600, K["ink2"], "end")
            cy += 36
            for no, how, what, age in items:
                s.rect(xs[i], cy, cw, 150, K["white"], rx=18)
                s.text(xs[i] + 16, cy + 30, no, 15, 600)
                s.text(xs[i] + 16, cy + 52, how, 13, 400, K["ink2"])
                s.text(xs[i] + 16, cy + 72, what, 13, 400, K["danger"] if "Rx" in what else K["ink2"])
                s.text(xs[i] + 16, cy + 94, f"Kutmoqda: {age}", 12, 500, K["primary_d"])
                lab = {"Yangi": "Yig‘ishni boshlash", "Yig‘ilmoqda": "Tayyor", "Tayyor": "Topshirish"}[t]
                s.btn(xs[i] + 12, cy + 106, cw - 24, 34, lab, "primary", 12)
                cy += 162
            hmax = max(hmax, cy - y)
        s.note(x, y + hmax + 18, "Filial xodimi faqat o‘z filiali buyurtmalarini ko‘radi; holat tugmalari holatlar mashinasiga mos")
        return admin_end(s, y + hmax + 30)
    s, x, y, w = frame(bp, "A09_Buyurtmalar", 1, "Buyurtmalar", "Bugun 184 ta, hozir faol 30 ta")
    s.rect(x, y, w, 0, K["white"])
    k = len(s.parts) - 1
    fx = x + 18
    for i, t in enumerate(["Faol", "Yangi", "Yig‘ilmoqda", "Tayyor", "Yo‘lda", "Yakunlangan", "Bekor qilingan"]):
        fx += s.chip(fx, y + 20, t, i == 0, 34, 13) + 8
    rows = [[("link", o[0]), o[1], o[2], o[3], ("b", o[4]), ("badge", o[5]), ("muted", o[6])] for o in ORD]
    th = table(s, x + 12, y + 70, w - 24, [("Raqam", 1.3, "l"), ("Vaqt", 0.8, "l"), ("Usul", 1.2, "l"), ("Filial", 1.8, "l"), ("Summa", 1.1, "r"), ("Holat", 1.4, "l"), ("Kutmoqda", 1, "r")], rows, 54)
    cy = y + 70 + th + 20
    s.parts[k] = f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{cy - y:.1f}" fill="{K["white"]}" rx="20"/>'
    return admin_end(s, cy)


def a10(bp):
    nm = bp["name"]
    staff = nm == "tablet"
    s, x, y, w = frame(bp, "A10_Buyurtma_kartasi", 1, "Buyurtma DG-240118", "Olib ketish — DG-01 Yunusobod, 13:47", staff=staff)
    two = nm != "tablet"
    lw = w * 0.6 if two else w
    k = card(s, x, y, lw, 0, "Mahsulotlar va partiyalar (FEFO)")
    rows = [[("b", "Omeprazol 20 mg — blister"), "2", ("muted", "OM2408A, 10.12.2026")],
            [("b", "Ibuprofen 400 mg — qadoq"), "1", ("muted", "IB2405K, 28.12.2026")],
            [("b", "Amoksitsillin 500 mg — qadoq, Rx"), "1", ("muted", "AM2506B, 30.06.2027")]]
    th = table(s, x + 12, y + 56, lw - 24, [("Mahsulot", 2.6, "l"), ("Soni", 0.6, "r"), ("Partiya", 2, "l")], rows, 52)
    cy = y + 56 + th + 16
    s.rect(x + 22, cy, lw - 44, 0, K["danger_t"])
    kb = len(s.parts) - 1
    s.ic("rx", x + 44, cy + 26, 18, K["danger"])
    s.text(x + 64, cy + 30, "E-retsept: 2611-0045-7781", 14, 600)
    s.rect(x + 64, cy + 48, 18, 18, K["white"], K["line2"], rx=5, sw=1.4)
    s.text(x + 92, cy + 62, "Farmatsevt retseptni tekshirdi", 13, 400, K["ink2"])
    s.parts[kb] = f'<rect x="{x + 22:.1f}" y="{cy:.1f}" width="{lw - 44:.1f}" height="84" fill="{K["danger_t"]}" rx="14"/>'
    cy += 100
    s.text(x + 22, cy + 6, "Jami: 67 500 so‘m — to‘lov filialda", 15, 600)
    cy += 30
    s.parts[k] = f'<rect x="{x:.1f}" y="{y:.1f}" width="{lw:.1f}" height="{cy - y:.1f}" fill="{K["white"]}" rx="20"/>'
    if two:
        px, pw, py = x + lw + 16, w - lw - 16, y
    else:
        px, pw, py = x, w, cy + 16
    k = card(s, px, py, pw, 0, "Holat")
    iy = py + 58
    s.badge(px + 22, iy, "Tayyor", "soft", 13)
    iy += 44
    iy += field(s, px + 22, iy, pw - 44, "Mijoz aytgan olish kodi", None, "4 xonali kod")
    s.btn(px + 22, iy, pw - 44, 46, "Topshirildi", "primary", 15)
    iy += 56
    s.btn(px + 22, iy, pw - 44, 42, "Bekor qilish", "danger", 14)
    iy += 58
    s.line(px + 22, iy, px + pw - 22, iy, K["line"], 1, "butt")
    iy += 30
    s.text(px + 22, iy, "Voqealar", 15, 600)
    iy += 24
    iy += timeline(s, px + 22, iy + 8, pw - 44, [("Tayyor", "13:57"), ("Yig‘ilmoqda", "13:49"), ("Qabul qilindi", "13:47")], 0) + 24
    s.text(px + 22, iy, "Mijoz: Umar, +998 90 ***-45-67", 13, 400, K["ink2"])
    iy += 24
    s.parts[k] = f'<rect x="{px:.1f}" y="{py:.1f}" width="{pw:.1f}" height="{iy - py:.1f}" fill="{K["white"]}" rx="20"/>'
    return admin_end(s, max(cy, iy))


# ------------------------------------------------------------------ A11 Sozlamalar, A12 Audit
def a11(bp):
    nm = bp["name"]
    s, x, y, w = frame(bp, "A11_Sozlamalar", 6, "Sozlamalar", "Faqat Super Admin; har bir o‘zgarish audit jurnaliga yoziladi", actions=[("Saqlash", "primary", None)])
    groups = [("Yetkazib berish", [("Yetkazish narxi, so‘m", "15 000"), ("Bepul yetkazish chegarasi, so‘m", "150 000 dan ortiq"),
                                   ("Tayyorlash vaqti, daqiqa", "10"), ("Kuryer tezligi, km/soat", "20"), ("Yo‘l koeffitsienti", "1,3")]),
              ("Band qilish va saqlash", [("To‘lovni kutish, daqiqa", "15"), ("Olib ketishni kutish, soat", "24"), ("Kuryer javobi, soniya", "120")]),
              ("Ogohlantirishlar", [("Muddati yaqin, kun", "60"), ("Kam qoldiq, birlik", "5")])]
    n = 2 if nm != "tablet" else 1
    xs, gw = cols(x, w, n, 16)
    col_y = [y] * n
    for t, fields_ in groups:
        c = col_y.index(min(col_y))
        gx, gy = xs[c], col_y[c]
        k = card(s, gx, gy, gw, 0, t)
        iy = gy + 58
        for lab, val in fields_:
            iy += field(s, gx + 22, iy, gw - 44, lab, val) - 4
        s.parts[k] = f'<rect x="{gx:.1f}" y="{gy:.1f}" width="{gw:.1f}" height="{iy - gy + 6:.1f}" fill="{K["white"]}" rx="20"/>'
        col_y[c] = iy + 22
    c = col_y.index(min(col_y))
    gx, gy = xs[c], col_y[c]
    k = card(s, gx, gy, gw, 0, "Qoidalar")
    iy = gy + 58
    for t, sub, on in (("Retseptli dorilarni onlayn buyurtma qilish", "E-retsept raqami bilan, faqat olib ketish", True),
                       ("Sovuq zanjir dorilarini yetkazish", "O‘chiq — faqat olib ketish", False),
                       ("Yetkazishda naqd to‘lov", "O‘chiq — D-54: kuryer buyurtmasi faqat onlayn", False)):
        iy += toggle_row(s, gx + 22, iy, gw - 44, t, sub, on) + 6
    s.parts[k] = f'<rect x="{gx:.1f}" y="{gy:.1f}" width="{gw:.1f}" height="{iy - gy + 6:.1f}" fill="{K["white"]}" rx="20"/>'
    col_y[c] = iy + 22
    return admin_end(s, max(col_y) - 10)


def a12(bp):
    nm = bp["name"]
    s, x, y, w = frame(bp, "A12_Audit_jurnali", 7, "Audit jurnali", "Oxirgi 200 ta yozuv — faqat Super Admin")
    s.rect(x, y, w, 0, K["white"])
    k = len(s.parts) - 1
    fx = x + 18
    for i, t in enumerate(["Hammasi", "Narxlar", "Filiallar", "Buyurtmalar", "Sozlamalar", "Kirishlar"][: 6 if nm != "tablet" else 4]):
        fx += s.chip(fx, y + 20, t, i == 0, 34, 13) + 8
    rows = [["09.11 14:05", ("b", "admin"), "Narx o‘zgartirildi", "Omeprazol 20 mg", ("muted", "20 500 → 21 700")],
            ["09.11 13:58", ("b", "filial01"), "Buyurtma holati", "DG-240118", ("muted", "Yig‘ilmoqda → Tayyor")],
            ["09.11 12:40", ("b", "admin"), "Filial holati", "DG-09 Uchtepa", ("muted", "Faol → Vaqtincha yopiq")],
            ["09.11 11:02", ("b", "admin"), "Sozlama", "Yetkazishda naqd to‘lov", ("muted", "yoqilgan → o‘chirilgan")],
            ["09.11 09:00", ("b", "filial01"), "Kirish", "Planshet, DG-01", ("muted", "muvaffaqiyatli")],
            ["08.11 18:21", ("b", "admin"), "Tovar qabul qilindi", "YuX-0451, DG-01", ("muted", "3 ta qator")]]
    if nm == "tablet":
        spec = [("Vaqt", 1.2, "l"), ("Kim", 1, "l"), ("Amal", 2.2, "l")]
        rows = [[r[0], r[1], r[2]] for r in rows]
    else:
        spec = [("Vaqt", 1.1, "l"), ("Kim", 1, "l"), ("Amal", 1.7, "l"), ("Obyekt", 1.9, "l"), ("O‘zgarish", 2.2, "l")]
    th = table(s, x + 12, y + 70, w - 24, spec, rows, 54)
    cy = y + 70 + th + 20
    s.parts[k] = f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{cy - y:.1f}" fill="{K["white"]}" rx="20"/>'
    return admin_end(s, cy)


ADMIN = dict(a01=a01, a02=a02, a03=a03, a04=a04, a05=a05, a06=a06, a07=a07, a08=a08, a09=a09, a10=a10, a11=a11, a12=a12)
