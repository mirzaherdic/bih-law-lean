#!/usr/bin/env python3
"""Ingests the preschool standards of Kanton Sarajevo (MH-3180): Odluka o pedagoškim standardima i normativima za predškolski odgoj i
obrazovanje, Službene novine Kantona Sarajevo 46/16, with 12/21, 20/22, 35/24 and 3/25 applied from the edit list in amendments/.

  python3 scripts/corpus/ks_preschool_standards.py [--offline] [--print]

Source: gazette pages posted by the Ministry for Upbringing and Education (mo.ks.gov.ba). 46/16 and 12/21 are set in Type 3 fonts
(type3_text.py), the others have a text layer; 35/24 maps č, Č, ž, Ž, đ to ĉ, Ĉ, ţ, Ţ, Ċ.

46/16 is read by position. Its labels hang in three columns (0, 14 and 28 pt from the left edge of the text column), and a label counts
only there: '(1) ovog člana' at the start of a continued line is text, and '(4)' in the third column is an item of a list, not a paragraph.
STARTS names the lines without a label that the page sets on a line of their own. The four tables of čl. 14 are written row by row
(TABLES) and checked against the characters and the numbers of the page. Every hyphen at a line end is decided: HYPHENS keep theirs.

--offline uses the files already in raw/. --print prints the articles and writes nothing.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
import type3_text  # noqa: E402
import usk_education as usk  # noqa: E402

SLUG = "odluka-o-pedagoskim-standardima-i-normativima-za-predskolski-odgoj-i-obrazovanje"
TITLE = "Odluka o pedagoškim standardima i normativima za predškolski odgoj i obrazovanje"
NAME = "Službene novine Kantona Sarajevo"
MO = "https://mo.ks.gov.ba/sites/mo.ks.gov.ba/files/"
LETTERS = ("ĉĈţŢĊ", "čČžŽđ")
GAP = 0.12   # of the font size: the word gap in the tightly justified columns
READ = "2027-01-01"
TABLE = json.loads((HERE / "outline_glyphs" / "ks-sluzbene-novine-type3.json").read_text(encoding="utf8"))
RUNNING = re.compile(r"^S L U ?[ŽŢ] ?B E N E N O V I N E$|KANTONA SARAJEVO.*Strana \d+$|Strana \d+ KANTONA SARAJEVO")
FILES = {   # issue: (address, SHA-256, first line after the title, number of the act)
    "46/16": ("2024-06/odluka_o_pedagoskim_standardima_i_normativima_za_predskolski_odgoj_i_obrazovanje_sn_ks_46_16.pdf",
              "57e06db5cb17bff399b4736f074aca62c7be29d1b0343a425995b205f2273cc4", "I - OSNOVNE ODREDBE", "Broj 02-05-31753-9/16"),
    "12/21": ("2024-06/odluka_o_izmjeni_odluke_o_pedagoskim_standardima_i_normativima_za_predskolski_odgoj_i_obrazovanje_sn_ks_12_21.pdf",
              "aca03202aff70ba4ec3f76fa7e42833afade261c2b4cc99d6fa21149ecbaf825", "U Odluci o pedagoškim standardima i normativima za",
              "Broj 02-04-6490-7/21"),
    "20/22": ("2024-06/izmjena_predskolsko_2022.pdf", "6591285755e6217d9cf568f0f6a40b175b5e2e6f890caa1f7e7436cd4f555f6d",
              "U Odluci o Pedagoškim standardima i normativima za", "Broj 02-04-19022-1/22"),
    "35/24": ("2024-09/Odluka%20o%20izmjenama%20i%20dopuni%20oOdluke%20o%20pedago%C5%A1kim%20standardima%20i%20normativima%20za%20"
              "pred%C5%A1kolski%20odgoj%20i%20obreazovanje%20SNKS%2035%2024.pdf",
              "3bc4a520334afda406ff109f36458a6d7c6f3ad7a425bc32515d9361a3f8083c", "U Odluci o Pedagoškim standardima i normativima za",
              "Broj 02-04-40378-3/24"),
    "3/25": ("2025-01/Odluka%20o%20izmjeni%20i%20dopuni%20Odluke%20o%20pedago%C5%A1kim%20standardima%20i%20normativima%20za%20"
             "pred%C5%A1kolski%20odgoj%20i%20obrazovanje%20SN%20KS%203%2025.pdf",
             "d62151dc65039839476beeedfa81d27d1164f5b4c3089119e467288c634cfb0c", "(1) U Odluci o Pedagoškim standardima i normativima za",
             "Broj 02-04-270-3/25"),
}
# The parts of compounds the pages divide at their own hyphen; every other hyphen at a line end divides a word.
HYPHENS = ("odgojno", "zdravstveno", "ogledno", "socijalno", "edukator")
STARTS = re.compile(r"optimum \(min-max\)$|Odgojne grupe djece istog uzrasta|Poslove (socijalnog radnika|defektologa)|Predškolska ustanova ima:$"
                    r"|direktor: |UKUPNO|Saradnja sa institucijama:$|Zavisno od potreba i razvijenosti")
LABELS = (   # column in pt from the left edge of the text: the labels printed there
    (0, re.compile(r"\(\d+\) |1\. Stručni|b\. Koordinator")), (14, re.compile(r"[a-z]\) |- |\d\. ")), (28, re.compile(r"\(?\d+\) |- ")))
SPACES = (("odgoj no-obrazovn", "odgojno-obrazovn", 2), ("defektolog/edukator -rehabilitator", "defektolog/edukator-rehabilitator", 1),
          ("tehnologa/ inžinjera", "tehnologa/inžinjera", 1))
TABLES = {   # paragraph of čl. 14: (last words before the table, its rows)
    3: ("u odgojnim grupama:", [
        "| Broj djece u odgojnoj grupi optimum (min-max) | Broj djece u odgojnoj grupi-sa teškoćama u razvoju optimum (min-max)",
        "- odgojna grupa u 4. godini života | 21 (16-27) | 19 (14-25+1)",
        "- odgojna grupa u 5. godini života | 23 (18-29) | 21 (16-27+1)",
        "- odgojna grupa u 6. godini života / odgojna grupa u godini pred polazak u školu (obavezni program) | 26 (20-32) | 24 (18-31 +1)",
        "- mješovita grupa od 6 mjeseci do polaska u školu | 15 (12-18) | 13 (10-16+1)",
        "- mješovita grupa djece od 3 godine do polaska u školu (tri godišta) | 23 (18-30) | 20 16-26+1)"]),
    6: ("roditeljskog staranja:", [
        "| Broj djece u odgojnoj grupi u domovima bez roditeljskog staranja optimum (min-max) | Broj djece u odgojnoj grupi u domovima bez "
        "roditeljskog staranja i po jedno dijete sa teškoćama u razvoju optimum (min-max)",
        "- mješovita grupa u domovima od 0 godina - 3 godine | 6 (4 - 8) | 4 (2 - 6)",
        "- odgojna grupa u četvrtoj godini života | 13 (11 - 15) | 10 (8 - 12)",
        "- odgojna grupa u petoj godini života | 15 (13 - 17) | 12 (10 - 14)",
        "- odgojna grupa u šestoj godini života | 15 (13 - 17) | 12 (10 - 14)",
        "- mješovita grupa djece od 0 godina do polaska u školu | 10 (8 - 12) | 8 (6 - 10)",
        "- mješovita grupa djece od 3 godine do polaska u školu | 11 (9 - 13) | 9 (7 - 11)"]),
    7: ("ustanove za specijalni odgoj i obrazovanje.", [
        "Naziv grupe | Broj djece u odgojnoj grupi u ustanovama za specijalni odgoj optimum (min-max)",
        "Odgojna grupa 1-2 godine | 3 (2-4)",
        "Odgojna grupa 2-3 godine | 3 (2-4)",
        "Odgojna grupa u četvrtoj godini života (isti nivo funkcionisanja) | 4 (3-5)",
        "Odgojna grupa u petoj godini života (isti nivo funkcionisanja) | 4 (3-5)",
        "Odgojna grupa u šestoj i sedmoj godini života | 4 (3-5)",
        "Odgojna grupa u šestoj i sedmoj godini života (napredni nivo) | 5 (4-6)",
        "Mješovita grupa djece od 4 godine do polaska u školu | 4 (3-5)",
        "Odgojna grupa djece iz autističnog spektra | 3 (2-4)"]),
    8: ("kombinovanim smetnjama:", [
        "Naziv grupe | Broj djece u odgojnoj grupi u ustanovama za specijalni odgoj optimum (min-max)",
        "Opservacija i dijagnostika (mlađa odgojna grupa do 3 godine) | 4 (3 - 5)",
        "Mješovita odgojna grupa od 3 do 5 godina (slušno oštećena djeca) | 5 (4 - 6)",
        "Mješovita odgojna grupa od 3-5 godina (djeca sa govornim smetnjama) | 5 (4 - 6)",
        "Mješovita odgojna grupa od 3-5 godina (djeca sa kombinovanim smetnjama: oštećenje sluha i intelektualna oštećenja, oštećenje sluha i "
        "sindromska oštećenja, oštećenja sluha i motoričke smetenje) | 4 (3 - 5)"]),
}
NOTES = [
    "Made by the Government of Kanton Sarajevo under čl. 67 of the preschool law (26/08, 21/09) and čl. 26 and 28 st. 2 of the Zakon o Vladi Kantona Sarajevo "
    "(36/14, 37/14), Broj 02-05-31753-9/16 of 10. 11. 2016, published on 17. 11. 2016; in force on the day it was made (čl. 25). Čl. 24 ends the earlier "
    "standards (11/03), which were not read.",
    "No official consolidated text was found. Amendments applied: 12/21 (25. 3. 2021, Broj 02-04-6490-7/21: čl. 16 st. 6), 20/22 (19. 5. 2022, Broj "
    "02-04-19022-1/22: čl. 15 st. 5), 35/24 (5. 9. 2024, Broj 02-04-40378-3/24: čl. 15 st. 5 and 8), 3/25 (23. 1. 2025, Broj 02-04-270-3/25: new čl. 15 st. 3 to 5, "
    "the former st. 3 to 10 become 6 to 13). So the st. (5) and (8) that 20/22 and 35/24 name are st. (8) and (11) of this text.",
    "Dates of the amendments: 12/21 in force on the day it was made (11. 3. 2021); 20/22 and 35/24 in force on the day they were made (6. 5. 2022, 27. 8. 2024) and "
    "applied from their publication; 3/25 in force the day after its publication.",
    "Kept as printed: 'treba daje sposoban' (čl. 8 e), 'stava (l)' with a letter l (čl. 10 st. 2), the same item 'sredstva za prve simboličke igre' under j) and l) "
    "(čl. 12 st. 1), '20 16-26+1)' without its opening bracket (čl. 14 st. 3), no closing bracket in čl. 8 c), čl. 14 st. 5 and čl. 20 st. 6 a) 7), '1.' for the first paragraph of čl. 16 (the "
    "others are '(2)' …), 'osim kadra iz tačke 5.3' (čl. 17 st. 1; the act has no such point), the item 'a) Pripremanje za rad' after g) (čl. 20 st. 1), "
    "items 4 to 16 of čl. 20 st. 6 b) as '(4)' … '(16)' between '3)' and '17)' (and '(7)', '(8)' in the third list of the part 'b.'), two equal items "
    "8) and 9) (čl. 22). In 12/21 the quotation opens after '(6)', and the full stop stands after the closing quotation mark, so the paragraph ends without one; so does 20/22.",
    "'b. Koordinator za obavezni program' (čl. 20, after st. 6) is printed at the margin like a paragraph, without a number: it is a paragraph of its own here. The last "
    "sentence of čl. 22 is its second paragraph. Rows of dots are kept without the spaces between them. The tables of čl. 14 are written row by row, cells joined by ' | '; the "
    "head of the first column is empty in st. 3 and 6.",
]
AMENDMENT_CHECK = (
    "Later repeal or amendment: none in the act lists of Službene novine Kantona Sarajevo 2016 to 51/26 on sluzbenilist.ba (scripts/corpus/gazette_toc.py --gazette ks, "
    "read 2027-01-01; PREDŠKOLSK, PEDAGOŠK, STANDARD, NORMATIV), which give 46/16 and the four amendments. No act list could be read for 28/16, 29/16, 20/17, 28/17, 40/17, "
    "28/18, 43/18, 8/19 and 3/21; an amendment there is unlikely, as 12/21 cites the decision with 46/16 alone.")


def read(issue: str, folder: Path, offline: bool) -> list:
    url, sha, start, number = FILES[issue]
    raw = usk.fetch(MO + url, folder / "raw" / f"{issue.replace('/', '-')}.pdf", offline)
    if hashlib.sha256(raw).hexdigest() != sha:
        raise SystemExit(f"{issue}: the file is not the one read on {READ}")
    pages = (type3_text.page_lines(raw, TABLE) if issue in ("46/16", "12/21") else usk.translated(pdf_text.page_lines(raw, GAP), LETTERS))
    lines = [line for _, _, page in pages for line in page if not RUNNING.search(line.text)]
    for line in lines:
        line.text = line.text.replace(pdf_text.MARK_OPEN, "").replace(pdf_text.MARK_CLOSE, "")   # m2, m3
    end = next(i for i, line in enumerate(lines) if line.text == number)
    first = max(i for i, line in enumerate(lines[:end]) if line.text == start)
    return lines[first:end]


def join(a: str, b: str, kept: Counter) -> str:
    if a.endswith("-") and not a.endswith(" -"):
        word = re.search(r"([^\W\d_]*)-$", a)[1]
        if word in HYPHENS or b[0].isupper():
            kept[word] += 1
            return a + b
        return a[:-1] + b
    return f"{a} {b}"


def articles_of(lines: list) -> tuple[list[dict], Counter]:
    """The articles of 46/16, by the position of each line's start."""
    out: list[dict] = []
    part, state, kept = "", "text", Counter()
    for line in lines:
        text, left = line.text, 305 if line.x0 > 300 else 59.5
        column = line.x0 - left
        if re.match(r"[IVX]+ - [A-ZČĆĐŠŽ]", text) and column < 2:
            part, state = text, "part"
        elif re.fullmatch(r"Član \d+\.", text):
            out.append({"article": f"čl. {text[5:-1]}", "part": part, "heading": "", "paragraphs": []})
            state = "heading"
        elif state == "part":
            part = f"{part} {text}"
        elif state == "heading":
            out[-1]["heading"] = f"{out[-1]['heading']} {text}".strip()
            if text.endswith(")"):
                state = "text"
        else:
            paragraphs = out[-1]["paragraphs"]
            level = next((at for at, label in LABELS if abs(column - at) < 4 and label.match(text)), None)
            if not paragraphs or level == 0 or text.startswith("Zavisno od potreba i razvijenosti"):
                paragraphs.append(text)
            elif level is not None or STARTS.match(text):
                paragraphs[-1] += "\n" + text
            else:
                paragraphs[-1] = join(paragraphs[-1], text, kept)
    for article in out:
        article["paragraphs"] = [re.sub(r"\.(?: \.)+", lambda m: m[0].replace(" ", ""), p) for p in article["paragraphs"]]
    return out, kept


def tables(articles: list[dict]) -> None:
    paragraphs = next(a for a in articles if a["article"] == "čl. 14")["paragraphs"]

    def content(text):
        return Counter(re.sub(r"[\s|-]", "", text)), Counter(re.findall(r"\d+", text))
    for number, (words, rows) in TABLES.items():
        text = paragraphs[number - 1]
        at = text.index(words) + len(words)
        if not text.startswith(f"({number}) ") or content(text[at:]) != content("\n".join(rows)):
            raise SystemExit(f"čl. 14 st. {number}: the rows are not those of the page")
        paragraphs[number - 1] = "\n".join([text[:at], *rows])


def spaces(articles: list[dict]) -> None:
    for old, new, count in SPACES:
        found = 0
        for article in articles:
            found += sum(p.count(old) for p in article["paragraphs"])
            article["paragraphs"] = [p.replace(old, new) for p in article["paragraphs"]]
        if found != count:
            raise SystemExit(f"{old!r} found {found} times")


def check_characters(lines: list, articles: list[dict]) -> None:
    """Nothing of the page is lost: the same characters, hyphens and blanks aside, in the text and in the articles."""
    page = Counter(re.sub(r"[\s-]", "", "".join(line.text for line in lines)))
    parts = list(dict.fromkeys(a["part"] for a in articles))
    text = "".join(parts + ["Član" + a["article"][4:] + "." + a["heading"] + "".join(a["paragraphs"]) for a in articles])
    if page != Counter(re.sub(r"[\s|-]", "", text)):
        raise SystemExit("characters of the page lost or added")


def build(folder: Path, offline: bool) -> tuple[list[dict], list[str], Counter]:
    lines = read("46/16", folder, offline)
    articles, kept = articles_of(lines)
    check_characters(lines, articles)
    tables(articles)
    spaces(articles)
    numbers = [a["article"] for a in articles]
    if numbers != [f"čl. {n}" for n in range(1, 26)] or any(not a["paragraphs"] or not a["heading"].endswith(")") for a in articles):
        raise SystemExit(f"articles not read: {numbers}")
    edits = json.loads((HERE / "amendments" / f"canton-sarajevo-{SLUG}.json").read_text(encoding="utf8"))
    texts = {}
    for issue in list(FILES)[1:]:
        text = ""
        for line in read(issue, folder, offline):
            text = join(text, line.text, Counter()) if text else line.text
        texts[issue] = " ".join(text.replace('(6) "Logoped', "(6) Logoped").split())
    from ks_school_bylaws import check_inserted   # here, not above: it loads zdk_education, which replaces usk.broken for every importer
    check_inserted([e for e in edits if e["op"] != "replace" or "inserted" in e], texts)
    return articles, amend.apply(articles, edits), kept


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in the act's raw/ folder")
    parser.add_argument("--print", action="store_true", help="print the articles, write nothing")
    args = parser.parse_args()
    folder = ROOT / "corpus" / "canton-sarajevo" / SLUG
    articles, log, kept = build(folder, args.offline)
    if args.print:
        for a in articles:
            print(f"## {a['article']} [{a['part']}] {a['heading']}", *a["paragraphs"], sep="\n¶ ")
        print(kept)
        return 0
    meta = {
        "title": TITLE, "jurisdiction": "canton-sarajevo", "rank": "bylaw", "gazette": f"{NAME} {', '.join(FILES)}",
        "published": {"issue": "46/16", "date": "2016-11-17",
                      "source": "the running header of the gazette page and the act list of the issue on sluzbenilist.ba"},
        "source_urls": [MO + spec[0] for spec in FILES.values()],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": len(articles),
        "notes": NOTES + [AMENDMENT_CHECK,
                          "Text as extracted (scripts/corpus/ks_preschool_standards.py): 46/16 and 12/21 are gazette pages in Type 3 fonts without Unicode maps, read by "
                          "scripts/corpus/type3_text.py; 20/22, 35/24 and 3/25 have a text layer. Enacting clause, title and signature left out, running headers "
                          "dropped; the gaps in 'odgoj no-obrazovn…' (čl. 20, twice), 'edukator -rehabilitator' (čl. 15) and 'tehnologa/ inžinjera' (čl. 17) closed. All characters of 46/16 are in the "
                          "text, and every inserted text was found in its amending act.",
                          "Edits applied: " + "; ".join(log) + ".",
                          f"Read {READ}. SHA-256: " + "; ".join(f"{issue} {spec[1]}" for issue, spec in FILES.items()) + "."],
    }
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{SLUG}: {len(articles)} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
