# 2B to'plam: ma'lumotnomalar (rigla.ru: /letter, /brands, /mans, /forms, /mnn).
from core import *
from layout import *
from screens_a import page_top, listing
from screens_b import end_page

LETTERS = list("ABCDEFGHIJKLMNOPQRSTUVWXYZ")


def alphabet(s, bp, y, active="P"):
    M, CW = bp["M"], bp["CW"]
    s.g("alifbo")
    per = int((CW + 6) // 42)
    for i, l in enumerate(LETTERS):
        lx, ly = M + (i % per) * 42, y + (i // per) * 42
        on = l == active
        s.rect(lx, ly, 36, 36, K["ink"] if on else K["neutral"], rx=10)
        s.text(lx + 18, ly + 24, l, 14, 600, K["white"] if on else K["ink"], "middle")
    s.end()
    return ((len(LETTERS) - 1) // per + 1) * 42 + 12


def dir_page(bp, name, crumbs, title, count, body, search_ph=None, letters=True):
    s = Svg(bp["W"], f"{name}__{bp['key']}")
    M, CW, nm = bp["M"], bp["CW"], bp["name"]
    y = header(s, bp)
    y = page_top(s, bp, y, crumbs, title, count)
    if search_ph:
        s.input(M, y, CW if nm == "mobile" else min(CW, 480), 46, search_ph, icon="search")
        y += 66
    if letters:
        y += alphabet(s, bp, y) + 12
    y = body(s, bp, y)
    return end_page(s, bp, y + 10, 1)


def name_columns(s, bp, y, groups):
    """Nomlar ro'yxati ustunlarda: groups = [(sarlavha, [(nom, son)])]."""
    M, CW, nm = bp["M"], bp["CW"], bp["name"]
    ncol = dict(desktop=4, laptop=3, tablet=2, mobile=1)[nm]
    xs, cw = cols(M, CW, ncol, 28)
    flat = []
    for g, items in groups:
        if len(groups) > 1:  # bitta guruhda sarlavha takrorlanmaydi
            flat.append(("head", g, None))
        flat += [("item", n, c) for n, c in items]
    per = -(-len(flat) // ncol)
    max_y = y
    for c in range(ncol):
        cy = y
        for kind, t, cnt in flat[c * per:(c + 1) * per]:
            if kind == "head":
                cy += 8
                s.text(xs[c], cy + 16, t, 15, 600, K["ink"])
                cy += 30
            else:
                s.para(xs[c], cy + 16, t, 14, cw - 50, 18, 400, K["primary_d"], 1)
                if cnt is not None:
                    s.text(xs[c] + cw, cy + 16, str(cnt), 13, 400, K["ink3"], "end")
                cy += 30
        max_y = max(max_y, cy)
    return max_y + 20


# ------------------------------------------------------------------ S05 Alifbo harfi
P_DRUGS = ["Pankreatin 25 ED, 60 ta tabletka", "Pantoprazol 40 mg, 28 ta tabletka", "Papaverin 40 mg, 10 ta tabletka",
           "Paratsetamol 200 mg, 10 ta tabletka", "Paratsetamol 500 mg, 10 ta tabletka", "Paratsetamol sirop, 100 ml",
           "Paratsetamol sham, 10 dona", "Pentoksifillin 400 mg, 20 ta tabletka", "Pikosulfat tomchilari, 15 ml",
           "Pirantel 250 mg, 3 ta tabletka", "Piratsetam 400 mg, 60 ta kapsula", "Piroksikam gel, 30 g",
           "Zubturum siropi, 125 ml", "Polivitaminlar, 30 ta tabletka", "Povidon-yod eritmasi, 100 ml",
           "Prednizolon 5 mg, 100 ta tabletka", "Pregabalin 75 mg, 14 ta kapsula", "Progesteron 100 mg, 30 ta kapsula",
           "Propranolol 40 mg, 50 ta tabletka", "Prokain 0,5%, 10 ta ampula", "Psilium kukuni, 200 g",
           "Kaliy va magniy aspartat, 50 ta tabletka", "Pastilkalar, tomoq uchun, 24 dona", "Plastir, bakteritsid, 10 dona"]


def s05(bp):
    def body(s, bp, y):
        s.text(bp["M"], y + 6, "«P» harfi bilan boshlanadigan dorilar va tovarlar", 15, 400, K["ink2"])
        y += 26
        groups = [("Pa", [(n, None) for n in P_DRUGS[:8]]), ("Pi", [(n, None) for n in P_DRUGS[8:13]]),
                  ("Po", [(n, None) for n in P_DRUGS[13:15]]), ("Pr", [(n, None) for n in P_DRUGS[15:21]]),
                  ("Boshqalar", [(n, None) for n in P_DRUGS[21:]])]
        y = name_columns(s, bp, y, groups)
        s.btn(bp["M"], y, min(bp["CW"], 300), 46, "Yana 120 ta nom", "outline")
        return y + 46
    return dir_page(bp, "S05_Alifbo_harfi", ["Bosh sahifa", "Dorilar alifbo bo‘yicha", "P"], "Dorilar: «P» harfi", "144 ta nom", body)


# ------------------------------------------------------------------ S06 Brendlar, S07 Brend sahifasi
def s06(bp):
    def body(s, bp, y):
        M, CW, nm = bp["M"], bp["CW"], bp["name"]
        y = section_head(s, bp, y + 10, "Mashhur brendlar")
        y += 18
        n = dict(desktop=6, laptop=5, tablet=3, mobile=2)[nm]
        xs, cw = cols(M, CW, n, 16 if nm != "mobile" else 10)
        for i in range(n * 2):
            bx, by = xs[i % n], y + (i // n) * 134
            s.rect(bx, by, cw, 120, K["neutral"], rx=20)
            s.rect(bx + cw / 2 - 40, by + 18, 80, 44, K["white"], rx=12)
            s.text(bx + cw / 2, by + 45, "Logotip", 11, 400, K["ink3"], "middle")
            s.text(bx + cw / 2, by + 86, f"Brend {i + 1}", 14, 600, K["ink"], "middle")
            s.text(bx + cw / 2, by + 106, f"{(i * 7) % 40 + 6} ta mahsulot", 12, 400, K["ink3"], "middle")
        y += 2 * 134 + 30
        y = section_head(s, bp, y, "Barcha brendlar", None, "«P» harfi")
        y += 18
        y += alphabet(s, bp, y) + 6
        groups = [("P", [(f"Brend P{i + 1}", (i * 5) % 30 + 2) for i in range(18)])]
        return name_columns(s, bp, y, groups)
    return dir_page(bp, "S06_Brendlar", ["Bosh sahifa", "Brendlar"], "Brendlar", "620 ta brend", body, "Brend nomi", letters=False)


def s07(bp):
    items = [P[4], dict(P[4], name="Vitamin C 1000 mg, 20 ta tabletka", price="58 000 so‘m", badge=None),
             dict(P[4], name="Magniy B6, 50 ta tabletka", price="74 500 so‘m", badge=None),
             dict(P[4], name="Omega-3, 60 ta kapsula", price="119 000 so‘m", badge=("Yangi", "dark")),
             dict(P[4], name="Rux va selen, 30 ta tabletka", price="46 800 so‘m", badge=None),
             dict(P[4], name="Kalsiy D3, 60 ta tabletka", price="66 300 so‘m", old="72 000 so‘m", badge=("−8%", "sale"))]
    items = (items * 2)[:12]
    return listing(bp, "S07_Brend_sahifasi", ["Bosh sahifa", "Brendlar", "Brend 1"], "Brend 1", "48 ta mahsulot", items,
                   ["Vitaminlar", "Minerallar", "Bolalar uchun", "Ayollar uchun", "Brend liniyasi 1", "Brend liniyasi 2"],
                   inn_card=("Brend 1 — Germaniya", "Brend haqida qisqacha: vitaminlar va parhez qo‘shimchalari. DarmonGo’da 48 ta mahsulot"))


# ------------------------------------------------------------------ S08 Ishlab chiqaruvchilar, S09 sahifa
def s08(bp):
    def body(s, bp, y):
        countries = ["O‘zbekiston", "Hindiston", "Germaniya", "Turkiya", "Rossiya", "Xitoy"]
        x = bp["M"]
        for i, t in enumerate(["Barcha mamlakatlar"] + countries[:4 if bp["name"] != "mobile" else 1]):
            x += s.chip(x, y, t, i == 0) + 8
        y += 56
        groups = [("P", [(f"Ishlab chiqaruvchi P{i + 1}, {countries[i % 6]}", (i * 11) % 90 + 3) for i in range(24)])]
        return name_columns(s, bp, y, groups)
    return dir_page(bp, "S08_Ishlab_chiqaruvchilar", ["Bosh sahifa", "Ishlab chiqaruvchilar"], "Ishlab chiqaruvchilar", "1 140 ta", body, "Ishlab chiqaruvchi nomi")


def s09(bp):
    items = [P[0], P[6], P[2], P[5], P[8], P[1], P[7], P[3], P[0], P[6], P[2], P[5]]
    return listing(bp, "S09_Ishlab_chiqaruvchi_sahifasi", ["Bosh sahifa", "Ishlab chiqaruvchilar", "O‘zbekfarm"], "O‘zbekfarm", "96 ta mahsulot", items,
                   ["Og‘riq qoldiruvchi", "Shamollash", "Hazm qilish", "Vitaminlar", "Bolalar uchun"],
                   inn_card=("O‘zbekfarm — O‘zbekiston", "Mahalliy ishlab chiqaruvchi. Mahsulotlar sertifikatlangan; DarmonGo’da 96 ta nom"))


# ------------------------------------------------------------------ S10 Dori shakllari
FORMS = [("Tabletka", 1840), ("Kapsula", 620), ("Sirop", 310), ("Suspenziya", 95), ("Malham", 240), ("Gel", 180),
         ("Sprey", 210), ("Tomchi", 260), ("Ampula", 330), ("Sham", 120), ("Kukun", 150), ("Plastir", 70)]


def s10(bp):
    def body(s, bp, y):
        M, CW, nm = bp["M"], bp["CW"], bp["name"]
        n = dict(desktop=6, laptop=4, tablet=3, mobile=2)[nm]
        xs, cw = cols(M, CW, n, 16 if nm != "mobile" else 10)
        for i, (t, c) in enumerate(FORMS):
            bx, by = xs[i % n], y + (i // n) * 150
            s.rect(bx, by, cw, 136, K["neutral"], rx=22)
            s.circle(bx + 40, by + 44, 24, K["white"])
            s.ic("blister" if t in ("Tabletka", "Kapsula") else "box", bx + 40, by + 44, 22, K["primary_d"])
            s.text(bx + 18, by + 98, t, 16, 600)
            s.text(bx + 18, by + 120, f"{c} ta mahsulot", 12, 400, K["ink3"])
        return y + ((len(FORMS) - 1) // n + 1) * 150
    return dir_page(bp, "S10_Dori_shakllari", ["Bosh sahifa", "Dori shakllari"], "Dori shakllari", "12 ta shakl", body, letters=False)


# ------------------------------------------------------------------ S11 Ta'sir qiluvchi moddalar, S12 modda sahifasi
INN = [("Pankreatin", 9), ("Pantoprazol", 7), ("Papaverin", 4), ("Paratsetamol", 18), ("Pentoksifillin", 5), ("Pirantel", 3),
       ("Piratsetam", 6), ("Piroksikam", 3), ("Povidon-yod", 4), ("Prednizolon", 5), ("Pregabalin", 4), ("Progesteron", 3),
       ("Propranolol", 3), ("Prokain", 2), ("Psilium", 2), ("Platifillin", 2)]


def s11(bp):
    def body(s, bp, y):
        s.para(bp["M"], y + 6, "Bir xil ta’sir qiluvchi moddali dorilar — analoglar. Moddani tanlab, narxlarni solishtiring.", 14, min(bp["CW"], 760), 20, 400, K["ink2"])
        y += 40
        return name_columns(s, bp, y, [("P", INN)])
    return dir_page(bp, "S11_Tasir_qiluvchi_moddalar", ["Bosh sahifa", "Ta’sir qiluvchi moddalar"], "Ta’sir qiluvchi moddalar", "1 900 ta modda", body, "Modda nomi, masalan omeprazol")


def s12(bp):
    base = dict(P[5])
    items = [dict(base, name="Omeprazol 10 mg, 10 ta kapsula", price="6 800 so‘m", sub=None),
             dict(base, name="Omeprazol 20 mg, 14 ta kapsula", price="11 900 so‘m", sub="Blister: 6 100 so‘m"),
             dict(base), dict(base, name="Omeprazol 20 mg, 30 ta kapsula (Germaniya)", price="26 900 so‘m", sub=None),
             dict(base, name="Omeprazol 40 mg, 28 ta kapsula", price="38 400 so‘m", sub=None),
             dict(base, name="Omeprazol 20 mg, 30 ta kapsula (Hindiston)", price="44 300 so‘m", sub=None, old="49 000 so‘m", badge=("−10%", "sale"))]
    items = (items * 2)[:12]
    return listing(bp, "S12_Modda_sahifasi", ["Bosh sahifa", "Ta’sir qiluvchi moddalar", "Omeprazol"], "Omeprazol", "18 ta dori, arzonidan qimmatiga", items,
                   ["Kapsula", "Tabletka", "Kukun", "10 mg", "20 mg", "40 mg"],
                   sort="Avval arzonlari", inn_card=("Omeprazol — proton pompasi ingibitori", "Oshqozon kislotaliligini kamaytiradi. Analoglar narx bo‘yicha saralangan; tanlashdan oldin shifokor bilan maslahatlashing"))


SCREENS_D = dict(s05=s05, s06=s06, s07=s07, s08=s08, s09=s09, s10=s10, s11=s11, s12=s12)
