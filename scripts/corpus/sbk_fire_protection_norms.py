#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the SBK law on fire protection and firefighting (sbk_fire_protection.py; MH-1726, MH-1731).

  python3 scripts/corpus/sbk_fire_protection_norms.py

The norms are written by hand, after reading each article, in sbk_fire_protection_norms.txt, one line per norm:
cite | modality | addressee | action | conditions | values | quote | further refs. `cite` is '14.2.a' (čl. 14 st. 2 tač. a; in
an article of one paragraph '13.a' is the item). A quote left out is the whole provision; 'a...b' runs from the words a
to the words b of it, 'a' alone to the end of its line. This script expands the addressee codes, adds the fine of a penal
provision and the articles the quote cites, and writes a `covered` record for a norm marked '*', whose action names every
item. Run it again after a rebuild of the text: it overwrites both files.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402

SLUG = "zakon-o-zastiti-od-pozara-i-vatrogastvu"
FOLDER = HERE.parents[1] / "corpus" / "canton-srednjobosanski" / SLUG
ISSUE = "MH-1726"
MODALITY = {"o": "obligation", "x": "prohibition", "p": "permission", "d": "definition", "c": "competence"}
WHO = {
    "LAW": "this Law", "ANY": "any person",
    "FG": "Government of the Federation (Vlada Federacije)",
    "FA": "Federal Administration for Civil Protection (Federalna uprava civilne zaštite)",
    "FMUP": "Federal Ministry of the Interior (Federalno ministarstvo unutrašnjih poslova)",
    "C": "canton", "CAS": "cantonal assembly (Skupština Kantona)", "CG": "cantonal government (Vlada Kantona)",
    "CM": "cantonal ministries (kantonalna ministarstva)",
    "MUP": "cantonal ministry of the interior (Ministarstvo unutrašnjih poslova)",
    "MPU": "cantonal ministry of spatial planning (Ministarstvo prostornog uređenja, građenja, zaštite okoliša, povratka i stambenih poslova)",
    "CA": "cantonal administration for civil protection (Kantonalna uprava za civilnu zaštitu)",
    "MC": "municipality (općina)", "MY": "municipal mayor (općinski načelnik)", "MCC": "municipal council (općinsko vijeće)",
    "MS": "municipal civil protection service (služba civilne zaštite)",
    "CP": "civil protection bodies of the canton and municipality (organi uprave civilne zaštite)",
    "HQ": "competent civil protection headquarters (štab civilne zaštite)",
    "MHQ": "municipal civil protection headquarters (općinski štab civilne zaštite)",
    "CHQ": "cantonal civil protection headquarters (Kantonalni štab civilne zaštite)",
    "OWN": "owner or user of a building or space (vlasnik ili korisnik građevine i prostora)",
    "LP": "legal person, state authority or other institution",
    "LPC": "legal person, state authority, other institution or citizen",
    "INS": "insurance company (društvo za osiguranje)", "CIT": "citizen who takes part in extinguishing and rescue on order (građanin)",
    "PFU": "professional fire unit (profesionalna vatrogasna jedinica)",
    "VS": "voluntary fire association (dobrovoljno vatrogasno društvo)",
    "CMD": "commander of the professional fire unit (starješina vatrogasne jedinice)",
    "COM": "commander of a voluntary unit or of the unit of a legal person (komandir jedinice)",
    "FF": "professional firefighter (profesionalni vatrogasac)", "VF": "voluntary firefighter (dobrovoljni vatrogasac)",
    "LEAD": "leader of the firefighting action (rukovodilac akcije gašenja požara)",
    "CINS": "cantonal inspector for fire protection or for firefighting (cantonal administration for civil protection)",
    "IINS": "fire protection inspector of the cantonal ministry of the interior (inspektor za zaštitu od požara)",
    "PL": "legal person", "PLI": "legal person or other institution",
    "RP": "responsible person in the legal person or other institution",
    "HA": "head of an administrative body, administrative organisation or other state institution",
    "IND": "individual (pojedinac)",
}
FINES = {"čl. 155 st. 1": (5000, 15000), "čl. 155 st. 2": (1000, 2500), "čl. 156 st. 1": (3000, 10000),
         "čl. 156 st. 2": (600, 1500), "čl. 157": (1000, 2500), "čl. 158": (100, 800)}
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


def main() -> int:
    acts = {}
    for line in open(FOLDER / "articles.jsonl", encoding="utf8"):
        a = json.loads(line)
        acts[a["article"]] = a["paragraphs"]
    norms, records, seen = [], [], {}
    for line in open(HERE / "sbk_fire_protection_norms.txt", encoding="utf8"):
        line = line.rstrip("\n")
        if not line or line.startswith("#"):
            continue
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
        base = f"canton-srednjobosanski/{SLUG}#cl-{parts[0]}" + (f"-{st}" if st else "") + (f"-t{tac}" if tac else "")
        seen[base] = seen.get(base, 0) + 1
        nid = base + (f".{seen[base]}" if seen[base] > 1 else "")
        if len(paragraphs) > 1 and not st:
            raise SystemExit(f"{cite}: the article has {len(paragraphs)} paragraphs")
        unit = paragraphs[int(st) - 1 if st else 0]
        if item:
            m = check_norms.list_item_match(unit, item)
            if not m:
                raise SystemExit(f"{cite}: no such item")
            rest = unit[m.start():].lstrip("\n")
            unit = re.split(r"\n(?=[a-z]{1,2}\) )", rest)[0]
            unit = re.sub(r"^[a-z]{1,2}\) ", "", unit).rstrip(";,. ")
        quote = re.sub(r"^\(\d\) ", "", cut(unit, spec, cite))
        val: dict = {}
        for pair in filter(None, (v.strip() for v in values.split(";"))):
            k, _, v = pair.partition("=")
            val[k] = int(v) if re.fullmatch(r"\d+", v) else v
        fine = FINES.get(article + (f" st. {st}" if st else ""))
        if fine:
            val.update({"fine_min_km": fine[0], "fine_max_km": fine[1]})
        refs = [r for r in refs_of(quote, article) if r != key]
        refs += [r.strip() for r in more.split(";") if r.strip()]
        norms.append({"id": nid, "article": key, "modality": MODALITY[mod], "addressee": who(addr), "action": action,
                      "conditions": [c.strip() for c in conds.split(";") if c.strip()], "values": val, "refs": refs, "quote": quote})
        if covered:
            records.append({"provision": key, "status": "covered", "norms": [nid],
                            "note": "Read in MH-1726: the norm's action names every item of the list", "issue": ISSUE})
    for name, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        with open(FOLDER / name, "w", encoding="utf8") as out:
            for row in rows:
                out.write(json.dumps(row, ensure_ascii=False) + "\n")
    print(f"{len(norms)} norms, {len(records)} coverage records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
