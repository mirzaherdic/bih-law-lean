#!/usr/bin/env python3
"""Ingests the pedagogical standards and norms of Tuzlanski kanton (MH-3201) from Službene novine Tuzlanskog kantona: preschools
(8/19), primary schools (12/22), secondary schools (12/22), adult education (15/15) and higher education (8/15), each with its
later amendments applied.

  python3 scripts/corpus/tk_standards.py [--offline] [--only SLUG]

The acts, their issues, pages and notes are in tk_standards_acts.json. tk_standards_reader.py reads the pages (two columns, ruled
tables, superscripts, the fonts of 8/19 and 8/15), tk_standards_text.py makes paragraphs and articles of them. The edits are in
amendments/canton-tuzlanski-<slug>.json; every text an edit inserts is checked to be in the amending act. Every letter and digit
of the act's pages is checked to be in the articles. --offline uses the issues already in raw/.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import tk_education as tk  # noqa: E402
import tk_standards_reader as reader  # noqa: E402
import tk_standards_text as text  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402

READ = "2027-01-01"
DATA = json.loads((HERE / "tk_standards_acts.json").read_text(encoding="utf8"))
ISSUES, ACTS = DATA["issues"], DATA["acts"]


def items(number: str, pages: list[int], folder: Path, offline: bool) -> list:
    issue = ISSUES[number]
    raw = usk.fetch(tk.SITE + issue["file"], folder / "raw" / tk.raw_name(number), offline)
    if hashlib.sha256(raw).hexdigest() != issue["sha256"]:
        raise SystemExit(f"{number}: the file is not the one read on {READ}")
    return reader.read(raw, *pages, issue.get("kind", ""), 764 if int(number.split("/")[1]) < 20 else 780)


def amending_paragraphs(source: dict, folder: Path, offline: bool, hyphens: text.Hyphens) -> list[tuple[str, str]]:
    """Its paragraphs; `read_on_page`: [start as extracted, row as printed] for a table head set in turned letters."""
    found = text.paragraphs(text.act_items(items(source["issue"], source["pages"], folder, offline), source["start"], 1), hyphens)
    for start, row in source.get("read_on_page", []):
        hits = [i for i, p in enumerate(found) if p[0] == "row" and p[1].startswith(start)]
        if len(hits) != 1:
            raise SystemExit(f"{source['issue']}: {start!r} found {len(hits)} times")
        found[hits[0]] = ("row", row)
    return found


def amending_text(source: dict, folder: Path, offline: bool, hyphens: text.Hyphens) -> str:
    """The amending act as one line; an act whose page is transcribed from its image gives its text in the data."""
    if "text" in source:
        items(source["issue"], [source["pages"][0]] * 2, folder, offline)   # the file is fetched and its checksum compared
        return source["text"]
    return " ".join(" ".join(t for _, t in amending_paragraphs(source, folder, offline, hyphens)).split())


def letters(value: str) -> Counter:
    return Counter(re.sub(r"[\W_]", "", value))


def build(slug: str, act: dict, offline: bool) -> None:
    folder = ROOT / "corpus" / tk.JURISDICTION / slug
    hyphens = text.Hyphens(act["keep"], act["divided"])
    base = act["base"]
    read = items(base["issue"], base["pages"], folder, offline)
    own = text.act_items(read, base["start"], 1)
    paras = text.paragraphs(own, hyphens, act.get("breaks", ()), act.get("joins", ()))
    for part in act.get("transcribed", []):     # a page whose tables are drawn in overlapping copies, read on the page's image
        first = next(i for i, p in enumerate(paras) if p == ("article", part["from"]))
        last = next(i for i, p in enumerate(paras) if p == ("article", part["to"]))
        paras[first:last] = [tuple(p) for p in part["paragraphs"]]
    articles = text.articles(paras, base["part"])
    written = "".join(a["article"].removeprefix("čl. ") + a.get("heading", "") + "".join(a["paragraphs"]) for a in articles)
    written += "".join(sorted({t for a in articles for t in a.get("part", "").split(" / ")} - {base["part"]}))
    printed = "".join(re.sub(r"^(Члан|Član|Članak) ", "", t) if k == "article" else t for k, t in paras)
    if letters(written) != letters(printed):
        raise SystemExit(f"{slug}: letters lost {letters(printed) - letters(written)}, added {letters(written) - letters(printed)}")
    if check_sequence(articles) or count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, {check_sequence(articles)}")
    log = []
    edits = json.loads((HERE / "amendments" / f"{tk.JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
    usk.check_inserted(edits, {s["issue"]: amending_text(s, folder, offline, hyphens) for s in act["amendments"]})
    log = amend.apply(articles, edits)
    if "annex" in base:
        articles += text.annex(read, base["annex"][0], base["annex"][1], hyphens, base["annex"][2])
        for old, new in act.get("annex_fixes", []):     # a lowered figure the layout put at the end of its cell
            hits = [(a, i) for a in articles for i, p in enumerate(a["paragraphs"]) if old in p]
            if len(hits) != 1:
                raise SystemExit(f"{slug}: {old!r} found {len(hits)} times")
            article, i = hits[0]
            article["paragraphs"][i] = article["paragraphs"][i].replace(old, new)
    if hyphens.open:
        raise SystemExit(f"{slug}: hyphens to decide: {sorted(hyphens.open)}")
    issues = [base["issue"]] + [s["issue"] for s in act["amendments"]] + [s["issue"] for s in act.get("other", [])]
    urls = [tk.SITE + ISSUES[n]["file"] for n in issues]
    kept = sorted(w for w in hyphens.used if w not in hyphens.divided)
    meta = {
        "title": act["title"], "jurisdiction": tk.JURISDICTION, "rank": "bylaw",
        "gazette": f"{tk.GAZETTE_NAME} {', '.join([base['issue']] + [s['issue'] for s in act['amendments']])}",
        "published": {"issue": base["issue"], "date": ISSUES[base["issue"]]["date"], "source": f"the masthead of the issue, {urls[0]}"},
        "source_urls": urls,
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "notes": act["notes"] + DATA["notes"] + [
            f"Source: the whole issues of {tk.GAZETTE_NAME} on the Assembly's site (skupstinatk.gov.ba, 'Službene novine TK'): "
            + "; ".join(f"{n} of {ISSUES[n]['date']}, SHA-256 {ISSUES[n]['sha256']}" for n in issues) + f". Read {READ}. (MH-3201)",
            "Text as extracted (scripts/corpus/tk_standards.py): running headers dropped; the enacting clause and the title above čl. 1 "
            "and the signature left out; a table is written one paragraph line for each row, its cells joined by ' | '. Words divided at "
            "a line end, joined: " + (", ".join(sorted(w for w in hyphens.used if w in hyphens.divided)) or "none")
            + "; line-end hyphens kept as a compound's: " + (", ".join(kept) or "none") + ".",
            "Edits applied: " + "; ".join(log) + "."],
    }
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({key: previous[key] for key in ("consolidation", "norms_partial", "validity") if key in previous})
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
