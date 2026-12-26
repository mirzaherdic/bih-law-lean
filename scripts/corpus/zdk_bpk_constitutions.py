#!/usr/bin/env python3
"""Ingests the constitutions of Zeničko-dobojski kanton and Bosansko-podrinjski kanton Goražde (MH-2312):

  python3 scripts/corpus/zdk_bpk_constitutions.py [zdk|bpk] [--offline] [--dump]

  * zdk: the text of 7/96 on the Assembly's site, with Amendments I to LXI and the corrigendum (1/96, 10/00, 8/04, 10/04) applied by
         amend.py. The site runs the paragraphs of an article together; `breaks` says where each later one begins.
  * bpk: the consolidated text of 8/98 with Amendments XIX to XLVIII (5/03, 8/04). The two files the canton published have no č, ć, đ and
         slips of character recognition: scripts/corpus/transcribed/ holds them put right, and the recipe checks that the transcription
         differs from the PDF only in those three letters and in the corrections READINGS lists.

Every line an edit writes as a whole stands in the transcribed amendments. The files are tied to their SHA-256 (the site's page, which
changes around the text, to that of its text). Notes: zdk_bpk_constitutions_notes.py. --offline uses the files in raw/. Python 3 standard
library.
"""
import argparse
import datetime as dt
import hashlib
import html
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
from fetch_act import check_sequence, count_articles  # noqa: E402
from hnk_government_constitution import transcription  # noqa: E402
from k10_zp_constitutions import check_paragraphs, squash  # noqa: E402
from usk_education import fetch  # noqa: E402
from zdk_bpk_constitutions_notes import ACTS, READINGS  # noqa: E402

HEAD = re.compile(r"Član (\d+)\.")
ITEM = re.compile(r"(?:[a-z]|lj|nj)\) |- ")
FOLD = str.maketrans("čćđČĆĐÐ", "ccdCCDD")


def read_file(folder: Path, name: str, spec: dict, offline: bool) -> bytes:
    path = folder / "raw" / name
    raw = fetch(spec["url"], path, offline or path.exists())
    if name.endswith(".html"):
        found = hashlib.sha256("\n".join(page_text(raw)).encode("utf8")).hexdigest()
    else:
        found = hashlib.sha256(raw).hexdigest()
    if found != spec["sha256"]:
        raise SystemExit(f"{name} is not the file read (SHA-256 {found})")
    return raw


def page_text(raw: bytes) -> list[str]:
    """The lines of the Constitution on the site's page: from the preamble to the number of the act."""
    text = raw.decode("utf8")
    text = " ".join(text[text.index('itemprop="articleBody"'):].split())
    text = re.sub(r"(?i)<br ?/?>|</(?:p|div|li|h\d|tr)>", "\n", text[text.index(">") + 1:])
    lines = [" ".join(t.split()) for t in html.unescape(re.sub(r"<[^>]+>", "", text)).split("\n") if t.strip()]
    return lines[:lines.index("Broj 40/95")]


def check_transcription(name: str, raw: bytes, start: str, end: str | None) -> None:
    """The transcription is the PDF's text, but for č, ć, đ and the corrections in READINGS."""
    lines = [line.text for _, _, page in pdf_text.page_lines(raw) for line in page if line.y != 813 and line.y != 21]
    text = " ".join(" ".join(lines).split()).translate(FOLD)
    text = text[text.index(start):]
    text = text[:text.index(end)] if end else text
    for old, new, *count in READINGS[name]:
        if text.count(old) != (count[0] if count else 1):
            raise SystemExit(f"{name}: {old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    theirs = squash(re.sub(r"\bIj", "lj", text))              # a capital I read for a small l
    ours = squash("".join(t for t in transcription(name) if t[0] != "#").translate(FOLD))
    if theirs != ours:
        at = next((i for i, (a, b) in enumerate(zip(theirs, ours)) if a != b), min(len(theirs), len(ours)))
        raise SystemExit(f"{name}: {theirs[max(at - 40, 0):at + 40]!r} in the PDF, {ours[max(at - 40, 0):at + 40]!r} here")


def split(lines: list[str], act: dict) -> list[dict]:
    """The articles; `titles` gives each printed title its level: division, power (a part of it) or section."""
    articles: list[dict] = []
    division = power = section = ""
    seen, open_heading = set(), False
    for t in lines:
        if m := HEAD.fullmatch(t):
            part = f"{division} / {power}" if power else division
            articles.append({"article": f"čl. {m[1]}", "part": part} | ({"section": section} if section else {}) | {"paragraphs": []})
            open_heading = True
            continue
        if t in act["titles"]:
            seen.add(t)
            level = act["titles"][t]
            if level == "division":
                division, power, section = t, "", ""
            elif level == "power":
                power, section = t, ""
            else:
                section = t
        elif not articles:
            continue                                    # the preamble and the title
        elif act["headings"] and open_heading and len(t) < 90 and t[-1] not in ".:,;":
            articles[-1]["heading"] = t
        elif articles[-1]["paragraphs"] and ITEM.match(t):
            articles[-1]["paragraphs"][-1] += "\n" + t
        else:
            articles[-1]["paragraphs"].append(t)
        open_heading = False
    if missing := set(act["titles"]) - seen:
        raise SystemExit(f"titles not found: {missing}")
    return articles


def break_paragraphs(articles: list[dict], breaks: dict[str, list[str]]) -> None:
    """Splits paragraphs the site runs together, before each of the given openings."""
    for a in articles:
        for opening in breaks.get(a["article"], []):
            at = [i for i, p in enumerate(a["paragraphs"]) if re.search(rf"[.] ?{re.escape(opening)}", p)]
            if len(at) != 1 or a["paragraphs"][at[0]].count(opening) != 1:
                raise SystemExit(f"{a['article']}: {opening!r} found in {at}")
            before, after = a["paragraphs"][at[0]].split(opening)
            a["paragraphs"][at[0]:at[0] + 1] = [before.rstrip(), opening + after]


def base_articles(act: dict, raws: dict[str, bytes]) -> list[dict]:
    if "base_text" in act:
        lines = [re.sub(r"^([a-z]|nj)/ ", r"\1) ", t) for t in transcription(act["base_text"]) if t[0] != "#"]     # list items 'a/'
    else:
        lines = page_text(raws[act["base"]])
    for old, new in act.get("join", []):
        i = lines.index(old[0])
        if lines[i:i + len(old)] != old:
            raise SystemExit(f"{old} not found")
        lines[i:i + len(old)] = [new]
    articles = split(lines, act)
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, act["base_articles"] + 1)]:
        raise SystemExit(f"{len(articles)} articles in the first text")
    break_paragraphs(articles, act.get("breaks", {}))
    return [{"article": "preambula", "paragraphs": [lines[0]]}, *articles] if act.get("preamble") else articles


def build(act: dict, offline: bool, dump: bool) -> None:
    folder = ROOT / "corpus" / act["jurisdiction"] / act["slug"]
    raws = {name: read_file(folder, name, spec, offline) for name, spec in act["files"].items()}
    for name, spec in act["files"].items():
        if "transcribed" in spec:
            check_transcription(spec["transcribed"], raws[name], spec["start"], spec.get("end"))
    articles = base_articles(act, raws)
    law = "\n".join(t for t in transcription(act["amendments"]) if t[0] != "#")
    edits = json.loads((HERE / "amendments" / f"{act['jurisdiction']}-{act['slug']}.json").read_text(encoding="utf8"))
    ours = [e for e in edits if not e.get("text", "").startswith("(Stav ")]     # the marks for paragraphs read only in English
    if len(edits) - len(ours) != act["marks"]:
        raise SystemExit(f"{len(edits) - len(ours)} marks")
    check_edits(ours, law + "\n" + act.get("case_forms", ""))  # a case the amendment leaves to the reader ("u odgovarajućem padežu")
    check_paragraphs([e | {"text": re.sub(r"\n", " ", e.get("text", ""))} for e in ours], law)
    amend.apply(articles, edits)
    if problems := [p for p in check_sequence(articles) if not p.endswith("has no text")]:
        raise SystemExit(f"{problems}")
    empty = [a["article"] for a in articles if not a["paragraphs"]]
    if empty != list(act["repealed"]):
        raise SystemExit(f"articles without text {empty}, recorded {list(act['repealed'])}")
    if dump:
        for a in articles:
            print("\n".join([f"== {a['article']} [{a.get('part')} | {a.get('section')} | {a.get('heading')}]"]
                            + [f"¶ {p}" for p in a["paragraphs"]]))
        return
    meta = {"title": act["title"], "jurisdiction": act["jurisdiction"], "rank": "constitution", "gazette": act["gazette"],
            "source_urls": act["source_urls"], "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": False, "paragraphs_by_position": True, "articles": count_articles(articles), "notes": act["notes"],
            "repealed": act["repealed"]}
    order = ("article", "part", "section", "heading", "paragraphs")
    (folder / "articles.jsonl").write_text("".join(
        json.dumps({k: a[k] for k in order if a.get(k) or k == "paragraphs"}, ensure_ascii=False) + "\n" for a in articles),
        encoding="utf8")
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
