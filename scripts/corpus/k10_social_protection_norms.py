#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the social protection law of Kanton 10 (5/98, 6/23), the instruction on applying it (3/21,
8/21) and the decision on the base of maintenance aid (10/23) (MH-3301).

  python3 scripts/corpus/k10_social_protection_norms.py

The norms are written by hand, after reading each article, in k10_social_protection_norms/*.txt, one line per norm:
cite | modality | addressee | action | conditions | values | quote | refs. Cites and quotes read as in legal_aid_zp_k10_norms.py
('20.¶2': the second paragraph of an article whose printed numbers no 'st.' reaches, cited as the article), and further: a quote
'#3' is the third bullet or dash of the provision, without its mark; a cite with '*' gives its provision a `covered` record, for a
list one norm holds whole. Codes are in WHO and SHORT. Run it again after a rebuild of the text: it overwrites the files.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
from legal_aid_zp_k10_norms import quote, unit_of  # noqa: E402
from state_police_officers_norms import MODALITY  # noqa: E402

CORPUS = HERE.parents[1] / "corpus"
ACTS = {"canton-10/zakon-o-socijalnoj-skrbi": ["law_1_92", "law_93_243"],
        "canton-10/naputak-za-primjenu-zakona-o-socijalnoj-skrbi": ["instruction"],
        "canton-10/odluka-o-visini-osnovice-pomoci-za-uzdrzavanje": ["decision"]}
WHO = {
    "LAW": "this Law", "INS_": "this Instruction", "DEC_": "this Decision",
    "CSW": "centre for social work (centar za socijalnu skrb)", "INST": "social protection institution (ustanova socijalne skrbi)",
    "HOME": "social protection home (dom socijalne skrbi)", "CARE": "centre for help and care (centar za pomoć i njegu)",
    "BEN": "beneficiary (korisnik)", "APP": "applicant (podnositelj zahtjeva)", "SF": "single person, family member or family (samac, član obitelji ili obitelj)",
    "MIN": "Minister (ministar nadležan za poslove socijalne skrbi)", "MRY": "Ministry (ministarstvo nadležno za poslove socijalne skrbi)",
    "GOV": "Government of the Canton (Vlada Hercegbosanske županije)", "CAN": "canton (Županija)", "MUN": "municipality (općina)",
    "FND": "founder of the institution (osnivač)", "DCS": "director of the centre for social work (ravnatelj centra za socijalnu skrb)",
    "DHO": "director of the home (ravnatelj doma)", "EXP": "expert workers (stručni djelatnici)", "INS": "inspector (inspektor)",
    "IND": "person independently performing social protection work (fizička osoba koja samostalno obavlja socijalnu skrb)",
    "MA": "maintenance aid (pomoć za uzdržavanje)", "OTA": "one-off aid (jednokratna pomoć)",
    "ALW": "allowance for help and care (doplatak za pomoć i njegu)", "HHC": "help and care at home (pomoć i njega u kući)",
    "OUT": "care outside one's own family (skrb izvan vlastite obitelji)",
    "LN": "legal or natural person", "RP": "responsible person of the legal person",
}
SHORT = {
    "&PAS": "the text names no actor (passive)",
    "&FED": "federal law on social protection", "&ZUP": "Zakon o upravnom postupku", "&ZUS": "Zakon o ustanovama",
    "&FOS": "Zakon o udomiteljstvu (FBiH)", "&LAW": "Zakon o socijalnoj skrbi (Kanton 10)",
    "&ODL": "Odluka o visini osnovice pomoći za uzdržavanje (Kanton 10)",
    "&KID": "beneficiaries of social protection: children (djeca)", "&ADT": "beneficiaries of social protection: adults (punoljetne osobe)",
    "&DIF": "help in overcoming special difficulties (pomaganje u prevladavanju posebnih teškoća)",
    "&NEED": "indispensable need for another person's permanent help and care (prijeka potreba pomoći i njege)",
    "&TRD": "children and adults trained for life and work", "&WAIT": "benefit while waiting for employment (novčana naknada za vrijeme čekanja na zaposlenje)",
    "&FOU": "municipality, religious community, humanitarian organisation, company, association and other domestic and foreign legal and natural person",
    "&GBH": "governing board of the home (upravno vijeće)", "&DCA": "director of the centre for help and care (ravnatelj)",
    "&APP": "approval for independent performance of social protection (odobrenje)",
    "&ASS": "associations of persons with disability (invalidske udruge)",
    "&SUP": "MRY and MUN", "&ADS": "in administrative supervision (upravni nadzor)",
    "&CoM": "CSW or MRY",
    "&OLD": "MH-3194 found a later decision in 3/25 (base 145 KM) that repeals this one; it is not yet in the corpus (MH-3512): do not read this as "
            "the base in force",
    "&MA": "the request is for maintenance aid", "&OA": "the request is for one-off aid from the cantonal budget or exceptional aid",
    "&F1": "fine_min_km=500; fine_max_km=3000", "&F3": "fine_min_km=300; fine_max_km=500",
} | {f"&P20{n}": f"st. {n} of the article by position, printed '({n + 2})'" for n in range(1, 5)} | {
    f"&P{n}": f"st. {n} of the article, which prints no number" for n in (1, 2, 3, 5, 6)}
KEYS = re.compile("|".join(sorted(map(re.escape, SHORT), key=len, reverse=True)))
MARK = re.compile(r"[•-] ")


def expand(text: str) -> str:
    return KEYS.sub(lambda m: SHORT[m.group(0)], text)


def addressee(text: str) -> str:
    return re.sub(r"(?<!\w)[A-Z]{2,4}_?(?!\w)", lambda m: WHO.get(m.group(0), m.group(0)), expand(text))


def act(slug: str) -> tuple[list[dict], list[dict]]:
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(CORPUS / slug / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    for name in ACTS[slug]:
        for line in (HERE / "k10_social_protection_norms" / f"{name}.txt").read_text(encoding="utf8").splitlines():
            if not line or line.startswith("#"):
                continue
            fields = [x.strip() for x in line.split("|")]
            if len(fields) > 8:
                raise SystemExit(f"{line[:60]}: {len(fields)} fields")
            cite, mod, who, action, conditions, values, spec, refs = (fields + [""] * 8)[:8]
            covered, cite = cite.startswith("*"), cite.lstrip("*")
            article, part, unit = unit_of(cite, acts)
            if re.fullmatch(r"#\d+", spec):
                items = [x for x in unit.split("\n")[1:] if MARK.match(x)]
                text = MARK.sub("", items[int(spec[1:]) - 1], count=1)
            else:
                text = re.sub(r"^2\) ", "", quote(unit, spec, cite))
            seen[part] = seen.get(part, 0) + 1
            pairs = [p.split("=", 1) for p in expand(values).split(";") if p.strip()]
            norms.append({
                "id": f"{slug}#{part}" + (f".{seen[part]}" if seen[part] > 1 else ""), "article": article, "modality": MODALITY[mod],
                "addressee": addressee(who), "action": expand(action),
                "conditions": [c.strip() for c in expand(conditions).split(";") if c.strip()],
                "values": {k.strip(): int(v) if v.strip().isdigit() else v.strip() for k, v in pairs},
                "refs": [expand(r.strip()) for r in refs.split(";") if r.strip()], "quote": text})
            if covered:
                key = article + (f" {cite.split('.')[1]}" if "¶" in cite else "")
                records.append({"provision": key, "status": "covered", "norms": [norms[-1]["id"]], "issue": "MH-3301",
                                "note": "Read: the norm's action or conditions hold every item of the list"})
    return norms, records


def main() -> int:
    bad = 0
    for slug in ACTS:
        norms, records = act(slug)
        for file, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
            if rows:
                (CORPUS / slug / file).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
        problems = check_norms.check(CORPUS / slug, CORPUS / slug / "norms.jsonl")
        bad += len(problems)
        print(f"{slug}: {len(norms)} norms; " + ("\n".join(problems) or "check_norms: no problem"))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
