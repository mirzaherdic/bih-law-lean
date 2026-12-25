#!/usr/bin/env python3
"""Ingests the rulebook of the High Judicial and Prosecutorial Council of BiH on reports on property and interests: Pravilnik Visokog
sudskog i tužilačkog vijeća Bosne i Hercegovine u vezi s izvještavanjem o imovini i interesima, 20/24 (MH-1795).

  python3 scripts/corpus/state_judicial_council_reports.py [--offline]        --offline: split the originals in raw/

20/24 with 57/24, 37/25, 14/26 (read with its correction 20/26), 33/26 and 86/26 applied by amend.py; all from their act pages on
sluzbenilist.ba. The form of the report ("Prilog"), which 14/26 prints as pictures, is read from the transcription
transcribed/state-pravilnik-o-izvjestavanju-o-imovini-i-interesima-14-26-prilog.txt. Python 3 standard library.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import procurement  # noqa: E402

GAZETTE = "https://www.sluzbenilist.ba/page/akt/"
FORM = Path(__file__).resolve().parent / "transcribed" / "state-pravilnik-o-izvjestavanju-o-imovini-i-interesima-14-26-prilog.txt"

ACT = {
    "jurisdiction": "state",
    "slug": "pravilnik-visokog-sudskog-i-tuzilackog-vijeca-bosne-i-hercegovine-u-vezi-s-izvjestavanjem-o-imovini-i-interesima",
    "title": "Pravilnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine u vezi s izvještavanjem o imovini i interesima",
    "rank": "bylaw",
    "gazette": "Službeni glasnik BiH 20/24, 57/24, 37/25, 14/26, 20/26, 33/26, 86/26",
    "url": GAZETTE + "EuDaTJz30ohz4nh78h77g=",
    "published": {"issue": "20/24", "date": "2024-03-22",
                  "source": "act list of Službeni glasnik BiH 20/24 on sluzbenilist.ba (gazette_toc.py, MH-1795)"},
    "start": "PRAVILNIK",
    "end": "Broj 15-02-2-1106/2024",
    "layout": {"title_below": True},
    "amendments": [
        {"act": "57/24", "file": "57-24.html", "url": GAZETTE + "Ll2FE9VzSFA="},
        {"act": "37/25", "file": "37-25.html", "url": GAZETTE + "RLQ1Pohz4nh78h776PFzE="},
        {"act": "14/26", "file": "14-26.html", "url": GAZETTE + "gztz5k76kjn45hPpk9UjTohz4nh78h77MM="},
        {"act": "20/26", "file": "20-26.html", "url": GAZETTE + "2fAsVvnebTA="},
        {"act": "33/26", "file": "33-26.html", "url": GAZETTE + "3pWuN8XKvz8="},
        {"act": "86/26", "file": "86-26.html", "url": GAZETTE + "FnFROtlhNRo="}],
    "repealed": {"čl. 20": {"by": "37/25 čl. 2", "footnote": "Član 20. (Dostavljanje izvještaja) se briše."}},
    "notes": [
        "Rulebook under čl. 86i of the law on the Council. No consolidated text was found on the Council's site (vstv.pravosudje.ba, "
        "'Propisi' and 'Izvještaji o imovini i interesima', 2026-12-25): the text is 20/24 with the five amending acts applied by the project.",
        "Published 22. 3. 2024 (20/24), 23. 8. 2024 (57/24), 20. 6. 2025 (37/25), 24. 2. 2026 (14/26), 13. 3. 2026 (20/26), 8. 5. 2026 (33/26), "
        "1. 12. 2026 (86/26). 20/24 entered into force 15 days after publication (čl. 33 st. 3), 57/24 on the day of its publication; 37/25, "
        "14/26, 33/26 and 86/26 say they enter into force on the day after their adoption, so before they were published.",
        "sluzbenilist.ba says of these acts that they are 'nije unešen na bosanskom jeziku'; the Latin text it shows (Bosnian wording) is the "
        "one taken.",
        "Numbering. 37/25 deleted čl. 20 without renumbering the articles after it. 14/26 čl. 9 to 16 cite them as if they had moved up by one; "
        "the correction 20/26 čl. 1 put them back ('član 20.' reads 'član 21.' … 'član 27' reads 'član 27a.'), and the edits follow it. 86/26 "
        "čl. 9 did the same for the reference in čl. 25 st. 4.",
        "20/24 prints no st. (5) in čl. 25 (st. (4) is followed by (6)); 14/26 deleted st. (7). Kept as printed.",
        "14/26 čl. 1 prints the new čl. 1 st. 1 without its number '(1)', which is supplied. 86/26 čl. 1 puts 'Nezavisni' and 'Nezavisne' "
        "before 'Stručnjaci' and 'Stručnjake' in čl. 6 st. 2 and 3; the second word is written with a small letter.",
        "The unnumbered provision '(3) Ovaj Pravilnik stupa na snagu narednog dana …' at the end of 37/25 is read as that act's own final "
        "provision, not as a new čl. 33 st. 3 (the Council's Croatian copy of 37/25 numbers it '(2)'); čl. 33 st. 3 stays as in 20/24.",
        "Not in the text, a transitional provision of the last amending act: 86/26 čl. 10: '(1) Izuzetno od člana 8. ovog pravilnika, godišnji "
        "izvještaji i izvještaji za 2024. i 2025. godinu objavit će se najkasnije u roku od osam dana od dana njihovog unosa u elektronski "
        "registar - Modul imovinskih kartona. (2) Na status lica angažovanih na Programu vanjskog praćenja do stupanja na snagu ovog "
        "pravilnika primjenjuju se pravila koja su bila na snazi u vrijeme zasnivanja angažmana.' ('član 8.' is čl. 8 of 86/26, which "
        "replaced čl. 21 st. 1.)",
        "The form ('Prilog'): 20/24, 37/25 and 14/26 each print it, as pictures. The entry is the one of 14/26, the latest, transcribed by hand; "
        "14/26 does not say in words that it replaces the form. Superscript numbers are the form's footnote marks, each with its list of "
        "choices ('Izbornik'); empty rows and columns are left out, blanks are '___', and every page carries the mark 'JAVNO'. Its headings and "
        "field names were compared with the Council's Excel form for 2025 (portalfo1.pravosudje.ba/vstvfo-api/vijest/download/160073): the "
        "same fields; the Excel form writes 'sticanja' for 'stjecanja' and 'u toku vršenja funkcije' for 'u toku obavljanja funkcije'.",
        "Kept as printed: čl. 21 st. 1 has the reports published 'po njihovom dostavljanju'; čl. 11 st. 7 and 8 and čl. 17a say 'stručnjaci za "
        "vanjsko praćenje', words 33/26 had removed elsewhere; čl. 9 st. 3, čl. 11 to 17 say 'stručnjaci' where čl. 6 to 10 say 'nezavisni stručnjaci'.",
        "Amending acts looked for in the act lists of Službeni glasnik BiH 2024 to 2026 (gazette_toc.py --gazette bih, body VISOKO, 2026-12-25). "
        "Issues whose list was not conclusive: 2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5.",
    ],
}


def form() -> dict:
    """The entry "Prilog": one paragraph per part of the form (blocks separated by an empty line), its rows joined by line breaks."""
    text = re.sub(r"(?m)^=== str\. \d+\n", "", FORM.read_text(encoding="utf8"))
    blocks = [b.strip() for b in re.split(r"\n\s*\n", text) if b.strip()]
    mark, title = blocks[0].split("\n")
    return {"article": "Prilog", "heading": title.removeprefix("Prilog: "), "paragraphs": [mark] + blocks[1:]}


def add_form(act: dict, articles: list[dict]) -> list[str]:
    articles.append(form())
    return []


ACT["fix"] = add_form


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
