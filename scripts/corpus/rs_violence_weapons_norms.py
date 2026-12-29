#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the RS laws on protection from domestic violence and on weapons and ammunition (MH-2900).

  python3 scripts/corpus/rs_violence_weapons_norms.py

The norms are written by hand, after reading each article, in rs_domestic_violence_norms.txt and rs_weapons_norms.txt, one line per norm:
cite | modality | addressee | action | conditions | values | quote | refs. `cite` is article.paragraph.item ('11.3.2'; '17..1' in an article
of one unnumbered paragraph); an item with no `tač.` form is '@' and its label in Latin ('6.2.@b', a Cyrillic letter; '7..1.@3', a point under
an item): the norm is on the unit around it and its action opens with the label. The quote is typed in Latin and looked up in the Cyrillic text:
'a...b' runs from the words a to the words b, 'a' alone to the end of its line; left out, it is the whole unit, or the lead-in of a unit with a list.
The provisions a quote cites become refs; more can follow, and '=' before them replaces the ones read. '*' before a cite: the action names every
item of the list (a `covered` record). A value 'M70' is the fine of čl. 70 st. 1 and makes the norm a misdemeanour.
It overwrites both files of each act, so run it again after a rebuild of the text.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent)]
import check_norms  # noqa: E402
import cyrillic  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

ISSUE = "MH-2900"
FINES = {"M70": (300, 500), "M71": (800, 1200), "M72": (500, 1000), "M73": (10000, 15000), "M74": (5000, 10000)}
COMMON = {
    "LAW": "this Law", "C": "court (sud)", "ANY": "any person", "GOV": "Government of RS (Vlada Republike Srpske)", "NA": "National Assembly of RS (Narodna skupština)",
    "MH": "Minister of Health and Social Welfare (ministar zdravlja i socijalne zaštite)",
}
ACTS = {
    "rs/zakon-o-zastiti-od-nasilja-u-porodici": ("rs_domestic_violence_norms.txt", COMMON | {
        "V": "victim (žrtva nasilja u porodici)", "PERP": "perpetrator of domestic violence (učinilac nasilja)", "SP": "protection entities (subjekti zaštite)",
        "CSW": "centre for social work or social protection service (centar za socijalni rad / služba socijalne zaštite)", "PO": "competent police officer (nadležni policijski službenik)",
        "POL": "police (policija)", "PP": "competent public prosecutor (nadležni javni tužilac)", "HI": "health institution (zdravstvena ustanova)",
        "M": "Minister of Family, Youth and Sports (ministar porodice, omladine i sporta)", "MIN": "Ministry of Family, Youth and Sports (Ministarstvo porodice, omladine i sporta)",
        "MI": "Minister of the Interior (ministar unutrašnjih poslova)", "SH": "legal person running a safe house (pravno lice koje realizuje sigurnu kuću)",
        "COU": "Council for the Suppression of Domestic Violence (Savjet)", "PC": "person concerned", "LP": "legal person (pravno lice)", "EX": "body competent for carrying out the protective measure (organ nadležan za sprovođenje zaštitne mjere)",
    }),
    "rs/zakon-o-oruzju-i-municiji": ("rs_weapons_norms.txt", COMMON | {
        "CA": "competent authority (nadležni organ)", "PA": "competent police department (nadležna policijska uprava)", "M": "minister (ministar unutrašnjih poslova)",
        "MIN": "Ministry (Ministarstvo unutrašnjih poslova)", "NP": "natural person (fizičko lice)", "LP": "legal person (pravno lice)", "LPE": "legal person or entrepreneur (pravno lice i preduzetnik)",
        "APP": "applicant (podnosilac zahtjeva)", "OWN": "weapon owner (vlasnik oružja)", "DEAL": "authorised arms dealer (ovlašćeni prodavac oružja)",
        "SERV": "authorised weapons repairer (ovlašćeni serviser oružja)", "HEIR": "heir (nasljednik)", "TRO": "authorised training organisation (stručna ovlašćena organizacija)",
        "HSO": "hunting or shooting organisation (lovačka i streljačka organizacija)", "SHO": "shooting organisation (streljačka organizacija)", "HG": "legal person managing a hunting ground (pravno lice koje upravlja lovištem)",
        "BROK": "broker (posrednik)", "RNG": "expert of the civilian shooting range (stručno lice civilnog strelišta)", "ENT": "person entrusted with a weapon (lice kojem je oružje povjereno)",
        "CARR": "holder of a permit to carry (lice kojem je izdata dozvola za nošenje oružja)", "RESP": "responsible person in the legal person, and entrepreneur (odgovorno lice u pravnom licu i preduzetnik)",
        "PC": "person concerned",
    }),
}
TO_CYRILLIC = {latin: cyr for cyr, latin in cyrillic.SOUND.items()}
NUMS = r"\d+[a-zčćđšž]?[.)]?(?:(?:, | i | do )\d+[a-zčćđšž]?[.)]?(?![\w%]))*"
CITED = re.compile(rf"\b(?:(?P<art>[Čč]lan(?:a|om|u)?|[Čč]l\.)|(?P<st>[Ss]tav(?:a|om|u)?|[Ss]t\.)|(?P<t>[Tt]ačk[aeu]|[Tt]\.)) (?P<n>{NUMS})(?= |[.,;)–-]|$|\n)")


def to_cyrillic(text: str) -> str:
    return re.sub(r"Lj|Nj|Dž|lj|nj|dž|[^\W\d_]", lambda m: TO_CYRILLIC.get(m[0], m[0]), text)


def numbers(text: str) -> list[str]:
    out: list[str] = []
    for sep, n in re.findall(r"(, | i | do |^)(\d+[a-zčćđšž]?)", text):
        out += [str(k) for k in range(int(out[-1]) + 1, int(n) + 1)] if sep == " do " else [n]
    return out


def refs_of(quote: str, own: str) -> list[str]:
    """The provisions a quote cites; 'stav 2. ovog člana' is one of the article itself."""
    text, out = cyrillic.read(quote), []
    arts, sts, items, end = [], [], [], -99

    def flush() -> None:
        for a in arts or ([own] if sts or items else []):
            keys = [f"{a} st. {s}" for s in sts] or [a]
            out.extend(f"{k} tač. {t}" for k in keys for t in items) if items else out.extend(keys)

    for m in CITED.finditer(text):
        near = re.fullmatch(r"[,)(]? ?(?:i )?", text[end:m.start()]) is not None if end >= 0 else False
        if m["art"]:
            flush()
            arts, sts, items = [f"čl. {n}" for n in numbers(m["n"])], [], []
        elif m["st"]:
            if sts or items or not near:
                flush()
                arts = arts if near else []
            sts, items = numbers(m["n"]), []
        else:
            if not near:
                flush()
                arts, sts = [], []
            items = numbers(m["n"])
        end = m.end()
    flush()
    return list(dict.fromkeys(out))


def value(v: str) -> int | float | str:
    return int(v) if v.isdigit() else float(v) if re.fullmatch(r"\d+\.\d+", v) else v


def label_line(unit: str, label: str) -> str:
    letter = TO_CYRILLIC.get(label, label)
    for line in unit.split("\n"):
        if re.match(rf"{letter}[.)] ", line):
            return line
    raise SystemExit(f"no item {label} in {unit[:60]!r}")


def build(act: str, source: str, who: dict[str, str]) -> list[str]:
    folder = HERE.parents[1] / "corpus" / act
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    for line in (HERE / source).read_text(encoding="utf8").split("\n"):
        if not line or line.startswith("#"):
            continue
        fields = [x.strip() for x in line.split("|")]
        if len(fields) > 8:
            raise SystemExit(f"too many fields: {line[:80]}")
        cite, mod, addressee, action, conditions, values, spec, more = (fields + [""] * 8)[:8]
        covered, cite = cite.startswith("*"), cite.lstrip("*")
        cite, _, label = cite.partition(".@")
        n, st, item = (cite.split(".") + ["", ""])[:3]
        article = f"čl. {n}"
        if bool(st) != bool(re.match(r"\(1\)", acts[article][0])):
            raise SystemExit(f"{cite}: numbered paragraphs? {acts[article][0][:30]!r}")
        key = article + (f" st. {st}" if st else "") + (f" tač. {item}" if item else "")
        unit = check_norms.paragraph(acts[article], st) if st else acts[article][0]
        if item:
            unit = check_norms.list_item_match(unit, item)[1].strip()
        if label:
            unit = label_line(unit, label)
            action = (f"category {'ABCD'[int(item) - 1]} item {label}: " if item else f"(tač. {label}) ") + action
        elif not spec and not covered and "\n" in unit:
            unit = unit.split("\n")[0]
        base = f"{act}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
        seen[base] = seen.get(base, 0) + 1
        nid = base + (f".{seen[base]}" if seen[base] > 1 else "")
        quote = re.sub(r"^\(\d+\) ", "", cut(unit, to_cyrillic(spec), cite))
        conds, vals = [c.strip() for c in conditions.split(";") if c.strip()], {}
        for part in filter(None, (p.strip() for p in values.split(";"))):
            if part in FINES:
                vals |= dict(zip(("fine_min_km", "fine_max_km"), FINES[part]))
                conds.insert(0, "misdemeanour")
            else:
                k, v = part.split("=", 1)
                vals[k.strip()] = value(v.strip())
        given = [r.strip() for r in more.lstrip("=").split(";") if r.strip()]
        refs = given if more.startswith("=") else list(dict.fromkeys(refs_of(quote, article) + given))
        norms.append({"id": nid, "article": key, "modality": MODALITY[mod], "addressee": "; ".join(who.get(w.strip(), w.strip()) for w in addressee.split(";")),
                      "action": action, "conditions": conds, "values": vals, "refs": [r for r in refs if r != key], "quote": quote})
        if covered:
            records.append({"provision": key, "status": "covered", "norms": [nid], "note": f"Read in {ISSUE}: the norm's action names every item of the list", "issue": ISSUE})
    for name, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        if rows:
            (folder / name).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
    for r in {r for x in norms for r in x["refs"] if r.startswith("čl. ")}:   # each cited provision exists
        m = check_norms.ARTICLE.fullmatch(r)
        if not m or f"čl. {m['art']}" not in acts or check_norms.provision(acts[f"čl. {m['art']}"], m)[1]:
            print(f"{act}: ref {r} names no provision: {[x['id'].split('#')[1] for x in norms if r in x['refs']]}")
    print(f"{act}: {len(norms)} norms, {len(records)} coverage records")
    return check_norms.check(folder, folder / "norms.jsonl")


def main() -> int:
    problems = [p for act, (source, who) in ACTS.items() for p in build(act, source, who)]
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
