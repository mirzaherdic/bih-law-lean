#!/usr/bin/env python3
"""Ingests the state law on gender equality and the laws on free access to information of FBiH, RS and Brčko District (Tier 1; MH-2331).

  python3 scripts/corpus/access_to_information.py [--only KEY] [--offline] [--compare]

  state   Zakon o ravnopravnosti spolova u BiH, the official consolidated text 32/10: its act page on sluzbenilist.ba.
  fbih    Zakon o slobodi pristupa informacijama u FBiH (32/01) with 48/11 applied: the City of Sarajevo's copies of both.
  rs      Zakon o slobodi pristupa informacijama (20/01), in Cyrillic: the City of Kozarska Dubica's copy.
  brcko   Zakon o slobodi pristupa informacijama u Brčko distriktu BiH (38/25): the Assembly's register.

--compare compares the FBiH law letter by letter with the Government's register and the RS law word by word with the
Municipality of Ugljevik's Latin copy (read from the Internet Archive), prints the differences and stops. The build is
procurement.py's (build_act). Python 3 standard library only (and the vendored pypdf).
"""
import argparse
import difflib
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_register  # noqa: E402
import fetch_act  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
from access_to_information_notes import NOTES  # noqa: E402
from gazette_toc import latin  # noqa: E402

SARAJEVO = "https://www.sarajevo.ba/bs/documents/{}/download"
REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/2001/zakoni/11%20bos.htm"
UGLJEVIK = ("https://web.archive.org/web/2020id_/https://www.opstinaugljevik.net/loc/files/Dokumenti/Upustva/VazniAkti/LAT/"
            "zospi_lat.pdf")


def file_lines(raw: bytes) -> list[str]:
    name, kind = ("act.pdf", "application/pdf") if raw[:4] == b"%PDF" else ("act.html", "text/html")
    return fetch_act.lines_of(raw, name, kind)


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The act's lines from its first to its last, with the act's layout repairs (white space and line breaks only)."""
    lines = file_lines(labour_bylaws.source(act, offline))
    lines = lines[lines.index(act["first"]):]
    lines = lines[:max(i for i, line in enumerate(lines) if line.startswith(act["last"])) + 1]
    page = "\n".join(lines)
    for old, new in act.get("line_fixes", []):
        if page.count(old) != 1 or re.sub(r"[\s-]", "", old) != re.sub(r"[\s-]", "", new):
            raise SystemExit(f"{act['slug']}: {old!r} is {page.count(old)} times in the page, or its letters change")
        page = page.replace(old, new)
    act["start"] = "(tekst zakona)"   # a mark of our own, cut again by procurement.prepare
    return [act["start"]] + page.split("\n"), []


def item(before: str, label: str) -> tuple[str, str]:
    """A list item the page prints in the line of the one before it."""
    return f"{before} {label}", f"{before}\n{label}"


def split_numbered(act: dict, articles: list[dict]) -> list[str]:
    """RS čl. 12 and 24 number their paragraphs "1.", "2.", … where the other articles have "(1)"."""
    for article in articles:
        if article["article"] in ("čl. 12", "čl. 24"):
            article["paragraphs"] = re.split(r"\n(?=\d\. )", "\n".join(article["paragraphs"]))
    return []


ACTS = {
    "state": {
        "jurisdiction": "state",
        "slug": "zakon-o-ravnopravnosti-spolova-u-bosni-i-hercegovini",
        "title": "Zakon o ravnopravnosti spolova u Bosni i Hercegovini",
        "gazette": "Službeni glasnik BiH 32/10 (consolidated text of 16/03 and 102/09)",
        "url": "https://www.sluzbenilist.ba/page/akt/Ogl6BLfO0gztz5k76kjn45hI=",
        "first": "DIO PRVI - OPĆE ODREDBE",
        "last": "Prečišćeni tekst Zakona bit će objavljen",
        "amendments": [],
        "consolidated": True,
        "consolidation": {
            "status": "official",
            "by": "Constitutional and Legal Committees of both Houses of the Parliamentary Assembly of BiH",
            "by_bs": "Ustavnopravne komisije oba doma Parlamentarne skupštine BiH",
            "label": "PREČIŠĆENI TEKST",
            "evidence": "established by the Constitutional and Legal Committees of both Houses",
        },
        "published": {"issue": "32/10", "date": "2010-04-22",
                      "source": "act list of Službeni glasnik BiH 32/10 on sluzbenilist.ba (gazette_toc.py, MH-2331)"},
    },
    "fbih": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-slobodi-pristupa-informacijama-u-federaciji-bosne-i-hercegovine",
        "title": "Zakon o slobodi pristupa informacijama u Federaciji Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 32/01, 48/11",
        "url": SARAJEVO.format(129),
        "first": "I - OPĆE ODREDBE",
        "last": "Ovaj zakon stupa na snagu osmog dana",
        "layout": {"title_below": True},
        "line_fixes": [("infor- macijama", "informacijama")],
        "amendments": [{"act": "48/11", "file": "48-11.pdf", "url": SARAJEVO.format(130)}],
        "also": [REGISTER, "https://mz.ks.gov.ba/sites/mz.ks.gov.ba/files/2023-08/izmjene_48_11.pdf"],
        "published": {"issue": "32/01", "date": "2001-07-24",
                      "source": "act list of Službene novine FBiH 32/01 on sluzbenilist.ba (gazette_toc.py, MH-2331)"},
    },
    "rs": {
        "jurisdiction": "rs",
        "slug": "zakon-o-slobodi-pristupa-informacijama",
        "title": "Закон о слободи приступа информацијама",
        "gazette": "Službeni glasnik Republike Srpske 20/01",
        "url": "http://kozarskadubica.org/uprava/Zakon_o_slobodi_prisupa_informacijama_RS.pdf",
        "first": "ГЛАВА I",
        "last": "Овај закон ступа на снагу 8 дана",
        "layout": {"title_above": True},
        "fix": split_numbered,
        "line_fixes": [
            item("да објаве информације, и", "(в) да омогући"),
            item("дио информације, и", "(б) одреди"),
            item("откривање криминала, и", "(в) заштита"),
            item("захтјеваних информација; и", "(в) укључити"),
            item("фактора јавног интереса; и", "(б) обавјештава"),
            item("овог закона, и/или", "(б) коментар"),
            ("у ставу (2) и ставу\n(3) овог члана", "у ставу (2) и ставу (3) овог члана"),
            ("чланом ИИ. 1.\nУстава", "чланом ИИ. 1. Устава"),
        ],
        "amendments": [],
        "also": [UGLJEVIK],
        "published": {"issue": "20/01", "date": "2001-05-18",
                      "source": "note on the OHR's English text of the law (ohr.int/?p=24074): 'Official Gazette of Republika Srpska', number 20/2001, dated 18 May 2001 (MH-2331)"},
    },
    "brcko": {
        "jurisdiction": "brcko",
        "slug": "zakon-o-slobodi-pristupa-informacijama-u-brcko-distriktu-bosne-i-hercegovine",
        "title": "Zakon o slobodi pristupa informacijama u Brčko distriktu Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 38/25",
        "url": ("https://skupstinabd.ba/3-zakon/ba/Zakon%20o%20slobodi%20pristupa%20informacijama%20u%20Brc--ko%20distriktu%20BiH/"
                "01B38-25%20%20Zakon%20o%20slobodi%20pristupa%20informacijama%20u%20Brc--ko%20distriktu%20BiH.pdf"),
        "first": "DIO PRVI – UVODNE ODREDBE",
        "last": "Ovaj zakon stupa na snagu osmog dana",
        "line_fixes": [
            ("(Princip otvorenog pružanja usluga) Kako", "(Princip otvorenog pružanja usluga)\nKako"),
            ("(Princip međusobnog uvažavanja i poštovanja) Odnos", "(Princip međusobnog uvažavanja i poštovanja)\nOdnos"),
            ("(2)Javni interes", "(2) Javni interes"),
        ],
        "amendments": [],
    },
}


def words(raw: bytes) -> list[str]:
    return re.findall(r"\w+", latin("\n".join(file_lines(raw))).lower().replace("dj", "đ"))


def differences(a: list[str], b: list[str]) -> None:
    for tag, i, j, k, m in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
        if tag != "equal":
            print(" ".join(a[max(0, i - 4):i]), "[", " ".join(a[i:j]), "|", " ".join(b[k:m]), "]", " ".join(a[j:j + 3]))


def compare() -> None:
    plain = str.maketrans("čćšžđ", "ccszd")
    register = "\n".join(fbih_register.text_lines(labour_bylaws.fetch(REGISTER)))
    print("== fbih: 32/01, City of Sarajevo | Government's register (no diacritics)")
    differences([w.translate(plain) for w in words(labour_bylaws.fetch(ACTS["fbih"]["url"]))],
                re.findall(r"\w+", register.lower().replace("dj", "d")))
    print("== rs: Kozarska Dubica | Ugljevik")
    differences(words(labour_bylaws.fetch(ACTS["rs"]["url"])), words(labour_bylaws.fetch(UGLJEVIK)))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--compare", action="store_true", help="print how the second copies differ, and stop")
    args = parser.parse_args()
    if args.compare:
        compare()
        return 0
    for key in [args.only] if args.only else ACTS:
        procurement.build_act({**ACTS[key], "read": read, "reader": file_lines, "notes": NOTES[key]}, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
