#!/usr/bin/env python3
"""Ingests the recognition law and the acts on school staff, directors and school boards of Tuzlanski kanton (MH-3200) from
Službene novine Tuzlanskog kantona.

  python3 scripts/corpus/tk_school_staff.py [--offline] [--only SLUG]

  - laws: recognition of foreign school certificates and diplomas (11/11), pupils' and students' cooperatives (3/02);
  - staff: employment in public schools (17/17), the professional exam (15/18), assessment of non-teaching staff (16/18), of
    teachers and the higher titles (3/10), breaches of duty in secondary schools (9/14);
  - directors of primary and of secondary schools: criteria for appointment (11/14), early dismissal (2/21);
  - school boards of primary and of secondary schools (6/21).

Source: the whole issues on the Assembly's site (tk_school_staff_acts.json, "issues": file, SHA-256 of the file read, date of the
masthead); only the pages of each act are read (`pages`, 0-based first and end). An act runs from the line after its title
("start") to its signature ("on_title": the act's first words, where the layout step put them on the title's line; "open": a
heading printed above the title); forms (obrasci, prilozi) after the signature are left out. Each issue's text layer is read as its fonts
need ("read"): "cyrillic" and "latin" decode the YU fonts (tk_education.yu_pages), "drawn" keeps the glyphs that the text layer
calls white (the text of 2/21 and 6/21 would be dropped with them), "map" replaces wrong code points (3/10). The amending acts are
applied by amend.py from scripts/corpus/amendments/canton-tuzlanski-<slug>.json, and every word an edit inserts is checked to be
in the amending act. --offline uses the issues already in raw/.

The criteria for directors are divided into points I to X; their entries are `čl. I` to `čl. X` (corpus/README.md).
"""
import argparse
import datetime as dt
import hashlib
import io
import json
import re
import sys
import unicodedata
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import sbk_spatial as spatial  # noqa: E402  (some_pages)
import tk_education as tk  # noqa: E402
import usk_education as usk  # noqa: E402
import yu_font  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

READ = "2027-01-01"
# what the notes of an act name; a recipe that reuses this one sets its own (tk_health_insurance_bylaws.py)
RECIPE, ISSUE = "tk_school_staff.py", "MH-3200"
DATA = json.loads((HERE / "tk_school_staff_acts.json").read_text(encoding="utf8"))
ISSUES, ACTS = DATA["issues"], DATA["acts"]
END = re.compile(r"^(Б ?о ?с ?н ?а и|B ?o ?s ?n ?a i|БОСНА И|BOSNA I) ?[ХHхh]")
# the running header, whose height differs from issue to issue; no article's line in the top margin matches it
TOP = 760
RUNNING = re.compile(r"Broj \d+ ?[-–] ?Strana \d+|SLU.BENE NOVINE TUZLANSKOG KANTONA")
AGENT = "Mozilla/5.0 (X11; Linux x86_64) corpus-fetcher/1.0"


def url(number: str) -> str:
    """The issue's file on the Assembly's site, or the full address where the recipe gives one ("url")."""
    return ISSUES[number].get("url") or tk.SITE + ISSUES[number]["file"]


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    path = folder / "raw" / tk.raw_name(number)
    if not offline:
        request = urllib.request.Request(url(number), headers={"User-Agent": AGENT})
        with urllib.request.urlopen(request, timeout=300) as response:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(response.read())
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != ISSUES[number]["sha256"]:
        raise SystemExit(f"{number}: the file is not the one read on {READ}")
    return raw


def page_lines(number: str, raw: bytes, first: int, end: int) -> list:
    """pdf_text.page_lines of the pages first … end - 1, read as the issue's fonts need."""
    read = ISSUES[number].get("read", "")
    if not read:
        return spatial.some_pages(raw, first, end)
    pdf_text = usk.pdf_text
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    interpreter = (tk.GlyphReader(reader, None, False) if read == "glyph"   # fonts without letters (4/16, 1/17; MH-3401)
                   else pdf_text.PageReader(reader, None, read != "drawn"))
    pages = []
    for page in reader.pages[first:end]:
        pieces = interpreter.page(page)
        for piece in pieces:
            if read == "latin" and piece.font.split("+")[-1].startswith("SS"):
                piece.text = "".join(tk.LATIN_YU.get(c, c) for c in piece.text)
            elif read == "cyrillic" and any(name in piece.font for name in tk.CYRILLIC_YU_FONTS):
                piece.text = yu_font.decode_cyrillic(piece.text)
            elif read == "map":
                piece.text = "".join(ISSUES[number]["map"].get(c, c) for c in piece.text)
        pages.append((float(page.mediabox.bottom), float(page.mediabox.top), pdf_text.to_lines(pieces)))
    return pages


def act_lines(issue: dict, folder: Path, offline: bool) -> tuple[list[str], list[str], list[str]]:
    """The act's lines between its title and its signature, broken paragraphs rejoined; the breaks joined; the hyphens kept."""
    number = issue["number"]
    pages = [(bottom, top, [line for line in lines if not (line.y > TOP and RUNNING.search(tk.latin(line.text)))])
             for bottom, top, lines in page_lines(number, fetch(number, folder, offline), *issue["pages"])]
    lines, hyphens = usk.joined_lines(pages)
    lines, _, joined = usk.rejoin(lines, hyphens)
    lines = [unicodedata.normalize("NFC", line) for line in lines]
    for first, last in issue.get("cut", []):   # another act's lines that the layout step runs into this one (MH-3401)
        a = next(i for i, line in enumerate(lines) if first in line)
        b = next(i for i in range(a, len(lines)) if last in lines[i])
        lines[a:b + 1] = [f"{lines[a][:lines[a].index(first)].rstrip()} {lines[b][lines[b].index(last) + len(last):].lstrip()}"]
    start = next(i for i, line in enumerate(lines) if line.startswith(issue["start"]))
    if "signature" in issue:   # the signature stands on the last line of the act's text
        i = next(i for i in range(start, len(lines)) if issue["signature"] in lines[i])
        text_end, signature = lines[i].split(issue["signature"], 1)
        lines[i:i + 1] = [text_end.rstrip(), issue["signature"] + signature]
    over = re.compile(issue["end"]) if "end" in issue else END   # "end": a signature that END does not match, or a seal's text that it does
    end = next(i for i in range(start, len(lines)) if over.match(lines[i]))
    opening = [lines[start][lines[start].index(issue["on_title"]):]] if "on_title" in issue else issue.get("open", [])
    text = "\n".join(opening + lines[start + 1:end])
    text = re.sub(r"(?m)^([IVX]+)\.?$", r"Član \1.", text) if issue.get("points") else text
    for old, new in issue.get("fixes", []) + [[word, word.replace("-", "", 1)] for word in issue.get("divided", [])]:
        if text.count(old) != 1:
            raise SystemExit(f"{number}: {old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    if issue.get("lists"):   # '1.) … 2.) …' printed in one line
        text = re.sub(r" (?=\d\.\) )", "\n", text)

    def of_this_act(pair: str) -> bool:   # not a break in another act on the same pages
        before, after = re.fullmatch(r"['\"](.*)['\"] / ['\"](.*)['\"]", pair).groups()
        return f"{before} {after}" in text or before + after in text

    joined = [pair for pair in joined if of_this_act(pair)]
    return text.split("\n"), joined, sorted({f"{a}-{b}" for a, b in hyphens if f"{a}-{b}" in text})


def build(slug: str, act: dict, offline: bool, annexes=None) -> None:
    """`annexes`: a function (act, folder, offline) -> the entries put after the articles."""
    folder = ROOT / "corpus" / tk.JURISDICTION / slug
    first, *later = act["issues"]
    numbers = [issue["number"] for issue in act["issues"]]
    lines, joined, kept = act_lines(first, folder, offline)
    articles = usk.unmask(split_articles(usk.mask(lines), line_paragraphs=bool(act.get("paragraphs_by_position"))))
    tk.latin_ids(articles)
    for article in articles:   # "␤" in a fix: a line end that the splitter is not to read (a list whose items look like titles)
        article["paragraphs"] = [paragraph.replace("␤", "\n") for paragraph in article["paragraphs"]]
    if act.get("paragraphs_by_position"):   # numbered items that begin with a capital letter (3/02 čl. 19) belong to the paragraph before
        for article in articles:
            article["paragraphs"] = re.split(r"\n\n(?!\d+\. )", "\n\n".join(article["paragraphs"]))
            article["paragraphs"] = [paragraph.replace("\n\n", "\n") for paragraph in article["paragraphs"]]
    for article in articles:   # a Cyrillic first division after a Roman numeral without a stop is not read as a title
        if "first_part" in act and "part" not in article:
            article.update({"part": act["first_part"], "paragraphs": article.pop("paragraphs")})
    for article in articles:   # "starts": unnumbered paragraphs that follow another; "divisions": title -> [part, section or null] (MH-3401)
        for start in act.get("starts", []):
            article["paragraphs"] = [part for paragraph in article["paragraphs"] for part in re.split(rf"\n(?={start})", paragraph)]
        if article.get("part") in act.get("divisions", {}):
            part, section = act["divisions"][article["part"]]
            rest = {key: article.pop(key) for key in ("heading", "paragraphs") if key in article}
            article.update({"part": part, **({"section": section} if section else {}), **rest})
    if check_sequence(articles) or count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, {check_sequence(articles)}")
    written = re.sub(r"\s", "", json.dumps(articles, ensure_ascii=False).replace("\\n", "").replace('\\"', '"'))
    for line in lines:   # nothing lost by the splitter
        if line != act.get("first_part") and not re.fullmatch(r"(Član|Članak|Члан) (\d+|[IVX]+)\.?", line) and re.sub(r"[\s␤]", "", line) not in written:
            raise SystemExit(f"{slug}: line lost: {line!r}")
    log = []
    if later:
        edits = json.loads((HERE / "amendments" / f"{tk.JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, {i["number"]: " ".join(" ".join(act_lines(i, folder, offline)[0]).split()) for i in later})
        log = amend.apply(articles, edits)
    articles += annexes(act, folder, offline) if annexes else []
    urls = [url(n) for n in numbers]
    meta = {
        "title": act["title"], "jurisdiction": tk.JURISDICTION, "rank": act["rank"],
        "gazette": f"{tk.GAZETTE_NAME} {', '.join(numbers)}",
        "published": {"issue": numbers[0], "date": ISSUES[numbers[0]]["date"], "source": f"the masthead of the issue, {urls[0]}"},
        "source_urls": urls,
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "notes": act["notes"] + [
            act.get("source", f"Source: the whole issues of {tk.GAZETTE_NAME} on the Assembly's site (skupstinatk.gov.ba, 'Službene novine TK'): ")
            + "; ".join(f"{n} of {ISSUES[n]['date']}, SHA-256 {ISSUES[n]['sha256']}" for n in numbers) + f". Read {READ}. ({ISSUE})",
            f"Text as extracted (scripts/corpus/{RECIPE}): running headers dropped, the enacting clause and title above "
            "the articles, the signature and the forms after it left out. Words divided at a line end, joined: "
            + (", ".join(first.get("divided", [])) or "none") + "; line-end hyphens kept as a compound's: "
            + (", ".join(kept) or "none")
            + ". Lines rejoined where the layout step broke a paragraph: " + ("; ".join(joined) or "none") + ".",
        ] + (["Edits applied: " + "; ".join(log) + "."] if log else []),
    }
    for key in ("paragraphs_by_position", "repealed"):
        if key in act:
            meta[key] = act[key]
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({key: previous[key] for key in ("norms_partial", "validity") if key in previous})
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the issues in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted(ACTS), help="one act")
    args = parser.parse_args()
    for slug in ([args.only] if args.only else ACTS):
        build(slug, ACTS[slug], args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
