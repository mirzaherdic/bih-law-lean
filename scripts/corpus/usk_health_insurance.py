#!/usr/bin/env python3
"""Ingests the bylaws on health insurance and health care of Unsko-sanski kanton (MH-3402).

  python3 scripts/corpus/usk_health_insurance.py [--offline] [--only SLUG] [--table SLUG]

The acts of the canton's Assembly, Government, Ministry of Health and health insurance institute (Zavod zdravstvenog
osiguranja) are read, cut, split and amended by usk_education.py (the whole issue from www.sluzbeniglasnikusk.com, see
its docstring); this module adds their entries and their notes (usk_health_insurance_notes.py) and what they need:

  * "fixes": places where the layout step joins two printed lines, or leaves one sentence on two lines, read on the page:
    (read, meant), each found once; they differ in whitespace, except where the entry's note names a misprint;
  * ruled tables, read by their ruling lines with bpk_standards.read_pages, one row per line, the cells joined by " | "
    and a cell over several rows given once, in the row it begins in: the time limits of sick leave by diagnosis
    (12/07, item 209: the entry 'Prilog 1') and the unified list of devices (16/26, which replaces čl. 2 of 22/21). The
    list's rows are in the edit list (scripts/corpus/amendments/); build() compares them with the rows of the issue, and
    --table prints them;
  * an act in points I, II, III (29/12), which become 'čl. I', 'čl. II', 'čl. III' (as in usk_police_pay.py).
"""
import argparse
import json
import re
import sys
from functools import partial

import bpk_standards
import usk_education as usk
from usk_health_insurance_notes import NOTES

RECIPE = "usk_health_insurance.py"
OLD_FONTS = usk.WRONG_CODE_POINTS_4_21
FONTS_2007 = ("èæðÈÆÐ", "čćđČĆĐ")
PAGE_LINE = re.compile(r"SLUŽBENI GLASNIK US KANTONA")
POINT = re.compile(r"^(I{1,3})(?:\s(.*))?$")
LIST = "odluka-o-jedinstvenoj-listi-ortopedskih-pomagala"
SICK_LEAVE = "odluka-o-postupku-i-rokovima-za-utvrdjivanje-privremene-sprijecenosti-za-rad"


def fixed(lines: list[str], fixes: tuple[tuple[str, str], ...]) -> list[str]:
    text = "\n".join(lines)
    for read, meant in fixes:
        if text.count(read) != 1:
            raise SystemExit(f"fix {read!r}: found {text.count(read)} times")
        text = text.replace(read, meant)
    return text.split("\n")


def split(lines: list[str], fixes=(), list_item: str = "", positions: bool = True, annex=None, divided=(),
          symbols: bool = False) -> list[dict]:
    """divided: words the issue divides at a line end, joined here with their hyphen; each loses it. symbols: the
    bullets are the Symbol font's private-use U+F0B7, read as '•' (as in usk_health.py)."""
    lines = fixed(lines, fixes)
    for word in divided:
        if not any(word in line for line in lines):
            raise SystemExit(f"divided word not found: {word}")
        lines = [line.replace(word, word.replace("-", "")) for line in lines]
    if symbols:
        lines = [line.replace("\uf0b7", "•") for line in lines]
    articles = usk.unmask(usk.split_articles(usk.mask(lines, True), line_paragraphs=positions,
                                             list_item=re.compile(list_item) if list_item else None))
    return articles + (annex() if annex else [])


def split_points(lines: list[str]) -> list[dict]:
    articles: list[dict] = []
    for line in lines:
        point = POINT.match(line)
        if point:
            articles.append({"article": f"čl. {point[1]}", "paragraphs": [point[2]] if point[2] else []})
        elif articles:
            articles[-1]["paragraphs"].append(line)
    return articles


def table_rows(raw: bytes, first: int, last: int) -> list[list[str]]:
    """The rows of the ruled tables on pages first..last, each a list of its cells. Underlining, which the 2026 issue
    draws as a thicker rectangle inside a cell, is not a ruling line. A row whose text goes on over a page end is printed
    there as a row without a number: where its text starts in lower case or the row above has no end, the caller joins it."""
    segments = bpk_standards.ruled_segments

    def thin(reader, page):
        horizontal, vertical = segments(reader, page)
        return [s for s in horizontal if s[3] - s[1] < 1], vertical

    bpk_standards.ruled_segments = thin
    try:
        _, tables = bpk_standards.read_pages(raw, first, last)
    finally:
        bpk_standards.ruled_segments = segments
    rows: list[list[str]] = []
    for table in tables:
        for row in bpk_standards.rows_text(table, [], {}):
            rows.append([cell.strip() for cell in row.split(" | ")] if not row.startswith("| ")
                        else [""] + [cell.strip() for cell in row[2:].split(" | ")])
    return rows


def written(rows: list[list[str]], carried: tuple[str, ...]) -> list[str]:
    """The rows as lines; a row that starts with one of `carried` (the rest of a cell after a page end, read on the page)
    goes back into the text cell of the row before it."""
    out: list[list[str]] = []
    for row in rows:
        text = next(cell for cell in row if cell)
        if carried and text.startswith(carried):
            cell = next(i for i, c in enumerate(out[-1]) if len(c) > 5)
            out[-1][cell] += " " + text
        else:
            out.append(list(row))
    return [" | ".join(row).replace(" |  | ", " | | ").strip() for row in out]


REGISTER_FIELDS = (
    "Registar verificiranih apoteka zdravstvenih ustanova i apoteka u privatnoj praksi", "Naziv kantona:",
    "Naziv apoteke zdravstvene ustanove, odnosno apoteke u privatnoj praksi:", "Adresa, Općina:",
    "Podaci o odgovornoj osobi:", "Ime (ime jednog roditelja) prezime:", "Broj licence:", "Rok važenja licence:",
    "Izmjena podataka:", "Dopuna podataka:")


def issue_bytes(slug: str, issue: dict, offline: bool) -> bytes:
    folder = usk.ROOT / "corpus" / usk.JURISDICTION / slug / "raw"
    return usk.fetch(usk.issue_url(issue), folder / issue["file"], offline)


def limits() -> list[dict]:
    """12/07, item 209, pages 13 to 27: the annex the decision's čl. 2 calls Prilog 1."""
    issue = ACTS[SICK_LEAVE]["issue"]
    rows = written(table_rows(issue_bytes(SICK_LEAVE, issue, True), 13, 27), ())
    # the last letter of the cell is drawn over the ruling line: "mensruacijskim ciklusom"
    rows = fixed(rows, (("mensruacijski ciklusom | m do 3 dana", "mensruacijskim ciklusom | do 3 dana"),))
    return [{"article": "Prilog 1", "heading": LIMITS_TITLE, "paragraphs": rows}]


def register_form() -> list[dict]:
    """31/24, item 1529: the form after the signature, its printed fields in order (read on the page)."""
    return [{"article": "Prilog 1", "paragraphs": ["\n".join(REGISTER_FIELDS)]}]


def device_list(offline: bool) -> list[str]:
    amendment = ACTS[LIST]["amendments"][0]
    rows = written(table_rows(issue_bytes(LIST, amendment, offline), 184, 201), LIST_CARRIED)
    return fixed(rows, (("Šifra pomagal a", "Šifra pomagala"),))   # the word is divided in the narrow cell


def check_list(offline: bool) -> None:
    edits = json.loads((usk.HERE / "amendments" / f"{usk.JURISDICTION}-{LIST}.json").read_text(encoding="utf8"))
    intro, *rows = edits[0]["paragraphs"][0].split("\n")
    if rows != device_list(offline):
        raise SystemExit(f"{LIST}: the rows of the edit list are not the rows of 16/26")


LIMITS_TITLE = ("Rokovi do kojih može trajati privremena nesposobnost za rad zbog bolesti, ozljede ili drugih okolnosti koje "
                "utvrđuje izabrani doktor medicine primarne zdravstvene zaštite prema Međunarodnoj klasifikaciji bolesti i "
                "srodnih zdravstvenih problema")
LIST_CARRIED = ("ekstremitet. Uz protezu", "Korekciona stakla mogu se", "implantant", "prijedlog kliničkog konzilija)",
                "- srčana slabost sa", "Osigurana lica kojima inzulinska", "nema kontrole sfinktera", "što osigurano lice iskoristi")

ACTS = {
    "odluka-o-neposrednom-ucescu-osiguranih-lica-u-troskovima-koristenja-zdravstvene-zastite": {
        "title": "Odluka o neposrednom učešću osiguranih lica u troškovima korištenja zdravstvene zaštite na teritoriji "
                 "Unsko-sanskog kantona",
        "issue": {"number": "17/22", "date": "2022-06-02", "file": "6298ab5392cb0_17.pdf", "id": 581,
                  "masthead": "Četvrtak 2. juna 2022.", "consolidated": True},
        "number": "760.", "start": "ODLUKA O NEPOSREDNOM UČEŠĆU",
        "amendments": [
            {"number": "2/24", "date": "2024-01-17", "file": "65a845f17994e_02.pdf", "id": 640, "item": "10.",
             "joined_number": True, "title": "Odluka o izmjeni Odluke", "articles": "čl. 1 (čl. 4 st. 2), čl. 2 (entry into force)"},
            {"number": "26/24", "date": "2024-09-18", "file": "66eaba347ada9_26.pdf", "id": 664, "item": "1247.",
             "joined_number": True, "title": "Odluka o izmjeni Odluke", "articles": "čl. 1 (čl. 4 st. 2), čl. 2 (entry into force)"}],
        # the heading of čl. 10a is printed without the word "Član"
        "fixes": (("2,00 KM 12.EKG", "2,00 KM\n12.EKG"), ("15,00 KM 28.spirometrija", "15,00 KM\n28.spirometrija"),
                  ("10,00 KM 29.bronhoskopija", "10,00 KM\n29.bronhoskopija"), ("10,00 KM 92 ambulantna", "10,00 KM\n92 ambulantna"),
                  ("iz člana 9. tačka 4.\nZakona", "iz člana 9. tačka 4. Zakona"), ("\n10a.\n", "\nČlan 10a.\n")),
        "list_item": r"^(\d+\.\s?\S|92 )", "expected": 22,
    },
    "odluka-o-obimu-prava-na-koristenje-ortopedskih-i-drugih-pomagala": {
        "title": "Odluka o obimu prava na korištenje ortopedskih i drugih pomagala, zubnoprotetske pomoći i zubnoprotetskih "
                 "nadomjestaka koji se obezbjeđuju u Zavodu zdravstvenog osiguranja Unsko-sanskog kantona",
        "issue": {"number": "17/22", "date": "2022-06-02", "file": "6298ab5392cb0_17.pdf", "id": 581,
                  "masthead": "Četvrtak 2. juna 2022.", "consolidated": True},
        "number": "761.", "start": "ODLUKA O OBIMU PRAVA NA", "amendments": [], "expected": 20,
        "fixes": (("iz člana 1.\nOdluke", "iz člana 1. Odluke"),),
        "consolidation": {
            "status": "official",
            "by": "Assembly of Unsko-sanski kanton (its Komisija za Ustavna, zakonodavno-pravna i pitanja evropskih integracija)",
            "by_bs": "Komisija za Ustavna, zakonodavno-pravna i pitanja evropskih integracija Skupštine Unsko-sanskog kantona",
            "evidence": "The consolidated text was established on 16. 5. 2022 by the Assembly's Komisija za Ustavna, "
                        "zakonodavno-pravna i pitanja evropskih integracija"},
    },
    LIST: {
        "title": "Odluka o jedinstvenoj listi ortopedskih pomagala, zubnoprotetskih sredstava, sanitarnih sprava i "
                 "endoproteza",
        "issue": {"number": "22/21", "date": "2021-07-27", "file": "610029381eb0b_22.pdf", "id": 549,
                  "masthead": "Utorak, 27. juli 2021.", "translate": OLD_FONTS},
        "number": "752.", "start": "O D L U K U",
        "amendments": [{"number": "16/26", "date": "2026-06-19", "file": "6a353de0e62d9_16.pdf", "id": 726, "item": "737.",
                        "joined_number": True, "title": "Odluka o izmjenama i dopunama Odluke",
                        "articles": "čl. 1 (čl. 2 replaced), čl. 2-4 (its own transitional and final rules)"}],
        "expected": 4,
    },
    "odluka-o-koristenju-zdravstvene-zastite-van-podrucja-kantona-i-u-inostranstvu": {
        "title": "Odluka o uvjetima i načinu korištenja zdravstvene zaštite osiguranih lica Zavoda van područja Unsko-sanskog "
                 "kantona i u inostranstvu",
        "issue": {"number": "27/19", "date": "2019-10-29", "file": "5db8ad61af29c_27.pdf", "id": 487,
                  "masthead": "Utorak, 29. oktobar 2019.", "translate": OLD_FONTS},
        # the title's first line has a letter with a wrong code point ("NAĈINU"), so its second line opens the act
        "number": "949.", "start": "KORIŠTENJA ZDRAVSTVENE ZAŠTITE", "amendments": [], "expected": 30,
        "fixes": (("prezime,\nJMBG", "prezime, JMBG"), ("doma zdravlja Prilikom", "doma zdravlja\nPrilikom")),
        "symbols": True, "list_item": r"^(\d+\. |•)", "paragraphs_by_position": True,
    },
    "odluka-o-naknadi-troskova-prijevoza-osiguranim-licima": {
        "title": "Odluka o naknadi troškova prijevoza osiguranim licima Zavoda u vezi korištene zdravstvene zaštite u "
                 "zdravstvenim ustanovama van područja Unsko-sanskog kantona",
        "issue": {"number": "27/19", "date": "2019-10-29", "file": "5db8ad61af29c_27.pdf", "id": 487,
                  "masthead": "Utorak, 29. oktobar 2019.", "translate": OLD_FONTS},
        "number": "950.", "start": "ODLUKU", "amendments": [], "expected": 13, "paragraphs_by_position": True,
    },
    "pravilnik-o-povratu-sredstava-osiguranim-licima": {
        "title": "Pravilnik o načinu i postupku povrata sredstava osiguranim licima utrošenih za ostvarivanje prava iz "
                 "obaveznog zdravstvenog osiguranja",
        "issue": {"number": "4/15", "date": "2015-05-20", "file": "sl_glasnik_2015/4-15.pdf", "id": 24,
                  "masthead": "Srijeda, 20. maja 2015."},
        # the item's number is drawn inside čl. 4; the act follows the signature of the one before it
        "number": "Broj: 01-37-2728/14 Predsjednik upravnog odbora Bihać, 14.05.2014 Asmir Hadžipašić dipl. ecc.",
        "start": "PRAVILNIK",
        "amendments": [{"number": "27/19", "date": "2019-10-29", "file": "5db8ad61af29c_27.pdf", "id": 487, "item": "951.",
                        "joined_number": True, "translate": OLD_FONTS, "title": "Odluka o izmjenama i dopunama Pravilnika",
                        "articles": "čl. 1 (čl. 7 st. 1 tač. e), čl. 2 (čl. 8 replaced), čl. 3 (entry into force)"}],
        "fixes": (("osiguranja I. Opće odredbe", "osiguranja\nI. Opće odredbe"), ("osiguranja, 179.\n", "osiguranja,\n"),
                  ("medicine, -- naplati", "medicine,\n-- naplati"), ("uslugu, -- uputi", "uslugu,\n-- uputi"),
                  ("indicirana, -- odbije", "indicirana,\n-- odbije"), ("materijala, -- naplati", "materijala,\n-- naplati")),
        "divided": ("pod-razumijeva", "zdrav-stvenoj", "zdrav-stvenog", "Služ-beni", "osigura-nika", "proslije-đuje"),
        "list_item": r"^-- ", "expected": 10, "paragraphs_by_position": True,
    },
    SICK_LEAVE: {
        "title": "Odluka o postupku i rokovima za utvrđivanje privremene spriječenosti za rad osiguranika Zavoda "
                 "zdravstvenog osiguranja Unsko-sanskog kantona",
        "issue": {"number": "12/07", "date": "2007-06-20", "file": "sl_glasnik_2007/12_2007.pdf", "id": 210,
                  "masthead": "20. juna 2007.", "translate": FONTS_2007},
        "number": "208.", "start": "ODLUKU", "end": "Broj 01-37-744/07",
        "amendments": [{"number": "16/07", "date": "2007-09-10", "file": "sl_glasnik_2007/16_2007.pdf", "id": 214,
                        "item": "346.", "joined_number": True, "translate": FONTS_2007, "end": "Broj 01-37-2190/07",
                        "title": "Odluka o izmjenama i dopunama Odluke", "articles": "čl. 1-8, čl. 9 (entry into force)"}],
        "fixes": (("stav 1.\nZakona", "stav 1. Zakona"), ("PRIV-\nREMENE", "PRIVREMENE"), ("OB--5", "OB-5")),
        "divided": ("zdrav-stvenoj", "spriječe-nosti"),
        "repealed": {"čl. 12": {"by": "16/07 čl. 6", "footnote": "Član 12. briše se."}},
        "annex": limits, "expected": 24, "paragraphs_by_position": True,
    },
    "pravilnik-o-naknadi-place-za-vrijeme-privremene-sprijecenosti-za-rad": {
        "title": "Pravilnik o uvjetima i načinu ostvarivanja prava na naknadu plaće odnosno novčanu naknadu, visini naknade "
                 "plaće i najvišeg iznosa naknade plaće koja se isplaćuje na teret sredstava obaveznog zdravstvenog "
                 "osiguranja za vrijeme privremene spriječenosti za rad osiguranika",
        "issue": {"number": "2/10", "date": "2010-02-25", "file": "sl_glasnik_2010/sl_br_2_2010.pdf", "id": 139,
                  "masthead": "25. februara 2010."},
        "number": "13.", "start": "PRAVILNIK", "end": "Broj 01-37-673/10", "amendments": [], "expected": 19,
        "fixes": (("iz člana 42.\nZakona", "iz člana 42. Zakona"), ("tačke 1. i 2.\nZakona", "tačke 1. i 2. Zakona"),
                  ("odnosno 57.\nZakona", "odnosno 57. Zakona")),
        "list_item": r"^\d\. ", "paragraphs_by_position": True,
    },
    "odluka-o-najvisem-iznosu-naknade-place": {
        "title": "Odluka o utvrđivanju najvišeg iznosa naknade plate koja se isplaćuje na teret sredstava Zavoda "
                 "zdravstvenog osiguranja Unsko-sanskog kantona",
        "issue": {"number": "29/12", "date": "2012-12-05", "file": "sl_glasnik_2012/sl_gl_br_29.pdf", "id": 111,
                  "masthead": "5. decembra 2012.", "skip_white": False},
        "number": "969.", "start": "ODLUKU", "end": "Broj 01-37-6883-12", "points": True, "amendments": [], "expected": 3,
    },
    "pravilnik-o-kriterijima-za-banjsko-lijecenje-i-medicinsku-rehabilitaciju": {
        "title": "Pravilnik o kriterijima za upućivanje osiguranih lica Zavoda zdravstvenog osiguranja Unsko-sanskog kantona "
                 "na banjsko liječenje i medicinsku rehabilitaciju",
        "issue": {"number": "3/20", "date": "2020-02-06", "file": "5e3cad47bb1d9_03.pdf", "id": 496,
                  "masthead": "Četvrtak, 6. februar 2020.", "translate": OLD_FONTS},
        "number": "96.", "start": "PRAVILNIK", "amendments": [], "expected": 22,
        # čl. 9 point 1 has a second sentence on a line of its own
        "fixes": (("operatera.\nObavezno", "operatera. Obavezno"),),
        "list_item": r"^\d+\. ", "paragraphs_by_position": True,
    },
    "pravilnik-o-slobodnom-izboru-doktora-primarne-zdravstvene-zastite": {
        "title": "Pravilnik o načinu ostvarivanja prava na slobodan izbor doktora medicine i doktora stomatologije primarne "
                 "zdravstvene zaštite u Unsko-sanskom kantonu",
        "issue": {"number": "17/16", "date": "2016-11-01", "file": "58734c3e25a10_17.pdf", "id": 375,
                  "masthead": "Utorak, 1. novembra 2016."},
        "number": "907.", "start": "PRAVILNIK",
        "amendments": [{"number": "34/18", "date": "2018-12-17", "file": "5c1833483067a_34.pdf", "id": 457, "item": "980.",
                        "joined_number": True, "translate": OLD_FONTS, "title": "Pravilnik o dopuni Pravilnika",
                        "articles": "čl. 1 (čl. 11, new st. 6), čl. 2 (entry into force)"}],
        "expected": 15,
    },
    "pravilnik-o-registru-verificiranih-apoteka": {
        "title": "Pravilnik o sadržaju i načinu vođenja Registra verificiranih apoteka zdravstvenih ustanova i apoteka u "
                 "privatnoj praksi za teritoriju Unsko-sanskog kantona",
        "issue": {"number": "31/24", "date": "2024-10-31", "file": "672499a41390d_31.pdf", "id": 673,
                  "masthead": "Četvrtak, 31. oktobra 2024."},
        "number": "1529.", "start": "P R A V I L N I K", "amendments": [], "expected": 6,
        "annex": register_form, "paragraphs_by_position": True,
    },
    "odluka-o-organizaciji-i-radu-mrtvozornicke-sluzbe": {
        "title": "Odluka o utvrđivanju organizacije i rada mrtvozorničke službe na području Unsko-sanskog kantona",
        "issue": {"number": "25/26", "date": "2026-10-09", "file": "6ac93dc543a9c_25.pdf", "id": 735,
                  "masthead": "Petak, 9. oktobra 2026."},
        "number": "1319.", "start": "O D L U K U", "amendments": [],
        # the heading of čl. 1 is printed with a letter: "Član l."
        "fixes": ((" Član l. (Predmet Odluke) Ovom", "\nČlan 1.\n(Predmet Odluke)\nOvom"), ("slučaj evima", "slučajevima"),
                  ("članom 25.\nPravilnika", "članom 25. Pravilnika"), ("članom 208.\nZakona", "članom 208. Zakona"),
                  ("mrtvozornicima.\nDomovi", "mrtvozornicima. Domovi")),
        "list_item": r"^\d\. (Grad|Općina) ", "expected": 13,
    },
}
for entry in ACTS.values():
    entry.setdefault("monks", [])
    entry.setdefault("hyphens_read", ", ".join([entry["issue"]["number"]] + [a["number"] for a in entry["amendments"]]))
    entry["rank"], entry["recipe"] = "bylaw", RECIPE
    entry["split"] = split_points if entry.get("points") else partial(
        split, fixes=entry.get("fixes", ()), list_item=entry.get("list_item", ""), positions=entry.get("positions", True),
        annex=entry.get("annex"), divided=entry.get("divided", ()), symbols=entry.get("symbols", False))


def finish(slug: str) -> None:
    """What usk.build does not write into meta.json, and the notes on hyphens and lines where these acts differ."""
    act = ACTS[slug]
    path = usk.ROOT / "corpus" / usk.JURISDICTION / slug / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    notes = meta.pop("notes")
    if act.get("divided"):
        place = next(i for i, note in enumerate(notes) if note.startswith("Hyphens at line ends were kept"))
        notes[place] = ("The issue divides words at line ends; those the text layer joined with their hyphen were written "
                        f"without it: {', '.join(act['divided'])}. The hyphens of compounds (Unsko-sanskog) were kept.")
    if act.get("fixes"):
        notes.append(f"Lines the text layer joins or breaks otherwise than the page were set right in {len(act['fixes'])} "
                     f"places (\"fixes\" in scripts/corpus/{RECIPE}).")
    meta |= {k: act[k] for k in ("consolidation", "paragraphs_by_position", "repealed") if k in act}
    path.write_text(json.dumps(meta | {"notes": notes}, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted(ACTS), help="build one act")
    parser.add_argument("--table", action="store_true", help="print the rows of the device list as read from 16/26")
    args = parser.parse_args()
    if args.table:
        print("\n".join(device_list(args.offline)))
        return 0
    usk.ACTS.update(ACTS)
    usk.NOTES.update(NOTES)
    for slug in [args.only] if args.only else ACTS:
        if slug == LIST:
            check_list(args.offline)
        if slug == SICK_LEAVE and not args.offline:
            issue_bytes(slug, ACTS[slug]["issue"], False)
        usk.build(slug, args.offline, False)
        finish(slug)
    return 0


if __name__ == "__main__":
    sys.exit(main())
