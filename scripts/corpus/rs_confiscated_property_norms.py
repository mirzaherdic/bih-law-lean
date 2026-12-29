#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the three RS rulebooks under the law on the confiscation of property derived from
crime (91/20, 21/19 and 100/18; rs_confiscated_property_bylaws.py; MH-2952).

  python3 scripts/corpus/rs_confiscated_property_norms.py

The norms are written by hand, after reading each article, in rs_confiscated_property_norms/{management,records,card}.txt, one line
per norm: cite | modality | addressee | action | conditions | values | quote | further refs. `cite` is '14.2.1' (čl. 14 st. 2
tač. 1; '7..1' is čl. 7 tač. 1 of an article of one paragraph, 'P1' the entry Prilog 1); '*' before it writes a `covered` record,
because the norm names every item. A quote left out is the whole provision, 'a...b' runs from the words a to the words b, 'a' alone
to the end of its line. Codes are in WHO and SHORT. The articles of the rulebook a quote cites, the Law and the Criminal Code become
refs. The script overwrites both files: run it again after a rebuild of the text.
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
ISSUE = "MH-2952"
ACTS = {
    "management": "pravilnik-o-nacinu-obavljanja-poslova-upravljanja-oduzetom-imovinom",
    "records": "pravilnik-o-sadrzini-i-nacinu-sacinjavanja-zapisnika-i-sadrzini-i-nacinu-vodjenja-evidencija-o-poslovima-"
               "agencije-za-upravljanje-oduzetom-imovinom",
    "card": "pravilnik-o-sadrzaju-i-izgledu-legitimacije-za-zaposlene-u-agenciji-za-upravljanje-oduzetom-imovinom",
}
WHO = {
    "RB": "this Rulebook", "AG": "Agency for the Management of Confiscated Property (Agencija)",
    "DIR": "director of the Agency (direktor Agencije)", "OA": "official of the Agency (službenik Agencije)",
    "OST": "official of the Agency in charge of the property in storage (službenik Agencije zadužen za imovinu u skladištu)",
    "OPO": "official of the Agency who receives mail (službenik Agencije za prijem pošte)",
    "EMP": "employees of the Agency and members of their immediate family (zaposleni u Agenciji i članovi njihove uže porodice)",
    "COM": "sale commission (komisija za sprovođenje postupka prodaje)", "PC": "president of the commission (predsjednik komisije)",
    "CL": "lease commission (komisija za sprovođenje postupka davanja u zakup)",
    "CD": "commission supervising the destruction (komisija za nadzor nad uništenjem)",
    "KP": "natural or legal person entrusted with keeping or maintenance (fizičko ili pravno lice)",
    "AP": "applicant for the public bidding (podnosilac prijave)", "BD": "bidder (ponuđač)", "BB": "best bidder (najbolji ponuđač)",
    "SB": "second-ranked bidder (drugoplasirani ponuđač)", "PP": "price proposer (predlagač cijene)",
    "BPP": "best price proposer (najbolji predlagač cijene)", "BUY": "buyer (kupac)", "OW": "owner (vlasnik)", "LES": "lessee (zakupac)",
    "XL": "person claiming to be an existing lessee (lice koje tvrdi da je već postojeći zakupac)",
    "REQ": "body or institution requesting use (podnosilac zahtjeva)", "USE": "user of the immovable (korisnik)",
    "RET": "person to whom the property is returned (lice kojem se vraća imovina)", "GOV": "Government of RS (Vlada Republike Srpske)",
    "CARD": "identity card (legitimacija)", "CASE": "case of the card (povez, etui)", "H": "holder of the card (imalac legitimacije)",
    "GU": "organisational unit of the Agency for legal and general affairs (organizaciona jedinica za pravne i opšte poslove)",
}
SHORT = {
    "NOTM": ["permanently confiscated by a final court decision", "not managed by the Agency under a decision on temporary confiscation"],
    "INM": ["permanently confiscated by a final court decision", "already managed by the Agency under a decision on temporary confiscation"],
}
LAW = "Zakon o oduzimanju imovine koja je proistekla izvršenjem krivičnog djela"
CODE = "Krivični zakonik Republike Srpske"
N = r"\d+\.?(?!\))"
NUMS = rf"{N}(?:(?:, | и | или члана ){N})*"
ITEMS = r"\d+\)(?:(?:, | и )\d+\))*"
# 'чл. 4, 5. и 6.', 'члана 64. став 3. тачка 7)', 'члана 13. став 1. т. 1), 2) и 5)', 'чл. од 83. до 85. Кривичног законика'
CITED = re.compile(rf"\b(?:члан\w*|чл\.) (?:од )?(?P<a>{NUMS})(?: до \d+\.)?(?: (?:став\w*|ст\.) (?P<s>{NUMS}))?(?: (?:тачк\w*|т\.) (?P<t>{ITEMS}))?")
OWN = re.compile(rf"\b(?:став\w*|ст\.) (?P<s>{NUMS})(?: (?:тачк\w*|т\.) (?P<t>{ITEMS}))?(?: и става (?P<s2>{N}))? ов(?:ог|им|ом) члан")
OWN_ITEM = re.compile(rf"\b(?:тачк\w*|т\.) (?P<t>{ITEMS}) ов(?:ог|им|ом) став")
OTHER_ACT = re.compile(r" (?:Кривичног законика|Закона)\b")


def refs_of(text: str, article: str, key: str) -> list[str]:
    found = []

    def add(pos: int, art: str, sts: str | None, items: str | None) -> None:
        for s in re.findall(r"\d+", sts or "") or [""]:
            for t in re.findall(r"\d+", items or "") or [""]:
                found.append((pos, art + (f" st. {s}" if s else "") + (f" tač. {t}" if t else "")))
    for m in CITED.finditer(text):
        if not OTHER_ACT.match(text, m.end()):
            for a in re.findall(r"\d+", m["a"]):
                add(m.start(), f"čl. {a}", m["s"], m["t"])
    for m in OWN.finditer(text):
        add(m.start(), article, m["s"], m["t"])
        if m["s2"]:
            add(m.start(), article, m["s2"], None)
    for m in OWN_ITEM.finditer(text):
        add(m.start(), re.sub(r" tač\. .*", "", key), None, m["t"])
    refs = [r for _, r in sorted(found, key=lambda f: f[0]) if r != key]
    if re.search(r"\bЗакон(?:а|у|ом)?\b", text):   # "Закон" is the defined term of the three rulebooks
        refs.append(LAW)
    if "Кривичног законика" in text or "Кривичном законику" in text:
        refs.append(CODE)
    return refs


def build(source: str, slug: str) -> list[str]:
    folder = RS / slug
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    for line in (HERE / "rs_confiscated_property_norms" / f"{source}.txt").read_text(encoding="utf8").split("\n"):
        if not line or line.startswith("#"):
            continue
        fields = [x.strip() for x in line.split("|")]
        if not 4 <= len(fields) <= 8:
            raise SystemExit(f"{line[:60]}: {len(fields)} fields")
        cite, mod, who, action, conditions, values, spec, more = (fields + [""] * 8)[:8]
        covered, cite = cite.startswith("*"), cite.lstrip("*")
        if cite[0] == "P":
            article = key = f"Prilog {cite[1:]}"
            base, unit = f"rs/{slug}#prilog-{cite[1:]}", "\n".join(acts[article])
        else:
            n, st, item = (cite.split(".") + ["", ""])[:3]
            article, paragraphs = f"čl. {n}", acts[f"čl. {n}"]
            if bool(st) != (len(paragraphs) > 1 or paragraphs[0].startswith("(1)")):
                raise SystemExit(f"{cite}: {len(paragraphs)} paragraphs")
            key = article + (f" st. {st}" if st else "") + (f" tač. {item}" if item else "")
            unit = check_norms.paragraph(paragraphs, st) if st else paragraphs[0]
            if unit is None:
                raise SystemExit(f"{cite}: no such paragraph")
            if item:
                unit = check_norms.list_item_match(unit, item)[1].strip().rstrip(";,")
            base = f"rs/{slug}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
        seen[base] = seen.get(base, 0) + 1
        nid = base + (f".{seen[base]}" if seen[base] > 1 else "")
        quote = re.sub(r"^\(\d+\) ", "", cut(unit, spec, cite))
        pairs = [p.split("=", 1) for p in values.split(";") if p.strip()]
        norms.append({
            "id": nid, "article": key, "modality": MODALITY[mod],
            "addressee": "; ".join(WHO.get(w.strip(), w.strip()) for w in who.split(";")), "action": action,
            "conditions": [c for part in conditions.split(";") if part.strip() for c in SHORT.get(part.strip(), [part.strip()])],
            "values": {k.strip(): int(v) if v.strip().isdigit() else v.strip() for k, v in pairs},
            "refs": list(dict.fromkeys(refs_of(quote, article, key) + [r.strip() for r in more.split(";") if r.strip()])),
            "quote": quote})
        if covered:
            records.append({"provision": key, "status": "covered", "norms": [nid],
                            "note": f"Read in {ISSUE}: the norm's action names every item of the list", "issue": ISSUE})
    for name, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        (folder / name).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
    problems = check_norms.check(folder, folder / "norms.jsonl")
    print(f"{source}: {len(norms)} norms, {len(records)} coverage records; " + ("\n".join(problems) or "check_norms: no problem"))
    return problems


if __name__ == "__main__":
    sys.exit(1 if [p for source, slug in ACTS.items() for p in build(source, slug)] else 0)
