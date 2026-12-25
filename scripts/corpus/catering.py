#!/usr/bin/env python3
"""Ingests the laws on catering (ugostiteljska djelatnost) of the Federation and of Hercegovačko-neretvanski kanton
(MH-2060).

  python3 scripts/corpus/catering.py [--offline]

  * FBiH, 32/09: the PDF of the Federal Ministry of Environment and Tourism (fmoit.gov.ba), with a text layer
  * Hercegovačko-neretvanski kanton, 12/17: transcribed/ (the Ministry of Trade, Tourism and Environmental Protection,
    mtto.gov.ba, posts the gazette pages as a scan)

--offline reads the federal PDF from the act's raw/ folder. Sources: corpus/sources/fbih--business.md and
corpus/sources/canton-hercegovacko-neretvanski.md, MH-2060. Python 3 standard library and the vendored pypdf.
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
import fetch_act  # noqa: E402

SLUG = "zakon-o-ugostiteljskoj-djelatnosti"
TITLE = "Zakon o ugostiteljskoj djelatnosti"
FBIH_URL = ("https://fmoit.gov.ba/wp-content/uploads/dokumenti/"
            "Zakon-o-ugostiteljskoj-djelatnosti-bosanski-jezik-Sl.novine-br.32-09.pdf")
FBIH_SHA = "760e452dfcdf86dc25a210a8aff60f1a67195518093bf6eb4b472fb32a8b2160"
HNK = "canton-hercegovacko-neretvanski"
HNK_URL = "https://mtto.gov.ba/wp-content/uploads/2025/07/Zakon-o-ugostiteljskoj-djelatnosti-HNK-BOS.pdf"
HNK_TEXT = "canton-hercegovacko-neretvanski-zakon-o-ugostiteljskoj-djelatnosti-12-17.txt"
# paragraph numbers printed without the opening parenthesis: čl. 9 st. (5), čl. 28 st. (1)
HNK_NUMBERS = {"5) Nadležni organ odlukom": "(5) Nadležni organ odlukom", "1) Ministarstvo, na zahtjev": "(1) Ministarstvo, na zahtjev"}

FBIH_NOTES = [
    "As published in 32/09 of 11. 5. 2009; in force on the eighth day after publication (čl. 76). It ended the catering "
    "provisions of the Zakon o turističko-ugostiteljskoj djelatnosti 19/96, 28/03 (čl. 75).",
    "Source: the text posted by the Federal Ministry of Environment and Tourism (fmoit.gov.ba), the ministry that "
    "applies the law, in Bosnian and Croatian; not a gazette page.",
    "Amendment check (2026-12-25): the act lists of Službene novine FBiH 2001 to 100/26 (gazette_toc.py, titles with "
    "UGOSTITELJ, TURIS, TURIZ) show no act amending or ending it; issues that could not be read: 2012/072, 2018/090, "
    "2019/059, 2019/061, 2022/004, 2022/005. The lists of cases of the Constitutional Court of FBiH in "
    "documentation/maintenance/ (mh-1152, mh-1480) show no judgment on it.",
    "Some cantons have catering laws of their own (Hercegovačko-neretvanski 12/17, in this corpus; Zapadnohercegovački "
    "12/09, 12/11, 10/17, which the Constitutional Court of FBiH reviewed in U-10/26). On the federal list of the "
    "Ministry of Economy of Kanton 10 this law stands with no cantonal one beside it.",
    "Paragraphs are not numbered; they are cited by position.",
    "As printed: čl. 17 cites points 2 to 8 of čl. 16 st. 1, which has 7; čl. 66 'taka 3'; čl. 70 names čl. 65, 67 and "
    "68, not 66. The heading 'Člana 11.' is read as 'Član 11.'. Recipe: scripts/corpus/catering.py.",
]
HNK_NOTES = [
    "As published in 12/17 of 28. 12. 2017 (item 590, pp. 1–17; Broj: 02-01-XXIX-294/17, adopted 22. 12. 2017); in force "
    "the day after publication (čl. 77). It ended the law 3/11, 1/13, 9/15 (čl. 76).",
    "Source: the cantonal Ministry of Trade, Tourism and Environmental Protection (mtto.gov.ba, list of laws) posts the "
    "gazette pages as a scan with no text layer; transcribed by hand from the Bosnian edition "
    "(scripts/corpus/transcribed/, recipe scripts/corpus/catering.py) and read a second time against every page. Čl. 9 and the fines of čl. 62 to 65 were compared "
    "with the Croatian edition the same Ministry posts (Narodne novine HNŽ 12/17): the same hours and amounts.",
    "Amendment check (2026-12-25): the Ministry's list names no amendment, and neither do the Assembly's lists of adopted "
    "acts for 2018 to 2024; later lists are not posted and the gazette's issues are not free online.",
    "As printed: čl. 64 st. (1) 'iz člana 10. stav tačke od a) do v)', the paragraph number missing (Croatian edition: "
    "'stavak 1.'); čl. 64 a) and 66 d) 'ne utvrditi'; čl. 65 c) 'izvod iz kućnog ne istakne'; čl. 63 a) an unclosed "
    "parenthesis; čl. 66 a) cites 'tačke a. i b.'. The numbers of čl. 9 st. (5) and čl. 28 st. (1), printed '5)' "
    "and '1)', and of čl. 29 st. (2), printed '(2 )', are completed.",
]


def pdf(offline: bool) -> bytes:
    path = ROOT / "corpus/fbih" / SLUG / "raw" / "zakon-32-09.pdf"
    raw = path.read_bytes() if offline else fetch_act.download(FBIH_URL)[0]
    if hashlib.sha256(raw).hexdigest() != FBIH_SHA:
        raise SystemExit("the federal PDF has changed: compare it before ingesting")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def fbih(offline: bool) -> list[dict]:
    lines = fetch_act.lines_of(pdf(offline), "zakon-32-09.pdf", "application/pdf")
    end = next(i for i, line in enumerate(lines) if line.startswith("PREDSJEDAVAJUĆI"))
    out: list[str] = []
    for line in lines[:end]:
        if out and (out[-1].endswith("odredbe čl. od") or line == "PLOVNOM OBJEKTU"):   # broken inside a sentence, a title
            out[-1] += " " + line
        else:
            out.append("Član 11." if line == "Člana 11." else line)
    return fetch_act.split_articles(out, line_paragraphs=True)


def hnk() -> list[dict]:
    lines = []
    for line in (HERE / "transcribed" / HNK_TEXT).read_text(encoding="utf8").splitlines():
        if not line.startswith(("#", "===")):
            old = next((k for k in HNK_NUMBERS if line.startswith(k)), None)
            lines.append(HNK_NUMBERS[old] + line[len(old):] if old else line)
    return fetch_act.split_articles(lines)


def write(jurisdiction: str, gazette: str, url: str, published: dict, notes: list[str], articles: list[dict],
          expected: int, **extra) -> None:
    if fetch_act.count_articles(articles) != expected:
        raise SystemExit(f"{jurisdiction}: {len(articles)} articles, expected {expected}")
    folder = ROOT / "corpus" / jurisdiction / SLUG
    folder.mkdir(exist_ok=True)
    meta = {"title": TITLE, "jurisdiction": jurisdiction, "rank": "law", "gazette": gazette, "source_urls": [url],
            "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"), "consolidated": False,
            "articles": expected, "published": published, **extra, "notes": notes}
    path = folder / "meta.json"
    if path.exists():
        old = json.loads(path.read_text(encoding="utf8"))
        meta.update({k: old[k] for k in ("norms_partial", "validity") if k in old})
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles),
                                           encoding="utf8")
    print(f"{jurisdiction}/{SLUG}: {expected} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the federal PDF in raw/")
    args = parser.parse_args()
    write("fbih", "Službene novine Federacije BiH 32/09", FBIH_URL,
          {"issue": "32/09", "date": "2009-05-11", "source": "sluzbenilist.ba, act list of issue 32/09 (MH-2060)"},
          FBIH_NOTES, fbih(args.offline), 76, paragraphs_by_position=True)
    write(HNK, "Službene novine Hercegovačko-neretvanskog kantona 12/17", HNK_URL,
          {"issue": "12/17", "date": "2017-12-28", "source": "the issue's masthead on the scanned pages"},
          HNK_NOTES, hnk(), 77)
    return 0


if __name__ == "__main__":
    sys.exit(main())
