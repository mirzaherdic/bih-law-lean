#!/usr/bin/env python3
"""Ingests the bylaws of Kanton Sarajevo under its social protection law and the law on pay in its institutions (MH-3298).

  python3 scripts/corpus/ks_social_protection_bylaws.py [--offline] [--only KEY …] [--dump]

Fifteen acts from the gazette pages the Ministry for Labour, Social Policy, Displaced Persons and Refugees posts
(https://mrsri.ks.gov.ba/propisi), with their amending acts applied by amend.py from amendments/. What each act is, its
issues and its notes are in ks_social_protection_bylaws.json.

Many files have no text (scans, or letters drawn as outlines), so the text of every issue is kept in
transcribed/ks-social-protection/<key>-<issue>.txt, from "Član 1." to the last article, one line per paragraph or list
item. "# " marks a section title that looks like a list item, "+ " a line that stays in the paragraph before it. Where the file
has a whole text layer ("layer": true), every line is checked against it, letter by letter without spaces and
hyphens ("misread": what the layer itself has wrong). The other issues were typed from the page and have no second reading.
--offline uses the files in each act's raw/ folder; --dump prints the articles before the amendments.
Sources: corpus/sources/canton-sarajevo--social-protection.md.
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
import usk_education as usk  # noqa: E402
import yu_font  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-sarajevo"
READ = "2027-01-02"
SITE = "https://mrsri.ks.gov.ba/sites/mrsri.ks.gov.ba/files/"
TEXTS = HERE / "transcribed" / "ks-social-protection"
LETTERS = str.maketrans("ĉĈţŢĊĎñ", "čČžŽđđđ")
YU_MARKS = re.compile(r"[`{|}~^]")
CAPITALS = str.maketrans("[]@\\", "ŠĆŽĐ")
RUNNING = re.compile(r"S ?L ?U ?[ŽŢ@] ?B ?E ?N ?E ? ?N ?O ?V|KANTONA SARAJEVO Broj \d|^Broj \d+ [–-] Strana|^Godina X|ISSN|^Četvrtak, ")
STAYS = re.compile(r"^(- |[a-j]\) |\d+\. |\+ )")   # a list item or a marked line: part of the paragraph before it
JOINT = "\x1f"


def layer(raw: bytes) -> str:
    """The letters of the file's text layer, without spaces, hyphens and running headers."""
    out = []
    for _, _, lines in pdf_text.page_lines(raw):
        for line in lines:
            text = line.text
            if YU_MARKS.search(text):
                text = yu_font.decode(text).replace("ILJ", "IQ")
            text = text.translate(LETTERS).translate(CAPITALS).strip()
            if not RUNNING.search(text):
                out.append(text)
    return squash("\n".join(out))


def squash(text: str) -> str:
    return re.sub(r"[\s|•–-]", "", text)


def transcription(key: str, issue: str, source: dict, folder: Path, offline: bool) -> list[str]:
    """The lines of one issue, checked against the file's text layer where it has one."""
    raw = usk.fetch(SITE + source["path"], folder / "raw" / f"{issue.replace('/', '-')}.pdf", offline)
    if hashlib.sha256(raw).hexdigest() != source["sha256"]:
        raise SystemExit(f"{key} {issue}: the file is not the one read on {READ}")
    lines = (TEXTS / f"{key}-{issue.replace('/', '-')}.txt").read_text(encoding="utf8").splitlines()
    if source["layer"]:
        letters = layer(raw)
        for wrong, right in source.get("misread", ()):
            letters = letters.replace(squash(wrong), squash(right))
        missing = [line for line in lines if squash(re.sub(r"^[#+] ", "", line)) not in letters]
        if missing:
            raise SystemExit(f"{key} {issue}: not in the text layer:\n" + "\n".join(missing))
    return lines


def base_articles(lines: list[str]) -> list[dict]:
    joined: list[str] = []
    for line in lines:
        if STAYS.match(line) and joined:
            joined[-1] += JOINT + line.removeprefix("+ ")
        else:
            joined.append(line.removeprefix("# "))
    articles = split_articles(joined, line_paragraphs=True)
    titles = {a.get(k) for a in articles for k in ("part", "section")} - {None}
    kept = "".join("".join([a.get("heading", ""), *a["paragraphs"]]) for a in articles)
    given = "".join(line for line in joined if not re.match(r"^Član \d+\.$", line) and not any(line in t for t in titles))
    if squash(kept.replace(JOINT, "")) != squash(given.replace(JOINT, "")):
        raise SystemExit("words lost between the text and the articles")
    for a in articles:
        a["paragraphs"] = [p.replace(JOINT, "\n") for p in a["paragraphs"]]
    return articles


def build(key: str, act: dict, offline: bool, dump: bool) -> None:
    folder = ROOT / "corpus" / JURISDICTION / act["slug"]
    texts = {s: transcription(key, s, f, folder, offline) for s, f in act["files"].items()}
    articles = base_articles(texts[act["base"]])
    if dump:
        for a in articles:
            print(f"== {a['article']} | {a.get('part', '')} | {a.get('section', '')} | {a.get('heading', '')}")
            print(*(f"[{i}] {p}" for i, p in enumerate(a["paragraphs"], 1)), sep="\n")
        return
    log = []
    if len(texts) > 1:
        edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{act['slug']}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, {s: " ".join(" ".join(t).split()) for s, t in texts.items()})
        log = amend.apply(articles, edits)
    if check_sequence(articles) or count_articles(articles) != act["expected"]:
        raise SystemExit(f"{act['slug']}: {count_articles(articles)} articles, {check_sequence(articles)}")
    typed = [s for s, f in act["files"].items() if not f["layer"]]
    meta = {
        "title": act["title"], "jurisdiction": JURISDICTION, "rank": act.get("rank", "bylaw"),
        "gazette": f"Službene novine Kantona Sarajevo {', '.join(act['files'])}",
        "published": {"issue": act["base"], "date": act["published"],
                      "source": "the gazette page and the act list of the issue (scripts/corpus/gazette_toc.py --gazette ks)"},
        "source_urls": [SITE + f["path"] for f in act["files"].values()],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "notes": act["notes"] + [
            *([f"Typed from the page image, without a text layer to check it against: {', '.join(typed)}."] if typed else []),
            "Extracted by scripts/corpus/ks_social_protection_bylaws.py; enacting clause, title, running headers and signature left out.",
            *(["Edits applied: " + "; ".join(log) + "."] if log else []),
            f"Read {READ}. SHA-256: " + "; ".join(f"{s} {f['sha256']}" for s, f in act["files"].items()) + "."],
    }
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({k: previous[k] for k in ("norms_partial", "validity") if k in previous})
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    print(f"{act['slug']}: {meta['articles']} articles, {len(log)} edits")


def main() -> int:
    acts = json.loads((HERE / "ks_social_protection_bylaws.json").read_text(encoding="utf8"))
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=acts, nargs="+")
    parser.add_argument("--dump", action="store_true")
    args = parser.parse_args()
    for key in args.only or acts:
        build(key, acts[key], args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
