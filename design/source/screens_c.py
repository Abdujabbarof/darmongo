# 2-to'plam (A): kirish, ro'yxatdan o'tish, kabinet, buyurtmalar, bekor qilish, filiallar, oynalar, xato holatlari.
from core import *
from layout import *
from screens_a import page_top, n_cards
from screens_b import card_box, end_page, branch_row, BRANCHES, PINS, CART_D, CART_P, timeline

VIEW_H = dict(desktop=900, laptop=800, tablet=1024, mobile=844)
ACC = [("user", "Profil", None), ("box", "Buyurtmalarim", "2"), ("pin", "Manzillarim", None), ("heart", "Sevimlilar", "6"),
       ("rx", "Retseptlarim", "1"), ("doc", "Elektron cheklar", None), ("bell", "Bildirishnomalar", "3"), ("gear", "Sozlamalar", None)]


def checkbox_long(s, x, y, w, label, on=False, size=13):
    s.rect(x, y - 13, 18, 18, K["primary"] if on else K["white"], None if on else K["line2"], rx=5, sw=1.4)
    if on:
        s.ic("check", x + 9, y - 4, 14, K["ink"], 2)
    return s.para(x + 28, y, label, size, w - 28, size + 5, 400, K["ink2"])


# ------------------------------------------------------------------ kirish sahifalari
def auth_page(bp, name, form):
    s = Svg(bp["W"], f"{name}__{bp['key']}")
    M, CW, nm, W = bp["M"], bp["CW"], bp["name"], bp["W"]
    y = header(s, bp, quick=False)
    if nm == "mobile":
        y += 28
        h = form(s, M, y, CW)
        y += h + 40
        s.h = y
        return s
    top = y
    pad = 36
    fw = 440
    if wide(bp):
        pw = 480
        x0 = (W - (pw + 32 + fw)) / 2
        fx = x0 + pw + 32
    else:
        fx = (W - fw) / 2
    s.rect(0, top, W, 0, K["neutral"])
    kbg = len(s.parts) - 1
    y = top + 64
    s.rect(fx, y, fw, 0, K["white"])
    kc = len(s.parts) - 1
    h = form(s, fx + pad, y + pad, fw - 2 * pad) + 2 * pad
    if wide(bp):
        ph = max(h, 560)
        s.parts[kc] = f'<rect x="{fx:.1f}" y="{y:.1f}" width="{fw}" height="{ph:.1f}" fill="{K["white"]}" rx="28"/>'
        s.g("brend-paneli")
        s.rect(x0, y, pw, ph, "url(#grad-banner)", rx=28)
        s.logo(x0 + 40, y + 62, 30, mono=K["ink"])
        hy = y + 150
        hy += s.para(x0 + 40, hy, "Dori eshigingizgacha", 44, pw - 80, 50, 800)
        hy += 6 + s.para(x0 + 40, hy + 6, "Eng yaqin filialdan tez va ishonchli yetkazib beramiz.", 16, pw - 80, 22, 400, K["ink"])
        for i, (ic, t) in enumerate((("pin", "Buyurtmani eng yaqin filial yig‘adi"), ("clock", "Holatini xaritada kuzatasiz"), ("doc", "Retseptlar va cheklar bir joyda"))):
            ry = hy + 50 + i * 58
            s.circle(x0 + 62, ry, 22, K["white"])
            s.ic(ic, x0 + 62, ry, 20, K["primary_d"])
            s.text(x0 + 98, ry + 5, t, 15, 500, K["ink"])
        s.end()
        h = ph
    else:
        s.parts[kc] = f'<rect x="{fx:.1f}" y="{y:.1f}" width="{fw}" height="{h:.1f}" fill="{K["white"]}" rx="28"/>'
    y += h + 64
    s.parts[kbg] = f'<rect x="0" y="{top:.1f}" width="{W}" height="{y - top:.1f}" fill="{K["neutral"]}"/>'
    s.h = footer(s, bp, y)
    return s


def phone_input(s, x, y, w, value=None):
    s.rect(x, y, w, 54, K["white"], K["line2"], rx=14, sw=1.2)
    s.text(x + 18, y + 33, "+998", 16, 600)
    s.line(x + 70, y + 14, x + 70, y + 40, K["line2"], 1, "butt")
    s.text(x + 86, y + 33, value or "90 123-45-67", 16, 400, K["ink"] if value else K["ink3"])


def s21(bp):
    def form(s, x, y, w):
        cy = y + 24
        cy += s.para(x, cy, "Kirish yoki ro‘yxatdan o‘tish", 26, w, 32, 800) + 2
        cy += s.para(x, cy, "Telefon raqamingizga SMS orqali kod yuboramiz.", 14, w, 20, 400, K["ink2"]) + 18
        s.text(x, cy, "Telefon raqami", 13, 600, K["ink2"])
        cy += 10
        phone_input(s, x, cy, w)
        cy += 78
        cy += checkbox_long(s, x, cy, w, "Ommaviy oferta va shaxsiy ma’lumotlarni qayta ishlash shartlariga roziman", True) + 18
        s.btn(x, cy, w, 52, "Kod olish", "primary", 16)
        cy += 74
        cy += s.para(x, cy, "Raqam yangi bo‘lsa, hisob avtomatik ochiladi — alohida ro‘yxatdan o‘tish shart emas.", 13, w, 18, 400, K["ink2"])
        return cy - y
    return auth_page(bp, "S21_Kirish_telefon", form)


def s21b(bp):
    def form(s, x, y, w):
        cy = y
        s.ic("chev-l", x + 6, cy + 6, 16, K["ink2"])
        s.text(x + 20, cy + 11, "Orqaga", 13, 400, K["ink2"])
        cy += 48
        cy += s.para(x, cy, "SMS kodni kiriting", 26, w, 32, 800) + 2
        cy += s.para(x, cy, "+998 90 123-45-67 raqamiga 4 xonali kod yuborildi.", 14, w, 20, 400, K["ink2"])
        s.text(x, cy + 6, "Raqamni o‘zgartirish", 14, 600, K["primary_d"], deco="underline")
        cy += 34
        bw = min(68, (w - 36) / 4)
        for i, d in enumerate(["1", "1", "", ""]):
            bx = x + i * (bw + 12)
            s.rect(bx, cy, bw, 72, K["white"], K["primary"] if i == 2 else K["line2"], rx=16, sw=2 if i == 2 else 1.2)
            if d:
                s.text(bx + bw / 2, cy + 46, d, 28, 600, K["ink"], "middle")
            if i == 2:
                s.line(bx + bw / 2, cy + 24, bx + bw / 2, cy + 50, K["ink"], 2, "butt")
        cy += 102
        s.text(x, cy, "Kodni qayta yuborish — 0:42", 14, 400, K["ink3"])
        cy += 26
        s.btn(x, cy, w, 52, "Tasdiqlash", "primary", 16)
        cy += 74
        s.text(x, cy, "Kod kelmadimi? Raqam to‘g‘riligini tekshiring.", 13, 400, K["ink2"])
        return cy + 6 - y
    return auth_page(bp, "S21b_SMS_kod", form)


def s21c(bp):
    def form(s, x, y, w):
        cy = y + 24
        cy += s.para(x, cy, "Tanishib olaylik", 26, w, 32, 800) + 2
        cy += s.para(x, cy, "Ismingiz buyurtma va kuryer uchun kerak bo‘ladi.", 14, w, 20, 400, K["ink2"]) + 30
        s.input(x, cy, w, 52, "Ismingiz", "Umar", label="Ism")
        cy += 84
        s.text(x, cy, "Ilova va xabarlar tili", 13, 600, K["ink2"])
        cy += 12
        s.seg(x, cy, w, ["O‘zbekcha", "Русский"], 0, 46)
        cy += 76
        cy += checkbox_long(s, x, cy, w, "Aksiya va yangiliklar haqida SMS olishga roziman (ixtiyoriy)", False) + 18
        s.btn(x, cy, w, 52, "Davom etish", "primary", 16)
        cy += 52
        return cy - y
    return auth_page(bp, "S21c_Royxatdan_otishni_yakunlash", form)


# ------------------------------------------------------------------ kabinet karkasi
def account(bp, name, active, title, count=None):
    s = Svg(bp["W"], f"{name}__{bp['key']}")
    M, CW, nm = bp["M"], bp["CW"], bp["name"]
    y = header(s, bp)
    if nm == "mobile":
        y += 24
        s.ic("chev-l", M + 6, y - 4, 14, K["ink2"])
        s.text(M + 18, y, "Profil", 13, 400, K["ink2"])
        y += 40
        s.text(M, y, title, 24, 800)
        if count:
            y += 26
            s.text(M, y, count, 14, 400, K["ink3"])
        return s, y + 30, M, CW, 0
    y = page_top(s, bp, y, ["Bosh sahifa", "Profil"] + ([title] if title != "Profil" else []), title, count)
    if nm == "tablet":
        x = M
        for i, (_, t, c) in enumerate(ACC):
            x += s.chip(x, y, t, i == active, 36, 13) + 8
        return s, y + 62, M, CW, 0
    mw = 272
    s.g("kabinet-menyusi")
    s.rect(M, y, mw, 0, K["neutral"])
    k = len(s.parts) - 1
    cy = y + 28
    s.circle(M + 46, cy + 22, 24, K["soft"])
    s.text(M + 46, cy + 29, "U", 18, 600, K["primary_d"], "middle")
    s.text(M + 82, cy + 18, "Umar", 16, 600)
    s.text(M + 82, cy + 38, "+998 90 123-45-67", 13, 400, K["ink2"])
    cy += 74
    for i, (ic, t, c) in enumerate(ACC):
        if i == active:
            s.rect(M + 10, cy, mw - 20, 46, K["white"], rx=14)
        s.ic(ic, M + 36, cy + 23, 18, K["primary_d"] if i == active else K["ink2"])
        s.text(M + 58, cy + 28, t, 14, 600 if i == active else 400)
        if c:
            s.circle(M + mw - 36, cy + 23, 11, K["primary"] if i == active else K["white"])
            s.text(M + mw - 36, cy + 27, c, 11, 600, K["ink"], "middle")
        cy += 50
    s.line(M + 20, cy + 6, M + mw - 20, cy + 6, K["line2"], 1, "butt")
    cy += 20
    s.ic("logout", M + 36, cy + 20, 18, K["danger"])
    s.text(M + 58, cy + 25, "Chiqish", 14, 400, K["danger"])
    cy += 58
    s.parts[k] = f'<rect x="{M}" y="{y:.1f}" width="{mw}" height="{cy - y:.1f}" fill="{K["neutral"]}" rx="24"/>'
    s.end()
    return s, y, M + mw + 32, CW - mw - 32, cy


def finish(s, bp, y, menu_end=0):
    return end_page(s, bp, max(y, menu_end), 4)


ORDERS = [
    dict(no="DG-240121", date="Bugun, 14:02", status=("Yo‘lda", "soft"), how="Yetkazib berish — Amir Temur ko‘chasi, 108", total="144 500 so‘m", n=4, act=("Kuzatish", "Tafsilotlar")),
    dict(no="DG-240118", date="Bugun, 13:47", status=("Olishga tayyor", "soft"), how="Olib ketish — DarmonGo Yunusobod, kod 4821", total="67 500 so‘m", n=4, act=("Tafsilotlar", None)),
    dict(no="DG-239870", date="2-noyabr, 19:20", status=("Yetkazildi", "info"), how="Yetkazib berish — Amir Temur ko‘chasi, 108", total="58 200 so‘m", n=2, act=("Qayta buyurtma", "Chek")),
]


def order_card(s, x, y, w, o, mobile=False):
    s.g("buyurtma-kartasi")
    s.rect(x, y, w, 0, K["white"])
    k = len(s.parts) - 1
    cy = y + 34
    s.text(x + 22, cy, f"№ {o['no']}", 16, 600)
    s.badge(x + w - 22 - tw(o["status"][0], 11, 700) - 14, cy - 16, o["status"][0], o["status"][1], 11)
    cy += 22
    s.text(x + 22, cy, o["date"], 13, 400, K["ink3"])
    cy += 26
    cy += s.para(x + 22, cy, o["how"], 14, w - 44, 19, 400, K["ink2"], 2) + 4
    for i in range(min(o["n"], 3)):
        s.img(x + 22 + i * 60, cy, 50, 50, rx=12)
    if o["n"] > 3:
        s.rect(x + 22 + 180, cy, 50, 50, K["neutral"], rx=12)
        s.text(x + 22 + 205, cy + 31, f"+{o['n'] - 3}", 14, 600, K["ink2"], "middle")
    if not mobile:
        s.text(x + w - 22, cy + 32, o["total"], 18, 600, K["ink"], "end")
    cy += 70
    if mobile:
        s.text(x + 22, cy, "Jami", 13, 400, K["ink2"])
        s.text(x + w - 22, cy, o["total"], 17, 600, K["ink"], "end")
        cy += 20
    a1, a2 = o["act"]
    bw = 170 if not mobile else (w - 56) / (2 if a2 else 1)
    s.btn(x + 22, cy, bw, 42, a1, "primary" if a1 in ("Kuzatish", "Qayta buyurtma") else "outline", 13)
    if a2:
        s.btn(x + 22 + bw + 12, cy, bw, 42, a2, "outline", 13)
    cy += 42 + 22
    s.parts[k] = f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{cy - y:.1f}" fill="{K["white"]}" stroke="{K["line"]}" stroke-width="1.2" rx="22"/>'
    s.end()
    return cy - y


# ------------------------------------------------------------------ S22 Profil
def s22(bp):
    nm = bp["name"]
    s, y, cx, cw, mend = account(bp, "S22_Profil", 0, "Profil")
    if nm == "mobile":
        s.g("profil-kartasi")
        s.rect(cx, y, cw, 84, K["neutral"], rx=22)
        s.circle(cx + 44, y + 42, 24, K["soft"])
        s.text(cx + 44, y + 49, "U", 18, 600, K["primary_d"], "middle")
        s.text(cx + 80, y + 38, "Umar", 17, 600)
        s.text(cx + 80, y + 60, "+998 90 123-45-67", 13, 400, K["ink2"])
        s.ic("edit", cx + cw - 30, y + 42, 18, K["ink2"])
        s.end()
        y += 104
        s.g("menyu")
        for ic, t, c in ACC[1:] + [("logout", "Chiqish", None)]:
            col = K["danger"] if t == "Chiqish" else K["ink"]
            s.ic(ic, cx + 14, y + 26, 18, K["danger"] if t == "Chiqish" else K["ink2"])
            s.text(cx + 40, y + 31, t, 15, 400, col)
            if c:
                s.circle(cx + cw - 46, y + 26, 11, K["primary"])
                s.text(cx + cw - 46, y + 30, c, 11, 600, K["ink"], "middle")
            if t != "Chiqish":
                s.ic("chev-r", cx + cw - 12, y + 26, 14, K["ink3"])
            s.line(cx, y + 52, cx + cw, y + 52, K["line"], 1, "butt")
            y += 52
        s.end()
        return finish(s, bp, y + 20)
    s.g("shaxsiy-ma’lumotlar")
    s.rect(cx, y, cw, 0, K["white"])
    k = len(s.parts) - 1
    iy = y + 40
    s.text(cx + 28, iy, "Shaxsiy ma’lumotlar", 20, 600)
    iy += 30
    xs, fw = cols(cx + 28, cw - 56, 2, 16)
    s.input(xs[0], iy + 22, fw, 50, "", "Umar", label="Ism")
    s.input(xs[1], iy + 22, fw, 50, "", "+998 90 123-45-67", label="Telefon")
    iy += 96
    s.para(xs[1], iy, "Raqamni o‘zgartirish uchun yordam xizmatiga murojaat qiling", 12, fw, 16, 400, K["ink3"])
    s.text(cx + 28, iy + 4, "Til", 13, 600, K["ink2"])
    iy += 16
    s.seg(cx + 28, iy, min(fw, 320), ["O‘zbekcha", "Русский"], 0, 44)
    iy += 72
    s.btn(cx + 28, iy, 180, 48, "Saqlash", "primary", 15)
    iy += 76
    s.parts[k] = f'<rect x="{cx:.1f}" y="{y:.1f}" width="{cw:.1f}" height="{iy - y:.1f}" fill="{K["white"]}" stroke="{K["line"]}" stroke-width="1.2" rx="24"/>'
    s.end()
    y = iy + 36
    s.text(cx, y, "Faol buyurtmalar", 20, 600)
    s.text(cx + cw, y - 2, "Barchasi", 14, 400, K["primary_d"], "end")
    y += 22
    ncol = 2 if cw > 700 else 1
    xs, ow = cols(cx, cw, ncol, 16)
    hmax = 0
    for i, o in enumerate(ORDERS[:2]):
        if ncol == 1 and i:
            y += hmax + 16
        hmax = max(hmax, order_card(s, xs[i % ncol], y, ow, o))
    return finish(s, bp, y + hmax, mend)


# ------------------------------------------------------------------ S22b / S22c Manzillar
ADDR = [("Uy", "Yunusobod tumani, Amir Temur ko‘chasi, 108", "45-xonadon, 2-podyezd, 7-qavat", True),
        ("Ish", "Mirobod tumani, Oybek ko‘chasi, 18", "Ofis 304, 3-qavat", False)]


def s22b(bp):
    nm = bp["name"]
    s, y, cx, cw, mend = account(bp, "S22b_Manzillarim", 2, "Manzillarim", "2 ta manzil")
    for t, a, d, main in ADDR:
        s.g("manzil-kartasi")
        h = 132
        s.rect(cx, y, cw, h, K["white"], K["primary"] if main else K["line"], rx=22, sw=1.6 if main else 1.2)
        s.circle(cx + 40, y + 42, 20, K["soft"])
        s.ic("pin", cx + 40, y + 42, 18, K["primary_d"])
        tw_ = s.text(cx + 72, y + 40, t, 17, 600)
        if main:
            s.badge(cx + 72 + tw_ + 10, y + 24, "Asosiy", "soft", 11)
        s.para(cx + 72, y + 66, a, 14, cw - 120, 19, 400, K["ink"], 1)
        s.para(cx + 72, y + 88, d, 13, cw - 120, 18, 400, K["ink3"], 1)
        s.text(cx + 72, y + 116, "Tahrirlash", 13, 600, K["primary_d"])
        s.text(cx + 72 + 96, y + 116, "O‘chirish", 13, 400, K["danger"])
        s.end()
        y += h + 14
    y += 10
    s.btn(cx, y, min(cw, 300), 50, "Yangi manzil qo‘shish", "outline", 15, "plus")
    y += 50
    return finish(s, bp, y, mend)


def s22c(bp):
    nm = bp["name"]
    s, y, cx, cw, mend = account(bp, "S22c_Yangi_manzil", 2, "Yangi manzil")
    s.input(cx, y, cw, 52, "", "Yunusobod tumani, Amir Temur ko‘chasi, 108", icon="search")
    y += 66
    mh = 300 if nm != "mobile" else 220
    map_box(s, cx, y, cw, mh, [(0.5, 0.5, "Shu yerda", True)], label="Pinni surib aniq joyni belgilang")
    s.btn(cx + 16, y + mh - 60, 200 if nm != "mobile" else 170, 42, "Joylashuvim", "outline", 13, "locate")
    y += mh + 16
    s.rect(cx, y, cw, 50, K["soft"], rx=14)
    s.ic("check", cx + 24, y + 25, 16, K["primary_d"], 2)
    s.text(cx + 44, y + 30, "Manzil yetkazish hududida. Eng yaqin filial — Yunusobod, 1,2 km", 13, 500, K["ink"])
    y += 74
    s.text(cx, y, "Manzil nomi", 13, 600, K["ink2"])
    y += 12
    x = cx
    for i, t in enumerate(["Uy", "Ish", "Boshqa"]):
        x += s.chip(x, y, t, i == 0) + 8
    y += 54
    ncol = 4 if (wide(bp) and cw > 700) else 2
    xs, fw = cols(cx, cw, ncol, 14)
    for i, (lab, ph) in enumerate((("Xonadon yoki ofis", "45"), ("Podyezd", "2"), ("Qavat", "7"), ("Domofon kodi", "45K"))):
        fx, fy = xs[i % ncol], y + (i // ncol) * 84
        s.input(fx, fy + 22, fw, 48, ph, label=lab)
    y += ((3 // ncol) + 1) * 84 + 10
    checkbox_long(s, cx, y, cw, "Asosiy manzil qilish", True, 14)
    y += 30
    s.btn(cx, y, min(cw, 260), 50, "Manzilni saqlash", "primary", 15)
    y += 50
    return finish(s, bp, y, mend)


# ------------------------------------------------------------------ S23 Buyurtmalarim, S24 tafsilot, M7 bekor qilish
def s23(bp):
    nm = bp["name"]
    s, y, cx, cw, mend = account(bp, "S23_Buyurtmalarim", 1, "Buyurtmalarim")
    tabs(s, cx, y, ["Faol 2", "Yakunlangan 14", "Bekor qilingan 1"], 0, 15 if nm != "mobile" else 14, 28 if nm != "mobile" else 18, cw)
    y += 44
    for o in ORDERS:
        y += order_card(s, cx, y, cw, o, nm == "mobile") + 16
    s.note(cx, y + 6, "«Yakunlangan» tabida — yetkazilgan va olingan buyurtmalar, «Qayta buyurtma» va «Chek» tugmalari bilan")
    return finish(s, bp, y + 20, mend)


def order_detail(bp, name, dim=False):
    nm = bp["name"]
    s, y, cx, cw, mend = account(bp, name, 1, "Buyurtma № DG-240130")
    s.badge(cx, y - 18, "Qabul qilindi", "soft", 12)
    y += 22
    two = wide(bp) and cw > 760
    lw = cw - 360 if two else cw
    top = y
    s.g("holat")
    s.rect(cx, y, lw, 0, K["white"])
    k = len(s.parts) - 1
    iy = y + 38
    s.text(cx + 24, iy, "Buyurtma qabul qilindi", 18, 600)
    iy += 24
    iy += s.para(cx + 24, iy, "Filial yig‘ishni boshlaguncha buyurtmani bekor qilishingiz mumkin.", 13, lw - 48, 18, 400, K["ink2"]) + 14
    iy += timeline(s, cx + 24, iy, lw - 48, [("Qabul qilindi", "14:30"), ("Yig‘ilmoqda", ""), ("Olishga tayyor", "taxm. 14:40"), ("Topshirildi", "")], 0) + 20
    s.parts[k] = f'<rect x="{cx:.1f}" y="{y:.1f}" width="{lw:.1f}" height="{iy - y:.1f}" fill="{K["white"]}" stroke="{K["line"]}" stroke-width="1.2" rx="22"/>'
    s.end()
    y = iy + 16
    s.g("olish")
    card_box(s, cx, y, lw, 112, K["neutral"], False, 22)
    s.text(cx + 24, y + 36, "Olib ketish: DarmonGo Yunusobod", 16, 600)
    s.para(cx + 24, y + 60, "Yunusobod tumani, Amir Temur ko‘chasi, 108. Ochiq, 24/7", 13, lw - 48, 18, 400, K["ink2"], 1)
    s.text(cx + 24, y + 92, "Olish kodi: 7305 — buyurtma 24 soat saqlanadi", 13, 600, K["primary_d"])
    s.end()
    y += 128
    s.g("mahsulotlar")
    for it in CART_P:
        s.img(cx, y, 56, 56, rx=12)
        s.para(cx + 70, y + 22, it[0], 14, lw - 220 if nm != "mobile" else lw - 70, 18, 400, None, 1)
        s.text(cx + 70, y + 44, f"{it[1]}, {it[2]} dona", 12, 400, K["ink2"])
        s.text(cx + lw, y + 22 if nm != "mobile" else y + 44, it[3], 14, 600, K["ink"], "end")
        y += 70
    s.end()
    if two:
        sx, sw_ = cx + cw - 340, 340
        sy = top
    else:
        sx, sw_, sy = cx, cw, y + 10
    s.g("tolov")
    s.rect(sx, sy, sw_, 0, K["neutral"])
    k = len(s.parts) - 1
    iy = sy + 36
    s.text(sx + 22, iy, "To‘lov", 18, 600)
    iy += 30
    for a, b in (("Tovarlar, 4 dona", "67 500 so‘m"), ("Olib ketish", "Bepul"), ("Usul", "Filialda to‘lash")):
        s.text(sx + 22, iy, a, 14, 400, K["ink2"])
        s.text(sx + sw_ - 22, iy, b, 14, 400, K["ink"], "end")
        iy += 26
    s.line(sx + 22, iy, sx + sw_ - 22, iy, K["line2"], 1, "butt")
    iy += 32
    s.text(sx + 22, iy, "Jami", 17, 600)
    s.text(sx + sw_ - 22, iy, "67 500 so‘m", 19, 600, K["ink"], "end")
    iy += 22
    s.btn(sx + 22, iy, sw_ - 44, 46, "Buyurtmani bekor qilish", "danger", 14)
    iy += 56
    s.btn(sx + 22, iy, sw_ - 44, 44, "Yordam", "outline", 14)
    iy += 44
    iy += 18 + s.para(sx + 22, iy + 18, "Elektron chek buyurtma topshirilgach shu yerda paydo bo‘ladi.", 12, sw_ - 44, 16, 400, K["ink2"])
    iy += 18
    s.parts[k] = f'<rect x="{sx:.1f}" y="{sy:.1f}" width="{sw_:.1f}" height="{iy - sy:.1f}" fill="{K["neutral"]}" rx="24"/>'
    s.end()
    y = max(y, iy) if two else iy
    return s, y, mend


def s24(bp):
    s, y, mend = order_detail(bp, "S24_Buyurtma_tafsiloti")
    return finish(s, bp, y + 10, mend)


def dialog(s, bp, H, w, draw, title=None):
    """Markaziy oyna (mobilda pastdan chiqadigan varaq)."""
    W, nm = bp["W"], bp["name"]
    s.rect(0, 0, W, H, K["ink"], op=0.45)
    if nm == "mobile":
        x, dw = 0, W
        tmp = len(s.parts)
        h = draw(s, x + 20, 0, dw - 40, measure=True)
        y = H - h - 40
        s.parts = s.parts[:tmp]
        s.rect(x, y, dw, h + 60, K["white"], rx=24)
        s.rect(W / 2 - 22, y + 10, 44, 5, K["line2"], rx=2.5)
        draw(s, x + 20, y + 30, dw - 40)
    else:
        x = (W - w) / 2
        tmp = len(s.parts)
        h = draw(s, x + 32, 0, w - 64, measure=True)
        s.parts = s.parts[:tmp]
        y = (H - h - 64) / 2
        s.rect(x, y, w, h + 64, K["white"], rx=28)
        s.ic("close", x + w - 32, y + 32, 18, K["ink2"])
        draw(s, x + 32, y + 32, w - 64)


def modal_frame(bp, name):
    s = Svg(bp["W"], f"{name}__{bp['key']}")
    H = VIEW_H[bp["name"]]
    y = header(s, bp)
    M, CW = bp["M"], bp["CW"]
    s.g("orqa-fon-sahifa")
    s.rect(M, y + 30, CW * 0.6, 24, K["line"], rx=8)
    for i in range(6):
        s.rect(M, y + 90 + i * 110, CW, 90, K["neutral"], rx=18)
    s.end()
    s.h = H
    return s, H


def m7(bp):
    s, H = modal_frame(bp, "M7_Buyurtmani_bekor_qilish")

    def draw(s, x, y, w, measure=False):
        cy = y + 30
        s.circle(x + 26, cy, 26, K["danger_t"])
        s.ic("alert", x + 26, cy, 24, K["danger"])
        cy += 62
        cy += s.para(x, cy, "Buyurtma bekor qilinsinmi?", 22, w, 28, 800) + 4
        cy += s.para(x, cy, "№ DG-240130. Band qilingan dorilar filialga qaytariladi. Onlayn to‘langan bo‘lsa, pul kartangizga qaytariladi.", 14, w, 20, 400, K["ink2"]) + 20
        bw = (w - 12) / 2 if bp["name"] != "mobile" else w
        s.btn(x, cy, bw, 50, "Ha, bekor qilish", "danger", 15)
        if bp["name"] == "mobile":
            cy += 62
            s.btn(x, cy, w, 50, "Ortga", "outline", 15)
        else:
            s.btn(x + bw + 12, cy, bw, 50, "Ortga", "outline", 15)
        cy += 50
        return cy - y
    dialog(s, bp, H, 520, draw)
    return s


# ------------------------------------------------------------------ S25 Sevimlilar, S26 Retseptlarim, S27 Cheklar
def s25(bp):
    nm = bp["name"]
    s, y, cx, cw, mend = account(bp, "S25_Sevimlilar", 3, "Sevimlilar", "6 ta mahsulot")
    s.btn(cx, y, min(cw, 240), 44, "Hammasini savatga", "outline", 14, "cart")
    y += 64
    ncol = {"desktop": 3, "laptop": 3, "tablet": 3, "mobile": 2}[nm]
    y += pgrid(s, bp, cx, y, cw, ncol, [P[0], P[4], P[7], P[2], P[5], P[9]])
    return finish(s, bp, y + 10, mend)


def s26(bp):
    nm = bp["name"]
    s, y, cx, cw, mend = account(bp, "S26_Retseptlarim", 4, "Retseptlarim", "1 ta faol retsept")
    s.rect(cx, y, cw, 0, K["soft"])
    k = len(s.parts) - 1
    h = s.para(cx + 50, y + 30, "Elektron retseptlar DMED tizimidan telefon raqamingiz bo‘yicha olinadi. Retseptli dori faqat filialda beriladi.", 13, cw - 70, 18, 400, K["ink"])
    s.ic("doc", cx + 26, y + 30, 18, K["primary_d"])
    s.parts[k] = f'<rect x="{cx:.1f}" y="{y:.1f}" width="{cw:.1f}" height="{h + 26:.1f}" fill="{K["soft"]}" rx="16"/>'
    y += h + 46
    for st, active in (("Faol — 3-dekabrgacha", True), ("Ishlatilgan — 12-oktabr", False)):
        s.g("retsept-kartasi")
        s.rect(cx, y, cw, 0, K["white"])
        k = len(s.parts) - 1
        iy = y + 36
        s.text(cx + 24, iy, "Retsept № 2611-0045-7781" if active else "Retsept № 2610-0021-1145", 16, 600)
        if nm != "mobile":
            s.badge(cx + cw - 24 - tw(st, 11, 700) - 14, iy - 16, st, "soft" if active else "info", 11)
        iy += 22
        iy += s.para(cx + 24, iy, "3-noyabr, 2026. Shifokor: Karimova N., 12-oilaviy poliklinika" if active else "12-oktabr, 2026. Shifokor: Aliyev B.", 13, cw - 48, 18, 400, K["ink2"]) + 10
        if nm == "mobile":
            s.badge(cx + 24, iy - 12, st, "soft" if active else "info", 11)
            iy += 22
        for name_, q in ((("Amoksitsillin 500 mg, 16 ta kapsula", "1 qadoq"),) if active else (("Azitromitsin 500 mg, 3 ta tabletka", "1 qadoq"),)):
            s.ic("rx", cx + 34, iy + 6, 20, K["danger"])
            s.text(cx + 54, iy + 10, name_, 14, 500)
            s.text(cx + cw - 24, iy + 10, q, 13, 400, K["ink2"], "end")
            iy += 34
        if active:
            bw = 230 if nm != "mobile" else cw - 48
            s.btn(cx + 24, iy, bw, 44, "Dorini savatga qo‘shish", "primary", 14)
            if nm != "mobile":
                s.btn(cx + 24 + bw + 12, iy, 210, 44, "Qaysi filialda bor", "outline", 14)
            else:
                iy += 54
                s.btn(cx + 24, iy, bw, 44, "Qaysi filialda bor", "outline", 14)
            iy += 44
        iy += 24
        s.parts[k] = f'<rect x="{cx:.1f}" y="{y:.1f}" width="{cw:.1f}" height="{iy - y:.1f}" fill="{K["white"]}" stroke="{K["line"]}" stroke-width="1.2" rx="22"/>'
        s.end()
        y = iy + 16
    return finish(s, bp, y, mend)


def s27(bp):
    nm = bp["name"]
    s, y, cx, cw, mend = account(bp, "S27_Elektron_cheklar", 5, "Elektron cheklar", "14 ta chek")
    rows = [("2-noyabr, 2026", "DG-239870", "Yunusobod", "58 200 so‘m"), ("28-oktabr, 2026", "DG-238411", "Minor", "21 700 so‘m"),
            ("19-oktabr, 2026", "DG-236902", "Yunusobod", "112 400 so‘m"), ("5-oktabr, 2026", "DG-234117", "Chilonzor", "9 800 so‘m")]
    if nm != "mobile":
        heads = ["Sana", "Buyurtma", "Filial", "Summa", ""]
        xs = [cx + 20, cx + cw * 0.24, cx + cw * 0.44, cx + cw * 0.64, cx + cw - 20]
        s.rect(cx, y, cw, 44, K["neutral"], rx=12)
        for i, h_ in enumerate(heads[:4]):
            s.text(xs[i], y + 28, h_, 13, 600, K["ink2"])
        y += 52
        for r in rows:
            for i, v in enumerate(r):
                s.text(xs[i], y + 30, v, 14, 600 if i == 3 else 400)
            s.text(xs[4], y + 30, "Chekni ochish", 14, 600, K["primary_d"], "end")
            s.line(cx, y + 52, cx + cw, y + 52, K["line"], 1, "butt")
            y += 52
    else:
        for r in rows:
            s.rect(cx, y, cw, 92, K["white"], K["line"], rx=18, sw=1.2)
            s.text(cx + 18, y + 32, f"№ {r[1]}", 15, 600)
            s.text(cx + cw - 18, y + 32, r[3], 15, 600, K["ink"], "end")
            s.text(cx + 18, y + 56, f"{r[0]}, {r[2]}", 13, 400, K["ink2"])
            s.text(cx + 18, y + 78, "Chekni ochish", 13, 600, K["primary_d"])
            y += 104
    y += 16
    s.note(cx, y, "Chek soliq tizimidagi fiskal chek sahifasida ochiladi")
    return finish(s, bp, y + 20, mend)


# ------------------------------------------------------------------ S27b Bildirishnomalar, S27c Sozlamalar
NOTIF = [("Bugun", [("scooter", "Buyurtma № DG-240121 yo‘lda", "Kuryer Sardor taxminan 12 daqiqada yetib keladi.", "14:15", True),
                    ("box", "Buyurtma № DG-240118 olishga tayyor", "DarmonGo Yunusobod. Olish kodi: 4821.", "13:57", True),
                    ("check", "Buyurtma № DG-240121 qabul qilindi", "Yunusobod filiali yig‘ishni boshladi.", "14:02", True)]),
         ("Kecha", [("doc", "Yangi elektron retsept", "Amoksitsillin 500 mg — retsept 3-dekabrgacha amal qiladi.", "18:40", False)])]


def s27b(bp):
    nm = bp["name"]
    s, y, cx, cw, mend = account(bp, "S27b_Bildirishnomalar", 6, "Bildirishnomalar", "3 ta yangi")
    s.text(cx + cw, y - 46 if nm != "mobile" else y - 26, "Hammasini o‘qilgan deb belgilash", 13, 600, K["primary_d"], "end") if nm != "mobile" else None
    for day, items in NOTIF:
        s.text(cx, y, day, 14, 600, K["ink3"])
        y += 16
        for ic, t, sub, tm, unread in items:
            s.g("bildirishnoma")
            h = 86
            s.rect(cx, y, cw, h, K["white"] if not unread else K["neutral"], rx=18)
            s.circle(cx + 36, y + h / 2, 22, K["white"] if unread else K["neutral"])
            s.ic(ic, cx + 36, y + h / 2, 18, K["primary_d"])
            s.para(cx + 72, y + 34, t, 15, cw - 160, 19, 600, None, 1)
            s.para(cx + 72, y + 58, sub, 13, cw - 110, 17, 400, K["ink2"], 1)
            s.text(cx + cw - 20, y + 34, tm, 12, 400, K["ink3"], "end")
            if unread:
                s.circle(cx + cw - 24, y + 58, 5, K["primary"])
            s.end()
            y += h + 10
        y += 16
    if nm == "mobile":
        s.btn(cx, y, cw, 46, "Hammasini o‘qilgan deb belgilash", "outline", 14)
        y += 46
    return finish(s, bp, y, mend)


def s27c(bp):
    nm = bp["name"]
    s, y, cx, cw, mend = account(bp, "S27c_Sozlamalar", 7, "Sozlamalar")
    s.text(cx, y + 4, "Til", 18, 600)
    y += 20
    s.seg(cx, y, min(cw, 340), ["O‘zbekcha", "Русский"], 0, 46)
    y += 80
    s.text(cx, y, "Bildirishnomalar", 18, 600)
    y += 20
    for t, sub, on in (("Buyurtma holati — SMS", "Qabul qilindi, tayyor, yo‘lda, yetkazildi", True),
                       ("Buyurtma holati — push", "Ilova va brauzer orqali", True),
                       ("Aksiya va yangiliklar", "Haftasiga ko‘pi bilan bir marta", False)):
        s.rect(cx, y, cw, 76, K["neutral"], rx=18)
        s.text(cx + 20, y + 33, t, 15, 600)
        s.para(cx + 20, y + 55, sub, 13, cw - 110, 17, 400, K["ink2"], 1)
        s.toggle(cx + cw - 60, y + 26, on)
        y += 88
    y += 20
    s.btn(cx, y, min(cw, 240), 48, "Tizimdan chiqish", "danger", 15, "logout")
    y += 48
    return finish(s, bp, y, mend)


# ------------------------------------------------------------------ S28 Dorixonalar, S29 Dorixona sahifasi
def s28(bp):
    s = Svg(bp["W"], f"S28_Dorixonalar__{bp['key']}")
    M, CW, nm = bp["M"], bp["CW"], bp["name"]
    y = header(s, bp)
    y = page_top(s, bp, y, ["Bosh sahifa", "Dorixonalar"], "Dorixonalar", "24 ta filial, hammasi 24/7")
    if nm == "mobile":
        s.seg(M, y, CW, ["Ro‘yxat", "Xarita"], 0, 42)
        y += 56
    s.input(M, y, CW if nm == "mobile" else min(CW * 0.4, 420), 46, "Manzil, tuman yoki filial nomi", icon="search")
    if nm != "mobile":
        x = M + min(CW * 0.4, 420) + 16
        for i, t in enumerate(["Eng yaqini", "Yetkazish hududi", "Tuman"]):
            x += s.chip(x, y + 6, t, i == 0) + 8
        y += 66
    else:
        y += 58
        x = M
        for i, t in enumerate(["Eng yaqini", "Tuman"]):
            x += s.chip(x, y, t, i == 0) + 8
        y += 52
    rows = [(b[0], b[1], b[2], "", True, b[5]) for b in BRANCHES]
    if wide(bp):
        lw = CW * 0.45
        cy = y
        for b in rows:
            cy += branch_row(s, M, cy, lw, b, extra="Olib ketish va yetkazish") + 12
        map_box(s, M + lw + 24, y, CW - lw - 24, cy - y - 12, PINS)
        y = cy + 10
    else:
        if nm == "tablet":
            map_box(s, M, y, CW, 320, PINS)
            y += 340
        for b in rows[:5]:
            y += branch_row(s, M, y, CW, b, nm == "mobile", extra="Olib ketish va yetkazish") + 10
    y += 10
    s.btn(M + (CW - min(CW, 320)) / 2, y, min(CW, 320), 46, "Yana 18 ta filial", "outline")
    y += 46
    return end_page(s, bp, y, 0)


def s29(bp):
    s = Svg(bp["W"], f"S29_Dorixona_sahifasi__{bp['key']}")
    M, CW, nm = bp["M"], bp["CW"], bp["name"]
    y = header(s, bp)
    y = page_top(s, bp, y, ["Bosh sahifa", "Dorixonalar", "Yunusobod"], "DarmonGo Yunusobod")
    x = M
    for t, kd in (("Ochiq, 24/7", "soft"), ("Olib ketish", "info"), ("Yetkazib berish", "info")):
        x += s.badge(x, y - 14, t, kd, 12) + 8
    y += 30
    two = wide(bp)
    lw = CW * 0.42 if two else CW
    s.g("filial-ma’lumoti")
    s.rect(M, y, lw, 0, K["neutral"])
    k = len(s.parts) - 1
    iy = y + 40
    for ic, lab, val in (("pin", "Manzil", "Yunusobod tumani, Amir Temur ko‘chasi, 108. Mo‘ljal: Yunusobod metro bekati"),
                         ("clock", "Ish vaqti", "Har kuni, 24 soat"), ("phone", "Telefon", "+998 71 200-00-01"),
                         ("scooter", "Yetkazish", "Atrofdagi manzillarga; narx va vaqt savatda hisoblanadi")):
        s.ic(ic, M + 34, iy - 4, 18, K["primary_d"])
        s.text(M + 58, iy, lab, 13, 400, K["ink2"])
        iy += 22
        iy += s.para(M + 58, iy, val, 15, lw - 84, 20, 500) + 14
    bw = (lw - 60) / 2 if nm != "mobile" else lw - 48
    s.btn(M + 24, iy, bw, 48, "Shu filialni tanlash", "primary", 14)
    if nm == "mobile":
        iy += 58
        s.btn(M + 24, iy, bw, 48, "Yo‘nalish olish", "outline", 14)
    else:
        s.btn(M + 36 + bw, iy, bw, 48, "Yo‘nalish olish", "outline", 14)
    iy += 72
    s.parts[k] = f'<rect x="{M}" y="{y:.1f}" width="{lw:.1f}" height="{iy - y:.1f}" fill="{K["neutral"]}" rx="24"/>'
    s.end()
    if two:
        map_box(s, M + lw + 24, y, CW - lw - 24, iy - y, [(0.45, 0.5, "Yunusobod", True), (0.75, 0.3, None, False)])
        y = iy + 40
    else:
        y = iy + 20
        map_box(s, M, y, CW, 260, [(0.45, 0.5, "Yunusobod", True)])
        y += 290
    y = section_head(s, bp, y, "Yaqin filiallar")
    y += 18
    for b in BRANCHES[1:4]:
        y += branch_row(s, M, y, CW if nm != "desktop" else CW * 0.6, (b[0], b[1], b[2], "", True, None), nm == "mobile", extra="24/7") + 10
    return end_page(s, bp, y + 10, 0)


# ------------------------------------------------------------------ Oynalar: M2 filial tanlash, M4 1 bosishda, M9 push
def m2(bp):
    s, H = modal_frame(bp, "M2_Filial_yoki_manzil_tanlash")

    def draw(s, x, y, w, measure=False):
        cy = y + 24
        cy += s.para(x, cy, "Buyurtmani qayerdan olasiz?", 22, w - 30, 28, 800) + 6
        s.seg(x, cy, w, ["Olib ketish", "Yetkazib berish"], 0, 44)
        cy += 60
        s.btn(x, cy, w, 46, "Joylashuvimni aniqlash", "outline", 14, "locate")
        cy += 60
        s.input(x, cy, w, 46, "Filial nomi yoki manzil", icon="search")
        cy += 60
        for i, b in enumerate(BRANCHES[:4]):
            s.radio(x + 12, cy + 26, i == 0)
            s.text(x + 34, cy + 24, b[0], 15, 600)
            s.para(x + 34, cy + 44, b[1], 12, w - 110, 16, 400, K["ink2"], 1)
            s.text(x + w, cy + 24, b[2], 13, 600, K["ink"], "end")
            s.line(x, cy + 60, x + w, cy + 60, K["line"], 1, "butt")
            cy += 62
        cy += 16
        s.btn(x, cy, w, 50, "Tanlash", "primary", 15)
        cy += 50
        return cy - y
    dialog(s, bp, H, 560, draw)
    return s


def m4(bp):
    s, H = modal_frame(bp, "M4_Bir_bosishda_sotib_olish")

    def draw(s, x, y, w, measure=False):
        cy = y + 24
        cy += s.para(x, cy, "1 bosishda sotib olish", 22, w - 30, 28, 800) + 10
        s.img(x, cy, 64, 64, rx=14)
        s.para(x + 78, cy + 22, "Omeprazol 20 mg, 30 ta kapsula", 15, w - 78, 19, 600, None, 2)
        s.text(x + 78, cy + 58, "Blister — 10 kapsula", 13, 400, K["ink2"])
        cy += 84
        s.qty(x, cy, "2", 44, 120)
        s.text(x + w, cy + 29, "14 600 so‘m", 20, 600, K["ink"], "end")
        cy += 64
        for lab, val in (("Olib ketish", "DarmonGo Yunusobod, 10 daqiqada tayyor"), ("Telefon", "+998 90 123-45-67"), ("To‘lov", "Filialda to‘lash")):
            s.text(x, cy, lab, 12, 400, K["ink2"])
            cy += 20
            s.para(x, cy, val, 14, w - 110, 19, 500, None, 1)
            s.text(x + w, cy, "O‘zgartirish", 13, 600, K["primary_d"], "end") if lab != "Telefon" else None
            cy += 30
        cy += 6
        s.btn(x, cy, w, 52, "Buyurtma berish — 14 600 so‘m", "primary", 15)
        cy += 70
        cy += s.para(x, cy, "Buyurtma 24 soat saqlanadi. Narx buyurtma berilgach o‘zgarmaydi.", 12, w, 16, 400, K["ink2"])
        return cy - y
    dialog(s, bp, H, 520, draw)
    return s


def m9(bp):
    s, H = modal_frame(bp, "M9_Bildirishnomaga_ruxsat")

    def draw(s, x, y, w, measure=False):
        cy = y + 34
        s.circle(x + 30, cy, 30, K["soft"])
        s.ic("bell", x + 30, cy, 28, K["primary_d"])
        cy += 64
        cy += s.para(x, cy, "Buyurtma holatini o‘tkazib yubormang", 22, w - 20, 28, 800) + 6
        cy += s.para(x, cy, "Buyurtma tayyor bo‘lganda va kuryer yo‘lga chiqqanda xabar beramiz. Reklama yubormaymiz.", 14, w, 20, 400, K["ink2"]) + 22
        bw = (w - 12) / 2 if bp["name"] != "mobile" else w
        s.btn(x, cy, bw, 50, "Ruxsat berish", "primary", 15)
        if bp["name"] == "mobile":
            cy += 62
            s.btn(x, cy, w, 50, "Keyinroq", "outline", 15)
        else:
            s.btn(x + bw + 12, cy, bw, 50, "Keyinroq", "outline", 15)
        cy += 50
        return cy - y
    dialog(s, bp, H, 480, draw)
    return s


# ------------------------------------------------------------------ S40b Xato va ogohlantirish holatlari
def state_card(s, x, y, w, kind, title, text, buttons=(), extra=None, label=None):
    s.g("holat")
    s.rect(x, y, w, 0, K["white"])
    k = len(s.parts) - 1
    cy = y + 22
    if label:
        s.note(x + 20, cy, label)
        cy += 22
    col, bg, ic = {"danger": (K["danger"], K["danger_t"], "alert"), "info": (K["primary_d"], K["soft"], "alert"),
                   "cold": (K["primary_d"], K["soft"], "snow"), "net": (K["ink2"], K["neutral"], "wifi")}[kind]
    s.rect(x + 20, cy, w - 40, 0, bg)
    kb = len(s.parts) - 1
    iy = cy + 30
    s.ic(ic, x + 44, iy - 5, 20, col)
    iy += s.para(x + 66, iy, title, 15, w - 106, 20, 600) + 2
    iy += s.para(x + 66, iy, text, 13, w - 106, 18, 400, K["ink2"]) + 6
    s.parts[kb] = f'<rect x="{x + 20:.1f}" y="{cy:.1f}" width="{w - 40:.1f}" height="{iy - cy:.1f}" fill="{bg}" rx="16"/>'
    cy = iy + 16
    if extra:
        cy += extra(s, x + 20, cy, w - 40)
    if buttons:
        n = len(buttons)
        bw = (w - 40 - (n - 1) * 10) / n
        for i, (t, kd) in enumerate(buttons):
            s.btn(x + 20 + i * (bw + 10), cy, bw, 44, t, kd, 13)
        cy += 44
    cy += 22
    s.parts[k] = f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{cy - y:.1f}" fill="{K["white"]}" stroke="{K["line"]}" stroke-width="1.2" rx="22"/>'
    s.end()
    return cy - y


def s40b(bp):
    s = Svg(bp["W"], f"S40b_Xato_va_ogohlantirish_holatlari__{bp['key']}")
    M, CW, nm = bp["M"], bp["CW"], bp["name"]
    y = header(s, bp, quick=False)
    y = page_top(s, bp, y, ["Dizayn tizimi", "Holatlar"], "Xato va ogohlantirish holatlari")

    def otp(s, x, y, w):
        bw = min(56, (w - 36) / 4)
        for i, d in enumerate("1234"):
            s.rect(x + i * (bw + 12), y, bw, 60, K["white"], K["danger"], rx=14, sw=1.6)
            s.text(x + i * (bw + 12) + bw / 2, y + 38, d, 24, 600, K["ink"], "middle")
        return 76

    def analogs(s, x, y, w):
        s.text(x, y + 4, "Analoglar — shu filialda bor:", 13, 600, K["ink2"])
        n = 2 if w < 520 else 3
        xs, cw = cols(x, w, n, 10)
        for i, nm_ in enumerate(["Ibuprofen 200 mg, 20 ta", "Ibuprofen 400 mg, 10 ta", "Ibuprofen 200 mg, 12 ta"][:n]):
            s.rect(xs[i], y + 18, cw, 70, K["neutral"], rx=14)
            s.para(xs[i] + 12, y + 44, nm_, 13, cw - 24, 17, 500, None, 2)
        return 104

    def erx(s, x, y, w):
        s.input(x, y + 22, w, 48, "Retsept raqami", label="Elektron retsept raqami")
        s.rect(x, y + 22, w, 48, "none", K["danger"], rx=12, sw=1.6)
        s.text(x, y + 92, "Retseptli dori uchun retsept raqamini kiriting", 12, 500, K["danger"])
        return 108

    cards = [
        ("danger", "Kod noto‘g‘ri", "Kodni qayta tekshiring yoki yangisini oling.", (("Kodni qayta yuborish", "outline"),), otp, "Kirish: otp_invalid"),
        ("info", "Bu manzilga hozircha yetkaza olmaymiz", "Manzil yetkazish hududidan tashqarida. Buyurtmani eng yaqin filialdan olib ketishingiz mumkin.",
         (("Olib ketishga o‘tish", "primary"), ("Boshqa manzil", "outline")), None, "Rasmiylashtirish: delivery_out_of_zone"),
        ("danger", "Ibuprofen 400 mg yetarli emas", "Hech bir filialda savatdagi barcha dorilar birga yo‘q. Shu dorini analogga almashtiring yoki savatdan olib tashlang.",
         (("Savatdan olib tashlash", "outline"),), analogs, "Savat va rasmiylashtirish: insufficient_stock"),
        ("cold", "Insulin faqat filialdan olinadi", "Sovuq zanjir talab qilinadigan dorilar kuryer orqali yetkazilmaydi.",
         (("Olib ketishni tanlash", "primary"),), None, "Rasmiylashtirish: cold_chain_pickup_only"),
        ("danger", "Elektron retsept kerak", "Amoksitsillin retsept bilan beriladi.", (), erx, "To‘lov: erx_required"),
        ("danger", "Dori siz to‘lov qilayotganda tugab qoldi", "Savatni yangilang — narx va mavjudlik qayta hisoblanadi.",
         (("Savatni yangilash", "primary"),), None, "Buyurtma berish: insufficient_stock (band qilishda)"),
        ("net", "Aloqa uzildi", "Internet aloqasini tekshirib, qayta urinib ko‘ring. Buyurtma ikki marta yaratilmaydi.",
         (("Qayta urinish", "outline"),), None, "Har qanday so‘rov: tarmoq yoki internal_error"),
        ("info", "Buyurtmani endi bekor qilib bo‘lmaydi", "Filial yig‘ishni boshlagan. Savollar bo‘lsa, yordam xizmatiga yozing.",
         (("Yordam", "outline"),), None, "Bekor qilish: invalid_status_transition"),
    ]
    ncol = 2 if (wide(bp) or nm == "tablet") else 1
    xs, cw = cols(M, CW, ncol, 20 if ncol == 2 else 0)
    col_y = [y] * ncol
    for i, (kd, t, tx, bt, ex, lab) in enumerate(cards):
        c = col_y.index(min(col_y))
        col_y[c] += state_card(s, xs[c], col_y[c], cw, kd, t, tx, bt, ex, lab) + 18
    y = max(col_y) + 10
    s.h = footer(s, bp, y + 30)
    return s


SCREENS_C = dict(s21=s21, s21b=s21b, s21c=s21c, s22=s22, s22b=s22b, s22c=s22c, s23=s23, s24=s24, m7=m7, s25=s25, s26=s26,
                 s27=s27, s27b=s27b, s27c=s27c, s28=s28, s29=s29, m2=m2, m4=m4, m9=m9, s40b=s40b)
