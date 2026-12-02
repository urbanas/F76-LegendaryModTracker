"""Generate the name alias table (weapon/armor slot name -> crafted legendary mod name).

Some translations (e.g. Chinese) name the legendary effect on the item (OMOD) differently
from the crafted legendary mod item (LegendaryShard MISC) the Tinkerer's workbench lists.
Pairs come from the crafting recipes (COBJ: CNAM = OMOD, FVPA contains the shard).

  py tools\gen_aliases.py [game dir]   -> rewrites the LMK-ALIASES block in both .as files
"""
import os, re, struct, sys, zlib
sys.path.insert(0, os.path.dirname(__file__))
import esmlite

GAME = sys.argv[1] if len(sys.argv) > 1 else r"E:\SteamLibrary\steamapps\common\Fallout76"
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LANGS = ["en", "de", "es", "esmx", "fr", "it", "ja", "ko", "pl", "ptbr", "ru", "zhhans", "zhhant"]
STARS = (chr(172), chr(9733))
TARGETS = [os.path.join(ROOT, "src", "examinemenu", "scripts", "ExamineMenu.as"),
           os.path.join(ROOT, "src", "securetrade", "scripts", "ItemListEntry.as")]


def localization():
    """{lang: {id: text}} read straight from SeventySix - Localization.ba2."""
    path = os.path.join(GAME, "Data", "SeventySix - Localization.ba2")
    f = open(path, "rb")
    magic, ver, typ, n, nameoff = struct.unpack("<4sI4sIQ", f.read(24))
    recs = [struct.unpack("<IIIIQIII", f.read(36)) for _ in range(n)]
    f.seek(nameoff)
    names = []
    for _ in range(n):
        l, = struct.unpack("<H", f.read(2))
        names.append(f.read(l).decode("latin1").replace("\\", "/").lower())
    out = {}
    for r, nm in zip(recs, names):
        m = re.fullmatch(r"strings/seventysix_(\w+)\.strings", nm)
        if not m or m.group(1) not in LANGS:
            continue
        f.seek(r[4])
        data = f.read(r[5] or r[6])
        if r[5]:
            data = zlib.decompress(data)
        out[m.group(1)] = esmlite.strings(data)
    return out


def junk(c):
    c = ord(c)
    return (c <= 47 or 58 <= c <= 64 or 91 <= c <= 96 or 123 <= c <= 191
            or 8192 <= c <= 11263 or 55296 <= c <= 63743 or 65024 <= c <= 65039)


def key(s):
    """Name part of ExamineMenu.lmkKey (stars, [tags] and edge symbols removed)."""
    s = s.replace('"', "").replace("\\", "").replace("|", "")
    pos = [i for i, c in enumerate(s) if c in STARS]
    if pos:
        r = s[pos[-1] + 1:]
        if not re.sub(r"[\s\[\]{}<>()]", "", r):
            r = s[:pos[0]]
        s = r
    for c in STARS:
        s = s.replace(c, " ")
    s = re.sub(r"\[[^\]]*\]|\{[^}]*\}|<[^>]*>", " ", s)
    a, b = 0, len(s)
    while a < b and junk(s[a]):
        a += 1
    while b > a and junk(s[b - 1]):
        b -= 1
    return re.sub(r"\s+", " ", s[a:b])


def main():
    full, edid, typ, cobj = {}, {}, {}, []
    esm = os.path.join(GAME, "Data", "SeventySix.esm")
    for t, fid, s in esmlite.records(esm, ["MISC", "OMOD", "COBJ"]):
        if t == "COBJ":
            if "CNAM" in s and "FVPA" in s:
                cobj.append((struct.unpack("<I", s["CNAM"][0][:4])[0], s["FVPA"][0]))
            continue
        typ[fid] = t
        edid[fid] = s.get("EDID", [b""])[0].rstrip(b"\0").decode("latin1")
        if "FULL" in s:
            full[fid] = struct.unpack("<I", s["FULL"][0][:4])[0]
    shards = {f for f in typ if typ[f] == "MISC" and "LegendaryShard" in edid[f] and f in full}
    pairs = set()
    for cn, fvpa in cobj:
        if typ.get(cn) != "OMOD" or cn not in full:
            continue
        for i in range(0, len(fvpa) - 3, 4):
            x, = struct.unpack_from("<I", fvpa, i)
            if x in shards:
                pairs.add((cn, x))
    loc = localization()
    # Names are grouped; every name in a group gets the same key. An effect = English crafted
    # name. A merge that would put two different effects in one group is refused (false √).
    parent, effects, isshard = {}, {}, set()

    def find(x):
        parent.setdefault(x, x)
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    en = loc["en"]
    for lang, st in loc.items():
        for s in shards:
            n = key(st.get(full[s], ""))
            if n:
                isshard.add(n)
                effects.setdefault(find(n), set()).add(key(en.get(full[s], "")))
    conflicts = []
    for lang, st in sorted(loc.items()):
        for om, sh in sorted(pairs):
            a, b = key(st.get(full[om], "")), key(st.get(full[sh], ""))
            if not a or not b or a == b:
                continue
            ra, rb = find(a), find(b)
            if ra == rb:
                continue
            ea, eb = effects.get(ra, set()), effects.get(rb, set())
            if ea and eb and not (ea & eb):
                conflicts.append((lang, edid[om], a, b, sorted(ea), sorted(eb)))
                continue
            parent[ra] = rb
            effects[rb] = eb | ea
    groups = {}
    for n in list(parent):
        groups.setdefault(find(n), []).append(n)
    alias = {}
    for members in groups.values():
        if len(members) < 2:
            continue
        canon = min((m for m in members if m in isshard), default=min(members))
        for m in members:
            if m != canon:
                alias[m] = canon
    for c in conflicts:
        print("skipped", *c)
    table = "|".join(a + "\t" + b for a, b in sorted(alias.items()))
    table = table.replace("\\", "").replace('"', "")
    line = '      public static const LMK_ALIASES:String = "' + table.replace("\t", "\\t") + '";'
    for path in TARGETS:
        src = open(path, encoding="utf-8", newline="").read()
        eol = "\r" if "\r\n" in src else ""
        new = re.sub(r"(// LMK-ALIASES-BEGIN[^\n]*\n).*?(\n\s*// LMK-ALIASES-END)",
                     lambda m: m.group(1) + line + eol + m.group(2), src, flags=re.S)
        if line not in new:
            sys.exit("marker block not found in " + path)
        open(path, "w", encoding="utf-8", newline="").write(new)
    print(len(pairs), "recipe pairs,", len(alias), "aliases written,", len(conflicts), "skipped")
    for lang in ("zhhans", "zhhant"):
        st = loc[lang]
        print(lang, sorted({(key(st.get(full[o], "")), key(st.get(full[s], ""))) for o, s in pairs
                            if key(st.get(full[o], "")) != key(st.get(full[s], ""))})[:200])


if __name__ == "__main__":
    main()
