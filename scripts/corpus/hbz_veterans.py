#!/usr/bin/env python3
"""Ingests the law on supplementary rights of veterans of Kanton 10 (Hercegbosanska županija) and its bylaws (MH-3303).

  python3 scripts/corpus/hbz_veterans.py [--offline] [--only SLUG] [--dump] [--amending]

Sources: the law (11/06) and the decree on the existential allowance (5/21, 6/23, 9/24) from the whole issues in the Government's
gazette archive, which have a text layer: read by hbz_school_rules.py (act_lines, parse; every letter and digit compared with the
pages). The three rulebooks and the amending rulebook of 2026 are signed scans without a text layer on the page of the canton's
administration for veterans: transcribed by hand against the page images (transcribed/canton-10-pravilnik-o-*.txt: "# " a title or
"Obrazac N | its title", four spaces a paragraph, an unindented line a list item, "[[3]]" the page of the scan).
Amending acts are applied by amend.py (amendments/canton-10-<slug>.json).
--dump prints the articles before the amendments, --amending the amending acts' texts; --offline uses raw/.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import hbz_school_rules as rules  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import count_articles  # noqa: E402
from hbz_veterans_acts import ACTS, ARCHIVE, FILES, PAGE  # noqa: E402
from hbz_veterans_notes import NOTES  # noqa: E402

rules.FILES = FILES   # fetch and act_lines look the sources up there
JURISDICTION, GAZETTE_NAME = rules.JURISDICTION, rules.GAZETTE_NAME
PART = re.compile(r"^(?:POGLAVLJE )?[IVX]+\. ")
SECTION = re.compile(r"^Odjeljak [A-Z] ")


def lines_of(name: str) -> list[str]:
    text = (HERE / "transcribed" / name).read_text(encoding="utf8")
    return [line for line in text.splitlines() if line.strip() and not line.startswith("[[")]


def transcribed(act: dict) -> list[dict]:
    articles, part, section = [], "", ""
    for line in lines_of(act["transcribed"]):
        text = line.strip()
        if line.startswith("# "):
            text = text[2:]
            m = rules.ARTICLE.match(text)
            if m:
                articles.append({"article": f"čl. {m.group(1)}", "part": part, "section": section, "heading": "", "paragraphs": []})
            elif text.startswith("Obrazac "):
                name, _, heading = text.partition(" | ")
                articles.append({"article": name, "heading": heading, "paragraphs": []})
            elif PART.match(text):
                part, section = text, ""
            elif SECTION.match(text):
                section = text
            elif text.startswith("(") and articles and not articles[-1]["paragraphs"]:
                articles[-1]["heading"] = text
            else:
                raise SystemExit(f"{act['title']}: title {text!r}")
        elif line.startswith("    "):
            articles[-1]["paragraphs"].append(text)
        else:
            articles[-1]["paragraphs"][-1] += "\n" + text
    return [{key: value for key, value in a.items() if value} for a in articles]


def base_articles(slug: str, act: dict, folder: Path, offline: bool) -> tuple[list[dict], str]:
    if "transcribed" not in act:
        return rules.base_articles(slug, act, folder, offline)
    rules.fetch(act["base"], folder, offline)   # checks the scan the transcription was read from
    return transcribed(act), f"Text from the transcription scripts/corpus/transcribed/{act['transcribed']}."


def amending_text(number: str, spec: dict, folder: Path, offline: bool) -> str:
    if "transcribed" not in spec:
        return rules.amending_text(number, spec, folder, offline)
    rules.fetch(number, folder, offline)
    return " ".join(line.removeprefix("# ").strip() for line in lines_of(spec["transcribed"]))


def build(slug: str, offline: bool, dump: bool, amending: bool) -> None:
    act, folder = ACTS[slug], ROOT / "corpus" / JURISDICTION / slug
    texts = {n: amending_text(n, spec, folder, offline) for n, spec in act.get("amendments", {}).items()}
    if amending:
        for number, text in texts.items():
            print(f"\n## {slug} {number}\n{text}")
        return
    articles, read = base_articles(slug, act, folder, offline)
    if dump:
        for a in articles:
            print(f"\n## {a['article']} | {a.get('part', '')} | {a.get('section', '')} | {a.get('heading', '')}")
            print("\n".join("¶ " + p for p in a["paragraphs"]))
    if [a["article"][4:] for a in articles if a["article"].startswith("čl. ")] != [str(n) for n in range(1, act["expected"] + 1)]:
        raise SystemExit(f"{act['title']}: articles {[a['article'] for a in articles]}")
    if dump:
        return
    log = []
    if texts:
        edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, texts)
        log = amend.apply(articles, edits)
    numbers, base = [act["base"], *texts], FILES[act["base"]]
    source = ("the signed scans on the page of the Uprava za pitanja branitelja i stradalnika Domovinskog rata HVO-a (" + PAGE + "), "
              "no text layer" if "transcribed" in act else f"the whole issues in the Government's gazette archive ({ARCHIVE}), with a text layer")
    meta = {
        "title": act["title"], "jurisdiction": JURISDICTION, "rank": act.get("rank", "bylaw"),
        "gazette": act.get("gazette") or f"{GAZETTE_NAME} " + ", ".join(numbers),
        **({"published": {"issue": act["base"], "date": base["date"], "source": f"{base['url']} ({base['dated_by']})"}} if "dated_by" in base else {}),
        "source_urls": [FILES[n]["url"] for n in numbers],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        **({"paragraphs_by_position": True} if act.get("by_position") else {}),
        "notes": NOTES[slug] + [
            f"Source: {source}: " + "; ".join(f"{n} of {FILES[n]['date']} (SHA-256 {FILES[n]['sha256'][:12]}…)" for n in numbers) + ". "
            + read + " Recipe: scripts/corpus/hbz_veterans.py.",
            *([f"Edits applied ({len(log)}): " + "; ".join(log) + "."] if log else [])],
    }
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({key: previous[key] for key in ("norms_partial", "validity") if key in previous})
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles; {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--dump", action="store_true")
    parser.add_argument("--amending", action="store_true")
    args = parser.parse_args()
    for slug in ([args.only] if args.only else ACTS):
        build(slug, args.offline, args.dump, args.amending)
    return 0


if __name__ == "__main__":
    sys.exit(main())
