#!/usr/bin/env python3
"""Writes norms.jsonl of the RS law on nature protection (49/24) (MH-2902).

  python3 scripts/corpus/rs_nature_protection_norms.py

The norms are written by hand, after reading each article, in rs_nature_protection_norms.txt, one line per norm: cite | modality |
addressee | action | conditions | values | quote | further refs. The format is that of rs_confiscation_corruption_norms.py; codes are
in WHO, repeated conditions, values and refs in SHORT. A quote left out is the whole provision, items included. The script overwrites
norms.jsonl, so run it again after a rebuild of the text.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
from rs_confiscation_corruption_norms import refs_of  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

SLUG = "zakon-o-zastiti-prirode"
FOLDER = HERE.parents[1] / "corpus" / "rs" / SLUG
WHO = {
    "LAW": "this Law", "ANY": "any person", "AUTH": "competent authority", "PARTY": "party", "APP": "applicant (podnosilac zahtjeva)",
    "COMP": "competent authority", "COURT": "court",
    "MIN": "Ministry (Ministarstvo za prostorno uređenje, građevinarstvo i ekologiju)", "MR": "Minister (ministar)",
    "MA": "Ministry of Agriculture, Forestry and Water Management (Ministarstvo poljoprivrede, šumarstva i vodoprivrede)",
    "INS": "Institute (Republički zavod za zaštitu kulturno-istorijskog i prirodnog nasljeđa)",
    "GOV": "Government of RS (Vlada Republike Srpske)", "NA": "National Assembly of RS (Narodna skupština)", "RS": "Republika Srpska",
    "LG": "local self-government unit (jedinica lokalne samouprave)", "ASM": "assembly of the local self-government unit (skupština jedinice lokalne samouprave)",
    "MLB": "Ministry and bodies of local self-government units",
    "GEO": "Republic Administration for Geodetic and Property-Law Affairs (Republička uprava za geodetske i imovinsko-pravne poslove)",
    "BODY": "body competent to declare the protected area (nadležni organ, čl. 60)", "MGR": "manager of the protected area (Upravljač)",
    "DEV": "project developer (nosilac projekta)", "SCI": "expert or scientific institution (stručna i/ili naučna ustanova)",
    "PERS": "legal person, entrepreneur or natural person", "PERSA": "legal persons, entrepreneurs and natural persons",
    "PERSD": "legal person, entrepreneur or natural person, or project developer (nosilac projekta)",
    "GS": "guard service (čuvarska služba)", "GUARD": "guard of the protected area (čuvar)", "INSP": "competent inspector (nadležni inspektor)",
    "LP": "legal person", "RP": "responsible person", "EN": "entrepreneur (preduzetnik)", "NP": "natural person",
}
_84 = "the case has a justified public interest; the exception does not harm the survival of populations of strictly protected wild species in a favourable status in their natural range"
SHORT = {
    "F1": "fine_min_km=8000; fine_max_km=40000", "F2": "fine_min_km=4000; fine_max_km=30000",
    "Y1": "deadline_years=1; deadline_from=entry into force of this Law",
    "PA30": "deadline_days=30; deadline_from=entry into force of the Protection Act",
    "EX84": "except under a permit of čl. 84", "PI": _84, "PI84": _84 + "; part of the individuals is returned to natural habitats",
    "NP107": "; ".join(f"čl. 107 st. 1 tač. {i}" for i in range(2, 25) if i not in (14, 16)),
}


def split(text: str) -> list[str]:
    return [x.strip() for x in SHORT.get(text, text).split(";") if x.strip()]


def main() -> int:
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(FOLDER / "articles.jsonl", encoding="utf8"))}
    norms, seen = [], {}
    for line in (HERE / "rs_nature_protection_norms.txt").read_text(encoding="utf8").split("\n"):
        if not line or line.startswith("#"):
            continue
        fields = [x.strip() for x in line.split("|")]
        if len(fields) > 8:
            raise SystemExit(f"{line[:60]}: {len(fields)} fields")
        cite, mod, who, action, conditions, values, spec, more = (fields + [""] * 8)[:8]
        n, st, item = (cite.split(".") + ["", ""])[:3]
        article, paragraphs = f"čl. {n}", acts[f"čl. {n}"]
        if bool(st) != (len(paragraphs) > 1):
            raise SystemExit(f"{cite}: {len(paragraphs)} paragraphs")
        key = article + (f" st. {st}" if st else "") + (f" tač. {item}" if item else "")
        unit = check_norms.paragraph(paragraphs, st) if st else paragraphs[0]
        if item:
            unit = check_norms.list_item_match(unit, item)[1].strip()
        base = f"rs/{SLUG}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
        seen[base] = seen.get(base, 0) + 1
        quote = re.sub(r"^\(\d+\) ", "", cut(unit, spec, cite))
        norms.append({
            "id": base + (f".{seen[base]}" if seen[base] > 1 else ""), "article": key, "modality": MODALITY[mod],
            "addressee": "; ".join(WHO.get(w.strip(), w.strip()) for w in who.split(";")), "action": action, "conditions": split(conditions),
            "values": {k.strip(): int(v) if v.strip().isdigit() else v.strip() for k, v in (p.split("=", 1) for p in split(values))},
            "refs": list(dict.fromkeys([r for r in refs_of(quote, article) if r != key] + split(more))), "quote": quote})
    (FOLDER / "norms.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in norms), encoding="utf8")
    problems = check_norms.check(FOLDER, FOLDER / "norms.jsonl")
    print(f"{len(norms)} norms; " + ("\n".join(problems) or "check_norms: no problem"))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
