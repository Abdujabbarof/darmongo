# Header, footer va pastki menyu — 4 breakpoint uchun.
from core import *

QUICK = ["Aksiyalar", "Chegirmalar", "Bepul yetkazish", "DarmonGo tavsiya qiladi",
         "Shamollash va gripp", "Yurak va qon tomir", "Allergiya", "Teri parvarishi"]


def logo(s, x, y, size=22, col=None):
    """Brend lockup'i: y — matn tayanch chizig'i (eski chaqiruvlar o'zgarmasin), size — taxminiy shrift o'lchami."""
    h = size * 1.2
    return s.logo(x, y - size * 0.36, h, dark=(col == K["white"]))


def lang_switch(s, right, y):
    """Til almashtirgich (backend uz/ru'ni qo'llaydi). O'ng chetdan chiziladi, kengligini qaytaradi."""
    w = 84
    x = right - w
    s.rect(x, y, w, 26, K["white"], rx=13)
    s.rect(x + 3, y + 3, 38, 20, K["ink"], rx=10)
    s.text(x + 22, y + 17, "O‘z", 11, 600, K["white"], "middle")
    s.text(x + 62, y + 17, "Ру", 11, 600, K["ink2"], "middle")
    return w


def branch_band(s, bp, y, h=40):
    """DarmonGo'ning asosiy g'oyasi — tanlangan filial har sahifada ko'rinadi."""
    s.g("filial-paneli")
    s.rect(0, y, bp["W"], h, K["soft"])
    x = bp["M"]
    s.ic("pin", x + 8, y + h / 2, 16, K["primary_d"], 1.6)
    x += 22
    x += s.text(x, y + h / 2 + 5, "Toshkent", 13, 600, K["ink"]) + 12
    lab = "Yunusobod filiali, 24/7"
    pw = tw(lab, 13) + 40
    s.rect(x, y + (h - 26) / 2, pw, 26, K["white"], rx=13)
    s.text(x + 12, y + h / 2 + 5, lab, 13, 400, K["ink"])
    s.caret(x + pw - 20, y + h / 2 + 1, K["ink"])
    if wide(bp):
        rx = bp["M"] + bp["CW"]
        links = ["Dorixonalar", "Retseptlarim", "Yetkazib berish", "Yordam"]
        rx -= lang_switch(s, rx, y + (h - 26) / 2) + 20
        rx -= s.text(rx, y + h / 2 + 5, "+998 71 200-00-00", 13, 600, K["ink"], "end") + 28
        for t in reversed(links):
            rx -= s.text(rx, y + h / 2 + 5, t, 13, 400, K["ink2"], "end") + 24
    elif bp["name"] == "tablet":
        lw_ = lang_switch(s, bp["M"] + bp["CW"], y + (h - 26) / 2)
        s.text(bp["M"] + bp["CW"] - lw_ - 16, y + h / 2 + 5, "+998 71 200-00-00", 13, 600, K["ink"], "end")
    s.end()
    return y + h


def header(s, bp, cart=2, quick=True, query=None):
    W, M, CW = bp["W"], bp["M"], bp["CW"]
    s.g("header")
    if wide(bp):
        y = branch_band(s, bp, 0)
        s.rect(0, y, W, 84, K["white"])
        lw = logo(s, M, y + 50)
        kx = M + lw + 28
        s.rect(kx, y + 19, 136, 46, K["ink"], rx=23)
        s.ic("menu", kx + 28, y + 42, 18, K["white"], 2)
        s.text(kx + 46, y + 47, "Katalog", 15, 700, K["white"])
        icons_w = 3 * 78
        sx = kx + 136 + 16
        sw = M + CW - icons_w - 20 - sx
        s.rect(sx, y + 19, sw, 46, K["neutral"], rx=23)
        if query:
            s.text(sx + 22, y + 47, query, 15, 400, K["ink"])
            s.ic("close", sx + sw - 62, y + 42, 14, K["ink3"])
        else:
            s.text(sx + 22, y + 47, "Dori, ta’sir qiluvchi modda yoki ishlab chiqaruvchi", 14, 400, K["ink3"])
        s.circle(sx + sw - 23, y + 42, 19, K["firuza"])
        s.ic("search", sx + sw - 23, y + 42, 18, K["ink"], 2)
        ix = M + CW - icons_w + 39
        for kind, lab in (("heart", "Sevimlilar"), ("cart", "Savat"), ("user", "Kirish")):
            s.ic(kind, ix, y + 34, 22)
            s.text(ix, y + 66, lab, 12, 400, K["ink2"], "middle")
            if kind == "cart" and cart:
                s.circle(ix + 13, y + 22, 9, K["primary"])
                s.text(ix + 13, y + 26, str(cart), 11, 700, K["ink"], "middle")
            ix += 78
        y += 84
        if quick:
            s.line(0, y, W, y, K["line"], 1, "butt")
            qx = M
            for i, t in enumerate(QUICK):
                if qx + tw(t, 14) > M + CW:
                    break
                qx += s.text(qx, y + 28, t, 14, 600 if i < 3 else 400) + 32
            y += 48
            s.line(0, y, W, y, K["line"], 1, "butt")
    elif bp["name"] == "tablet":
        y = branch_band(s, bp, 0)
        s.rect(0, y, W, 64, K["white"])
        s.ic("menu", M + 12, y + 32, 22, K["ink"], 2)
        logo(s, M + 44, y + 40, 20)
        ix = M + CW - 12
        for kind in ("user", "cart", "heart"):
            s.ic(kind, ix, y + 32, 22)
            if kind == "cart" and cart:
                s.circle(ix + 12, y + 20, 8, K["primary"])
                s.text(ix + 12, y + 24, str(cart), 10, 700, K["ink"], "middle")
            ix -= 52
        y += 64
        s.rect(M, y, CW, 46, K["neutral"], rx=23)
        if query:
            s.text(M + 22, y + 28, query, 15, 400, K["ink"])
            s.ic("close", M + CW - 62, y + 23, 14, K["ink3"])
        else:
            s.text(M + 22, y + 28, "Dori, modda yoki ishlab chiqaruvchi", 14, 400, K["ink3"])
        s.circle(M + CW - 23, y + 23, 19, K["firuza"])
        s.ic("search", M + CW - 23, y + 23, 18, K["ink"], 2)
        y += 60
        if quick:
            qx = M
            for i, t in enumerate(QUICK):
                qx += s.chip(qx, y, t, False, 34, 13) + 8
            y += 50
        s.line(0, y, W, y, K["line"], 1, "butt")
    else:
        y = 0
        s.rect(0, y, W, 56, K["white"])
        s.ic("menu", M + 11, y + 28, 22, K["ink"], 2)
        logo(s, M + 40, y + 35, 18)
        s.ic("phone", M + CW - 12, y + 28, 20)
        y += 56
        y = branch_band(s, bp, y, 36)
        y += 10
        s.rect(M, y, CW, 44, K["neutral"], rx=22)
        s.ic("search", M + 22, y + 22, 18, K["ink2"])
        if query:
            s.text(M + 42, y + 27, query, 15, 400, K["ink"])
            s.ic("close", M + CW - 20, y + 22, 14, K["ink3"])
        else:
            s.text(M + 42, y + 27, "Dori yoki modda nomi", 14, 400, K["ink3"])
        y += 56
    s.end()
    return y


def checkout_header(s, bp):
    """Rasmiylashtirishda chalg'ituvchi menyular yo'q — faqat logotip va yordam."""
    W, M, CW = bp["W"], bp["M"], bp["CW"]
    s.g("rasmiylashtirish-header")
    h = 72 if bp["name"] != "mobile" else 56
    s.rect(0, 0, W, h, K["white"])
    if bp["name"] == "mobile":
        s.ic("chev-l", M + 10, h / 2, 20)
        s.text(W / 2, h / 2 + 6, "Rasmiylashtirish", 16, 700, K["ink"], "middle")
        s.ic("phone", M + CW - 10, h / 2, 20)
    else:
        logo(s, M, h / 2 + 8, 20)
        s.text(M + CW, h / 2 + 5, "Yordam: +998 71 200-00-00", 14, 700, K["ink"], "end")
        s.text(W / 2, h / 2 + 5, "Xavfsiz rasmiylashtirish", 13, 400, K["ink2"], "middle")
    s.line(0, h, W, h, K["line"], 1, "butt")
    s.end()
    return h


FOOT = [
    ("Katalog", ["Dori vositalari", "Vitaminlar va BAD", "Ona va bola", "Gigiyena va parvarish", "Tibbiy buyumlar", "Tibbiy asboblar"]),
    ("Yordam", ["Qanday buyurtma berish", "To‘lov va band qilish", "Yetkazib berish", "Qaytarish va almashtirish", "Savol-javob", "Elektron cheklar"]),
    ("Hujjatlar", ["Litsenziya", "Masofadan savdo ruxsati", "Ommaviy oferta", "Maxfiylik siyosati", "Shaxsiy ma’lumotlarga rozilik", "Reklama xabarlariga rozilik"]),
    ("Kompaniya", ["Biz haqimizda", "Tarix va jamoa", "Dorixonalar", "Maqolalar", "Sharhlar", "Kontaktlar"]),
    ("Hamkorlik va ish", ["Hamkorlarga", "Ijaraga joy taklif qilish", "Yetkazib beruvchilarga", "Vakansiyalar", "Bonus dasturi"]),
]
LEGAL = "Kuryer orqali faqat retseptsiz dorilar va boshqa tovarlar yetkaziladi. Retseptli dorilar filialda elektron retsept bilan beriladi. Narx barcha filiallarda bir xil va buyurtma berilgach o‘zgarmaydi."


def footer(s, bp, y):
    W, M, CW = bp["W"], bp["M"], bp["CW"]
    s.g("footer")
    s.rect(0, y, W, 0, K["ink"])
    k = len(s.parts) - 1
    light, dim = K["white"], "#9FB4BA"
    cy = y + 56
    if wide(bp):
        logo(s, M, cy, 17, light)
        s.text(M, cy + 46, "+998 71 200-00-00", 18, 700, light)
        s.text(M, cy + 70, "Har kuni, 24 soat", 13, 400, dim)
        s.btn(M, cy + 96, 150, 42, "App Store", "outline", 13)
        s.btn(M, cy + 148, 150, 42, "Google Play", "outline", 13)
        xs, cw = cols(M + 230, CW - 230, 5, 20)
        for i, (t, items) in enumerate(FOOT):
            s.text(xs[i], cy, t, 15, 700, light)
            for j, it in enumerate(items):
                s.para(xs[i], cy + 34 + j * 28, it, 13, cw, 16, 400, dim, 1)
        cy += 230
    elif bp["name"] == "tablet":
        logo(s, M, cy, 22, light)
        s.text(M + CW, cy, "+998 71 200-00-00", 18, 700, light, "end")
        cy += 48
        xs, cw = cols(M, CW, 3, 20)
        for i, (t, items) in enumerate(FOOT):
            cx, ry = xs[i % 3], cy + (i // 3) * 230
            s.text(cx, ry, t, 15, 700, light)
            for j, it in enumerate(items):
                s.text(cx, ry + 32 + j * 27, it, 13, 400, dim)
        cy += 460
        s.btn(M, cy, 160, 42, "App Store", "outline", 13)
        s.btn(M + 172, cy, 160, 42, "Google Play", "outline", 13)
        cy += 62
    else:
        logo(s, M, cy - 8, 20, light)
        s.text(M, cy + 30, "+998 71 200-00-00", 17, 700, light)
        s.text(M, cy + 52, "Har kuni, 24 soat", 12, 400, dim)
        cy += 76
        for t, _ in FOOT:
            s.line(M, cy, M + CW, cy, "#21414B", 1, "butt")
            s.text(M, cy + 33, t, 15, 700, light)
            s.ic("plus", M + CW - 10, cy + 28, 16, dim)
            cy += 54
        s.line(M, cy, M + CW, cy, "#21414B", 1, "butt")
        cy += 20
        s.btn(M, cy, (CW - 12) / 2, 42, "App Store", "outline", 13)
        s.btn(M + (CW + 12) / 2, cy, (CW - 12) / 2, 42, "Google Play", "outline", 13)
        cy += 62
    s.line(M, cy, M + CW, cy, "#21414B", 1, "butt")
    cy += 24
    px = M
    for pay in ["Uzcard", "Humo", "Visa", "Payme", "Click"]:
        pw = tw(pay, 12, 700) + 24
        if px + pw > M + CW:
            break
        s.rect(px, cy, pw, 30, "#173843", "#2A4A55", rx=8)
        s.text(px + pw / 2, cy + 20, pay, 12, 700, dim, "middle")
        px += pw + 8
    if wide(bp):
        s.para(M + 420, cy + 12, LEGAL, 12, CW - 420, 17, 400, dim)
        cy += 70
    else:
        cy += 50
        cy += s.para(M, cy, LEGAL, 12, CW, 17, 400, dim) + 10
    s.text(M, cy, "© 2026 DarmonGo. Barcha huquqlar himoyalangan.", 12, 400, dim)
    cy += 36
    s.parts[k] = f'<rect x="0" y="{y:.1f}" width="{W}" height="{cy - y:.1f}" fill="{K["ink"]}"/>'
    s.end()
    return cy


def bottom_nav(s, bp, y, active=0):
    W = bp["W"]
    s.note(W / 2, y + 18, "Pastki menyu ekranda doim ko‘rinib turadi", "middle")
    y += 28
    s.g("pastki-menyu")
    s.rect(0, y, W, 66, K["white"], K["line"])
    items = [("mark", "Bosh sahifa"), ("grid", "Katalog"), ("cart", "Savat"), ("heart", "Sevimlilar"), ("user", "Profil")]
    cw = W / 5
    for i, (ic, t) in enumerate(items):
        cx = cw * i + cw / 2
        col = K["primary_d"] if i == active else K["ink2"]
        s.ic(ic, cx, y + 24, 20, col)
        s.text(cx, y + 52, t, 11, 700 if i == active else 400, col, "middle")
        if ic == "cart":
            s.circle(cx + 12, y + 14, 8, K["primary"])
            s.text(cx + 12, y + 18, "2", 10, 700, K["ink"], "middle")
    s.end()
    return y + 66


def sticky_bar(s, bp, y, left_top, left_bottom, button, kind="primary"):
    """Mobil va planshetda pastda qotib turadigan amal paneli."""
    W, M, CW = bp["W"], bp["M"], bp["CW"]
    s.note(W / 2, y + 18, "Bu panel ekran pastida qotib turadi", "middle")
    y += 28
    s.g("qotirilgan-panel")
    s.rect(0, y, W, 80, K["white"], K["line"])
    s.text(M, y + 34, left_top, 18, 700)
    s.text(M, y + 56, left_bottom, 12, 400, K["ink2"])
    bw = min(220, CW * 0.52)
    s.btn(M + CW - bw, y + 16, bw, 48, button, kind, 15)
    s.end()
    return y + 80
