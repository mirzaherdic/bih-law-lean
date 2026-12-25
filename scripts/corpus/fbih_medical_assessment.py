#!/usr/bin/env python3
"""Ingests the FBiH acts on medical assessment that the rulebook on civilian victims of war (27/24) applies (MH-1571).

  python3 scripts/corpus/fbih_medical_assessment.py [--offline]

- Pravilnik o jedinstvenim kriterijima i pravilima postupka medicinskog vještačenja zdravstvenog stanja (63/21) and the
  Lista invaliditeta printed after it, an act of its own number with 14 articles and a table of 252 points, stored as the
  entry "Prilog" (fbih_disability_list.py): gazette pages posted by the Federal Ministry of Labour and Social Policy.
- The rulebooks on war invalids' allowance for care and help of another person and on their orthopaedic allowance (41/04):
  the copies of the Federal Ministry for veterans, read from the Wayback Machine (its site asks for a browser).

The build is procurement.py's (build_act). Python 3 standard library and the vendored pypdf.
"""
import argparse
import re
import sys
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_civilian_victims_bylaws as victims  # noqa: E402
import fbih_disability_list  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

GAZETTE_63_21 = victims.FILES + "67983146-3365-4ab3-b9db-c0b9210c4f40"
FMBI = "https://fmbi.gov.ba/wp-content/uploads/2004/05/"
WAYBACK = "https://web.archive.org/web/{}id_/" + FMBI
LISTS = ("Act lists of Službene novine FBiH 2004-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, read 2026-12-24, MH-1571; issues "
         "2012/072, 2018/090, 2019/059, 061 and 2022/004, 005 list no act and stay unchecked): ")
# The Ministry's copies come from an old 'YU' font typed over: these signs stand for letters.
SIGNS = str.maketrans({"Ď": "đ", "|": "đ", "{": "š", "~": "č", "}": "ć", "`": "ž"})


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    source = procurement.folder(act) / "raw" / "source.pdf"
    if not offline:
        source.parent.mkdir(parents=True, exist_ok=True)
        if "fmrsp" in act["url"]:
            source.write_bytes(victims.fetch(act["url"]))
        else:
            with urllib.request.urlopen(act["url"], timeout=120) as response:
                source.write_bytes(response.read())
    raw, notes = source.read_bytes(), []
    lines = labour_bylaws.cut(act, labour_bylaws.text_lines(act, raw))
    if act.get("signs"):
        found = sorted({c for line in lines for c in line if ord(c) in SIGNS})
        lines = [line.translate(SIGNS) for line in lines]
        notes.append("Signs the Ministry's copy prints for letters read as those letters: "
                     + ", ".join(f"'{c}' {chr(ord(SIGNS[ord(c)]))}" for c in found) + ".")
    out, joined = [], []
    for line in lines:
        start = next((b for b in act["broken"] if line.startswith(b)), None)
        if start:
            joined.append(start)
            out[-1] += " " + line
        else:
            out.append(line)
    if sorted(joined) != sorted(act["broken"]):
        raise SystemExit(f"{act['slug']}: lines joined: {joined}")
    act["start"], act["end"], act["drop"] = out[0], None, []   # already cut
    return out, notes


def add_table(act: dict, articles: list[dict]) -> list[str]:
    paragraphs = fbih_disability_list.paragraphs((procurement.folder(act) / "raw" / "source.pdf").read_bytes())
    articles.append({"article": "Prilog", "heading": "Lista invaliditeta (tačke 1-252)", "paragraphs": paragraphs})
    return [
        "The table (points 1 to 252 in GLAVA I to XII) is printed between čl. 12 and čl. 13 and stored after the articles as the entry "
        "'Prilog', a name and heading of the project's, not the act's: one paragraph per point, cited 'Prilog tač. 41' (the act says 'tačka 41.'), "
        "its items a), b), … on lines of their own, number, description and percentage joined by ' | '. A title is a row with an empty "
        "number. A 'DODATAK' or 'Napomena' is a paragraph of its own (fbih_disability_list.py).",
        "Point 3 n): the page prints 8 %, 6 % and 4 % one line above the parts they belong to (8 % beside the lead-in 'Djelimični gubitak više "
        "prstiju:'); they are set beside 'Jedan članak palca', 'kažiprsta' and 'ostalih prstiju', in that order.",
        "Point 90: the table of visual acuity printed under it keeps its cells; its first row is written by the project from the headings 'SLABIJE "
        "OKO', 'BOLJE OKO', 'Oštrina vida' and 'T.O. u %'. The raised 'o' after a number is written '°'.",
        "Every word of the table was compared with the plain text layer (the same words, none missing or added; MH-1571).",
    ]


def split_second_paragraph(act: dict, articles: list[dict]) -> list[str]:
    """Čl. 2: the paragraph after the dashed list begins "Izuzetno od odredbe stava 1. ovog člana", so it is st. 2."""
    article = next(a for a in articles if a["article"] == "čl. 2")
    head, mark, tail = article["paragraphs"][0].partition("\nIzuzetno od odredbe stava 1.")
    if not mark or len(article["paragraphs"]) != 1:
        raise SystemExit(f"{act['slug']}: čl. 2 is not printed as expected")
    article["paragraphs"] = [head, mark[1:] + tail]
    return []


TEXT_63_21 = ("Text: gazette pages 51-65 of 63/21 (a PDF with a Unicode text layer) posted by the Federal Ministry of Labour and Social Policy; "
              "one language version only.")
ACTS = [
    {
        "slug": "pravilnik-o-jedinstvenim-kriterijima-i-pravilima-postupka-medicinskog-vjestacenja-zdravstvenog-stanja",
        "title": "Pravilnik o jedinstvenim kriterijima i pravilima postupka medicinskog vještačenja zdravstvenog stanja",
        "gazette": "Službene novine Federacije BiH 63/21",
        "url": GAZETTE_63_21,
        "start": "I. OSNOVNE ODREDBE",
        "end": "Broj U.O. 09/21",
        "broken": ["Institut), u postupcima", "dokument da je lice živo", "10/21 od 20.05.2021", "VJEŠTAČENJA ZDAVSTVENOG", "U PRVOSTEPENOM I DRUGOSTEPENOM",
                   "MEDICINSKOG KONTROLORA U", "DRUGOSTEPENOM POSTUPKU", "VJEŠTAČENJA", "ZAHTJEVA ZA MEDICINSKO", "O MEDICINSKOM VJEŠTAČENJU"],
        "numbering_gaps": ["čl. 45 follows čl. 43"],
        "layout": {"allow_irregular": True},   # numbering_gaps checks the sequence
        "published": {"issue": "63/21", "date": "2021-08-11", "source": "act list of Službene novine FBiH 63/21 on sluzbenilist.ba (gazette_toc.py, MH-1571)"},
        "notes": [
            "Rulebook of the Management Board of the Institute for medical assessment of health (Institut za medicinsko vještačenje zdravstvenog stanja), "
            "no. U.O. 09/21 of 20. 5. 2021, under čl. 14 and 20 of the law on the Institute (70/07, 26/14, 40/18, 25/22; fbih/zakon-o-osnivanju-instituta-za-medicinsko-vjestacenje-zdravstvenog-stanja), Službene novine "
            "Federacije BiH 63/21 (11. 8. 2021, act 1537); in force thirty days after publication (čl. 45 st. 2). Čl. 43 ends the rulebook 6/10 and the "
            "Lista invaliditeta 32/10.",
            TEXT_63_21,
            "The gazette prints no čl. 44: čl. 45 follows čl. 43.",
            "The Lista invaliditeta (U.O. 10/21), 'sastavni dio' of the rulebook (čl. 6 st. 3, čl. 42), has articles of its own and is ingested "
            "as fbih/lista-invaliditeta.",
            LISTS + "no act amending 63/21.",
            "Kept as published: 'prvostepnom' (čl. 3), 'potupka' (čl. 2), 'dijangostički' (čl. 20), 'ZDAVSTVENOG' (title IV), 'vjerodostojanost' (čl. 30).",
        ],
    },
    {
        "slug": "lista-invaliditeta",
        "title": "Lista invaliditeta",
        "gazette": "Službene novine Federacije BiH 63/21",
        "url": GAZETTE_63_21,
        "start": "LISTU INVALIDITETA",
        "drop": [("LISTU INVALIDITETA", "Član 1."), ("R.B. OPIS", "Član 13.")],
        "end": "Broj U.O. 10/21",
        "broken": ["broj 77/08), Lista"],
        "fix": add_table,
        "published": {"issue": "63/21", "date": "2021-08-11", "source": "act list of Službene novine FBiH 63/21 on sluzbenilist.ba (gazette_toc.py, MH-1571), "
                      "which names only the rulebook; the List follows it on the same pages"},
        "notes": [
            "List of the Management Board of the Institute for medical assessment of health, no. U.O. 10/21 of 20. 5. 2021, part of the rulebook "
            "U.O. 09/21 (its čl. 6 st. 3, 18 and 42), Službene novine Federacije BiH 63/21 (11. 8. 2021, printed under act 1537); in force 30 days "
            "after publication (čl. 14).",
            TEXT_63_21,
            LISTS + "no act amending the List.",
            "Čl. 1 cites 'Pravilnik o ortopedskom dodatku vojnih invalida (41/04, 17/13 i 34/18)'; the act lists show 17/13 and 34/18 only as amendments "
            "of the rulebook on the percentage of military disability, and 15/13 as the amendment of the orthopaedic one.",
        ],
    },
    {
        "slug": "pravilnik-o-dodatku-za-njegu-i-pomoc-od-strane-drugog-lica-vojnih-invalida",
        "title": "Pravilnik o dodatku za njegu i pomoć od strane drugog lica vojnih invalida",
        "gazette": "Službene novine Federacije BiH 41/04",
        "url": WAYBACK.format("20220106205954") + "Pravilnik-o-dodatku-za-njegu-i-pomoc.pdf",
        "also": [FMBI + "Pravilnik-o-dodatku-za-njegu-i-pomoc.pdf"],
        "start": "Član 1.",
        "end": "Broj:",
        "broken": [],
        "fix": split_second_paragraph,
        "published": {"issue": "41/04", "date": "2004-07-31", "source": "act list of Službene novine FBiH 41/04 on sluzbenilist.ba (gazette_toc.py, MH-1571)"},
        "notes": [
            "Rulebook of the Federal Minister for veterans and disabled veterans under čl. 55 st. 1 of the Zakon o pravima branilaca i članova njihovih "
            "porodica (33/04, fbih/zakon-o-pravima-branilaca-i-clanova-njihovih-porodica), Službene novine Federacije BiH 41/04 (31. 7. 2004); in force on the day after publication (čl. 7), applied from "
            "the start of application of that law (čl. 5).",
            "**Not a gazette page**: the text is the Ministry's own copy (a PDF made from Word, without number and date), as the Wayback Machine keeps "
            "it, since fmbi.gov.ba answers scripts with a browser check. The gazette's act list and later acts name it '… od drugog lica …' or '… od druge osobe …', "
            "the copy '… od strane drugog lica …'. Compare with the gazette page before a finding quotes it.",
            LISTS + "no act amending it.",
            "Čl. 2 names points of the Lista procenta vojnog invaliditeta (41/04, 17/13, 34/18), the entry 'Prilog' of "
            "fbih/pravilnik-o-utvrdjivanju-procenta-vojnog-invaliditeta (MH-1586, without 17/13 and 34/18); they are not points of the Lista invaliditeta 63/21.",
            "Kept as in the copy: 'motoliteta', 'atakcije' (čl. 2), 'u trećem stepenu' beside 'u drugi stepen' (čl. 4).",
        ],
    },
    {
        "slug": "pravilnik-o-ortopedskom-dodatku-vojnih-invalida",
        "title": "Pravilnik o ortopedskom dodatku vojnih invalida",
        "gazette": "Službene novine Federacije BiH 41/04 (15/13 not included)",
        "url": WAYBACK.format("20220106210015") + "Pravilnik-o-ortopedskom-dodatku.pdf",
        "also": [FMBI + "Pravilnik-o-ortopedskom-dodatku.pdf"],
        "start": "Član 1.",
        "end": "Broj 01-02-1134/04",
        "broken": [],
        "signs": True,
        "published": {"issue": "41/04", "date": "2004-07-31", "source": "act list of Službene novine FBiH 41/04 on sluzbenilist.ba (gazette_toc.py, MH-1571)"},
        "notes": [
            "Rulebook of the Federal Minister for veterans and disabled veterans under čl. 55 st. 1 of the Zakon o pravima branilaca i članova njihovih "
            "porodica (33/04, fbih/zakon-o-pravima-branilaca-i-clanova-njihovih-porodica), no. 01-02-1134/04 of 20. 7. 2004, Službene novine Federacije BiH 41/04 (31. 7. 2004); in force on the day after "
            "publication (čl. 4), applied from the start of application of that law (čl. 2).",
            "**Not the text in force since 2013**: 'Pravilnik o izmjeni Pravilnika o ortopedskom dodatku vojnih invalida', Službene novine Federacije BiH "
            "15/13 (22. 2. 2013), was found by title only (not among the files of fmbi.gov.ba the Wayback Machine lists nor by web search, "
            "2026-12-24, MH-1571). Searched again in MH-1586, not found; the Ministry's Word file of 2020 still has the text of 2004. Which article it changes is not known. Check it before citing any article.",
            "**Not a gazette page**: the text is the Ministry's own copy (a PDF made from Word), as the Wayback Machine keeps it, since fmbi.gov.ba answers "
            "scripts with a browser check. Compare with the gazette page before a finding quotes it.",
            LISTS + "15/13 (22. 2. 2013), no other act amending it.",
            "Kept as in the copy: 'invliditet', 'nadkoljenici', 'donožja' (čl. 1 tač. 3).",
        ],
    },
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    args = parser.parse_args()
    for act in ACTS:
        act.update(jurisdiction="fbih", rank="bylaw", amendments=[], read=lambda a, _: read(a, args.offline))
        procurement.build_act(act, True)   # read() has downloaded the source
    return 0


if __name__ == "__main__":
    sys.exit(main())
