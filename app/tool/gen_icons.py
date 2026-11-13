#!/usr/bin/env python3
"""Ikonkalar saytdan (web/components/ui/Icon.tsx) — lib/core/widgets/icon_paths.dart. Ishga tushirish: app/ ichida `python3 tool/gen_icons.py`."""
import os, re

APP = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
src = open(os.path.join(APP, "..", "web", "components", "ui", "Icon.tsx"), encoding="utf-8").read()
body = src[src.index("const PATHS") : src.index("\n};")]
ATTR = {"fontFamily": "font-family", "fontSize": "font-size", "fontWeight": "font-weight", "textAnchor": "text-anchor",
        "strokeWidth": "stroke-width", "strokeLinecap": "stroke-linecap", "strokeLinejoin": "stroke-linejoin"}
entries = re.findall(r'^  "?([a-z-]+)"?:\s*(.*?),\n(?=  "?[a-z-]+"?:|$)', body + "\n", re.S | re.M)
out = ["// Avtomatik yaratilgan: tool/gen_icons.py (manba — web/components/ui/Icon.tsx). Qo‘lda o‘zgartirmang.", "", "const Map<String, String> iconPaths = {"]
for name, jsx in entries:
    jsx = jsx.strip()
    if jsx.startswith("("):
        jsx = jsx[1:-1].strip()
    jsx = jsx.replace("<>", "").replace("</>", "")
    jsx = re.sub(r"\{([\d.]+)\}", r'"\1"', jsx)
    for a, b in ATTR.items():
        jsx = jsx.replace(a + "=", b + "=")
    jsx = re.sub(r"\s+", " ", jsx).strip().replace("currentColor", "#000000")
    # «Rx» matni: flutter_svg `inherit` ni bilmaydi — ilova shrifti; teg ichidagi bo‘shliqlar olib tashlanadi
    jsx = jsx.replace('font-family="inherit"', 'font-family="Outfit"')
    jsx = re.sub(r">\s+([^<\s][^<]*?)\s+<", r">\1<", jsx)
    out.append(f"  '{name}': r'''{jsx}''',")
out.append("};")
open(os.path.join(APP, "lib", "core", "widgets", "icon_paths.dart"), "w", encoding="utf-8").write("\n".join(out) + "\n")
print(len(entries), "ta ikonka")
