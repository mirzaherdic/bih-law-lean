#!/usr/bin/env python3
"""Ingests the FBiH laws on confiscated property (71/14) and on corruption and organised crime (59/14) and five acts under the
first (MH-2823).

  python3 scripts/corpus/fbih_confiscation.py [--offline] [--only SLUG]

The laws and the two decrees are the Government of FBiH's register pages; the rulebook, the instruction and the decision are gazette
pages posted by the Federal Agency for the Management of Confiscated Property (text layer). The build is procurement.py's
(build_act). Python 3 standard library and the vendored pypdf only.
"""
import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"

GOVERNMENT = "https://fbihvlada.gov.ba/"
REGISTER = GOVERNMENT + "bosanski/zakoni/2014/zakoni/"
AGENCY = "https://www.fazuoi.gov.ba/images/Dokumenti/"
PDF = {
    "5/16": AGENCY + "Pravilnik_o_postupku_prodaje_najma_%C4%8Duvanja_i_odr%C5%BEavanja_oduzete_imovine_Sl.nov._br._5-16.pdf",
    "106/21": AGENCY + "Pravilnik_o_izmjeni_i_dopuni_Pravilnika_o_postupku_prodaje_najma_%C4%8Duvanja_i_odr%C5%BEavanja_"
                       "Sl.nov_br_106-21.pdf",
    "57/16": AGENCY + "Uputstvo_o_na%C4%8Dinu_provo%C4%91enja_postupka_javnog_nadmetanja_prodaje_trajno_oduzete_imovine.pdf",
    "60/16": AGENCY + "Odluka_o_utvr%C4%91ivanju_kriterija_obra%C4%8Duna_tro%C5%A1kova_%C4%8Duvanja_i_odr%C5%BEavanja_"
                      "privremeno_oduzete_imovine.pdf",
}

CHECK = ("Amendment check: the act lists of Službene novine FBiH 2014-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, matches "
         "ODUZIM, ODUZET, KORUPC, NEZAKONITO STEC, POSEBN… ODJEL; read 2026-12-29, MH-2823) {}. Issues 2018/090, 2019/059, 061 and "
         "2022/004, 005 list no act and were not conclusive.")
COURT = "A web search for judgments of the Constitutional Court of FBiH on this law found none; the court's register was not read."

# A line that opens something of its own; every other line continues the one before it.
OPENS = re.compile(r"^(Član \d+[a-z]?\.$|\(\d+\)|\([a-z]\)|[a-z]{1,2}\)|- |[IVX]+(\.| -) |[A-E]\. |\([A-ZČĆŽŠĐ])")
CLOSED = re.compile(r"^(Član \d+[a-z]?\.|\([A-ZČĆŽŠĐ].*\))$")   # a heading: the next line is not its continuation
RUNNING = re.compile(r"\s*Broj \d+ - Stran(?:a|ica) \d+ SLUŽBENE NOVINE FEDERACIJE BiH \w+, \d+\. \d+\. \d{4}\.\s*")


def joined(lines: list[str]) -> tuple[list[str], list[str]]:
    out: list[str] = []
    joins = []
    for line in lines:
        if out and not OPENS.match(line) and not CLOSED.match(out[-1]):
            joins.append(f"{out[-1][-20:]!r} / {line[:20]!r}")
            out[-1] += " " + line
        else:
            out.append(line)
    return out, joins


def page(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """An act of the Government's register: its lines from act["first"] to act["last"], broken sentences joined."""
    lines = fbih_register.text_lines(labour_bylaws.source(act, offline))
    lines = lines[lines.index(act["first"]):]
    lines = lines[:next(i for i, line in enumerate(lines) if line.startswith(act["last"]))]
    preamble = []
    if act.get("enacting"):
        preamble, lines = lines[:1], lines[lines.index(act["enacting"]):]
    notes = []
    for old, new in act.get("slips", []):
        if lines.count(old) != 1:
            raise SystemExit(f"{old!r} found {lines.count(old)} times")
        i = lines.index(old)
        lines[i:i + 1] = [new] if new else []
    lines, joins = joined(lines)
    if joins:
        notes.append(f"Lines the page breaks inside a paragraph joined ({len(joins)}): " + "; ".join(joins) + ".")
    act["preamble"] = preamble
    act["start"] = lines[0]   # procurement.prepare cuts from here: nothing more to cut
    return lines, notes


def pdf(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """An act on gazette pages: the lines of its Bosnian text, the running header taken out."""
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    first = [i for i, line in enumerate(lines) if line.startswith(act["first"])]
    if len(first) != 1:
        raise SystemExit(f"{act['slug']}: first line found {len(first)} times")
    lines = lines[first[0]:]
    lines = lines[:next(i for i, line in enumerate(lines) if line.startswith(act["last"]))]
    act["preamble"] = lines[:1]
    lines = lines[next(i for i, line in enumerate(lines) if line.startswith(act["enacting"])):]
    text = "\n".join(line for line in (RUNNING.sub(" ", line).strip() for line in lines) if line)
    notes = []
    for old, new in act.get("breaks", []):
        if text.count(old) != 1:
            raise SystemExit(f"{act['slug']}: {old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    lines = text.split("\n")
    if act.get("points"):   # "1. …" or "I …" instead of "Član 1."
        out = []
        expected = iter(act["points"])
        number = next(expected)
        for line in lines:
            m = re.match(rf"^{number}(?:\.|\b)\s*(.*)$", line) if number else None
            if m and not re.match(r"^\s*-\s", line[len(number):]):
                out += [f"Član {number}."] + ([m.group(1)] if m.group(1) else [])
                number = next(expected, None)
            else:
                out.append(line)
        if number:
            raise SystemExit(f"{act['slug']}: point {number} not found")
        lines = out
    act["start"] = lines[0]
    return lines, notes


def with_preamble(act: dict, articles: list[dict]) -> list[str]:
    if act.get("preamble"):
        articles.insert(0, {"article": "preambula", "paragraphs": act["preamble"]})
    return []


SPECIAL = "Pokretanje posebnog postupka za oduzimanje imovinske koristi"


def fix_confiscation(act: dict, articles: list[dict]) -> list[str]:
    for a in articles:
        if a["article"] in ("čl. 5", "čl. 6", "čl. 7"):
            if a["part"] != "III. POSTUPAK ZA ODUZIMANJE IMOVINSKE KORISTI":
                raise SystemExit(f"{a['article']}: part {a['part']!r}")
            a["part"] += " / " + SPECIAL
    return [f"The title {SPECIAL!r} stands over čl. 5-7 without a letter (the Agency's copy prints '1.'), though the next titles are 'B.', "
            "'C.' …; it is set as the sub-title of part III. The next title is printed 'Finansijaka istraga'; corrected to the "
            "Agency's 'Finansijska'."]


def date(issue: str, day: str) -> dict:
    return {"issue": issue, "date": day,
            "source": f"act list of Službene novine FBiH {issue} on sluzbenilist.ba (gazette_toc.py, MH-2823)"}


SAME = ("Text: the Bosnian page of the Government of FBiH's register of laws, its copy of the law as published, not a gazette page. "
        "Compared word by word with the copy on the site of the Federal Agency for the Management of Confiscated Property "
        "(fazuoi.gov.ba): {} The numbers in the text also agree with those of the register's Croatian page{}.")

ACTS = [
    {
        "slug": "zakon-o-oduzimanju-nezakonito-stecene-imovine-krivicnim-djelom",
        "title": "Zakon o oduzimanju nezakonito stečene imovine krivičnim djelom",
        "gazette": "Službene novine Federacije BiH 71/14",
        "published": date("71/14", "2014-09-03"),
        "url": REGISTER + "33.htm",
        "also": [REGISTER + "33h.htm", AGENCY + "Zakon-o-oduzimanju-nezakonito-stecene-imovine-krivicnim-djelom-fbih-sl.nov.fbih71-14.pdf"],
        "read": page, "first": "I. UVODNE ODREDBE", "last": "Predsjedavajući",
        "slips": [(SPECIAL, None), ("B. Finansijaka istraga", "B. Finansijska istraga")],
        "layout": {"lettered_titles": True},
        "fix": fix_confiscation,
        "notes": [
            "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 71/14 (3. 9. 2014). čl. 41: in force on the "
            "eighth day after publication, applied after six months from entry into force. No amending act.",
            SAME.format("they differ only in the two titles named below.", ""),
            CHECK.format("show no act amending or repealing this law. A draft amending law of the Government (June 2022, "
                         "parlamentfbih.gov.ba, 'Izmjene i dopune ZONSIKD') was not adopted as far as found; it is not applied"),
            COURT,
            "čl. 2 st. 4 abbreviates the criminal procedure law 'ZKPFBIH', čl. 4 'ZKPFBiH'; 'pribavljenju' (čl. 10 st. 1), 'donosena' (čl. 38 "
            "st. 1) and 'četri' (čl. 26 st. 5) are kept as printed.",
        ],
    },
    {
        "slug": "zakon-o-suzbijanju-korupcije-i-organiziranog-kriminala-u-federaciji-bosne-i-hercegovine",
        "title": "Zakon o suzbijanju korupcije i organiziranog kriminala u Federaciji Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 59/14",
        "published": date("59/14", "2014-07-23"),
        "url": REGISTER + "25.htm",
        "also": [REGISTER + "25h.htm", AGENCY + "Zakon-o-suzbijanju-korupcije-.pdf"],
        "read": page, "first": "I - Uvodne odredbe", "last": "Predsjedavajući",
        "layout": {"lettered_titles": True},
        "notes": [
            "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 59/14 (23. 7. 2014). čl. 35: in force on the "
            "eighth day after publication, applied after six months from entry into force. No amending act.",
            SAME.format("no difference.", ""),
            CHECK.format("show no act amending or repealing this law, so none that moves the start of the special departments. The Government "
                         "leased premises for the special departments of the Federal Prosecutor's Office and of the Supreme Court by "
                         "decisions in 76/24 (27. 9. 2024) and 33/25 (7. 5. 2025); when they began to work was not established"),
            COURT,
            "Kept as printed: 'Glavi federalni tužilac' (čl. 16 st. 2), 'kaznenopopravno zavod' (čl. 13 st. 4), 'iz stava 1. ovog zakona' "
            "(čl. 12 st. 5), 'iz člana 26. ovog zakona' for the tasks of čl. 27 (čl. 28 st. 1).",
        ],
    },
    {
        "slug": "pravilnik-o-postupku-prodaje-najma-cuvanja-i-odrzavanja-oduzete-imovine",
        "title": "Pravilnik o postupku prodaje, najma, čuvanja i održavanja oduzete imovine",
        "rank": "bylaw",
        "gazette": "Službene novine Federacije BiH 5/16, 106/21",
        "published": date("5/16", "2016-01-22"),
        "url": PDF["5/16"],
        "also": ["https://faolex.fao.org/docs/pdf/bih198049.pdf"],
        "read": pdf, "first": "Na osnovu člana 32. stav (7)", "enacting": "I. OPĆE ODREDBE", "last": "V. broj 367/2015",
        "breaks": [("stvarima sačiniti\nzapisnik", "stvarima sačiniti zapisnik"),
                   ("o pri hvatanju, odbijanju ili djelimičnom pri hvatanju", "o prihvatanju, odbijanju ili djelimičnom prihvatanju")],
        "layout": {}, "fix": with_preamble,
        "amendments": [{"act": "106/21", "file": "106-21.pdf", "url": PDF["106/21"],
                        "start": "U Pravilniku o postupku prodaje, najma, čuvanja i održavanja oduzete imovine (\"Službene novine Federacije "
                                 "BiH\", broj 5/16) u članu 6.", "end": "Ovaj pravilnik stupa na snagu narednog dana od dana objavljivanja"}],
        "notes": [
            "Rulebook of the Government of the Federation under čl. 32 st. 7 of the Zakon o oduzimanju nezakonito stečene imovine krivičnim djelom "
            "(71/14), adopted on 25. 2. 2015 (V. broj 367/2015), published on 22. 1. 2016. čl. 14 puts it in force 'danom donošenja', "
            "eleven months before its publication. Amended by 106/21 (31. 12. 2021), in force the day after publication. "
            "Not an official consolidated text.",
            "Text: gazette pages of 5/16 and 106/21 (Bosnian text) posted by the Federal Agency for the Management of Confiscated Property, "
            "read from their text layer. FAOLEX has a page of 5/16 with čl. 10-14, the same words. The running header inside čl. 2, a line "
            "break inside čl. 7 st. 2 and the split word 'pri hvatanju' (čl. 11 st. 3, twice) are the PDF's and were undone.",
            "'izršiti' (čl. 12 st. 2) is kept as printed.",
            CHECK.format("show 106/21 and no other amending act"),
        ],
    },
    {
        "slug": "uredba-o-kriterijima-za-procjenu-vrijednosti-oduzete-imovine",
        "title": "Uredba o kriterijima za procjenu vrijednosti oduzete imovine",
        "rank": "bylaw",
        "gazette": "Službene novine Federacije BiH 49/22",
        "published": date("49/22", "2022-06-22"),
        "url": GOVERNMENT + "bs/15-uredba-o-kriterijima-za-procjenu-vrijednosti-oduzete-imovine",
        "also": [AGENCY + "Uredba_o_kriterijima_za_procjenu_vrijednosti_oduzete_imovine.pdf"],
        "read": page, "enacting": "I. OSNOVNE ODREDBE", "last": "V. broj 909/2022",
        "first": 'Na osnovu člana 32. stav (2) Zakona o oduzimanju nezakonito stečene imovine krivičnim djelom ("Službene novine Federacije '
                 'BiH", broj 71/14), a u vezi sa članom 19. stav (1) Zakona o Vladi Federacije Bosne i Hercegovine ("Službene novine '
                 'Federacije BiH", br. 1/94, 8/95, 58/02, 19/03, 2/06 i 8/06) na prijedlog Federalne agencije za upravljanje oduzetom '
                 'imovinom, Vlada Federacije Bosne i Hercegovine na 319. sjednici, održanoj 16.06.2022. godine, donosi',
        "layout": {}, "fix": with_preamble,
        "notes": [
            "Decree of the Government of the Federation of 16. 6. 2022 (V. broj 909/2022) under čl. 32 st. 2 of the Zakon o oduzimanju nezakonito "
            "stečene imovine krivičnim djelom (71/14).",
            "Text: the Bosnian page of the Government of FBiH's register, its copy of the act as published, compared with the gazette page the "
            "Agency posts word by word (fazuoi.gov.ba, čl. 1-13): no difference.",
            "'umovine' (čl. 3 st. 1) and 'duzete' (čl. 10 st. 1) are kept as printed. čl. 7 st. 3 speaks of the members of st. 1 where st. 2 names "
            "them.",
            CHECK.format("show no amending act"),
        ],
    },
    {
        "slug": "uredba-o-postupku-preuzimanja-oduzete-imovine",
        "title": "Uredba o postupku preuzimanja oduzete imovine",
        "rank": "bylaw",
        "gazette": "Službene novine Federacije BiH 95/24",
        "published": date("95/24", "2024-11-29"),
        "url": GOVERNMENT + "bs/17-uredba-o-postupku-preuzimanja-oduzete-imovine",
        "also": [AGENCY + "Uredba_o_postupku_preuzimanja_oduzete_imovine_-_i_obrasci2.pdf"],
        "read": page, "enacting": "I. OSNOVNE ODREDBE", "last": "V. broj 1740/2024",
        "first": 'Na osnovu člana 19. stav (1) Zakona o Vladi Federacije Bosne i Hercegovine ("Službene novine Federacije BiH" br. 1/94, 8/95, '
                 '58/02, 19/03, 2/06 i 8/06), na prijedlog Federalne agencije za upravljanje oduzetom imovinom, Vlada Federacije Bosne i '
                 'Hercegovine, na 43. sjednici, održanoj 19.11.2024. godine, donosi',
        "layout": {}, "fix": with_preamble,
        "notes": [
            "Decree of the Government of the Federation of 19. 11. 2024 (V. broj 1740/2024). Its enacting clause names the law on the Government, "
            "not a provision of the confiscation law (71/14), whose procedure it regulates (čl. 1).",
            "Text: the Bosnian page of the Government of FBiH's register, its copy of the act as published, not a gazette page.",
            "Forms 1 to 4 (data on real property, notice of sealing, data on a vehicle, data on movables; čl. 9, 10, 12, 17) are not on the page. "
            "The Agency posts them with the decree as a scan with no text layer; they are lists of blanks and were not transcribed.",
            CHECK.format("show no amending act"),
        ],
    },
    {
        "slug": "uputstvo-o-nacinu-provodjenja-postupka-javnog-nadmetanja-prodaje-trajno-oduzete-imovine",
        "title": "Uputstvo o načinu provođenja postupka javnog nadmetanja prodaje trajno oduzete imovine",
        "rank": "bylaw",
        "gazette": "Službene novine Federacije BiH 57/16",
        "published": date("57/16", "2016-07-22"),
        "url": PDF["57/16"],
        "read": pdf, "first": "Na osnovu člana 13. stav (1) Pravilnika", "enacting": "I - OPĆE ODREDBE", "last": "Broj 01-02-40/2016",
        "breaks": [("mora uz identifikacijsku ispravu priložiti\novlaštenje", "mora uz identifikacijsku ispravu priložiti ovlaštenje"),
                   ("nadmetanja i odmah\nutvrđuje", "nadmetanja i odmah utvrđuje")],
        "points": [str(n) for n in range(1, 49)],
        "layout": {"line_paragraphs": True}, "fix": with_preamble, "by_position": True,
        "notes": [
            "Instruction of the director of the Federal Agency for the Management of Confiscated Property of 19. 7. 2016 (Broj 01-02-40/2016) under čl. 13 "
            "st. 1 of the Pravilnik o postupku prodaje, najma, čuvanja i održavanja oduzete imovine (5/16).",
            "The act is divided into numbered points ('tačka 7. ovog uputstva'), not articles: point N is the entry 'čl. N'. Its paragraphs are not "
            "numbered and are cited by position ('stav (1) ove tačke').",
            "Text: gazette pages of 57/16 posted by the Agency, read from their text layer. The running header inside point 8 and a line break inside "
            "point 38 are the PDF's and were undone.",
            "Kept as printed: 'izosu' (10), 'zasupnici' (16), 'ne da' (21), 'lice koja' (28); point 40 cites 'odredbom člana 14. ovog uputstva', "
            "point 45 stands under a title that names one final provision.",
            CHECK.format("show no amending act"),
        ],
    },
    {
        "slug": "odluka-o-utvrdjivanju-kriterija-obracuna-troskova-cuvanja-i-odrzavanja-privremeno-oduzete-imovine",
        "title": "Odluka o utvrđivanju kriterija obračuna troškova čuvanja i održavanja privremeno oduzete imovine",
        "rank": "bylaw",
        "gazette": "Službene novine Federacije BiH 60/16",
        "published": date("60/16", "2016-08-03"),
        "url": PDF["60/16"],
        "read": pdf, "first": "Na osnovu člana 5. stav (5) Pravilnika", "enacting": "I Kriteriji", "last": "Broj 01-02-40/2016",
        "points": ["I", "II", "III", "IV", "V"],
        "layout": {"line_paragraphs": True}, "fix": with_preamble,
        "notes": [
            "Decision of the director of the Federal Agency for the Management of Confiscated Property of 28. 7. 2016 (Broj 01-02-40/2016, the number "
            "the instruction 57/16 also has) under čl. 5 st. 5 of the Pravilnik o postupku prodaje, najma, čuvanja i održavanja oduzete imovine (5/16).",
            "Points I to V ('tačke I ove odluke') are the entries 'čl. I' to 'čl. V'.",
            "Text: gazette page of 60/16 posted by the Agency, read from its text layer.",
            CHECK.format("show no amending act"),
        ],
    },
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", help="slug of one act")
    args = parser.parse_args()
    for act in ACTS:
        if args.only and act["slug"] != args.only:
            continue
        act = {"jurisdiction": "fbih", "consolidated": False, "amendments": [], **act}
        procurement.build_act(act, args.offline)
        if act.get("by_position"):
            path = procurement.folder(act) / "meta.json"
            meta = json.loads(path.read_text(encoding="utf8"))
            meta["paragraphs_by_position"] = True
            path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
