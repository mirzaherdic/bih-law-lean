#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the RS law on infectious diseases (90/17 to 63/22): čl. 1 to 38 (MH-3365), čl. 39 to 67 (MH-3369).

  python3 scripts/corpus/rs_infectious_diseases_norms.py

The norms are written by hand, after reading each article, in rs_infectious_diseases_norms.txt, one line per norm:
cite | modality | addressee | action | conditions | values | quote | further refs. Cites are '11.3.t2' (čl. 11 st. 3 tač. 2) or, in an article
of one paragraph, '8.t4'. '%' before a cite opens a list: its line gives the modality, addressee, action (with {} for the item), conditions
and values all items share, and each line '+ 2 | item | conditions | quote | further refs' after it is the norm of item 2. '*' before a cite
or an item number writes a `covered` record (the norm names every item of the list inside it). A quote left out is the whole provision; 'a...b' runs
from the words a to the words b of it. The provisions the quote cites become refs. PASS: the text names no actor; A: a provision the
law 63/22 wrote; B: one 98/20 wrote; D: one whose words are the decree 42/20 in the edition in the language of the Bosniak people. Run it again after a rebuild of the text: it overwrites both files.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
from rs_hunting_norms import refs_of, value  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

ACT = "rs/zakon-o-zastiti-stanovnistva-od-zaraznih-bolesti"
FOLDER = HERE.parents[1] / "corpus" / ACT
NOTES = {"PASS": "the text names no actor (passive)",
         "A": "as written by the amending law 63/22 (published 5. 7. 2022)",
         "B": "as inserted by the amending law 98/20",
         "D": "as written by the decree with the force of law 42/20: the quote is the gazette's edition in the language of the Bosniak people put in Cyrillic, not the Serbian text"}
WHO = {
    "LAW": "this Law", "BODIES": "bodies of Republika Srpska and of local self-government units (republički organi i organi jedinice lokalne samouprave)",
    "LSG": "local self-government unit (jedinica lokalne samouprave)", "LSA": "Assembly of the local self-government unit (skupština jedinice lokalne samouprave)",
    "M": "minister (ministar zdravlja i socijalne zaštite)", "GOV": "government (Vlada Republike Srpske)", "RS": "Republika Srpska",
    "IPH": "institute of public health (Institut za javno zdravstvo RS)", "VI": "veterinary institute (Veterinarski institut Republike Srpske „Dr Vaso Butozan“)",
    "HI": "health care institution (zdravstvena ustanova)", "PHI": "health care institution (public, with microbiological services; javna zdravstvena ustanova)",
    "DZ": "health care institution (dom zdravlja)", "HES": "health care institution (hygienic-epidemiological service of the dom zdravlja)",
    "INF": "health care institution (hospital unit for infectology)", "HEAD": "head of health care institution (direktor)",
    "HW": "health worker (zdravstveni radnik)", "DOC": "health worker (doctor of medicine; doktor medicine)",
    "DDD": "authorised DDD contractor (ovlašćeni izvođač)", "INSP": "health inspector (nadležna inspekcija / zdravstveni inspektor)",
    "EMP": "employer (poslodavac)", "USER": "user of the facility (korisnik objekta)", "VET": "veterinary organisation (veterinarska organizacija)",
    "COM": "Commission for monitoring adverse events of immunisation and chemoprophylaxis (Komisija za praćenje neželjenih događaja imunizacije i hemioprofilakse)",
    "EXAM": "Commission for the special education exam (Komisija za polaganje ispita posebne edukacije)", "REF": "reference laboratory (referentna laboratorija)",
    "ZOO": "Commission for the control of zoonoses of Republika Srpska (Komisija za kontrolu zoonoza)",
    "LP": "legal person (pravno lice)", "ENT": "entrepreneur (preduzetnik)", "NP": "natural person (fizičko lice)", "ANY": "any person",
    "SICK": "person with an infectious disease (oboljelo lice)", "SUP": "person under sanitary supervision (lice pod sanitarnim nadzorom)",
    "MIN": "ministry (Ministarstvo zdravlja i socijalne zaštite RS)", "MUP": "ministry (Ministarstvo unutrašnjih poslova RS)", "KP": "communal police (komunalna policija)",
    "MAYOR": "mayor or head of municipality (gradonačelnik, odnosno načelnik opštine)", "HINSP": "health inspector (zdravstveni inspektor)",
    "CI": "competent inspector (nadležni inspektor)", "HIN": "health inspectorate (zdravstvena inspekcija)", "FIN": "food inspectorate (inspekcija za hranu)",
    "VIN": "veterinary inspectorate (veterinarska inspekcija)",
}
LETTERED = re.compile(r"\bчлан\w* (\d+)а\b\.?(?: став (\d+)\.?)?")


def references(quote: str, art: str, texts: dict) -> list[str]:
    """The provisions the quote cites: refs_of reads no lettered article ('члана 50а.'); 'члан 20. став 1. тачка 8)' of an
    article with one unnumbered paragraph is čl. 20 tač. 8."""
    out = [r.replace("čl. 999", f"čl. {art}") for r in refs_of(LETTERED.sub("", quote), "999")] + [f"čl. {n}a" + (f" st. {s}" if s else "") for n, s in LETTERED.findall(quote)]
    return [re.sub(r" st\. 1(?= |$)", "", r) if not texts.get(r.split(" st.")[0].split(" tač.")[0], ["(1) "])[0].startswith("(1) ") else r for r in out]


def rows_of(lines: list[str]) -> list[list[str]]:
    rows, shared = [], []
    for line in lines:
        f = [x.strip() for x in line.split("|")] + [""] * 8
        if f[0].startswith("%"):
            shared = [f[0][1:], *f[1:6]]
        elif f[0].startswith("+ "):
            cite, mod, addr, action, conds, values = shared
            star = "*" if f[0][2:].startswith("*") else ""
            rows.append([f"{star}{cite}.t{f[0][2:].lstrip('*')}", mod, addr, (action or "{}").replace("{}", f[1]),
                         "; ".join(c for c in (conds, f[2]) if c), values, f[3], f[4]])
        else:
            rows.append(f[:8])
    return rows


def main() -> int:
    texts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(FOLDER / "articles.jsonl", encoding="utf8"))}
    lines = (HERE / "rs_infectious_diseases_norms.txt").read_text(encoding="utf8").split("\n")
    norms, records, seen = [], [], {}
    for f in rows_of([x for x in lines if x and not x.startswith("#")]):
        cite, mod, who, action, conds, values, spec, more = f
        m = re.fullmatch(r"(\d+a?)(?:\.(\d+))?(?:\.t(\d+))?", cite.lstrip("*"))
        if not m:
            raise SystemExit(f"{cite}: not a cite")
        art, st, tac = m.groups()
        article, paragraphs = f"čl. {art}", texts[f"čl. {art}"]
        if paragraphs[0].startswith("(1) ") != bool(st):
            raise SystemExit(f"{cite}: the article's paragraphs are {'' if not st else 'not '}numbered")
        (unit,) = [p for p in paragraphs if p.startswith(f"({st}) ")] if st else paragraphs
        if tac:
            unit = check_norms.list_item(unit, tac)
            if not unit:
                raise SystemExit(f"{cite}: no such item")
            unit = re.sub(r"^\d+\)\s*", "", unit.strip()).rstrip(",;")
        key = article + (f" st. {st}" if st else "") + (f" tač. {tac}" if tac else "")
        base = f"{ACT}#cl-{art}" + (f"-{st}" if st else "") + (f"-t{tac}" if tac else "")
        seen[base] = seen.get(base, 0) + 1
        nid = base + (f".{seen[base]}" if seen[base] > 1 else "")
        quote = re.sub(r"^\(\d+\) ", "", cut(unit, spec, cite)).strip()
        refs = references(quote, art, texts) + [r.strip() for r in more.split(";") if r.strip()]
        for ref in refs:
            r = re.fullmatch(r"(čl\. \d+a?)(?: st\. (\d+))?(?: tač\. (\d+))?", ref)
            if r:
                text = [p for p in texts.get(r[1], []) if not r[2] or p.startswith(f"({r[2]}) ")]
                if not text or r[3] and not check_norms.list_item("\n".join(text), r[3]):
                    raise SystemExit(f"{cite}: the reference {ref} does not exist")
        norms.append({"id": nid, "article": key, "modality": MODALITY[mod], "addressee": "; ".join(WHO.get(w.strip(), w.strip()) for w in who.split(";")),
                      "action": action, "conditions": [NOTES.get(c.strip(), c.strip()) for c in conds.split(";") if c.strip()],
                      "values": {k.strip(): value(v.strip()) for k, v in (p.split("=", 1) for p in values.split(";") if p.strip())},
                      "refs": [r for r in dict.fromkeys(refs) if r != key], "quote": quote})
        if cite.startswith("*"):
            issue = "MH-3365" if int(re.match(r"\d+", art)[0]) < 39 else "MH-3369"
            records.append({"provision": key, "status": "covered", "norms": [nid], "note": f"Read in {issue}: the norm names every item of the list",
                            "issue": issue})
    order = {a: i for i, a in enumerate(texts)}
    norms.sort(key=lambda n: order[re.match(r"čl\. \d+a?", n["article"])[0]])
    for name, out in (("norms", norms), ("coverage", records)):
        (FOLDER / f"{name}.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in out), encoding="utf8")
    problems = check_norms.check(FOLDER, FOLDER / "norms.jsonl")
    print("\n".join(problems) or f"{ACT}: {len(norms)} norms, {len(records)} coverage records; check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
