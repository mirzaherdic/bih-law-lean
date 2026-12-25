#!/usr/bin/env python3
"""Ingests the Constitution of Kanton Sarajevo and its law on the Government (MH-2054):

  python3 scripts/corpus/ks_constitution_government.py [constitution|government] [--offline] [--dump]

  * constitution: Ustav Kantona Sarajevo, 1/96, with Amendments I to LVII. The words of 1996 and of Amendments XIX to XLII come from
                  the Assembly's retyped file (Unicode); Amendments I to XIII, XLIII to XLIX and L to LVII are read on gazette pages.
  * government:   Zakon o Vladi Kantona Sarajevo, the official consolidated text 36/14 with the correction 37/14, gazette pages.

The gazette pages are set in the Latin YU font (ks_internal_affairs.YU) with tight word gaps (SPACE_GAP). Amendments and the correction
are applied by amend.py from scripts/corpus/amendments/; every word an edit inserts must stand in the amending text. Notes:
ks_constitution_government_notes.py. --offline uses the files in raw/. Python 3 standard library.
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
import pdf_text  # noqa: E402
from attorney_appointments import check_edits  # noqa: E402
from fetch_act import ARTICLE, check_sequence, count_articles  # noqa: E402
from ks_constitution_government_notes import ACTS, JURISDICTION  # noqa: E402
from ks_internal_affairs import SPACE_GAP, YU, lines_of  # noqa: E402
from usk_education import fetch, joined_lines, translated  # noqa: E402

HEAD = re.compile(r"Član (\d+)\.")
ITEM = re.compile(r"[a-z]\) |- ")
DIVISION = re.compile(r"[IVX]+ ?- ?[A-ZČĆĐŠŽ]{3}")
POWER = re.compile(r"[A-D]\) [A-ZČĆĐŠŽ]{4}")
# Spaces the retyped file leaves out after a stop or sets before a comma ('zakone,druge', '1991.godine', 'imenuje , provodi');
# a citation ('IV.5.17a', 'IX.11.a.') has no two small letters at the place.
SPACING = ((re.compile(r" +([,;.])"), r"\1"), (re.compile(r"(?<=[a-zčćđšž]{2})([.,;:])(?=[^\W\d_])"), r"\1 "),
           (re.compile(r"(?<=\d\.)(?=[a-zčćđšž]{3})"), " "))


def tidy(text: str) -> str:
    for pattern, new in SPACING:
        text = pattern.sub(new, text)
    return " ".join(text.split())


def split(lines: list[str], headings_to: int) -> list[dict]:
    """Articles 1 to headings_to open with their title on a line of its own."""
    articles: list[dict] = []
    part = division = ""
    for t in lines:
        if m := HEAD.fullmatch(t):
            articles.append({"article": f"čl. {m[1]}", "part": part, "paragraphs": []})
        elif DIVISION.match(t):
            part = division = t
        elif POWER.match(t):
            part = f"{division} / {t}"
        elif int(articles[-1]["article"][4:]) <= headings_to and "heading" not in articles[-1]:
            articles[-1]["heading"] = t
        elif ITEM.match(t):
            articles[-1]["paragraphs"][-1] += "\n" + t
        else:
            articles[-1]["paragraphs"].append(t)
    return articles


def constitution(raws: dict[str, bytes], act: dict) -> tuple[list[dict], str]:
    lines = pdf_text.pdf_lines(raws["base"], ARTICLE)
    first, end = lines.index("I - OPĆE ODREDBE"), lines.index("+++++")
    base = [tidy(t) for t in lines[first:end]]
    for old, new in act["fixes"]:
        if sum(old in t for t in base) != 1:
            raise SystemExit(f"{old!r} not once in the text of 1996")
        base = [part for t in base for part in t.replace(old, new).split("\n")]
    base = [t.replace("‘", "ž") for t in base]
    # XLIII to XLIX: the pages of the Ministry's file in the YU font, after the retyped ones
    pages = [p for p in pdf_text.page_lines(raws["2013"], SPACE_GAP, skip_white=True) if any("~" in line.text for line in p[2])]
    law = lines[end:] + joined_lines(translated(pages, YU))[0] + lines_of(raws["1997"], YU)[0] + lines_of(raws["2017"], YU)[0]
    return split(base, 42), "\n".join(law)


def government(raws: dict[str, bytes], act: dict) -> tuple[list[dict], str]:
    lines, hyphens = lines_of(raws["base"], YU)
    if hyphens != act["hyphens"]:
        raise SystemExit(f"line-end hyphens: {hyphens}")
    first = lines.index("(Novi prečišćeni tekst)") + 1
    end = next(i for i in range(first, len(lines)) if lines[i].startswith("Na osnovu člana 16. Zakona"))
    base = lines[first:end]
    correction = lines.index("ISPRAVKU")
    text = "\n".join(base)
    for old, new in [(f"{a}-{b}", a + b) for a, b in hyphens] + act["fixes"]:
        if text.count(old) != 1:
            raise SystemExit(f"{old!r} not once in the law")
        text = text.replace(old, new)
    return split(text.split("\n"), 0), "\n".join(lines[correction:correction + 6])


def build(name: str, offline: bool, dump: bool) -> None:
    act = ACTS[name]
    folder = ROOT / "corpus" / JURISDICTION / act["slug"]
    raws = {}
    for key, file, url, sha in act["files"]:
        raws[key] = fetch(url, folder / "raw" / file, offline)
        if hashlib.sha256(raws[key]).hexdigest() != sha:
            raise SystemExit(f"{file} is not the file read (SHA-256)")
    articles, law = {"constitution": constitution, "government": government}[name](raws, act)
    if len(articles) != act["base_articles"]:
        raise SystemExit(f"{len(articles)} articles in the first text")
    edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{act['slug']}.json").read_text(encoding="utf8"))
    check_edits(edits, law + "\n" + "\n".join(act.get("inflected", [])))
    amend.apply(articles, edits)
    repealed = act.get("repealed", {})
    if problems := [p for p in check_sequence(articles) if p not in {f"{a} has no text" for a in repealed}]:
        raise SystemExit(f"{problems}")
    if dump:
        for a in articles:
            print("\n".join([f"== {a['article']} [{a['part']} | {a.get('section')} | {a.get('heading')}]"]
                            + [f"¶ {p}" for p in a["paragraphs"]]))
        return
    meta = {"title": act["title"], "jurisdiction": JURISDICTION, "rank": act["rank"], "gazette": act["gazette"],
            "source_urls": [f[2] for f in act["files"]],
            "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"), **act["meta"],
            "paragraphs_by_position": True, "articles": count_articles(articles), "notes": act["notes"],
            "published": act["published"]}
    if repealed:
        meta["repealed"] = repealed
    order = ("article", "part", "section", "heading", "paragraphs")
    (folder / "articles.jsonl").write_text("".join(
        json.dumps({k: a[k] for k in order if k in a}, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{act['slug']}: {count_articles(articles)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("act", nargs="?", choices=sorted(ACTS), help="one act only")
    parser.add_argument("--offline", action="store_true", help="use the copies in raw/")
    parser.add_argument("--dump", action="store_true", help="print the articles")
    args = parser.parse_args()
    for name in [args.act] if args.act else list(ACTS):
        build(name, args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
