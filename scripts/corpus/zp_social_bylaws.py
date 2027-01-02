#!/usr/bin/env python3
"""Ingests the bylaws of Županija Posavska on families with children, veterans and social protection (MH-3277).

  python3 scripts/corpus/zp_social_bylaws.py [--only SLUG] [--dump [NUMBER]]

The acts, their issues and pages: zp_social_bylaws_acts.py; notes of the meta.json: zp_social_bylaws_notes.py; edit lists of
the amending acts: scripts/corpus/amendments/canton-posavski-<slug>.json. Source as in zp_education.py. The issues of 2004 to
2009 are Word 97 files (one line per Word paragraph), the others PDFs with a text layer, of which only the act's pages are
read. PDF lines are joined: a printed number, letter or dash, a first-line indent and a title open a line of their own,
everything else continues the line above. The forms printed after the acts are not read.
"""
import argparse
import collections
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import doc_text  # noqa: E402
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
import zp_civil_service as zps  # noqa: E402
import zp_education as zp  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402
from zp_social_bylaws_acts import ACTS, FIXES, ISSUES  # noqa: E402
from zp_social_bylaws_notes import NOTES  # noqa: E402

ARTICLE = re.compile(r"^Član(?:ak|ka)? ?(\d+[a-z]?) ?\.?$|^([IVX]+)\.?$")   # 'Članak8.', 'Član 4 .', 'Članka 13.'; the points of a decision
LETTERED = re.compile(r"^Odjeljak [A-Z]\. ")     # a title under a division: 'Odjeljak A. Doplatak za djecu'
REFERENCE = re.compile(r"(?:točk[aei]|stav(?:ak|ka|ku)?|član(?:ak|ka|ku)?)$")   # '… iz stavka' / '(1) ovoga članka'
DIVISION = re.compile(r"^[IVX]+ ?(?:[.–-]|\. ?-)? *[–-]? *[A-ZČĆŽŠĐ]{3}")
CAPS = re.compile(r"^[A-ZČĆŽŠĐ ,-]+$")
PARAGRAPH = {"(": re.compile(r"^\((\d+)\) "), ")": re.compile(r"^(\d+)\) ")}
ITEM = re.compile(r"^(?:- |[a-zčćžšđ]\) |\d+[.)] )")
DASH = re.compile("^(?:[–\uf0b7\u2212•]\\s*|-\\s*(?=[^\\d\\s-]))")
SIGNATURE = re.compile(r"^Bosna i Hercegovina$", re.I)
RUNNING = re.compile(r"^(?:Stranica \| \d+|Broj \d+ .*NARODNE NOVINE)")
HEADS = ("pravi", "odluk")      # how the line above a title starts
GUTTER = 300.0
INDENT = 24.0        # a first-line indent is 35 points, a hanging line at most 21


def read_issue(slug: str, number: str) -> bytes:
    issue = ISSUES[number]
    path = ROOT / "corpus" / zp.JURISDICTION / slug / "raw" / issue["file"]
    if not path.exists():
        import proton_drive
        share = proton_drive.Share(zp.SHARE)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(share.download(share.find(issue["folder"].split("/") + [issue["name"]])))
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != issue["sha256"]:
        raise SystemExit(f"{path}: not the file the act was read from")
    return raw


def spaced(text: str) -> str:
    """One space after a paragraph number and a list mark ('(1)Za', 'a)pomoć', a dash of the Symbol font); 'm²'."""
    text = " ".join(text.split()).replace("\ue0002\ue001", "²")     # pdf_text marks raised characters
    if dash := DASH.match(text):
        return "- " + text[dash.end():]
    return re.sub(r"^(\(\d+\)|\d+\)|[a-zčćžšđ]\))(?=[^\s.,;)])", r"\1 ", text)


def squeezed(text: str) -> str:
    return "".join(text.split()).casefold()


def cut(lines: list, text_of, act: dict, number: str) -> list:
    """The lines between the act's title and its signature."""
    title = act["title"] if number == next(iter(act["issues"])) else act["issues"][number]["title"]
    want = squeezed(title.split(" ", 1)[1])
    for i in range(len(lines)):
        have, j = "", i
        while j < len(lines) and len(have) < len(want):
            have += squeezed(text_of(lines[j]))
            j += 1
        if have == want and squeezed(text_of(lines[i - 1]))[:5] in HEADS:
            end = act.get("end") if number == next(iter(act["issues"])) else None
            for k in range(j, len(lines)):
                if SIGNATURE.match(text_of(lines[k])) or (end and text_of(lines[k]).startswith(end)):
                    return lines[j:k]
            raise SystemExit(f"{number}: no signature block")
    raise SystemExit(f"{number}: the title is not found: {title}")


def doc_lines(raw: bytes) -> list[str]:
    return [line for label, text in doc_text.doc_paragraphs(raw, pairs=True)
            if (line := " ".join((f"{label} {text}" if label else text).split()))]


def pdf_lines(raw: bytes, act: dict, number: str) -> tuple[list[str], list[str]]:
    pages, _ = zp.translated(pdf_text.page_lines(raw, skip_white=True), zp.WRONG)
    lines = []          # (offset from the column's edge, text)
    for page in pdf_text.drop_running(pages, zp.PROTECT):
        edge = {}
        for right in (False, True):
            starts = collections.Counter(round(line.x0) for line in page if (line.x0 >= GUTTER) == right)
            edge[right] = min((x for x in starts if starts[x] >= 3), default=min(starts, default=0))
        for line in page:
            text = " ".join(line.text.split())
            if text and not RUNNING.match(text):
                lines.append((line.x0 - edge[line.x0 >= GUTTER], text))
    out: list[str] = []
    hyphens: list[str] = []
    count = 0
    closed = True         # the line above is a title
    hanging = 0.0         # where the open paragraph's further lines stand
    opened = 0
    sections = act.get("sections", [])
    numbers = 0           # the last paragraph number of the article
    base = number == next(iter(act["issues"]))
    for offset, text in cut(lines, lambda line: line[1], act, number):
        text = spaced(text)
        item = ITEM.match(text)
        if item and text[0].isdigit():
            n = int(re.match(r"\d+", text)[0])
            item = n == count + 1 or n == 1        # '31. kolovoza' opens no item
            count = n if item else count
        refers = bool(out) and bool(REFERENCE.search(out[-1]))
        item = item and not refers
        paragraph = PARAGRAPH["("].match(text)
        if paragraph and base:       # '(6) mjeseci', '(1) ovoga članka' at the start of a line open no paragraph
            paragraph = int(paragraph[1]) == numbers + 1 and not refers
            numbers += bool(paragraph)
        title_open = bool(out) and out[-1].startswith("(") and ")" not in out[-1]
        heading = bool(re.match(r"^\((?!\d+\))[^()]*$|^\((?!\d+\)).*\)$", text)) and bool(out) and bool(ARTICLE.match(out[-1]))
        division = bool(DIVISION.match(text) or LETTERED.match(text)) or any(title.startswith(text) for title in sections)
        title_goes_on = bool(out) and any(title.startswith(f"{out[-1]} {text}") for title in sections)
        if ARTICLE.match(text):
            count = numbers = 0
        goes_on = title_goes_on or opened and bool(CAPS.match(text)) and bool(DIVISION.match(out[-1]))     # a division title of several lines
        new = not title_open and not goes_on and (ARTICLE.match(text) or item or paragraph or heading or division
                                                  or closed or (offset > INDENT and offset > hanging + 8))
        if new:
            out.append(text)
            hanging, opened = 99.0 if item else 0.0, 1
        else:
            out[-1] = zp.join(out[-1], text, hyphens)
            hanging, opened = offset, opened + 1
        closed = bool(ARTICLE.match(out[-1])) or out[-1] in sections or ((heading or title_open) and out[-1].endswith(")"))
        if heading or title_open:
            hanging = 0.0
    return out, hyphens


def act_lines(slug: str, number: str) -> tuple[list[str], list[str]]:
    raw, act = read_issue(slug, number), ACTS[slug]
    hyphens: list[str] = []
    if ISSUES[number]["file"].endswith(".doc"):
        lines = [spaced(line) for line in cut(doc_lines(raw), str, act, number)]
    else:
        lines, hyphens = pdf_lines(zps.pages_of(raw, *act["issues"][number]["pages"]), act, number)
    lines = fixed((slug, number), lines)
    text = "\n".join(lines)
    return lines, sorted({h for h in hyphens if h in text})


def fixed(key, lines: list[str]) -> list[str]:
    """("join", a): the line starting with a continues the line above (a list dash before it is dropped). ("split", a, b): 'a b' is two lines.
    ("rows", first, last, rows): the lines of a table, from first up to last, written as rows; the words stay the same."""
    for kind, a, *rest in FIXES.get(key, []):
        if kind == "join":
            i, = [i for i, line in enumerate(lines) if line.startswith(a)]
            lines[i - 1:i + 1] = [f"{lines[i - 1]} {lines[i].removeprefix('- ')}"]
        elif kind == "split":
            i, = [i for i, line in enumerate(lines) if f"{a} {rest[0]}" in line]
            k = lines[i].index(f"{a} {rest[0]}") + len(a)
            lines[i:i + 1] = [lines[i][:k], lines[i][k + 1:]]
        else:
            i, = [i for i, line in enumerate(lines) if line.startswith(a)]
            j, = [j for j, line in enumerate(lines) if line.startswith(rest[0])]
            words = sorted(w for line in lines[i:j] for w in line.split())
            if words != sorted(w for row in rest[1] for w in row.replace(" | ", " ").split()):
                raise SystemExit(f"{key}: the rows of the table at {a!r} do not hold its words: {words}")
            lines[i:j] = ["\t" + row for row in rest[1]]
    return lines


def split_act(slug: str, lines: list[str]) -> list[dict]:
    act = ACTS[slug]
    paragraph = PARAGRAPH[act["numbered"]]
    articles: list[dict] = []
    titles = {"part": "", "section": ""}
    for line in lines:
        if m := ARTICLE.match(line):
            articles.append({"article": f"čl. {m[1] or m[2]}", **{k: v for k, v in titles.items() if v}, "paragraphs": []})
            continue
        if line in act.get("sections", []) or LETTERED.match(line):
            if articles and not articles[-1]["paragraphs"]:       # printed under 'Članak 5.'
                articles[-1] = {"article": articles[-1]["article"], "part": titles["part"], "section": line, "paragraphs": []}
            titles["section"] = line
            continue
        if DIVISION.match(line):
            titles = {"part": line, "section": ""}
            continue
        if not articles:
            raise SystemExit(f"{slug}: text before the first article: {line[:80]!r}")
        article = articles[-1]
        paragraphs = article["paragraphs"]
        if not paragraphs and "heading" not in article and re.match(r"^\((?!\d+\)).*\)$", line):
            del article["paragraphs"]
            article.update(heading=line, paragraphs=paragraphs)
        elif paragraph.match(line) or not paragraphs:
            paragraphs.append(line)
        elif line.startswith("\t") or ITEM.match(line) or any(map(paragraph.match, paragraphs)):
            paragraphs[-1] += "\n" + line.strip()
        else:
            paragraphs.append(line)
    return articles


def build(slug: str, dump: str | None) -> None:
    act = ACTS[slug]
    folder = ROOT / "corpus" / zp.JURISDICTION / slug
    first, *amending = act["issues"]
    if dump and dump != "base":
        if dump in act["issues"]:
            print(f"#### {slug}")
            print("\n".join(act_lines(slug, dump)[0]))
        return
    lines, hyphens = act_lines(slug, first)
    articles = split_act(slug, lines)
    if dump:
        print(f"#### {slug}: {count_articles(articles)} {check_sequence(articles)} {hyphens}")
        for a in articles:
            print("##", a["article"], a.get("part", ""), "/", a.get("section", ""), "/", a.get("heading", ""))
            for n, p in enumerate(a["paragraphs"], 1):
                print(f"[{n}] {p}")
        return
    if check_sequence(articles) or count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles; {check_sequence(articles)[:5]}")
    articles += act.get("annexes", [])
    numbered = any(PARAGRAPH[act["numbered"]].match(p) for a in articles for p in a["paragraphs"])
    log: list[str] = []
    if amending:
        edits = json.loads((HERE / "amendments" / f"{zp.JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, {n: " ".join(" ".join(act_lines(slug, n)[0]).split()) for n in amending})
        log = amend.apply(articles, edits)
    issue = ISSUES[first]
    meta = {
        "title": act["title"],
        "jurisdiction": zp.JURISDICTION,
        "rank": "bylaw",
        "gazette": f"{zp.GAZETTE_NAME} " + ", ".join(act["issues"]),
        "source_urls": [zp.SHARE, zp.SITE],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        **({} if numbered else {"paragraphs_by_position": True}),
        **({"repealed": act["repealed"]} if "repealed" in act else {}),
        "published": {"issue": first, "date": issue["date"], "source": f"the issue's masthead ('{issue['masthead']}')"},
        "source_files": {n: {k: ISSUES[n][k] for k in ("folder", "name", "sha256")} for n in act["issues"]},
        "notes": NOTES[slug] + ([f"Hyphens at line ends were kept (compounds): {', '.join(hyphens)}."] if hyphens else [])
        + ([f"Edits applied: {len(log)}."] if log else []),
    }
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--dump", nargs="?", const="base", help="print the base act, or the act in issue NUMBER; write nothing")
    args = parser.parse_args()
    for slug in ACTS:
        if args.only in (None, slug):
            build(slug, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
