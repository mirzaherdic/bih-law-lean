#!/usr/bin/env python3
"""Ingests the state police officers' law and the strike law of the institutions of Bosnia and Herzegovina (MH-1906).

  python3 scripts/corpus/state_police_officers.py [--offline] [KEY …]        KEY: policija, strajk

- policija: Zakon o policijskim službenicima BiH (27/04 to 7/12), the Parliamentary Assembly's unofficial consolidated text of
  September 2017 without the words it prints struck through (struck_text.py). Every line is looked up, punctuation, spaces and
  case removed, in the Ministry of Security's copies of 27/04 and of the amending laws (Wayback Machine); a line found nowhere
  must be listed in EDITED (read by hand in MH-1906), else the run fails. The provisions the state pay law 50/08 čl. 60 ended
  are emptied (scripts/corpus/amendments/state-<slug>.json);
- strajk: Zakon o štrajku zaposlenih u institucijama BiH (41/16), the act page of Službeni glasnik BiH.

The build is procurement.py's (build_act); the notes are in state_police_officers_notes.py. Python 3 standard library and the
vendored pypdf.
"""
import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import doc_text  # noqa: E402
import fetch_act  # noqa: E402
import procurement  # noqa: E402
import state_police_officers_notes as notes  # noqa: E402
import struck_text  # noqa: E402

GAZETTE = "https://www.sluzbenilist.ba/page/akt/"
PARLIAMENT = "https://www.parlament.ba/law/"
MINISTRY = "https://web.archive.org/web/{}id_/http://www.msb.gov.ba/dokumenti/10_Zakon%20o%20polic%20sluzbenicima%20BiH%20{}.doc"
COPIES = {
    "27-04.doc": MINISTRY.format("20220624185217", "27_04"),
    "63-04.doc": MINISTRY.format("20220624185219", "63_04"),
    "5-06.doc": MINISTRY.format("20220624185222", "5_06"),
    "33-06.doc": MINISTRY.format("20220624185231", "33_06"),
    "58-06.doc": MINISTRY.format("20220624185236", "58_06"),
    "15-08.doc": MINISTRY.format("20220624185238", "15_08"),
    "63-08.doc": MINISTRY.format("20220624185241", "63_08"),
    "35-09.doc": MINISTRY.format("20220624185244", "35_09"),
    "7-12.html": GAZETTE + "gFh3eVIv7nA=",
}
TITLES = {   # titles the PDF's text layer runs into the first line of the article's text
    "Član 1.": "Predmet Zakona", "Član 44.": "Upražnjena radna mjesta za čin mlađeg inspektora",
    "Član 60.": "Procedura izbora i imenovanja", "Član 62.": "Uslovi za razrješenje", "Član 89.": "Plaćeno odsustvo",
    "Član 104.": "Lakše povrede službene dužnosti",
    "Član 122a.": "Postupak i način rada Odbora za žalbe policijskih službenika utvrđen poslovnikom o radu",
}
LEAVE = "Godine radnog iskustva: | Radni dani:"
FINES = """Bodovi: | Minimalna sankcija zasnovana na postotku osnovne jednomjesečne plaće: | Maksimalna sankcija zasnovana na postotku osnovne jednomjesečne plaće:
5 do 9 | kazna od 15 % za 2 mjeseca | kazna od 15% za 3 mjeseca
10 do 14 | kazna od 15 % za 3 mjeseca | kazna od 20% za 4 mjeseca
14 do 19 | kazna od 20% za 4 mjeseca | kazna od 30% za 5 mjeseci
20 do 24 | kazna od 20% za 5 mjeseci | kazna od 30% za 6 mjeseci
25 ili više | kazna od 20% za 6 mjeseci | prestanak radnog odnosa"""
# Lines found in no compared text because an amending law changes words inside them, or the consolidation prints them otherwise
# than the copies; read by hand in MH-1906.
EDITED: dict[str, int] = {
    "čl. 1": 1, "čl. 2": 2, "čl. 5": 2, "čl. 6": 1, "čl. 9": 1, "čl. 16": 2, "čl. 26": 1, "čl. 27": 1, "čl. 39": 1,
    "čl. 40": 1, "čl. 43": 1, "čl. 46": 5, "čl. 53": 2, "čl. 55": 2, "čl. 63": 1, "čl. 64": 1, "čl. 66": 1, "čl. 67": 3,
    "čl. 68": 1, "čl. 74": 1, "čl. 79": 2, "čl. 81": 1, "čl. 84": 1, "čl. 85": 1, "čl. 105": 6, "čl. 110": 1, "čl. 111": 2,
    "čl. 112": 1, "čl. 123": 2, "čl. 130": 1, "čl. 131": 1, "čl. 132": 1}


def squeeze(text: str) -> str:
    return re.sub(r"[^\w]+", "", text).lower()


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    raw = procurement.folder(act) / "raw"
    raw.mkdir(parents=True, exist_ok=True)
    if not offline:
        for name, url in {"source.pdf": act["url"], **COPIES}.items():
            if not (raw / name).exists() or name == "source.pdf":   # the archive refuses quick repeats
                (raw / name).write_bytes(fetch_act.download(url)[0])
    lines = struck_text.without_struck(struck_text.struck_lines((raw / "source.pdf").read_bytes()))
    lines = [y for y in (re.sub(rf"[\s{struck_text.MARK}]+", " ", x).strip() for x in lines) if y]
    lines = lines[:lines.index("***") + 1]   # then the amending laws' final articles
    out: list[str] = []
    for line in lines:
        title = TITLES.get(out[-1]) if out else None
        if title:
            if not line.startswith(title + " "):
                raise SystemExit(f"{out[-1]} does not begin with {title!r}: {line[:80]!r}")
            out += [title, line[len(title) + 1:]]
            continue
        out.append(line)
    text = "\n".join(out)
    for old, new in CORRECTED:
        if text.count(old) != 1:
            raise SystemExit(f"{old!r} stands {text.count(old)} times")
        text = text.replace(old, new)
    start, end = text.index("Minimalna sankcija zasnovana na\n"), text.index("\n(4) Za 20 i više bodova")
    if sorted(re.findall(r"\w+", text[start:end])) != sorted(re.findall(r"\w+", FINES)):   # the cells run into each other
        raise SystemExit("čl. 110: the table of fines reads otherwise")
    text = text[:start] + FINES + text[end:]
    return text.split("\n"), []


CORRECTED = [   # each stands once in the PDF's text layer: page and line breaks inside a sentence or a title
    ("kadrova .", "kadrova."),
    ("krivice. (2) Krivična", "krivice.\n(2) Krivična"),
    ("USAVRŠAVANJE\nKADROVA\n", "USAVRŠAVANJE KADROVA\n"),
    ("POLICIJSKIH\nSLUŽBENIKA\nOdjeljak 1. Činovi", "POLICIJSKIH SLUŽBENIKA\nOdjeljak 1. Činovi"),
    ("odredbe POGLAVLJA\nVIII-ČINOVI", "odredbe POGLAVLJA VIII-ČINOVI"),
    ("SLUŽBENIKA,\nOdjeljka 2.", "SLUŽBENIKA, Odjeljka 2."),
    ("Godine radnog iskustva: Radni dani:", LEAVE),
    ("do tri radna dana; do jednog radnog\n- smrt srodnika: dana;", "do tri radna dana;\n- smrt srodnika: do jednog radnog dana;"),
    ("službene\nosobe prema", "službene osobe prema"),
    ("propisanim\nposlovnikom o radu", "propisanim poslovnikom o radu"),
    ("zabranjene.\nSakupljanje ovih", "zabranjene. Sakupljanje ovih"),
    ("predmeta.\nPotvrda mora", "predmeta. Potvrda mora"),
    ("raspolažu.\nČlanovi uže", "raspolažu. Članovi uže"),
    ("organa.\nZaposleni kadet", "organa. Zaposleni kadet"),
    ("\nČlan 128.\n", "\nČlan 127.\nImenovanje Policijskog odbora\n(brisano)\nČlan 128.\n"),   # struck through as a whole; 35/09 čl. 23
    ("ovim zakonom.\nJavnost može", "ovim zakonom. Javnost može"),
    ("može podnijeti žalbu\nOdboru", "može podnijeti žalbu Odboru"),
    ("(u daljem tekstu:\nMinistarstvo)", "(u daljem tekstu: Ministarstvo)"),
    ("(u daljem tekstu:\nVijeće ministara)", "(u daljem tekstu: Vijeće ministara)"),
    ("(u daljnjem tekstu:\nGPBiH)", "(u daljnjem tekstu: GPBiH)"),
]


def copies_text(raw: Path) -> str:
    out = ""
    for name in COPIES:
        data = (raw / name).read_bytes()
        text = " ".join(fetch_act.html_lines(data)) if name.endswith("html") else doc_text.doc_text(data)
        out += squeeze(text.replace("|", "đ").replace("}", "ć")) + "\n"
    return out


def fix(act: dict, articles: list[dict]) -> list[str]:
    """Rows of the leave table in cells, čl. 84 st. 1 marked as ended; then the comparison."""
    by = {a["article"]: a for a in articles}
    for a in articles:
        a["paragraphs"] = [p for p in a["paragraphs"]]
    leave = by["čl. 99"]["paragraphs"]
    leave[1] = "\n".join(re.sub(r"^(- .+?) (\d+)$", r"\1 | \2", x) for x in leave[1].split("\n"))
    if leave[1].count(" | ") != 10:
        raise SystemExit("čl. 99: the leave table has not nine rows")
    sources = copies_text(procurement.folder(act) / "raw")
    differ: dict[str, int] = {}
    for a in articles:
        for line in [a.get("heading", "")] + [x for p in a["paragraphs"] for x in p.split("\n")]:
            if squeeze(line) not in sources and "|" not in line and line != "(brisano)":
                differ[a["article"]] = differ.get(a["article"], 0) + 1
                if differ[a["article"]] > EDITED.get(a["article"], 0):
                    print(a["article"], "|", line[:700], file=sys.stderr)
    if differ != EDITED:
        raise SystemExit(f"lines found in no compared text: {differ}")
    ended = by["čl. 84"]["paragraphs"]
    if not ended[0].startswith("(1) Naknade policijskom službeniku su plaća"):
        raise SystemExit("čl. 84 st. 1 reads otherwise")
    ended[0] = "(1) (brisano)"
    return []


PAY_LAW = {
    "by": "50/08 čl. 60 tač. c (Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine, in force from 1 July 2008)",
    "footnote": "Danom stupanja na snagu ovog zakona prestaju da važe: … c) član 84. stav 1., čl. 85., 86., 87., 88., 93. i 125. Zakona o "
                "policijskim službenicima (\"Službeni glasnik BiH\", br. 27/04, 63/04, 5/06, 33/06, 58/06 i 15/08);",
    "kind": "act",
}

ACTS = {
    "policija": {
        "jurisdiction": "state",
        "slug": "zakon-o-policijskim-sluzbenicima-bosne-i-hercegovine",
        "title": "Zakon o policijskim službenicima Bosne i Hercegovine",
        "gazette": "Službeni glasnik BiH 27/04, 63/04, 5/06, 33/06, 58/06, 15/08, 63/08, 35/09, 7/12",
        "url": PARLIAMENT + "DownloadDocument?lawDocumentId=a73cb72c-d51b-48f4-a6e7-b849ba2540b9&langTag=bs",
        "consolidated": True,
        "read": read,
        "start": "DIO PRVI",
        "end_line": "***",
        "layout": {"title_below": True},
        "fix": fix,
        "amendments": [],
        "court_edits": True,   # runs the edit list without an amending act's file: only 'repeal' edits
        "repealed": {f"čl. {n}": PAY_LAW for n in (85, 86, 87, 88, 93, 125)},
        "also": [PARLIAMENT + "LawDetails?lawId=1147", *COPIES.values()],
        "published": {"issue": "27/04", "date": "2004-06-15",
                      "source": "act list of Službeni glasnik BiH 27/04 on sluzbenilist.ba (gazette_toc.py, MH-1906)"},
        "consolidation": {"status": "unofficial", "by": "Parliamentary Assembly of BiH", "by_bs": "Parlamentarna skupština BiH",
                          "label": "Neslužbeni prečišćeni tekst (septembar 2017.)",
                          "evidence": "an unofficial text for internal use"},
        "notes": notes.POLICIJA,
    },
    "strajk": {
        "jurisdiction": "state",
        "slug": "zakon-o-strajku-zaposlenih-u-institucijama-bosne-i-hercegovine",
        "title": "Zakon o štrajku zaposlenih u institucijama Bosne i Hercegovine",
        "gazette": "Službeni glasnik BiH 41/16",
        "url": GAZETTE + "1qaZkCEnWuc=",
        "consolidated": False,
        "start": "POGLAVLJE I. OPĆE ODREDBE",
        "end_line": "Broj 01,02-02-1-24/15",
        "amendments": [],
        "published": {"issue": "41/16", "date": "2016-06-03",
                      "source": "act list of Službeni glasnik BiH 41/16 on sluzbenilist.ba (gazette_toc.py, MH-1906)"},
        "notes": notes.STRAJK,
    },
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    parser.add_argument("keys", nargs="*", metavar="KEY")
    args = parser.parse_args()
    for key in args.keys or ACTS:
        act = ACTS[key]
        procurement.build_act(act, args.offline)
        if act.get("consolidation"):
            path = procurement.folder(act) / "meta.json"
            meta = {**json.loads(path.read_text(encoding="utf8")), "consolidation": act["consolidation"]}
            path.write_text(json.dumps(meta, ensure_ascii=False, indent=1) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
