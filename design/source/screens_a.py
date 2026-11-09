# S01–S04: bosh sahifa, katalog, toifa, qidiruv.
from core import *
from layout import *


def n_cards(bp, desktop=5, laptop=4, tablet=3, mobile=2):
    return dict(desktop=desktop, laptop=laptop, tablet=tablet, mobile=mobile)[bp["name"]]


def hscroll(s, bp, y):
    s.note(bp["M"] + bp["CW"], y, "Gorizontal aylantiriladi", "end")


# ------------------------------------------------------------------ S01 Bosh sahifa
def s01(bp):
    s = Svg(bp["W"], f"S01_Bosh_sahifa__{bp['key']}")
    M, CW, W, nm = bp["M"], bp["CW"], bp["W"], bp["name"]
    y = header(s, bp)
    if nm == "mobile":
        x = M
        for t in QUICK[:5]:
            x += s.chip(x, y, t) + 8
        y += 50
    y += 24 if wide(bp) else 16

    s.g("slayder")
    hh = dict(desktop=360, laptop=320, tablet=240, mobile=170)[nm]
    s.img(M, y, CW, hh, rx=24 if nm != "mobile" else 18, label="Aksiya banneri, 1 / 12", blister=True)
    if nm != "mobile":
        s.arrow_btn(M + 34, y + hh / 2, True)
        s.arrow_btn(M + CW - 34, y + hh / 2, False)
    s.dots(W / 2, y + hh + 20, 7, 0)
    s.end()
    y += hh + 48

    s.g("darmongo-shartlari")
    items = [("Yetkazish bepul", "150 000 so‘mdan ortiq xaridda, aks holda 15 000 so‘m", "box"),
             ("Eng yaqin filialdan", "Buyurtmani sizga eng yaqin filial yig‘adi", "pin"),
             ("24 ta filial, 24/7", "Olib ketishga 10 daqiqada tayyor", "clock"),
             ("Qadoqni bo‘lib sotamiz", "Kerakli miqdorni blister bilan oling", "blister")]
    if nm == "mobile":
        xs, cw = [M + i * 248 for i in range(4)], 236
        rows = [(0, items)]
    elif nm == "tablet":
        xs, cw = cols(M, CW, 2, 14)
        rows = [(0, items[:2]), (98, items[2:])]
    else:
        xs, cw = cols(M, CW, 4, 20)
        rows = [(0, items)]
    for dy, its in rows:
        for i, (t, sub, ic) in enumerate(its):
            bx = xs[i] if nm != "mobile" else M + i * 248
            s.rect(bx, y + dy, cw, 86, K["firuza_t"], rx=18)
            s.circle(bx + 34, y + dy + 43, 20, K["white"])
            s.ic(ic, bx + 34, y + dy + 43, 20, K["firuza_d"])
            s.text(bx + 66, y + dy + 37, t, 15, 700)
            s.para(bx + 66, y + dy + 58, sub, 12, cw - 80, 16, 400, K["ink2"], 2)
    s.end()
    y += (184 if nm == "tablet" else 86) + (20 if nm == "mobile" else 0)
    if nm == "mobile":
        hscroll(s, bp, y)
    y += 52

    s.g("maxsus-toifalar")
    y = section_head(s, bp, y, "Maxsus toifalar", "Barchasi")
    x = M
    for i, t in enumerate(["Xitlar", "Narxi tushdi", "Yangi", "Kun mahsuloti"]):
        x += s.chip(x, y, t, i == 0) + 8
    y += 52
    n = n_cards(bp)
    if nm == "mobile":
        y += pgrid(s, bp, M, y, CW, 2, [P[0], P[1], P[3], P[5]]) + 16
        s.btn(M, y, CW, 46, "Barchasini ko‘rish", "outline")
        y += 46
    else:
        h = pgrid(s, bp, M, y, CW, n, P[:n])
        if wide(bp):
            s.arrow_btn(M - (40 if nm == "desktop" else 20), y + 110, True)
            s.arrow_btn(M + CW + (40 if nm == "desktop" else 20), y + 110, False)
        y += h
    s.end()
    y += 56

    s.g("aksiya-bannerlari")
    n = n_cards(bp, 4, 4, 2, 1)
    if nm == "mobile":
        for i in range(2):
            s.img(M + i * 292, y, 280, 130, rx=16, label=f"Aksiya {i + 1}")
        y += 130 + 16
        hscroll(s, bp, y)
        y += 8
    else:
        xs, cw = cols(M, CW, n, 20 if wide(bp) else 14)
        for i in range(n):
            s.img(xs[i], y, cw, 150, rx=18, label=f"Aksiya {i + 1}")
        y += 150
    s.end()
    y += 60

    s.g("brendlar")
    size = 26 if wide(bp) else 22 if nm == "tablet" else 20
    s.text(M, y, "Mashhur brendlar", size, 700)
    if nm != "mobile":
        s.text(M + tw("Mashhur brendlar", size, 700) + 28, y, "DarmonGo tavsiya qiladi", size - 4, 400, K["ink3"])
    y += 22
    links = ["Dori shakllari", "Ta’sir qiluvchi moddalar", "Ishlab chiqaruvchilar", "Brend liniyalari", "Barcha brendlar"]
    x = M
    for t in links:
        if nm == "mobile" and x > M + CW - 60:
            break
        x += s.chip(x, y, t, False, 32, 12) + 8
    y += 50
    n = n_cards(bp, 8, 6, 4, 4)
    xs, cw = cols(M, CW, n, 16 if nm != "mobile" else 8)
    for i in range(n):
        s.rect(xs[i], y, cw, 84 if nm != "mobile" else 64, K["white"], K["line"], rx=16, sw=1.2)
        s.text(xs[i] + cw / 2, y + (47 if nm != "mobile" else 37), "Logotip", 12, 400, K["ink3"], "middle")
    y += (84 if nm != "mobile" else 64)
    s.end()
    y += 60

    s.g("afzalliklarimiz")
    y = section_head(s, bp, y, "Afzalliklarimiz")
    labels = ["Sifat kafolati", "Litsenziyalangan dorixonalar", "Yetkazib berish shartlari"]
    if nm == "mobile":
        for i, t in enumerate(labels[:2]):
            s.img(M + i * 262, y, 250, 130, rx=18, label=t)
        y += 130 + 16
        hscroll(s, bp, y)
    else:
        xs, cw = cols(M, CW, 3, 20 if wide(bp) else 14)
        for i, t in enumerate(labels):
            s.img(xs[i], y, cw, 170 if wide(bp) else 130, rx=20, label=t if cw > 220 else None)
        y += 170 if wide(bp) else 130
    s.end()
    y += 60

    s.g("maqolalar")
    y = section_head(s, bp, y, "Maqolalar", "Barcha maqolalar")
    arts = [("5-noyabr", "Shamollashning birinchi kunida nima qilish kerak"), ("5-noyabr", "Qon bosimi va yurak salomatligi"),
            ("2-noyabr", "Vitaminlarni qachon va qanday ichish to‘g‘ri"), ("26-oktabr", "Bolalar uchun dori qutisi: nimalar bo‘lishi kerak")]
    n = n_cards(bp, 4, 4, 2, 1)
    if nm == "mobile":
        xs, cw = [M, M + 262], 250
        arts = arts[:2]
    else:
        xs, cw = cols(M, CW, n, 20 if wide(bp) else 14)
        arts = arts[:n]
    for i, (d, t) in enumerate(arts):
        ih = 170 if cw > 260 else 150
        s.img(xs[i], y, cw, ih, rx=18)
        s.text(xs[i], y + ih + 26, d, 12, 400, K["ink3"])
        s.para(xs[i], y + ih + 52, t, 16, cw, 22, 700, None, 2)
        s.bars(xs[i], y + ih + 100, cw, 2, 18, 8)
    y += 170 + 140
    if nm == "mobile":
        hscroll(s, bp, y - 10)
    s.end()
    y += 30

    s.g("sharhlar")
    y = section_head(s, bp, y, "Mijozlar sharhlari", "Barcha sharhlar")
    n = n_cards(bp, 3, 3, 2, 1)
    xs, cw = cols(M, CW, n, 20 if wide(bp) else 14)
    for i, (who, d) in enumerate([("Dilnoza", "10-iyul"), ("Javohir", "7-iyul"), ("Malika", "2-iyul")][:n]):
        s.rect(xs[i], y, cw, 200, K["paxta"], rx=20)
        s.circle(xs[i] + 38, y + 42, 18, K["line2"])
        s.text(xs[i] + 66, y + 38, who, 15, 700)
        s.text(xs[i] + 66, y + 58, d, 12, 400, K["ink3"])
        s.stars(xs[i] + cw - 108, y + 40, 5, 5, 14)
        s.bars(xs[i] + 22, y + 92, cw - 44, 3, 20, 9)
        s.text(xs[i] + 22, y + 178, "Kompaniya javobini ko‘rish", 13, 400, K["firuza_d"], deco="underline")
    y += 200 + 20
    if nm == "mobile":
        s.dots(W / 2, y, 3, 0)
        y += 24
    s.btn(M, y, 200 if nm != "mobile" else CW, 46, "Sharh qoldirish", "outline")
    y += 46
    s.end()
    y += 60

    s.g("alifbo-indeksi")
    y = section_head(s, bp, y, "Dorilar alifbo bo‘yicha")
    letters = list("ABCDEFGHIJKLMNOPQRSTUVWXYZ") + list("0123456789")
    per = int((CW + 8) // 46)
    for i, l in enumerate(letters):
        lx, ly = M + (i % per) * 46, y + (i // per) * 46
        s.rect(lx, ly, 38, 38, K["white"], K["line2"], rx=10, sw=1.2)
        s.text(lx + 19, ly + 25, l, 14, 700, K["ink"], "middle")
    y += ((len(letters) - 1) // per + 1) * 46 + 16
    bw = 260 if nm != "mobile" else CW
    s.btn(M, y, bw, 46, "Dori shakli bo‘yicha qidirish", "outline")
    if nm == "mobile":
        y += 58
        s.btn(M, y, CW, 46, "Katalogga o‘tish", "primary")
    else:
        s.btn(M + bw + 12, y, 190, 46, "Katalogga o‘tish", "primary")
    y += 46
    s.end()
    y += 60

    s.g("seo-matn")
    y += s.para(M, y, "DarmonGo — Toshkentdagi onlayn dorixona", 22 if nm != "mobile" else 18, min(CW, 900), 28, 700) + 8
    y += s.bars(M, y, min(CW, 900), 6, 20, 9)
    s.end()
    y += 40
    y = footer(s, bp, y)
    if nm == "mobile":
        y = bottom_nav(s, bp, y, 0)
    s.h = y
    return s


# ------------------------------------------------------------------ S02 Katalog
CATS = [
    ("Dori vositalari", ["Shamollash va gripp", "Og‘riq qoldiruvchi", "Yurak va qon tomir", "Hazm qilish tizimi"], 18),
    ("Vitaminlar va BAD", ["Multivitaminlar", "Monovitaminlar", "Minerallar", "Homiladorlar uchun"], 12),
    ("Fitopreparatlar", ["Balzam va damlamalar", "Giyohlar va yig‘malar", "Fitochoy", "Siroplar"], 5),
    ("Ona va bola", ["Tagliklar", "Bolalar ovqati", "Gigiyena va kosmetika", "Ovqatlantirish uchun"], 7),
    ("Oilani rejalashtirish", ["Homiladorlik testlari", "Ovulyatsiya testlari", "Kontratseptsiya"], 4),
    ("Tibbiy buyumlar", ["Bog‘lov materiallari", "Shpritslar", "Ortopediya", "Kompression trikotaj"], 15),
    ("Tibbiy asboblar", ["Tonometrlar", "Glyukometrlar", "Termometrlar", "Ingalyatorlar"], 10),
    ("Gigiyena, go‘zallik va parvarish", ["Yuz parvarishi", "Soch parvarishi", "Og‘iz bo‘shlig‘i", "Ayollar gigiyenasi"], 14),
    ("Sport va sog‘lom turmush", ["Sog‘lom ovqatlanish", "Diabet uchun", "Trenajyorlar"], 3),
    ("Optika", ["Kontakt linzalar", "Linza eritmalari", "Ko‘zoynaklar"], 7),
    ("Veterinariya dorixonasi", ["Vitaminlar", "Parazitlarga qarshi", "Parvarish"], 13),
    ("Sovg‘a g‘oyalari", ["Ayollar uchun", "Erkaklar uchun", "Bolalar uchun"], 3),
    ("DarmonGo tavsiya qiladi", ["Mavsumiy tanlov", "Dori qutisi"], 2),
    ("Eng dolzarb", ["Mavsum mahsulotlari"], 1),
    ("Qadoqlash", ["Sovg‘a qadoqlari"], 1),
    ("Aksiyalar", ["Joriy aksiyalar"], 1),
    ("Chegirmalar", ["Narxi tushgan tovarlar"], 1),
]


def page_top(s, bp, y, crumbs, title, count=None):
    M = bp["M"]
    y += 30 if wide(bp) else 24
    breadcrumb(s, M, y, crumbs)
    y += 46 if wide(bp) else 40
    size = 34 if wide(bp) else 28 if bp["name"] == "tablet" else 24
    y2 = y
    if bp["name"] == "mobile" and tw(title, size, 700) > bp["CW"]:
        y2 += s.para(M, y, title, size, bp["CW"], size + 6, 700) - size - 6
    else:
        s.text(M, y, title, size, 700)
    if count:
        if bp["name"] == "mobile":
            y2 += 26
            s.text(M, y2, count, 14, 400, K["ink3"])
        else:
            s.text(M + tw(title, size, 700) + 14, y, count, 15, 400, K["ink3"])
    return y2 + 34


def s02(bp):
    s = Svg(bp["W"], f"S02_Katalog__{bp['key']}")
    M, CW, nm = bp["M"], bp["CW"], bp["name"]
    y = header(s, bp)
    y = page_top(s, bp, y, ["Bosh sahifa", "Katalog"], "Katalog", "17 ta bo‘lim")
    s.g("toifalar")
    if nm == "mobile":
        for t, subs, n in CATS:
            s.rect(M, y, CW, 64, K["white"], K["line"], rx=16, sw=1.2)
            s.img(M + 10, y + 10, 44, 44, rx=12)
            s.text(M + 68, y + 30, t, 15, 700)
            s.text(M + 68, y + 50, f"{n} ta bo‘lim", 12, 400, K["ink3"])
            s.ic("chev-r", M + CW - 20, y + 32, 16, K["ink2"])
            y += 72
        s.note(M, y + 10, "Bosilganda ichki bo‘limlar ro‘yxati ochiladi (2- va 3-daraja)")
        y += 24
    else:
        n = dict(desktop=4, laptop=4, tablet=2)[nm]
        xs, cw = cols(M, CW, n, 20 if wide(bp) else 14)
        row_h = 246
        for i, (t, subs, cnt) in enumerate(CATS):
            cx, cy = xs[i % n], y + (i // n) * (row_h + 20)
            s.rect(cx, cy, cw, row_h, K["white"], K["line"], rx=20, sw=1.2)
            s.img(cx + 18, cy + 18, 64, 64, rx=16)
            s.para(cx + 96, cy + 44, t, 17, cw - 112, 22, 700, None, 2)
            for j, sub in enumerate(subs[:4]):
                s.text(cx + 18, cy + 118 + j * 26, sub, 14, 400, K["ink2"])
            more = cnt - len(subs[:4])
            if more > 0:
                s.text(cx + 18, cy + row_h - 18, f"Yana {more} ta bo‘lim", 13, 700, K["firuza_d"])
        y += ((len(CATS) - 1) // n + 1) * (row_h + 20)
    s.end()
    y += 40
    y = footer(s, bp, y)
    if nm == "mobile":
        y = bottom_nav(s, bp, y, 1)
    s.h = y
    return s


# ------------------------------------------------------------------ S03 Toifa sahifasi
FILTERS = [
    ("Mavjudlik", "toggle", [("Yunusobod filialida bor", True), ("Yetkazib berish mumkin", False)]),
    ("Retsept", "check", [("Retseptsiz", True, 214), ("Retsept bilan", False, 34)]),
    ("Bo‘lib sotish", "check", [("Blister bilan sotiladi", False, 57)]),
    ("Simptom", "check", [("Isitma", False, 24), ("Yo‘tal", False, 41), ("Tumov", False, 37), ("Tomoq og‘rig‘i", False, 29)]),
    ("Dori shakli", "check", [("Tabletka", False, 96), ("Sirop", False, 31), ("Sprey", False, 18), ("Kukun", False, 22)]),
    ("Narx, so‘m", "range", []),
    ("Brend", "check", [("Brend 1", False, 12), ("Brend 2", False, 9), ("Brend 3", False, 7)]),
    ("Ishlab chiqaruvchi mamlakat", "check", [("O‘zbekiston", False, 61), ("Hindiston", False, 44), ("Germaniya", False, 23)]),
]


def filter_sidebar(s, x, y, w):
    s.g("filtrlar")
    cy = y
    for title, kind, opts in FILTERS:
        s.text(x, cy, title, 15, 700)
        s.ic("chev-d", x + w - 8, cy - 5, 14, K["ink2"])
        cy += 30
        if kind == "toggle":
            for lab, on in opts:
                s.toggle(x, cy - 16, on)
                s.para(x + 52, cy, lab, 14, w - 52, 18, 400, None, 2)
                cy += 40
        elif kind == "check":
            for o in opts:
                s.checkbox(x, cy, o[0], o[1], o[2])
                cy += 32
            if title in ("Simptom", "Dori shakli", "Brend"):
                s.text(x, cy, "Yana ko‘rsatish", 13, 700, K["firuza_d"])
                cy += 28
        elif kind == "range":
            hw = (w - 12) / 2
            s.input(x, cy - 16, hw, 40, "dan", rx=10)
            s.input(x + hw + 12, cy - 16, hw, 40, "gacha", rx=10)
            cy += 46
            s.rect(x, cy, w, 4, K["line"], rx=2)
            s.rect(x + w * 0.1, cy, w * 0.6, 4, K["firuza"], rx=2)
            s.circle(x + w * 0.1, cy + 2, 8, K["white"], K["firuza"], 2)
            s.circle(x + w * 0.7, cy + 2, 8, K["white"], K["firuza"], 2)
            cy += 32
        cy += 14
        s.line(x, cy - 10, x + w, cy - 10, K["line"], 1, "butt")
        cy += 18
    s.btn(x, cy, w, 46, "Ko‘rsatish — 214 ta", "primary")
    cy += 58
    s.btn(x, cy, w, 42, "Filtrlarni tozalash", "ghost")
    cy += 42
    s.end()
    return cy - y


def sort_bar(s, bp, x, y, w, count_text=None, sort="Avval mashhurlari"):
    s.g("saralash")
    nm = bp["name"]
    if wide(bp):
        s.text(x, y + 24, "Saralash:", 14, 400, K["ink2"])
        s.text(x + 72, y + 24, sort, 14, 700)
        s.caret(x + 72 + tw(sort, 14, 700) + 8, y + 22, K["ink"])
        ax = x + 72 + tw(sort, 14, 700) + 40
        ax += s.chip(ax, y + 6, "Retseptsiz", False, 32, 12, "close") + 8
        s.chip(ax, y + 6, "Yunusobodda bor", False, 32, 12, "close")
        s.ic("grid", x + w - 56, y + 22, 18, K["firuza"])
        s.ic("list", x + w - 18, y + 22, 18, K["ink3"])
        h = 48
    else:
        bw = (w - 10) / 2 if nm == "mobile" else 170
        s.rect(x, y, bw, 44, K["white"], K["line2"], rx=22, sw=1.2)
        s.ic("filter", x + 24, y + 22, 18)
        s.text(x + 44, y + 27, "Filtrlar", 14, 700)
        s.circle(x + 44 + tw("Filtrlar", 14, 700) + 16, y + 22, 10, K["firuza"])
        s.text(x + 44 + tw("Filtrlar", 14, 700) + 16, y + 26, "2", 11, 700, K["ink"], "middle")
        sx = x + bw + 10
        s.rect(sx, y, bw, 44, K["white"], K["line2"], rx=22, sw=1.2)
        s.text(sx + 18, y + 27, sort.replace("Avval ", "").capitalize(), 14, 700)
        s.caret(sx + bw - 26, y + 25, K["ink"])
        if nm == "tablet":
            s.ic("grid", x + w - 56, y + 22, 18, K["firuza"])
            s.ic("list", x + w - 18, y + 22, 18, K["ink3"])
        h = 44
        if nm == "mobile":
            s.note(x, y + 62, "Panel sahifa aylantirilganda tepada qotib turadi")
            h = 70
    s.end()
    return h


def pager(s, x, y, w, nm):
    s.g("sahifalash")
    s.btn(x + (w - min(w, 320)) / 2, y, min(w, 320), 46, "Yana 24 ta ko‘rsatish", "outline")
    y += 66
    if nm != "mobile":
        items = ["1", "2", "3", "4", "…", "11"]
        tot = len(items) * 44 + 44
        px = x + (w - tot) / 2
        for i, t in enumerate(items):
            if i == 0:
                s.rect(px, y, 38, 38, K["ink"], rx=19)
                s.text(px + 19, y + 25, t, 14, 700, K["white"], "middle")
            else:
                s.text(px + 19, y + 25, t, 14, 400, K["ink"], "middle")
            px += 44
        s.arrow_btn(px + 19, y + 19, False, 19)
        y += 38
    s.end()
    return y


def listing(bp, name, crumbs, title, count, items, chips, search=None, tabs_row=None, inn_card=None, sort="Avval mashhurlari"):
    s = Svg(bp["W"], f"{name}__{bp['key']}")
    M, CW, nm = bp["M"], bp["CW"], bp["name"]
    y = header(s, bp, query=search)
    y = page_top(s, bp, y, crumbs, title, count)
    if chips:
        s.g("tezkor-tanlov")
        x = M
        for i, t in enumerate(chips):
            w_ = tw(t, 13) + 30
            if x + w_ > M + CW:
                if nm == "mobile":
                    break
                x = M
                y += 42
            x += s.chip(x, y, t, False) + 8
        y += 54
        s.end()
    if tabs_row:
        y += 14
        tabs(s, M, y, tabs_row, 0, 15 if nm != "mobile" else 14, 28 if nm != "mobile" else 18, CW)
        y += 44
    if inn_card:
        s.g("modda-kartasi")
        s.rect(M, y, CW, 76, K["lazurit_t"], rx=18)
        s.circle(M + 38, y + 38, 20, K["white"])
        s.ic("blister", M + 38, y + 38, 20, K["lazurit"])
        s.text(M + 70, y + 33, inn_card[0], 15, 700, K["lazurit"])
        s.para(M + 70, y + 54, inn_card[1], 12, CW - 120, 16, 400, K["ink2"], 1)
        s.ic("chev-r", M + CW - 22, y + 38, 16, K["lazurit"])
        s.end()
        y += 100
    if wide(bp):
        sw = 264 if nm == "desktop" else 240
        fh = filter_sidebar(s, M, y + 10, sw)
        gx, gw = M + sw + 28, CW - sw - 28
        y2 = y + sort_bar(s, bp, gx, y, gw, sort=sort) + 18
        ncol = 4 if nm == "desktop" else 3
        y2 += pgrid(s, bp, gx, y2, gw, ncol, items[:ncol * 3]) + 36
        y2 = pager(s, gx, y2, gw, nm)
        y = max(y + fh, y2) + 40
    else:
        y += sort_bar(s, bp, M, y, CW, sort=sort) + 18
        ncol = 3 if nm == "tablet" else 2
        y += pgrid(s, bp, M, y, CW, ncol, items[:ncol * 3]) + 30
        y = pager(s, M, y, CW, nm) + 40
    s.g("toifa-tavsifi")
    y += s.para(M, y, f"{title} haqida", 20 if nm != "mobile" else 18, CW, 26, 700) + 6
    y += s.bars(M, y, min(CW, 900), 4, 20, 9)
    s.end()
    y += 40
    y = footer(s, bp, y)
    if nm == "mobile":
        y = bottom_nav(s, bp, y, 1)
    s.h = y
    return s


def s03(bp):
    items = [P[6], P[0], P[1], P[7], P[8], P[2], P[5], P[4], P[3], P[9], P[0], P[1]]
    return listing(bp, "S03_Toifa_sahifasi", ["Bosh sahifa", "Katalog", "Dori vositalari", "Shamollash va gripp"],
                   "Shamollash va gripp", "248 ta mahsulot", items,
                   ["Isitma tushiruvchi", "Yo‘tal", "Tumov", "Tomoq og‘rig‘i", "Immunitet", "Bolalar uchun", "Gomeopatiya"])


def s04(bp):
    par = [dict(P[0]), dict(P[0], name="Paratsetamol 200 mg, 10 ta tabletka", price="2 900 so‘m", sub="Blister: 2 900 so‘m"),
           dict(P[0], name="Paratsetamol sirop bolalar uchun, 100 ml", price="17 400 so‘m", sub=None, badge=("Bolalar", "soft")),
           dict(P[0], name="Paratsetamol sham, 10 dona", price="11 200 so‘m", sub=None),
           dict(P[0], name="Paratsetamol 500 mg, 20 ta tabletka", price="8 100 so‘m", sub="Blister: 1 500 so‘m"),
           dict(P[0], name="Paratsetamol + vitamin C, kukun, 10 paket", price="26 500 so‘m", sub=None, badge=("Xit", "dark"))]
    items = (par * 2)[:12]
    return listing(bp, "S04_Qidiruv_natijalari", ["Bosh sahifa", "Qidiruv"], "«paratsetamol» bo‘yicha", "24 ta natija", items,
                   ["Paratsetamol sirop", "Paratsetamol bolalar uchun", "Paratsetamol sham"],
                   search="paratsetamol", tabs_row=["Dorilar 24", "Moddalar 1", "Brendlar 3", "Maqolalar 2"],
                   inn_card=("Ta’sir qiluvchi modda: Paratsetamol", "18 ta dori shu moddadan iborat — narxlarni solishtiring va analogni tanlang"))
