#!/usr/bin/env python3
"""Ingests the archive laws of Zapadnohercegovački kanton (14/26), Posavski kanton (9/22) and Kanton 10 (10/26) (MH-2113).

  python3 scripts/corpus/archival_acts_cantons.py [--offline] [--only JURISDICTION]

The first is drawn as vector outlines and the third is page images: both are read from hand transcriptions in transcribed/. The second is
a whole issue of the gazette in the Government's Proton Drive share (proton_drive.py), with a text layer. The build is procurement.py's
(build_act), the sister of archival_acts.py. Python 3 standard library only, but for the packages proton_drive.py names.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import archival_acts_cantons_notes as texts  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

HERE = Path(__file__).resolve().parent
SHARE = "https://drive.proton.me/urls/H1RAMJGET8#YPeRivbQPWqx"
ISSUE_9_22 = "2022/Narodne novine ŽP br. 9_ .pdf"
LETTERS = str.maketrans("ţŢĉĈĊ", "žŽčČđ")   # the letters the issue's font mapping gives wrong (corpus/SOURCES.md, Posavski)


def transcript(name: str):
    def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
        labour_bylaws.source(act, offline)
        text = (HERE / "transcribed" / name).read_text(encoding="utf8")
        return [line for line in text.splitlines() if line and not line.startswith("=== ")], []
    return read


def read_posavina(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    path = procurement.folder(act) / "raw" / "source.pdf"
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        import proton_drive   # needs python3-cryptography and python3-bcrypt
        share = proton_drive.Share(SHARE)
        path.write_bytes(share.download(share.find(ISSUE_9_22.split("/"))))
    text = "\n".join(labour_bylaws.text_lines(act, path.read_bytes())).translate(LETTERS)
    text = text[text.index("ZAKON\nO ARHIVSKOJ GRAĐI ŽUPANIJE\nPOSAVSKE\n"):]
    text = text[:text.index("\nBosna i Hercegovina Federacija")]
    # the article's title stands on a line of its own on the page; the text layer runs the text on after it
    text, titles = re.subn(r"(?m)^(Članak|Član) (\d+)\.\n(\([A-ZČŽĐŠ][^()]*\)) (?=\S)", r"\1 \2.\n\3\n", text)
    for old, new in texts.POSAVINA_CHANGES:
        if text.count(old) != 1:
            raise SystemExit(f"{old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    return text.split("\n"), []


ACTS = [
    {
        "jurisdiction": "canton-zapadnohercegovacki",
        "slug": "zakon-o-arhivskoj-djelatnosti",
        "title": "Zakon o arhivskoj djelatnosti",
        "gazette": "Narodne novine Županije Zapadnohercegovačke 14/26",
        "url": "https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/zakon-arh-dj.-14-26.pdf",
        "published": {"issue": "14/26", "date": "2026-06-10", "source": "running header of the gazette's pages 852-861"},
        "read": transcript("zzh-zakon-o-arhivskoj-djelatnosti-14-26.txt"),
        "start": "POGLAVLJE I. OPĆE ODREDBE",
        "notes": texts.ZAPADNA_HERCEGOVINA,
    },
    {
        "jurisdiction": "canton-posavski",
        "slug": "zakon-o-arhivskoj-gradji",
        "title": "Zakon o arhivskoj građi Županije Posavske",
        "gazette": "Narodne novine Županije Posavske 9/22",
        "url": SHARE,
        "published": {"issue": "9/22", "date": "2022-06-21", "source": "masthead of the issue"},
        "read": read_posavina,
        "start": "DIO PRVI - OPĆE ODREDBE",
        "notes": texts.POSAVINA,
    },
    {
        "jurisdiction": "canton-10",
        "slug": "zakon-o-arhivskoj-gradji",
        "title": "Zakon o arhivskoj građi Hercegbosanske županije",
        "gazette": "Narodne novine Hercegbosanske županije 10/26",
        "url": "https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/166706",
        "also": ["https://www.vladahbz.com/sadrzaj/slike/objave/2026/05/N-A-C-R-T-Zakona-o-arhivskoj-gradi-Hercegbosanske-zupanije.docx"],
        "published": {"issue": "10/26", "date": "2026-08-18", "source": "running header of the gazette's pages 1057-1065"},
        "read": transcript("hbz-zakon-o-arhivskoj-gradji-10-26.txt"),
        "start": "POGLAVLJE I - OPĆE ODREDBE",
        "notes": texts.KANTON_10,
    },
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=[a["jurisdiction"] for a in ACTS])
    args = parser.parse_args()
    for act in ACTS:
        if args.only in (None, act["jurisdiction"]):
            act.update(urls=[act["url"]], amendments=[], rank="law")
            procurement.build_act(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
