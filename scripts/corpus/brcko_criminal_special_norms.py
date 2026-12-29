#!/usr/bin/env python3
"""Writes norms.jsonl of five Brčko laws: witness protection, confiscation of unlawfully acquired property,
the register of persons convicted of sexual abuse of children, pardon and amnesty (brcko_criminal_special.py; MH-2880).

  python3 scripts/corpus/brcko_criminal_special_norms.py

The norms are written by hand, after reading each article, in brcko_criminal_special_norms.txt ('@ <slug>' starts an act); format and
build are those of state_police_officers_norms.py, with the addressee codes below. Run it again after a rebuild of the text: it
overwrites the files.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import state_police_officers_norms as writer  # noqa: E402

BRCKO = HERE.parents[1] / "corpus" / "brcko"
ISSUE = "MH-2880"
WHO = {
    "LAW": "this Law", "CT": "court (sud)", "BC": "Basic Court (Osnovni sud)", "APC": "Appellate Court (Apelacioni sud)",
    "PR": "prosecutor (tužitelj)", "PJ": "judge for preliminary proceedings (sudija za prethodni postupak)",
    "HJ": "judge for the preliminary hearing (sudija za prethodno saslušanje)",
    "JP": "judge or president of the panel (sudija, odnosno predsjednik vijeća)",
    "AP": "person submitting the proposal (podnosilac prijedloga)",
    "BD": "Brčko District (Brčko distrikt BiH)", "GOV": "Government of the Brčko District (Vlada Distrikta)",
    "MAY": "mayor of the Brčko District (gradonačelnik)", "JC": "Judicial Commission (Pravosudna komisija)",
    "OFF": "Office for Management of Public Property (Ured za upravljanje javnom imovinom)",
    "ESV": "Expert Service of the Judicial Commission (Stručna služba)",
    "IN": "institution ordered to conduct the financial investigation (institucija koja je dobila naredbu)",
    "POL": "Police of the Brčko District (Policija)", "CON": "convicted person (osuđeni)",
    "PRI": "prison administration (ustanova za izvršenje krivičnih sankcija)", "PET": "petitioner for pardon (podnosilac molbe)",
    "PCB": "prison administration and first-instance court (organi iz stava 1)",
}
# articles of other acts are no references within the act: those refs are written by hand
FOREIGN_CITES = re.compile(r"(?:član\w*) \d+\w*(?:, \d+\w*)*(?: i \d+)?(?: stava? \d+)?(?: Krivičnog zakona| Zakona o)")
RANGE = re.compile(r"\b(član\w*) (\d+)\.?(?:-| do )(\d+)\.?")
AMNESTY = "zakon-o-amnestiji"
CONFISCATION = "zakon-o-oduzimanju-nezakonito-stecene-imovine"
refs_of_state = writer.refs_of


def refs_of(text: str, article: str) -> list[str]:
    """The writer's references, with ranges written out ('članovima 14-22') and items cited without a bracket ('tačke c')."""
    text = FOREIGN_CITES.sub("", text)
    text = RANGE.sub(lambda m: f"{m.group(1)} " + ", ".join(map(str, range(int(m.group(2)), int(m.group(3)) + 1))), text)
    text = re.sub(r"\b(tačk\w* [a-z])(?= )", r"\1)", text)
    return refs_of_state(text, article)


def build(slug: str, lines: list[str]) -> None:
    writer.build(slug, lines)
    folder = BRCKO / slug
    path = folder / "norms.jsonl"
    norms = [json.loads(line) for line in path.read_text(encoding="utf8").splitlines()]
    for norm in norms:
        norm["id"] = norm["id"].replace("state/", "brcko/", 1)
        norm["refs"] = list(dict.fromkeys(norm["refs"]))
        if slug == AMNESTY and norm["article"] == "čl. 1 st. 1":   # its articles are those of the criminal codes
            norm["refs"] = [r for r in norm["refs"] if not r.startswith("čl.")]
        if slug == CONFISCATION and norm["article"] == "čl. 30 st. 1":   # printed without a number beside a paragraph (2)
            norm["article"], norm["id"] = "čl. 30", norm["id"].replace("#cl-30-1", "#cl-30")
    path.write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in norms), encoding="utf8")
    (folder / "coverage.jsonl").unlink()   # no review record is needed: every paragraph and item has a norm


def main() -> int:
    writer.ISSUE, writer.WHO, writer.STATE, writer.refs_of = ISSUE, WHO, BRCKO, refs_of
    acts: dict[str, list[str]] = {}
    for line in (HERE / "brcko_criminal_special_norms.txt").read_text(encoding="utf8").split("\n"):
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
