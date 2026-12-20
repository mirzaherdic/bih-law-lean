#!/usr/bin/env python3
"""Ingests the higher education law of Srednjobosanski kanton (roadmap phase 5; MH-193) from Službene novine SBK.

  python3 scripts/corpus/sbk_education.py [--offline]

The canton's education laws in force, found in the gazette's chronological registers, in the text of its issues and in
the legal bases of the Ministry's bylaws (MH-193; corpus/sources/canton-srednjobosanski.md, "Srednjobosanski kanton:
education laws"):

  * Zakon o visokom obrazovanju, 4/13 (item 105; adopted by the Assembly on 29 January 2013), no amending act to 13/26:
    ingested here, as published (the Bosnian edition);
  * Zakon o osnovnoj školi (Croatian edition: Zakon o osnovnom školstvu) 11/01, 17/04 and Zakon o srednjoj školi (Zakon o
    srednjem školstvu) 11/01, 17/04, 15/12: no copy with a text layer on an official site (the Ministry posts scans,
    the gazette site's archive starts in 2013); not ingested, filed as a follow-up for transcription.

Source: the whole issue 4/13 on the Government's site (sbk-ksb.gov.ba, 'Dokumenti → Službene novine'). The issue is a
Word-made PDF of one column with a text layer (ToUnicode), no running header and no page number; it prints the
Bosnian edition only. The reading is usk_education.py's: lines joined into paragraphs, a hyphen at a line end kept
(the issue divides no word at a line end: its only two such hyphens join compounds, 'materijalno-' / 'tehničkih' and
'ISSN-' / 'u'), the act cut from its title to the signature ('Broj:'), lines broken at a page end rejoined, the articles
split with fetch_act.split_articles.

--offline uses the issue already in the act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-srednjobosanski"
GAZETTE_NAME = "Službene novine Srednjobosanskog kantona"
SITE = "https://www.sbk-ksb.gov.ba"

# Each issue: its path on the site and the SHA-256 of the file read. The file of 4/13 prints no masthead (no issue
# date, no page header: its first page starts with the Ukaz, item 104), so the act's publication date is not recorded
# ('published' is left out; the issue holds Government acts of 7. 2. 2013, so it appeared on or after that day).
ISSUES = {
    "4/13": {"path": "/media/documents/sluzbene/2013/Slubene%20novine%20SBK%20br.4%20-%202013.pdf",
             "file": "sn-sbk-04-2013.pdf",
             "sha256": "cd51f8c379ce5b0461e074abc6aca83880448aa96e059991e61e09ebefa10e2d"},
}

ACTS = {
    "zakon-o-visokom-obrazovanju": {
        "title": "Zakon o visokom obrazovanju",
        "issue": "4/13", "number": "105", "start": "Z A K O N", "expected": 163,
        # the two hyphens at a line end, both joining a compound (read on the page): 'materijalno-tehničkih' (čl. 13
        # st. (2); printed so inside a line in čl. 19) and 'ISSN-u' (čl. 61; 'ISBN-u' before it on the same line)
        "compounds": ["materijalno-tehničkih", "ISSN-u)."],
        "continues": [],
        # article titles the issue prints over two centred bold lines, which the reader joins to the paragraph after
        # them (only a title on one line is kept apart): split off again (čl. 62, read on page 20)
        "headings": ["(Disciplinska odgovornost nosioca funkcije visokoškolske ustanove)"],
    },
}


def issue_url(number: str) -> str:
    return SITE + ISSUES[number]["path"]


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    raw = usk.fetch(issue_url(number), folder / "raw" / ISSUES[number]["file"], offline)
    digest = hashlib.sha256(raw).hexdigest()
    if ISSUES[number]["sha256"] and digest != ISSUES[number]["sha256"]:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {ISSUES[number]['sha256']}")
    return raw


def act_articles(raw: bytes, act: dict) -> tuple[list[dict], dict]:
    pages = usk.pdf_text.page_lines(raw, skip_white=True)
    lines, hyphens = usk.joined_lines(pages)
    lines = usk.cut(lines, act)
    lines, dropped, joined = usk.rejoin(lines, hyphens, tuple(act["continues"]))
    for heading in act["headings"]:
        found = [i for i, line in enumerate(lines) if line.startswith(heading + " ")]
        if len(found) != 1:
            raise SystemExit(f"{act['title']}: title {heading!r} found {len(found)} times before a paragraph")
        i = found[0]
        lines[i:i + 1] = [heading, lines[i][len(heading) + 1:]]
    text = "\n".join(lines)
    kept = sorted({f"{a}-{b}" for a, b in hyphens if f"{a}-{b}" in text})
    if kept != sorted(act["compounds"]):
        raise SystemExit(f"{act['title']}: line-end hyphens {kept}, listed {sorted(act['compounds'])}")
    articles = usk.unmask(split_articles(usk.mask(lines)))
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{act['title']}: {problems[:5]}")
    return articles, {"dropped": dropped, "joined": joined, "kept": kept, "headings": act["headings"]}


NOTES = {
    "zakon-o-visokom-obrazovanju": [
        "Original text, the current version: Službene novine Srednjobosanskog kantona 4/13 (item 105; adopted by the "
        "Assembly of the canton at its XXI session on 29. 1. 2013, Broj: 01-02-27/13; promulgated by the Ukaz of the "
        "Assembly's chair of 30. 1. 2013, item 104, Broj: 01-02-26/13). It enters into force on the eighth day after "
        "its publication (čl. 163); on that day the Zakon o univerzitetu (Službeni list SRBiH 39/90; Službeni list "
        "RBiH 3/93, 24/93, 13/94) and the Zakon o Sveučilištu (Narodni list HR-HB 32/94, 24/95, 38/95, 16/96, 44/96) cease "
        "to apply in the canton (čl. 160). No amending act, authentic "
        "interpretation or correction (see the amendment check). The file read prints no masthead, so the issue's "
        "date is not given (`published` is left out); the issue also holds acts of the Government adopted on "
        "7. 2. 2013 (items 110 ff.), so it appeared on or after that day.",
        "Language edition: the gazette prints the canton's acts in Bosnian, Croatian and Serbian; the file of 4/13 on "
        "the Government's site holds the Bosnian edition only, which is read here. The Ministry of Education posts a "
        "Word-made copy of the Croatian text ('Zakon-o-visokom-obrazovanju.pdf', 'Članak', 'Sabor Kantona'), not a "
        "gazette page; it was not used.",
    ],
}

AMENDMENT_CHECK = {
    "zakon-o-visokom-obrazovanju": (
        "Amendment check (2026-12-20, MH-193): the gazette's yearly chronological registers on the Government's site "
        "(2016, 2020, 2021, 2022, 2023, 2024 and 2025, with a text layer) list no act amending or interpreting the law; "
        "the text of every issue of 2013–2019 and of 2026 posted there (1/13, 2/13, 4/13, 5/13; 2014 and 2015 1–14 "
        "and 1–13; 2016–2019; 1/26 to 13/26; 104 files) was searched for the law's title: the Government's and the "
        "Ministry's acts cite it as '4/13' alone (e.g. 2/19, 14/19, 5/26, 6/26, 7/26, 8/26), the Government's work "
        "programmes (2/17, 2/18, 5/19) plan an amending law that does not appear in the issues read (to 13/26). Issues not on the site "
        "(3/13, 6/13 to the end of 2013; 2017's 2/17 parts II and III, which have no text layer) were not read; the "
        "later citations show no amending act. Decisions of the Constitutional Court of the Federation published only "
        "in Službene novine FBiH were not searched."),
}


def build(slug: str, offline: bool) -> int:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    issue = ISSUES[act["issue"]]
    raw = fetch(act["issue"], folder, offline)
    articles, report = act_articles(raw, act)
    if count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['expected']}")
    meta = {
        "title": act["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE_NAME} {act['issue']}",
        "source_urls": [issue_url(act["issue"])],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": NOTES[slug] + [
            f"Source: the whole issue {act['issue']} of {GAZETTE_NAME} (Bosnian edition) on the Government's site, "
            f"sbk-ksb.gov.ba ('Dokumenti → Službene novine', {SITE}/index.php/dokumenti): {issue_url(act['issue'])} "
            f"(SHA-256 {issue['sha256']}). Read 2026-12-20.",
            "Text as extracted (scripts/corpus/sbk_education.py, reading as scripts/corpus/usk_education.py): the "
            "issue's text layer (a Word-made PDF of one column, no running header or page number); the promulgation "
            "Ukaz and the enacting words above the title and the signature below the last article are left out.",
            f"Lines rejoined where the layout step broke a paragraph at a page end ({len(report['joined'])})"
            + (": " + "; ".join(report["joined"]) if report["joined"] else "") + ".",
            "Article titles printed over two lines and split off the paragraph after them: "
            + ", ".join(report["headings"]) + ".",
            "Hyphens at line ends: the issue divides no word at a line end; its two line-end hyphens join compounds "
            "and are kept: " + ", ".join(report["kept"]) + ".",
            AMENDMENT_CHECK[slug],
        ],
    }
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity"):
            if key in previous and key not in meta:
                meta[key] = previous[key]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles; joined {len(report['joined'])}")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the issue in the act's raw/ folder")
    args = parser.parse_args()
    status = 0
    for slug in ACTS:
        status = build(slug, args.offline) or status
    return status


if __name__ == "__main__":
    sys.exit(main())
