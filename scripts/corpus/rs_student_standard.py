#!/usr/bin/env python3
"""Ingests the RS laws on student standard, pupil standard and student organising, with their bylaws (MH-3168), in Cyrillic.

  python3 scripts/corpus/rs_student_standard.py [--offline] [--only SLUG]        --offline: use the originals in raw/

The laws are the National Assembly's adopted texts (Cyrillic Word files), compared word for word with the Assembly's Latin file and with the copy
the competent ministry posted (for 58/16 the gazette page, whose words the text then takes: `wording`). The bylaws are the ministries' files: gazette
pages (read by shifted_cyrillic.py) or Word and PDF copies. A difference that is not in `known_differences` stops the run. The edits of
amendments/rs-<slug>.json are applied by amend.py, and every text they put in must stand in its amending act. Forms printed after the articles are
not ingested; each meta.json says which. Specifications: rs_student_standard.json.
Ask the Assembly's server and the Internet Archive for one file at a time. Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import json
import re
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import fetch_act  # noqa: E402
import shifted_cyrillic  # noqa: E402
from rs_health_laws import original  # noqa: E402
from rs_medical_laws import check_edits, lines_of, squeeze, tidy  # noqa: E402
from rs_payments import compare  # noqa: E402

fetch_act.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
SPECS = json.loads((HERE / "rs_student_standard.json").read_text(encoding="utf8"))
LISTS = "issue list of Službeni glasnik Republike Srpske {} on online.slglasnik.org (MH-3168)"
CHECKED = ("Act lists of Službeni glasnik Republike Srpske 2016 to 2026 (to 124/26 in MH-3004; 2025 and 2026 again, to 126/26, in MH-3168): no other act amends "
           "this one. Not conclusive: 2016/075, 099, 2018/055, 110, 2020/113, 2021/003, 2022/116, 2024/074, 104.")


def read(folder: Path, url: str, file: str, part: dict, offline: bool) -> list[str]:
    """The lines of one file; `from`: the line the act starts after (its last occurrence), `to`: the start of the first line after it."""
    raw = original(folder, file, url, offline)
    if not offline:
        time.sleep(4)
    if "-glasnik" in file:
        lines = fetch_act.normalise("\n".join(shifted_cyrillic.gazette_lines(raw)))
    else:
        lines = lines_of(raw, file)
    if file in part.get("from", {}):
        first, last = part["from"][file], part["to"][file]
        start = max(i for i, line in enumerate(lines) if line == first)
        end = next(i for i in range(start, len(lines)) if lines[i].startswith(last))
        lines = lines[start + 1:end]
    # the number, date and signature the gazette page sets in the line of the last article
    lines = [re.sub(r"(?<=[“”]\.) Број: ?\d.*", "", line) for line in lines]
    # the multiplication sign of the gazette font; the dotted lines before points
    return [re.sub(r"\s*[….]*\.{5,}\s*", " … ", line.replace(" \u00c2 ", " × ")) for line in lines]


def act_text(folder: Path, name: str, part: dict, offline: bool) -> list[str]:
    ours, *others = [read(folder, url, file, part, offline) for url, file in part["files"]]
    for old, new in part.get("wording", []):
        if sum(line.count(old) for line in ours) != 1:
            raise SystemExit(f"{name}: {old!r} is not in the text once")
        ours = [line.replace(old, new) for line in ours]
    for (_, file), theirs in zip(part["files"][1:], others):
        compare(f"{name} {file}", ours, theirs, part.get("known_differences", {}).get(file, []))
    return ours


def own_lines(lines: list[str]) -> list[str]:
    """From the first chapter title or article to the line before the number of the act."""
    first = next(i for i, line in enumerate(lines) if re.match(r"ГЛАВА I$|Члан 1\.$", line))
    last = next((i for i in range(first, len(lines)) if re.match(r"Број: ?\d", lines[i])), len(lines))
    return lines[first:last]


def build(slug: str, offline: bool) -> None:
    spec = SPECS[slug]
    folder = fetch_act.ROOT / "corpus" / "rs" / slug
    issue, date = spec["published"]
    acts = {name: act_text(folder, f"{slug} {name}", part, offline) for name, part in spec["acts"].items()}
    lines = tidy(slug, own_lines(acts.pop(issue)), spec)
    # two words typed with letters of the other script, which look the same
    lines = [re.sub(r"\bje\b", "је", line).replace("\u0415\u0421\u0422S", "ECTS") for line in lines]
    articles = fetch_act.split_articles(lines, title_above=spec.get("title_above", False))
    problems = fetch_act.check_sequence(articles)
    if problems:
        raise SystemExit(f"{slug}: {problems}")
    log: list[str] = []
    edits_file = HERE / "amendments" / f"rs-{slug}.json"
    if acts:
        edits = json.loads(edits_file.read_text(encoding="utf8"))
        check_edits(edits, {name: squeeze(" ".join(lines)) for name, lines in acts.items()})
        log = amend.apply(articles, edits)
    if fetch_act.count_articles(articles) != spec["articles"]:
        raise SystemExit(f"{slug}: {fetch_act.count_articles(articles)} articles")
    if "annex" in spec:   # an annex that sets rules, from its first to its last line, in the wording of the latest act
        annex = spec["annex"]
        text = acts[annex["act"]]
        start = next(i for i, line in enumerate(text) if line.startswith(annex["first"]))
        end = next(i for i in range(start, len(text)) if text[i].startswith(annex["last"]))
        paragraphs: list[str] = []
        for line in text[start:end + 1]:
            if re.match(r"[аб]\) |\d\. ", line):
                paragraphs[-1] += "\n" + line
            else:
                paragraphs.append(line.removeprefix("* "))
        articles.append({"article": annex["name"], "heading": annex["heading"], "paragraphs": paragraphs})
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    meta = {
        "title": spec["title"], "jurisdiction": "rs", "rank": spec["rank"], "gazette": spec["gazette"],
        "source_urls": [url for part in spec["acts"].values() for url, _ in part["files"]],
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at") else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": not log, "articles": spec["articles"],
        "published": {"issue": issue, "date": date, "source": LISTS.format(issue)},
        "notes": ([] if log else [f"{issue}: one gazette issue, no amendment."]) + spec["notes"] + [CHECKED]
        + ([f"Amendments applied (scripts/corpus/amendments/rs-{slug}.json): " + "; ".join(log) + "."] if log else []),
    }
    if not log:
        by, by_bs = spec["issued_by"]
        meta["consolidation"] = {"status": "as_published", "by": by, "by_bs": by_bs, "evidence": "one gazette issue, no amendment"}
    for key in ("norms_partial", "repealed"):
        if key in old:
            meta[key] = old[key]
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    domains = {"domains": spec["domains"], "reviewed_in": "MH-3168"}
    (folder / "domains.json").write_text(json.dumps(domains, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"corpus/rs/{slug}: {len(articles)} entries, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    parser.add_argument("--only", choices=sorted(SPECS), action="append", help="build this act only")
    args = parser.parse_args()
    for slug in args.only or SPECS:
        build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
