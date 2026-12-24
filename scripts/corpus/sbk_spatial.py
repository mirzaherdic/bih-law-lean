#!/usr/bin/env python3
"""Ingests the spatial planning and construction laws of Srednjobosanski kanton (roadmap phase 5; MH-199) from
Službene novine Srednjobosanskog kantona.

  python3 scripts/corpus/sbk_spatial.py [--offline]

The canton has two laws where most cantons have one (MH-199; corpus/sources/canton-srednjobosanski.md, "SBK: spatial
planning and construction"):

  * Zakon o prostornom uređenju, 11/14 (item 408; 120 articles; čl. 118 repeals the Zakon o prostornom uređenju 11/05),
    with the Zakon o izmjeni i dopuni Zakona o prostornom uređenju 1/25 (item 8: a new čl. 60 st. (4), čl. 116
    replaced) applied by amend.py (scripts/corpus/amendments/canton-srednjobosanski-zakon-o-prostornom-uredjenju.json);
  * Zakon o građenju, 10/14 (84 articles; čl. 83 repeals the Zakon o građenju 11/05), with the Zakon o dopunama Zakona
    o građenju 1/25 (item 6: solar panels on the roof of an existing building; čl. 31, 50, 51, 54, 81) applied by
    amend.py (scripts/corpus/amendments/canton-srednjobosanski-zakon-o-gradjenju.json).

No consolidated text has been published. 1/25 cites the base texts as '11/14' and '10/14' alone.

Source: the whole issues on the Government's site (sbk-ksb.gov.ba, 'Dokumenti → Službene novine'), the Bosnian
edition. 10/14 and 11/14 are Word-made PDFs (made in April 2018) of one column with a text layer (ToUnicode); the file
of 10/14 prints no masthead, no Ukaz and no item numbers (it holds three laws one after another: the Zakon o nabavci,
držanju i nošenju oružja i municije, a text of the Zakon o prostornom uređenju, and the Zakon o građenju); 11/14 has its
masthead ('Broj 11', 'septembra 2014.'). The reading is usk_education.py's (MH-148): lines joined into paragraphs, a
hyphen at a line end kept (these files divide no word at a line end: every such hyphen joins a compound, listed in
`compounds`), the act cut from its title to the signature ('Broj:'), lines broken at a page end rejoined, the articles
split with fetch_act.split_articles. Two-letter items 'lj)' and 'nj)' start a line of their own on the page (read on
the page: they stand at the left edge of the items, x = 93.6), which the layout step does not know: they are `breaks`.
Every word the edits insert is checked to be in the amending act's text in 1/25 (usk_education.check_inserted).

--offline uses the issues already in each act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import io
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-srednjobosanski"
GAZETTE_NAME = "Službene novine Srednjobosanskog kantona"
SITE = "https://www.sbk-ksb.gov.ba"

# Each issue: its path on the site, the file name in raw/ and the SHA-256 of the file read.
ISSUES = {
    "10/14": {"path": "/media/documents/sluzbene/2014/bosanski_jezik_sluzbene_novine_10_2014.pdf",
              "file": "sn-sbk-10-2014.pdf",
              "sha256": "111311ccbe4d51be67c3948f03ac953d7d1f7c99b624f83ba1a54a13d45fa176"},
    "11/14": {"path": "/media/documents/sluzbene/2014/bosanski_jezik_sluzbene_novine_11_2014.pdf",
              "file": "sn-sbk-11-2014.pdf",
              "sha256": "b6198d2299945a5b65d66311d1b69afb00c96821e321ee15383393a4b7e75b44"},
    "1/25": {"path": "/media/documents/novine%202025-1.pdf",
             "file": "sn-sbk-01-2025.pdf",
             "sha256": "26c2fc860781d50acf8167c91b2883587d6d879f4fcfde9a0a17ea4e704318c1"},
}

ACTS = {
    "zakon-o-prostornom-uredjenju": {
        "title": "Zakon o prostornom uređenju",
        "issue": "11/14", "item": "408",
        # the line the act is cut after (its item number), then its title's first line
        "after": "408", "start": "Z A K O N", "expected": 120,
        # the line-end hyphens of the act, each joining a compound ('prostorno-funkcionalnu' and 'prostorno-planskim'
        # are printed so inside a line elsewhere in the act, 'zoning-plana' is the act's word for the zoning plan)
        "compounds": ["prostorno-funkcionalnu", "prostorno-planskim", "zoning-plana;"],
        # line starts read otherwise than the text layer gives them: 'Član10.' (the heading of čl. 10, printed with no
        # space: it heads the article like every other 'Član N.'); '??(3)' (čl. 38: two question marks drawn before the
        # paragraph number at the top of page 12, a character the Word file could not print; left out, so that
        # st. (3) is a paragraph of its own)
        "fixes": [("Član10.", "Član 10."), ("??(3) Zainteresovane", "(3) Zainteresovane")],
        # article titles printed over two centred bold lines, which the reader joins to the paragraph after them:
        # split off again (čl. 108, read on page 29)
        "headings": ["(Krivično djelo – donošenje rješenja i drugih akata protivno dokumentima prostornog uređenja)"],
        "amendment": {"issue": "1/25", "item": "8", "pages": (191, 194), "after": "Broj: 01-02-1504/24",
                      "title": "Zakon o izmjeni i dopuni Zakona o prostornom uređenju"},
    },
    "zakon-o-gradjenju": {
        "title": "Zakon o građenju",
        "issue": "10/14", "item": None,
        # the file of 10/14 prints no item numbers: the act is cut after the signature of the law before it
        "after": "Broj: 01-02-328/14 PREDSJEDAVAJUĆI SKUPŠTINE Datum: 17.7.2014 Travnik Josip Kvasina, s. r.",
        "start": "Z A K O N", "expected": 84,
        "compounds": ["tehničko-tehnološku"],
        "fixes": [],
        "headings": [],
        "amendment": {"issue": "1/25", "item": "6", "pages": (191, 194), "after": "Broj: 01-02-1502/24",
                      "title": "Zakon o dopunama Zakona o građenju"},
    },
}

BREAKS = ("lj) ", "nj) ", "dž) ")


def issue_url(number: str) -> str:
    return SITE + ISSUES[number]["path"]


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    raw = usk.fetch(issue_url(number), folder / "raw" / ISSUES[number]["file"], offline)
    digest = hashlib.sha256(raw).hexdigest()
    expected = ISSUES[number]["sha256"]
    if expected and digest != expected:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {expected}")
    return raw


def cut(lines: list[str], after: str, start: str) -> list[str]:
    at = lines.index(after)
    first = next(i for i in range(at + 1, len(lines)) if lines[i] == start)
    end = next(i for i in range(first, len(lines)) if usk.SIGNATURE.match(lines[i]))
    return lines[first:end]


def act_articles(raw: bytes, act: dict) -> tuple[list[dict], dict]:
    lines, hyphens = usk.joined_lines(raw, breaks=BREAKS)
    lines = cut(lines, act["after"], act["start"])
    fixed = []
    for old, new in act["fixes"]:
        found = [i for i, line in enumerate(lines) if line.startswith(old)]
        if len(found) != 1:
            raise SystemExit(f"{act['title']}: a line starting {old!r} found {len(found)} times")
        lines[found[0]] = new + lines[found[0]][len(old):]
        fixed.append(f"{old!r} read as {new!r}")
    lines, dropped, joined = usk.rejoin(lines, hyphens, breaks=BREAKS)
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
    # lettered_titles: divisions titled "A. Kantonalna ministarstva" (sbk_administration.py)
    articles = usk.unmask(split_articles(usk.mask(lines), lettered_titles=act.get("lettered_titles", False)))
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{act['title']}: {problems[:5]}")
    return articles, {"dropped": dropped, "joined": joined, "kept": kept, "fixed": fixed}


def some_pages(raw: bytes, first: int, end: int) -> list:
    """pdf_text.page_lines of the pages first … end - 1 (0-based) only: issue 1/25 has 728 pages, and the amending laws
    are on three of them."""
    reader = usk.pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    interpreter = usk.pdf_text.PageReader(reader, None, True)
    pages = []
    for page in reader.pages[first:end]:
        box = page.mediabox
        pages.append((float(box.bottom), float(box.top), usk.pdf_text.to_lines(interpreter.page(page), usk.pdf_text.SPACE_GAP)))
    return pages


def amending_text(raw: bytes, amendment: dict) -> str:
    """The amending law's text in 1/25 (the Bosnian part of the issue, pages 192–194), from its title to its
    signature, whitespace collapsed: the law follows the Ukaz promulgating it, whose signature line is `after`."""
    lines, _ = usk.joined_lines(some_pages(raw, *amendment["pages"]))
    return " ".join(" ".join(cut(lines, amendment["after"], "Z A K O N")).split())


NOTES = {
    "zakon-o-prostornom-uredjenju": [
        "Original text: Službene novine Srednjobosanskog kantona 11/14 (item 408; adopted by the Assembly of the canton "
        "at its XXXVI session on 16. 7. 2014, Broj: 01-02-328/14 of 17. 7. 2014; promulgated by the Ukaz of the "
        "Assembly's chair of 17. 7. 2014, item 407, Broj: 01-02-327/14). The issue's masthead gives 'Broj 11' and "
        "'septembra 2014.' with no day, so `published` is left out. The law enters into force on the eighth day after "
        "its publication (čl. 120); on that day the Zakon o prostornom uređenju (Službene novine SBK 11/05) ceases to "
        "apply (čl. 118).",
        "The file of issue 10/14 on the Government's site also holds a text of this law under the same number "
        "(01-02-328/14, dated 17.7.2014), with no Ukaz and no item number; its wording differs from 11/14 in many "
        "sentences (a language edit: 'Ovim zakonom … uređuju se:' / 'uređuju se načela …', 'osobito' / 'izuzetno "
        "vrijednim', 'objavljivanja' / 'objave' in čl. 120, and others). The amending law 1/25 cites the law as "
        "'broj 11/14' alone, so 11/14 is read here; the 10/14 text was not used.",
        "Amended by the Zakon o izmjeni i dopuni Zakona o prostornom uređenju, 1/25 (item 8; Assembly, XVII session, "
        "18. 12. 2024, Broj: 01-02-1505/24; promulgated by the Ukaz of 18. 12. 2024, item 7; issue of 6. 1. 2025): its "
        "čl. 1 adds čl. 60 st. (4) (no urban planning consent for solar panels on the roof of an existing building up to "
        "23 kW or for own needs), its čl. 2 replaces čl. 116 (procedures for urban planning consent and location "
        "information begun before its entry into force). It enters into force on the eighth day after its publication "
        "(its čl. 3): 14. 1. 2025.",
        "Language edition: the gazette prints the canton's acts in Bosnian, Croatian and Serbian; the files of 2014 on "
        "the Government's site hold the Bosnian edition only ('bosanski_jezik_sluzbene_novine_…'), which is read here. "
        "Issue 1/25 holds the editions one after another; the Bosnian one is read.",
    ],
    "zakon-o-gradjenju": [
        "Original text: Službene novine Srednjobosanskog kantona 10/14 (adopted by the Assembly of the canton at its "
        "XXXVI session on 16. 7. 2014 (the session of the Zakon o prostornom uređenju, 11/14), Broj: 01-02-330/14 of "
        "17. 7. 2014). The file of 10/14 on the Government's site prints no masthead, no Ukaz and no item numbers, so "
        "the issue's date is not given (`published` is left out); the law was signed on 17. 7. 2014. It enters into "
        "force on the eighth day after its publication (čl. 84); on that day the cantonal Zakon o građenju (Službene "
        "novine SBK 11/05; printed 'Zakon o građenu') ceases to apply (čl. 83).",
        "Amended by the Zakon o dopunama Zakona o građenju, 1/25 (item 6; Assembly, XVII session, 18. 12. 2024, Broj: "
        "01-02-1503/24; promulgated by the Ukaz of 18. 12. 2024, item 5; issue of 6. 1. 2025; the Croatian edition is "
        "titled 'Zakon o dopunama Zakona o gradnji'): solar panels on the roof of an existing building of an installed "
        "power over 23 kW whose area does not exceed the roof's (čl. 31 st. (1) tač. n), st. (3), (4); čl. 50 st. (2); "
        "čl. 51 st. (1) and st. (2) tač. a); čl. 54 st. (3); čl. 81 st. (2)). It enters into force on the eighth day "
        "after its publication (its čl. 6): 14. 1. 2025.",
        "Language edition: the file of 10/14 holds the Bosnian edition only, which is read here; in 1/25 the Bosnian "
        "edition is read.",
        "Čl. 81 had one unnumbered paragraph; 1/25 čl. 5 adds 'stav (2)' after 'stav (1)', so the article has an "
        "unnumbered first paragraph and a paragraph '(2)' (kept as the amending act writes it).",
    ],
}

AMENDMENT_CHECK = (
    "Amendment check (2026-12-20, MH-199): the gazette's yearly chronological registers on the Government's site (2016, "
    "2020, 2021, 2022, 2023, 2024 and 2025, with a text layer) were searched for 'prostorn', 'građenj', 'gradnj' and "
    "'građevin': the only laws are the two amending laws 1/25 ('Zakon o dopunama Zakona o gradnji', 'Zakon o izmjenama "
    "Zakona o prostornom uređenju', 2025 register, issue 1, pages 432 and 433); the Government's Uredba o građevinama i "
    "zahvatima u prostoru značajnim za Srednjobosanski kanton (11/21; 12/25) is a bylaw. The text of every issue posted "
    "on the site (2013–2026) was searched for both titles and for amending laws "
    "({issues}): {found}"
)


def build(slug: str, offline: bool, check_note: str) -> int:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    raw = fetch(act["issue"], folder, offline)
    articles, report = act_articles(raw, act)
    if count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['expected']}")
    amendment = act["amendment"]
    raw_amendment = fetch(amendment["issue"], folder, offline)
    text = amending_text(raw_amendment, amendment)
    edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
    usk.check_inserted(edits, {amendment["issue"]: text})
    log = amend.apply(articles, edits)
    meta = {
        "title": act["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE_NAME} {act['issue']}, {amendment['issue']}",
        "source_urls": [issue_url(act["issue"]), issue_url(amendment["issue"])],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": NOTES[slug] + [
            "Text as extracted (scripts/corpus/sbk_spatial.py, reading the issue as scripts/corpus/usk_education.py "
            "does): the issue's text layer, lines joined into paragraphs, the enacting clause above the title and the "
            "signature below the last article left out. "
            + (f"Lines rejoined where the layout step broke a paragraph at a page end ({len(report['joined'])}): "
               + "; ".join(report["joined"]) + ". " if report["joined"] else "")
            + "Hyphens at line ends were kept: the file divides no word at a line end, so each such hyphen is a "
            f"compound's ({len(report['kept'])}): " + ", ".join(report["kept"]) + ". The two-letter items 'lj)' and "
            "'nj)' start lines of their own, as on the page."
            + (" Line starts read as the page shows them (see the recipe): " + "; ".join(report["fixed"]) + "."
               if report["fixed"] else "")
            + (" Article titles printed over two lines split off the paragraph after them: "
               + "; ".join(act["headings"]) + "." if act["headings"] else ""),
            check_note,
            "Edits applied: " + "; ".join(log) + ".",
        ],
    }
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity", "published"):
            if key in previous and key not in meta:
                meta[key] = previous[key]
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {len(articles)} articles, {len(log)} edits")
    return 0


CHECK_ISSUES = ("all 225 files linked from the page on 2026-12-20: the issues of 2013 (1, 2, 4, 5), 2014–2023, and "
                "those posted for 2024–2026, the latest 13/26; read with pdf_text.py; 2/17 parts II and III have no text "
                "layer")
CHECK_FOUND = ("the only amending laws are those of 1/25 (in the Bosnian, Croatian and Serbian editions); later acts "
               "cite the spatial planning law as '11/14' (2015–2024) and '11/14 i 1/25' (2025, e.g. the Government's "
               "Uredba of 12/25), the construction law as '10/14' (the Croatian edition: 'Zakon o gradnji … 10/14'); "
               "no authentic interpretation, correction or judgment of the Constitutional Court of the Federation on "
               "either law appears. Decisions of that Court published only in Službene novine FBiH were not searched.")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    note = AMENDMENT_CHECK.format(issues=CHECK_ISSUES, found=CHECK_FOUND)
    for slug in ACTS:
        build(slug, args.offline, note)
    return 0


if __name__ == "__main__":
    sys.exit(main())
