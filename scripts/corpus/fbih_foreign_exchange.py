#!/usr/bin/env python3
"""Ingests the FBiH law on foreign exchange (Zakon o deviznom poslovanju, 47/10) with the amending law 35/26 (MH-1856).

  python3 scripts/corpus/fbih_foreign_exchange.py [--offline]

The base text is the Tax Administration of FBiH's retyped PDF, the amending law the Parliament's PDF of the law as adopted; the
edits are in scripts/corpus/amendments/fbih-zakon-o-deviznom-poslovanju.json. Notes on the text: NOTES. The build is
procurement.py's (build_act). Python 3 standard library and the vendored pypdf wheel (pdf_text.py).
"""
import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

ADOPTED = "https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2026/Devizno_poslovanje_bos.pdf"

# Lines the PDF breaks inside a sentence whose second half does not start with a lower-case letter: (end of the first, start of the second).
BROKEN = [
    ("(u daljnjem tekstu:", "Federacija) u inostranstvo"),
    ("(u daljnjem tekstu:", "Agencija) i Razvojna banka"),
    ("na osnovu domaćeg vrijednosnog papira.", "Vrijednosni papiri koji nisu navedeni"),   # čl. 2 tač. 6, one item
    ("u skladu sa ovim Zakonom, rezidenti", "- pravna lica daju"),
    ("iz člana 2. tačka 12. alineja", "3. ovog Zakona"),
    ("Federalno ministarstvo finansija/Federalno ministarstvo financija", "- Devizni odjel Finansijske policije"),
]


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    out: list[str] = []
    joined = []
    for line in labour_bylaws.text_lines(act, labour_bylaws.source(act, offline)):
        if any(out and out[-1].endswith(end) and line.startswith(start) for end, start in BROKEN):
            joined.append(f"'{out[-1][-30:]}' + '{line[:30]}'")
            out[-1] += " " + line
        else:
            out.append(line)
    if len(joined) != len(BROKEN):
        raise SystemExit(f"lines joined: {joined}")
    return out, ["Lines the PDF breaks inside a paragraph or item joined: " + "; ".join(joined) + "."]


PENAL = "VII. Kaznene odredbe"


def fix(act: dict, articles: list[dict]) -> list[str]:
    """The splitter leaves the titles printed after čl. 55 and 57 in those articles' text."""
    by_id = {a["article"]: a for a in articles}
    for ident, titles in (("čl. 55", [PENAL, "Krivična djela"]), ("čl. 57", ["Prekršaji"])):
        paragraphs = by_id[ident]["paragraphs"]
        if paragraphs[-len(titles):] != titles:
            raise SystemExit(f"{ident} does not end with {titles}")
        del paragraphs[-len(titles):]
    for i, a in enumerate(articles):
        n = int(a["article"].split()[1])
        if 56 <= n <= 66:
            rest = {k: v for k, v in a.items() if k not in ("article", "part")}
            articles[i] = {"article": a["article"], "part": PENAL,
                           "section": "Krivična djela" if n <= 57 else "Prekršaji", **rest}
    return []


NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 47/10 (4. 8. 2010), in force on the day after publication (čl. 70). It "
    "repealed the Zakon o deviznom poslovanju 35/98 and the Zakon o kreditnim poslovima sa inostranstvom (Službeni list RBiH 2/92, 13/94), neither ingested.",
    "Text of 47/10: a retyped PDF of the Tax Administration of FBiH (pufbih.ba, 'Zakon o deviznom poslovanju', 47/10), not a gazette page. The gazette pages "
    "need a subscription and were not read.",
    "Amending law 35/26 (13. 5. 2026), in force on the eighth day after publication (its čl. 38), that is 21. 5. 2026: applied from the Parliament's PDF of the law as "
    "adopted ('Usvojeni materijali 2026'); the act list of 35/26 shows the decree promulgating it. Its text as printed in the gazette was not read. Consolidated here; no official "
    "consolidated text was found.",
    "Compared (MH-1856): an unofficial consolidated copy to 35/26 on a law office's site (advokat-prnjavorac.com:8443/zakoni/Zakon_o_deviznom_poslovanju_FBiH.pdf) has the same "
    "words, punctuation and numbers as this text in every article, paragraph numbers and division titles left out of the comparison. It is not a source of the text.",
    "Paragraphs of 47/10 are printed without numbers and cited by position ('stava 1. ovog člana'); the paragraphs 35/26 wrote carry its numbers '(3)', '(4)', …, which are their positions. "
    "35/26 cites and renumbers all paragraphs as if numbered.",
    "How 35/26 was read. Čl. 1 (čl. 2 of the law): 'strana gotovina' in tač. 5 is replaced in both places, the second with a capital; the words added after 'ugovorna strana u poslu' in tač. 15, second "
    "indent, are added in both places it stands; the new second indent of tač. 18, printed '2) fizički prijenos', is kept as an indent. The indents it replaced are written with the "
    "bullet of the others. Čl. 4 (čl. 4 st. 2 tač. g): the deleted words end the item, which gets a comma. Čl. 30 (čl. 60 st. 1): it replaces 'od 10.000 KM do 15.000 KM', where the copy of 47/10 "
    "prints '15.000' without 'KM'. Čl. 21 (čl. 45 st. 2): 'stranu gotovinu, konvertibilne marke i čekove' becomes 'gotovinu'.",
    "Kept as published: čl. 2 tač. 15 'finansijski krediti svi krediti' and the like, without a verb or dash, and the sentence on 'finansijskim kreditima' printed twice; čl. 2 tač. 12 'stava 1. ove tačke'; čl. 2a (35/26) without a closing "
    "quotation mark; čl. 16 st. 1 'prijenos prihoda po osnovu prodaje u inostranstvo koju nerezident ostvari'; čl. 21 st. 5 ending in a semicolon; čl. 38 st. 6, after 35/26 inserted a paragraph, "
    "is the former st. 5; čl. 61 st. 1 (35/26) items 'v)', 'z)', 'aa)' to 'hh)'; čl. 68 and 68a, the second a new six-month time limit for the implementing rules.",
    "The Ministry's short name ('u daljnjem tekstu: Ministarstvo') stood in čl. 7 st. 6, which 35/26 replaced; it is now given only in čl. 25 st. 1. The short name 'Vlada Federacije' stood in the deleted čl. 3 st. 2 and is given nowhere now.",
    "Act lists of Službene novine FBiH 2010-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match DEVIZN, read 2026-12-25 up to issue 100/26): 47/10 and 35/26, no other "
    "amending law. Issues 2012/072, 2018/090, 2019/059, 061, 2022/004 and 005 were not conclusive. Implementing acts seen in the lists, not ingested: the Government's Uredba o provođenju pojedinih odredbi Zakona o deviznom "
    "poslovanju 91/26 (18. 11. 2026) and the Ministry of Finance's Pravilnik o postupku otvaranja i vođenja deviznih računa i deviznih štednih uloga rezidenata u banci 56/10.",
]

ACT = {
    "jurisdiction": "fbih",
    "slug": "zakon-o-deviznom-poslovanju",
    "title": "Zakon o deviznom poslovanju",
    "gazette": "Službene novine Federacije BiH 47/10, 35/26",
    "url": "https://www.pufbih.ba/v1/public/upload/zakoni/07a49-zakon-o-deviznom-poslovanju-sl.nov.br.47-10.pdf",
    "read": read,
    "start": "I. Opće odredbe",
    "end": "Predsjedavajući Doma naroda",
    "layout": {"line_paragraphs": True, "list_item": re.compile(r"•|\d{1,2}\. ")},
    "fix": fix,
    "published": {"issue": "47/10", "date": "2010-08-04",
                  "source": "act list of Službene novine FBiH 47/10 on sluzbenilist.ba (gazette_toc.py, MH-1856)"},
    "amendments": [{"act": "35/26", "file": "35-26.pdf", "url": ADOPTED}],
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    path = procurement.folder(ACT) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["paragraphs_by_position"] = True
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
