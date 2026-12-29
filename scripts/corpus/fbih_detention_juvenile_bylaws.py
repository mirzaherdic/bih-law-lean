#!/usr/bin/env python3
"""Ingests five FBiH bylaws on juveniles, detention and electronic monitoring (MH-2908).

  python3 scripts/corpus/fbih_detention_juvenile_bylaws.py [recommendations|orasje|compensation|house_rules|monitoring …] [--offline]

The three decrees are read from the Government of FBiH's old register (fbih_register.py), Bosnian pages: machine-read copies of the
gazette with scanning slips. FIXES undoes only slips that are plainly not the act's words, checked against the register's Croatian page
where there is one. The two rulebooks of the Minister of Justice are PDFs on the site of the prison in Sarajevo; their amendment 104/24
stands on a gazette page posted by the Federal Ministry of Agriculture, whose certificate chain fails here, so it is read from the
Internet Archive. The build is procurement.py's (build_act). Notes: fbih_detention_juvenile_bylaws_notes.py. Standard library only.
"""
import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import pdf_text  # noqa: E402
import procurement  # noqa: E402
from fetch_act import ARTICLE  # noqa: E402
from fbih_detention_juvenile_bylaws_notes import FIXES, NOTES  # noqa: E402

BASE = fbih_register.BASE
PRISON = "https://kpzptsa.gov.ba/file/pravilnik/"
AMENDMENT_104_24 = ("https://web.archive.org/web/2025id_/https://fmpvs.gov.ba/wp-content/uploads/2025/01/"
                    "Sluzbene%20novine%20FBiH%20104-24%20-%20Dopuna%20pravilnika%20o%20proizvodnjama.pdf")
SOURCE = "act list of Službene novine FBiH {} on sluzbenilist.ba (gazette_toc.py, MH-2908)"


def page_lines(raw: bytes) -> list[str]:
    if raw[:4] == b"%PDF":
        return pdf_text.pdf_lines(raw, protect=ARTICLE)
    return [line.replace("\u00ad", "") for line in fbih_register.text_lines(raw)]


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The act's lines with the slips of FIXES undone; the preamble is kept aside for add_preamble."""
    text = "\n".join(page_lines(labour_bylaws.source(act, offline)))
    for old, new, count in FIXES[act["key"]]:
        if text.count(old) != count:
            raise SystemExit(f"{act['key']}: fix {old!r}: {text.count(old)} places, expected {count}")
        text = text.replace(old, new)
    lines = text.split("\n")
    act["preamble"] = lines[0] if lines[0].startswith("Na osnovu") else ""
    return lines, []


def add_preamble(act: dict, articles: list[dict]) -> list[str]:
    """Adds the preamble and what the splitter cannot tell from the register's page of the decree on recommendations."""
    if act["key"] == "recommendations":
        for a in articles[:13]:   # the title of chapter I stands above čl. 1, before the text cut out
            articles[articles.index(a)] = {"article": a.pop("article"), "part": "POGAVLJE I - OPĆE ODREDBE", **a}
        a = next(a for a in articles if a["article"] == "čl. 22")   # two paragraphs without numbers
        a["paragraphs"] = [text for paragraph in a["paragraphs"] for text in paragraph.split("\n")]
        if len(a["paragraphs"]) != 2:
            raise SystemExit("čl. 22: two paragraphs expected")
    if act["preamble"]:
        articles.insert(0, {"article": "preambula", "paragraphs": [act["preamble"]]})
    return []


def decree(page: str, **more) -> dict:
    return {"url": BASE + page, "reader": page_lines, "read": read, "fix": add_preamble, "start": "Član 1.", "end": "V broj",
            "rank": "bylaw", "amendments": [], "layout": {}, **more}


POSITION = {"layout": {"line_paragraphs": True}, "by_position": True}
ACTS = {
    "recommendations": decree(
        "2015/uredbe/4.html", also=[BASE + "2015/uredbe/4h.html"], slug="uredba-o-primjeni-odgojnih-preporuka-prema-maloljetnicima",
        title="Uredba o primjeni odgojnih preporuka prema maloljetnicima", gazette="Službene novine Federacije BiH 11/15",
        issue="11/15", date="2015-02-11"),
    "orasje": decree(
        "2018/uredbe/3.html", also=[BASE + "2018/uredbe/3h.html"], slug="uredba-o-uspostavi-maloljetnickog-zatvora-u-orasju",
        title="Uredba o uspostavi maloljetničkog zatvora u Orašju", gazette="Službene novine Federacije BiH 11/18",
        issue="11/18", date="2018-02-14"),
    "compensation": decree(
        "2013/uredbe/4.html", **POSITION,
        slug="uredba-o-jedinstvenim-kriterijima-za-naknadu-stete-zbog-neosnovanog-pritvora",
        title="Uredba o utvrđivanju i primjeni jedinstvenih kriterija za zaključivanje Sporazuma, odnosno sudske nagodbe o postojanju štete, "
              "vrsti i visini naknade zbog neosnovanog pritvora, odnosno neosnovanog lišenja slobode",
        gazette="Službene novine Federacije BiH 6/13, 70/13", issue="6/13", date="2013-01-23",
        amendments=[{"act": "70/13", "file": "70-13.html", "url": BASE + "2013/uredbe/18.html"}]),
    "house_rules": decree(
        "", **POSITION, url=PRISON + "6", start="I - OPĆE ODREDBE", end="Broj 03-02-2408/03",
        slug="pravilnik-o-kucnom-redu-u-ustanovama-za-izdrzavanje-mjere-pritvora",
        title="Pravilnik o kućnom redu u ustanovama za izdržavanje mjere pritvora", gazette="Službene novine Federacije BiH 57/03, 104/24",
        issue="57/03", date="2003-11-21", also=[AMENDMENT_104_24.split("id_/")[1]],
        amendments=[{"act": "104/24", "file": "104-24.pdf", "url": AMENDMENT_104_24}]),
    "monitoring": decree(
        "", **POSITION, url=PRISON + "5", end=None, also=["https://pravosudje.ba/vstvfo-api/vijest/download/126372"],
        slug="pravilnik-o-nacinu-provodjenja-elektronskog-nadzora", title="Pravilnik o načinu provođenja elektronskog nadzora",
        gazette="Službene novine Federacije BiH 11/12", issue="11/12", date="2012-02-08"),
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("acts", nargs="*", metavar="act", help=", ".join(ACTS) + " (default: all)")
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    args = parser.parse_args()
    for key in args.acts or ACTS:
        act = {"jurisdiction": "fbih", "key": key, "notes": NOTES[key], **ACTS[key]}
        act["published"] = {"issue": act["issue"], "date": act["date"], "source": SOURCE.format(act["issue"])}
        procurement.build_act(act, args.offline)
        if act.get("by_position"):
            path = procurement.folder(act) / "meta.json"
            meta = json.loads(path.read_text(encoding="utf8"))
            meta["paragraphs_by_position"] = True
            path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
