# Zarur kichik sahifalar: M1, M5, M6, S37, S38, S39, S40.
from core import *
from layout import *
from screens_a import page_top, CATS, filter_sidebar
from screens_b import end_page
from screens_c import VIEW_H, checkbox_long

SUBS = [("Shamollash va gripp", ["Isitma tushiruvchi", "Yo‘tal", "Tumov", "Tomoq og‘rig‘i", "Immunitet"]),
        ("Og‘riq qoldiruvchi", ["Bosh og‘rig‘i", "Tish og‘rig‘i", "Mushak va bo‘g‘im", "Spazmolitiklar"]),
        ("Yurak va qon tomir", ["Bosim tushiruvchi", "Xolesterin", "Qon suyultiruvchi", "Venalar uchun"]),
        ("Hazm qilish tizimi", ["Oshqozon", "Ichak mikroflorasi", "Jigar", "Zaharlanish"]),
        ("Allergiya", ["Tabletkalar", "Tomchi va spreylar", "Malhamlar"]),
        ("Asab tizimi", ["Tinchlantiruvchi", "Uyqu uchun", "Xotira va diqqat"])]


def page_under(s, bp, y, H):
    """Oyna ostidagi sahifa skeleti."""
    M, CW = bp["M"], bp["CW"]
    s.g("orqa-fon-sahifa")
    for i in range(int((H - y) // 120) + 1):
        s.rect(M, y + 30 + i * 120, CW, 96, K["neutral"], rx=18)
    s.end()


# ------------------------------------------------------------------ M1 Katalog menyusi
def m1(bp):
    s = Svg(bp["W"], f"M1_Katalog_menyusi__{bp['key']}")
    W, M, CW, nm = bp["W"], bp["M"], bp["CW"], bp["name"]
    H = VIEW_H[nm]
    if wide(bp):
        y = header(s, bp)
        page_under(s, bp, y, H)
        s.rect(0, y, W, H - y, K["ink"], op=0.35)
        ph = 520
        s.rect(M, y + 8, CW, ph, K["white"], rx=24)
        lw = 300
        s.rect(M + 8, y + 16, lw, ph - 16, K["neutral"], rx=18)
        cy = y + 30
        for i, (t, subs, n) in enumerate(CATS[:11]):
            on = i == 0
            if on:
                s.rect(M + 16, cy, lw - 16, 38, K["white"], rx=12)
            s.para(M + 30, cy + 24, t, 14, lw - 70, 18, 600 if on else 400, None, 1)
            s.ic("chev-r", M + lw - 14, cy + 19, 12, K["ink"] if on else K["ink3"])
            cy += 41
        s.text(M + 30, cy + 22, "Barcha bo‘limlar", 14, 600, K["primary_d"])
        bw = 260 if nm == "desktop" else 0
        gx, gw = M + lw + 40, CW - lw - 60 - (bw + 24 if bw else 0)
        s.text(gx, y + 54, "Dori vositalari", 20, 600)
        s.text(gx + tw("Dori vositalari", 20, 600) + 14, y + 54, "Barchasi", 13, 400, K["primary_d"])
        xs, cw = cols(gx, gw, 3, 28)
        for i, (t, items) in enumerate(SUBS):
            cx, cy = xs[i % 3], y + 96 + (i // 3) * 200
            s.text(cx, cy, t, 15, 600)
            for j, it in enumerate(items):
                s.text(cx, cy + 30 + j * 28, it, 14, 400, K["ink2"])
        if bw:
            s.rect(M + CW - bw - 16, y + 24, bw, ph - 32, "url(#grad-banner)", rx=18)
            s.para(M + CW - bw + 6, y + 70, "Shamollash mavsumi", 20, bw - 44, 24, 800)
            s.para(M + CW - bw + 6, y + 126, "Tanlangan dorilarga chegirma", 13, bw - 44, 18, 400)
            s.btn(M + CW - bw + 6, y + ph - 76, bw - 44, 42, "Ko‘rish", "dark", 13)
        s.h = H
        return s
    # planshet va mobil: chap tomondan ochiladigan menyu
    dw = W if nm == "mobile" else 420
    s.rect(0, 0, W, H, K["ink"], op=0.45)
    k_over = len(s.parts) - 1
    s.rect(0, 0, dw, H, K["white"])
    k_draw = len(s.parts) - 1
    x, w = 20, dw - 40
    s.logo(x, 36, 22)
    s.ic("close", dw - 30, 36, 20, K["ink"])
    y = 72
    s.rect(0, y, dw, 44, K["soft"])
    s.ic("pin", x + 8, y + 22, 16, K["primary_d"])
    s.text(x + 24, y + 27, "Toshkent, Yunusobod filiali, 24/7", 13, 600)
    s.caret(dw - 32, y + 25, K["ink"])
    y += 84
    s.text(x, y, "Katalog", 18, 600)
    y += 12
    for t, subs, n in CATS[:9]:
        s.para(x, y + 30, t, 15, w - 40, 19, 400, None, 1)
        s.ic("chev-r", x + w - 6, y + 25, 13, K["ink3"])
        s.line(x, y + 46, x + w, y + 46, K["line"], 1, "butt")
        y += 46
    s.text(x, y + 30, "Barcha bo‘limlar", 14, 600, K["primary_d"])
    y += 64
    for ic, t in (("pin", "Dorixonalar"), ("rx", "Retseptlarim"), ("scooter", "Yetkazib berish"), ("doc", "Yordam")):
        s.ic(ic, x + 10, y + 2, 18, K["ink2"])
        s.text(x + 32, y + 7, t, 15, 400)
        y += 42
    y += 6
    s.text(x, y + 4, "Til", 13, 600, K["ink2"])
    s.seg(x, y + 16, min(w, 300), ["O‘zbekcha", "Русский"], 0, 40)
    y += 72
    s.text(x, y + 10, "+998 71 200-00-00 — har kuni, 24 soat", 13, 600)
    s.h = max(H, y + 50)  # menyu aylantiriladi — freym butun mazmunni ko'rsatadi
    s.parts[k_over] = f'<rect x="0" y="0" width="{W}" height="{s.h:.1f}" fill="{K["ink"]}" opacity="0.45"/>'
    s.parts[k_draw] = f'<rect x="0" y="0" width="{dw}" height="{s.h:.1f}" fill="{K["white"]}"/>'
    return s


# ------------------------------------------------------------------ M5 Savatga qo'shildi
def m5(bp):
    s = Svg(bp["W"], f"M5_Savatga_qoshildi__{bp['key']}")
    W, M, CW, nm = bp["W"], bp["M"], bp["CW"], bp["name"]
    H = VIEW_H[nm]
    y = header(s, bp)
    page_under(s, bp, y, H)
    if wide(bp):
        pw = 400
        px = M + CW - pw
        py = y - 40
        s.rect(px, py, pw, 0, K["white"])
        k = len(s.parts) - 1
        cy = py + 34
        s.ic("check", px + 30, cy - 5, 18, K["primary_d"], 2.4)
        s.text(px + 48, cy, "Savatga qo‘shildi", 16, 600)
        s.ic("close", px + pw - 28, cy - 5, 16, K["ink2"])
        cy += 22
        s.img(px + 22, cy, 64, 64, rx=14)
        s.para(px + 100, cy + 22, "Omeprazol 20 mg, 30 ta kapsula", 14, pw - 122, 18, 500, None, 2)
        s.text(px + 100, cy + 62, "Blister, 2 dona — 14 600 so‘m", 13, 400, K["ink2"])
        cy += 90
        s.line(px + 22, cy, px + pw - 22, cy, K["line"], 1, "butt")
        cy += 30
        s.text(px + 22, cy, "Savatda 4 ta mahsulot", 14, 400, K["ink2"])
        s.text(px + pw - 22, cy, "129 500 so‘m", 15, 600, K["ink"], "end")
        cy += 16
        s.rect(px + 22, cy, pw - 44, 8, K["line"], rx=4)
        s.rect(px + 22, cy, (pw - 44) * 0.86, 8, K["primary"], rx=4)
        cy += 26
        s.text(px + 22, cy, "Yana 20 500 so‘mdan ortiq — yetkazish bepul", 12, 500, K["primary_d"])
        cy += 22
        bw = (pw - 56) / 2
        s.btn(px + 22, cy, bw, 44, "Savatga o‘tish", "outline", 13)
        s.btn(px + 34 + bw, cy, bw, 44, "Rasmiylashtirish", "primary", 13)
        cy += 66
        s.parts[k] = f'<rect x="{px:.1f}" y="{py:.1f}" width="{pw}" height="{cy - py:.1f}" fill="{K["white"]}" stroke="{K["line2"]}" stroke-width="1.2" rx="22"/>'
        s.note(px, cy + 20, "Savat belgisi ostida ochiladi, 5 soniyadan keyin yopiladi")
    else:
        ty = H - (150 if nm == "mobile" else 110)
        tw_ = CW
        s.rect(M, ty, tw_, 60, K["ink"], rx=18)
        s.ic("check", M + 28, ty + 30, 18, K["primary"], 2.4)
        s.para(M + 50, ty + 36, "Omeprazol savatga qo‘shildi", 14, tw_ - 170, 18, 500, K["white"], 1)
        s.text(M + tw_ - 20, ty + 36, "Savatni ochish", 14, 600, K["primary"], "end")
        s.note(M, ty - 12, "Pastda 4 soniya ko‘rinadi; mobilda pastki menyu ustida")
        if nm == "mobile":
            bottom_nav(s, bp, H - 94, 0)
    s.h = H
    return s


# ------------------------------------------------------------------ M6 Mobil filtrlar (planshet va mobil)
def m6(bp):
    s = Svg(bp["W"], f"M6_Mobil_filtrlar__{bp['key']}")
    W, M, CW, nm = bp["W"], bp["M"], bp["CW"], bp["name"]
    s.rect(0, 0, W, 64, K["white"])
    s.ic("close", M + 10, 32, 20, K["ink"])
    s.text(W / 2, 38, "Filtrlar", 18, 600, K["ink"], "middle")
    s.text(M + CW, 38, "Tozalash", 14, 600, K["danger"], "end")
    s.line(0, 64, W, 64, K["line"], 1, "butt")
    y = 96
    x = M
    for t in ("Retseptsiz", "Yunusobodda bor"):
        x += s.chip(x, y - 18, t, True, 32, 12, "close") + 8
    y += 40
    h = filter_sidebar(s, M, y, CW if nm == "mobile" else min(CW, 520))
    s.h = y + h + 30
    return s


# ------------------------------------------------------------------ S37 Ma'lumot sahifasi shabloni
INFO = [("Yordam", ["Qanday buyurtma berish", "To‘lov va band qilish", "Yetkazib berish", "Qaytarish va almashtirish", "Savol-javob"]),
        ("Hujjatlar", ["Ommaviy oferta", "Maxfiylik siyosati", "Shaxsiy ma’lumotlarga rozilik", "Reklama roziligi", "Litsenziya", "Masofadan savdo ruxsati"]),
        ("Kompaniya", ["Biz haqimizda", "Sifat kafolati", "Kontaktlar"])]
SECTIONS = ["Umumiy qoidalar", "Atamalar", "Buyurtma berish tartibi", "Narx va to‘lov", "Olib ketish va yetkazib berish",
            "Retseptli dorilar", "Qaytarish", "Shaxsiy ma’lumotlar"]


def s37(bp):
    s = Svg(bp["W"], f"S37_Malumot_sahifasi_shabloni__{bp['key']}")
    M, CW, nm = bp["M"], bp["CW"], bp["name"]
    y = header(s, bp)
    y = page_top(s, bp, y, ["Bosh sahifa", "Hujjatlar", "Ommaviy oferta"], "Ommaviy oferta", "Kuchga kirgan sana: [sana]")
    if wide(bp):
        nw = 280
        s.rect(M, y, nw, 0, K["neutral"])
        k = len(s.parts) - 1
        cy = y + 24
        for g, items in INFO:
            s.text(M + 22, cy + 10, g, 13, 600, K["ink3"])
            cy += 22
            for it in items:
                on = it == "Ommaviy oferta"
                if on:
                    s.rect(M + 10, cy, nw - 20, 38, K["white"], rx=12)
                s.text(M + 22, cy + 25, it, 14, 600 if on else 400)
                cy += 40
            cy += 14
        s.parts[k] = f'<rect x="{M}" y="{y:.1f}" width="{nw}" height="{cy - y:.1f}" fill="{K["neutral"]}" rx="22"/>'
        side_end = cy
        cx, cw = M + nw + 40, min(CW - nw - 40, 760)
    else:
        s.rect(M, y, CW, 48, K["white"], K["line2"], rx=14, sw=1.2)
        s.text(M + 18, y + 30, "Hujjat: Ommaviy oferta", 14, 600)
        s.caret(M + CW - 28, y + 28, K["ink"])
        y += 70
        side_end = 0
        cx, cw = M, CW
    s.g("mundarija")
    s.rect(cx, y, cw, 0, K["soft"])
    k = len(s.parts) - 1
    cy = y + 34
    s.text(cx + 22, cy, "Mundarija", 15, 600)
    cy += 14
    ncol = 2 if cw > 560 else 1
    xs, ccw = cols(cx + 22, cw - 44, ncol, 20)
    per = -(-len(SECTIONS) // ncol)
    for i, t in enumerate(SECTIONS):
        s.text(xs[i // per], cy + 26 + (i % per) * 28, f"{i + 1}. {t}", 14, 400, K["primary_d"])
    cy += 26 + per * 28
    s.parts[k] = f'<rect x="{cx:.1f}" y="{y:.1f}" width="{cw:.1f}" height="{cy - y:.1f}" fill="{K["soft"]}" rx="20"/>'
    s.end()
    y = cy + 36
    for i, t in enumerate(SECTIONS[:4]):
        s.text(cx, y, f"{i + 1}. {t}", 20, 600)
        y += 22
        y += s.bars(cx, y, cw, 4, 22, 9) + 18
    s.note(cx, y, "…qolgan bo‘limlar shu tuzilmada; matnni yurist tayyorlaydi")
    y += 30
    s.g("rekvizitlar")
    s.rect(cx, y, cw, 0, K["neutral"])
    k = len(s.parts) - 1
    cy = y + 34
    s.text(cx + 22, cy, "Sotuvchi", 15, 600)
    cy += 10
    for lab, val in (("Nomi", "[MChJ nomi] — MChJ ochilgach to‘ldiriladi"), ("STIR", "[—]"), ("Litsenziya", "[raqam va sana]"), ("Manzil", "[yuridik manzil]")):
        s.text(cx + 22, cy + 22, lab, 13, 400, K["ink2"])
        s.para(cx + 140, cy + 22, val, 14, cw - 162, 18, 500, None, 1)
        cy += 28
    cy += 22
    s.parts[k] = f'<rect x="{cx:.1f}" y="{y:.1f}" width="{cw:.1f}" height="{cy - y:.1f}" fill="{K["neutral"]}" rx="20"/>'
    s.end()
    y = cy + 20
    s.btn(cx, y, 200, 44, "PDF yuklab olish", "outline", 14)
    if nm != "mobile":
        s.btn(cx + 212, y, 150, 44, "Chop etish", "ghost", 14)
    y += 44
    return end_page(s, bp, max(y, side_end), 0)


# ------------------------------------------------------------------ S38 Kontaktlar
def s38(bp):
    s = Svg(bp["W"], f"S38_Kontaktlar__{bp['key']}")
    M, CW, nm = bp["M"], bp["CW"], bp["name"]
    y = header(s, bp)
    y = page_top(s, bp, y, ["Bosh sahifa", "Kontaktlar"], "Kontaktlar")
    two = wide(bp)
    lw = CW * 0.5 if two else CW
    top = y
    xs, cw = cols(M, lw, 2 if nm != "mobile" else 1, 14)
    cards = [("phone", "Aloqa markazi", "+998 71 200-00-00", "Har kuni, 24 soat"), ("doc", "Telegram", "[bot nomi]", "Buyurtma holati va savollar"),
             ("doc", "Elektron pochta", "[e-pochta]", "Javob — 1 ish kunida"), ("pin", "Bosh ofis", "[manzil]", "Du–Ju, 9:00–18:00")]
    for i, (ic, t, v, sub) in enumerate(cards):
        cx_, cy_ = xs[i % len(xs)], y + (i // len(xs)) * 118
        s.rect(cx_, cy_, cw, 104, K["neutral"], rx=20)
        s.ic(ic, cx_ + 30, cy_ + 32, 18, K["primary_d"])
        s.text(cx_ + 52, cy_ + 37, t, 13, 400, K["ink2"])
        s.text(cx_ + 22, cy_ + 66, v, 16, 600)
        s.text(cx_ + 22, cy_ + 88, sub, 12, 400, K["ink3"])
    y += ((len(cards) - 1) // len(xs) + 1) * 118 + 6
    map_box(s, M, y, lw, 240, [(0.5, 0.5, "Bosh ofis", True)])
    y += 260
    s.text(M, y + 6, "Barcha dorixonalar manzillari", 14, 600, K["primary_d"], deco="underline")
    y += 30
    if two:
        fx, fw, fy = M + lw + 32, CW - lw - 32, top
    else:
        fx, fw, fy = M, CW, y + 20
    s.g("murojaat-formasi")
    s.rect(fx, fy, fw, 0, K["white"])
    k = len(s.parts) - 1
    cy = fy + 40
    s.text(fx + 28, cy, "Bizga yozing", 22, 800)
    cy += 24
    s.text(fx + 28, cy, "Shikoyat, taklif yoki savol — javob beramiz.", 14, 400, K["ink2"])
    cy += 22
    ix, iw = fx + 28, fw - 56
    xs2, hw = cols(ix, iw, 2 if fw > 480 else 1, 14)
    s.input(xs2[0], cy + 22, hw, 48, "Ismingiz", label="Ism")
    if len(xs2) > 1:
        s.input(xs2[1], cy + 22, hw, 48, "+998", label="Telefon")
        cy += 86
    else:
        cy += 86
        s.input(ix, cy + 22, iw, 48, "+998", label="Telefon")
        cy += 86
    s.input(ix, cy + 22, iw, 48, "Buyurtma, dori sifati, yetkazib berish…", label="Mavzu")
    s.caret(ix + iw - 28, cy + 48, K["ink"])
    cy += 86
    s.input(ix, cy + 22, iw, 48, "Masalan, DG-240118 (ixtiyoriy)", label="Buyurtma raqami")
    cy += 86
    s.input(ix, cy + 22, iw, 110, "Xabaringiz", label="Xabar")
    cy += 150
    cy += checkbox_long(s, ix, cy, iw, "Shaxsiy ma’lumotlarimni qayta ishlashga roziman", True) + 18
    s.btn(ix, cy, min(iw, 240), 50, "Yuborish", "primary", 15)
    cy += 74
    s.parts[k] = f'<rect x="{fx:.1f}" y="{fy:.1f}" width="{fw:.1f}" height="{cy - fy:.1f}" fill="{K["white"]}" stroke="{K["line"]}" stroke-width="1.2" rx="24"/>'
    s.end()
    y = max(y, cy) if two else cy
    return end_page(s, bp, y, 0)


# ------------------------------------------------------------------ S39 404
def s39(bp):
    s = Svg(bp["W"], f"S39_Sahifa_topilmadi__{bp['key']}")
    W, M, CW, nm = bp["W"], bp["M"], bp["CW"], bp["name"]
    y = header(s, bp)
    y += 80 if nm != "mobile" else 50
    cw = min(CW, 560)
    x = (W - cw) / 2
    s.text(W / 2, y + 70, "404", 120 if nm != "mobile" else 88, 800, K["soft"], "middle")
    s.logo(W / 2 - 36, y + 40, 34, mark_only=True)
    y += 120
    s.text(W / 2, y, "Sahifa topilmadi", 30 if nm != "mobile" else 24, 800, K["ink"], "middle")
    y += 30
    s.text(W / 2, y, "Havola eskirgan yoki manzilda xato bor.", 15, 400, K["ink2"], "middle")
    y += 30
    s.rect(x, y, cw, 50, K["neutral"], rx=25)
    s.ic("search", x + 24, y + 25, 18, K["ink2"])
    s.text(x + 46, y + 31, "Dori yoki modda nomini qidiring", 14, 400, K["ink3"])
    y += 70
    bw = (cw - 12) / 2
    s.btn(x, y, bw, 48, "Bosh sahifa", "primary", 15)
    s.btn(x + bw + 12, y, bw, 48, "Katalog", "outline", 15)
    y += 76
    s.text(W / 2, y, "Ko‘p qidiriladi", 13, 600, K["ink3"], "middle")
    y += 16
    chips = ["Paratsetamol", "Ibuprofen", "Vitamin D3", "Omeprazol"]
    tot = sum(tw(c, 13) + 30 for c in chips) + 8 * (len(chips) - 1)
    cx = (W - tot) / 2 if tot < CW else M
    for c in chips:
        cx += s.chip(cx, y, c) + 8
    y += 60
    return end_page(s, bp, y, 0)


# ------------------------------------------------------------------ S40 Bo'sh va yuklanish holatlari
def empty_card(s, x, y, w, icon, title, text, buttons=(), chips=(), label=None):
    s.rect(x, y, w, 0, K["white"])
    k = len(s.parts) - 1
    cy = y + 24
    if label:
        s.note(x + 20, cy, label)
        cy += 30
    s.circle(x + w / 2, cy + 36, 36, K["soft"])
    s.ic(icon, x + w / 2, cy + 36, 30, K["primary_d"])
    cy += 100
    s.text(x + w / 2, cy, title, 18, 600, K["ink"], "middle")
    cy += 12
    for ln in wrap(text, 14, w - 60):
        cy += 20
        s.text(x + w / 2, cy, ln, 14, 400, K["ink2"], "middle")
    cy += 22
    if chips:
        tot = sum(tw(c, 13) + 30 for c in chips) + 8 * (len(chips) - 1)
        cx = x + (w - tot) / 2
        for c in chips:
            cx += s.chip(cx, cy, c) + 8
        cy += 50
    if buttons:
        n = len(buttons)
        bw = min(200, (w - 60 - (n - 1) * 10) / n)
        bx = x + (w - (n * bw + (n - 1) * 10)) / 2
        for i, (t, kd) in enumerate(buttons):
            s.btn(bx + i * (bw + 10), cy, bw, 44, t, kd, 13)
        cy += 44
    cy += 26
    s.parts[k] = f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{cy - y:.1f}" fill="{K["white"]}" stroke="{K["line"]}" stroke-width="1.2" rx="22"/>'
    return cy - y


def skeleton_card(s, x, y, w):
    s.rect(x, y, w, 0, K["white"])
    k = len(s.parts) - 1
    cy = y + 24
    s.note(x + 20, cy, "Yuklanish: mahsulotlar ro‘yxati")
    cy += 24
    n = 3 if w > 520 else 2
    xs, cw = cols(x + 20, w - 40, n, 12)
    for i in range(n):
        s.rect(xs[i], cy, cw, cw * 0.8, K["neutral"], rx=16)
        s.rect(xs[i], cy + cw * 0.8 + 14, cw * 0.9, 12, K["neutral"], rx=6)
        s.rect(xs[i], cy + cw * 0.8 + 34, cw * 0.6, 12, K["neutral"], rx=6)
        s.rect(xs[i], cy + cw * 0.8 + 62, cw, 34, K["neutral"], rx=17)
    cy += cw * 0.8 + 120
    s.parts[k] = f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{cy - y:.1f}" fill="{K["white"]}" stroke="{K["line"]}" stroke-width="1.2" rx="22"/>'
    return cy - y


def s40(bp):
    s = Svg(bp["W"], f"S40_Bosh_va_yuklanish_holatlari__{bp['key']}")
    M, CW, nm = bp["M"], bp["CW"], bp["name"]
    y = header(s, bp, quick=False)
    y = page_top(s, bp, y, ["Dizayn tizimi", "Holatlar"], "Bo‘sh va yuklanish holatlari")
    ncol = 2 if nm != "mobile" else 1
    xs, cw = cols(M, CW, ncol, 20 if ncol == 2 else 0)
    col_y = [y] * ncol
    items = [
        ("cart", "Savat hozircha bo‘sh", "Kerakli dorini qidiring yoki katalogdan tanlang.", (("Katalogga o‘tish", "primary"), ("Qidirish", "outline")), (), "Savat"),
        ("search", "«paratsetamoll» bo‘yicha hech narsa topilmadi", "Imloni tekshiring yoki ta’sir qiluvchi modda nomi bilan qidiring.", (), ("Paratsetamol", "Ibuprofen"), "Qidiruv"),
        ("heart", "Sevimlilar ro‘yxati bo‘sh", "Dori kartasidagi yurak belgisini bosing — u shu yerda saqlanadi.", (("Katalogga o‘tish", "outline"),), (), "Sevimlilar"),
        ("box", "Hali buyurtma bermagansiz", "Birinchi buyurtmangiz shu yerda ko‘rinadi.", (("Xaridni boshlash", "primary"),), (), "Buyurtmalarim"),
        ("bell", "Yangi xabar yo‘q", "Buyurtma holati o‘zgarganda shu yerda xabar paydo bo‘ladi.", (), (), "Bildirishnomalar"),
    ]
    for icon, t, tx, bt, ch, lab in items:
        c = col_y.index(min(col_y))
        col_y[c] += empty_card(s, xs[c], col_y[c], cw, icon, t, tx, bt, ch, lab) + 18
    c = col_y.index(min(col_y))
    col_y[c] += skeleton_card(s, xs[c], col_y[c], cw) + 18
    y = max(col_y)
    s.h = footer(s, bp, y + 30)
    return s


SCREENS_E = dict(m1=m1, m5=m5, m6=m6, s37=s37, s38=s38, s39=s39, s40=s40)
