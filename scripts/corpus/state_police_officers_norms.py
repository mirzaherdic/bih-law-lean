#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the state police officers' law and strike law (state_police_officers.py; MH-1906).

  python3 scripts/corpus/state_police_officers_norms.py

The norms are written by hand, after reading each article, in state_police_officers_norms.txt: '@ <slug>' starts an act, then one
line per norm: cite | modality | addressee | action | conditions | values | quote | further refs. `cite` is '14.2.a' (čl. 14 st. 2
tač. a; in an article of one paragraph '13.a' is the item). A quote left out is the whole provision; 'a...b' runs from the words a
to the words b of it, 'a' alone to the end of its line. This script expands the addressee codes, adds the articles the quote cites,
and writes a `covered` record for a norm marked '*', whose action names every item. Run it again after a rebuild of the text: it
overwrites both files.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402

STATE = HERE.parents[1] / "corpus" / "state"
ISSUE = "MH-1906"
MODALITY = {"o": "obligation", "x": "prohibition", "p": "permission", "d": "definition", "c": "competence"}
WHO = {
    "LAW": "this Law", "PO": "police officer (policijski službenik)", "PB": "police body (policijski organ)",
    "H": "head of the police body (rukovodilac policijskog organa)", "M": "minister (ministar sigurnosti BiH)",
    "CM": "Council of Ministers (Vijeće ministara BiH)", "CAD": "cadet (kadet)",
    "IC": "internal control department (odjel za unutrašnju kontrolu)", "SC": "selection commission (Komisija za izbor)",
    "PC": "promotion commission (Komisija za unapređenje)", "DC": "disciplinary commission (disciplinska komisija)",
    "AB": "Police Officers' Appeals Board (Odbor za žalbe policijskih službenika)",
    "EMP": "employee (zaposleni)", "EMR": "employer (poslodavac: institucija BiH)",
    "ORG": "organiser of the strike (organizator štrajka: sindikat)",
    "COU": "council for peaceful settlement of the dispute (vijeće za mirno rješavanje spora)",
}
SEP = r"(?:, i |, |,| i | do )"
# the issue cites 'stava (1) člana 31.', 'stavova (2) i (3) člana 99.', 'tačke a) stava (1) člana 64.'; paragraphs after the article are read too
CITED = re.compile(rf"(?:\b(?:tač\.|tačk\w*) (?P<tb>[a-z]\)(?:{SEP}[a-z]\))*) )?(?:\bstav\w* (?:od )?(?P<before>\(\d+\.?\)(?:{SEP}\(\d+\.?\))*) )?"
                   rf"\b(?:čl\.|član\w*|člank\w*) (?:od )?(?P<arts>\d+\.?(?:{SEP}\d+\.?)*)"
                   rf"(?:,? ?(?:st\.|stav\w*) ?(?P<sts>\(?\d+\)?\.?(?:{SEP}\(?\d+\)?\.?)*)(?![).]* ?član))?"
                   r"(?:,? ?(?:tač\.|tačk\w*) (?P<tacs>[a-z]\)(?:(?:, i |, | i )[a-z]\))*))?")
FOREIGN = re.compile(r"^[ ,]*(?:tačk\w* \d+\) )?(?:i drugim odredbama |i druge odredbe )?(?:(?:kantonalnog )?Zakona? o|Ustava|[Ff]ederaln)")


def who(text: str) -> str:
    return "; ".join(re.sub(r"^([A-Z]+)(?= |$)", lambda m: WHO.get(m.group(1), m.group(1)), p.strip()) for p in text.split(";"))


def refs_of(text: str, article: str) -> list[str]:
    out = []
    for m in CITED.finditer(text):
        if FOREIGN.match(text[m.end():]):
            continue
        articles, sts, tacs, before, tb = ([] if not g else re.findall(r"\d+|[a-z](?=\))", g)
                                           for g in m.group("arts", "sts", "tacs", "before", "tb"))
        sts, tacs = sts or before, tacs or tb
        if len(articles) > 1 or not sts:
            out += [f"čl. {n}" for n in articles]
        elif len(sts) > 1 or not tacs:
            out += [f"čl. {articles[0]} st. {s}" for s in sts]
        else:
            out += [f"čl. {articles[0]} st. {sts[0]} tač. {t}" for t in tacs]
    for m in re.finditer(r"\b(?:st\.|stav\w*) ?(?:od )?((?:\(?\d+\)?\.?(?:, | i | do )?)+) ?(?:tačk\w* [a-z]\) )?ov(?:oga?|im) član", text):
        out += [f"{article} st. {s}" for s in re.findall(r"\d+", m.group(1))]
    return list(dict.fromkeys(out))


def cut(unit: str, spec: str, where: str) -> str:
    if not spec:
        return unit
    a, b = (re.split(r"\.\.\.(?!\.)", spec, maxsplit=1) + [""])[:2]
    if unit.count(a) < 1:
        raise SystemExit(f"{where}: {a!r} not in the provision")
    start = unit.index(a)
    if not b:
        return unit[start:].split("\n")[0]
    end = unit.find(b, start + len(a))
    if end < 0:
        raise SystemExit(f"{where}: {b!r} not after {a!r}")
    return unit[start:end + len(b)]


def build(slug: str, lines: list[str]) -> None:
    folder = STATE / slug
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    for line in lines:
        f = [x.strip() for x in line.split("|")] + [""] * 8
        cite, mod, addr, action, conds, values, spec, more = f[:8]
        covered, cite = cite.startswith("*"), cite.lstrip("*")
        parts = cite.split(".")
        article = f"čl. {parts[0]}"
        paragraphs = acts[article]
        st = tac = None
        if len(parts) == 3:
            st, tac = parts[1], parts[2]
        elif len(parts) == 2:
            if parts[1].isalpha():
                tac = parts[1]
            else:
                st = parts[1]
        item = tac
        if tac and len(tac) > 1:   # "aa)": no `tač.` form (coverage.py); the norm cites the paragraph
            tac = None
        key = article + (f" st. {st}" if st else "") + (f" tač. {tac}" if tac else "")
        base = f"state/{slug}#cl-{parts[0]}" + (f"-{st}" if st else "") + (f"-t{tac}" if tac else "")
        seen[base] = seen.get(base, 0) + 1
        nid = base + (f".{seen[base]}" if seen[base] > 1 else "")
        if len(paragraphs) > 1 and not st:
            raise SystemExit(f"{cite}: the article has {len(paragraphs)} paragraphs")
        if int(st or 1) > len(paragraphs):
            raise SystemExit(f"{cite}: the article has {len(paragraphs)} paragraphs")
        unit = paragraphs[int(st) - 1 if st else 0]
        if item:
            m = check_norms.list_item_match(unit, item)
            if not m:
                raise SystemExit(f"{cite}: no such item")
            rest = unit[m.start():].lstrip("\n")
            unit = re.split(r"\n(?=[a-z]{1,2}\) )", rest)[0]
            unit = re.sub(r"^[a-z]{1,2}\) ", "", unit).rstrip(";,. ")
        quote = re.sub(r"^\(\d+\) ", "", cut(unit, spec, cite))
        val: dict = {}
        for pair in filter(None, (v.strip() for v in values.split(";"))):
            k, _, v = pair.partition("=")
            val[k] = int(v) if re.fullmatch(r"\d+", v) else float(v) if re.fullmatch(r"\d+\.\d+", v) else v
        refs = [r for r in refs_of(quote, article) if r != key]
        refs += [r.strip() for r in more.split(";") if r.strip()]
        norms.append({"id": nid, "article": key, "modality": MODALITY[mod], "addressee": who(addr), "action": action,
                      "conditions": [c.strip() for c in conds.split(";") if c.strip()], "values": val, "refs": refs, "quote": quote})
        if covered:
            records.append({"provision": key, "status": "covered", "norms": [nid],
                            "note": f"Read in {ISSUE}: the norm's action names every item of the list", "issue": ISSUE})
    for name, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        with open(folder / name, "w", encoding="utf8") as out:
            for row in rows:
                out.write(json.dumps(row, ensure_ascii=False) + "\n")
    print(f"{slug}: {len(norms)} norms, {len(records)} coverage records")


def main() -> int:
    acts: dict[str, list[str]] = {}
    for line in (HERE / "state_police_officers_norms.txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("@ "):
            acts[slug := line[2:]] = []
        elif line and not line.startswith("#"):
            acts[slug].append(line)
    for slug, lines in acts.items():
        build(slug, lines)
    return 0


if __name__ == "__main__":
    sys.exit(main())
