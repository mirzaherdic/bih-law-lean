#!/usr/bin/env python3
"""Ingests the bylaws of Kanton Sarajevo under its veterans' supplementary rights law (MH-3297).

  python3 scripts/corpus/ks_veterans_bylaws.py [--offline] [--only KEY …] [--dump]

Twelve decrees, rulebooks and instructions, each from the gazette pages the Ministry for Veterans posts
(https://mbp.ks.gov.ba/propisi), with their amending acts applied by amend.py from amendments/. What each act is, its
issues and its notes are in ks_veterans_bylaws.json. Every inserted text is checked to be in the amending act.

All files have a text layer. Fonts of some map č, Č, ž, Ž, đ to ĉ, Ĉ, ţ, Ţ, Ċ or Ď (LETTERS). tidy() joins the lines that
the extraction breaks inside a sentence (after "člana 3.", "br.", "u daljnjem tekstu:"); what it cannot tell is in each
act's "relines". --offline uses the files in each act's raw/ folder; --dump prints the articles before the amendments.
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
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-sarajevo"
READ = "2027-01-02"
MBP = "https://mbp.ks.gov.ba/sites/mbp.ks.gov.ba/files/"
LETTERS = ("ĉĈţŢĊĎ", "čČžŽđđ")
RUNNING = re.compile(r"^(S L U Ž B E N E N O V I N E|\w+, [\d. ]+ KANTONA SARAJEVO Broj \d+ - Strana \d+"
                     r"|Broj \d+ - Strana \d+ KANTONA SARAJEVO \w+, [\d. ]+)$")
# first halves of compounds that keep the hyphen printed at a line end; every other one is a word break
COMPOUNDS = {"šehida", "šehid", "borca", "boraca", "boračko", "dženaze", "info", "formalno", "građevinsko", "penzijsko",
             "socijalno", "organa", "liječenju", "BiH"}
OPENS = re.compile(r"^(\(\d+\)|[a-zčćđšž]{1,2}\)|\d+\)|Član \d+a?\.|DIO |POGLAVLJE |ODJELJAK |Odjeljak |[IVX]+ - )")
UNFINISHED = re.compile(r"(\b(član\w*|stav\w*|Dan) \d+\.|\bbr\.|\btekstu:|bolesti:|[^.;:,)”\"])$")
CONTINUES = re.compile(r"^([a-zčćđšž]|\d|[A-Z]\d\d|- ?[a-zčćđšž])")


TITLE = re.compile(r"^(\([^\W\d][^()]*\))'? (.+)$")   # an article's title of two lines or more, run into its text
BROKEN = re.compile(r"\b(šehida|dženaze|PIO|[A-Z]\d\d)- (?=[A-Za-z])")   # a compound or a range of codes broken at a line end


def tidy(lines: list[str]) -> list[str]:
    """Joins a line to the one before when that one breaks off inside a sentence."""
    out: list[str] = []
    for line in lines:
        before = out[-1] if out else ""
        if (before and not OPENS.match(line) and not re.match(r"^Član \d+a?\.$", before)
                and not (before.startswith("(") and before.endswith(")") and len(out) > 1 and out[-2].startswith("Član "))
                and not before.isupper()
                and (UNFINISHED.search(before) or (CONTINUES.match(line) and not (line.startswith("- ") and before[-1] in ":,;")))):
            out[-1] += " " + line
        else:
            out.append(line)
    split = []
    for before, line in zip([""] + out, out):
        title = TITLE.match(line) if re.match(r"^Član \d+a?\.$", before) else None
        split += title.groups() if title else [line]
    return [BROKEN.sub(r"\1-", line) for line in split]


def act_lines(data: dict, source: str, folder: Path, offline: bool) -> list[str]:
    """The tidied lines of one file of the act: between the last line of its title and its number."""
    f = data["files"][source]
    raw = usk.fetch(MBP + f["path"], folder / "raw" / f"{source.replace('/', '-').replace(' ', '-')}.pdf", offline)
    if hashlib.sha256(raw).hexdigest() != f["sha256"]:
        raise SystemExit(f"{source}: the file is not the one read on {READ}")
    pages = [(b, t, [line for line in lines if not RUNNING.match(line.text.strip())])
             for b, t, lines in usk.translated(pdf_text.page_lines(raw), LETTERS)]
    lines, hyphens = usk.joined_lines(pages)
    end = lines.index(f["end"])
    start = max(i for i, line in enumerate(lines[:end]) if line == f["title_end"]) + 1
    lines = lines[start:end]
    for first, second in hyphens:
        if re.split(r"\W", first)[-1] not in COMPOUNDS:
            lines = [line.replace(f"{first}-{second}", first + second) for line in lines]
    return tidy(lines)


def base_articles(act: dict, folder: Path, offline: bool) -> list[dict]:
    text = "\n".join(act_lines(act, act["base"], folder, offline))
    for old, new in act.get("relines", ()):
        if text.count(old) != 1 or "".join(old.split()) != "".join(new.replace(" | ", "").split()):
            raise SystemExit(f"{old!r} found {text.count(old)} times, or the new text has other words")
        text = text.replace(old, new)
    articles = split_articles(text.split("\n"))
    kept = "".join("".join([a.get("heading", ""), *a["paragraphs"]]) for a in articles)
    titles = {a.get(k) for a in articles for k in ("part", "section")} - {None}
    lost = "".join(line for line in text.split("\n")
                   if not re.match(r"^Član \d+\.$", line) and not any(line in t for t in titles))
    if "".join(kept.split()) != "".join(lost.split()):
        raise SystemExit(f"{act['slug']}: words lost between the text and the articles")
    return articles


def build(act: dict, offline: bool, dump: bool) -> None:
    folder = ROOT / "corpus" / JURISDICTION / act["slug"]
    articles = base_articles(act, folder, offline)
    amending = [s for s in act["files"] if s != act["base"]]
    texts = {s: " ".join(" ".join(act_lines(act, s, folder, offline)).split()) for s in amending}
    if dump:
        for a in articles:
            print(f"== {a['article']} | {a.get('part', '')} | {a.get('section', '')} | {a.get('heading', '')}")
            print(*(f"[{i}] {p}" for i, p in enumerate(a["paragraphs"], 1)), sep="\n")
        for s in amending:
            print(f"#### {s}\n{texts[s]}")
        return
    log = []
    if amending:
        edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{act['slug']}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, {s.split()[0]: t for s, t in texts.items()})
        log = amend.apply(articles, edits)
    if check_sequence(articles) or count_articles(articles) != act["expected"]:
        raise SystemExit(f"{act['slug']}: {count_articles(articles)} articles, {check_sequence(articles)}")
    meta = {
        "title": act["title"], "jurisdiction": JURISDICTION, "rank": "bylaw",
        "gazette": f"Službene novine Kantona Sarajevo {', '.join(act['files'])}",
        "published": {"issue": act["base"], "date": act["published"],
                      "source": "the act list of the issue (scripts/corpus/gazette_toc.py --gazette ks)"},
        "source_urls": [MBP + f["path"] for f in act["files"].values()],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "notes": act["notes"] + [
            "Extracted by scripts/corpus/ks_veterans_bylaws.py; enacting clause, title, running headers and signature left out.",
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
    acts = json.loads((HERE / "ks_veterans_bylaws.json").read_text(encoding="utf8"))
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=acts, nargs="+")
    parser.add_argument("--dump", action="store_true")
    args = parser.parse_args()
    for key in args.only or acts:
        build(acts[key], args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
