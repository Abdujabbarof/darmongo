# Mobil ilova (Flutter) uchun qo'shimcha ekranlar — faqat ilovaga xos qismlar (390 px).
# Qolgan ekranlar saytning mobil (4_Mobil_390) freymlari bilan bir xil: header/footer o'rniga ilova qobig'i.
from core import *
from layout import branch_band, QUICK

BP = BPS["mobile"]
W, M, CW = BP["W"], BP["M"], BP["CW"]
VH = 844  # iPhone 14/15 balandligi (namuna)


def status_bar(s, dark=False):
    """Telefonning holat qatori (vaqt, batareya) — xavfsiz hudud 47 px."""
    c = K["white"] if dark else K["ink"]
    s.g("holat-qatori")
    s.text(M + 16, 31, "9:41", 15, 600, c)
    s.rect(W - M - 40, 20, 26, 13, "none", c, rx=4, sw=1.4)
    s.rect(W - M - 38, 22, 18, 9, c, rx=2)
    s.end()
    return 47


def app_bar_home(s, y, unread=3):
    s.g("ilova-paneli")
    s.rect(0, y, W, 52, K["white"])
    s.logo(M, y + 26, 22)
    s.ic("bell", W - M - 14, y + 26, 22, K["ink"])
    if unread:
        s.circle(W - M - 6, y + 16, 8, K["primary"])
        s.text(W - M - 6, y + 20, str(unread), 10, 700, K["ink"], "middle")
    s.end()
    return y + 52


def app_bar_inner(s, y, title, actions=()):
    s.g("ilova-paneli")
    s.rect(0, y, W, 52, K["white"])
    s.ic("chev-l", M + 10, y + 26, 22, K["ink"])
    s.text(W / 2, y + 32, title, 17, 600, K["ink"], "middle")
    x = W - M - 12
    for ic in actions:
        s.ic(ic, x, y + 26, 22, K["ink"])
        x -= 40
    s.line(0, y + 52, W, y + 52, K["line"], 1, "butt")
    s.end()
    return y + 52


def tab_bar(s, y, active=0, cart=2):
    """Pastki tablar + iPhone uy chizig'i uchun 34 px xavfsiz hudud."""
    s.g("pastki-tablar")
    s.rect(0, y, W, 60 + 34, K["white"], K["line"])
    items = [("mark", "Bosh sahifa"), ("grid", "Katalog"), ("cart", "Savat"), ("heart", "Sevimlilar"), ("user", "Profil")]
    cw = W / 5
    for i, (ic, t) in enumerate(items):
        cx = cw * i + cw / 2
        col = K["primary_d"] if i == active else K["ink2"]
        s.ic(ic, cx, y + 22, 20, col)
        s.text(cx, y + 48, t, 11, 600 if i == active else 400, col, "middle")
        if ic == "cart" and cart:
            s.circle(cx + 12, y + 12, 8, K["primary"])
            s.text(cx + 12, y + 16, str(cart), 10, 700, K["ink"], "middle")
    s.rect(W / 2 - 67, y + 60 + 20, 134, 5, K["ink"], rx=2.5)
    s.end()
    return y + 94


def frame(name, h=VH):
    s = Svg(W, f"{name}__App_390")
    s.h = h
    return s


def i01():
    s = frame("I01_Ochilish_ekrani")
    status_bar(s)
    s.logo((W - 250) / 2, VH / 2 - 20, 30)
    s.rect(W / 2 - 60, VH / 2 + 40, 120, 4, K["line"], rx=2)
    s.rect(W / 2 - 60, VH / 2 + 40, 48, 4, K["primary"], rx=2)
    s.note(W / 2, VH - 60, "Ochilishda: til (qurilma tili: uz yoki ru), sozlamalar va token tekshiriladi", "middle")
    return s


def i02():
    s = frame("I02_Bosh_sahifa_qobigi", 1180)
    y = status_bar(s)
    y = app_bar_home(s, y)
    y = branch_band(s, BP, y, 36)
    y += 10
    s.rect(M, y, CW, 44, K["neutral"], rx=22)
    s.ic("search", M + 22, y + 22, 18, K["ink2"])
    s.text(M + 42, y + 27, "Dori yoki modda nomi", 14, 400, K["ink3"])
    y += 58
    x = M
    for t in ["Chegirmalar", "Bepul yetkazish", "Shamollash va gripp", "Allergiya"]:
        x += s.chip(x, y, t) + 8
    y += 50
    s.img(M, y, CW, 170, rx=18, label="Aksiya banneri, 1 / 3", blister=True)
    s.dots(W / 2, y + 186, 3, 0)
    y += 212
    y = section_head(s, BP, y, "Maxsus toifalar", "Barchasi")
    x = M
    for i, t in enumerate(["Xitlar", "Narxi tushdi", "Yangi", "Kun mahsuloti"]):
        x += s.chip(x, y, t, i == 0) + 8
    y += 50
    y += pgrid(s, BP, M, y, CW, 2, [P[0], P[1]]) + 18
    s.note(M, y, "Davomi — S01 mobil freymi bilan bir xil; sayt footeri ilovada yo‘q")
    y += 16
    s.note(M, y, "Pastga tortilsa — sahifa yangilanadi")
    tab_bar(s, s.h - 94, 0)
    return s


def i03():
    s = frame("I03_Ichki_sahifa_qobigi", 900)
    y = status_bar(s)
    y = app_bar_inner(s, y, "Mahsulot", ("heart",))
    y += 16
    s.img(M, y, CW, 280, rx=24)
    s.dots(W / 2, y + 298, 4, 0)
    y += 330
    y += s.para(M, y, "Omeprazol 20 mg, 30 ta kapsula", 22, CW, 28, 800) + 6
    bx = M
    bx += s.badge(bx, y - 6, "Retseptsiz", "soft", 12) + 8
    s.badge(bx, y - 6, "Blister bilan sotiladi", "info", 12)
    y += 44
    s.seg(M, y, CW, ["Qadoq — 30 ta", "Blister — 10 ta"], 1, 44, 13)
    y += 62
    s.para(M, y, "Davomi — S13 mobil freymi bilan bir xil. Orqaga: tugma yoki chapdan o‘ngga surish", 11, CW, 15, 400, K["ink3"])
    yb = s.h - 80 - 34
    s.g("qotirilgan-panel")
    s.rect(0, yb, W, 80 + 34, K["white"], K["line"])
    s.text(M, yb + 34, "7 300 so‘m", 18, 700)
    s.text(M, yb + 56, "1 blister, 2 dona", 12, 400, K["ink2"])
    s.btn(M + CW - 186, yb + 16, 186, 48, "Savatga", "primary", 15)
    s.rect(W / 2 - 67, yb + 100, 134, 5, K["ink"], rx=2.5)
    s.end()
    s.note(M, yb - 12, "Amal paneli bor sahifalarda pastki tablar ko‘rinmaydi")
    return s


def menu_rows(s, y, rows):
    for ic, t, val, danger in rows:
        col = K["danger"] if danger else K["ink"]
        s.ic(ic, M + 14, y + 26, 18, K["danger"] if danger else K["ink2"])
        s.text(M + 40, y + 31, t, 15, 400, col)
        if val and val.isdigit():
            s.circle(M + CW - 44, y + 26, 11, K["primary"])
            s.text(M + CW - 44, y + 30, val, 11, 600, K["ink"], "middle")
        elif val:
            s.text(M + CW - 28, y + 31, val, 13, 400, K["ink3"], "end")
        if not danger:
            s.ic("chev-r", M + CW - 10, y + 26, 14, K["ink3"])
        s.line(M, y + 52, M + CW, y + 52, K["line"], 1, "butt")
        y += 52
    return y


def i04():
    s = frame("I04_Profil", 1130)
    y = status_bar(s)
    s.text(M, y + 34, "Profil", 24, 800)
    s.ic("bell", W - M - 14, y + 26, 22, K["ink"])
    s.circle(W - M - 6, y + 16, 8, K["primary"])
    s.text(W - M - 6, y + 20, "3", 10, 700, K["ink"], "middle")
    y += 60
    s.rect(M, y, CW, 84, K["neutral"], rx=22)
    s.circle(M + 44, y + 42, 24, K["soft"])
    s.text(M + 44, y + 49, "U", 18, 600, K["primary_d"], "middle")
    s.text(M + 80, y + 38, "Umar", 17, 600)
    s.text(M + 80, y + 60, "+998 90 123-45-67", 13, 400, K["ink2"])
    s.ic("edit", M + CW - 30, y + 42, 18, K["ink2"])
    y += 100
    y = menu_rows(s, y, [("box", "Buyurtmalarim", "2", False), ("pin", "Manzillarim", None, False), ("rx", "Retseptlarim", "1", False),
                         ("doc", "Elektron cheklar", None, False), ("bell", "Bildirishnomalar", "3", False), ("gear", "Sozlamalar", None, False)])
    y += 26
    s.text(M, y, "Yordam", 13, 600, K["ink3"])
    y += 8
    y = menu_rows(s, y, [("pin", "Dorixonalar", None, False), ("doc", "Yordam va hujjatlar", None, False),
                         ("edit", "Biz bilan bog‘lanish", None, False), ("phone", "+998 71 200-00-00", "24/7", False),
                         ("grid", "Til", "O‘zbekcha", False), ("logout", "Chiqish", None, True)])
    y += 26
    s.text(W / 2, y, "DarmonGo, versiya 1.0.0", 12, 400, K["ink3"], "middle")
    tab_bar(s, s.h - 94, 4)
    return s


def i04b():
    s = frame("I04b_Profil_mehmon", VH)
    y = status_bar(s)
    s.text(M, y + 34, "Profil", 24, 800)
    y += 60
    s.rect(M, y, CW, 190, "url(#grad-banner)", rx=24)
    s.para(M + 22, y + 44, "Kirish yoki ro‘yxatdan o‘tish", 20, CW - 44, 26, 800)
    s.para(M + 22, y + 84, "Buyurtmalar, manzillar va retseptlar bir joyda.", 14, CW - 44, 20, 400)
    s.btn(M + 22, y + 124, CW - 44, 46, "Kirish", "dark", 15)
    y += 216
    s.text(M, y, "Yordam", 13, 600, K["ink3"])
    y += 8
    y = menu_rows(s, y, [("pin", "Dorixonalar", None, False), ("doc", "Yordam va hujjatlar", None, False),
                         ("edit", "Biz bilan bog‘lanish", None, False), ("phone", "+998 71 200-00-00", "24/7", False),
                         ("grid", "Til", "O‘zbekcha", False)])
    s.para(M, y + 24, "Savat va sevimlilar tabi mehmonda: savat ishlaydi, sevimlilar — kirishni so‘raydi", 11, CW, 15, 400, K["ink3"])
    tab_bar(s, s.h - 94, 4, cart=0)
    return s


def i05():
    s = frame("I05_Yordam_va_hujjatlar", 960)
    y = status_bar(s)
    y = app_bar_inner(s, y, "Yordam va hujjatlar")
    groups = [("Yordam", ["Qanday buyurtma berish", "To‘lov va band qilish", "Yetkazib berish", "Qaytarish va almashtirish", "Savol-javob"]),
              ("Hujjatlar", ["Ommaviy oferta", "Maxfiylik siyosati", "Shaxsiy ma’lumotlarga rozilik", "Reklama roziligi", "Litsenziya", "Masofadan savdo ruxsati"]),
              ("Kompaniya", ["Biz haqimizda", "Sifat kafolati"])]
    y += 24
    for g, items in groups:
        s.text(M, y, g, 13, 600, K["ink3"])
        y += 8
        for it in items:
            s.text(M, y + 31, it, 15, 400)
            s.ic("chev-r", M + CW - 10, y + 26, 14, K["ink3"])
            s.line(M, y + 52, M + CW, y + 52, K["line"], 1, "butt")
            y += 52
        y += 26
    s.para(M, y, "Ro‘yxat GET /pages dan; sahifa — S37 mobil mazmuni (footer va chap menyusiz)", 11, CW, 15, 400, K["ink3"])
    return s


def full_state(name, icon, title, text, button, note, kind="outline", logo=False):
    s = frame(name)
    status_bar(s)
    cy = VH / 2 - 120
    if logo:
        s.logo(W / 2 - 34, cy + 36, 36, mark_only=True)
    else:
        s.circle(W / 2, cy + 36, 44, K["soft"])
        s.ic(icon, W / 2, cy + 36, 38, K["primary_d"])
    cy += 120
    s.text(W / 2, cy, title, 22, 800, K["ink"], "middle")
    cy += 14
    for ln in wrap(text, 15, CW - 40):
        cy += 22
        s.text(W / 2, cy, ln, 15, 400, K["ink2"], "middle")
    cy += 36
    s.btn(M + 40, cy, CW - 80, 50, button, kind, 15)
    s.note(W / 2, VH - 60, note, "middle")
    return s


def i06():
    return full_state("I06_Internet_yoq", "wifi", "Internet aloqasi yo‘q", "Aloqani tekshirib, qayta urinib ko‘ring. Savatdagi mahsulotlar saqlanib turadi.",
                      "Qayta urinish", "Ish paytida aloqa uzilsa — tepada ingichka «Aloqa uzildi» xabari")


def i07():
    return full_state("I07_Ilovani_yangilang", "", "Ilovani yangilang", "Yangi versiyada xatolar tuzatilgan. Davom etish uchun ilovani yangilang.",
                      "Yangilash", "Backend: eng kichik ruxsat etilgan versiya (BE-38) — keyingi bosqichda", "primary", logo=True)


def i08():
    s = frame("I08_Joylashuv_ruxsati_yoq")
    status_bar(s)
    for i in range(5):
        s.rect(M, 90 + i * 120, CW, 96, K["neutral"], rx=18)
    s.rect(0, 0, W, VH, K["ink"], op=0.45)
    y = 250
    s.rect(0, y, W, VH - y, K["white"], rx=24)
    s.rect(W / 2 - 22, y + 10, 44, 5, K["line2"], rx=2.5)
    x, w = M + 4, CW - 8
    cy = y + 54
    s.text(x, cy, "Buyurtmani qayerdan olasiz?", 22, 800)
    cy += 22
    s.seg(x, cy, w, ["Olib ketish", "Yetkazib berish"], 0, 44)
    cy += 62
    s.rect(x, cy, w, 0, K["soft"])
    k = len(s.parts) - 1
    iy = cy + 30
    s.ic("locate", x + 24, iy - 5, 18, K["primary_d"])
    iy += s.para(x + 46, iy, "Joylashuvga ruxsat berilmagan", 15, w - 60, 20, 600) + 2
    iy += s.para(x + 46, iy, "Eng yaqin filialni topish uchun ruxsat bering yoki filialni ro‘yxatdan tanlang.", 13, w - 60, 18, 400, K["ink2"]) + 10
    s.btn(x + 46, iy, 190, 40, "Sozlamalarni ochish", "outline", 13)
    iy += 56
    s.parts[k] = f'<rect x="{x:.1f}" y="{cy:.1f}" width="{w:.1f}" height="{iy - cy:.1f}" fill="{K["soft"]}" rx="16"/>'
    cy = iy + 16
    for i, (n, a, d) in enumerate((("DarmonGo Yunusobod", "Yunusobod tumani, Amir Temur ko‘chasi, 108", ""), ("DarmonGo Minor", "Mirzo Ulug‘bek tumani, Minor massivi, 21", ""))):
        s.radio(x + 12, cy + 26, i == 0)
        s.text(x + 34, cy + 24, n, 15, 600)
        s.para(x + 34, cy + 44, a, 12, w - 60, 16, 400, K["ink2"], 1)
        s.line(x, cy + 60, x + w, cy + 60, K["line"], 1, "butt")
        cy += 62
    s.btn(x, VH - 34 - 66, w, 50, "Tanlash", "primary", 15)
    s.rect(W / 2 - 67, VH - 14, 134, 5, K["ink"], rx=2.5)
    return s


APP = dict(i01=i01, i02=i02, i03=i03, i04=i04, i04b=i04b, i05=i05, i06=i06, i07=i07, i08=i08)
