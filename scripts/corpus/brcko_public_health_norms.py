#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the Brčko laws on infectious diseases and on the smoking ban (MH-3386).

  python3 scripts/corpus/brcko_public_health_norms.py

The norms are written by hand, after reading each article, in brcko_public_health_norms.txt ('@ <slug>' starts an act), one line per
norm: cite | modality | addressee | action | conditions | values | quote | further refs. Cites, codes, quotes and PASS work as in
brcko_judicial_commission_norms.py ('25.1.ta' is čl. 25 st. 1 tač. a, '65a' an inserted article); an item 'aa)' has no `tač.` form, so
'2.taa' is a norm on the paragraph, its action opening "(item aa)". '%' before a cite opens a list: its line gives the modality,
addressee, action (with {} for the item), conditions and values all items share, and each line '+ a | item | conditions | quote |
further refs' after it is the norm of item a). '*' before a cite writes a `covered` record (the norm names every item). Run it
again after a rebuild of the text: it overwrites both files.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import state_police_officers_norms as writer  # noqa: E402
import state_sanctions_bylaws_norms as state_bylaws  # noqa: E402

BRCKO = HERE.parents[1] / "corpus" / "brcko"
ISSUE = "MH-3386"
WHO = {
    "LAW": "this Law", "DB": "Brčko District (Distrikt)", "BODIES": "bodies and institutions of the District (organi i institucije Distrikta)",
    "SD": "Sub-department of Public Health (Pododjeljenje za javno zdravstvo)", "HSD": "head of the Sub-department of Public Health (šef Pododjeljenja)",
    "DEP": "Department of Health (Odjeljenje za zdravstvo i ostale usluge)", "HD": "head of the Department of Health (šef Odjeljenja za zdravstvo i ostale usluge)",
    "JZU": "health care institution (JZU Zdravstveni centar Brčko)", "HI": "health care institution (zdravstvena ustanova)",
    "HEAD": "head of health care institution (direktor)", "HW": "health worker (zdravstveni radnik)", "DOC": "health worker (doctor of medicine; doktor medicine)",
    "DDD": "authorised DDD contractor (ovlašteni izvođač DDD poslova: Pododjeljenje i JZU)", "INSP": "health inspector (nadležni inspektor / nadležna inspekcija)",
    "MAYOR": "Mayor (gradonačelnik)", "GOV": "government (Vlada Brčko distrikta BiH)", "POLICE": "Police of Brčko District (Policija)",
    "EMP": "employer (poslodavac)", "USER": "user of the facility (korisnik objekta)", "VET": "veterinary organisation (veterinarska organizacija)",
    "COM": "Commission for monitoring adverse events of immunisation (Komisija za praćenje neželjenih događaja imunizacije i hemoprofilakse)",
    "EXAM": "Commission for the special education exam (Komisija za polaganje ispita posebne edukacije)", "REF": "reference laboratory (referentna laboratorija)",
    "LP": "legal person carrying on a business activity (pravno lice)", "ENT": "entrepreneur (preduzetnik)", "RESP": "responsible person",
    "NP": "natural person (fizičko lice)", "ANY": "any person", "SICK": "person with an infectious disease (oboljelo lice)",
    "SUP": "person under sanitary supervision (lice pod sanitarnim nadzorom)", "TRAV": "traveller (putnik)",
    "OWN": "owner or user of the premises (vlasnik, odnosno korisnik prostora ili mjesta)", "COURT": "court",
}


def build(slug: str, lines: list[str]) -> None:
    folder = BRCKO / slug
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    rows, shared = [], None
    for line in lines:
        f = [x.strip() for x in line.split("|")] + [""] * 8
        if f[0].startswith("%"):
            shared = f[:6]
            shared[0] = f[0].lstrip("%")
        elif f[0].startswith("+ "):
            cite, mod, addr, action, conds, values = shared
            rows.append([f"{cite}.t{f[0][2:]}", mod, addr, (action or "{}").replace("{}", f[1]),
                         "; ".join(c for c in (conds, f[2]) if c), values, f[3], f[4]])
        else:
            rows.append(f[:8])
    for f in rows:
        cite = f[0].lstrip("*")
        m = re.fullmatch(r"(\d+a?)(?:\.(\d+))?(?:\.t([a-z]+))?", cite)
        if not m:
            raise SystemExit(f"{cite}: not a cite")
        art, st, tac = m.groups()
        article = f"čl. {art}"
        paragraphs = acts[article]
        if paragraphs[0].startswith("(1) ") != bool(st):
            raise SystemExit(f"{cite}: the article's paragraphs are {'' if not st else 'not '}numbered")
        found = [p for p in paragraphs if p.startswith(f"({st}) ")] if st else paragraphs
        if len(found) != 1:
            raise SystemExit(f"{cite}: no such paragraph")
        unit, action = found[0], f[3]
        if tac:
            unit = check_norms.list_item(unit, tac)
            if not unit:
                raise SystemExit(f"{cite}: no such item")
            unit = re.sub(r"^[a-z]+\)\s*", "", unit.strip()).rstrip(",;")
            if len(tac) > 1:
                action, tac = f"(item {tac}) {action}", None
        key = article + (f" st. {st}" if st else "") + (f" tač. {tac}" if tac else "")
        base = f"brcko/{slug}#cl-{art}" + (f"-{st}" if st else "") + (f"-t{tac}" if tac else "")
        seen[base] = seen.get(base, 0) + 1
        nid = base + (f".{seen[base]}" if seen[base] > 1 else "")
        quote = re.sub(r"^\(\d+\) ", "", writer.cut(unit, f[6], cite)).strip()
        values: dict = {}
        for pair in filter(None, (v.strip() for v in f[5].split(";"))):
            k, _, v = pair.partition("=")
            values[k] = int(v) if re.fullmatch(r"\d+", v) else v
        refs = state_bylaws.refs_of(quote, article) + [r.strip() for r in f[7].split(";") if r.strip()]
        # 'članu 8 stavu 1 tački d)' where the article prints no paragraph number
        refs = [re.sub(r"^(čl\. \d+) st\. 1\b", lambda r: r[0] if acts[r[1]][0].startswith("(1)") else r[1], r) for r in refs]
        for ref in refs:
            r = re.match(r"(čl\. \d+a?)(?: st\. (\d+))?(?: tač\. ([a-z]))?$", ref)
            if r:
                text = [p for p in acts.get(r[1], []) if not r[2] or p.startswith(f"({r[2]}) ")]
                if not text or r[3] and not check_norms.list_item("\n".join(text), r[3]):
                    raise SystemExit(f"{cite}: the reference {ref} does not exist")
        conditions = [re.sub("^PASS$", "the text names no actor (passive)", c.strip()) for c in f[4].split(";") if c.strip()]
        norms.append({"id": nid, "article": key, "modality": writer.MODALITY[f[1]], "addressee": writer.who(f[2]), "action": action,
                      "conditions": conditions, "values": values, "refs": [r for r in dict.fromkeys(refs) if r != key], "quote": quote})
        if f[0].startswith("*"):
            records.append({"provision": key, "status": "covered", "norms": [nid],
                            "note": f"Read in {ISSUE}: the norm names every item of the list", "issue": ISSUE})
    order = {a: i for i, a in enumerate(acts)}
    norms.sort(key=lambda n: order[re.match(r"čl\. \d+a?", n["article"])[0]])   # stable: the file's order within an article
    for name, out in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        if out:
            (folder / name).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in out), encoding="utf8")
        else:
            (folder / name).unlink(missing_ok=True)
    print(f"{slug}: {len(norms)} norms, {len(records)} coverage records")


def main() -> int:
    writer.WHO = WHO
    acts: dict[str, list[str]] = {}
    for line in (HERE / "brcko_public_health_norms.txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("@ "):
            acts[slug := line[2:]] = []
        elif line and not line.startswith("#"):
            acts[slug].append(line)
    problems = []
    for slug, lines in acts.items():
        build(slug, lines)
        problems += check_norms.check(BRCKO / slug, BRCKO / slug / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
