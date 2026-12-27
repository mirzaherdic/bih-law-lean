#!/usr/bin/env python3
"""Ingests the laws on civil procedure and on enforcement (roadmap phase 4, civil procedure
sweep, stage 1; MH-85, MH-2616). The FBiH Zakon o parničnom postupku is built by fbih_civil_procedure_notaries.py (MH-1981).

  python3 scripts/corpus/civil_procedure.py [--only KEY] [--offline] [--titles]

  state-civil         Zakon o parničnom postupku pred Sudom Bosne i Hercegovine (36/04), with 84/07, 58/13, 94/16 and 34/21
                      applied: the Ministry of Justice's copy (Wayback Machine) and the Prosecutor's Office's copies of the amending laws.
  state-enforcement   Zakon o izvršnom postupku pred Sudom Bosne i Hercegovine (18/03): the Prosecutor's Office's copy.
  fbih-enforcement    Zakon o izvršnom postupku (32/03) with 33/06, 39/09, 35/12, 46/16 and 19/25 applied: the
                      Government of FBiH's registers of laws.
  brcko-civil         Zakon o parničnom postupku Brčko distrikta BiH (28/18) with 6/21 applied: the Assembly's register.
  brcko-enforcement   Zakon o izvršnom postupku Brčko distrikta BiH, the consolidated text 29/26 of the Assembly's Legislative
                      Commission: the Assembly's register.
  rs-civil            Zakon o parničnom postupku of RS (58/03) with its amending laws to 29/26 applied: rs_civil_procedure.py.

The build is procurement.py's (build_act). The titles printed around the articles are taken out of the lines before the split
(take_titles) and set afterwards: the splitter knows neither "Odjeljak A." nor "Poddio prvi" nor titles above an article that
follow a section title. --titles prints them for reading. Python 3 standard library only (and the vendored pypdf).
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
import rs_civil_procedure  # noqa: E402
from civil_procedure_notes import NOTES  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"

HEADING = re.compile(r"Član (\d+[a-z]?)\.?$")
ITEM = re.compile(r"(\(\d+\)|\d{1,2}\)|\d{1,2}\. |[a-zčćžšđ]{1,2}\) |[-–•] )")
# The levels of the divisions, outermost first; a title of one level ends those below it.
LEVELS = [("dio", re.compile(r"(DIO|Dio|D i o|D I O) ")), ("poddio", re.compile(r"Poddio ")), ("book", re.compile(r"[ABC]\. ")),
          ("chapter", re.compile(r"(POGLAVLJE [IVXL]+|[IVXL]+[a-z]?\.? ?[-–] ?)")), ("odjeljak", re.compile(r"Odjeljak [A-Z]")),
          ("section", re.compile(r"(\d{1,2}\.|\(\d{1,2}\.\)|\d{1,2}\.\)) ")), ("letter", re.compile(r"[a-z]\) ")),
          ("sub", re.compile(r"(?!)"))]   # a sub-title without a number, over several articles
PARTS, SECTIONS = ("dio", "poddio", "book", "chapter"), ("odjeljak", "section", "letter", "sub")


def join_broken(lines: list[str]) -> tuple[list[str], list[str]]:
    """Joins a line to the one before it where a page end broke a sentence; returns the lines and the joins."""
    out: list[str] = []
    joins = []
    for line in lines:
        if out and (re.match(r"\(\d+\) (dana|godin|mjesec)|\.$", line) or re.search(r"\b(čl|st|tač|br)\.$", out[-1])):
            # "u roku od osam / (8) dana", "odredbi čl. / 131. i 132.": numbers of the sentence, not of a paragraph
            joins.append(f"'{out[-1][-20:]}' + '{line[:20]}'")
            out[-1] += ("" if line == "." else " ") + line
        elif out and re.match(r"[a-zčćžšđ0-9(„\"]", line) and not ITEM.match(line) and not level_of(line) and not HEADING.match(out[-1]) \
                and not re.search(r"[.;:]$", out[-1]):
            joins.append(f"'{out[-1][-20:]}' + '{line[:20]}'")
            out[-1] += " " + line
        else:
            out.append(line)
    return out, joins


def level_of(line: str) -> str:
    return next((name for name, pattern in LEVELS if pattern.match(line)), "")


def take_titles(lines: list[str], place: str, untitled: tuple[str, ...] = (), text: tuple[str, ...] = ()) -> tuple[list[str], dict[str, dict]]:
    """Takes the titles out of the lines. place: where an article's own title is printed, 'below' its heading, 'above' it or
    '' (none). untitled: articles that have none although the others do. text: starts of last lines of an article that look like
    titles (no full stop at their end). Returns the lines left and each article's titles."""
    out: list[str] = []
    titles: dict[str, dict] = {}
    now: dict[str, str] = {}
    take_next = False
    for line in lines:
        found = HEADING.match(line)
        if take_next:
            take_next = False
            titles[last]["heading"] = re.sub(r"^\((.*)\)$", r"\1", line)
            continue
        if not found:
            out.append(line)
            continue
        above: list[str] = []
        while out and not HEADING.match(out[-1]) and not re.match(r"\(\d+\)|\d+\)", out[-1]) and not out[-1].startswith(text or "\0") \
                and (level_of(out[-1]) not in ("", "section", "letter") or not re.search(r"[.;:,]$", out[-1])):
            above.insert(0, out.pop())
        last, heading, level = "čl. " + found.group(1), "", ""
        names = [name for name, _ in LEVELS]
        for k, title in enumerate(above):
            own = level_of(title)
            if place == "above" and k == len(above) - 1:
                heading = title
            elif level and not own and title.upper() == title:   # "POGLAVLJE I." / "OSNOVNA NAČELA"
                now[level] += " " + title
            else:
                own = own or "sub"
                now = {name: value for name, value in now.items() if names.index(name) < names.index(own)}
                now[own] = title
                level = own
        entry = {}
        part = " / ".join(now[name] for name in PARTS if name in now)
        section = " / ".join(now[name] for name in SECTIONS if name in now)
        if part:
            entry["part"] = part
        if section:
            entry["section"] = section
        if heading:
            entry["heading"] = heading
        titles[last] = entry
        take_next = place == "below" and last not in untitled
        out.append(f"Član {found.group(1)}.")
    return out, titles


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = procurement.reader(act)(labour_bylaws.source(act, offline))
    notes = []
    lines = lines[lines.index(act["first"]):]
    if act.get("last"):   # the last line of the act's text, matched by its start
        lines = lines[:max(i for i, line in enumerate(lines) if line.startswith(act["last"])) + 1]
    page = "\n".join(lines)
    for old, new in act.get("line_fixes", []):   # layout only: a line of the page split or put together
        if page.count(old) != 1:
            raise SystemExit(f"{act['slug']}: {old!r} is {page.count(old)} times in the page")
        page = page.replace(old, new)
    lines = page.split("\n")
    lines, joins = join_broken(lines)
    if joins:
        notes.append(f"Lines a page end breaks inside a sentence joined ({len(joins)}×): " + "; ".join(joins) + ".")
    lines, act["titles"] = take_titles(lines, act["titles_at"], act.get("untitled", ()), act.get("text", ()))
    act["start"] = "(tekst zakona)"   # a mark of our own: the titles of these laws occur again in their last articles
    return [act["start"]] + lines, notes


def set_titles(act: dict, articles: list[dict]) -> list[str]:
    for k, article in enumerate(articles):
        if set(article) - {"article", "part", "paragraphs"}:
            raise SystemExit(f"{article['article']}: the splitter read a title: {article}")
        articles[k] = {"article": article["article"], **act["titles"][article["article"]], "paragraphs": article["paragraphs"]}
        repealed = act.get("repealed", {}).get(article["article"], {})
        if repealed and "(" + repealed["footnote"] + ")" == article["paragraphs"][0].replace("( ", "("):
            articles[k]["paragraphs"] = []   # the text prints only the note that the article ended
    return []


ARCHIVE = "https://web.archive.org/web/{}id_/"
PROSECUTOR = "https://www.tuzilastvobih.gov.ba/files/docs/"
REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"
FBIH_19_25 = "https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2025/2223-24-B-Zakon_Izvrsnom_postupku.pdf"
BRCKO = "https://skupstinabd.ba/3-zakon/ba/"
TOC = "act list of {} on sluzbenilist.ba (gazette_toc.py, MH-85)"


def amendment(issue: str, url: str) -> dict:
    return {"act": issue, "file": issue.replace("/", "-") + (".pdf" if url.endswith(".pdf") else ".html"), "url": url}


ACTS = {
    "state-civil": {
        "jurisdiction": "state",
        "slug": "zakon-o-parnicnom-postupku-pred-sudom-bosne-i-hercegovine",
        "title": "Zakon o parničnom postupku pred Sudom Bosne i Hercegovine",
        "gazette": "Službeni glasnik BiH 36/04, 84/07, 58/13, 94/16, 34/21",
        "url": ARCHIVE.format("20140514065754") + "http://www.mpr.gov.ba:80/biblioteka/zakoni/bs/Zakon%20o%20parnicnom%20postupku%20pred%20"
               "Sudom%20BiH%20-%2036%20-%2004.pdf",
        "published": {"issue": "36/04", "date": "2004-08-03", "source": TOC.format("Službeni glasnik BiH 36/04")},
        "first": "Dio prvi - OSNOVNE ODREDBE",
        "titles_at": "",
        "amendments": [amendment("84/07", PROSECUTOR + "zakon_o_parnicnom_postupku_-_izmjene_84_07_-_bos.pdf"),
                       amendment("58/13", PROSECUTOR + "novi_zakoni/Zakon_o_parnicnom_postupku_pred_Sudom_BiH-izmjene.bos.pdf"),
                       amendment("94/16", PROSECUTOR + "Zakon_o_parnicnom_postupku_pred_Sudom_BiH_dopune_94_16_bos.pdf"),
                       amendment("34/21", PROSECUTOR + "Zakon_o_parnicnom_postupku_pred_Sudom_BiH_dopune_34_21_bos.pdf")],
        "repealed": {
            "čl. 150": {"by": "58/13 čl. 27", "footnote": "Član 150. briše se."},
            "čl. 284": {"by": "58/13 čl. 71", "footnote": "Naziv Odjeljka 2. \"Dostava putem pošte\" i član 284. brišu se."}},
    },
    "state-enforcement": {
        "jurisdiction": "state",
        "slug": "zakon-o-izvrsnom-postupku-pred-sudom-bosne-i-hercegovine",
        "title": "Zakon o izvršnom postupku pred Sudom Bosne i Hercegovine",
        "gazette": "Službeni glasnik BiH 18/03",
        "url": PROSECUTOR + "zakon_o_izrsnom_postupku_18_03_-_bos.pdf",
        "published": {"issue": "18/03", "date": "2003-07-01", "source": TOC.format("Službeni glasnik BiH 18/03")},
        "first": "DIO PRVI",
        "last": "Ovaj zakon stupa na snagu",
        "titles_at": "above",
        "layout": {"line_paragraphs": True},   # its paragraphs carry no number and are cited by position
        "line_fixes": [("(4) Zajedničke odredbe", "(4.) Zajedničke odredbe"), ("nepokretnosti Gubitak prava", "nepokretnosti\nGubitak prava"),
                       ("potraživanja Djejstvo pljenidbe", "potraživanja\nDjejstvo pljenidbe")],
        "amendments": [],
    },
    "fbih-enforcement": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-izvrsnom-postupku",
        "title": "Zakon o izvršnom postupku",
        "gazette": "Službene novine Federacije BiH 32/03, 33/06, 39/09, 35/12, 46/16, 19/25",
        "url": REGISTER + "2003/zakoni/37bos.htm",
        "reader": "fbih_register",
        "published": {"issue": "32/03", "date": "2003-07-18", "source": TOC.format("Službene novine FBiH 32/03")},
        "first": "D i o p r v i",
        "last": "Ovaj zakon stupa na snagu",
        "titles_at": "below",
        "untitled": ("čl. 79", "čl. 135", "čl. 157"),
        "line_fixes": [("nisu nađene kod\nIzvršenika", "nisu nađene kod Izvršenika")],
        "amendments": [amendment("33/06", REGISTER + "2006/zakoni/25bos.htm"), amendment("39/09", REGISTER + "2009/zakoni/25bos.htm"),
                       amendment("35/12", REGISTER + "2012/zakoni/16.html"), amendment("46/16", REGISTER + "2016/zakoni/14.html"),
                       amendment("19/25", "https://fbihvlada.gov.ba/bs/15-zakon-o-izmjenama-i-dopunama-zakona-o-izvrsnom-postupku")],
        "also": [FBIH_19_25],
    },
    "brcko-civil": {
        "jurisdiction": "brcko",
        "slug": "zakon-o-parnicnom-postupku-brcko-distrikta-bosne-i-hercegovine",
        "title": "Zakon o parničnom postupku Brčko distrikta Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 28/18, 6/21",
        "url": BRCKO + "Zakon%20o%20parnic--nom%20postupku%20Brc--ko%20Distrikta%20BiH/000%2028-18%20Zakon%20o%20parnic--nom%20"
               "postupku%20Brc--ko%20distrikta%20Bosne%20i%20Hercegovine.pdf",
        "first": "DIO PRVI",
        "last": "Ovaj zakon stupa na snagu",
        "titles_at": "below",
        "amendments": [amendment("6/21", BRCKO + "Zakon%20o%20parnic--nom%20postupku%20Brc--ko%20Distrikta%20BiH/04B6-21%20Zakon%20o%20"
                                 "dopuni%20Zakona%20o%20parnic--nom%20postupku.pdf")],
    },
    "brcko-enforcement": {
        "jurisdiction": "brcko",
        "slug": "zakon-o-izvrsnom-postupku-brcko-distrikta-bosne-i-hercegovine",
        "title": "Zakon o izvršnom postupku Brčko distrikta Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 29/26",
        "url": BRCKO + "Zakon%20o%20izvrs--nom%20postupku%20Brc--ko%20Distrikta%20BiH/004B29-26%20Zakon%20o%20izvrs--nom%20postupku%20"
               "Brc--ko%20distrikta%20BiH%20-%20prec--is--c-eni%20tekst.pdf",
        "first": "D i o p r v i",
        "last": "Zakon o izvršnom postupku Brčko distrikta Bosne i Hercegovine stupio je",
        "titles_at": "below",
        "line_fixes": [("XVI I -", "XVII -"), ("obezbjeđenja, 13)\"zemljoradnik\"", "obezbjeđenja,\n13) \"zemljoradnik\""),
                       ("ovlaštenjima, 20)„izvršilac", "ovlaštenjima,\n20) „izvršilac"), ("(2 ) Predmet izvršenja", "(2) Predmet izvršenja")],
        "untitled": ("čl. 75",),
        "text": ("( Član ukinut",),
        "repealed": {"čl. 75": {
            "by": "Odluka Ustavnog suda BiH U-24/25 (Službeni glasnik BiH 39/26), 6. 6. 2026",
            "footnote": "Član ukinut Odlukom Ustavnog suda BiH, broj:U-24/25 i prestao je važiti 6. 6. 2026. godine, tj. narednog dana "
                        "od dana objave odluke Ustavnog suda u „Službenom glasniku Bosne i Hercegovine“ broj 39/26."}},
        "consolidated": True,
        "consolidation": {
            "status": "official", "by": "Legislative Commission of the Assembly of Brčko District",
            "by_bs": "Zakonodavna komisija Skupštine Brčko distrikta BiH",
            "evidence": "official consolidated text ('prečišćeni tekst') established by the Legislative Commission of the Assembly of "
                        "Brčko District on 8. 9. 2026"},
        "amendments": [],
    },
    "rs-civil": rs_civil_procedure.ACT,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--base", action="store_true", help="build without the amendments, to read the first text")
    parser.add_argument("--titles", action="store_true", help="print the titles read, one article per line, and stop")
    args = parser.parse_args()
    for key in [args.only] if args.only else ACTS:
        act = {"read": read, "fix": set_titles, **ACTS[key], "notes": NOTES[key]}
        if args.base:
            act["amendments"] = []
        if args.titles:
            act["read"](act, args.offline)
            for article, titles in act["titles"].items():
                print(article, "|", " | ".join(f"{k}: {v}" for k, v in titles.items()))
            continue
        procurement.build_act(act, args.offline)
        if act.get("finish"):
            act["finish"](act)
        if act.get("consolidation"):   # build_act does not write it
            path = procurement.folder(act) / "meta.json"
            meta = {}
            for name, value in json.loads(path.read_text(encoding="utf8")).items():
                meta[name] = value
                if name == "consolidated":
                    meta["consolidation"] = act["consolidation"]
            path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
