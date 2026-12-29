#!/usr/bin/env python3
"""Ingests the state bylaws on life in prison and detention: house rules, discipline, classification, use of force (MH-2905).

  python3 scripts/corpus/state_prison_bylaws.py [--offline] [--only SLUG]        --offline: use the originals in raw/

Texts: the free act pages of sluzbenilist.ba, each line looked up in the free PDF of its issue (whitespace, dashes and quotation marks
removed; where they differ the PDF is followed, PRINTED). Amendments are applied by amend.py from
scripts/corpus/amendments/state-<slug>.json. The nine forms of the classification rulebook are images on its act page, transcribed in
scripts/corpus/transcribed/. Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import fetch_act  # noqa: E402
import state_travel_document_rules as rules  # noqa: E402
from state_prison_bylaws_notes import ACTS  # noqa: E402

END = re.compile(r"Broj \d\d-")
FORMS = "state-pravilnik-o-klasifikaciji-i-reklasifikaciji-zatvorenika-28-21-obrasci.txt"
JOIN = "\u2028"   # holds a list item on its paragraph while fetch_act splits the articles
# Where the act page was typed differently from the gazette, the words of the gazette: act page -> (page, printed), each once.
PRINTED = {
    "LbVgztz5k76kjn45h9gztz5k76kjn45hmohz4nh78h77ohz4nh78h77x4=": [("kutiju' lijeka", "kutiju lijeka")],
    "o8Evb3r6Rjo=": [("mišljenju ljekara. dalji", "mišljenju ljekara, dalji")],
    "auE2UUD9geY=": [("prethodne kosultacije", "prethodne konsultacije"), ("odmah obavjestiti načelnika", "odmah obavijestiti načelnika")],
    "4wLGvx6XCsw=": [("stava (2) ovog člana. Zavod", "stava (2) ovog člana, Zavod"), ("i izvan radnog vremena,", "i izvan radnog vremena.")],
}


def gazette_lines(folder: Path, akt: str, issue: str, offline: bool) -> list[str]:
    """The act's lines from the enacting words to the line before its number, each found in the PDF of the issue."""
    stem = issue.replace("/", "-")
    lines = fetch_act.lines_of(rules.raw(folder, f"akt-{stem}.html", rules.AKT + akt, offline), "akt.html", "text/html")
    start = next(i for i, line in enumerate(lines) if line.startswith("Na osnovu"))
    lines = lines[start:next(i for i, line in enumerate(lines) if i > start and END.match(line))]
    for typed, printed in PRINTED.get(akt, []):
        if sum(line.count(typed) for line in lines) != 1:
            raise SystemExit(f"{folder.name} {issue}: {typed!r} is not on the page once")
        lines = [line.replace(typed, printed) for line in lines]
    pdf = rules.printed(rules.raw(folder, f"{stem}.pdf", rules.issue_url(issue), offline))
    missing = [line for line in lines if rules.squeeze(line) not in pdf]
    if missing:
        raise SystemExit(f"{folder.name} {issue}: not in the issue's PDF: {missing}")
    return [line.replace("ј", "j") for line in lines]   # the house rules type a Cyrillic letter in 'lj' of Latin words


def split(lines: list[str], numbers: list[int]) -> list[dict]:
    joined: list[str] = []
    for line in lines:   # the last item of a list, printed without a full stop, is no section title
        if re.match(r"[a-z]\) ", line) and joined and re.search(r"(?:^|\u2028)[a-z]\) ", joined[-1]):
            joined[-1] += JOIN + line
        else:
            joined.append(line)
    irregular = numbers != list(range(1, len(numbers) + 1))
    articles = fetch_act.split_articles(joined, allow_irregular=irregular)
    if [a["article"] for a in articles] != [f"čl. {n}" for n in numbers]:
        raise SystemExit(f"unexpected articles: {[a['article'] for a in articles]}")
    for article in articles:
        article["paragraphs"] = [p.replace(JOIN, "\n") for p in article["paragraphs"]]
    if JOIN in json.dumps(articles, ensure_ascii=False):
        raise SystemExit("a list item was taken for a title")
    return articles


def forms() -> list[dict]:
    """The printed forms as entries after the articles, one paragraph per line of the transcription (its head says how)."""
    out: list[dict] = []
    for line in (HERE / "transcribed" / FORMS).read_text(encoding="utf8").splitlines():
        if line.startswith("=== "):
            entry, _, heading = line[4:].partition(": ")
            out.append({"article": entry, "heading": heading, "paragraphs": []})
        elif not line.startswith("#"):
            out[-1]["paragraphs"].append(line)
    return out


def build(slug: str, offline: bool) -> None:
    spec, log = ACTS[slug], []
    folder = fetch_act.ROOT / "corpus" / "state" / slug
    articles = split(gazette_lines(folder, spec["akt"], spec["issue"], offline), spec["numbers"])
    urls = [rules.AKT + spec["akt"], rules.issue_url(spec["issue"])]
    amending = spec.get("amending", {})
    if amending:
        texts = {issue: rules.squeeze(" ".join(gazette_lines(folder, akt, issue, offline))) for issue, akt in amending.items()}
        edits = json.loads((HERE / "amendments" / f"state-{slug}.json").read_text(encoding="utf8"))
        # A new article without a title has no heading to look up.
        rules.check_edits([e if e["op"] != "insert_article" else {**e, "article": {"heading": "", **e["article"]}} for e in edits], texts)
        log = amend.apply(articles, edits)
        urls += [url for issue, akt in amending.items() for url in (rules.AKT + akt, rules.issue_url(issue))]
    entries = articles + (forms() if spec.get("forms") else [])
    if len(entries) - len(articles) != spec.get("forms", 0):
        raise SystemExit(f"{slug}: {len(entries) - len(articles)} forms")
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    meta = {
        "title": spec["title"], "jurisdiction": "state", "rank": "bylaw",
        "gazette": "Službeni glasnik BiH " + ", ".join([spec["issue"], *amending]), "source_urls": urls,
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at") else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": fetch_act.count_articles(entries),
        "published": {"issue": spec["issue"], "date": spec["date"],
                      "source": f"act list of Službeni glasnik BiH {spec['issue']} on sluzbenilist.ba (gazette_toc.py, MH-2905)"},
        "notes": spec["notes"] + ([f"Amendments applied (edits in scripts/corpus/amendments/state-{slug}.json): " + "; ".join(log) + "."] if log else []),
    }
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for entry in entries:
            out.write(json.dumps(entry, ensure_ascii=False) + "\n")
    print(f"corpus/state/{slug}: {len(articles)} articles, {spec.get('forms', 0)} forms, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    parser.add_argument("--only", choices=sorted(ACTS), action="append", help="build this act only")
    args = parser.parse_args()
    for slug in args.only or ACTS:
        build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
