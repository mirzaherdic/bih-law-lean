#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the five laws of labour_rs_brcko.py (MH-2325).

  python3 scripts/corpus/labour_rs_brcko_norms.py

The norms are written by hand, after reading each article, in labour_rs_brcko_norms.txt and labour_rs_brcko_safety_norms.txt:
'@ <jurisdiction>/<slug>' starts an act, then one line per norm: cite | modality | addressee | action | conditions | values | quote |
further refs. `cite` is article.paragraph.item ('9.2.a', '9.1.3'; '31..a' is čl. 31 tač. a, an article without numbered
paragraphs). A quote left out is the whole provision, 'a...b' runs from the words a to the words b, 'a' alone to the end of its line.
'*' before the cite: the norm's action names every item, and a `covered` record says so. '$ min | max | addressee | words' starts a list
of fined conduct: modality f is a prohibition with that fine and addressee (cited by its paragraph, its quote is opened by those words). An item whose label has
no `tač.` form (đ, ž, lj, nj, ć) is cited by its paragraph and its action opens with '(tač. đ)'. The script expands the addressee
codes and adds the articles of the act the quote cites; in the RS safety law, whose references keep the numbers of 1/08, the ref
gives the number the article has now (NOW). It overwrites both files: run it again after a rebuild of the text.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

CORPUS = HERE.parents[1] / "corpus"
FILES = ("labour_rs_brcko_norms.txt", "labour_rs_brcko_safety_norms.txt")
ISSUE = "MH-2325"
WHO = {
    "LAW": "this Law", "E": "employer", "W": "worker", "TU": "trade union", "SC": "strike committee (štrajkački odbor)", "ANY": "any person",
    "RP": "responsible person (of the employer)", "LI": "labour inspector", "LIN": "labour inspectorate (inspekcija rada)",
    "P": "parties to the dispute", "PI": "parties to an individual labour dispute", "PC": "parties to a collective labour dispute",
    "OP": "other party to the dispute", "CA": "conciliator or arbitrator (miritelj, arbitar)", "CC": "conciliation council (mirovno vijeće)",
    "AC": "arbitration commission (arbitražna komisija)", "AG": "Agency for Peaceful Settlement of Labour Disputes (Agencija)",
    "D": "director of the Agency", "UO": "managing board of the Agency (Upravni odbor)", "ESS": "Economic and Social Council (Ekonomsko-socijalni savjet)",
    "WS": "worker for safety at work", "AO": "authorised organisation", "AH": "authorised health institution",
    "OM": "occupational medicine service (služba medicine rada)", "REP": "workers' safety representative (povjerenik, predstavnik radnika)",
    "COM": "committee for safety at work at the employer (Odbor)",
}
OF_ACT = {
    "rs": {"G": "government (Vlada Republike Srpske)", "MIN": "minister (responsible for labour, Republika Srpska)",
           "M": "ministry (responsible for labour, Republika Srpska)", "NC": "Committee for Safety and Health at Work of Republika Srpska (Odbor)"},
    "brcko": {"G": "government (Vlada Brčko distrikta BiH)", "MAY": "mayor (gradonačelnik Brčko distrikta BiH)",
              "HD": "head of the Department for Health and Other Services (šef Odjeljenja)",
              "NC": "Committee for Safety and Health at Work in Brčko District (Odbor)"},
}
# 13/10 renumbered the RS safety law and left its references: number printed → provision as it stands now ("" = deleted)
NOW = {"rs/zakon-o-zastiti-na-radu": {"čl. 18 st. 6": "čl. 18 st. 5", "čl. 50 st. 4": "", "čl. 51": "čl. 50", "čl. 53": "čl. 52", "čl. 54": "čl. 53",
                                      "čl. 55": "čl. 54", "čl. 62": "čl. 59", "čl. 66": "čl. 63", "čl. 74": "čl. 71"}}
LIST = r"\(?{0}\)?\.?(?:(?:,| i| ili| do) \(?{0}\)?\.?)*"
ART, NUM = LIST.format(r"\d+[a-z]?\b"), LIST.format(r"\d+\b")
LET = r"(?:[a-zđžćčš]{1,2}|\d+)\)(?:(?:,| i) (?:[a-zđžćčš]{1,2}|\d+)\))*|[a-zđžćčš](?=\)|,|$)"
STS = rf"(?:st\.|stav\w*) (?P<st>{NUM})"
TAC = rf"(?:(?:t\.|tač\w*) (?P<t>{LET}))?"
CITE = re.compile(rf"\b(?:čl\.|član\w*) (?P<art>{ART})(?:,? {STS})?(?:,? {TAC})?")
OWN = re.compile(rf"\b{STS},? ?{TAC} ?ovoga? člana")


def numbers(text: str | None) -> list[str]:
    """'1, 2. i 4.' → 1, 2, 4; '1. do 3.' → 1, 2, 3."""
    out = []
    for m in re.finditer(r"(do )?\(?(\d+[a-z]?)", text or ""):
        out += [str(k) for k in range(int(out[-1]) + 1, int(m[2]) + 1)] if m[1] else [m[2]]
    return out


def refs_of(quote: str, article: str, now: dict[str, str], acts: dict[str, list[str]]) -> list[str]:
    """The provisions of this act the quote cites: 'člana 9. stav 1. tačka a)', 'st. 1. i 4. ovog člana'."""
    out, cites = [], list(CITE.finditer(quote))
    own = [m for m in OWN.finditer(quote) if not any(c.start() < m.start() < c.end() for c in cites)]   # not "člana 35. st. 2. ovog člana"
    for m in cites + own:
        arts = [f"čl. {n}" for n in numbers(m["art"])] if m.re is CITE else [article]
        sts, items = numbers(m["st"]), [x for x in re.findall(r"[a-zđžćčš]+|\d+", m["t"] or "") if x not in ("i",) or m["t"] == "i)"]
        for k, a in enumerate(arts):
            last = k == len(arts) - 1   # "čl. 27, 28. i 29. stav 1": the paragraph belongs to the last article
            refs = [f"{a} st. {s}" for s in sts] if last and sts else [a]
            if last and items and len(refs) == 1 and (sts or not acts.get(a, ["(1) "])[0].startswith("(1) ")):   # no item without its paragraph
                refs = [f"{refs[0]} tač. {t}" if re.fullmatch(r"[a-z]|\d+", t) else refs[0] for t in items]
            for r in refs:
                full = next((p for p in now if r == p or r.startswith(p + " ")), None)
                out.append(r if full is None else now[full] and now[full] + r[len(full):])
    return [r for r in out if r]


def items(paragraph: str) -> dict[str, str]:
    """The text of each top-level item: its label's line and the lines of its own sub-items."""
    out, style = {}, None
    for line in paragraph.split("\n")[1:]:
        m = re.match(r"([a-zđžćčš]{1,2}|\d+)\) ", line)
        if m and (style is None or m[1].isdigit() == style) and m[1] not in out:
            style = m[1].isdigit()
            label = m[1]
            out[label] = line[m.end():]
        elif out:
            out[label] += "\n" + line
    return out


def build(name: str, lines: list[str]) -> None:
    folder, codes, now = CORPUS / name, WHO | OF_ACT[name.split("/")[0]], NOW.get(name, {})
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, records, seen, fine = [], [], {}, []
    for line in lines:
        if line.startswith("$ "):
            fine = [x.strip() for x in line[2:].split("|")]
            continue
        cite, mod, addressee, action, conditions, values, spec, more = ([x.strip() for x in line.split("|")] + [""] * 8)[:8]
        covered, cite = cite.startswith("*"), cite.lstrip("*")
        n, st, item = (cite.split(".") + ["", ""])[:3]
        paragraphs = acts[f"čl. {n}"]
        if bool(st) != paragraphs[0].startswith("(1) "):
            raise SystemExit(f"{name} {cite}: {len(paragraphs)} paragraphs")
        whole = f"čl. {n}" + (f" st. {st}" if st else "")
        unit = paragraphs[int(st) - 1] if st else "\n".join(paragraphs)
        if st and not unit.startswith(f"({st}) "):
            raise SystemExit(f"{name} {cite}: the paragraph is not numbered ({st})")
        lead = unit
        if item:
            unit = items(unit)[item]
            if not re.fullmatch(r"[a-z]|\d+", item):
                action, item = f"(tač. {item}) {action}", ""
        article = whole + (f" tač. {item}" if item else "")
        base = f"{name}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
        seen[base] = seen.get(base, 0) + 1
        quote = re.sub(r"^\(\d+\) ", "", cut(unit, spec, cite))
        vals = {k: int(v) if v.isdigit() else v for k, v in (x.strip().split("=", 1) for x in values.split(";") if x.strip())}
        if mod == "f":
            mod, addressee = "x", addressee or fine[2]
            vals = {"fine_min_km": int(fine[0]), "fine_max_km": int(fine[1])} | vals
            if fine[3] not in lead:
                raise SystemExit(f"{name} {cite}: {fine[3]!r} does not open the paragraph")
            quote = quote if item or fine[3] in quote else f"{fine[3]} … {quote}"
        refs = [r for r in refs_of(quote, f"čl. {n}", now, acts) if r != article] + [r.strip() for r in more.split(";") if r.strip()]
        ident = base + (f".{seen[base]}" if seen[base] > 1 else "")
        norms.append({"id": ident, "article": article, "modality": MODALITY[mod],
                      "addressee": "; ".join(codes.get(x.strip(), x.strip()) for x in addressee.split(";")), "action": action,
                      "conditions": [c.strip() for c in conditions.split(";") if c.strip()], "values": vals,
                      "refs": list(dict.fromkeys(refs)), "quote": quote})
        if covered:
            records.append({"provision": article, "status": "covered", "norms": [ident],
                            "note": f"Read in {ISSUE}: the norm's action names every item of the list", "issue": ISSUE})
    for file, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        if rows or (folder / file).exists():
            (folder / file).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
    print(f"{name}: {len(norms)} norms, {len(records)} coverage records")


def main() -> int:
    acts: dict[str, list[str]] = {}
    for line in "\n".join((HERE / f).read_text(encoding="utf8") for f in FILES).split("\n"):
        if line.startswith("@ "):
            name = line[2:]
            acts[name] = []
        elif line and not line.startswith("#"):
            acts[name].append(line)
    problems = []
    for name, lines in acts.items():
        build(name, lines)
        problems += check_norms.check(CORPUS / name, CORPUS / name / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
