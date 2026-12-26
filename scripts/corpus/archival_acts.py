#!/usr/bin/env python3
"""Ingests the acts next to the FBiH Zakon o arhivskoj građi (45/02): the Government's decrees on archival work (Službene
novine FBiH 12/03, 22/03) and on the archivist's exam (37/20), and the archive laws of Kanton Sarajevo (50/16) and of the
Srednjobosanski kanton (10/01) (MH-2107), of the Bosansko-podrinjski (11/03), Unsko-sanski (6/99, amended by 10/03) and
Zeničko-dobojski kanton (4/06) (MH-2111).

  python3 scripts/corpus/archival_acts.py [--offline] [--only SLUG]

The files are copies the issuing side published and the Internet Archive kept. Each repair below names the words it changes and
stops the build if the file no longer has them. The cantons' laws except Sarajevo's are scans with no text layer; their text is
the hand transcription in transcribed/ the act names ("transcript"). The build is procurement.py's (build_act). Python 3 standard library only.
"""
import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import archival_acts_notes as texts  # noqa: E402
import ks_spatial  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

WAYBACK = "https://web.archive.org/web/"
ARHIV = "http://arhivfbih.gov.ba/images/stories/pdf/"
HERE = Path(__file__).resolve().parent
ITEMS = {"line_paragraphs": True, "list_item": re.compile(r"\d{1,2}\. ")}
MIXED_ITEMS = {"line_paragraphs": True, "list_item": re.compile(r"(?:\d{1,2}[.)]|[ab]\.|-) ")}
FMKS = "https://fmks.gov.ba/kultura/legislativa/kantoni/"
DEGREES = ("100 - 15o C", "10° - 15° C", 1)


def replace(text: str, changes: list[tuple[str, str, int]]) -> str:
    for old, new, count in changes:
        if text.count(old) != count:
            raise SystemExit(f"{old!r} found {text.count(old)} times, not {count}")
        text = text.replace(old, new)
    return text


def repaired(changes: list[tuple[str, str, int]], capital_c: bool = False):
    """A reader of the act's PDF that makes the changes; capital_c: 'Č' printed for 'č' (decree 12/03)."""
    def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
        text = "\n".join(labour_bylaws.text_lines(act, labour_bylaws.source(act, offline)))
        if capital_c:
            text, inside = re.subn(r"(?<=[a-zčćžšđ])Č(?=[a-zčćžšđ])", "č", text)
            text, first = re.subn(r"(?<=[a-zčćžšđ,] )Č(?=uvanj|ini |ijem )", "č", text)
            if (inside, first) != (3, 12):
                raise SystemExit(f"capital Č: {inside} inside words, {first} at their start")
        return replace(text, changes).split("\n"), []
    return read


HEADER = re.compile(r"(?:Broj 50 – Strana \d KANTONA SARAJEVO Četvrtak, 15\. decembra 2016\.|"
                    r"Četvrtak, 15\. decembra 2016\. KANTONA SARAJEVO Broj 50 – Strana \d) ?")
MASTHEAD = "Godina XXI – Broj 50\nČetvrtak, 15. decembra 2016. godine\nSARAJEVO ISSN 1512-7052\n"
KS_CHANGES = [
    (MASTHEAD, "", 1),
    ("I-OPĆEODREDBE", "I - OPĆE ODREDBE", 1),
    ("posjed-\nnik)", "posjednik)", 1),
    ("utvrđenih pravila i\nuslova", "utvrđenih pravila i uslova", 1),
    ("javnih preduzeća,\nprivrednih", "javnih preduzeća, privrednih", 1),
    ("obezbijedi zaštitu\njavnih", "obezbijedi zaštitu javnih", 1),
    ("koja ne obavljaju\njavnu", "koja ne obavljaju javnu", 1),
    ("baštine\n(1972)", "baštine (1972)", 1),
    ("dobara\n(1970)", "dobara (1970)", 1),
    ("protokol\n(1999)", "protokol (1999)", 1),
    ("baštine\n(2001)", "baštine (2001)", 1),
    ("djelatnosti su\nnadređeni", "djelatnosti su nadređeni", 1),
    ("06. aprila\n1941.", "06. aprila 1941.", 1),
]


def read_sarajevo(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines, _ = ks_spatial.gazette_lines(labour_bylaws.source(act, offline))
    text = "\n".join(lines[:next(i for i, line in enumerate(lines) if line.startswith("Broj 01-02-34431/16")) + 1])
    text, headers = HEADER.subn("", text)
    if headers != 6:
        raise SystemExit(f"{headers} running headers")
    return [line for line in replace(text, KS_CHANGES).split("\n") if line], []


def read_transcript(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    labour_bylaws.source(act, offline)
    text = (HERE / "transcribed" / act["transcript"]).read_text(encoding="utf8")
    return [line for line in text.splitlines() if line and not line.startswith("=== ")], []


ACTS = [
    {
        "jurisdiction": "fbih",
        "slug": "uredba-o-organizovanju-i-nacinu-vrsenja-arhivskih-poslova-u-pravnim-licima",
        "title": "Uredba o organizovanju i načinu vršenja arhivskih poslova u pravnim licima u Federaciji Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 12/03",
        "rank": "bylaw",
        "url": WAYBACK + "20210619224614id_/" + ARHIV + "Uredba%20o%20organizovanju%20i%20nacinu%20vrsenja%20arhivskih%20poslova%20pl.pdf",
        "published": {"issue": "12/03", "date": "2003-03-28",
                      "source": "act list of Službene novine FBiH 12/03 on sluzbenilist.ba (gazette_toc.py, MH-2107)"},
        "read": repaired([DEGREES], capital_c=True),
        "start": "I - OPĆE ODREDBE",
        "layout": ITEMS,
        "notes": texts.LEGAL_PERSONS,
    },
    {
        "jurisdiction": "fbih",
        "slug": "uredba-o-organizovanju-i-nacinu-vrsenja-arhivskih-poslova-u-organima-uprave",
        "title": "Uredba o organizovanju i načinu vršenja arhivskih poslova u organima uprave i službama za upravu u Federaciji "
                 "Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 22/03",
        "rank": "bylaw",
        "url": WAYBACK + "20220419180700id_/http://www.arhivfbih.gov.ba/images/stories/pdf/Uredbu%20o%20organizovanju%20i%20nacinu%20"
               "vrsenja%20arhivskih%20poslova.pdf",
        "also": ["https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/97054"],
        "published": {"issue": "22/03", "date": "2003-05-24",
                      "source": "act list of Službene novine FBiH 22/03 on sluzbenilist.ba (gazette_toc.py, MH-2107)"},
        "read": repaired([DEGREES, ("1941 do\n1945.", "1941 do 1945.", 1), ("V III – ", "VIII – ", 1)]),
        "start": "I - OPĆE ODREDBE",
        "layout": ITEMS,
        "notes": texts.ADMINISTRATION,
    },
    {
        "jurisdiction": "fbih",
        "slug": "uredba-o-polaganju-strucnog-arhivistickog-ispita",
        "title": "Uredba o uslovima i načinu polaganja stručnog arhivističkog ispita i načina sticanja stručnih zvanja u "
                 "arhivističkoj struci",
        "gazette": "Službene novine Federacije BiH 37/20",
        "rank": "bylaw",
        "url": WAYBACK + "20210619214410id_/" + ARHIV + "Uredba_o_uslovima_i_nacinu_polaganja_strucnog_arhivsistickog_ispita-2020.pdf",
        "published": {"issue": "37/20", "date": "2020-06-10",
                      "source": "act list of Službene novine FBiH 37/20 on sluzbenilist.ba (gazette_toc.py, MH-2107)"},
        "read": repaired([
            ("Član l.", "Član 1.", 1), ("Član4.", "Član 4.", 1), ("tehničar l vrste", "tehničar I vrste", 1),
            ("ispila", "ispita", 1), ("prograrn", "program", 1), ("radi sricanja", "radi sticanja", 1),
            ("čl. 28.,\n29.", "čl. 28., 29.", 1),
            ("tog ispita. Pod drugim", "tog ispita.\nPod drugim", 1)]),
        "start": "I OPĆE ODREDBE",
        "end_line": "V broj 724/2020",
        "layout": ITEMS,
        "notes": texts.EXAM,
    },
    {
        "jurisdiction": "canton-sarajevo",
        "slug": "zakon-o-arhivskoj-djelatnosti",
        "title": "Zakon o arhivskoj djelatnosti Kantona Sarajevo",
        "gazette": "Službene novine Kantona Sarajevo 50/16",
        "rank": "law",
        "url": texts.KS_URL,
        "also": ["https://www.spomenici-sa.ba/wp-content/uploads/2022/03/zakon_o_arhivskoj_djelatnosti_50_16.pdf"],
        "published": {"issue": "50/16", "date": "2016-12-15", "source": "masthead of the gazette's page"},
        "read": read_sarajevo,
        "start": "I - OPĆE ODREDBE",
        "end_line": "Broj 01-02-34431/16",
        "layout": {},
        "numbered": True,
        "notes": texts.SARAJEVO,
    },
    {
        "jurisdiction": "canton-srednjobosanski",
        "slug": "zakon-o-arhivskoj-gradji",
        "title": "Zakon o arhivskoj građi u Srednjobosanskom kantonu",
        "gazette": "Službene novine Srednjobosanskog kantona 10/01",
        "rank": "law",
        "url": "https://fmks.gov.ba/kultura/legislativa/kantoni/sbk/4.pdf",
        "published": {"issue": "10/01", "date": "2001-07-27", "source": "masthead of the gazette's page"},
        "read": read_transcript,
        "transcript": "sbk-zakon-o-arhivskoj-gradji-10-01.txt",
        "start": "I. OPĆE ODREDBE",
        "layout": ITEMS,
        "notes": texts.SREDNJA_BOSNA,
    },
    {
        "jurisdiction": "canton-bosansko-podrinjski",
        "slug": "zakon-o-arhivskoj-gradji",
        "title": "Zakon o arhivskoj građi Bosansko-podrinjskog kantona Goražde",
        "gazette": "Službene novine Bosansko-podrinjskog kantona Goražde 11/03",
        "rank": "law",
        "url": FMKS + "bpk/4.pdf",
        "published": {"issue": "11/03", "date": "2003-12-30", "source": "masthead of the gazette's page"},
        "read": read_transcript,
        "transcript": "canton-bosansko-podrinjski-zakon-o-arhivskoj-gradji-11-03.txt",
        "start": "I - OPĆE ODREDBE",
        "layout": MIXED_ITEMS,
        "notes": texts.GORAZDE,
    },
    {
        "jurisdiction": "canton-unsko-sanski",
        "slug": "zakon-o-arhivskoj-djelatnosti",
        "title": "Zakon o arhivskoj djelatnosti",
        "gazette": "Službeni glasnik Unsko-sanskog kantona 6/99, 10/03",
        "rank": "law",
        "url": FMKS + "us/3.pdf",
        "published": {"issue": "6/99", "date": "1999-08-10", "source": "masthead of the gazette's page"},
        "read": read_transcript,
        "transcript": "canton-unsko-sanski-zakon-o-arhivskoj-djelatnosti-6-99.txt",
        "start": "I OPĆE ODREDBE",
        "layout": MIXED_ITEMS,
        "amendments": [{"act": "10/03", "file": "10-03.pdf", "url": FMKS + "us/4.pdf", "transcription": texts.USK_10_03}],
        "notes": texts.UNA_SANA,
    },
    {
        "jurisdiction": "canton-zenicko-dobojski",
        "slug": "zakon-o-arhivskoj-gradji",
        "title": "Zakon o arhivskoj građi",
        "gazette": "Službene novine Zeničko-dobojskog kantona 4/06",
        "rank": "law",
        "url": FMKS + "zdk/1.pdf",
        "also": ["https://zdk.ba/component/advlisting/?view=download&format=raw&fileId=7060"],
        "published": {"issue": "4/06", "date": "2006-04-07", "source": "masthead of the gazette's page"},
        "read": read_transcript,
        "transcript": "canton-zenicko-dobojski-zakon-o-arhivskoj-gradji-4-06.txt",
        "start": "I OPĆE ODREDBE",
        "layout": MIXED_ITEMS,
        "notes": texts.ZENICA_DOBOJ,
    },
]


def build(act: dict, offline: bool) -> None:
    act.setdefault("urls", [act["url"]])
    act.setdefault("amendments", [])
    procurement.build_act(act, offline)
    if act.get("numbered"):
        return
    path = procurement.folder(act) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["paragraphs_by_position"] = True
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS])
    args = parser.parse_args()
    for act in ACTS:
        if args.only in (None, act["slug"]):
            build(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
