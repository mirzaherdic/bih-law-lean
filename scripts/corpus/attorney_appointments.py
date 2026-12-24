#!/usr/bin/env python3
"""Ingests five acts on the attorney's offices and appointments (MH-1066), each its first text with its amendments applied:

  python3 scripts/corpus/attorney_appointments.py [--act fbih-attorney|appointments|constitution|incompatible|legal-aid]
                                                  [--offline] [--dump]

  * fbih-attorney: FBiH Zakon o Federalnom pravobranilaštvu - Federalnom pravobraniteljstvu, 2/95 with 12/98, 18/00, 61/06;
  * appointments:  ŽZH Zakon o ministarskim, vladinim i drugim imenovanjima, 21/12 with 17/20;
  * constitution:  Ustav Županije Zapadnohercegovačke, 1/96 with Amendments I to LII;
  * incompatible:  ŽZH Pravilnik o službama odnosno poslovima koji nisu spojivi sa službom pravobranitelja, 18/12;
  * legal-aid:     ŽZH Pravilnik o načinu i uvjetima pružanja pravne pomoći, 14/08 with 1/25.

Sources (files with their SHA-256, pages, amendment checks): corpus/sources/fbih.md and canton-zapadnohercegovacki.md, the
sections "(MH-1066)". pdf_text.py gives the lines of a PDF; the Federal Attorney's Office's files of 1995, 1998 and 2006 use
the YU code page (yu_font.py); the constitution is a web page, so the hash is that of its text from the title to the last
signature. FIXES (attorney_appointments_notes.py) are each met once. The edits are in scripts/corpus/amendments/; every
word an edit inserts must stand in the text of the amending acts.

No act but the appointments law numbers all its paragraphs, so they are cited by position. Python 3 standard library only.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
import yu_font  # noqa: E402
from attorney_appointments_notes import ACTS  # noqa: E402
from fetch_act import ARTICLE, USER_AGENT, check_sequence, count_articles, html_lines  # noqa: E402

RUNNING = re.compile(r"^(?:STRANICA \d+ ?-.*|.*STRANICA \d+ - BROJ ?\d+|ŽUPANIJE ZAPADNOHERCEGOVAČKE|(?:PONEDJELJAK|PETAK|SRIJEDA).*NARODNE NOVINE)$")
HEAD = re.compile(r"^(?:Članak|Član) ?(\d+)\.$")
ITEM = re.compile(r"^(?:[a-z]\) |\d\.\d\. |\d\. |- )")
DIVISION = re.compile(r"^(?:[IVX]+\.? (?:- )?[A-ZČĆĐŠŽ]{4}|1\. USPOSTAVA)")
SECTION = re.compile(r"^\d\. (?:Župan$|Vlada Ž|Opće odr|Općinsk|Djelokrug F|Ustrojstvo F)")


def fetch(source: dict, folder: Path, offline: bool) -> bytes:
    path = folder / "raw" / source["file"]
    if not (offline and path.exists()):
        req = urllib.request.Request(source["url"], headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(req, timeout=60) as r:
            data = r.read()
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
    return path.read_bytes()


def source_lines(source: dict, folder: Path, offline: bool) -> list[str]:
    data = fetch(source, folder, offline)
    if source["file"].endswith(".html"):
        lines = [" ".join(t.split()) for t in html_lines(data)]
        lines = [t for t in lines if t]
        first = lines.index(source["from"])
        last = max(i for i, t in enumerate(lines) if t.startswith(source["to"]))
        lines = lines[first:last + 1]
        data = "\n".join(lines).encode("utf8")
    else:
        lines = [" ".join(t.split()) for t in pdf_text.pdf_lines(data, ARTICLE)]
        if source.get("yu"):
            lines = [yu_font.decode(t).replace("‘", "ž") for t in lines]
    if (digest := hashlib.sha256(data).hexdigest()) != source["sha256"]:
        raise SystemExit(f"{source['file']}: SHA-256 {digest}, not {source['sha256']}: the file changed")
    return lines


def between(lines: list[str], first: str, end: str) -> list[str]:
    start = lines.index(first)
    return lines[start:next(i for i in range(start, len(lines)) if lines[i].startswith(end))]


def base_articles(act: dict, lines: list[str]) -> list[dict]:
    text = "\n" + "\n".join(t for t in between(lines, act["first_line"], act["end"]) if not RUNNING.match(t)) + "\n"
    for old, new in act["fixes"]:
        if text.count(old) != 1:
            raise SystemExit(f"fix met {text.count(old)} times: {old!r}")
        text = text.replace(old, new)
    articles: list[dict] = []
    part = division = section = ""
    for t in text.strip("\n").split("\n"):
        if m := HEAD.match(t):
            articles.append({"article": f"čl. {m.group(1)}"} | ({"part": part} if part else {})
                            | ({"section": section} if section else {}) | {"paragraphs": []})
        elif DIVISION.match(t):
            part = division = t
            section = ""
        elif re.match(r"^[A-C]\. [A-ZČĆĐŠŽ]", t):
            part, section = f"{division} / {t}", ""
        elif SECTION.match(t):
            section = t
        elif act.get("headings") and "heading" not in articles[-1]:
            articles[-1]["heading"] = t
        else:
            paragraphs = articles[-1]["paragraphs"]
            if paragraphs and ITEM.match(t):
                paragraphs[-1] += "\n" + t
            elif paragraphs and not act.get("web") and t[0] != "(" and (t[0].islower() or paragraphs[-1][-1] not in ".:;”“\""):
                paragraphs[-1] += " " + t       # a paragraph cut by the end of a column or page
            else:
                paragraphs.append(t)
    return articles


def words(text: str) -> set[str]:
    return set(re.findall(r"\w+", text))


def check_edits(edits: list[dict], law: str) -> None:
    """Every word an edit inserts is in the amending acts or in the words it replaces."""
    known = words(law)
    for e in edits:
        article = e.get("article") if isinstance(e.get("article"), dict) else {}
        new = [e.get("new", ""), e.get("text", ""), *e.get("paragraphs", []), *article.get("paragraphs", [])]
        if missing := words("\n".join(new)) - known - words(e.get("old", "")):
            raise SystemExit(f"{e['by']}: words not in the amending acts: {missing}")


def build(act: dict, offline: bool, dump: bool) -> None:
    folder = ROOT / "corpus" / act["jurisdiction"] / act["slug"]
    lines = [source_lines(s, folder, offline) for s in act["sources"]]
    articles = base_articles(act, lines[0])
    if len(articles) != act["base_articles"]:
        raise SystemExit(f"{len(articles)} articles in the first text")
    edits_file = HERE / "amendments" / f"{act['jurisdiction']}-{act['slug']}.json"
    if edits_file.exists():
        edits = json.loads(edits_file.read_text(encoding="utf8"))
        base = lines[0]
        later = base[next(i for i, t in enumerate(base) if t == act["amending_from"]):] if act.get("amending_from") else []
        law = "\n".join(later + [t for source in lines[1:] for t in source])
        for old, new in act.get("amending_fixes", []):
            if old not in law:
                raise SystemExit(f"amending fix not met: {old!r}")
            law = law.replace(old, new)
        check_edits(edits, law)
        amend.apply(articles, edits)
    repealed = act.get("repealed", {})
    numbered = list(articles)
    for gap, before in act.get("missing", {}).items():      # a number the gazette skips
        at = next(i for i, a in enumerate(numbered) if a["article"] == before)
        numbered.insert(at + 1, {"article": gap, "paragraphs": ["-"]})
    if problems := [p for p in check_sequence(numbered) if p not in {f"{a} has no text" for a in repealed}]:
        raise SystemExit(f"{problems}")
    if dump:
        for a in articles:
            print("\n".join([f"== {a['article']} [{a.get('part')} | {a.get('section')} | {a.get('heading')}]"]
                            + [f"¶ {p}" for p in a["paragraphs"]]))
        return
    meta = {"title": act["title"], "jurisdiction": act["jurisdiction"], "rank": act["rank"], "gazette": act["gazette"],
            "source_urls": [s["url"] for s in act["sources"]] + act.get("more_urls", []),
            "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": False, "paragraphs_by_position": True, "articles": count_articles(articles),
            "notes": act["notes"], "published": act["published"]}
    if repealed:
        meta["repealed"] = repealed
    order = ("article", "part", "section", "heading", "paragraphs")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps({k: a[k] for k in order if k in a}, ensure_ascii=False) + "\n")
    old = folder / "meta.json"
    if old.exists() and (kept := json.loads(old.read_text(encoding="utf8")).get("validity")):
        meta["validity"] = kept     # written by hand (corpus/README.md, "Validity dates")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{act['slug']}: {count_articles(articles)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--act", choices=sorted(ACTS), help="one act only")
    parser.add_argument("--offline", action="store_true", help="use the copies in raw/")
    parser.add_argument("--dump", action="store_true", help="print the articles")
    args = parser.parse_args()
    for name in [args.act] if args.act else list(ACTS):
        build(ACTS[name], args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
