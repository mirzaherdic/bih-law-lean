#!/usr/bin/env python3
"""Ingests the Council of Ministers' decisions on allowances and rewards in the institutions of Bosnia and Herzegovina (MH-1890, MH-1916).

  python3 scripts/corpus/state_allowance_bylaws.py [--offline] [--only TEXT]

Twelve decisions under the Zakon o plaćama i naknadama u institucijama BiH: meals (47/25), the holiday allowance (38/09 with
70/09 and 87/15) and its amount for 2024 to 2027, travel (6/12 with 10/18 and 75/18), accommodation and separate life (42/12
with five amending acts), accommodation of protected persons (10/10), another post (58/09), rewards (31/10 with 4/23 and 32/23)
and sick pay (6/26, which ended the decision of 2009 in state_pay_bylaws.py). With MH-1916 also the per diem amounts (32/07
with 6/12, 42/12 and 52/24), from the ministry's unofficial consolidation to 42/12, its table compared with 42/12's own page. Texts: free act pages of sluzbenilist.ba; the
Ministry of Finance and Treasury's copies, read from the Wayback Machine, for the acts of 2009. The amending acts are applied
from scripts/corpus/amendments/. The build is labour_bylaws.py's. Python 3 standard library and the vendored pypdf.
"""
import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import pdf_text  # noqa: E402
import state_pay_bylaws as pay  # noqa: E402
import yu_font  # noqa: E402

BIH, GAZETTE, COPY = pay.BIH, pay.GAZETTE, pay.COPY
LAW = "Zakon o plaćama i naknadama čl. "
ATTACHMENT = "https://web.archive.org/web/{}id_/https://mft.gov.ba/Content/OpenAttachment?id={}&lang=bs"
PAGE = ("Text: the act page of sluzbenilist.ba, which says the act 'was not entered in Bosnian'; the Latin text on the page is the one taken.")


def decision(slug: str, title: str, issue: str, date: str, url: str, law: str, notes: list[str], check: str, **extra) -> dict:
    act = pay.decision(slug, title, issue, date, url, LAW + law, [*notes, pay.CHECK.format(check)], **{"reader": read, **extra})
    act["published"]["source"] = act["published"]["source"].replace("MH-1879", "MH-1890")
    return act


def amending(act: str, key: str) -> dict:
    return {"act": act, "file": act.replace("/", "-") + ".html", "url": key if key.startswith("http") else GAZETTE + key}


def read(raw: bytes) -> list[str]:
    """state_pay_bylaws.read, with the division title printed before 'Član 1.' kept."""
    lines = pay.read(raw)
    every = labour_bylaws.text_lines({}, raw)
    before = every[every.index("Član 1.") - 1] if "Član 1." in every else ""
    return [lines[0], before, *lines[1:]] if before.startswith("DIO ") else lines


def amendment_lines(raw: bytes) -> list[str]:
    lines = labour_bylaws.text_lines({}, raw)
    return [yu_font.decode(line) for line in lines] if any("^lan" in line for line in lines) else lines


def amount(year: int, issue: str, date: str, key: str, km: str, vm: str, adopted: str) -> dict:
    return decision(
        f"odluka-o-visini-regresa-za-godisnji-odmor-u-institucijama-bosne-i-hercegovine-za-{year}-godinu",
        f"Odluka o visini regresa za godišnji odmor {BIH} za {year}. godinu", issue, date, GAZETTE + key, "33 st. 2",
        [f"Decision of the Council of Ministers under čl. 33 st. 2 of the Zakon o plaćama i naknadama {BIH}, {adopted} (VM broj {vm}): the holiday "
         f"allowance for {year} is {km} KM. In force on adoption (čl. 5). " + PAGE], f"no decision amends or replaces the amount for {year}.")


RIGHT, RIGHT_SLUG = pay.RIGHT, pay.RIGHT_SLUG
MEALS = decision(
    "odluka-o-visini-novcane-naknade-zaposlenim-u-institucijama-bosne-i-hercegovine-za-ishranu-u-toku-rada",
    f"Odluka o visini novčane naknade zaposlenim {BIH} za ishranu u toku rada", "47/25", "2025-08-05", GAZETTE + "TP8h0o0751M=", "32 st. 2",
    ["Decision of the Council of Ministers, 28 July 2025 (VM broj 97/25), on the meal allowance; in force on adoption, applied from 1 July 2025 (čl. 6). "
     "It ended the decision of 42/12, amended by 28/19 and 60/22 (čl. 4), whose allowance was a fixed amount.", PAGE], "no amending act.")
REGRES = decision(
    RIGHT_SLUG + "regres-za-godisnji-odmor-u-institucijama-bosne-i-hercegovine", f"{RIGHT}regres za godišnji odmor {BIH}", "38/09, 70/09, 87/15",
    "2009-05-18", "https://web.archive.org/web/20200905060641id_/http://www.mft.gov.ba/bos/images/stories/odluke/regres_BS.pdf", "30 st. 2, 33",
    ["Decision of the Council of Ministers, 26 March 2009 (VM broj 78/09), on the holiday allowance; in force on the day after publication, applied from "
     "1 January 2009 (čl. 6). The amount is set for each year by a decision of its own.", COPY + " Latin YU font, decoded with yu_font.py. The text of "
     "70/09 is the ministry's copy too; that of 87/15 is the act page of sluzbenilist.ba."],
    "70/09 (VM broj 189/09) and 87/15 (VM broj 162/15) are the only amending acts.", amendment_reader=amendment_lines, joins=["Odluka stupa na snagu narednog dana"],
    amendments=[amending("70/09", ATTACHMENT.format("20240921220209", "b30cbb88-6419-4b8b-ab7e-8181ea88cc6e")), amending("87/15", "bmFn8jZl654=")])
TRAVEL = decision(
    "odluka-o-nacinu-i-postupku-ostvarivanja-prava-zaposlenih-u-institucijama-bosne-i-hercegovine-na-naknadu-za-sluzbeno-putovanje",
    f"Odluka o načinu i postupku ostvarivanja prava zaposlenih {BIH} na naknadu za službeno putovanje", "6/12, 10/18, 75/18", "2012-01-24",
    GAZETTE + "uLVrvdPAPqE=", "30 st. 2, 40",
    ["Decision of the Council of Ministers, 21 December 2011 (VM 241/11), on official travel; in force on the day after publication, applied from 1 January "
     "2012 (čl. 14).", PAGE, "The amount of the per diem in BiH and in each foreign country is in separate decisions (čl. 4 st. 2, 3: 32/07 with 6/12, 42/12 "
     "and 52/24), which are not in corpus/.",
     "Kept as printed: čl. 7 st. 6 and čl. 10 st. 2 cite 'stav (3)' of čl. 10, which 10/18 made st. 5; 'u skaldu' (čl. 7 st. 7); 'Bosne i i Hercegovine' (čl. 7 "
     "st. 5); 'zarez i riječi \"i članovi kolegija …\"' of 75/18 gives ', i članovi' in čl. 7 st. 4."],
    "10/18 (VM broj 320/17) and 75/18 (VM broj 190/18) are the only amending acts.", end="VM 241/11",
    amendments=[amending("10/18", "XYgztz5k76kjn45hBmLthg3A="), amending("75/18", "jsuM9IKuKOo=")])
SEPARATE = decision(
    "odluka-o-nacinu-i-postupku-ostvarivanja-prava-zaposlenih-u-institucijama-bosne-i-hercegovine-na-troskove-smjestaja-naknadu-za-odvojeni-zivot-i-"
    "naknadu-za-privremeno-rasporedjivanje",
    f"Odluka o načinu i postupku ostvarivanja prava zaposlenih {BIH} na troškove smještaja, naknadu za odvojeni život i naknadu za privremeno "
    "raspoređivanje", "42/12, 78/12, 51/13, 68/18, 79/22, 24/23", "2012-05-31", GAZETTE + "wXQ0tcXNCU4=", "30 st. 2, 37 st. 1",
    ["Decision of the Council of Ministers, 18 April 2012 (VM broj 46/12), on accommodation costs, separate life and temporary assignment; in force with the "
     "budget law for 2012, applied from 1 May 2012, the rules on accommodation from 1 June 2012 (čl. 23).", PAGE,
     "24/23 puts shares of the pay base in the place of fixed amounts; its quoted words end in a period, which is left out where the sentence goes on or has "
     "its own. It cites '400,00 KM' in čl. 13 t. b), which prints '400 KM'; read as that amount.",
     "Kept as printed: 'nakadu' (čl. 3 st. 2), 'smješaja' (čl. 13)."],
    "78/12, 51/13, 68/18, 79/22 and 24/23 (VM broj 142/12, 131/13, 170/18, 119/22, 61/23) are the only amending acts.",
    joins=["Stupanjem na snagu ove Odluke prestaje da važi"],
    corrections=[("DIO DRUG I - ", "DIO DRUGI - ", "a space inside the word on the page")],
    amendments=[amending("78/12", "YJBvrAz1uEc="), amending("51/13", "Ojo2mohz4nh78h77ZWXQM="), amending("68/18", "nTQpgztz5k76kjn45huznjfM="),
                amending("79/22", "n0uy32DmMtk="), amending("24/23", "2vb0ytOwZvU=")])
PROTECTED = decision(
    "odluka-o-nacinu-i-postupku-ostvarivanja-prava-pojedinih-izabranih-i-imenovanih-lica-u-institucijama-bosne-i-hercegovine-na-troskove-smjestaja",
    f"Odluka o načinu i postupku ostvarivanja prava pojedinih izabranih i imenovanih lica {BIH} na troškove smještaja", "10/10", "2010-02-09",
    GAZETTE + "Ezjf9y7BwDU=", "37 st. 3",
    ["Decision of the Council of Ministers, 20 August 2009 (VM broj 339/09), on accommodation of protected elected and appointed persons; in force on the day "
     "after publication, applied from 1 July 2009 (čl. 6).", PAGE], "no amending act.")
POST = decision(
    "odluka-o-nacinu-i-postupku-ostvarivanja-prava-na-naknadu-drzavnih-sluzbenika-za-obavljanje-poslova-drugog-radnog-mjesta-u-institucijama-bosne-i-"
    "hercegovine",
    f"Odluka o načinu i postupku ostvarivanja prava na naknadu državnih službenika za obavljanje poslova drugog radnog mjesta {BIH}", "58/09",
    "2009-07-27", ATTACHMENT.format("20240713213247", "5867d705-4da7-41fc-bdcd-f4a6f5efbe9a"), "30 st. 2, 38",
    ["Decision of the Council of Ministers, 17 June 2009 (VM broj 170/09), on the allowance of civil servants for the work of another post; in force on the day "
     "after publication (čl. 8).", COPY + " An older copy of the ministry (YU font) has the same text."], "no amending act.")
REWARDS = decision(
    "odluka-o-okvirnim-kriterijima-za-dodjelu-novcane-nagrade-zaposlenim-u-institucijama-bosne-i-hercegovine",
    f"Odluka o okvirnim kriterijima za dodjelu novčane nagrade zaposlenim {BIH}", "31/10, 4/23, 32/23", "2010-04-20", GAZETTE + "DcK9GjXXToc=",
    "27 st. 5",
    ["Decision of the Council of Ministers, 25 March 2010 (VM broj 64/10), on the framework criteria for rewards; in force on adoption (čl. 9).", PAGE,
     "Kept as printed: 'odnosnog radnog mjesta' and 'spašavanju ljudskih života, državne i imovine građana' (čl. 2)."],
    "4/23 (VM broj 178/22) and 32/23 (VM broj 92/23) are the only amending acts.",
    amendments=[amending("4/23", "GlH7MaYK5GU="), amending("32/23", "yTQCUysmfHc=")])
SICK = decision(
    RIGHT_SLUG + "naknadu-za-vrijeme-privremene-sprijecenosti-za-rad-u-institucijama-bosne-i-hercegovine",
    f"{RIGHT}naknadu za vrijeme privremene spriječenosti za rad {BIH}", "6/26", "2026-01-27", GAZETTE + "yQo5HSa77mM=", "30 st. 2, 34",
    ["Decision of the Council of Ministers, 30 October 2025 (VM broj 185/25), on sick pay; in force on adoption, applied from 1 October 2025 (čl. 7). It ended "
     "the decision of 58/09 (čl. 6).", PAGE], "no amending act.")
ROW = re.compile(r"^(\d{1,3}[.:]?)(?: (\D.*?))?(?: (\d{2,3}))?$")   # "4: ARGENTINA 92", or the row's number alone
LIST_TITLE = "Spisak zemalja sa utvrđenim iznosom dnevnice po zemljama"


def table_rows(lines: list[str]) -> list[str]:
    """The rows of the list of countries, '1. ALBANIJA | 117', from a source that prints a row on one line or on several."""
    rows, cells = [], []
    for line in lines:
        cells.append(line)
        match = ROW.match(" ".join(cells))
        if match and match[2] and match[3]:
            rows.append(f"{match[1]} {match[2]} | {match[3]}")
            cells = []
    if cells or [int(re.match(r"\d+", row)[0]) for row in rows] != list(range(1, 150)):
        raise SystemExit(f"list of countries: {len(rows)} rows read, left over {cells}")
    return rows


def per_diem_table(lines: list[str]) -> tuple[int, int, list[str]]:
    """(first line of the header, line after the last row, rows)."""
    start = lines.index("Redni")
    first = next(i for i in range(start, len(lines)) if lines[i].startswith("1."))
    end = next(i for i in range(first, len(lines)) if lines[i].startswith("Član "))
    return start, end, table_rows(lines[first:end])


def read_per_diem(raw: bytes) -> list[str]:
    """state_pay_bylaws.read without the ministry's table: 42/12, which wrote it, is read from the gazette page."""
    lines = pay.read(raw)
    start = lines.index("Redni")
    end = next(i for i in range(start, len(lines)) if lines[i].startswith("Član "))
    return lines[:start] + lines[end:]


def per_diem_amendment(raw: bytes) -> list[str]:
    """The act page's lines; the table of 42/12 with one line per row."""
    lines = labour_bylaws.text_lines({}, raw)
    if "Redni" not in lines:
        return lines
    start, end, rows = per_diem_table(lines)
    return [*lines[:start], "Redni broj | Naziv zemlje | Iznos dnevnice KM", *rows, *lines[end:]]


def check_per_diem() -> None:
    """The ministry's table must be that of 42/12, row by row; meta.json gets the consolidation's status."""
    folder = labour_bylaws.folder(PER_DIEM)
    raw = next(path for path in (folder / "raw").iterdir() if path.read_bytes()[:4] == b"%PDF").read_bytes()
    # rows 39 and 104 stand at the head of a page, where pdf_lines takes their amounts for page numbers
    pages = pdf_text.paragraphs(pdf_text.drop_running(pdf_text.page_lines(raw), re.compile(r"^\d{3}$")))
    copy = per_diem_table([" ".join(line.split()) for line in pages if line.strip()])[2]
    gazette = per_diem_table(labour_bylaws.text_lines({}, (folder / "raw" / "42-12.html").read_bytes()))[2]
    if [labour_bylaws.squeeze(row) for row in copy] != [labour_bylaws.squeeze(row) for row in gazette]:
        raise SystemExit("list of countries: " + "; ".join(f"{a!r} / {b!r}" for a, b in zip(copy, gazette) if a != b))
    meta = json.loads((folder / "meta.json").read_text(encoding="utf8"))
    meta["consolidation"] = {"status": "unofficial", "by": "Ministry of Finance and Treasury of BiH", "by_bs": "Ministarstvo finansija i trezora BiH",
                             "label": "Neslužbeni prečišćeni tekst", "evidence": "Text: 'Neslužbeni prečišćeni tekst"}
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


PER_DIEM = decision(
    "odluka-o-visini-dnevnica-za-sluzbena-putovanja-zaposlenim-u-institucijama-bosne-i-hercegovine",
    f"Odluka o visini dnevnica za službena putovanja zaposlenim {BIH}", "32/07, 6/12, 42/12, 52/24", "2007-04-30",
    ATTACHMENT.format("20240920001351", "d18b7a24-4350-4e73-b8a2-99d03592b0f6"), "40",
    ["Decision of the Council of Ministers, 28 March 2007 (VM broj 29/07), on the amounts of the per diem for official travel; in force on the eighth day "
     "after publication, applied from 1 April 2007 (čl. 6). It was adopted under čl. 50 of the Zakon o radu " + BIH + ", before the Zakon o plaćama i "
     "naknadama; its amending acts name the same article.",
     "Text: 'Neslužbeni prečišćeni tekst (“Službeni glasnik BiH”, br. 32/07, 06/12 i 42/12)' of the Ministry of Finance and Treasury, read from the "
     "Wayback Machine. The text of 32/07 itself needs a subscription and was not compared.",
     "čl. 2 st. 2 is taken from the act page of 42/12, which wrote it; the ministry's text leaves out 'čini sastavni dio ove Odluke'. The 149 rows of the "
     "two tables agree. The rows are written 'number name | amount'. 52/24 was applied by the project.",
     "The per diem in BiH: 50,00 KM at first, 25,00 KM from 1 January 2012 (6/12, adopted on 21 December 2011), 40,00 KM from 4 July 2024 (52/24, in force on "
     "adoption). The list of countries is that of 42/12, applied from 1 May 2012; the list of 32/07 before it was not read.",
     "Kept as printed: 'Sužbeni glasnik' (preamble); 'zamalja' (čl. 2 st. 2); in the list '4:', '41' without a stop, 'BURUND1 REPUBLIKA' and the opening "
     "brackets before NIZOZEMSKA, PANAMA and PARAGVAJ; the bracket not closed after 'VM broj 390/98' (čl. 5)."],
    "6/12 (VM broj 240/11), 42/12 (VM broj 44/12) and 52/24 (VM broj 126/24) are the only amending acts; 2007 was read too (MH-1916), its issues 17 and "
    "25 are not covered.", reader=read_per_diem, amendment_reader=per_diem_amendment, consolidated=True,
    amendments=[amending("6/12", "fPbidpQa8Vo="), amending("42/12", "C6Ajrgztz5k76kjn45hyery8="), amending("52/24", "eKgztz5k76kjn45hospPr378=")])
PER_DIEM["published"]["source"] = PER_DIEM["published"]["source"].replace("MH-1890", "MH-1916")
ACTS = [
    MEALS, REGRES,
    amount(2024, "52/24", "2024-07-30", "8LZBenlfH38=", "450,00", "128/24", "4 July 2024"),
    amount(2025, "21/25", "2025-04-11", "gztz5k76kjn45hKWtaBdP8Og=", "631,50", "269/24", "19 December 2024"),
    amount(2026, "48/25", "2025-08-08", "YEgeXoy9mcM=", "690,86", "104/25", "24 July 2025"),
    amount(2027, "86/26", "2026-12-01", "zdh7HPeL2vk=", "785,50", "191/26", "28 October 2026"),
    TRAVEL, SEPARATE, PROTECTED, POST, REWARDS, SICK, PER_DIEM,
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    parser.add_argument("--only", default="", help="build only the acts whose slug contains this text")
    args = parser.parse_args()
    for act in ACTS:
        if args.only in act["slug"]:
            labour_bylaws.build(act, args.offline)
            if act is PER_DIEM:
                check_per_diem()
    return 0


if __name__ == "__main__":
    sys.exit(main())
