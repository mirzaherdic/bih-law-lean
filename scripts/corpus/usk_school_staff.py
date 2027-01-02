#!/usr/bin/env python3
"""Ingests the student standard law of Unsko-sanski kanton and its bylaws on pupils' homes and school staff (MH-3209).

  python3 scripts/corpus/usk_school_staff.py [--offline] [--only SLUG]

The acts are read, cut, split and amended by usk_education.py (the whole issue from www.sluzbeniglasnikusk.com, see its
docstring); this module adds their entries and their notes (usk_school_staff_notes.py) and the three things they need:

  * tables of points printed across both columns (the surplus staff rulebook 13/19 čl. 9-13; the two rulebooks on
    assessment 18/25 and 6/26 čl. 7). Each table is cut out of the page lines before lines are joined and written in
    its place one row per line, the cells joined by " | " (corpus/README.md). The assessment tables are read by
    position (points_rows); the five of 13/19, each drawn otherwise, are transcribed below as the page shows them and
    their words are compared with the words the text layer has at that place (transcribed);
  * the closing part of the pupils' homes rulebook 3/18, which follows čl. 16 without an article number: the entry
    "Završne odredbe", as in the preschool standards (usk_preschool_standards.py);
  * 30/12, whose text is set in a separation colour that the white test takes for white: read with skip_white False.
"""
import argparse
import re
import sys
from collections import Counter
from dataclasses import replace

import usk_education as usk
from usk_school_staff_notes import NOTES

RECIPE = "usk_school_staff.py"
MARK = "\u2060tabela"
OLD_FONTS = usk.WRONG_CODE_POINTS_4_21
VALUE_X = 455                      # the points column of the assessment tables starts right of it (labels end at 451)
LABEL_X = (76, 78)                 # the left edge of their labels; titles of groups are centred
COMBINED = re.compile(r"^(.*\S) (\d+)$")
# lines of a row's label that the page sets on lines of their own
SUBLINE = re.compile(r"^(od \d+ do \d+ sati|više od \d+ sati|\d bod|[Pp]lus \d|obrazovni sadržaj za|Voditelji predmetne|"
                     r"Članovi predmetne)")


def points_rows(pages: list, regions: list[tuple[int, float]]) -> list[str]:
    """The rows of a points table over the regions (page, lines at its top that go on the row before). The text layer
    gives each row's label, then its points; a label on one line has its points at the line's end."""
    rows: list[list[str]] = []     # [label lines, "\\n" before a line of its own; points]
    done = True
    title = False
    for number, lines, carried in regions:
        for i, line in enumerate(lines):
            text = line.text
            if line.x0 > VALUE_X:
                rows[-1][1] = f"{rows[-1][1]} {text}".strip()
                done, title = True, False
            elif not LABEL_X[0] <= line.x0 <= LABEL_X[1]:
                if title and not rows[-1][0].endswith("Sati/bodovi"):
                    rows[-1][0] += " " + text
                else:
                    rows.append([text, ""])
                done, title = True, True
            else:
                title = False
                whole = COMBINED.match(text) if line.x1 > VALUE_X else None
                if i < carried or not done:
                    rows[-1][0] = (rows[-1][0] + ("\n" if SUBLINE.match(text) else " ") + text)
                else:
                    rows.append([whole[1] if whole else text, whole[2] if whole else ""])
                    done = bool(whole)
    out = []
    for label, points in rows:
        first, *rest = label.split("\n")
        first = re.sub(r" (Sati/bodovi)$", r" | \1", first)
        out += [first + (f" | {points}" if points else "")] + rest
    return out


def cut_tables(pages: list, tables: list[dict]) -> tuple[list, dict[str, str]]:
    """Takes each table's lines out of the pages and puts the list item "a) ⁠tabelaN;" after the line that starts with
    table["after"] on page table["page"]. regions: (page, top, bottom[, carried]); see points_rows."""
    pages = [(bottom, top, list(lines)) for bottom, top, lines in pages]
    rows: dict[str, str] = {}
    for n, table in enumerate(tables, 1):
        taken = []
        for number, top, bottom, *carried in table["regions"]:
            lines = pages[number - 1][2]
            inside = [line for line in lines if bottom < line.y < top]
            pages[number - 1][2][:] = [line for line in lines if not bottom < line.y < top]
            taken.append((number, inside, carried[0] if carried else 0))
        text = table["rows"] if "rows" in table else points_rows(pages, taken)
        printed = Counter(" ".join(line.text for _, lines, _ in taken for line in lines).split())
        written = Counter(w for row in text for w in row.split() if w != "|")
        if printed != written:
            raise SystemExit(f"table {n}: words differ: not written {printed - written}, not printed {written - printed}")
        lines = pages[table["page"] - 1][2]
        at = [i for i, line in enumerate(lines) if line.text.startswith(table["after"])]
        if len(at) != 1:
            raise SystemExit(f"table {n}: {table['after']!r} found {len(at)} times on page {table['page']}")
        mark = f"a) {MARK}{n};"
        lines.insert(at[0] + 1, replace(lines[at[0]], text=mark))
        rows[mark] = "\n".join(text)
    return pages, rows


HALF = "| 50% bodova od broja bodova sa odgovarajućom stručnom spremom u obrazovanju po mjesecu"
SURPLUS_TABLES = [
    {"page": 41, "after": "ustanovama utvrđuju se kako slijedi:",
     "regions": [(41, 380, 90), (42, 790, 130), (43, 790, 130)],
     "rows": [
         "I. Nastavnici, odgajatelji, stručni saradnici i rukovodioci | Broj bodova",
         "a) Rad u odgojno-obrazovnom procesu sa odgovarajućom stručnom spremom i na odgovarajućem radnom mjestu (svaki "
         "nivo stručne spreme se boduje od trenutka sticanja tog nivoa):",
         "- SSS (zatečeni uposlenici u skladu sa Zakonom, npr. stručni učitelji muzike i sl.) | - 0,11 bodova po mjesecu",
         "- VŠS | - 0,12 bodova po mjesecu",
         "- I ciklus – 180 ECTS bodova | - 0,13 bodova po mjesecu",
         "- I ciklus – 240 ECTS bodova i VSS | - 0,14 bodova po mjesecu",
         "b) Rad sa odgovarajućom stručnom spremom izvan ustanova i institucija koje nisu obuhvaćene ovim Pravilnikom, a "
         "koji je vezan za nastavni predmet koji se rangira: " + HALF,
         "II. Sekretari i računovođe | Broj bodova",
         "a) Za nenastavna radna mjesta – sekretar, računovođa sa odgovarajućom stručnom spremom na odgovarajućem radnom "
         "mjestu:",
         "- SSS | - 0,11 bodova po mjesecu",
         "- VŠS | - 0,12 bodova po mjesecu",
         "- I ciklus – 180 ECTS bodova | - 0,13 bodova po mjesecu",
         "- I ciklus – 240 ECTS bodova i VSS | - 0,14 bodova po mjesecu",
         "b) Za nenastavna radna mjesta – sekretar, računovođa za rad na radnom mjestu koje nije predmet bodovanja, izvan "
         "ustanova i institucija koje nisu obuhvaćene ovim Pravilnikom, sa odgovarajućim stepenom stručne spreme: " + HALF,
         "III. Domari, ložači i vozači | Broj bodova",
         "a) Za nenastavna radna mjesta domar, ložač i vozač sa odgovarajućom stručnom spremom na odgovarajućem radnom "
         "mjestu:",
         "- III stepen stručne spreme | - 0,10 bodova po mjesecu",
         "- IV stepen | - 0,11 bodova po mjesecu",
         "- V stepen | - 0,12 bodova po mjesecu",
         "b) Za nenastavna radna mjesta – domar, ložač, vozač za rad na radnom mjestu koje nije predmet bodovanja za rad "
         "izvan ustanova i institucija koje nisu obuhvaćene ovim Pravilnikom, sa odgovarajućim stepenom stručne spreme: "
         + HALF,
         "IV. Radnici na održavanju čistoće, servirke, čuvari – noćni čuvari, kuriri | Broj bodova",
         "a) Za nenastavna radna mjesta – radnici na održavanju čistoće, servirke, čuvari – noćni čuvari, kuriri sa "
         "odgovarajućom stručnom spremom na odgovarajućem radnom mjestu: | - 0,09 bodova po mjesecu",
         "b) Za nenastavna radna mjesta – radnici na održavanju čistoće, servirke, čuvari – noćni čuvari, kuriri za rad na "
         "radnom mjestu koje nije predmet bodovanja za rad izvan ustanova i institucija koje nisu obuhvaćene ovim "
         "Pravilnikom, sa odgovarajućim stepenom stručne spreme: " + HALF,
         "V. Nastavnici, odgajatelji, stručni saradnici i rukovodioci | Broj bodova",
         "a) Rad u odgojno-obrazovnom procesu bez odgovarajuće stručne spreme: | - 0,05 bodova po mjesecu",
     ]},
    {"page": 44, "after": "Bosne i Hercegovine pripada:", "regions": [(44, 500, 385)],
     "rows": [
         "Broj bodova",
         "a) učešće u oružanim snagama Bosne i Hercegovine | 0,20 za svaki mjesec",
         "b) član porodice šehida ili poginulog borca | 9",
         "c) ratni vojni invalid - za svaki procent invalidnosti | 0,10",
     ]},
    {"page": 44, "after": "kako slijedi:", "regions": [(44, 200, 60), (45, 790, 290)],
     "rows": [
         "Dodatno usavršavanje i profesionalni razvoj | Broj bodova",
         "a) Posebno obrazovanje vezano isključivo za radno mjesto koje je predmet rangiranja",
         "- master sa 300 ECTS bodova | -1 bod",
         "- magistar nauka | -1,5 bodova",
         "- doktor nauka | - 2 boda",
         "b) Autor udžbenika koji se koristi u redovnoj nastavi | -2 boda (po svakom udžbeniku)",
         "c) Član grupe autora udžbenika koji se koristi u redovnoj nastavi | -1bod (po svakom udžbeniku)",
         "d) Recenzije udžbenika koji se koriste u nastavi | -0,5 bodova (ne po broju recenzija)",
         "e) Autor radne sveske, zbirke, priručnika i drugih didaktičkih materijala za čiju je upotrebu u nastavi pozitivno "
         "mišljenje odnosno preporuku dala JU Pedagoški zavod Unsko-sanskog kantona, a koji se koriste u redovnoj nastavi "
         "| -1 bod (ne po broju materijala)",
         "f) Član grupe autora radne sveske, zbirke, priručnika i drugih didaktičkih materijala za čiju je upotrebu u "
         "nastavi pozitivno mišljenje odnosno preporuku dala JU Pedagoški zavod Unsko- sanskog kantona, a koji se koriste u "
         "redovnoj nastavi | -0,5 bodova (ne po broju materijala)",
         "g) Autor stručnih tekstova (članaka) objavljenih u stručno- pedagoškim časopisima čiji su izdavači javne "
         "odgojno-obrazovne institucije u Bosni i Hercegovini ili druge institucije koje su za izdavanje časopisa pribavile "
         "saglasnost obrazovnih vlasti u Bosni i Hercegovini. | -0,5 bodova (ne po broju materijala)",
     ]},
    {"page": 45, "after": "Na osnovu zdravstvenog stanja uposleniku pripada", "regions": [(45, 215, 40)],
     "rows": [
         "Broj bodova",
         "a) civilna žrtva rata- za svaki procent invalidnosti | 0,05",
         "b) invalid rada, civilne zaštite - za svaki procent invalidnosti | 0,05",
         "c) uposlenik sa težim hroničnim oboljenjem s komplikacijama- sa liste težih oboljenja koju objavljuje nadležno "
         "Ministarstvo | 1",
     ]},
    {"page": 46, "after": "(1) Na osnovu socijalnog stanja uposleniku pripada:", "regions": [(46, 690, 550)],
     "rows": [
         "Broj bodova",
         "a) a) uposlenik koji jedini radi u četveročlanoj i višečlanoj porodici | 1,5",
         "b) b) uposlenik koji jedini radi u tročlanoj porodici | 1",
         "c) c) uposlenik koji jedini radi u dvočlanoj porodici | 0,5",
         "d) d) roditelj djeteta sa težim razvojnim teškoćama | 0,5",
     ]},
]
# the two halves of "Unsko-" / "sanskog" and "stručno-" / "pedagoškim", printed at a line's end inside a cell
HYPHENS = (("Unsko- sanskog", "Unsko-sanskog"), ("stručno- pedagoškim", "stručno-pedagoškim"))


def tables_of(specs: list[dict], hyphens: tuple = ()):
    def read(pages: list) -> tuple[list, dict[str, str]]:
        pages, rows = cut_tables(pages, specs)
        for old, new in hyphens:
            rows = {mark: text.replace(old, new) for mark, text in rows.items()}
        return pages, rows
    return read


def split_homes(lines: list[str]) -> list[dict]:
    """3/18: čl. 1-16 as usual; the closing part under "IV - ZAVRŠNE ODREDBE" has no article number."""
    at = lines.index("IV - ZAVRŠNE ODREDBE")
    articles = usk.unmask(usk.split_articles(usk.mask(lines[:at])))
    return articles + [{"article": "Završne odredbe", "paragraphs": lines[at + 1:]}]


ACTS = {
    "zakon-o-studentskom-standardu": {
        "title": "Zakon o studentskom standardu",
        "issue": {"number": "8/18", "date": "2018-03-20", "file": "5ab0cd89b423b_8.pdf", "id": 431,
                  "masthead": "Utorak, 20.mart 2018.", "translate": OLD_FONTS},
        "number": "210.", "start": "ZAKON O STUDENTSKOM",
        "amendments": [
            {"number": "19/25", "date": "2025-07-29", "file": "6889ef77cf737_19.pdf", "id": 698,
             "title": "Zakon o izmjenama i dopunama Zakona o studentskom standardu", "item": "927.",
             "adopted": "15. 7. 2025", "articles": "čl. 1 (čl. 6 st. 6), čl. 2 (čl. 7), čl. 3 (entry into force)"},
        ],
        "hyphens_read": "8/18 and 19/25", "expected": 80,
    },
    "pravilnik-o-radu-doma-ucenika": {
        "title": "Pravilnik o radu doma učenika, uvjetima za prijem učenika, način finansiranja smještaja i prehrane u "
                 "učeničkim domovima u srednjim školama Unsko-sanskog kantona",
        "rank": "bylaw",
        "issue": {"number": "3/18", "date": "2018-01-22", "file": "5a687b065154f_3.pdf", "id": 417,
                  "masthead": "Ponedjeljak, 22. januar 2018."},
        "number": "82.", "start": "PRAVILNIK", "split": split_homes,
        "amendments": [], "hyphens_read": "3/18", "expected": 16,
    },
    "pravilnik-za-prijem-u-radni-odnos-u-osnovnim-i-srednjim-skolama": {
        "title": "Pravilnik za prijem u radni odnos u osnovnim i srednjim školama Unsko-sanskog kantona",
        "rank": "bylaw",
        "issue": {"number": "29/21", "date": "2021-10-22", "file": "6173f45ca4879_29.pdf", "id": 556,
                  "masthead": "Petak, 22. oktobar 2021.", "translate": OLD_FONTS},
        "number": "1106.", "start": "P R A V I L N I K",
        # čl. 5 st. (3), page 47: "„NE OTVARAJ-PRIJAVA" / "NA JAVNI KONKURS“.", in capitals like a division title
        "continues": ["NA JAVNI KONKURS"],
        "amendments": [], "hyphens_read": "29/21", "expected": 18,
    },
    "pravilnik-za-prijem-u-radni-odnos-u-predskolskim-ustanovama": {
        "title": "Pravilnik za prijem u radni odnos u predškolskim ustanovama Unsko-sanskog kantona",
        "rank": "bylaw",
        "issue": {"number": "22/20", "date": "2020-09-04", "file": "5f522a01cb1c2_22.pdf", "id": 517,
                  "masthead": "Petak, 4. septembar 2020.", "translate": OLD_FONTS},
        "number": "837.", "start": "P R A V I L N I K",
        "breaks": ["(f) rješenje"],   # čl. 4 st. (2), page 52: the item's letter in two brackets
        "amendments": [], "hyphens_read": "22/20", "expected": 13,
    },
    "pravilnik-o-kriterijima-za-prestanak-potrebe-za-radom-uposlenika": {
        "title": "Pravilnik o definiranju kriterija za proglašavanje uposlenika za čijim je radom djelimično ili potpuno "
                 "prestala potreba, te uvjeti preuzimanja uposlenika iz jedne škole u drugu",
        "rank": "bylaw",
        "issue": {"number": "13/19", "date": "2019-06-11", "file": "5cffeca1b4a67_13.pdf", "id": 472,
                  "masthead": "Utorak, 11. juni 2019.", "translate": OLD_FONTS},
        "number": "435.", "start": "PRAVILNIK",
        "amendments": [
            {"number": "16/20", "date": "2020-06-29", "file": "5efae161eaf98_16.pdf", "id": 510,
             "title": "Pravilnik o izmjenama i dopunama Pravilnika o definiranju kriterija …", "item": "568.",
             "adopted": "3. 6. 2020", "articles": "čl. 5, 21, new 34a", "translate": OLD_FONTS},
            {"number": "15/24", "date": "2024-06-03", "file": "665e37a7780d9_15.pdf", "id": 653,
             "title": "Pravilnik o izmjenama i dopunama Pravilnika o definiranju kriterija …", "item": "676.",
             "adopted": "14. 5. 2024", "articles": "čl. 9, 14, 21, 23-26, 29"},
        ],
        "tables": tables_of(SURPLUS_TABLES, HYPHENS),
        # čl. 25 st. (5) and čl. 31 st. (2), pages 50 and 52: a date and a paragraph's number at the start of a line
        "continues": ["01. 08. tekuće godine Ministarstvu", "(3)."],
        "hyphens_read": "13/19, 16/20 and 15/24", "expected": 35,
    },
    "pravilnik-o-ocjenjivanju-i-napredovanju-u-predskolskim-ustanovama-i-osnovnim-skolama": {
        "title": "Pravilnik o ocjenjivanju, napredovanju i sticanju stručnih zvanja odgajatelja, profesora/nastavnika, "
                 "stručnih saradnika i saradnika u predškolskim ustanovama i osnovnim školama na području Unsko-sanskog "
                 "kantona",
        "rank": "bylaw",
        "issue": {"number": "18/25", "date": "2025-07-11", "file": "687112a19d43d_18.pdf", "id": 697,
                  "masthead": "Petak, 11. jula 2025."},
        "number": "910.", "start": "P R A V I L N I K",
        "amendments": [],
        "tables": tables_of([{"page": 7, "after": "aktivnost može se vrednovati samo jednom.",
                              "regions": [(7, 690, 0), (8, 790, 0), (9, 790, 0), (10, 790, 0), (11, 790, 55)]}]),
        "hyphens_read": "18/25", "expected": 17,
    },
    "pravilnik-o-ocjenjivanju-i-napredovanju-u-srednjim-skolama": {
        "title": "Pravilnik o ocjenjivanju, napredovanju i sticanju stručnih zvanja uposlenika u srednjim školama na "
                 "području Unsko-sanskog kantona",
        "rank": "bylaw",
        "issue": {"number": "6/26", "date": "2026-03-17", "file": "69b92c3c67e7c_06.pdf", "id": 716,
                  "masthead": "Utorak, 17. mart 2026."},
        "number": "272.", "start": "P R A V I L N I K",
        "amendments": [],
        "tables": tables_of([{"page": 41, "after": "aktivnost može se vrednovati samo jednom.",
                              "regions": [(41, 330, 0), (42, 800, 0, 2), (43, 800, 0, 2), (44, 800, 0), (45, 800, 590)]}]),
        # čl. 6 st. (1) and (2), page 40: the titles of the calls are on lines of their own
        "breaks": ["U zvanje mentora/samostalnog", "U zvanje savjetnika/višeg"],
        # čl. 14 st. (1), page 46: the dashes run on inside the justified lines, here one starts a line
        "continues": ["– prihvatiti mentorstvo"],
        "hyphens_read": "6/26", "expected": 18,
    },
    "pravilnik-o-polaganju-strucnog-ispita-nastavnika-i-strucnih-saradnika": {
        "title": "Pravilnik o polaganju stručnog ispita nastavnika i stručnih saradnika",
        "rank": "bylaw",
        "issue": {"number": "30/12", "date": "2012-12-12", "file": "sl_glasnik_2012/sl_gl_br_30.pdf", "id": 112,
                  "masthead": "12. decembra 2012.", "skip_white": False},
        "number": "992.", "start": "PRAVILNIK",
        # a dash inside a compound or a sentence at the start of a line (čl. 2, 12, 19, 26)
        "continues": ["– psihološk", "– surađuju", "- obrazovnoj"],
        "amendments": [], "hyphens_read": "30/12", "expected": 34,
    },
}
for entry in ACTS.values():
    entry.setdefault("monks", [])
    entry["recipe"] = RECIPE


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted(ACTS), help="build one act")
    args = parser.parse_args()
    usk.ACTS.update(ACTS)
    usk.NOTES.update(NOTES)
    for slug in [args.only] if args.only else ACTS:
        usk.build(slug, args.offline, False)
    return 0


if __name__ == "__main__":
    sys.exit(main())
