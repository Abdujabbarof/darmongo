#!/usr/bin/env python3
"""ARB fayllarni yaratadi: matnlar saytdan (web/messages/{uz,ru}.json, «admin» va «meta»siz) + ilovaga xos (tool/app_strings.json).
Kalit: «branch.choose» → «branchChoose», «home.tab_hits» → «homeTabHits». Ishga tushirish: app/ ichida `python3 tool/gen_l10n.py`."""
import json, os, re, sys

APP = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WEB = os.path.join(APP, "..", "web", "messages")
SKIP = {"admin", "meta"}


def camel(parts):
    words = [w for p in parts for w in re.split(r"[_\-]", p) if w]
    return words[0][0].lower() + words[0][1:] + "".join(w[0].upper() + w[1:] for w in words[1:])


def flat(d, prefix=()):
    for k, v in d.items():
        if isinstance(v, dict):
            yield from flat(v, prefix + (k,))
        else:
            yield camel(prefix + (k,)), v


def placeholders(msg):
    return sorted(set(re.findall(r"\{(\w+)\}", msg)))


_PLURAL = re.compile(r"\{(\w+),\s*plural,")


def expand_hash(msg):
    """ICU plural ichidagi `#` → `{var}`: Flutter gen_l10n `#` ni songa almashtirmaydi (sayt next-intl almashtiradi)."""
    out, i = [], 0
    while i < len(msg):
        m = _PLURAL.match(msg, i)
        if not m:
            out.append(msg[i])
            i += 1
            continue
        depth, j = 0, i
        while j < len(msg):
            depth += {"{": 1, "}": -1}.get(msg[j], 0)
            if depth == 0:
                break
            j += 1
        out.append(msg[i : j + 1].replace("#", "{" + m.group(1) + "}"))
        i = j + 1
    return "".join(out)


def plural_vars(lang="ru"):
    """Rus tilida plural ishlatilgan o‘zgaruvchilar — shablonda int bo‘lishi shart."""
    src = json.load(open(os.path.join(WEB, f"{lang}.json"), encoding="utf-8"))
    res = {}
    for ns, body in src.items():
        if ns in SKIP:
            continue
        for key, msg in flat(body, (ns,)):
            res[key] = set(re.findall(r"\{(\w+),\s*plural", msg))
    return res


def build(lang, idx):
    src = json.load(open(os.path.join(WEB, f"{lang}.json"), encoding="utf-8"))
    out = {"@@locale": lang}
    seen = {}
    for ns, body in src.items():
        if ns in SKIP:
            continue
        for key, msg in flat(body, (ns,)):
            if key in seen and seen[key] != msg:
                sys.exit(f"kalit to‘qnashuvi: {key}")
            seen[key] = msg
            out[key] = expand_hash(msg)
    extra = json.load(open(os.path.join(APP, "tool", "app_strings.json"), encoding="utf-8"))
    for key, pair in extra.items():
        if key.startswith("_"):
            continue
        if key in out:
            sys.exit(f"ilova kaliti saytnikiga to‘g‘ri keldi: {key}")
        out[key] = pair[idx]
    if lang == "uz":
        plur = plural_vars()
        for key in [k for k in out if not k.startswith("@")]:
            ph = placeholders(out[key])
            if ph:
                out["@" + key] = {"placeholders": {p: {"type": "int" if p in plur.get(key, ()) else "Object"} for p in ph}}
    return out


for i, lang in enumerate(("uz", "ru")):
    data = build(lang, i)
    path = os.path.join(APP, "lib", "l10n", f"app_{lang}.arb")
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        f.write("\n")
    print(path, len([k for k in data if not k.startswith("@")]))
