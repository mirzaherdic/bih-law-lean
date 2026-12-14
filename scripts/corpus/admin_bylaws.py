#!/usr/bin/env python3
"""Ingests the implementing bylaws of the administrative procedure laws (roadmap phase 4, administrative procedure
sweep, stage 1, second part; MH-58) with fetch_act.py and amend.py.

  python3 scripts/corpus/admin_bylaws.py [--offline] [--only SLUG]

Each bylaw's source, notes and amendments are recorded here, so the ingest can be repeated when a bylaw is amended
(roadmap phase 6). Amendments are applied with amend.py from scripts/corpus/amendments/<jurisdiction>-<slug>.json,
after checking that every inserted text appears word for word in the amending act (an HTML act page of
sluzbenilist.ba). --offline re-splits the originals already downloaded to corpus/<jurisdiction>/<slug>/raw/.

Scope (MH-58): the bylaws the four administrative procedure laws in corpus/ call for ("propisuje", "propisat će",
"donijet će"). The list, with the bylaws that are not freely available, is in corpus/INDEX.md and corpus/SOURCES.md.
"""
import argparse
import json
import re
import subprocess
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
from fetch_act import USER_AGENT, check_sequence, count_articles, html_lines  # noqa: E402

SL = "https://www.sluzbenilist.ba/page/akt/"

EDITION = ("Language: sluzbenilist.ba says the act 'was not entered in Bosnian' ('Ovaj akt nije unešen na bosanskom "
           "jeziku'); its Bosnian and Croatian pages both show this Latin text, its Serbian page a Cyrillic text whose "
           "wording differs in places (e.g. 'са јавним овлаштењима' for 's javnim ovlaštenjima'). The Latin text is "
           "the one taken.")

ACTS = [
    {
        "url": SL + "QHqSW1MKNDo=",
        "jurisdiction": "state",
        "slug": "uputstvo-o-nacinu-iskazivanja-podataka-u-godisnjim-izvjestajima-u-organima-uprave-bosne-i-hercegovine"
                "-o-rjesavanju-upravnih-stvari-u-upravnom-postupku",
        "title": "Uputstvo o načinu iskazivanja podataka u godišnjim izvještajima u organima uprave Bosne i "
                 "Hercegovine o rješavanju upravnih stvari u upravnom postupku",
        "gazette": "Službeni glasnik BiH 96/13, 71/18",
        "options": [],
        "amendments": [
            {"act": "71/18", "url": SL + "QHnU9TwqpD8=", "file": "71-18-uputstvo-o-izmjenama-i-dopuni.html"},
        ],
        "notes": [
            "Bylaw of the Minister of Justice of BiH under Zakon o upravnom postupku (state) čl. 285 st. 3 (and čl. "
            "286, both cited in its preamble), with Zakon o upravi čl. 61 st. 2. It replaced the instruction of the "
            "same title in Službeni glasnik BiH 34/05 (čl. 5).",
            "Text: Službeni glasnik BiH 96/13, act page on sluzbenilist.ba (free HTML), with the amending instruction "
            "Službeni glasnik BiH 71/18 (same site) applied by scripts/corpus/admin_bylaws.py: čl. 2 st. 1 gets the "
            "words 'o rješavanju upravnih stvari u upravnom postupku' after 'izvještaje' (71/18 čl. 1 st. 1); čl. 2 "
            "st. 6 is replaced (71/18 čl. 1 st. 2; the new text drops 'javne nabavke' from its examples). 71/18 čl. 2 "
            "replaces forms 3 and 4. No other amendment: the act lists of Službeni glasnik BiH 2002–2026 name, besides "
            "the earlier instruction 34/05, only 96/13 and 71/18 (scripts/corpus/gazette_toc.py --match 'UPRAVNIH "
            "STVARI', checked 2026-12-14; issues listing no act are unchecked, a few a year, as gazette_toc.py lists).",
            "The forms (obrasci 1–5, 'sastavni dio ovog uputstva', čl. 2 st. 3) are not on the act pages and are not "
            "ingested; čl. 2 st. 7 says they are published on the Ministry of Justice's site (mpr.gov.ba, not "
            "reachable from the runner).",
            EDITION,
            "Kept as published: čl. 2 st. 1 'Organi upravei institucije' (missing space).",
        ],
    },
]


def folder(act: dict) -> Path:
    return ROOT / "corpus" / act["jurisdiction"] / act["slug"]


def raw_file(act: dict, offline: bool) -> Path | None:
    """The main original in raw/ for --offline (the one file not named after an amendment)."""
    if not offline:
        return None
    names = {a["file"] for a in act.get("amendments", [])}
    raws = [p for p in sorted((folder(act) / "raw").glob("*")) if p.name not in names]
    if len(raws) != 1:
        raise SystemExit(f"--offline: expected one original in raw/ for {act['slug']}, found {len(raws)}")
    return raws[0]


def command(act: dict, offline: bool) -> list[str]:
    cmd = [sys.executable, str(HERE / "fetch_act.py"), act["url"], "--jurisdiction", act["jurisdiction"],
           "--slug", act["slug"], "--title", act["title"], "--gazette", act["gazette"], "--rank", "bylaw", "--force"]
    raw = raw_file(act, offline)
    if raw:
        cmd += ["--file", str(raw)]
    cmd += act["options"]
    for note in act["notes"]:
        cmd += ["--note", note]
    return cmd


def fetch_amendment(act: dict, amendment: dict, offline: bool) -> str:
    """The amending act's text (an HTML act page), downloaded to the act's raw/ folder."""
    path = folder(act) / "raw" / amendment["file"]
    if not offline:
        request = urllib.request.Request(amendment["url"], headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(request, timeout=120) as response:
            path.write_bytes(response.read())
    return "\n".join(html_lines(path.read_bytes()))


def squeeze(text: str) -> str:
    """For comparing inserted text with the amending act: no whitespace, quotation marks or case."""
    return "".join(c for c in text if not c.isspace() and c not in "„“”\"").casefold()


def inserted(edit: dict) -> list[str]:
    if edit["op"] in ("insert_paragraph", "replace_paragraph"):
        return [edit["text"]]
    if edit["op"] == "insert_article":
        return [edit["article"].get("heading", "")] + edit["article"]["paragraphs"]
    if edit["op"] == "replace":
        kept = edit["old"].rstrip(".;,")
        new = edit["new"]
        return [new[len(kept):].lstrip(" .;,")] if new.startswith(kept) else [new]
    return []


def apply_amendments(act: dict, offline: bool) -> None:
    base = folder(act)
    edits = json.loads((HERE / "amendments" / f"{act['jurisdiction']}-{act['slug']}.json").read_text(encoding="utf8"))
    texts = {a["act"]: squeeze(fetch_amendment(act, a, offline)) for a in act["amendments"]}
    problems = []
    for edit in edits:
        source = texts[edit["by"].split()[0]]
        for text in inserted(edit):
            bare = re.sub(r"^\(\d+\)\s*", "", text)
            if text and squeeze(bare) not in source:
                problems.append(f"{edit['by']}: not in the amending act: {text[:70]!r}")
    if problems:
        raise SystemExit("\n".join(problems))
    articles = [json.loads(line) for line in (base / "articles.jsonl").read_text(encoding="utf8").splitlines()]
    try:
        log = amend.apply(articles, edits)
    except amend.EditError as e:
        raise SystemExit(f"{act['slug']}: {e}")
    sequence = check_sequence(articles)
    if sequence:
        raise SystemExit(f"{act['slug']}: irregular article sequence after the amendments: {sequence}")
    meta = json.loads((base / "meta.json").read_text(encoding="utf8"))
    meta["source_urls"] += [a["url"] for a in act["amendments"] if a["url"] not in meta["source_urls"]]
    meta["articles"] = count_articles(articles)
    meta["notes"].append(f"{len(log)} edits applied by scripts/corpus/admin_bylaws.py (amend.py); every inserted "
                         "text was found in the amending act.")
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with open(base / "articles.jsonl", "w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{base.relative_to(ROOT)}: {count_articles(articles)} articles after {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS], help="ingest one act")
    args = parser.parse_args()
    for act in ACTS:
        if args.only and act["slug"] != args.only:
            continue
        result = subprocess.run(command(act, args.offline))
        if result.returncode:
            return result.returncode
        if act.get("amendments"):
            apply_amendments(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
