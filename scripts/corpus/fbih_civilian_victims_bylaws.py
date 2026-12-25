#!/usr/bin/env python3
"""Ingests the bylaws under the FBiH law on civilian victims of war, 60/23 (MH-1561): the instruction on the procedure
for recognising the status (6/24), the rulebook on the work of the Commission (5/24) and the rulebook on assessing
damage to the organism (27/24 with 53/24; the text of 7/25 was not found).

  python3 scripts/corpus/fbih_civilian_victims_bylaws.py [--offline]

The texts are the Bosnian (Latin) prints in the gazette pages the Federal Ministry of Labour and Social Policy posts.
The build is procurement.py's (build_act). Python 3 standard library and the vendored pypdf.
"""
import argparse
import re
import ssl
import sys
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import banking_bylaws  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

FILES = "https://api.fmrsp.gov.ba/files/"
PAGE = "https://fmrsp.gov.ba/zakon-o-zastiti-civilnih-zrtava-rata-u-federaciji-bih"
KS = "https://mrsri.ks.gov.ba/sites/mrsri.ks.gov.ba/files/"
LAW = "the Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23, MH-1546)"
TEXT = ("Text: the Bosnian print in the gazette pages (a PDF with a Unicode text layer) the Federal Ministry of Labour and Social "
        "Policy posts under the law (" + PAGE + "); the Croatian and Serbian prints in the same file were not compared word for word.")
LISTS = ("Act lists of Službene novine FBiH 2024-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, read 2026-12-24, MH-1561): ")


def fetch(url: str) -> bytes:
    """The ministry's server sends no intermediate certificate (the same one as fba.ba): added, verification stays on."""
    context = ssl.create_default_context()
    with urllib.request.urlopen(banking_bylaws.FBA_INTERMEDIATE, timeout=60) as response:
        context.load_verify_locations(cadata=ssl.DER_cert_to_PEM_cert(response.read()))
    request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (X11; Linux x86_64)"})
    with urllib.request.urlopen(request, timeout=120, context=context) as response:
        return response.read()


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The act's lines, those the page breaks inside a sentence or title joined, article titles on lines of their own.
    An instruction in numbered points becomes 'Član N.' headings (labour_bylaws.points_as_articles)."""
    raw = procurement.folder(act) / "raw"
    if not offline:
        raw.mkdir(parents=True, exist_ok=True)
        (raw / "source.pdf").write_bytes(fetch(act["url"]))
        for amendment in act["amendments"]:
            (raw / amendment["file"]).write_bytes(fetch(amendment["url"]))
    lines = labour_bylaws.cut(act, labour_bylaws.text_lines(act, (raw / "source.pdf").read_bytes()))
    lines = lines[lines.index(act.get("from", lines[0])):]
    out: list[str] = []
    joined = []
    for line in lines:
        starts = [b for b in act["broken"] if line.startswith(b)]
        if out and starts:
            joined += starts
            out[-1] += " " + line
        elif out and re.fullmatch(r"Član \d+\.", out[-1]) and (m := re.match(r"(\([^)\d][^)]*\)) (?=\S)", line)):
            out += [m.group(1), line[m.end():]]   # the title and the text of an article of one paragraph
        elif not re.match(r"(Broj \d+ - Strana|\w+, \d+\. \d+\. \d{4}\. SLUŽBENE NOVINE)", line):
            out.append(line)
    if sorted(joined) != sorted(act["broken"]):
        raise SystemExit(f"{act['slug']}: lines joined: {joined}")
    out, _ = labour_bylaws.join_continuations(out)
    if act.get("points"):
        out = labour_bylaws.points_as_articles(out, "Član")
    act["start"], act["end"] = out[0], None   # already cut
    return out, []


ACTS = [
    {
        "slug": "uputstvo-o-postupku-za-priznavanje-statusa-civilne-zrtve-rata",
        "title": "Uputstvo o postupku za priznavanje statusa civilne žrtve rata",
        "gazette": "Službene novine Federacije BiH 6/24",
        "url": FILES + "9ca1768a-8aa4-4790-91ea-664cda233cb8",
        "also": [KS + "6_24_uputstvo.pdf"],
        "start": "I. OSNOVNE ODREDBE",
        "end": "Broj 06-02/3-3713/23",
        "points": True,
        "broken": ["Zakon), uređuju", "Zakona, nadležni općinski", "b) ovog Uputstva", "Zakona;", "DOKUMENTACIJE U POSTUPKU", "UDRUŽENJA"],
        "amendments": [],
        "published": {"issue": "6/24", "date": "2024-01-24",
                      "source": "act list of Službene novine FBiH 6/24 on sluzbenilist.ba (gazette_toc.py, MH-1561)"},
        "notes": [
            "Instruction of the Federal Minister of Labour and Social Policy under čl. 40 st. 5 of " + LAW + ", no. 06-02/3-3713/23 of 13. 12. "
            "2023, Službene novine Federacije BiH 6/24 (24. 1. 2024, act 121); in force on the day after publication (point 31), 25. 1. 2024. "
            "Point 30 ends the instruction of the same subject 47/17.",
            "The instruction is divided into points ('1.' … '31.'), not articles; each point is stored as the entry 'čl. N' "
            "(labour_bylaws.points_as_articles, MH-395). Cite them as points: 'čl. 7' here is 'tačka 7.', and 'tačke 7. a) ovog uputstva' "
            "is čl. 7 tač. a.",
            TEXT + " The copy the Ministry for Labour, Social Policy, Displaced Persons and Refugees of Kanton Sarajevo posts "
            "(6_24_uputstvo.pdf) has the same Bosnian text word for word (compared in MH-1561).",
            LISTS + "no amending act.",
            "Form Z-U (request for accreditation; points 17 and 19), 'sastavni dio' of the instruction, is not in articles.jsonl. The "
            "Ministry also posts it alone (" + FILES + "96f02ab4-153c-402c-97ff-c79ba5888696); it asks for, among others, an extract from the "
            "register not older than three months and the balance sheet, which point 18 does not name.",
            "Kept as published: 'civilinih' (point 1), 'nalaz ocjena i mišljenje' (point 7), 'akreditovanih' beside 'akreditiranih'.",
        ],
    },
    {
        "slug": "pravilnik-o-radu-komisije-za-davanje-strucnog-misljenja-radi-utvrdjivanja-statusa-posebne-kategorije-civilnih-zrtava-rata",
        "title": "Pravilnik o radu Komisije za davanje stručnog mišljenja radi utvrđivanja statusa posebne kategorije civilnih žrtava rata",
        "gazette": "Službene novine Federacije BiH 5/24",
        "url": FILES + "f1b2825c-3189-44e0-9726-18ace93579f5",
        "also": [KS + "5_24_pravilnik.pdf"],
        "start": "Na osnovu člana 41. stav (7)",   # the Croatian print has the same first title
        "from": "I. OPĆE ODREDBE",
        "end": "Broj 06-02/3-3846/23",
        "broken": ['OTVARAJ".', "ODLUKA KOMISIJE"],
        "amendments": [],
        "published": {"issue": "5/24", "date": "2024-01-19",
                      "source": "act list of Službene novine FBiH 5/24 on sluzbenilist.ba (gazette_toc.py, MH-1561)"},
        "notes": [
            "Rulebook of the Federal Minister of Labour and Social Policy under čl. 41 st. 7 of " + LAW + ", no. 06-02/3-3846/23 of 15. 1. 2024, "
            "Službene novine Federacije BiH 5/24 (19. 1. 2024, act 90); in force on the eighth day after publication (čl. 19), 27. 1. 2024.",
            TEXT + " The copy of the Ministry for Labour, Social Policy, Displaced Persons and Refugees of Kanton Sarajevo (5_24_pravilnik.pdf) "
            "has the same Bosnian text word for word; two of its pages carry a second, faulty text layer besides (compared in MH-1561).",
            LISTS + "no amending act. Decisions on the Commission's members: 12/24, 16/24, 55/26, 59/26 (titles only).",
            "Forms Z1 (request, čl. 4) and SM (expert opinion, čl. 15), 'sastavni dio' of the rulebook, are not in articles.jsonl; čl. 4 st. 3 "
            "and čl. 15 st. 1 state what they contain.",
            "Kept as published: 'adminimistrator' (čl. 8 st. 1), 'ISTY sudova' (čl. 9), 'kategorija civiilnih' (čl. 11 st. 2), 'staradanja' (čl. 6), 'statusa dijete'.",
        ],
    },
    {
        "slug": "pravilnik-o-ocjenjivanju-ostecenja-organizma-civilnih-zrtava-rata-i-nesposobnosti-za-privredjivanje-clanova-porodice-"
                "civilnih-zrtava-rata",
        "title": "Pravilnik o ocjenjivanju oštećenja organizma civilnih žrtava rata i nesposobnosti za privređivanje članova porodice "
                 "civilnih žrtava rata",
        "gazette": "Službene novine Federacije BiH 27/24, 53/24 (7/25 not included)",
        "url": FILES + "632b2259-b29f-411d-bc55-87d0d8630559",
        "start": "Član 1.",
        "end": "Broj 06-02/3-555/24",
        "broken": ["Pravilnika."],
        "amendments": [{"act": "53/24", "file": "53-24.pdf", "url": FILES + "3ee88482-21e8-4bd2-b41a-93bd8af8d92e"}],
        "published": {"issue": "27/24", "date": "2024-04-12",
                      "source": "act list of Službene novine FBiH 27/24 on sluzbenilist.ba (gazette_toc.py, MH-1561)"},
        "notes": [
            "Rulebook of the Federal Minister of Labour and Social Policy under čl. 21 of " + LAW + ", no. 06-02/3-555/24 of 25. 3. 2024, "
            "Službene novine Federacije BiH 27/24 (12. 4. 2024, act 573); in force on the day after publication (čl. 11), 13. 4. 2024. Čl. 10 "
            "ends the rulebook of the same subject 55/06.",
            "**Not the text in force since February 2025**: 'Pravilnik o izmjeni Pravilnika …', Službene novine Federacije BiH 7/25 (31. 1. "
            "2025), was found by title only. Its text is not on the Ministry's site, on the page of the Kanton Sarajevo ministry or by web search "
            "(2026-12-24, MH-1561); which article it changes is not known. Check it before citing any article."
            " Searched again on 2026-12-25 (MH-1918), not found; the places are in corpus/sources/fbih-"
            "-social-protection.md.",
            "53/24 (11. 7. 2024; no. 06-02/3-555/24 of 5. 7. 2024) replaced čl. 6 and 7 and is in force from the day after publication (its čl. 3), 12. 7. 2024.",
            TEXT,
            LISTS + "53/24 and 7/25, no other amending act.",
            "The rulebook has no list of percentages of its own: čl. 5 applies the Pravilnik o jedinstvenim kriterijima i pravilima postupka "
            "medicinskog vještačenja zdravstvenog stanja with the Lista invaliditeta (63/21), and čl. 6 and 7 the rulebooks on war "
            "invalids' allowances (41/04), all in corpus/fbih/ since MH-1571. 'Pravilnik' in čl. 5 to 7 is 63/21.",
        ],
    },
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    args = parser.parse_args()
    for act in ACTS:
        act.update(jurisdiction="fbih", rank="bylaw", read=lambda a, _: read(a, args.offline))
        procurement.build_act(act, True)   # read() has downloaded the amending acts too
    return 0


if __name__ == "__main__":
    sys.exit(main())
