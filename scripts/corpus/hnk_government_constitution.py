#!/usr/bin/env python3
"""Ingests the Government law and the Constitution of Hercegovačko-neretvanski kanton (MH-1326):

  python3 scripts/corpus/hnk_government_constitution.py [government|constitution] [--offline] [--dump]

  * government:   Zakon o Vladi HNK, Službene novine HNK 3/07 (item 52) with 5/09 (item 184). Scans of the gazette pages
                  without a text layer, transcribed by eye (scripts/corpus/transcribed/) and tied to the files' SHA-256.
  * constitution: Ustav HNK, 2/98, with Amendments I to XVIII: the text layer of the Assembly's Bosnian file, which prints
                  the text of 1996 and after it the amendments.

The amendments are applied by amend.py from scripts/corpus/amendments/; every word an edit inserts must stand in the text of
the amending acts. Notes: hnk_government_constitution_notes.py. --offline uses the files in raw/. Python 3 standard library.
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
from hnk_government_constitution_notes import ACTS, JURISDICTION  # noqa: E402
from usk_education import fetch  # noqa: E402

HEAD = re.compile(r"Član (\d+)\.")
ITEM = re.compile(r"[a-z]\) |- ")
DIVISION = re.compile(r"[IVX]+\. [A-ZČĆĐŠŽ]{3}")
POWER = re.compile(r"(?:A\)|B\.|C\.) [A-ZČĆĐŠŽ]{4}")
SECTION = re.compile(r"\d\. (?:Opće odredbe$|Guverner i|[A-ZČĆĐŠŽ]{4})")


def transcription(name: str) -> list[str]:
    text = (HERE / "transcribed" / name).read_text(encoding="utf8")
    return [t for t in text.splitlines() if t and not t.startswith("===")]


def split(lines: list[str]) -> list[dict]:
    articles: list[dict] = []
    part = division = section = ""
    for t in lines:
        if m := HEAD.fullmatch(t):
            articles.append({"article": f"čl. {m[1]}"} | ({"part": part} if part else {})
                            | ({"section": section} if section else {}) | {"paragraphs": []})
        elif DIVISION.match(t):
            part, division, section = t, t, ""
        elif POWER.match(t):
            part, section = f"{division} / {t}", ""
        elif t == "SKUPŠTINA ŽUPANIJE":
            part += f" / {t}"
        elif SECTION.match(t):
            section = t
        elif not articles:
            continue                                    # the title
        elif ITEM.match(t) and articles[-1]["paragraphs"]:
            articles[-1]["paragraphs"][-1] += "\n" + t
        else:
            articles[-1]["paragraphs"].append(t)
    return articles


def build(act: dict, offline: bool, dump: bool) -> None:
    folder = ROOT / "corpus" / JURISDICTION / act["slug"]
    raws = []
    for name, url, sha in act["files"]:
        raws.append(fetch(url, folder / "raw" / name, offline))
        if hashlib.sha256(raws[-1]).hexdigest() != sha:
            raise SystemExit(f"{name} is not the file read (SHA-256)")
    if "text" in act:
        base, law = transcription(act["text"]), "\n".join(transcription(act["amending"]))
    else:
        lines = [" ".join(t.split()) for t in pdf_text.pdf_lines(raws[0], ARTICLE)]
        first, end = lines.index(act["first_line"]), lines.index(act["end"])
        base, law = lines[first:end], "\n".join(lines[end:])
    articles = split(base)
    if len(articles) != act["base_articles"]:
        raise SystemExit(f"{len(articles)} articles in the first text")
    edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{act['slug']}.json").read_text(encoding="utf8"))
    check_edits(edits, law)
    amend.apply(articles, edits)
    if problems := check_sequence(articles):
        raise SystemExit(f"{problems}")
    if dump:
        for a in articles:
            print("\n".join([f"== {a['article']} [{a.get('part')} | {a.get('section')}]"] + [f"¶ {p}" for p in a["paragraphs"]]))
        return
    meta = {"title": act["title"], "jurisdiction": JURISDICTION, "rank": act["rank"], "gazette": act["gazette"],
            "source_urls": [url for _, url, _ in act["files"]] + act.get("more_urls", []),
            "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"), "consolidated": False}
    if act.get("by_position"):
        meta["paragraphs_by_position"] = True
    meta |= {"articles": count_articles(articles), "notes": act["notes"], "published": act["published"]}
    old = folder / "meta.json"
    if old.exists() and (kept := json.loads(old.read_text(encoding="utf8")).get("validity")):
        meta["validity"] = kept                         # written by hand (corpus/README.md, "Validity dates")
    order = ("article", "part", "section", "heading", "paragraphs")
    (folder / "articles.jsonl").write_text("".join(
        json.dumps({k: a[k] for k in order if a.get(k)}, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{act['slug']}: {count_articles(articles)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("act", nargs="?", choices=sorted(ACTS), help="one act only")
    parser.add_argument("--offline", action="store_true", help="use the copies in raw/")
    parser.add_argument("--dump", action="store_true", help="print the articles")
    args = parser.parse_args()
    for name in [args.act] if args.act else list(ACTS):
        build(ACTS[name], args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
