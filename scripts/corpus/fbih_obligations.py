#!/usr/bin/env python3
"""Ingests the FBiH law on obligations (Zakon o obligacionim odnosima; čl. 1-453 MH-1994, čl. 454-1109 MH-2009).

  python3 scripts/corpus/fbih_obligations.py [--offline] [--compare FILE.pdf]

The law is the SFRJ law of 1978 (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89), taken over by Službeni list RBiH 2/92 and
amended in the Federation by 29/03 and 42/11. No public body of BiH was found that publishes its text. The base is the
copy of the Serbian Government's Anti-Corruption Council: the same SFRJ law in its ekavian edition, but with the later
SRJ 31/93, which never applied in BiH. LEFT_OUT lists the articles whose text in that copy is not the text in force in
the Federation (31/93 or the RBiH acts reworded them); they are not ingested, and meta.json 'excerpt' names them.

--compare prints, article by article, the words in which the ingested text differs from an unofficial consolidated text
of the FBiH law (ekavian and ijekavian forms levelled); the check that found LEFT_OUT. Python 3 standard library.
"""
import argparse
import datetime as dt
import difflib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
from fbih_obligations_notes import EXCERPT_NOTE, NOTES  # noqa: E402

LAST = 1109
LEFT_OUT = [[1, 15], [17, 22], [49, 49], [51, 51], [55, 55], [75, 75], [80, 80], [84, 84], [95, 95], [97, 98], [103, 104],
            [118, 120], [140, 140], [142, 144], [155, 155], [170, 171], [174, 174], [180, 180], [184, 184], [210, 210],
            [220, 220], [233, 233], [277, 277], [289, 289], [319, 319], [371, 371], [395, 396], [399, 399], [452, 452],
            [454, 455], [540, 540],
            [542, 542], [551, 552], [557, 557], [690, 690], [713, 713], [724, 724], [728, 728], [864, 864], [897, 897],
            [967, 967], [983, 983], [1088, 1088], [1099, 1105], [1107, 1107]]
# titles of divisions that 31/93 reworded or may have: the number alone is kept
TITLE_LEFT_OUT = {"Deo prvi - OPŠTI DEO": "Deo prvi", "Odsek 5 Prodaja sa zadržavanjem prava svojine": "Odsek 5"}
WAYBACK = "http://web.archive.org/web/20041127212452id_/http://fbihvlada.gov.ba:80/bosanski/zakoni/2003/zakoni/25bos.htm"
ACT = {
    "slug": "zakon-o-obligacionim-odnosima", "title": "Zakon o obligacionim odnosima", "jurisdiction": "fbih",
    "gazette": "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; "
               "Službene novine Federacije BiH 29/03, 42/11",
    "url": "http://www.antikorupcija-savet.gov.rs/Storage/Global/Documents/zakoni_pdf/Zakon%20o%20obligacionim%20odnosima.pdf",
    "reader": "fbih_register",
    "amendments": [
        {"act": "29/03", "file": "29-03.html", "url": WAYBACK},
        {"act": "42/11", "file": "42-11.pdf", "url": "https://parlamentfbih.gov.ba/dom_naroda/bos/parlament/propisi/usvojeni_p/"
                                                     "Zakon%20o%20izmjeni%20Zakona%20o%20obligacionim%20odnosima.pdf"}],
}
GLYPHS = str.maketrans("ĈĉĊŢţ", "ČčđŽž")   # the PDF's fonts map these letters wrongly; it has no capital Đ
ARTICLE = re.compile(r"Član (\d+)\*?$")
RANGE = re.compile(r"Čl\. (\d+)-(\d+)$")
LEVELS = [re.compile(r"Deo \w+$"), re.compile(r"Glava [IVXL]+$"), re.compile(r"Odeljak \d+$"), re.compile(r"Odsek \d+ \S")]
SECTION = re.compile(r"[IVX]+ [A-ZČĆŠŽĐ]")
SUBSECTION = re.compile(r"\d\. [A-ZČĆŠŽĐ]")   # "1. Kapara", under "IX Kapara i odustanica"
TITLE_WITH_STOP = {"Vraćanje i naknada u slučaju poništenja ugovora ograničeno poslovno sposobnog lica.",   # čl. 114
                   "Rokovi u slučaju opravke, zamene i sl."}   # čl. 483
USJ = "(Prestao da važi na osnovu odluke USJ)"


def left_out(number: int) -> bool:
    return any(lo <= number <= hi for lo, hi in LEFT_OUT)


def split(lines: list[str]) -> list[dict]:
    """The articles 1-LAST with their divisions; a line that fits no rule of the layout stops the build."""
    lines = lines[lines.index("Deo prvi"):]
    # what follows čl. 1109: the final articles of SFRJ 39/85 and SRJ 31/93
    lines = lines[:next(n for n, line in enumerate(lines) if line.startswith("Samostalni članovi"))]
    articles: list[dict] = []
    levels, section, heading = [""] * 4, "", ""
    current: list[str] | None = None
    i = 0
    while i < len(lines):
        line = lines[i]
        i += 1
        found, several = ARTICLE.match(line), RANGE.match(line)
        level = next((n for n, pattern in enumerate(LEVELS) if pattern.match(line)), None)
        if found or several:
            numbers = [int(found[1])] if found else list(range(int(several[1]), int(several[2]) + 1))
            for number in numbers:
                current = []
                part = " / ".join(filter(None, levels))
                article = {"article": f"čl. {number}", "part": part, "section": section, "heading": heading}
                articles.append({k: v for k, v in article.items() if v} | {"paragraphs": current})
            heading = ""
        elif level is not None:
            if level < 3:   # the title is printed on the next line
                line += " - " + lines[i]
                i += 1
                while lines[i].isupper():   # a long title runs on
                    line += " " + lines[i]
                    i += 1
            levels[level:] = [line] + [""] * (3 - level)
            section, current = "", None
        elif SECTION.match(line):
            section, current = line, None
        elif SUBSECTION.match(line):
            section, current = section.split(" / ")[0] + " / " + line, None
        elif current is not None and (not current or re.match(r"\(\d+\) ", line)):
            current.append(line)
        elif current is not None and re.match(r"(\d+\)|-) ", line):
            current[-1] += "\n" + line
        elif not heading and (line in TITLE_WITH_STOP or re.match(r"[A-ZČĆŠŽĐ].*[^.;:,]$", line)):
            heading, current = line, None
        else:
            raise SystemExit(f"after {articles[-1]['article']}: unexpected line {line!r}")
    numbers = [int(a["article"][4:]) for a in articles]
    if numbers != list(range(1, LAST + 1)):
        raise SystemExit("irregular article sequence")
    return articles


def words(paragraphs: list[str]) -> list[str]:
    text = re.sub(r"\(\d+\)", " ", " ".join(paragraphs).lower())
    for old, new in [("ije", "e"), ("je", "e"), ("eo", "io"), ("pravnosna", "pravosna")]:
        text = text.replace(old, new)
    return re.findall(r"\w+", text)


def compare(articles: list[dict], path: Path) -> None:
    other: dict[str, list[str]] = {}
    current: list[str] = []
    for line in labour_bylaws.text_lines(ACT, path.read_bytes()):
        found = re.match(r"Član (\d+)$", line)
        if found:
            current = other.setdefault("čl. " + found[1], [])
        else:
            current.append(line)
    for a in articles:
        ours, theirs = words(a["paragraphs"]), words(other.get(a["article"], []))
        for op, i, j, k, m in difflib.SequenceMatcher(None, ours, theirs, autojunk=False).get_opcodes():
            if op != "equal" and i < len(ours):   # what follows our last word is the next article's title
                print(f"{a['article']}: {' '.join(ours[i:j])!r} / {' '.join(theirs[k:m])!r}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the originals in raw/ instead of downloading")
    parser.add_argument("--compare", type=Path, metavar="FILE.pdf", help="print the differences from this consolidated text")
    args = parser.parse_args()
    lines = [line.translate(GLYPHS) for line in labour_bylaws.text_lines(ACT, labour_bylaws.source(ACT, args.offline))]
    articles = [a for a in split(lines) if not left_out(int(a["article"][4:]))]
    for a in articles:
        for title, number in TITLE_LEFT_OUT.items():
            a["part"] = a["part"].replace(title, number, 1)
    usj = next(a for a in articles if a["article"] == "čl. 24")
    if usj["paragraphs"] != [USJ]:
        raise SystemExit("čl. 24 is not printed as expected")
    usj["paragraphs"] = []
    log = labour_bylaws.apply_amendments(ACT, articles, args.offline, procurement.reader(ACT))
    folder = labour_bylaws.folder(ACT)
    old = json.loads((folder / "meta.json").read_text(encoding="utf8")) if (folder / "meta.json").exists() else {}
    meta = {
        "title": ACT["title"], "jurisdiction": "fbih", "rank": "law", "gazette": ACT["gazette"],
        "source_urls": [ACT["url"]] + [a["url"] for a in ACT["amendments"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": len(articles),
        "notes": NOTES + ["Edits (amend.py, scripts/corpus/amendments/fbih-zakon-o-obligacionim-odnosima.json; the inserted text was "
                          "found in the amending act): " + "; ".join(log) + "."],
        "excerpt": {"chapters": list(dict.fromkeys(a["part"] for a in articles)), "left_out": LEFT_OUT, "note": EXCERPT_NOTE},
        "repealed": {"čl. 24": {"by": "Odluka Ustavnog suda Jugoslavije, Službeni list SFRJ 45/89", "footnote": USJ}},
    } | {k: old[k] for k in ("norms_partial", "validity") if k in old}
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"corpus/fbih/{ACT['slug']}: {len(articles)} articles")
    if args.compare:
        compare(articles, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
