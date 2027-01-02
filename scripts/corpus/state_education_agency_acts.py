#!/usr/bin/env python3
"""Ingests the state law on the Agency for preschool, primary and secondary education and six state education bylaws (MH-3006), and
the rulebook on social aid for persons under international protection (MH-3313).

  python3 scripts/corpus/state_education_agency_acts.py [--offline] [--only SLUG]        --offline: use the originals in raw/

The law 88/07 is read from the copy of the Agency (aposo.gov.ba), the instruction on diplomas 86/09 from the copy of the Agency for Development of
Higher Education and Quality Assurance (hea.gov.ba); the other acts and all amending acts from the free act pages of sluzbenilist.ba, every line
looked up in the free PDF of the issue. The page of 26/19 has its lines out of order: they are put in the order of the PDF. Amendments are applied
by amend.py (scripts/corpus/amendments/state-<slug>.json); every text an edit puts in is looked up in the amending act.
Python 3 standard library and the vendored pypdf.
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
import pdf_text  # noqa: E402
import state_travel_document_rules as rules  # noqa: E402
from state_education_agency_acts_notes import ACTS, DIPLOMA, ISSUES, STANDARDS  # noqa: E402

YU = str.maketrans({"~": "č", "}": "ć", "{": "š", "`": "ž", "|": "đ", "^": "Č", "]": "Ć", "[": "Š", "@": "Ž", "\\": "Đ"})
END = re.compile(r"Broj:? ?\d\d-|PSBiH broj")
ITEM = re.compile(r"- |[a-h][.)] |\d+\) |\d+\.\d+\.? ")   # lines that stay in the paragraph above them (annex of the standards)
ANNEX_FORM = "state-uputstvo-diploma-39-23-aneks-i.txt"


def squeeze(text: str) -> str:
    return re.sub(r"[\s\-–­\"“”„«»']", "", text)


def gazette(folder: Path, issue: str, offline: bool, printed: list = ()) -> tuple[list[str], str]:
    """The lines of an act page from the enacting words to the end of the act, and the squeezed text of the issue's PDF."""
    stem = issue.replace("/", "-")
    lines = fetch_act.lines_of(rules.raw(folder, f"akt-{stem}.html", rules.AKT + ISSUES[issue].get(folder.name, ISSUES[issue].get("akt")), offline),
                               "akt.html", "text/html")
    first = next(i for i, line in enumerate(lines) if line.startswith("Na osnovu"))
    lines = lines[first:next(i for i, line in enumerate(lines) if line.startswith("Pretplatnici imaju"))]
    for typed, right in printed:
        if sum(line.count(typed) for line in lines) != 1:
            raise SystemExit(f"{folder.name}: {typed!r} is not on the page once")
        lines = [line.replace(typed, right) for line in lines]
    text = " ".join(pdf_text.pdf_lines(rules.raw(folder, f"{stem}.pdf", rules.issue_url(issue), offline)))
    pdf = squeeze(text.translate(YU) if ISSUES[issue].get("yu") else text)
    end = next(i for i, line in enumerate(lines) if END.match(line))
    for line in lines[:end] + [x for x in lines[end:] if len(x) > 60]:   # the date and the signature are not compared
        if squeeze(line) not in pdf:
            raise SystemExit(f"{folder.name} {issue}: not in the issue's PDF: {line!r}")
    return lines, pdf


def body(lines: list[str]) -> list[str]:
    return lines[:next(i for i, line in enumerate(lines) if END.match(line))]


def split(lines: list[str]) -> list[dict]:
    articles = [a for a in fetch_act.split_articles(lines) if a["article"].startswith("čl.")]
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, len(articles) + 1)]:
        raise SystemExit(f"unexpected articles: {[a['article'] for a in articles]}")
    return articles


def standards(lines: list[str]) -> list[dict]:
    """The decision's points I to III and the rules printed after its signature (the entry 'Prilog')."""
    points = [{"article": f"čl. {n}", "paragraphs": [lines[lines.index(n + ".") + 1]]} for n in ("I", "II", "III")]
    title = next(i for i, line in enumerate(lines) if line.startswith("PRAVILA ZA OSTVARIVANJE"))
    paragraphs: list[str] = []
    chapters = 0   # inside the list of chapters of the report on self-evaluation
    for line in lines[title + 1:]:
        if line == "1. Uvod":
            chapters = 1
        if chapters or (ITEM.match(line) and not re.match(r"1\.\d\. ", line)):
            paragraphs[-1] += "\n" + line
            chapters = 0 if line == "5. Prilozi" else chapters
        else:
            paragraphs.append(line)
    return points + [{"article": "Prilog", "heading": lines[title], "paragraphs": paragraphs}]


def in_print_order(lines: list[str], pdf: str) -> list[str]:
    """The lines of the page of 26/19 in the order of the Bosnian edition in the PDF (the last of the three)."""
    start = pdf.index(squeeze(lines[0]))
    places = [pdf.find(squeeze(line), start) for line in lines]
    if -1 in places:
        raise SystemExit(f"26/19: not in the Bosnian edition: {lines[places.index(-1)]!r}")
    return [line for _, line in sorted(zip(places, lines), key=lambda pair: pair[0])]


def annexes(lines: list[str]) -> list[dict]:
    """The two annexes 39/23 adds to the instruction on diplomas: the form (transcribed) and the explanation."""
    form = [line for line in (HERE / "transcribed" / ANNEX_FORM).read_text(encoding="utf8").splitlines() if not line.startswith("#")]
    start = next(i for i, line in enumerate(lines) if line.startswith("ANEKS II:"))
    text: list[str] = []
    for line in lines[start + 1:]:
        if line.startswith("ODJELJAK") or not text:
            text.append(line)
        else:
            text[-1] += "\n" + line
    return [{"article": "Aneks I", "heading": form[0].partition(": ")[2], "paragraphs": form[1:]},
            {"article": "Aneks II", "heading": lines[start].partition(": ")[2], "paragraphs": text}]


def inserted(edit: dict) -> list[str]:
    new = [edit[k] for k in ("text", "new") if edit.get(k)] + edit.get("paragraphs", [])
    if edit["op"] == "insert_article":
        new += edit["article"]["paragraphs"]
    return "\n".join(edit.get("inserts", new)).split("\n")


def build(slug: str, offline: bool) -> None:
    spec = ACTS[slug]
    folder = fetch_act.ROOT / "corpus" / "state" / slug
    if "copy" in spec:
        urls = [spec["copy"]]
        lines = pdf_text.pdf_lines(rules.raw(folder, "copy.pdf", spec["copy"], offline), protect=re.compile(r"Član(ak)? \d+\."))
        for old, new in spec.get("joins", []):
            text = "\n".join(lines)
            if text.count(old) != 1:
                raise SystemExit(f"{slug}: {old!r} is not in the copy once")
            lines = text.replace(old, new).split("\n")
    else:
        urls = [rules.AKT + ISSUES[spec["issue"]].get(slug, ISSUES[spec["issue"]].get("akt")), rules.issue_url(spec["issue"])]
        lines, _ = gazette(folder, spec["issue"], offline, spec.get("printed", []))
    articles = standards(lines) if slug == STANDARDS else split(body(lines))
    log: list[str] = []
    extra: list[dict] = []
    if "amending" in spec:
        texts = {}
        for issue in spec["amending"]:
            page, pdf = gazette(folder, issue, offline)
            page = in_print_order(page, pdf) if issue == "26/19" else page
            texts[issue] = squeeze(" ".join(page))
            urls += [rules.AKT + ISSUES[issue]["akt"], rules.issue_url(issue)]
        edits = json.loads((HERE / "amendments" / f"state-{slug}.json").read_text(encoding="utf8"))
        for edit in edits:
            for line in inserted(edit):
                if squeeze(line) not in texts[edit["by"].split()[0]]:
                    raise SystemExit(f"{edit['by']}: not in the amending act: {line!r}")
        log = amend.apply(articles, edits)
        extra = annexes(page) if slug == DIPLOMA else []
    entries = articles + extra
    if fetch_act.count_articles(entries) != spec["articles"]:
        raise SystemExit(f"{slug}: {fetch_act.count_articles(entries)} articles")
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    meta = {
        "title": spec["title"], "jurisdiction": "state", "rank": spec.get("rank", "bylaw"),
        "gazette": "Službeni glasnik BiH " + ", ".join([spec["issue"], *spec.get("amending", [])]),
        "source_urls": urls,
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at") else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": spec["articles"],
        "published": {"issue": spec["issue"], "date": ISSUES[spec["issue"]]["date"],
                      "source": f"act list of Službeni glasnik BiH {spec['issue']} on sluzbenilist.ba (gazette_toc.py, {spec.get('in', 'MH-3006')})"},
        "notes": spec["notes"] + ([f"Amendments applied by amend.py (edits in scripts/corpus/amendments/state-{slug}.json): " + "; ".join(log) + "."]
                                  if log and len(log) < 20 else []),
    }
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for entry in entries:
            out.write(json.dumps(entry, ensure_ascii=False) + "\n")
    (folder / "domains.json").write_text(json.dumps({"domains": spec["domains"], "reviewed_in": spec.get("in", "MH-3006")}, ensure_ascii=False, indent=2) + "\n",
                                         encoding="utf8")
    print(f"corpus/state/{slug}: {len(entries)} entries, {len(log)} edits")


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
