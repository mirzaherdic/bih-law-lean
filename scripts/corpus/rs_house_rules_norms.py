#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the RS house rules for prison sentences and for the correctional home for juveniles (MH-2963).

  python3 scripts/corpus/rs_house_rules_norms.py

The norms are written by hand, after reading each article, in rs_house_rules_norms.txt ('@ <slug>' starts an act), one line per norm:
cite | modality | addressee | action | conditions | values | quote | further refs. `cite` is '47.2.t1' (čl. 47 st. 2 tač. 1), '48.t1', '16', '13.¶4' (the
4th entry of čl. 13, which the page prints without a number: the norm cites the article) or '66.а' and '109.2.а' (an item lettered in Cyrillic: the norm
sits on the paragraph and its action opens with '(tač. a)'). A quote left out is the whole provision or item; 'a...b' runs from the words a to the words b
of it, 'a' alone to the end of its line, '=words' only the words, ' … ' joins such pieces. The articles of the rulebook a quote cites become refs. '*' before a cite writes a `covered` record (the action names
every item). PASS and GROUP are the conditions of SHORT, 'L' in the further refs the act's law. Run it again after a rebuild of the text: it overwrites both files.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

RS = HERE.parents[1] / "corpus" / "rs"
ISSUE = "MH-2963"
WHO = {
    "RB": "this Rulebook",
    "P": "prison administration (ustanova za izvršenje sankcija)", "D": "prison director (direktor ustanove)", "PR": "prisoner (zatvorenik)",
    "SO": "member of the security service (pripadnik službe obezbjeđenja)", "AO": "authorised official (ovlašćeno službeno lice)",
    "HW": "health worker (zdravstveni radnik)", "DOC": "prison doctor (doktor medicine u ustanovi)", "WI": "work instructor (radni instruktor)",
    "ECU": "economic unit of the prison (privredna jedinica)", "VAS": "educator (vaspitač)",
    "LEG": "expert for legal aid to prisoners (stručno lice za pružanje pravne pomoći)",
    "U": "institution (ustanova)", "H": "head of the institution (rukovodilac ustanove)", "HD": "head of the unit for the measure (rukovodilac Odjeljenja)",
    "J": "juvenile (maloljetnik)", "O": "official (službeno lice)", "TS": "treatment service (služba tretmana)", "DR": "doctor of the institution (ljekar ustanove)",
    "SEC": "security service (služba obezbjeđenja)", "LJ": "official giving legal aid (službeno lice pravne struke)", "AUT": "person authorised by the head",
}
LAWS = {
    "pravilnik-o-kucnom-redu-za-izdrzavanje-kazne-zatvora": "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske",
    "pravilnik-o-kucnom-redu-za-izvrsenje-vaspitne-mjere-upucivanja-u-vaspitno-popravni-dom":
        "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
}
SHORT = {"PASS": "the text names no actor (passive)",
         "GROUP": "in line with the classification and incentive group the prisoner was assigned to after classification and reclassification"}
LATIN = dict(zip("абвгдђежзи", ["a", "b", "v", "g", "d", "đ", "e", "ž", "z", "i"]))
NUMS = r"\d+\.(?:(?:, | и )\d+\.)*"
# a citation whose last number the page lost ('чл. 10. и овог правилника') is not matched, so it gives no ref
CITED = re.compile(rf"\b(?:члан\w*|чл\.) (?P<a>{NUMS})(?: (?:став\w*|ст\.) (?P<s>{NUMS}))?(?= овог правилника)")
OWN = re.compile(rf"\b(?:став\w*|ст\.) (?P<s>{NUMS})(?= овог члана)")


def refs_of(text: str, article: str) -> list[str]:
    found = []
    for m in [*CITED.finditer(text), *OWN.finditer(text)]:
        for a in re.findall(r"\d+", m.groupdict().get("a") or article):
            found += [(m.start(), f"čl. {a}" + (f" st. {s}" if s else "")) for s in re.findall(r"\d+", m["s"] or "") or [""]]
    return [r for _, r in sorted(found, key=lambda f: f[0])]


def value(v: str) -> int | float | str:
    return int(v) if v.isdigit() else float(v) if re.fullmatch(r"\d\.\d", v) else v


def pairs(spec: str) -> dict:
    out = {}
    for pair in filter(None, (p.strip() for p in spec.split(";"))):
        k, _, v = pair.partition("=")
        out[k] = v if k.startswith("time_") else value(v)
    return out


def build(slug: str, lines: list[str]) -> list[str]:
    folder = RS / slug
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    for line in lines:
        cite, mod, who, action, conds, values, spec, more = ([x.strip() for x in line.split("|")] + [""] * 8)[:8]
        covered, cite = cite.startswith("*"), cite.lstrip("*")
        m = re.fullmatch(r"(\d+)(?:\.(?:(\d+)|¶(\d+)))?(?:\.t(\d+)|\.([а-ш]|ђ|ж))?", cite)
        if not m:
            raise SystemExit(f"{cite}: not a cite")
        n, st, entry, tac, letter = m.groups()
        article = f"čl. {n}"
        paragraphs = acts[article]
        if bool(st or entry) != (len(paragraphs) > 1):
            raise SystemExit(f"{cite}: the article has {len(paragraphs)} paragraphs")
        unit = paragraphs[int(entry) - 1] if entry else check_norms.paragraph(paragraphs, st) if st else paragraphs[0]
        if unit is None or entry and unit.startswith("("):
            raise SystemExit(f"{cite}: no such paragraph")
        key = article + (f" st. {st}" if st else "") + (f" tač. {tac}" if tac else "")
        if tac:
            unit = check_norms.list_item_match(unit, tac)[1].strip()
        elif letter:
            unit = next(x for x in unit.split("\n") if x.startswith(f"{letter}) "))[3:]
            action = f"(tač. {LATIN[letter]}) {action}"
        # ' … ' joins pieces, so that a quote leaves out a place where the page lost a number; '=words' is those words alone
        pieces = [x[1:] if x.startswith("=") else cut(unit, x, cite) for x in spec.split(" … ")]
        quote = re.sub(r"^\(\d+\) ", "", " … ".join(pieces)).rstrip()
        base = f"rs/{slug}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{tac}" if tac else "")
        seen[base] = seen.get(base, 0) + 1
        nid = base + (f".{seen[base]}" if seen[base] > 1 else "")
        refs = refs_of(quote, n) + [re.sub(r"^L (?=čl\.)", f"{LAWS[slug]} ", r.strip()) for r in more.split(";") if r.strip()]
        norms.append({"id": nid, "article": key, "modality": MODALITY[mod], "addressee": "; ".join(WHO.get(w.strip(), w.strip()) for w in who.split(";")),
                      "action": action, "conditions": [SHORT.get(c.strip(), c.strip()) for c in conds.split(";") if c.strip()],
                      "values": pairs(values), "refs": [r for r in dict.fromkeys(refs) if r != key], "quote": quote})
        if covered:
            records.append({"provision": key, "status": "covered", "norms": [nid],
                            "note": f"Read in {ISSUE}: the norm's action names every item of the list", "issue": ISSUE})
    for name, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        if rows:
            (folder / name).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
        else:
            (folder / name).unlink(missing_ok=True)
    print(f"{slug}: {len(norms)} norms, {len(records)} coverage records")
    return check_norms.check(folder, folder / "norms.jsonl")


def main() -> int:
    acts: dict[str, list[str]] = {}
    for line in (HERE / "rs_house_rules_norms.txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("@ "):
            acts[slug := line[2:]] = []
        elif line and not line.startswith("#"):
            acts[slug].append(line)
    problems = [p for slug, lines in acts.items() for p in build(slug, lines)]
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
