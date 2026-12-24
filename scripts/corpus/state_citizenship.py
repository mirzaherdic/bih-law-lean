#!/usr/bin/env python3
"""Ingests the state law on citizenship of BiH and the state rulebook on the guarantee of citizenship (MH-1405).

  python3 scripts/corpus/state_citizenship.py [--offline]

- Zakon o državljanstvu Bosne i Hercegovine: the official consolidated text ('Službeni prečišćeni tekst') of 22/16;
- Pravilnik o izdavanju garancije u postupku sticanja državljanstva Bosne i Hercegovine: 7/14.

Both are free act pages of sluzbenilist.ba. As in state_identity_bylaws.py, whose helpers are used, every line is looked
up (whitespace, dashes and quotation marks removed) in the free PDF of the whole issue, and a line that differs fails
the run. The titles the law prints over groups of articles are kept as "section", its chapters as "part". --offline
re-splits the originals in raw/. Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fetch_act  # noqa: E402
import state_identity_bylaws as pages  # noqa: E402
from state_citizenship_notes import NOTES  # noqa: E402

LAW = "zakon-o-drzavljanstvu-bosne-i-hercegovine"
GUARANTEE = "pravilnik-o-izdavanju-garancije-u-postupku-sticanja-drzavljanstva-bosne-i-hercegovine"
TOC = "the gazette's act list (sluzbenilist.ba, read with gazette_toc.py, MH-1405)"
ACTS = {
    LAW: {
        "title": "Zakon o državljanstvu Bosne i Hercegovine", "rank": "law", "articles": 50, "issue": "22/16",
        "akt": "OqRXmg3Johz4nh78h77M8=",
        "gazette": "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, "
                   "76/09, 87/13)",
        "consolidation": {
            "status": "official", "by": "Parliamentary Assembly of Bosnia and Herzegovina",
            "by_bs": "Parlamentarna skupština Bosne i Hercegovine", "label": "Službeni prečišćeni tekst",
            "evidence": "official consolidated text ('Službeni prečišćeni tekst') established by the Parliamentary Assembly of BiH"},
        "published": {"issue": "4/97", "date": "1997-12-23", "source": TOC},
        "sections": ["Opći principi", "Sticanje državljanstva BiH porijeklom",
                     "Sticanje državljanstva BiH rođenjem na teritoriji Bosne i Hercegovine", "Usvojena djeca",
                     "Sticanje državljanstva BiH naturalizacijom", "Sticanje državljanstva BiH olakšanom naturalizacijom",
                     "Odricanje", "Otpust", "Oduzimanje", "Datum prestanka"]},
    GUARANTEE: {
        "title": "Pravilnik o izdavanju garancije u postupku sticanja državljanstva Bosne i Hercegovine", "rank": "bylaw",
        "articles": 7, "issue": "7/14", "akt": "OWxnIBCX1CU=", "gazette": "Službeni glasnik BiH 7/14",
        "published": {"issue": "7/14", "date": "2014-01-28", "source": TOC}, "sections": []},
}


def split(lines: list[str], sections: list[str]) -> list[dict]:
    """state_identity_bylaws.split, with the chapter ("POGLAVLJE I." and its title) and the section title above each article."""
    kept, over, part, section, i = [], {}, "", "", 0
    while i < len(lines):
        if lines[i].startswith("POGLAVLJE "):
            part, section = f"{lines[i]} - {lines[i + 1]}", ""
            i += 1
        elif lines[i] in sections:
            section = lines[i]
        else:
            if m := pages.ARTICLE.match(lines[i]):
                over[f"čl. {m[1]}"] = {k: v for k, v in (("part", part), ("section", section)) if v}
            kept.append(lines[i])
        i += 1
    return [{"article": a["article"], **over[a["article"]], **{k: v for k, v in a.items() if k != "article"}}
            for a in pages.split(kept)]


def build(slug: str, offline: bool) -> list[str]:
    act = ACTS[slug]
    folder = pages.ROOT / "corpus" / "state" / slug
    (folder / "raw").mkdir(parents=True, exist_ok=True)
    number, year = act["issue"].split("/")
    urls = {"akt.html": pages.AKT + act["akt"], "issue.pdf": pages.ISSUE.format(number, year)}
    for name, url in urls.items():
        if not offline:
            (folder / "raw" / name).write_bytes(fetch_act.download(url)[0])
    lines = pages.page_lines((folder / "raw" / "akt.html").read_bytes(), act["issue"])
    start = next(i for i, line in enumerate(lines) if line.startswith("POGLAVLJE ") or pages.ARTICLE.match(line))
    end = next(i for i, line in enumerate(lines) if i > start and pages.SIGNED.match(line))
    lines = lines[start:end]
    problems = pages.compare(slug, act["issue"], lines, (folder / "raw" / "issue.pdf").read_bytes())
    problems += [f"{slug}: section title not found: {s!r}" for s in act["sections"] if s not in lines]
    articles = split(lines, act["sections"])
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, act["articles"] + 1)]:
        problems.append(f"{slug}: unexpected articles {[a['article'] for a in articles]}")
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    now = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    meta = {"title": act["title"], "jurisdiction": "state", "rank": act["rank"], "gazette": act["gazette"],
            "source_urls": list(urls.values()), "fetched_at": old.get("fetched_at", now) if offline else now,
            "consolidated": "consolidation" in act}
    if "consolidation" in act:
        meta["consolidation"] = act["consolidation"]
    meta |= {"articles": fetch_act.count_articles(articles), "published": act["published"], "notes": NOTES[slug]}
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"corpus/state/{slug}: {meta['articles']} articles, {len(problems)} problems")
    return problems


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    offline = parser.parse_args().offline
    problems = [p for slug in ACTS for p in build(slug, offline)]
    print("\n".join(problems))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
