#!/usr/bin/env python3
"""Ingests the FBiH rulebook on the percentage of military disability with its List (Službene novine FBiH 41/04; MH-1586).

  python3 scripts/corpus/fbih_military_disability.py [--offline] [--rows]

The text is the copy of the Federal Ministry for veterans, read from the Wayback Machine (its site asks for a browser). The
List's 308 points are stored as the entry "Prilog", one paragraph per point, as fbih_disability_list.py does for the List
63/21: "14. | Amputacija palca obje falange | 30%", items and explanations on lines of their own, a title as a row with an
empty number. The rulebook's amendments 17/13 and 34/18 were not found and are not applied. --rows prints the points.
Python 3 standard library and the vendored pypdf.
"""
import argparse
import re
import sys
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

FMBI = "https://fmbi.gov.ba/wp-content/uploads/"
FILE = "2004/05/Pravilnik-o-utvrdjivanju-procenta-invaliditeta-i-Lista-procenta.pdf"
TITLE = "LISTA PROCENTA VOJNOG INVALIDITETA"
# From point 2 the copy is typed in an old 'YU' font: these signs stand for letters, U+F0B0 (Symbol) for the degree sign.
SIGNS = str.maketrans({"~": "č", "^": "Č", "{": "š", "[": "Š", "}": "ć", "]": "Ć", "`": "ž", "@": "Ž", "|": "đ", "\\": "Đ", "\uf0b0": "°"})
CELL = re.compile(r"(?<![\d°])((?:(?:ispod|do|manje)\s?)?\d+(?:\s?do\s?\d+)?\s?%(?:\s?-\s?(?:II ili I|II|I) grupa)?)")
LETTERS = ["a", "b", "c", "č", "ć", "d"]
# Two rows the page runs together on one line: the second begins with these words.
SPLIT = re.compile(r"(?<=[%a]) (?=(?:Iščašenje \(luksacija\)$|Za obostranu kontrakturu|Ako su promjene obostrane|Ocjenjivanje vojnog invaliditeta|"
                   r"Procent vojnog invaliditeta po ovoj tački|a poslije toga, ukoliko|Za oboljenja iz tač\.))|(?<=30\.) (?=Za oboljenja iz tač\.)")
# An explanation on a line of its own opens with one of these words; any other line that is no point and no item is a title.
SENTENCE = re.compile(r"(?:Ako|Za|Pri|Procent|Pod|Kod|Dijagnoza|Subjektivni|Smanjenje|Ocjenjivanje|Traumatska|Dodatak|Netraumatične|Poslije|U prvoj|"
                      r"Ocjena|Veličina|Nepotpune|Involutivne|a poslije toga,) ")
NOTES = ("Ocjena procenta vojnog invaliditeta za stanje iz tač. 205. do 209.", "Za oštećenje perifernih živaca donjih ekstremiteta (tač. 125. do 132.)")
SECTIONS = ("Č. Zajedničke odredbe o tuberkulozi", "Č. Opće odredbe za srčana oboljenja")   # rules of their own, under no point
CONTINUED = ("30 do 60%", "80 do 100% - II grupa", "sa sačuvanom pokretljivošću", "Liste, uzimajući")
SUBTITLES = ("a) Prsti", "b) Ručje")   # titles printed like items


def with_cell(text: str) -> str:
    """'Amputacija jedne šake ........70%' as text and percentage; a percentage inside a sentence stays in it."""
    text = re.sub(r"\s*\.{2,}\s*", " ", text).strip()
    match = next((m for m in CELL.finditer(text) if m.end() == len(text)), None)
    if not match or re.search(r"(?:\+|iznosi)\s*$", text[:match.start()]):
        return text
    before, cell = text[:match.start()].strip(), match[1]
    if before.endswith(cell):   # point 234 b) prints '20 do 40% 20 do 40%'
        before = before[:-len(cell)].strip()
    return f"{before} | {cell}"


def table(lines: list[str]) -> list[str]:
    """The List's lines as paragraphs: a point with its lines, a title ' | …' or a note."""
    rows: list[str] = []
    for line in (part for whole in lines for part in SPLIT.split(whole.translate(SIGNS))):
        if rows and (line.startswith(CONTINUED) or line.startswith("...")):
            rows[-1] += " " + line
        else:
            rows.append(line)
    out: list[str] = []
    number, letter, section = 0, None, False
    for row in rows:
        point = re.match(rf"{number + 1}\.\s*(.*)", row)
        item = re.match(r"(\w)\)\s*(.*)", row)
        if point:
            number, letter, section = number + 1, None, False
            out.append(f"{number}. | {with_cell(point[1])}")
        elif item and row not in SUBTITLES:
            if item[1] != LETTERS[0 if letter is None else LETTERS.index(letter) + 1]:
                raise SystemExit(f"point {number}: item {item[1]}) after {letter}")
            letter = item[1]
            out[-1] += f"\n{letter}) {with_cell(item[2])}"
        elif SENTENCE.match(row):
            if section or row.startswith(NOTES):
                out.append(row)
            else:
                out[-1] += "\n" + with_cell(row)
        else:
            if len(row) > 95 and not re.match(r"[A-Z]\. ", row) or row.endswith((".", "%")):
                raise SystemExit(f"after point {number}: no title: {row!r}")
            section = row in SECTIONS
            out.append(" | " + re.sub("^GLAVA I I ", "GLAVA II ", row))
    if number != 308:
        raise SystemExit(f"points up to {number}, not 308")
    return out


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    source = procurement.folder(act) / "raw" / "source.pdf"
    if not offline:
        source.parent.mkdir(parents=True, exist_ok=True)
        with urllib.request.urlopen(act["url"], timeout=120) as response:
            source.write_bytes(response.read())
    lines = labour_bylaws.text_lines(act, source.read_bytes())
    at = lines.index(TITLE)
    act["table"] = table(lines[at + 1:])
    out: list[str] = []
    for line in lines[lines.index("Član 1."):next(i for i, x in enumerate(lines) if x == "Broj:")]:
        if line.startswith("( poremećaj )"):   # a line break inside čl. 9 st. 2
            out[-1] += " " + line
        else:
            out.append(line)
    act["start"], act["drop"] = out[0], []
    return out, []


def finish(act: dict, articles: list[dict]) -> list[str]:
    for a in articles:   # no paragraph is numbered; the rulebook cites them by position ('stav 1. ovog člana')
        a["paragraphs"] = [line for p in a["paragraphs"] for line in p.split("\n")]
    articles.append({"article": "Prilog", "heading": "Lista procenta vojnog invaliditeta (tačke 1-308)", "paragraphs": act["table"]})
    return []


ACT = {
    "slug": "pravilnik-o-utvrdjivanju-procenta-vojnog-invaliditeta",
    "title": "Pravilnik o utvrđivanju procenta vojnog invaliditeta",
    "jurisdiction": "fbih",
    "rank": "bylaw",
    "gazette": "Službene novine Federacije BiH 41/04 (17/13, 34/18 not included)",
    "url": "https://web.archive.org/web/20220106210037id_/" + FMBI + FILE,
    "also": [FMBI + FILE],
    "amendments": [],
    "read": read,
    "fix": finish,
    "published": {"issue": "41/04", "date": "2004-07-31", "source": "act list of Službene novine FBiH 41/04 on sluzbenilist.ba (gazette_toc.py, MH-1571)"},
    "notes": [
        "Rulebook of the Federal Minister for veterans and disabled veterans under čl. 55 st. 1 of the Zakon o pravima branilaca i članova njihovih "
        "porodica (33/04, fbih/zakon-o-pravima-branilaca-i-clanova-njihovih-porodica), Službene novine Federacije BiH 41/04 (31. 7. 2004); in force on the day after publication (čl. 19), applied "
        "from the start of application of that law (čl. 17).",
        "**Not the text in force**: 'Pravilnik o dopunama Pravilnika o utvrđivanju procenta vojnog invaliditeta' 17/13 (4. 3. 2013) and 'Pravilnik o izmjeni Pravilnika o utvrđivanju procenta vojnog "
        "invaliditeta' 34/18 (4. 5. 2018) were found by title only (2026-12-24, MH-1586; corpus/sources/fbih--social-protection.md). Which articles or "
        "points they change is not known; nor is it known whether the Ministry's undated copy already holds a change. Check them before citing any provision.",
        "**Not a gazette page**: the text is the Ministry's own copy (a PDF made from Word, without number and date), as the Wayback Machine keeps it, since "
        "fmbi.gov.ba answers scripts with a browser check. The Ministry's Word file of 2020 has the same words (compared, MH-1586). Compare with the gazette "
        "page before a finding quotes it.",
        "The Lista procenta vojnog invaliditeta, 'odštampana uz ovaj pravilnik' and part of it (čl. 2), is the entry 'Prilog': one paragraph per point, "
        "cited 'Prilog tač. 41', its items and explanations on lines of their own, number, description and percentage joined by ' | ' in place of the "
        "dotted leaders. A title is a row with an empty number. Rules printed under no single point are paragraphs of their own ('Prilog napomena'): after "
        "points 133 and 209, on tuberculosis (after 244) and on heart diseases (after 251).",
        "From point 2 the copy is typed in an old 'YU' font: '~' č, '^' Č, '{' š, '[' Š, '}' ć, ']' Ć, '`' ž, '@' Ž, '|' đ, '\\' Đ read as those letters, and "
        "the Symbol sign U+F0B0 as '°'. 'GLAVA I I' is read as GLAVA II. Point 234 b) prints its percentage twice ('20 do 40% 20 do 40%'), kept once.",
        "Kept as in the copy: 'orgasn' (čl. 3), 'iznostiti' (čl. 5), 'ozljeda' after 'povreda' (čl. 4 st. 5), 'neurizmi' (čl. 8), 'ambiotrofična' (čl. 10), "
        "'st 1 i 2.' without a full stop (čl. 10), 'objemam' (point 12), 'disponoja' (point 211), 'akciozno' (point 230), 'smo' for 'samo' (point 233), "
        "'konpenzovanom' (point 269); 'procent' in the List beside 'procenat' in the articles; point 242 names 'tački 239.' where the bones and joints stand in point 241.",
    ],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the original in raw/ instead of downloading")
    parser.add_argument("--rows", action="store_true", help="print the points of the original in raw/ and write nothing")
    args = parser.parse_args()
    if args.rows:
        read(ACT, True)
        print("\n¶ ".join(ACT["table"]))
        return 0
    procurement.build_act(ACT, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
