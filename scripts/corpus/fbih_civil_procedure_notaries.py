#!/usr/bin/env python3
"""Ingests the FBiH Zakon o parničnom postupku (53/03) with 73/05, 19/06 and 98/15 applied, and the FBiH Zakon o notarima
(45/02) with the provisions the Constitutional Court of FBiH found unconstitutional (U-15/10, 30/16) removed (MH-1981).

  python3 scripts/corpus/fbih_civil_procedure_notaries.py [--only civil-procedure|notaries] [--offline]

The base text of the civil procedure law is the copy on the site of the Attorney's Office of Kanton Sarajevo (the register's PDF
prints c for č and ć, d for đ); the other texts are the Government of FBiH's old register of laws, read in the Internet Archive's
copies, since the site answered automated requests with a waiting page. The build is procurement.py's (build_act). Python 3
standard library only (and the vendored pypdf).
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
from fbih_civil_procedure_notaries_notes import CIVIL_PROCEDURE, NOTARIES  # noqa: E402

ATTORNEY = "https://pb.ks.gov.ba/sites/pb.ks.gov.ba/files/2025-03/"
REGISTER = "www.fbihvlada.gov.ba/bosanski/zakoni/"
ARCHIVE = "https://web.archive.org/web/{}id_/http://" + REGISTER


def amendment(issue: str, stamp: str, page: str) -> dict:
    return {"act": issue, "file": issue.replace("/", "-") + ".html", "url": ARCHIVE.format(stamp) + page}


HEADING = re.compile(r"Član (\d+)\.$")
SECTION, LETTERED = re.compile(r"\d{1,2}\. "), re.compile(r"[a-h]\) ")
PART = re.compile(r"Dio \w+$")
BOOK = re.compile(r"[AB]\. ")   # "A. POSTUPAK PRED PRVOSTEPENIM SUDOM"
CHAPTER = re.compile(r"[IVX]+ - ")


def take_titles(lines: list[str]) -> tuple[list[str], dict[str, dict]]:
    """Takes the titles printed above the articles out of the lines (the splitter knows neither the parts with "A." and "B."
    between "Dio" and the chapters nor the sub-titles without a number); returns the lines and each article's titles."""
    out: list[str] = []
    titles: dict[str, dict] = {}
    part = book = chapter = section = lettered = ""
    for line in lines:
        found = HEADING.match(line)
        if not found:
            out.append(line)
            continue
        above: list[str] = []
        while out and not HEADING.match(out[-1]) and not re.search(r"[.;:,]$", out[-1]) and not out[-1].startswith("("):
            above.insert(0, out.pop())
        heading = ""
        k = 0
        while k < len(above):
            title = above[k]
            if PART.match(title):
                part, book, chapter, section, lettered = f"{title} {above[k + 1]}", "", "", "", ""
                if CHAPTER.match(above[k + 1]):   # "Dio treći" has no title of its own
                    part = title
                else:
                    k += 1
            elif BOOK.match(title):
                book, chapter, section, lettered = title, "", "", ""
            elif CHAPTER.match(title):
                chapter, section, lettered = title, "", ""
            elif SECTION.match(title):
                section, lettered = title, ""
            elif LETTERED.match(title):
                lettered = title
            else:
                heading = f"{heading} {title}".strip()
            k += 1
        entry = {"part": " / ".join(filter(None, [part, book, chapter]))}
        if section:
            entry["section"] = " / ".join(filter(None, [section, lettered]))
        if heading:
            entry["heading"] = heading
        titles["čl. " + found.group(1)] = entry
        out.append(line)
    return out, titles


def read_civil_procedure(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    broken = [m for line in lines for m in re.findall(r"\w*[a-zčćžšđ]- [a-zčćžšđ]\w*", line)]
    lines = [re.sub(r"(?<=[a-zčćžšđ])- (?=[a-zčćžšđ])", "", line) for line in lines]
    lines = [re.sub(r"^(\d\.)(?=[A-ZČĆŽŠĐ])", r"\1 ", line) for line in lines]   # "1.Opće odredbe", "1.Revizija"
    for k in range(len(lines) - 1, 0, -1):   # a page line that ends in "čl." and goes on with the number
        if re.search(r"\b(čl|st|tač|br)\.$", lines[k - 1]) and lines[k][:1].isdigit():
            lines[k - 1:k + 1] = [lines[k - 1] + " " + lines[k]]
    lines, act["titles"] = take_titles(lines[lines.index(act["start"]):])
    lines.insert(0, act["start"])   # cut() looks for it; the splitter leaves it out as the act's own title
    return lines, [f"Words the copy breaks with a hyphen and a space inside a line joined ({len(broken)}×): " + "; ".join(broken) + "."]


def set_titles(act: dict, articles: list[dict]) -> list[str]:
    for k, article in enumerate(articles):
        if set(article) - {"article", "part", "paragraphs"}:
            raise SystemExit(f"{article['article']}: the splitter read a title: {article}")
        articles[k] = {"article": article["article"], **act["titles"][article["article"]], "paragraphs": article["paragraphs"]}
    return []


def read_notaries(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    return fbih_register.text_lines(labour_bylaws.source(act, offline)), []


# The operative words as the Court quotes them in its judgment U-22/16 (32/19); its own page of U-15/10 was not found.
COURT = "30/16 (Ustavni sud FBiH U-15/10)"
COURT_WORDS = ("članak 6. stavak 1., u dijelu koji glasi: “kao i osoba koja ispunjava pretpostavke iz stavka 2. ovoga "
               "članka“ i stavak 2. istog članka, te čl. 27. i 73. Zakona o notarima („Službene novine Federacije BiH“, "
               "broj: 45/02), nisu sukladni s Ustavom Federacije Bosne i Hercegovine")

ACTS = {
    "civil-procedure": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-parnicnom-postupku",
        "title": "Zakon o parničnom postupku",
        "gazette": "Službene novine Federacije BiH 53/03, 73/05, 19/06, 98/15",
        "url": ATTORNEY + "zakon-o-parnicnom-postupku-53-03.pdf",
        "published": {"issue": "53/03", "date": "2003-10-28",
                      "source": "act list of Službene novine FBiH 53/03 on sluzbenilist.ba (gazette_toc.py, MH-1981)"},
        "reader": "fbih_register",
        "read": read_civil_procedure,
        "start": "Dio prvi",
        "fix": set_titles,
        "amendments": [amendment("73/05", "20230128141959", "2005/zakoni/44bos.htm"),
                       amendment("19/06", "20230321010225", "2006/zakoni/15bos.htm"),
                       amendment("98/15", "20200119190817", "2015/zakoni/26.html")],
        "repealed": {"čl. 183": {"by": "98/15 čl. 30", "footnote": "Član 183. se briše."},
                     "čl. 344": {"by": "98/15 čl. 81", "footnote": "Iza člana 343. naziv odjeljka 2.: \"Dostava putem "
                                 "pošte\" i član 344. se brišu."}},
        "notes": CIVIL_PROCEDURE,
    },
    "notaries": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-notarima",
        "title": "Zakon o notarima",
        "gazette": "Službene novine Federacije BiH 45/02, 30/16 (presuda Ustavnog suda FBiH)",
        "url": ARCHIVE.format("20191229050758") + "2002/zakoni/49_bos.htm",
        "published": {"issue": "45/02", "date": "2002-09-20",
                      "source": "act list of Službene novine FBiH 45/02 on sluzbenilist.ba (gazette_toc.py, MH-1981)"},
        "reader": "fbih_register",
        "read": read_notaries,
        "start": "I – OSNOVNE ODREDBE",
        "end_line": "Predsjedavajući",
        "layout": {"line_paragraphs": True, "title_below": True, "list_item": re.compile(r"(\d{1,2}\.|-) ")},
        "amendments": [],
        "court_edits": True,   # only the Constitutional Court's judgment U-15/10 changed the text
        "repealed": {article: {"by": COURT, "footnote": COURT_WORDS} for article in ("čl. 27", "čl. 73")},
        "notes": NOTARIES,
    },
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    args = parser.parse_args()
    for key in [args.only] if args.only else ACTS:
        act = ACTS[key]
        procurement.build_act(act, args.offline)
        if key == "notaries":
            path = procurement.folder(act) / "meta.json"
            meta = json.loads(path.read_text(encoding="utf8"))
            meta["paragraphs_by_position"] = True
            path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
