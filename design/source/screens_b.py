# S13–S20: mahsulot, filiallarda mavjudlik, savat, rasmiylashtirish, to'lov, tasdiq, kuzatish.
from core import *
from layout import *
from screens_a import page_top, n_cards

OMEP = dict(P[5])
ANALOGS = [dict(P[5], name="Omeprazol 20 mg, 14 ta kapsula", price="11 900 so‘m", sub="Blister: 6 100 so‘m"),
           dict(P[5], name="Omeprazol 40 mg, 28 ta kapsula", price="38 400 so‘m", sub=None, badge=("Xit", "dark")),
           dict(P[5], name="Omeprazol 20 mg, 30 ta kapsula (Germaniya)", price="26 900 so‘m", sub=None),
           dict(P[5], name="Omeprazol 20 mg, 30 ta kapsula (Hindiston)", price="44 300 so‘m", old="49 000 so‘m", badge=("−10%", "sale"), sub=None),
           dict(P[5], name="Omeprazol 10 mg, 10 ta kapsula", price="6 800 so‘m", sub=None)]
CART_D = [("Omeprazol 20 mg, 30 ta kapsula", "Blister — 10 kapsula", "2", "14 600 so‘m", "7 300 so‘m / blister", False),
          ("Ibuprofen 400 mg, 20 ta tabletka", "Qadoq", "1", "18 900 so‘m", None, False),
          ("Vitamin D3 2000 XB, 60 ta kapsula", "Qadoq", "1", "96 000 so‘m", None, False)]
CART_P = [CART_D[0], CART_D[1], ("Amoksitsillin 500 mg, 16 ta kapsula", "Qadoq", "1", "34 000 so‘m", None, True)]
BRANCHES = [("DarmonGo Yunusobod", "Yunusobod tumani, Amir Temur ko‘chasi, 108", "1,2 km", "12 qadoq", True, "Eng yaqin"),
            ("DarmonGo Minor", "Mirzo Ulug‘bek tumani, Minor massivi, 21", "2,6 km", "7 qadoq", True, None),
            ("DarmonGo Mirobod", "Mirobod tumani, Oybek ko‘chasi, 36", "3,1 km", "3 qadoq", True, None),
            ("DarmonGo Chilonzor", "Chilonzor tumani, Bunyodkor shoh ko‘chasi, 9", "4,8 km", "15 qadoq", True, None),
            ("DarmonGo Sergeli", "Sergeli tumani, Yangi Sergeli ko‘chasi, 4", "9,4 km", "4 qadoq", True, None),
            ("DarmonGo Yakkasaroy", "Yakkasaroy tumani, Shota Rustaveli ko‘chasi, 53", "5,0 km", "9 qadoq", True, None)]
PINS = [(0.38, 0.30, "Yunusobod", True), (0.62, 0.22, None, False), (0.55, 0.55, None, False), (0.22, 0.62, None, False), (0.80, 0.70, None, False), (0.70, 0.42, None, False)]


def card_box(s, x, y, w, h, fill=None, stroke=True, rx=20):
    s.rect(x, y, w, h, fill or K["white"], K["line"] if stroke else None, rx=rx, sw=1.2)


def end_page(s, bp, y, mobile_nav=0, sticky=None):
    y = footer(s, bp, y + 40)
    if bp["name"] == "mobile":
        if sticky:
            y = sticky_bar(s, bp, y, *sticky)
        else:
            y = bottom_nav(s, bp, y, mobile_nav)
    s.h = y
    return s


# ------------------------------------------------------------------ S13 Mahsulot sahifasi
def gallery(s, x, y, w, mobile=False):
    s.g("rasmlar")
    h = w * (0.86 if not mobile else 0.8)
    s.img(x, y, w, h, rx=24)
    if mobile:
        s.dots(x + w / 2, y + h + 18, 4, 0)
        s.end()
        return h + 34
    xs, cw = cols(x, w, 4, 12)
    for i in range(4):
        s.rect(xs[i], y + h + 14, cw, cw * 0.8, K["img"], K["firuza"] if i == 0 else K["img_line"], rx=14, sw=1.6 if i == 0 else 1)
    s.end()
    return h + 14 + cw * 0.8


FACTS = [("Ta’sir qiluvchi modda", "Omeprazol", True), ("Ishlab chiqaruvchi", "Ishlab chiqaruvchi, Hindiston", True),
         ("Dori shakli", "Kapsula", False), ("Dozasi", "20 mg", False), ("Qadoqda", "30 ta (3 blister, har birida 10 ta)", False),
         ("Saqlash sharoiti", "25 °C dan yuqori bo‘lmagan haroratda", False), ("Yaroqlilik muddati", "2028-yil martgacha", False)]


def info_col(s, x, y, w, title_size=26):
    s.g("asosiy-ma’lumot")
    cy = y + title_size
    cy += s.para(x, cy, "Omeprazol 20 mg, 30 ta kapsula", title_size, w, title_size + 8, 700) + 4
    bx = x
    bx += s.badge(bx, cy - 6, "Retseptsiz", "soft", 12) + 8
    bx += s.badge(bx, cy - 6, "Blister bilan sotiladi", "info", 12) + 8
    cy += 40
    s.stars(x, cy, 5, 4.6, 15)
    s.text(x + 96, cy + 5, "4,6", 14, 700)
    s.text(x + 124, cy + 5, "128 ta sharh", 14, 400, K["firuza_d"], deco="underline")
    cy += 36
    for lab, val, link in FACTS:
        s.text(x, cy, lab, 13, 400, K["ink2"])
        lh = s.para(x + 170, cy, val, 13, w - 170, 18, 400, K["firuza_d"] if link else K["ink"])
        cy += max(lh, 18) + 12
    s.text(x, cy + 6, "Yo‘riqnomani to‘liq o‘qish", 14, 700, K["firuza_d"], deco="underline")
    cy += 30
    s.rect(x, cy, w, 64, K["paxta"], rx=14)
    s.ic("doc", x + 24, cy + 32, 18, K["ink2"])
    s.para(x + 46, cy + 27, "Qarshi ko‘rsatmalar bor. Qo‘llashdan oldin mutaxassis bilan maslahatlashing.", 13, w - 60, 18, 400, K["ink2"])
    cy += 64
    s.end()
    return cy - y


def buy_box(s, x, y, w, framed=True):
    s.g("xarid-bloki")
    pad = 22 if framed else 0
    if framed:
        s.rect(x, y, w, 0, K["white"])
        k = len(s.parts) - 1
    cx, cw, cy = x + pad, w - 2 * pad, y + pad
    s.seg(cx, cy, cw, ["Qadoq — 30 ta", "Blister — 10 ta"], 1, 44, 13)
    cy += 86
    s.text(cx, cy, "7 300 so‘m", 30, 700)
    s.text(cx + tw("7 300 so‘m", 30, 700) + 12, cy, "1 blister", 14, 400, K["ink2"])
    cy += 24
    s.text(cx, cy, "1 kapsula ≈ 730 so‘m. Butun qadoq — 21 700 so‘m", 13, 400, K["ink2"])
    cy += 24
    s.qty(cx, cy, "2", 48, 124)
    s.btn(cx + 136, cy, cw - 136, 48, "Savatga", "primary", 15, "cart")
    cy += 60
    s.btn(cx, cy, cw, 46, "1 bosishda sotib olish", "outline", 14)
    cy += 68
    s.rect(cx, cy, cw, 0, K["firuza_t"])
    k2 = len(s.parts) - 1
    iy = cy + 30
    s.ic("pin", cx + 22, iy - 5, 18, K["firuza_d"])
    s.text(cx + 40, iy, "Yunusobod filialida bor", 14, 700, K["ink"])
    s.text(cx + 40, iy + 20, "12 qadoq yoki 36 blister", 12, 400, K["ink2"])
    iy += 48
    for ic, t, sub in (("box", "Olib ketish — bepul", "Bugun, 10 daqiqada tayyor"), ("scooter", "Yetkazib berish — 15 000 so‘m", "Taxminan 40 daqiqa; 150 000 so‘mdan ortiq bepul")):
        s.ic(ic, cx + 22, iy - 5, 18, K["ink"])
        s.text(cx + 40, iy, t, 13, 700)
        s.para(cx + 40, iy + 19, sub, 12, cw - 56, 16, 400, K["ink2"])
        iy += 52
    s.text(cx + 16, iy + 4, "18 ta filialda bor — xaritada ko‘rish", 13, 700, K["firuza_d"], deco="underline")
    iy += 26
    s.parts[k2] = f'<rect x="{cx:.1f}" y="{cy:.1f}" width="{cw:.1f}" height="{iy - cy:.1f}" fill="{K["firuza_t"]}" rx="16"/>'
    cy = iy + 18
    s.ic("heart", cx + 10, cy + 12, 18, K["ink"])
    s.text(cx + 28, cy + 17, "Sevimlilarga qo‘shish", 14, 400)
    cy += 28 + pad
    if framed:
        s.parts[k] = f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{cy - y:.1f}" fill="{K["white"]}" stroke="{K["line"]}" stroke-width="1.2" rx="22"/>'
    s.end()
    return cy - y


INSTR = ["Tarkibi", "Farmakologik ta’siri", "Qo‘llanilishi", "Qarshi ko‘rsatmalar", "Qo‘llash usuli va dozasi", "Nojo‘ya ta’sirlari", "Saqlash sharoiti"]


def s13(bp):
    s = Svg(bp["W"], f"S13_Mahsulot_sahifasi__{bp['key']}")
    M, CW, nm = bp["M"], bp["CW"], bp["name"]
    y = header(s, bp)
    y += 30 if nm != "mobile" else 22
    if nm == "mobile":
        s.ic("chev-l", M + 6, y - 4, 14, K["ink2"])
        s.text(M + 18, y, "Hazm qilish tizimi", 13, 400, K["ink2"])
    else:
        breadcrumb(s, M, y, ["Bosh sahifa", "Katalog", "Dori vositalari", "Hazm qilish tizimi", "Omeprazol 20 mg, 30 ta kapsula"])
    y += 30
    if wide(bp):
        gw, iw = (440, 400) if nm == "desktop" else (420, 380)
        bw = CW - gw - iw - 60
        h1 = gallery(s, M, y, gw)
        h2 = info_col(s, M + gw + 30, y, iw)
        h3 = buy_box(s, M + gw + iw + 60, y, bw)
        y += max(h1, h2, h3) + 56
    elif nm == "tablet":
        gw = CW * 0.46
        h1 = gallery(s, M, y, gw)
        h2 = info_col(s, M + gw + 24, y, CW - gw - 24, 22)
        y += max(h1, h2) + 24
        y += buy_box(s, M, y, CW) + 48
    else:
        y += gallery(s, M, y, CW, True)
        y += info_col(s, M, y, CW, 22) + 20
        y += buy_box(s, M, y, CW) + 40

    s.g("tablar")
    tab_items = ["Tavsif", "Yo‘riqnoma", "Analoglar 12", "Sharhlar 128", "Filiallarda 18"]
    if nm == "mobile":
        for t in tab_items[:4]:
            s.line(M, y, M + CW, y, K["line"], 1, "butt")
            s.text(M, y + 34, t, 16, 700)
            s.ic("chev-d", M + CW - 12, y + 29, 16, K["ink2"])
            y += 56
        s.line(M, y, M + CW, y, K["line"], 1, "butt")
        y += 36
    else:
        tabs(s, M, y, tab_items, 1, 16, 34, CW)
        y += 50
        if wide(bp):
            s.rect(M, y, 250, 330, K["paxta"], rx=18)
            for i, t in enumerate(INSTR):
                s.text(M + 20, y + 36 + i * 40, t, 14, 700 if i == 0 else 400, K["firuza_d"] if i == 0 else K["ink2"])
            tx, tw_ = M + 290, CW - 290
        else:
            tx, tw_ = M, CW
        cy = y
        for t in INSTR[:4]:
            s.text(tx, cy + 20, t, 18, 700)
            cy += 36
            cy += s.bars(tx, cy, tw_, 3, 20, 9) + 14
        s.btn(tx, cy, 260, 44, "Yo‘riqnomani to‘liq ochish", "outline")
        y = max(cy + 44, y + (330 if wide(bp) else 0)) + 60
    s.end()

    for title, items in (("Analoglar — ta’sir qiluvchi moddasi bir xil", ANALOGS), ("Ko‘pincha birga olishadi", [P[0], P[6], P[7], P[2], P[4]])):
        s.g("karusel")
        y = section_head(s, bp, y, title if nm != "mobile" else title.split(" — ")[0], "Barchasi")
        y += 18
        n = n_cards(bp)
        y += pgrid(s, bp, M, y, CW, n, items[:n]) + 56
        s.end()

    s.g("sharhlar")
    y = section_head(s, bp, y, "Sharhlar", None, "128 ta")
    y += 18
    sw = 300 if nm != "mobile" else CW
    s.rect(M, y, sw, 270, K["paxta"], rx=20)
    s.text(M + 24, y + 62, "4,6", 44, 700)
    s.stars(M + 110, y + 46, 5, 4.6, 16)
    s.text(M + 110, y + 70, "128 ta sharh asosida", 12, 400, K["ink2"])
    for i, frac in enumerate((0.78, 0.14, 0.05, 0.02, 0.01)):
        ry = y + 104 + i * 22
        s.text(M + 24, ry + 4, str(5 - i), 12, 700)
        s.rect(M + 42, ry - 5, sw - 90, 8, K["line"], rx=4)
        s.rect(M + 42, ry - 5, (sw - 90) * frac, 8, K["firuza"], rx=4)
    s.btn(M + 24, y + 214, sw - 48, 40, "Sharh yozish", "outline", 13)
    if nm == "mobile":
        y += 290
        rx_, rw = M, CW
        n = 1
    else:
        rx_, rw = M + sw + 24, CW - sw - 24
        n = 2 if rw > 600 else 1
    xs, cw = cols(rx_, rw, n, 20)
    for i in range(n):
        card_box(s, xs[i], y, cw, 270, K["white"])
        s.circle(xs[i] + 40, y + 42, 18, K["line2"])
        s.text(xs[i] + 68, y + 38, ["Nodira", "Bekzod"][i], 15, 700)
        s.text(xs[i] + 68, y + 58, "3-noyabr", 12, 400, K["ink3"])
        s.stars(xs[i] + 22, y + 92, 5, 5 - i, 14)
        s.bars(xs[i] + 22, y + 118, cw - 44, 5, 20, 9)
        s.text(xs[i] + 22, y + 250, "Foydali sharh (12)", 13, 400, K["ink2"])
    y += 270
    s.end()
    return end_page(s, bp, y, 1, ("7 300 so‘m", "1 blister, 2 dona tanlangan", "Savatga"))


# ------------------------------------------------------------------ S14 Filiallarda mavjudlik
def branch_row(s, x, y, w, b, compact=False, radio=None, disabled=False, extra=None):
    name, addr, dist, stock, all_ok, tag = b
    h = 118 if not compact else 132
    s.g("filial-qatori")
    card_box(s, x, y, w, h, K["white"] if not radio else (K["firuza_t"] if radio == "on" else K["white"]), True, 18)
    tx = x + 20
    if radio:
        s.radio(x + 28, y + 32, radio == "on")
        tx = x + 52
    col = K["ink3"] if disabled else K["ink"]
    nw = s.text(tx, y + 36, name, 16, 700, col)
    if tag:
        s.badge(tx + nw + 10, y + 21, tag, "soft", 11)
    if not compact:
        s.text(x + w - 18, y + 36, dist, 14, 700, col, "end")
    s.para(tx, y + 60, addr, 13, w - (tx - x) - 20, 17, 400, K["ink3"] if disabled else K["ink2"], 1)
    ry = y + (92 if not compact else 90)
    s.ic("clock", tx + 7, ry - 4, 14, K["firuza_d"] if not disabled else K["ink3"])
    s.text(tx + 20, ry, "Ochiq, 24/7", 13, 400, K["firuza_d"] if not disabled else K["ink3"])
    s.text(tx + 120, ry, extra if extra else f"Qoldiq: {stock}", 13, 400, K["anor"] if disabled else K["ink"])
    if not radio and not compact:
        s.btn(x + w - 190, y + 66, 172, 38, "Shu filialdan olish", "outline", 13)
    if compact:
        s.text(x + w - 18, ry, dist, 13, 700, col, "end")
    s.end()
    return h


def s14(bp):
    s = Svg(bp["W"], f"S14_Filiallarda_mavjudlik__{bp['key']}")
    M, CW, nm = bp["M"], bp["CW"], bp["name"]
    y = header(s, bp)
    y = page_top(s, bp, y, ["Bosh sahifa", "Omeprazol 20 mg", "Filiallarda mavjudlik"] if nm != "mobile" else ["Omeprazol 20 mg", "Filiallar"], "18 ta filialda bor")
    s.g("mahsulot-qisqacha")
    s.img(M, y - 8, 56, 56, rx=12)
    s.text(M + 70, y + 14, "Omeprazol 20 mg, 30 ta kapsula", 15, 700)
    s.text(M + 70, y + 36, "Qadoq — 21 700 so‘m, blister — 7 300 so‘m", 13, 400, K["ink2"])
    s.end()
    y += 74
    s.g("boshqaruv")
    if nm == "mobile":
        s.seg(M, y, CW, ["Ro‘yxat", "Xarita"], 0, 42)
        y += 56
        s.input(M, y, CW, 46, "Manzil yoki tuman", icon="search")
        y += 58
        x = M
        for i, t in enumerate(["Hozir ochiq", "24/7", "Yetkazish mumkin"]):
            x += s.chip(x, y, t, i == 0) + 8
        y += 52
    else:
        iw = 320 if wide(bp) else 260
        s.input(M, y, iw, 46, "Manzil yoki tuman", icon="search")
        x = M + iw + 16
        for i, t in enumerate(["Hozir ochiq", "24/7", "Yetkazish mumkin"]):
            x += s.chip(x, y + 6, t, i == 0) + 8
        s.text(M + CW, y + 29, "Avval eng yaqini", 14, 700, K["ink"], "end")
        y += 66
    s.end()
    if wide(bp):
        lw = CW * 0.47
        cy = y
        for b in BRANCHES:
            cy += branch_row(s, M, cy, lw, b) + 12
        map_box(s, M + lw + 24, y, CW - lw - 24, cy - y - 12, PINS, label="Pin bosilganda filial kartasi ochiladi")
        y = cy + 20
    elif nm == "tablet":
        map_box(s, M, y, CW, 320, PINS)
        y += 340
        for b in BRANCHES:
            y += branch_row(s, M, y, CW, b) + 12
    else:
        for b in BRANCHES[:5]:
            y += branch_row(s, M, y, CW, b, compact=True) + 10
        s.note(M, y + 12, "«Xarita» tabida — filiallar xaritada, pastda tanlangan filial kartasi")
        y += 24
    s.btn(M + (CW - min(CW, 320)) / 2, y + 10, min(CW, 320), 46, "Yana 12 ta filial", "outline")
    y += 56
    return end_page(s, bp, y, 1)


# ------------------------------------------------------------------ S15 Savat
def cart_row(s, x, y, w, it, compact=False):
    name, unit, q, price, unit_price, rx = it
    h = 150 if not compact else 168
    s.g("savat-qatori")
    card_box(s, x, y, w, h, K["white"], True, 18)
    s.checkbox(x + 18, y + 40, "", True)
    iw = 96 if not compact else 72
    s.img(x + 50, y + 22, iw, iw, rx=14)
    tx = x + 50 + iw + 18
    tw_ = w - (tx - x) - (220 if not compact else 16)
    s.para(tx, y + 40, name, 15, tw_, 20, 700, None, 2)
    bx = tx
    bx += s.badge(bx, y + 64, unit, "soft" if unit != "Qadoq" else "info", 11) + 8
    if rx:
        s.badge(bx, y + 64, "Rx — faqat filialda", "rx", 11)
    if not rx:
        s.circle(tx + 4, y + 106, 4, K["firuza"])
        s.text(tx + 14, y + 110, "Yunusobodda bor", 12, 400, K["firuza_d"])
    else:
        s.text(tx, y + 110, "Elektron retsept kerak bo‘ladi", 12, 400, K["anor"])
    if not compact:
        s.qty(x + w - 300, y + 30, q, 40, 112)
        s.text(x + w - 22, y + 50, price, 18, 700, K["ink"], "end")
        if unit_price:
            s.text(x + w - 22, y + 72, unit_price, 12, 400, K["ink2"], "end")
        s.ic("heart", x + w - 70, y + 118, 18, K["ink2"])
        s.ic("trash", x + w - 34, y + 118, 18, K["ink2"])
    else:
        s.qty(tx, y + 122, q, 34, 100)
        s.text(x + w - 16, y + 144, price, 16, 700, K["ink"], "end")
        s.ic("trash", x + w - 22, y + 40, 18, K["ink2"])
    s.end()
    return h


def s15(bp):
    s = Svg(bp["W"], f"S15_Savat__{bp['key']}")
    M, CW, nm = bp["M"], bp["CW"], bp["name"]
    y = header(s, bp, cart=4)
    y = page_top(s, bp, y, ["Bosh sahifa", "Savat"], "Savat", "4 ta mahsulot")
    rows = [("Tovarlar, 4 dona", "129 500 so‘m"), ("Yetkazib berish", "15 000 so‘m")]
    prog = (129500 / 150000, "Yana 20 500 so‘mdan ortiq xarid qiling — yetkazish bepul bo‘ladi")
    note = "Buyurtma berilgach narx o‘zgarmaydi."
    lw = CW - 396 if wide(bp) else CW
    s.g("savat-sozlamalari")
    s.seg(M, y, min(lw, 420), ["Yetkazib berish", "Olib ketish"], 0, 44)
    y += 62
    bh = 56 if nm != "mobile" else 72
    s.rect(M, y, lw, bh, K["firuza_t"], rx=14)
    s.ic("pin", M + 24, y + bh / 2, 18, K["firuza_d"])
    s.para(M + 46, y + (33 if nm != "mobile" else 31), "Buyurtmani Yunusobod filiali yig‘adi — barcha mahsulotlar bor", 13, lw - 60, 17, 700, K["ink"], 2)
    y += bh + 20
    s.checkbox(M, y + 4, "Hammasini tanlash", True)
    s.text(M + lw, y + 4, "Tanlanganlarni o‘chirish", 13, 400, K["anor"], "end")
    y += 26
    s.end()
    top = y
    for it in CART_D:
        y += cart_row(s, M, y, lw, it, nm == "mobile") + 12
    if wide(bp):
        summary_box(s, M + CW - 372, top - 164, 372, rows, "144 500 so‘m", "Rasmiylashtirishga o‘tish", note, prog)
        y += 40
    elif nm == "tablet":
        y += 12
        y += summary_box(s, M, y, CW, rows, "144 500 so‘m", "Rasmiylashtirishga o‘tish", note, prog) + 48
    else:
        y += 8
        s.rect(M, y, CW, 0, K["paxta"])
        k = len(s.parts) - 1
        cy = y + 30
        for a, b in rows:
            s.text(M + 16, cy, a, 14, 400, K["ink2"])
            s.text(M + CW - 16, cy, b, 14, 400, K["ink"], "end")
            cy += 26
        s.rect(M + 16, cy, CW - 32, 8, K["line"], rx=4)
        s.rect(M + 16, cy, (CW - 32) * prog[0], 8, K["firuza"], rx=4)
        cy += 28
        cy += s.para(M + 16, cy, prog[1], 12, CW - 32, 17, 400, K["firuza_d"]) + 6
        s.parts[k] = f'<rect x="{M}" y="{y:.1f}" width="{CW}" height="{cy - y:.1f}" fill="{K["paxta"]}" rx="16"/>'
        y = cy + 40
    s.g("tavsiyalar")
    y = section_head(s, bp, y, "Siz uchun", "Barchasi")
    y += 18
    n = n_cards(bp, 5, 4, 3, 2)
    y += pgrid(s, bp, M, y, CW, n, [P[6], P[7], P[2], P[0], P[9]][:n])
    s.end()
    return end_page(s, bp, y, 2, ("144 500 so‘m", "4 ta mahsulot, yetkazish bilan", "Rasmiylashtirish"))


# ------------------------------------------------------------------ Rasmiylashtirish
def checkout_frame(bp, name, active):
    s = Svg(bp["W"], f"{name}__{bp['key']}")
    y = checkout_header(s, bp) + (28 if bp["name"] != "mobile" else 18)
    M, CW = bp["M"], bp["CW"]
    y += steps_bar(s, M, y, min(CW, 720), ["Savat", "Olish usuli", "To‘lov", "Tayyor"], active)
    y += 30
    return s, y


def title(s, bp, y, t):
    size = 30 if wide(bp) else 26 if bp["name"] == "tablet" else 22
    s.text(bp["M"], y + size, t, size, 700)
    return y + size + 26


def checkout_columns(bp):
    M, CW = bp["M"], bp["CW"]
    if wide(bp):
        return M, CW - 420, M + CW - 380, 380
    return M, CW, None, CW


def fields(s, x, y, w, items, ncol=2):
    xs, cw = cols(x, w, ncol, 14)
    for i, (lab, val, ph) in enumerate(items):
        fx, fy = xs[i % ncol], y + (i // ncol) * 84
        s.input(fx, fy + 22, cw, 48, ph, val, label=lab)
    return ((len(items) - 1) // ncol + 1) * 84


def checkout_end(s, bp, y, side_x, side_w, rows, total, button, note, prog=None, side_y=None, extra=None):
    M, CW, nm = bp["M"], bp["CW"], bp["name"]
    if wide(bp):
        summary_box(s, side_x, side_y, side_w, rows, total, button, note, prog, extra)
        y += 40
    else:
        y += 20
        y += summary_box(s, M, y, CW, rows, total, button, note, prog, extra) + 40
    s.g("pastki-qism")
    s.line(0, y, bp["W"], y, K["line"], 1, "butt")
    s.text(M, y + 36, "© 2026 DarmonGo", 12, 400, K["ink2"])
    s.text(M + CW, y + 36, "Ommaviy oferta va maxfiylik siyosati", 12, 400, K["ink2"], "end")
    s.end()
    s.h = y + 64
    return s


def s16(bp):
    s, y = checkout_frame(bp, "S16_Rasmiylashtirish_olib_ketish", 1)
    M, CW, nm = bp["M"], bp["CW"], bp["name"]
    lx, lw, sx, sw = checkout_columns(bp)
    top = y
    y = title(s, bp, y, "Buyurtmani qanday olasiz?")
    s.seg(lx, y, min(lw, 420), ["Yetkazib berish", "Olib ketish"], 1, 46)
    y += 64
    s.g("rx-ogohlantirish")
    msg = "Savatda retseptli dori bor (Amoksitsillin). Kuryer uni yetkazmaydi — buyurtmani filialdan olasiz va elektron retseptni ko‘rsatasiz."
    nh = 22 + len(wrap(msg, 13, lw - 70)) * 18
    s.rect(lx, y, lw, nh + 12, K["anor_t"], rx=14)
    s.ic("rx", lx + 26, y + 26, 22, K["anor"])
    s.para(lx + 50, y + 28, msg, 13, lw - 70, 18, 400, K["ink"])
    s.end()
    y += nh + 34
    s.text(lx, y + 18, "Filialni tanlang", 20, 700)
    s.text(lx + lw, y + 16, "Faqat hamma dori bor filiallarni tanlash mumkin", 12, 400, K["ink2"], "end") if nm != "mobile" else None
    y += 38
    if nm != "mobile":
        mh = 300 if wide(bp) else 260
        map_box(s, lx, y, lw, mh, PINS[:5])
        y += mh + 16
    s.input(lx, y, lw, 46, "Filial nomi yoki manzil", icon="search")
    y += 60
    opts = [(BRANCHES[0], "on", False, "10 daqiqada tayyor"), (BRANCHES[1], "off", False, "15 daqiqada tayyor"),
            (BRANCHES[3], "off", False, "15 daqiqada tayyor"), (BRANCHES[2], "off", True, "1 ta mahsulot yo‘q")]
    for b, r, dis, ex in opts:
        y += branch_row(s, lx, y, lw, b, nm == "mobile", r, dis, ex) + 10
    y += 20
    s.g("tanlangan-filial")
    card_box(s, lx, y, lw, 150, K["paxta"], False, 18)
    s.text(lx + 22, y + 36, "DarmonGo Yunusobod", 17, 700)
    s.para(lx + 22, y + 60, "Yunusobod tumani, Amir Temur ko‘chasi, 108", 13, lw - 44, 18, 400, K["ink2"], 1)
    info = (("clock", "Ochiq, 24/7"), ("box", "Buyurtma 24 soat saqlanadi"), ("phone", "+998 71 200-00-01"))
    for i, (ic, t) in enumerate(info if nm != "mobile" else info[:2]):
        if nm == "mobile":
            rx_, ry = lx + 22 + i * 120, y + 100
        else:
            rx_, ry = lx + 22 + i * (lw - 44) / 3, y + 104
        s.ic(ic, rx_ + 8, ry - 4, 16, K["firuza_d"])
        s.text(rx_ + 24, ry, t if nm != "mobile" else t.split(" soat")[0] + (" soat" if "soat" in t else ""), 13, 400)
    s.end()
    y += 170
    s.text(lx, y + 18, "Qabul qiluvchi", 20, 700)
    y += 40
    y += fields(s, lx, y, lw, [("Ism", "Umar", ""), ("Telefon", "+998 90 123-45-67", "")], 2 if nm != "mobile" else 1)
    s.checkbox(lx, y + 14, "Buyurtmani boshqa odam oladi")
    y += 30
    rows = [("Tovarlar, 4 dona", "67 500 so‘m"), ("Olib ketish", "Bepul")]
    return checkout_end(s, bp, y, sx, sw, rows, "67 500 so‘m", "To‘lovga o‘tish",
                        "Retseptli dorini filialda farmatsevt elektron retsept bo‘yicha tekshiradi.", side_y=top)


def s17(bp):
    s, y = checkout_frame(bp, "S17_Rasmiylashtirish_yetkazish", 1)
    M, CW, nm = bp["M"], bp["CW"], bp["name"]
    lx, lw, sx, sw = checkout_columns(bp)
    top = y
    y = title(s, bp, y, "Buyurtmani qanday olasiz?")
    s.seg(lx, y, min(lw, 420), ["Yetkazib berish", "Olib ketish"], 0, 46)
    y += 70
    s.text(lx, y + 18, "Yetkazish manzili", 20, 700)
    y += 40
    s.input(lx, y, lw, 50, "", "Yunusobod tumani, Amir Temur ko‘chasi, 108", icon="pin")
    y += 64
    mh = 300 if wide(bp) else 260 if nm == "tablet" else 220
    map_box(s, lx, y, lw, mh, [(0.48, 0.45, "Manzil", True), (0.30, 0.25, None, False)], label="Pinni surib aniq joyni belgilang")
    y += mh + 24
    y += fields(s, lx, y, lw, [("Xonadon yoki ofis", None, "Masalan, 45"), ("Podyezd", None, "2"), ("Qavat", None, "7"), ("Domofon kodi", None, "45K")], 4 if wide(bp) else 2)
    s.input(lx, y + 22, lw, 76, "Kuryer uchun izoh: masalan, qo‘ng‘iroq qilmang, xabar yozing", label="Izoh")
    y += 118
    s.g("yetkazish-ma’lumoti")
    s.rect(lx, y, lw, 0, K["firuza_t"])
    k = len(s.parts) - 1
    cy = y + 34
    s.ic("pin", lx + 26, cy - 5, 18, K["firuza_d"])
    s.text(lx + 46, cy, "Buyurtmani Yunusobod filiali yig‘adi — 1,2 km", 14, 700)
    cy += 30
    for ic, t in (("clock", "Taxminiy vaqt: 35 daqiqa"), ("scooter", "Yetkazish: 15 000 so‘m, 150 000 so‘mdan ortiq — bepul")):
        s.ic(ic, lx + 26, cy - 5, 18, K["ink"])
        cy += s.para(lx + 46, cy, t, 13, lw - 66, 18, 400) + 10
    s.parts[k] = f'<rect x="{lx:.1f}" y="{y:.1f}" width="{lw:.1f}" height="{cy - y + 6:.1f}" fill="{K["firuza_t"]}" rx="16"/>'
    s.end()
    y = cy + 34
    s.text(lx, y + 18, "Qabul qiluvchi", 20, 700)
    y += 40
    y += fields(s, lx, y, lw, [("Ism", "Umar", ""), ("Telefon", "+998 90 123-45-67", "")], 2 if nm != "mobile" else 1)
    rows = [("Tovarlar, 4 dona", "129 500 so‘m"), ("Yetkazib berish", "15 000 so‘m")]
    return checkout_end(s, bp, y, sx, sw, rows, "144 500 so‘m", "To‘lovga o‘tish", "Yetkazib berish faqat onlayn to‘lov bilan: Payme, Click yoki karta. Kuryerga topshirish kodi buyurtmadan keyin beriladi.",
                        (129500 / 150000, "Yana 20 500 so‘mdan ortiq xarid qiling — yetkazish bepul bo‘ladi"), side_y=top)


def s18(bp):
    s, y = checkout_frame(bp, "S18_Tolov_va_tasdiqlash", 2)
    M, CW, nm = bp["M"], bp["CW"], bp["name"]
    lx, lw, sx, sw = checkout_columns(bp)
    top = y
    y = title(s, bp, y, "To‘lov va tasdiqlash")
    s.text(lx, y + 4, "To‘lov usuli", 20, 700)
    y += 24
    methods = [("Payme", "Ilova orqali tez to‘lov", True), ("Click", "Ilova orqali tez to‘lov", False),
               ("Uzcard yoki Humo karta", "Karta ma’lumotlari xavfsiz sahifada kiritiladi", False), ("Naqd pul", "Filialda to‘lash", False)]
    ncol = 2 if nm != "mobile" else 1
    xs, cw = cols(lx, lw, ncol, 14)
    for i, (t, sub, on) in enumerate(methods):
        mx, my = xs[i % ncol], y + (i // ncol) * 86
        card_box(s, mx, my, cw, 74, K["firuza_t"] if on else K["white"], True, 16)
        s.radio(mx + 28, my + 37, on)
        s.text(mx + 50, my + 33, t, 15, 700)
        s.para(mx + 50, my + 53, sub, 12, cw - 120, 16, 400, K["ink2"], 1)
        s.rect(mx + cw - 66, my + 22, 48, 30, K["white"], K["line"], rx=8)
    y += ((len(methods) - 1) // ncol + 1) * 86 + 4
    s.ic("alert", lx + 9, y + 10, 16, K["ink2"])
    y += s.para(lx + 26, y + 15, "Naqd pul faqat filialdan olib ketishda qabul qilinadi. Kuryer orqali yetkazishda — faqat onlayn to‘lov.", 13, lw - 26, 18, 400, K["ink2"]) + 30
    s.g("elektron-retsept")
    s.rect(lx, y, lw, 0, K["anor_t"])
    k = len(s.parts) - 1
    cy = y + 34
    s.ic("rx", lx + 26, cy - 6, 22, K["anor"])
    s.text(lx + 50, cy, "Elektron retsept", 16, 700)
    cy += 24
    cy += s.para(lx + 50, cy, "Amoksitsillin retsept bilan beriladi. DMED tizimidagi retsept raqamini kiriting — farmatsevt uni filialda tekshiradi.", 13, lw - 70, 18, 400, K["ink"]) + 12
    s.input(lx + 22, cy, lw - 44, 48, "Retsept raqami, masalan 2611-0045-7781")
    cy += 70
    s.parts[k] = f'<rect x="{lx:.1f}" y="{y:.1f}" width="{lw:.1f}" height="{cy - y:.1f}" fill="{K["anor_t"]}" rx="18"/>'
    s.end()
    y = cy + 30
    s.g("buyurtma-tekshiruvi")
    s.text(lx, y + 18, "Buyurtmani tekshiring", 20, 700)
    y += 40
    for lab, val in (("Olish usuli", "Olib ketish — DarmonGo Yunusobod, 10 daqiqada tayyor"), ("Qabul qiluvchi", "Umar, +998 90 123-45-67")):
        s.text(lx, y + 14, lab, 13, 400, K["ink2"])
        y += 22
        y += s.para(lx, y + 14, val, 14, lw, 19, 700) + 8
        s.text(lx + lw, y - 12, "O‘zgartirish", 13, 400, K["firuza_d"], "end") if nm != "mobile" else None
    y += 10
    for it in CART_P:
        s.img(lx, y, 48, 48, rx=10)
        s.para(lx + 62, y + 20, it[0], 14, lw - 220 if nm != "mobile" else lw - 62, 18, 400, None, 1)
        s.text(lx + 62, y + 40, f"{it[1]}, {it[2]} dona", 12, 400, K["ink2"])
        s.text(lx + lw, y + 20 if nm != "mobile" else y + 40, it[3], 14, 700, K["ink"], "end")
        y += 62
    s.end()
    y += 10
    s.checkbox(lx, y + 14, "Ommaviy oferta va maxfiylik siyosatiga roziman", True, None, 13)
    y += 30
    rows = [("Tovarlar, 4 dona", "67 500 so‘m"), ("Olib ketish", "Bepul"), ("To‘lov", "Payme")]
    return checkout_end(s, bp, y, sx, sw, rows, "67 500 so‘m", "Buyurtmani tasdiqlash",
                        "To‘lov 15 daqiqa ichida yakunlanmasa, band qilingan dorilar bo‘shatiladi.", side_y=top)


def s19(bp):
    s = Svg(bp["W"], f"S19_Buyurtma_qabul_qilindi__{bp['key']}")
    M, CW, nm, W = bp["M"], bp["CW"], bp["name"], bp["W"]
    y = checkout_header(s, bp) + 40
    cw = min(CW, 640)
    x = (W - cw) / 2
    s.g("tasdiq")
    s.circle(W / 2, y + 40, 40, K["primary"])
    s.ic("check", W / 2, y + 40, 40, K["ink"], 3)
    y += 116
    s.text(W / 2, y, "Buyurtma qabul qilindi", 30 if nm != "mobile" else 24, 700, K["ink"], "middle")
    y += 30
    s.text(W / 2, y, "№ DG-240118. SMS va ilova orqali xabar beramiz.", 14, 400, K["ink2"], "middle")
    y += 36
    s.end()
    s.g("olish-ma’lumoti")
    card_box(s, x, y, cw, 0, K["white"])
    k = len(s.parts) - 1
    cy = y + 38
    s.text(x + 24, cy, "Olib ketish: DarmonGo Yunusobod", 17, 700)
    cy += 24
    cy += s.para(x + 24, cy, "Yunusobod tumani, Amir Temur ko‘chasi, 108", 13, cw - 48, 18, 400, K["ink2"]) + 14
    for ic, t in (("clock", "Taxminan 14:12 da tayyor bo‘ladi"), ("box", "Buyurtma 24 soat saqlanadi")):
        s.ic(ic, x + 32, cy - 5, 16, K["firuza_d"])
        s.text(x + 50, cy, t, 14, 400)
        cy += 28
    cy += 10
    s.text(x + 24, cy, "Olish kodi — filialda ayting", 13, 400, K["ink2"])
    cy += 16
    for i, d in enumerate("4821"):
        s.rect(x + 24 + i * 62, cy, 52, 62, K["firuza_t"], rx=14)
        s.text(x + 24 + i * 62 + 26, cy + 42, d, 28, 700, K["ink"], "middle")
    cy += 84
    s.rect(x + 24, cy, cw - 48, 0, K["anor_t"])
    k2 = len(s.parts) - 1
    ph = s.para(x + 46, cy + 26, "Amoksitsillin: filialda elektron retsept tekshiriladi.", 13, cw - 92, 18, 400)
    s.parts[k2] = f'<rect x="{x + 24:.1f}" y="{cy:.1f}" width="{cw - 48:.1f}" height="{ph + 22:.1f}" fill="{K["anor_t"]}" rx="12"/>'
    cy += ph + 40
    map_box(s, x + 24, cy, cw - 48, 180, [(0.45, 0.6, "Yunusobod", True)])
    cy += 204
    s.parts[k] = f'<rect x="{x:.1f}" y="{y:.1f}" width="{cw:.1f}" height="{cy - y:.1f}" fill="{K["white"]}" stroke="{K["line"]}" stroke-width="1.2" rx="22"/>'
    s.end()
    y = cy + 28
    if nm == "mobile":
        s.btn(x, y, cw, 50, "Buyurtmani kuzatish", "primary", 15)
        y += 62
        s.btn(x, y, cw, 50, "Xaridni davom ettirish", "outline", 15)
        y += 50
    else:
        bw = (cw - 14) / 2
        s.btn(x, y, bw, 50, "Buyurtmani kuzatish", "primary", 15)
        s.btn(x + bw + 14, y, bw, 50, "Xaridni davom ettirish", "outline", 15)
        y += 50
    y += 40
    s.g("ilova-taklifi")
    s.rect(x, y, cw, 92, K["paxta"], rx=18)
    s.ic("phone", x + 34, y + 46, 26, K["firuza_d"])
    s.text(x + 62, y + 40, "Holatni ilovada kuzating", 15, 700)
    s.text(x + 62, y + 62, "Push-xabarlar va kuryer xaritada", 12, 400, K["ink2"])
    if nm != "mobile":
        s.btn(x + cw - 150, y + 26, 130, 40, "Yuklab olish", "outline", 13)
    s.end()
    y += 92 + 40
    s.h = y
    return s


def timeline(s, x, y, w, items, current):
    s.g("holatlar")
    for i, (t, tm) in enumerate(items):
        cy = y + i * 58
        done, cur = i < current, i == current
        if i < len(items) - 1:
            s.line(x + 12, cy + 12, x + 12, cy + 58, K["firuza"] if i < current else K["line2"], 2, "butt")
        if done:
            s.circle(x + 12, cy, 12, K["primary"])
            s.ic("check", x + 12, cy, 14, K["ink"], 2)
        elif cur:
            s.circle(x + 12, cy, 12, K["white"], K["firuza"], 3)
            s.circle(x + 12, cy, 5, K["firuza"])
        else:
            s.circle(x + 12, cy, 11, K["white"], K["line2"], 2)
        s.text(x + 38, cy + 5, t, 15, 700 if cur else 400, K["ink"] if (done or cur) else K["ink3"])
        s.text(x + w, cy + 5, tm, 13, 400, K["ink2"], "end")
    s.end()
    return len(items) * 58 - 20


def s20(bp):
    s = Svg(bp["W"], f"S20_Buyurtmani_kuzatish__{bp['key']}")
    M, CW, nm = bp["M"], bp["CW"], bp["name"]
    y = header(s, bp, cart=0)
    y = page_top(s, bp, y, ["Profil", "Buyurtmalarim", "№ DG-240121"], "Buyurtma № DG-240121")
    s.badge(M, y - 20, "Yo‘lda", "soft", 12)
    y += 20
    steps = [("Qabul qilindi", "14:02"), ("Yig‘ilmoqda", "14:04"), ("Tayyor", "14:12"), ("Yo‘lda", "14:15"), ("Yetkazildi", "taxm. 14:38")]
    route = [(0.30, 0.28), (0.44, 0.28), (0.44, 0.60), (0.70, 0.62)]
    pins = [(0.30, 0.28, "Filial", False), (0.70, 0.62, "Uy", True)]
    if wide(bp):
        lw = 480
        mx, mw = M + lw + 24, CW - lw - 24
        map_box(s, mx, y, mw, 700, pins, route, (0.44, 0.48), label="Kuryer joylashuvi xaritada jonli ko‘rsatiladi")
        x, w = M, lw
    else:
        mh = 360 if nm == "tablet" else 300
        map_box(s, M, y, CW, mh, pins, route, (0.44, 0.48))
        y += mh + 20
        x, w = M, CW
    cy = y
    s.g("holat-kartasi")
    card_box(s, x, cy, w, 0)
    k = len(s.parts) - 1
    iy = cy + 40
    s.text(x + 24, iy, "Taxminan 12 daqiqada yetib keladi", 20 if nm != "mobile" else 18, 700)
    iy += 34
    iy += timeline(s, x + 24, iy, w - 48, steps, 3) + 30
    s.parts[k] = f'<rect x="{x:.1f}" y="{cy:.1f}" width="{w:.1f}" height="{iy - cy:.1f}" fill="{K["white"]}" stroke="{K["line"]}" stroke-width="1.2" rx="20"/>'
    s.end()
    cy = iy + 16
    s.g("kuryer")
    card_box(s, x, cy, w, 96, K["paxta"], False, 20)
    s.circle(x + 48, cy + 48, 24, K["line2"])
    s.text(x + 86, cy + 42, "Kuryer: Sardor", 16, 700)
    s.text(x + 86, cy + 64, "Skuter, DarmonGo kuryeri", 13, 400, K["ink2"])
    s.circle(x + w - 46, cy + 48, 24, K["primary"])
    s.ic("phone", x + w - 46, cy + 48, 20, K["ink"])
    s.end()
    cy += 112
    s.g("topshirish-kodi")
    card_box(s, x, cy, w, 104, K["firuza_t"], False, 20)
    s.text(x + 24, cy + 38, "Kuryerga ayting:", 14, 400, K["ink2"])
    for i, d in enumerate("4821"):
        s.text(x + 24 + i * 34, cy + 80, d, 32, 700)
    s.text(x + w - 24, cy + 80, "Kodsiz buyurtma berilmaydi", 12, 400, K["ink2"], "end") if nm != "mobile" else None
    s.end()
    cy += 120
    s.g("buyurtma-tafsilotlari")
    card_box(s, x, cy, w, 0)
    k = len(s.parts) - 1
    iy = cy + 36
    s.text(x + 24, iy, "Buyurtma tafsilotlari", 17, 700)
    iy += 30
    for lab, val in (("Manzil", "Yunusobod tumani, Amir Temur ko‘chasi, 108, 45-xonadon"), ("To‘lov", "To‘langan — Payme")):
        s.text(x + 24, iy, lab, 12, 400, K["ink2"])
        iy += 20
        iy += s.para(x + 24, iy, val, 14, w - 48, 19, 400) + 10
    for it in CART_D:
        s.para(x + 24, iy + 4, f"{it[0]} × {it[2]}", 13, w - 160, 18, 400, None, 1)
        s.text(x + w - 24, iy + 4, it[3], 13, 700, K["ink"], "end")
        iy += 26
    s.line(x + 24, iy, x + w - 24, iy, K["line"], 1, "butt")
    iy += 30
    s.text(x + 24, iy, "Jami", 16, 700)
    s.text(x + w - 24, iy, "144 500 so‘m", 18, 700, K["ink"], "end")
    iy += 26
    s.parts[k] = f'<rect x="{x:.1f}" y="{cy:.1f}" width="{w:.1f}" height="{iy - cy:.1f}" fill="{K["white"]}" stroke="{K["line"]}" stroke-width="1.2" rx="20"/>'
    s.end()
    cy = iy + 16
    s.btn(x, cy, w, 48, "Yordam kerakmi? Qo‘llab-quvvatlash", "outline", 14)
    cy += 48
    y = max(cy, y + 700 if wide(bp) else cy)
    return end_page(s, bp, y, 4)
