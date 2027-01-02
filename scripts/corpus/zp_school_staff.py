#!/usr/bin/env python3
"""Ingests the rulebooks on school staff of Županija Posavska (MH-3198) from Narodne novine Županije Posavske.

  python3 scripts/corpus/zp_school_staff.py [--only SLUG] [--dump [NUMBER]]

  * qualifications of primary teachers, 18/22 (consolidated text), with eight later acts applied;
  * qualifications of secondary teachers, 19/22 (consolidated text), with 9/23, 11/24, 9/25 and 10/26 applied;
  * assessment and promotion, 16/22, with 4/24 applied (1/26 replaces forms only), and its scoring lists, Prilog 1 to 6
    (zp_assessment_lists.py, MH-3558);
  * internship and professional exam, 2/05, with 3/07, 2/10, 6/16, 7/17 and 3/23 applied;
  * norm of direct work in secondary schools, 7/99, with 2/06 applied;
  * pedagogical supervision, 5/99, as published.

Edit lists: scripts/corpus/amendments/canton-posavski-<slug>.json. Source as in zp_education.py. 5/99, 7/99, 2/05, 2/06 and
3/07 are Word 97 files (one line per Word paragraph); the others are PDFs with a text layer, of which only the act's
pages are read. Lines are joined by their indent: an item, a numbered paragraph or a first-line indent opens a line of
its own, everything else continues the line above. The other forms printed after the acts are not read.
"""
import argparse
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
import zp_assessment_lists as lists  # noqa: E402
import zp_civil_service as zps  # noqa: E402
import zp_education as zp  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402
from zp_school_staff_acts import ACTS, ASSESSMENT, FIXES, ISSUES  # noqa: E402
from zp_school_staff_notes import NOTES  # noqa: E402

ARTICLE = re.compile(r"^Članak (\d+|l)\.?$")   # 7/99 prints 'Članak l.' for čl. 1, 2/05 'Članak 42'
DIVISION = re.compile(r"^[IVX]+\. +[A-ZČĆŽŠĐ]{3}")
CAPS = re.compile(r"^[A-ZČĆŽŠĐ ]+$")
PARAGRAPH = re.compile(r"^\(\d+\) ")
ITEM = re.compile(r"^(?:-|[a-z]\) |\d+\. )")
DASH = re.compile("^[–\uf0b7\u2212•]\\s+|^-(?=[a-zčćžšđ])")   # list dashes of the Symbol font (read as '–') and minus signs, written '- '
SIGNATURE = re.compile(r"^Bosna i Hercegovina(?: Federacija|$)")
RUNNING = re.compile(r"^(?:Stranica \| \d+|Broj \d+ .*NARODNE NOVINE)")   # running heads left when few pages are read
INDENT = 30.0        # a first line stands 35 points right of the column, a hanging line 18 or 36
FIRST = (35.0, 35.8)  # the first-line indent itself, as opposed to a hanging line at 36.0
COLUMNS = (42.6, 315.4)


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
        raise SystemExit(f"{path}: not the file read in MH-3198")
    return raw


def doc_lines(raw: bytes) -> list[str]:
    lines = []
    for label, text in doc_text.doc_paragraphs(raw, pairs=True):
        text = " ".join(text.split())
        if label == "-":
            text = text.removeprefix("-")      # 7/99, čl. 12: a dash typed after the list's own
        lines.append(f"{label} {text}" if label else text)
    return [line for line in lines if line]


def pdf_lines(raw: bytes, titles: list[str]) -> tuple[list[str], list[str]]:
    """The text of the pages, joined by indent."""
    pages, _ = zp.translated(pdf_text.page_lines(raw, skip_white=True), zp.WRONG)
    out: list[str] = []
    hyphens: list[str] = []
    hanging = False        # the open line is a list item whose further lines hang right of the column
    number = 0
    for lines in pdf_text.drop_running(pages, zp.PROTECT):
        for line in lines:
            text = " ".join(line.text.split())
            if RUNNING.match(text):
                continue
            dash = DASH.match(text)
            if dash:
                text = "- " + text[dash.end():]
            offset = line.x0 - max((c for c in COLUMNS if c <= line.x0 + 3), default=COLUMNS[0])
            item = ITEM.match(text)
            if item and re.match(r"\d", text):
                n = int(text.split(".")[0])
                item = n == number + 1 or n == 1      # '31. kolovoza', '60 godina' open no item
                number = n if item else number
            if ARTICLE.match(text):
                number = 0
            open_title = out and out[-1].startswith("(") and ")" not in out[-1]
            new = not open_title and (ARTICLE.match(text) or item or text in titles or DIVISION.match(text) or SIGNATURE.match(text)
                   or (PARAGRAPH.match(text) and offset < 3) or text.startswith(("Moduli: ", "Modul: "))
                   or (text.startswith("(") and offset > 40) or (offset > INDENT and not hanging)
                   or FIRST[0] < offset < FIRST[1]
                   or not out or ARTICLE.match(out[-1]) or (out[-1].endswith(")") and out[-1].startswith("(") and not PARAGRAPH.match(out[-1]))
                   or (hanging and offset < 3))
            if new:
                out.append(text)
                hanging = bool(dash) and offset > 10
            else:
                out[-1] = zp.join(out[-1], text, hyphens)
    return out, hyphens


def act_lines(slug: str, number: str) -> tuple[list[str], list[str]]:
    """The lines of the act (base or amending) in its issue, from under its title to the signature block."""
    raw, source = read_issue(slug, number), ACTS[slug]["issues"][number]
    titles, hyphens = source["titles"], []
    if ISSUES[number]["file"].endswith(".doc"):
        lines = doc_lines(raw)
    else:
        lines, hyphens = pdf_lines(zps.pages_of(raw, *source["pages"]), titles)
    starts = [i for i in range(len(lines)) if lines[i:i + len(titles)] == titles]
    if len(starts) != 1:
        raise SystemExit(f"{number}: the act's title found {len(starts)} times")
    start = starts[0] + len(titles)
    end = next((i for i in range(start, len(lines)) if SIGNATURE.match(lines[i]) or lines[i].startswith(source.get("end", "\0"))), None)
    if end is None:
        raise SystemExit(f"{number}: no signature block")
    body = lines[start:end]
    if number in ("5/99", "7/99"):   # these files type 'đ' as '/'; neither act prints a slash between letters
        body = [re.sub(r"(?<=[^\W\d_])/(?=[^\W\d_])", "đ", line) for line in body]
    body = fixed((slug, number), body)
    text = "\n".join(body)
    return body, sorted({h for h in hyphens if h in text})


def fixed(key, lines: list[str]) -> list[str]:
    """("join", a): the line starting with a continues the line above (a list dash the file puts before it is dropped).
    ("split", a, b): 'a b' is two lines.
    ("respace", a, b): the line a is b, whose letters are the same.
    ("rows", first, last, rows): the lines of a table, one cell each, written as rows; the words stay the same."""
    for kind, a, *rest in FIXES.get(key, []):
        if kind == "join":
            i, = [i for i, line in enumerate(lines) if line.startswith(a)]
            lines[i - 1:i + 1] = [f"{lines[i - 1]} {lines[i].removeprefix('- ')}"]
        elif kind == "respace":
            if a.replace(" ", "") != rest[0].replace(" ", ""):
                raise SystemExit(f"respace {a!r}: more than whitespace differs")
            lines[lines.index(a)] = rest[0]
        elif kind == "split":
            i, = [i for i, line in enumerate(lines) if f"{a} {rest[0]}" in line]
            k = lines[i].index(f"{a} {rest[0]}") + len(a)
            lines[i:i + 1] = [lines[i][:k], lines[i][k + 1:]]
        else:
            i, j, rows = lines.index(a), lines.index(rest[0]), rest[1]
            words = sorted(w for line in lines[i:j] for w in line.split())
            if words != sorted(w for row in rows for w in row.replace(" | ", " ").split()):
                raise SystemExit(f"{key}: the rows of the table at {a!r} do not hold its words")
            lines[i:j] = ["\t" + row for row in rows]
    return lines


def split_act(slug: str, lines: list[str]) -> list[dict]:
    numbered = ACTS[slug].get("numbered")
    articles: list[dict] = []
    part, open_title = "", False
    for line in lines:
        if m := ARTICLE.match(line):
            articles.append({"article": f"čl. {1 if m[1] == 'l' else m[1]}", **({"part": part} if part else {}), "paragraphs": []})
            open_title = False
            continue
        if DIVISION.match(line):
            part, open_title = line, True
            continue
        if open_title and CAPS.match(line):
            part += " " + line
            continue
        if open_title:
            raise SystemExit(f"{line[:80]!r}: text under a division title")
        article = articles[-1]
        paragraphs = article["paragraphs"]
        if numbered and not paragraphs and "heading" not in article and re.match(r"^\(.*\)$", line):
            del article["paragraphs"]
            article["heading"] = line
            article["paragraphs"] = paragraphs
        elif paragraphs and (line.startswith("\t") or ITEM.match(line) or line.startswith(tuple(ACTS[slug].get("sublines", ["\0"])))):
            paragraphs[-1] += "\n" + line.strip()
        elif not paragraphs or not numbered or PARAGRAPH.match(line):
            paragraphs.append(line)
        else:
            raise SystemExit(f"{article['article']}: a line of no known shape: {line[:80]!r}")
    return articles


def build(slug: str, dump: str | None) -> None:
    act = ACTS[slug]
    folder = ROOT / "corpus" / zp.JURISDICTION / slug
    first, *amending = act["issues"]
    if dump and dump != "base":
        if dump in act["issues"]:
            print("\n".join(act_lines(slug, dump)[0]))
        return
    lines, hyphens = act_lines(slug, first)
    articles = split_act(slug, lines)
    if dump:
        for a in articles:
            print("##", a["article"], a.get("part", ""), a.get("heading", ""))
            for n, p in enumerate(a["paragraphs"], 1):
                print(f"[{n}] {p}")
        return
    if check_sequence(articles) or count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles; {check_sequence(articles)[:5]}")
    log: list[str] = []
    if amending:
        edits = json.loads((HERE / "amendments" / f"{zp.JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, {n: " ".join(" ".join(act_lines(slug, n)[0]).split()) for n in amending})
        log = amend.apply(articles, edits)
    if slug == ASSESSMENT:
        annexes, divided = lists.entries(lambda number: read_issue(slug, number))
        articles += annexes
        hyphens = sorted({*hyphens, *(f"{a}-{b}".strip("()") for a, b in divided)})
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
        **({} if act.get("numbered") else {"paragraphs_by_position": True}),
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
