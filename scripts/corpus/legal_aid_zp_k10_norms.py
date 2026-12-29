#!/usr/bin/env python3
"""Writes norms.jsonl of the laws on free legal aid of Županija Posavska (6/20) and Kanton 10 (9/16) and of their rulebooks on
records (1/22, 4/17) (MH-2950).

  python3 scripts/corpus/legal_aid_zp_k10_norms.py

The norms are written by hand, after reading each article, in legal_aid_zp_k10_norms/*.txt, one line per norm:
cite | modality | addressee | action | conditions | values | quote | refs. A cite is article.paragraph.item ('7..a': an item of an
article without numbered paragraphs); '28.¶2' is the second paragraph of an article whose printed number no 'st.' reaches, cited
as the article; 'F3a' is the form 'Obrazac 3a'. Addressee codes are in WHO, texts that recur in SHORT. A quote left out is the
whole provision; '^' is its first line (the lead-in of a list), 'a...b' cuts it, 'a' runs to the end of the line, ' … ' joins
pieces. Run it again after a rebuild of the text: it overwrites the files.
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
ACTS = {"zp-law": "canton-posavski/zakon-o-pruzanju-besplatne-pravne-pomoci",
        "zp-rulebook": "canton-posavski/pravilnik-o-nacinu-vodjenja-i-sadrzaju-evidencije-o-pruzenoj-pravnoj-pomoci",
        "k10-law": "canton-10/zakon-o-pruzanju-besplatne-pravne-pomoci",
        "k10-rulebook": "canton-10/pravilnik-o-obrascima-nacinu-vodjenja-i-sadrzaju-evidencija-o-pruzenoj-besplatnoj-pravnoj-pomoci"}
WHO = {
    "LAW": "this Law", "RUL": "this Rulebook",
    "INS": "Cantonal Legal Aid Institute (Županijski zavod za pružanje pravne pomoći)",
    "DIR": "director of the Institute (direktor Zavoda)",
    "REP": "legal aid representative (pravni zastupnik)", "BEN": "legal aid beneficiary (korisnik besplatne pravne pomoći)",
    "AP": "applicant for legal aid (podnositelj zahtjeva)",
    "ADU": "adult members of the applicant's family household (punoljetni članovi obiteljskog kućanstva)",
    "MIN": "cantonal minister of justice and administration (ministar pravosuđa i uprave)",
    "MOJ": "Ministry of Justice and Administration of the canton (Ministarstvo pravosuđa i uprave)",
    "FLA": "free legal aid (besplatna pravna pomoć)", "RFLA": "right to free legal aid (pravo na besplatnu pravnu pomoć)",
    "POOR": "person of poor means (osoba lošeg imovinskog stanja)",
    "UNJ": "unjustified conduct of proceedings (neopravdano vođenje postupka)",
    "ABU": "abuse of the right to free legal aid (zloupotreba prava na besplatnu pravnu pomoć)",
    "DEC": "decision granting free legal aid (rješenje o odobrenoj besplatnoj pravnoj pomoći)",
    "BODL": "authorities and legal persons (tijela i pravne osobe)",
    "CLK": "office-work employee of the Institute (namještenik Zavoda zadužen za kancelarijsko poslovanje)",
}
WHO_IN = {"zp-law": {"DIR": "director of the Institute (rukovoditelj Zavoda; direktor Zavoda)"},
          "zp-rulebook": {"DIR": "director of the Institute (ravnatelj Zavoda)",
                          "CLK": "employees of the Institute who keep the registers (namještenici Zavoda)"}}
SHORT = {
    "&PAS": "the text names no actor (passive)",
    "&ST": "has the right to free legal aid on the ground of status",
    "&SEC": "not where, as defence counsel, they are released from the duty by the express or tacit approval of the party; not where the "
            "defence counsel suspects that a serious criminal offence is about to be committed; not where a lawsuit is started to recover the "
            "costs and expenses the party caused the Institute by falsely presenting their means",
    "&QUAL": "have higher education in law (level VII, or a Bologna cycle: the first with at least 240 ECTS credits, the second or the third), "
             "have passed the bar exam (pravosudni ispit) and have three years of work experience in legal work after passing it",
    "&QV": "ects_min=240; experience_years_min=3",
}


def expand(text: str) -> str:
    return re.sub(r"&[A-Z]+", lambda m: SHORT[m.group(0)], text)


def unit_of(cite: str, acts: dict) -> tuple[str, str, str]:
    """(article field, id part, text) of a cite."""
    if cite.startswith("F"):
        name = f"Obrazac {cite[1:]}"
        return name, f"obrazac-{cite[1:]}", "\n".join(acts[name])
    n, st, item = (cite.split(".") + ["", ""])[:3]
    paragraphs = acts[f"čl. {n}"]
    if bool(st) != (len(paragraphs) > 1):
        raise SystemExit(f"{cite}: {len(paragraphs)} paragraphs")
    if st.startswith("¶"):
        if check_norms.paragraph(paragraphs, "1") == paragraphs[int(st[1:]) - 1]:
            raise SystemExit(f"{cite}: 'st.' reaches this paragraph")
        return f"čl. {n}", f"cl-{n}", paragraphs[int(st[1:]) - 1]
    unit = check_norms.paragraph(paragraphs, st) if st else paragraphs[0]
    if item:
        unit = check_norms.list_item_match(unit, item)[1].strip()
    return (f"čl. {n}" + (f" st. {st}" if st else "") + (f" tač. {item}" if item else ""),
            f"cl-{n}" + (f"-{st}" if st else "") + (f"-t{item}" if item else ""), unit)


def quote(unit: str, spec: str, cite: str) -> str:
    if spec == "^":
        spec = unit.split("\n")[0]
        unit = spec
        spec = ""
    text = " … ".join(cut(unit, piece, cite) for piece in spec.split(" … "))
    return re.sub(r"^\([\dl]+\) ", "", text)


def build(name: str, slug: str) -> list[str]:
    folder = CORPUS / slug
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    who = WHO | WHO_IN.get(name, {})
    norms, seen = [], {}
    for line in (HERE / "legal_aid_zp_k10_norms" / f"{name}.txt").read_text(encoding="utf8").splitlines():
        if not line or line.startswith("#"):
            continue
        fields = [x.strip() for x in line.split("|")]
        if len(fields) > 8:
            raise SystemExit(f"{line[:60]}: {len(fields)} fields")
        cite, mod, addressee, action, conditions, values, spec, refs = (fields + [""] * 8)[:8]
        article, part, unit = unit_of(cite, acts)
        seen[part] = seen.get(part, 0) + 1
        pairs = [p.split("=", 1) for p in expand(values).split(";") if p.strip()]
        norms.append({
            "id": f"{slug}#{part}" + (f".{seen[part]}" if seen[part] > 1 else ""), "article": article, "modality": MODALITY[mod],
            "addressee": who.get(addressee, addressee), "action": expand(action),
            "conditions": [c.strip() for c in expand(conditions).split(";") if c.strip()],
            "values": {k.strip(): int(v) if v.strip().isdigit() else v.strip() for k, v in pairs},
            "refs": [r.strip() for r in refs.split(";") if r.strip()], "quote": quote(unit, spec, cite)})
    (folder / "norms.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in norms), encoding="utf8")
    problems = check_norms.check(folder, folder / "norms.jsonl")
    print(f"{name}: {len(norms)} norms; " + ("\n".join(problems) or "check_norms: no problem"))
    return problems


if __name__ == "__main__":
    sys.exit(1 if [p for name, slug in ACTS.items() for p in build(name, slug)] else 0)
