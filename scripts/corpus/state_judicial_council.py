#!/usr/bin/env python3
"""Ingests the state law on the High Judicial and Prosecutorial Council (MH-1431).

  python3 scripts/corpus/state_judicial_council.py [--offline]

Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine (25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24): the
Parliamentary Assembly's unofficial consolidated text of January 2025, without the words it prints struck through
(struck_text.py). Every paragraph is looked up, whitespace and quotation marks removed, in the acts it consolidates:
the gazette page of 25/04 and the copies of 93/05 and 48/07 in the Ministry of Justice's library (Wayback Machine) and
the act pages of 63/23, 9/24 and 50/24. A paragraph found in none of them must be named in EDITED (an amending act
changes words inside it; read by hand in MH-1431), else the run fails. The build is procurement.py's (build_act).
Python 3 standard library and the vendored pypdf.
"""
import argparse
import io
import json
import re
import sys
from contextlib import redirect_stderr
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
import procurement  # noqa: E402
import state_identity_bylaws  # noqa: E402
import struck_text  # noqa: E402
from state_judicial_council_notes import NOTES  # noqa: E402

PARLIAMENT = "https://www.parlament.ba/law/"
GAZETTE = "https://www.sluzbenilist.ba/page/akt/"
LIBRARY = "https://web.archive.org/web/2020id_/http://www.mpr.gov.ba/biblioteka/zakoni/bs/"
CHECKED = {
    "25-04.pdf": LIBRARY + "VSTV%2025%2004.pdf",
    "93-05.pdf": LIBRARY + "Zakon%20o%20izmjenama%20Zakona%20o%20VSTV%20-%2093%20-%2005.pdf",
    "48-07.pdf": LIBRARY + "Zakon%20o%20izmjenama%20i%20dopunama%20Zakona%20o%20VSTV%20-%2048-07.pdf",
    "15-08.pdf": LIBRARY + "Zakon%20o%20izmjenama%20i%20dopunama%20Zakona%20o%20VSTV%20-%2015-08.pdf",
    "63-23.html": GAZETTE + "IjOw5xv3RA8=",
    "9-24.html": GAZETTE + "FHCX17oJVoo=",
    "50-24.html": GAZETTE + "Aoohz4nh78h77fOyZLwWE=",
}
CHAPTER_LINES = [   # titles the page breaks
    ("POGLAVLJE VII - PRIVREMENO UDALJENJE SUDIJA ILI TUŽILACA OD VRŠENJA", "DUŽNOSTI DO OKONČANJA KRIVIČNOG POSTUPKA, DISCIPLINSKOG POSTUPKA", "ILI POSTUPKA RAZRJEŠENJA"),
    ("POGLAVLJE VIII - NESPOJIVOST DUŽNOSTI SUDIJE I TUŽIOCA S DRUGIM", "DUŽNOSTIMA I IMUNITET"),
]
SLIPS = [   # words the PDF prints without a space, or with one before a comma; each stands once
    ("kaoi za", "kao i za"), ("sredstvauplaćuju", "sredstva uplaćuju"), ("sredstavakoje", "sredstava koje"),
    ("iHercegovine", "i Hercegovine"), ("uBrčko", "u Brčko"), ("prisutni , ukoliko", "prisutni, ukoliko"),
    ("dužnosti , statističke", "dužnosti, statističke"),
    ("Finansiranje Vijeća Vijeće se finansira", "Finansiranje Vijeća\nVijeće se finansira"),
]
INLINE = re.compile(r"(?<=[;,]) (ili |i )?(?=\((?:b|e|f|g|j|o)\) )")   # "…; i (e) sve druge": the next item on the same line
CYRILLIC = str.maketrans("аеојкзрспуАЕОЈКЗРС", "aeojkzrspuAEOJKZRS")
# Paragraphs whose words an amending act changed inside, and paragraphs one of the sources misprints.
EDITED = {
    # words changed inside the paragraph by an amending act (read in the act named)
    **dict.fromkeys(["čl. 9 ¶3", "čl. 11 ¶4", "čl. 15 ¶3", "čl. 15 ¶4", "čl. 15 ¶7", "čl. 15 ¶8", "čl. 15 ¶9", "čl. 20 ¶3",
                     "čl. 79 ¶2"], "48/07"),
    **dict.fromkeys(["čl. 4 ¶5", "čl. 6 ¶1", "čl. 6 ¶2", "čl. 14 ¶2", "čl. 17 ¶1", "čl. 58 ¶1", "čl. 88 ¶1", "čl. 88 ¶4"], "63/23"),
    **dict.fromkeys(["čl. 1 ¶1", "čl. 46 ¶1", "čl. 46 ¶2", "čl. 56 ¶1", "čl. 57 ¶1", "čl. 57a ¶1", "čl. 86 ¶8", "čl. 86h ¶2"], "9/24"),
    # the paragraph number an amending act quotes without, or renumbers
    **dict.fromkeys(["čl. 9 ¶4", "čl. 11 ¶6", "čl. 15 ¶1", "čl. 15 ¶2", "čl. 15 ¶5", "čl. 15 ¶6", "čl. 64 ¶7"], "48/07, number or a letter"),
    # the consolidation prints 'stav (1)' for 'stav 1.', a comma, a capital or a number's bracket otherwise than the act
    **dict.fromkeys(["čl. 4 ¶3", "čl. 4 ¶6", "čl. 6 ¶3", "čl. 12 ¶3", "čl. 43 ¶1", "čl. 44 ¶1", "čl. 60 ¶8", "čl. 66 ¶3", "čl. 75 ¶3",
                     "čl. 77 ¶1", "čl. 81 ¶2", "čl. 91 ¶2", "čl. 91 ¶4", "čl. 91 ¶5"], "printed otherwise"),
}


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    raw = procurement.folder(act) / "raw"
    raw.mkdir(parents=True, exist_ok=True)
    if not offline:
        for name, url in {"source.pdf": act["url"], **CHECKED}.items():
            (raw / name).write_bytes(fetch_act.download(url)[0])
    lines = struck_text.without_struck(struck_text.struck_lines((raw / "source.pdf").read_bytes()))
    note = next(i for i, line in enumerate(lines) if line.startswith("Ovaj neslužbeni prečišćeni tekst sadrži"))
    if lines[note - 1] != "1" or not lines[note + 1].startswith("Ovaj neslužbeni prečišćeni tekst služi"):
        raise SystemExit("the footnote on the consolidation is not where it was")
    del lines[note - 1:note + 2]
    for title in CHAPTER_LINES:
        i = lines.index(title[0])
        if tuple(lines[i:i + len(title)]) != title:
            raise SystemExit(f"chapter title not found: {title}")
        lines[i:i + len(title)] = [" ".join(title)]
    text = "\n".join(lines[:lines.index("*")])
    for old, new in SLIPS:
        if text.count(old) != 1:
            raise SystemExit(f"not found once: {old!r}")
        text = text.replace(old, new)
    text = INLINE.sub(lambda m: (" " + m[1].strip() if m[1] else "") + "\n", text).translate(CYRILLIC)
    if re.search("[Ѐ-ӿ]", text):
        raise SystemExit("Cyrillic letters left: " + str(set(re.findall("[Ѐ-ӿ]", text))))
    return text.split("\n"), []


def fix(act: dict, articles: list[dict]) -> list[str]:
    """Titles without parentheses as headings; lines the page breaks inside a sentence; the points of čl. 17."""
    joins = []
    for a in articles:
        lines = [line for p in a["paragraphs"] for line in p.split("\n")]
        if not a.get("heading"):
            if len(lines) < 2 or lines[0].endswith((".", ":", ";")):
                raise SystemExit(f"{a['article']} has no title line: {lines[0][:60]!r}")
            a["heading"] = lines.pop(0)
        paragraphs: list[str] = []
        for line in lines:
            number = re.match(r"\((\d+)\) ", line)
            item = re.match(r"\([a-z]\) |[a-z]\) ", line)
            broken = paragraphs and re.search(r"(\b(osam|pet|tri|dvije|dvanaest)|Vijeće će na tu funkciju|tač\.|prema članu 4\.|\(u daljem tekstu:)$", paragraphs[-1])
            if broken:
                joins.append(f"{a['article']} {paragraphs[-1][-20:]!r} + {line[:20]!r}")
                paragraphs[-1] += " " + line
            elif paragraphs and (item or not number or a["article"] == "čl. 17"):
                paragraphs[-1] += "\n" + line
            else:
                paragraphs.append(line)
        a["paragraphs"] = paragraphs
    return [f"Lines the page breaks inside a sentence joined ({len(joins)}×): " + "; ".join(joins) + "."] + compare(act, articles)


def squeeze(text: str) -> str:
    return re.sub(r'[\s"“”„]+', "", text)


def compare(act: dict, articles: list[dict]) -> list[str]:
    raw = procurement.folder(act) / "raw"
    sources = ""
    for name in CHECKED:
        data = (raw / name).read_bytes()
        with redirect_stderr(io.StringIO()):
            lines = (pdf_text.pdf_lines(data) if name.endswith(".pdf") else state_identity_bylaws.page_lines(data, name[:-5].replace("-", "/")))
        sources += squeeze("".join(lines).replace("|", "đ")) + "\n"
    differ = {f"{a['article']} ¶{n}" for a in articles for n, p in enumerate(a["paragraphs"], 1) if squeeze(p) not in sources}
    if differ != set(EDITED):
        raise SystemExit(f"paragraphs found in no gazette text: {sorted(differ - set(EDITED))}; found after all: {sorted(set(EDITED) - differ)}")
    return []


ACT = {
    "jurisdiction": "state",
    "slug": "zakon-o-visokom-sudskom-i-tuzilackom-vijecu-bosne-i-hercegovine",
    "title": "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    "gazette": "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24",
    "url": PARLIAMENT + "DownloadDocument?lawDocumentId=7f502a56-a196-4c38-a420-2bd3d2e5a9d3&langTag=bs",
    "published": {"issue": "25/04", "date": "2004-06-01",
                  "source": "act list of Službeni glasnik BiH 25/04 on sluzbenilist.ba (gazette_toc.py, MH-1431)"},
    "consolidated": True,
    "read": read,
    "start": "POGLAVLJE I - OPĆE ODREDBE",
    "fix": fix,
    "amendments": [],
    "also": [PARLIAMENT + "LawDetails?lawId=1224", *CHECKED.values()],
    "notes": NOTES,
}
CONSOLIDATION = {
    "status": "unofficial",
    "by": "Parliamentary Assembly of BiH",
    "by_bs": "Parlamentarna skupština BiH",
    "label": "Neslužbeni prečišćeni tekst (januar 2025.)",
    "evidence": "an unofficial text for internal use",
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    path = procurement.folder(ACT) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["consolidation"] = CONSOLIDATION
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
