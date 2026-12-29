#!/usr/bin/env python3
"""Ingests the state laws on witness protection and on the transfer of cases from the ICTY (MH-2821).

  python3 scripts/corpus/state_witnesses.py [--offline] [--only witnesses|programme|transfer]    build corpus/state/<slug>/
  python3 scripts/corpus/state_witnesses.py --compare      print where the other texts of the first and last law differ (reads raw/)

witnesses  Zakon o zaštiti svjedoka pod prijetnjom i ugroženih svjedoka: 21/03 with 61/04 and the correction 55/05 applied.
programme  Zakon o programu zaštite svjedoka u BiH 36/14: parlament.ba's text, checked word for word against the gazette page.
transfer   Zakon o ustupanju predmeta …: 61/04 with 46/06 and 53/06 applied (76/06 adopts 46/06 unchanged).
Texts of the Prosecutor's Office of BiH and parlament.ba. The build is procurement.py's (build_act). Python 3 standard library and
the vendored pypdf.
"""
import argparse
import difflib
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
import yu_font  # noqa: E402
from state_witnesses_notes import PROGRAMME_NOTES, TRANSFER_NOTES, WITNESSES_NOTES  # noqa: E402

DOCS = "https://tuzilastvobih.gov.ba/files/docs/"
PROGRAMME_GAZETTE = DOCS + "novi_zakoni/Zakon_o_programu_zastite_svjedoka_u_Bosni_i_Hercegovini_36_14_bos.pdf"
UNOFFICIAL = {
    "witnesses": DOCS + "ZAKON_O_ZASTITI_SVJEDOKA_POD_PRIJETNJOM_I_UGROZENIH_SVJEDOKA_-_precisceni,_nezvanicni_tekst_b.pdf",
    "transfer": DOCS + "05_Zakon_o_ustupanju_predmeta_-_precisceni,_nezvanicni_tekst_(1)_-__.pdf"}
FIRST = DOCS + "Zakon_o_zastiti_svjedoka_3_03_-_bos.pdf"
LISTS = "act list of Službeni glasnik BiH {} on sluzbenilist.ba (gazette_toc.py, MH-2821)"


def lines_of(raw: bytes) -> list[str]:
    """A copy's lines: the whole text in the Latin YU font ('~lana') decoded, or only its stray 'đ' ('predvi|eno')."""
    lines = labour_bylaws.text_lines({}, raw)
    if any("~lan" in line for line in lines):
        return [line if re.search("[čćžšđ]", line) else yu_font.decode(line) for line in lines]
    return [line.replace("|", "đ") for line in lines]


def slips(act: dict, lines: list[str]) -> tuple[list[str], list[str]]:
    """Corrects the slips of the copy listed in the act and joins lines the page breaks inside a sentence."""
    text = "\n".join(lines)
    done = []
    for old, new in act["slips"]:
        if text.count(old) != 1:
            raise SystemExit(f"{act['slug']}: {old!r} found {text.count(old)} times")
        text = text.replace(old, new)
        done.append(f"{old!r} -> {new!r}")
    return text.split("\n"), [f"Slips of the copy and lines it breaks inside a sentence corrected ({len(done)}): " + "; ".join(done) + "."]


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    return slips(act, lines_of(labour_bylaws.source(act, offline)))


def words(lines: list[str], start: str, end: str) -> list[str]:
    text = "\n".join(lines)
    return re.sub("[„”“\"]", '"', text[text.index(start):text.index(end)]).split()


def read_programme(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """parlament.ba's text; stops when a word differs from the gazette page the Prosecutor's Office posts."""
    lines = lines_of(labour_bylaws.source(act, offline))
    path = procurement.folder(act) / "raw" / "36-14-gazette.pdf"
    if not offline:
        path.write_bytes(labour_bylaws.fetch(PROGRAMME_GAZETTE))
    gazette = words(lines_of(path.read_bytes()), "Član 1.", "Broj 01,02-02-1-20/13")
    if gazette != words(lines, "Član 1.", "Broj: 01,02-02-1-20/13"):
        raise SystemExit("36/14: parlament.ba and the gazette page differ")
    return slips(act, lines)


WITNESSES = {
    "jurisdiction": "state",
    "slug": "zakon-o-zastiti-svjedoka-pod-prijetnjom-i-ugrozenih-svjedoka",
    "title": "Zakon o zaštiti svjedoka pod prijetnjom i ugroženih svjedoka",
    "gazette": "Službeni glasnik BiH 3/03, 21/03, 61/04, 55/05 (ispravka)",
    "url": DOCS + "Zakon_o_zastiti_svjedoka_21_03_-_bos_(1).pdf",
    "published": {"issue": "21/03", "date": "2003-07-24", "source": LISTS.format("21/03")},
    "read": read,
    "reader": lines_of,
    "slips": [("ukinuti rješenje iz stava l. ovog", "ukinuti rješenje iz stava 1. ovog"),
              ("sazna podatke iz stava l. ovog", "sazna podatke iz stava 1. ovog"), ("na način- koji", "na način koji")],
    "start": "GLAVA I - ",
    "end": "PS BiH broj 65/03",
    "layout": {"title_below": True},
    "amendments": [
        {"act": "61/04", "file": "61-04.pdf", "url": DOCS + "Zakon_o_zastiti_svjedoka_izmjene_i_dopune_61_04_-_bos.pdf"},
        {"act": "55/05", "file": "55-05.pdf", "url": DOCS + "Zakon_o_zastiti_svjedoka_ispravka_55_05_-_bos.pdf"}],
    "also": [FIRST, UNOFFICIAL["witnesses"]],
    "notes": WITNESSES_NOTES,
}
PROGRAMME = {
    "jurisdiction": "state",
    "slug": "zakon-o-programu-zastite-svjedoka-u-bosni-i-hercegovini",
    "title": "Zakon o programu zaštite svjedoka u Bosni i Hercegovini",
    "gazette": "Službeni glasnik BiH 36/14",
    "url": "https://www.parlament.ba/law/DownloadDocument?lawDocumentId=adb1cbf5-7d8b-4e39-98b0-ac17c81be67e&langTag=bs",
    "published": {"issue": "36/14", "date": "2014-05-12", "source": LISTS.format("36/14") + "; the gazette page's masthead"},
    "read": read_programme,
    "slips": [("godinа", "godina"), ("primijeniti kao hitne\nmjere.", "primijeniti kao hitne mjere."),
              ("popunjava upitnik.\nSadržaj upitnika", "popunjava upitnik. Sadržaj upitnika")],
    "start": "Član 1.",
    "end": "Broj: 01,02-02-1-20/13",
    "layout": {"allow_irregular": True},
    "numbering_gaps": ["čl. 27 follows čl. 25", "čl. 28 follows čl. 27"],
    "amendments": [],
    "also": [PROGRAMME_GAZETTE],
    "notes": PROGRAMME_NOTES,
}
TRANSFER = {
    "jurisdiction": "state",
    "slug": "zakon-o-ustupanju-predmeta-od-strane-mksj-i-koristenju-dokaza-pribavljenih-od-mksj",
    "title": "Zakon o ustupanju predmeta od strane Međunarodnog krivičnog suda za bivšu Jugoslaviju Tužilaštvu Bosne i Hercegovine i "
             "korištenju dokaza pribavljenih od Međunarodnog krivičnog suda za bivšu Jugoslaviju u postupcima pred sudovima u Bosni i "
             "Hercegovini",
    "gazette": "Službeni glasnik BiH 61/04, 46/06, 53/06, 76/06",
    "url": DOCS + "Zakon_o_ustupanju_predmeta_-_61_04_-_bos_(1).pdf",
    "published": {"issue": "61/04", "date": "2004-12-29", "source": LISTS.format("61/04")},
    "read": read,
    "reader": lines_of,
    "slips": [("ZKPBiH,ali", "ZKPBiH, ali"), ("zakon stu pa na", "zakon stupa na")],
    "start": "Član 1.",
    "end": "PS BiH broj 129/04",
    "layout": {"title_below": True},
    "amendments": [
        {"act": "46/06", "file": "46-06.pdf", "url": DOCS + "Zakon_o_izmjenama_zakona_o_ustupanju_predmeta_izmjene_i_dopune_46_06_-_bos.pdf"},
        {"act": "53/06", "file": "53-06.pdf", "url": DOCS + "Zakon_o_izmjenama_zakona_o_ustupanju_predmeta_53_06_-_bos.pdf"},
        {"act": "76/06", "file": "76-06.pdf", "url": DOCS + "Zakon_o_usvajanju_izmjena_zakona_o_ustupanju_predmeta_-_76_06_-_bos.pdf"}],
    "also": [UNOFFICIAL["transfer"]],
    "notes": TRANSFER_NOTES,
}
ACTS = {"witnesses": WITNESSES, "programme": PROGRAMME, "transfer": TRANSFER}


def kept(act: dict, name: str, url: str) -> list[str]:
    """A text only compared with, from raw/, downloaded the first time."""
    path = procurement.folder(act) / "raw" / name
    if not path.exists():
        path.write_bytes(labour_bylaws.fetch(url))
    return lines_of(path.read_bytes())


def show(title: str, one: list[str], two: list[str]) -> None:
    print(f"== {title}")
    for tag, a, b, c, d in difflib.SequenceMatcher(None, one, two, autojunk=False).get_opcodes():
        if tag != "equal":
            print(" ".join(one[max(0, a - 3):a]), "[", " ".join(one[a:b]), "|", " ".join(two[c:d]), "]")


def compare() -> None:
    """The laws as built against the unofficial consolidated texts, and 21/03 against 3/03."""
    for key, url in UNOFFICIAL.items():
        act = ACTS[key]
        built = []
        for line in (procurement.folder(act) / "articles.jsonl").read_text(encoding="utf8").splitlines():
            a = json.loads(line)
            built += [f"Član {a['article'][4:]}.", a.get("heading", ""), *a["paragraphs"]]
        end = act["end"]
        show(f"{key}: built | unofficial", " ".join(built).split(), words(kept(act, "unofficial.pdf", url), "Član 1.", end))
    base = lines_of((procurement.folder(WITNESSES) / "raw" / "source.pdf").read_bytes())
    show("witnesses: 21/03 | 3/03", words(base, "Član 1.", "PS BiH broj"),
         words(kept(WITNESSES, "3-03.pdf", FIRST) + ["END"], "Član 1.", "\nEND"))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    parser.add_argument("--only", choices=list(ACTS))
    parser.add_argument("--compare", action="store_true", help="only list the differences of the other texts")
    args = parser.parse_args()
    if args.compare:
        compare()
        return 0
    for key, act in ACTS.items():
        if args.only in (None, key):
            procurement.build_act(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
