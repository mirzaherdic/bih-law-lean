#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the state decision implementing the customs policy law, 13/19 (MH-2246).

  python3 scripts/corpus/state_customs_decision_norms.py

The norms are written by hand, after reading each article, in state_customs_decision_norms_<from>_<to>.txt, one file per run of
articles, in the form of state_customs_policy_norms.py, which reads them; here only the act, the addressee codes and the
references differ. MH-2247 to MH-2250 add their files, nothing else is needed: the script reads every such file in article
order. 'Zakon' in a quote is the law 58/15; an annex the quote names is added as 'Prilog N'.

The condition '@' is SUMMARY: the provision, so far as it relates to the summary declarations, applies from a day not known
(čl. 566 st. 2). The articles that paragraph names whole (SUSPENDED) get their own condition without being marked.

While an article of the excerpt has no norm, meta.json carries `norms_partial`; with the last part the script removes it.
Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import state_customs_policy_norms as form  # noqa: E402

SLUG = "odluka-o-provodjenju-zakona-o-carinskoj-politici-u-bosni-i-hercegovini"
FOLDER = HERE.parents[1] / "corpus" / "state" / SLUG
LAW = "Zakon o carinskoj politici u BiH"
DAY = "only from the day of čl. 279 st. 2 tač. a of the Zakon o carinskoj politici u BiH, not known here (čl. 566 st. 2)"
SUSPENDED = {*range(103, 115), 452, *range(491, 497)}
WHOLE = f"applies {DAY}"
SUMMARY = f"so far as it relates to the entry or exit summary declaration, applies {DAY}"
WHO = form.WHO | {
    "SC": "supervising customs office (nadzorni carinski ured)", "OPR": "operator (operater)",
    "RES": "person established in the customs territory of BiH (lice sa sjedištem u carinskom području BiH)",
    "NAT": "natural person resident in the customs territory of BiH (fizičko lice sa prebivalištem u carinskom području BiH)",
    "DEC": "this Decision", "CARR": "carrier (prijevoznik)",
    "OP": "economic operator (privredni subjekat)",
    "AEOA": "AEO authorisation (odobrenje AEO)", "SUSP": "temporary suspension of the AEO authorisation (privremeno ukidanje odobrenja AEO)",
    "AIR": "airline or shipping company not established in BiH (avio-prijevoznik ili brodarska kompanija)",
    "ESD": "entry summary declaration (ulazna sažeta deklaracija)",
    "LODG": "person lodging the entry summary declaration (lice koje podnosi ulaznu sažetu deklaraciju)",
    "HA": "holder of the authorisation (imalac odobrenja)", "AE": "authorised exporter (odobreni izvoznik)", "XP": "exporter (izvoznik)",
    "OUT": "person who takes the goods out or takes over responsibility for their transport (lice koje iznosi robu ili preuzima odgovornost za prijevoz)",
    "SL": "person who lodges the exit summary declaration (lice koje podnosi izlaznu sažetu deklaraciju)",
    "PN": "customs office where the declaration is lodged (prijavni carinski ured)", "DP": "customs office of departure (polazni carinski ured)",
    "EX": "customs office of export (izvozni carinski ured)", "XO": "customs office of exit (izlazni carinski ured)",
    "X452": "čl. 448 to 452 of this Decision",
    "CD": "customs office of destination (odredišni carinski ured)", "CT": "customs office of transit (provozni carinski ured)",
    "CG": "customs office of guarantee (garantni carinski ured)", "GR": "guarantor (jemac)",
    "NEAR": "customs authority nearest to the place where the means of transport is (najbliži carinski organ)",
    "HT": "holder of the transit procedure (korisnik postupka provoza)",
    "IH": "person who intends to be the holder of the transit procedure (lice koje namjerava biti korisnik postupka provoza)",
    "FX": "person operating the fixed transport installation (lice koje upravlja fiksnom prijevoznom instalacijom)",
    "TP": "transit procedure (postupak provoza)", "SEC": "individual security (pojedinačno osiguranje)",
    "RA": "reference amount (referentni iznos)",
    "CN": "authorised consignor (ovlašteni pošiljalac)", "CE": "authorised consignee (ovlašteni primalac)",
    "RW": "authorised railway carrier (ovlašteni željeznički prijevoznik)", "AL": "airline (avio-prijevoznik)", "SH": "shipping company (brodarska kompanija)",
    "AD": "customs office at the airport of departure (carinski ured na polaznom aerodromu)",
    "AA": "customs office at the airport of destination (carinski ured na odredišnom aerodromu)",
    "PD": "customs office in the port of departure (carinski ured u polaznoj luci)", "PA": "customs office in the port of destination (carinski ured u odredišnoj luci)",
    "CC": "customs authority competent to issue the authorisation (carinski organ nadležan za izdavanje odobrenja)",
    "CF": "consulted customs office (konsultovani carinski ured)", "CR": "customs authority competent for collection (carinski organ nadležan za naplatu)",
    "AU": "authorisation for a transit simplification (odobrenje)", "SU": "temporary suspension of the authorisation (privremeno ukidanje odobrenja)",
    "TS": "declaration for temporary storage (deklaracija za privremeni smještaj)",
    "BAG": "controls and customs formalities on baggage (kontrole i carinske formalnosti)",
}
PARTS = "MH-2246 (čl. 23 to 42, 103 to 129, 558 to 566), MH-2247 (čl. 184 to 226, 447 to 468, 491 to 496), MH-2248 (čl. 244 to 287), MH-2249 (čl. 288 to 341) and MH-2250 (čl. 354 to 446)"
own_refs = form.refs_of
CHAIN = re.compile(rf"(\b(?:čl\.|[čČ]lan\w*) \d+\.) (stav\w* \(\d+\)(?: tačk\w* [a-z]\))?)((?: alineja \d\))? (?:i|ili|odnosno) )(?=stav\w* \(?\d+\)(?! ovog))")


def spell_out(text: str) -> str:
    """'člana 23. stav (1) tačka a) ili stav (3)' names article 23 twice: the second paragraph gets its article (MH-2247)."""
    while (new := CHAIN.sub(r"\1 \2\3\1 ", text)) != text:
        text = new
    return text


def refs_of(text: str, number: str, st: str | None) -> list[str]:
    """The provisions of the decision the quoted words cite, those of the law, then the annexes."""
    text = re.sub(r"\b(\d+)a\b", r"99\1", spell_out(text))   # 'člana 277a.': the form reads digits only (MH-2248)
    marks = list(form.CITED.finditer(text))
    law = [bool(re.match(r"(?: alineja \d+\))? Zakona", text[m.end():])) for m in marks]
    for i in range(len(marks) - 2, -1, -1):   # 'članom 45. stav (3) i članom 47. stav (2) Zakona': both
        law[i] = law[i] or law[i + 1] and text[marks[i].end():marks[i + 1].start()] == " i "
    names = [f"{LAW} {r}" for m, is_law in zip(marks, law) if is_law for r in own_refs(m.group(0), number, st)]
    rest = text
    for m, is_law in reversed(list(zip(marks, law))):
        if is_law:
            rest = rest[:m.start()] + "#" + rest[m.end():]
    annexes = [f"Prilog {n}" for n in re.findall(r"\bPrilog\w* (\d+)\.(?! do| Dodat)", text)]
    found = dict.fromkeys(own_refs(rest, number, st) + names + annexes)
    return [re.sub(r"čl\. 99(\d{3})\b", r"čl. \1a", r) for r in found]


def number_of(provision: str) -> int:
    return int(re.match(r"čl\. (\d+)", provision)[1])


def main() -> int:
    acts = {}
    for line in open(FOLDER / "articles.jsonl", encoding="utf8"):
        a = json.loads(line)
        acts[a["article"]] = a["paragraphs"]
    form.SLUG, form.WHO, form.refs_of = SLUG, WHO, refs_of
    parts = sorted((tuple(int(n) for n in re.findall(r"\d+", p.stem)), p) for p in HERE.glob("state_customs_decision_norms_*_*.txt"))
    norms, records = [], []
    for _, path in parts:
        for rows, new in zip((norms, records), form.read(path, acts)):
            rows += new
    for n in norms:
        n["conditions"] = [SUMMARY if c == "@" else c for c in n["conditions"]]
        if number_of(n["article"]) in SUSPENDED:
            n["conditions"].append(WHOLE)
    for name, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        with open(FOLDER / name, "w", encoding="utf8") as out:
            for row in rows:
                out.write(json.dumps(row, ensure_ascii=False) + "\n")
    meta = json.loads((FOLDER / "meta.json").read_text(encoding="utf-8"))
    meta.pop("norms_partial", None)
    if {a for a in acts if a.startswith("čl. ")} - {n["article"].split(" st.")[0].split(" tač.")[0] for n in norms}:
        spans = ", ".join(f"čl. {a} to {b}" for (a, b), _ in parts)
        meta["norms_partial"] = f"Norms extracted for {spans}, every paragraph and list item; the articles of the excerpt are shared by the issues {PARTS}."
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{len(norms)} norms, {len(records)} coverage records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
