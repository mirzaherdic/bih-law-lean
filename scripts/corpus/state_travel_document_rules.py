#!/usr/bin/env python3
"""Ingests the other state bylaws on travel documents, 45/09 to 59/14 (MH-1023).

  python3 scripts/corpus/state_travel_document_rules.py [--offline] [--only SLUG]

Twenty-one bylaws of the Ministry of Civil Affairs and of the Agency for Identification Documents (IDDEEA) under the Zakon o
putnim ispravama Bosne i Hercegovine, listed in state_travel_document_rules_acts.py:

  - the acts of 45/09 and 55/09 from IDDEEA's PDF copies (iddeea.gov.ba, 'Podzakonski akti'), which have a text layer
    pdf_text.py reads; sluzbenilist.ba lists these two issues without texts and their issue PDFs need a subscription;
  - the acts and amending acts of 2011-2017 from the free act pages of sluzbenilist.ba, each line compared, whitespace,
    quotation marks and dashes removed, with the free PDF of the whole issue.

Amendments are applied by amend.py from scripts/corpus/amendments/state-<slug>.json; every text an edit puts in is looked up in
the amending act's page. Forms printed after the signature are left out. --offline re-splits the originals in raw/.
Python 3 standard library only.
"""
import argparse
import datetime as dt
import functools
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
from state_travel_document_rules_acts import ACTS, AMENDING, ISSUES, notes  # noqa: E402

AKT = "https://www.sluzbenilist.ba/page/akt/"
END = re.compile(r"Broj \d\d[/-]")
# Lines the act page adds to the printed act (83/13, biometric data, after čl. 8).
PAGE_SLIPS = {"m: 24.10.2013. godine"}


def issue_url(issue: str) -> str:
    number, year = issue.split("/")
    return f"https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja={number}&NivoIzdavanja_FK=1&GodinaIzdanja=20{year}"


def squeeze(text: str) -> str:
    return re.sub(r"[\s\-–­\"“”„]", "", text)


def raw(folder: Path, name: str, url: str, offline: bool) -> bytes:
    path = folder / "raw" / name
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(fetch_act.download(url)[0])
    return path.read_bytes()


@functools.lru_cache(maxsize=None)
def printed(data: bytes) -> str:
    return squeeze(" ".join(pdf_text.pdf_lines(data)))


def page_lines(data: bytes) -> list[str]:
    """The act's lines on its page, from the enacting words to the line before the number and signature."""
    lines = fetch_act.lines_of(data, "akt.html", "text/html")
    first = next(i for i, line in enumerate(lines) if line.startswith("Na osnovu"))
    last = next(i for i, line in enumerate(lines) if i > first and END.match(line))
    return [line for line in lines[first:last] if line not in PAGE_SLIPS]


def gazette_page(folder: Path, akt: str, issue: str, offline: bool) -> list[str]:
    """An act page's lines, each checked against the PDF of its issue."""
    stem = issue.replace("/", "-")
    lines = page_lines(raw(folder, f"akt-{stem}.html", AKT + akt, offline))
    pdf = printed(raw(folder, f"{stem}.pdf", issue_url(issue), offline))
    for line in lines:
        if squeeze(line) not in pdf:
            raise SystemExit(f"{folder.name} {issue}: not in the issue's PDF: {line!r}")
    return lines


def title_lines(lines: list[str]) -> list[str]:
    """Puts an article title printed on the line of its text ('(Stupanje na snagu) Ovaj Pravilnik …') on a line of its own."""
    out: list[str] = []
    for line in lines:
        m = re.match(r"(\([^)\d][^)]*\)) (?=[A-ZČĆŽŠĐ])", line) if out and re.match(r"Član \d+\w?\.?$", out[-1]) else None
        out += [m[1], line[m.end():]] if m else [line]
    return out


def split(lines: list[str]) -> list[dict]:
    articles = [a for a in fetch_act.split_articles(title_lines(lines)) if a["article"].startswith("čl.")]
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, len(articles) + 1)]:
        raise SystemExit(f"unexpected articles: {[a['article'] for a in articles]}")
    return articles


def check_edits(edits: list[dict], texts: dict[str, str]) -> None:
    """Every text an edit puts in must stand in the amending act."""
    for edit in edits:
        new = [edit[k] for k in ("text", "new") if edit.get(k)] + edit.get("paragraphs", [])
        if edit["op"] == "insert_article":
            new += [edit["article"]["heading"], *edit["article"]["paragraphs"]]
        for line in "\n".join(edit.get("inserts", new)).split("\n"):
            if squeeze(line) not in texts[edit["by"].split()[0]]:
                raise SystemExit(f"{edit['by']}: not in the amending act: {line!r}")


def build(slug: str, offline: bool) -> None:
    spec = ACTS[slug]
    folder = fetch_act.ROOT / "corpus" / "state" / slug
    if "copy" in spec:
        urls = [spec["copy"]]
        lines = pdf_text.pdf_lines(raw(folder, "iddeea.pdf", spec["copy"], offline))
        lines = lines[:next(i for i, line in enumerate(lines) if END.match(line))]
    else:
        urls = [AKT + spec["akt"], issue_url(spec["issue"])]
        lines = gazette_page(folder, spec["akt"], spec["issue"], offline)
    articles = split(lines)
    if len(articles) != spec["articles"]:
        raise SystemExit(f"{slug}: {len(articles)} articles, expected {spec['articles']}")
    amending = AMENDING.get(slug, {})
    log: list[str] = []
    if amending:
        texts = {issue: squeeze(" ".join(gazette_page(folder, akt, issue, offline))) for issue, akt in amending.items()}
        edits = json.loads((HERE / "amendments" / f"state-{slug}.json").read_text(encoding="utf8"))
        check_edits(edits, texts)
        log = amend.apply(articles, edits)
        urls += [url for issue, akt in amending.items() for url in (AKT + akt, issue_url(issue))]
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    source = f"the act list of the issue on sluzbenilist.ba ('broj {spec['issue']} [{ISSUES[spec['issue']][1]}]')"
    meta = {
        "title": spec["title"], "jurisdiction": "state", "rank": "bylaw",
        "gazette": "Službeni glasnik BiH " + ", ".join([spec["issue"], *amending]),
        "source_urls": urls,
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at")
        else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": fetch_act.count_articles(articles),
        "published": {"issue": spec["issue"], "date": ISSUES[spec["issue"]][0], "source": source},
        "notes": notes(slug) + ([f"Amendments applied (edits in scripts/corpus/amendments/state-{slug}.json): "
                                 + "; ".join(log) + "."] if log else []),
    }
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"corpus/state/{slug}: {meta['articles']} articles, {len(log)} edits")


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
