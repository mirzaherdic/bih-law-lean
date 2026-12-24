#!/usr/bin/env python3
"""Ingests the FBiH Zakon o računovodstvu i reviziji u Federaciji Bosne i Hercegovine (MH-611).

  python3 scripts/corpus/fbih_accounting.py [--offline] [--compare PDF]

Why: the FBiH Pravilnik o primjeni Zakona o porezu na dobit čl. 38 st. 1 asks for a reconciled statement of open items
(IOS) 'u skladu sa propisima o računovodstvu i reviziji Federacije', and finding BIH-0471 turns on what this law says
about the reconciliation of receivables (čl. 21-23).

Text: the Government of FBiH's copy of the law as published in Službene novine FBiH 15/21 (24. 2. 2021), linked from
the 2021 'Hronološki registar zakona' (fbihvlada.gov.ba/bs/…-u-2021-godini) as
http://80.65.161.138/bosanski/zakoni/2021/Zakoni/8-8.htm. That server does not answer from the runner; the same page is
served under fbihvlada.gov.ba/bosanski/zakoni/2021/Zakoni/8-8.htm (windows-1250 Word HTML, one <p> per paragraph or
list item), read with fbih_register.text_lines and split with fetch_act.split_articles. The signatures after čl. 140
are dropped.

--compare PDF checks the text word by word against the Tax Administration of FBiH's PDF of the law (pufbih.ba,
'Ostali propisi', 15/21, no amending act listed) and prints every difference (quotes and whitespace ignored).
Python 3 standard library (and the vendored pypdf for --compare).
"""
import argparse
import datetime as dt
import difflib
import json
import re
import sys
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_register  # noqa: E402
from fetch_act import ARTICLE, ROOT, USER_AGENT, check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "fbih"
SLUG = "zakon-o-racunovodstvu-i-reviziji-u-federaciji-bosne-i-hercegovine"
TITLE = "Zakon o računovodstvu i reviziji u Federaciji Bosne i Hercegovine"
GAZETTE = "Službene novine Federacije BiH 15/21"
URL = "https://fbihvlada.gov.ba/bosanski/zakoni/2021/Zakoni/8-8.htm"
ALSO = [
    "http://80.65.161.138/bosanski/zakoni/2021/Zakoni/8-8.htm",
    "https://fbihvlada.gov.ba/bs/hronoloski-registar-zakona-objavljenih-u-sluzbenim-novinama-federacije-bih-u-2021-godini",
    "https://www.pufbih.ba/v1/public/upload/zakoni/4ffff-zak-o-racunovodstvu-i-reviziji-u-fbih-bos..pdf",
]
SIGNATURE = "Predsjedavajući"
PUBLISHED = {"issue": "15/21", "date": "2021-02-24",
             "source": "Government of FBiH, 'Hronološki registar zakona objavljenih u Službenim novinama Federacije "
                       "BiH u 2021. godini': '«Službene novine Federacije BiH», broj 15/21 /24.2.2021./' (MH-611)"}

NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 15/21 of 24. 2. 2021; in force on "
    "the eighth day after publication (čl. 140). It repealed the Zakon o računovodstvu i reviziji u Federaciji Bosne i "
    "Hercegovine 83/09 (čl. 139, not ingested); bylaws made under 83/09 apply until the minister makes the new ones "
    "(čl. 138). It governs bookkeeping, accounting, financial statements and their audit, the Audit Chamber, quality "
    "control and public oversight of auditors, and the accounting and audit professions (čl. 1).",
    "Text: the Government of FBiH's register copy of the law as published (fbihvlada.gov.ba/bosanski/zakoni/2021/Zakoni/"
    "8-8.htm, Bosnian; the register links it under the old server 80.65.161.138, which does not answer from the runner, "
    "2026-12-19), not a gazette page; split by scripts/corpus/fbih_accounting.py. The Croatian page (8-8h.htm) was not "
    "used. The signatures of the two Speakers after čl. 140 are left out.",
    "Checked word by word (fbih_accounting.py --compare, MH-611) against the Tax Administration of FBiH's PDF of the law "
    "(pufbih.ba, 'Ostali propisi', '15/21'): the two agree except where the PDF prints 'brokerskodilerska', "
    "'Finansijskoinformatičkoj' and 'građanskopravna' (a line-end hyphen lost in the PDF text layer; the page prints "
    "'brokersko-dilerska', 'Finansijsko-informatičkoj', 'građansko-pravna') and adds 's. r.' to the signatures.",
    "Amendments: the Tax Administration lists 15/21 with no amending act (pufbih.ba regulations API, read 2026-12-19). "
    "AMENDMENT_CHECK",
    "Constitutional Court of FBiH (MH-1152; the Court's pages in the Internet Archive's copies, read 2026-12-24): "
    "U-26/22 of 30. 11. 2023 (pid=861) refused as unfounded the request of the Association of Municipalities and "
    "Cities that the law breaches local self-government; the opinion U-15/25 of 21. 10. 2025 (pid=990) says that "
    "the statements of a bank are audited under the Zakon o bankama and this law as special laws. No provision "
    "changed.",
    "Čl. 127 prints its third paragraph '(2)' again ('(2) Za radnje iz st. (1) i (2) ovog člana …', the fine for the "
    "responsible person), on the page and in the Tax Administration's PDF alike; kept as published.",
    "Bylaws: the law leaves the procedure of the inventory and of reconciling the book and the actual state to each "
    "legal person's internal general act and its decision on the inventory (čl. 22 st. 1); it delegates no bylaw on the "
    "inventory or on the reconciliation of receivables and liabilities (čl. 23). The bylaws it delegates to the "
    "minister (čl. 17 st. 8, 26 st. 3, 35 st. 1, 39 st. 3, 41 st. 9, 59 st. 6, 62 st. 7; listed in čl. 137) are the "
    "chart of accounts, the guidance on IFRS for SMEs, the registers, the content and form of financial statements, "
    "consolidation and audit licences; none was ingested.",
]


def fetch(url: str) -> bytes:
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=120) as response:
        return response.read()


def lines_of(raw: bytes) -> tuple[list[str], list[str]]:
    """The page's lines up to the signatures, with lines the page breaks inside a sentence joined (fbih_register.unwrap:
    only lines that start with a small letter; čl. 50 st. 1, 'aktivnostima pravnih lica' / 'radi provjere')."""
    lines = fbih_register.text_lines(raw)
    if SIGNATURE in lines:
        lines = lines[:lines.index(SIGNATURE)]
    return fbih_register.unwrap(lines, numbers=False)


def folder() -> Path:
    return ROOT / "corpus" / JURISDICTION / SLUG


def source(offline: bool) -> bytes:
    path = folder() / "raw" / "8-8.htm"
    if offline:
        return path.read_bytes()
    raw = fetch(URL)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def tokens(text: str) -> list[str]:
    text = re.sub(r"[„“”\"]", '"', text)
    return re.findall(r"\w+|[^\w\s]", text)


def compare(raw: bytes, pdf: Path) -> int:
    from pdf_text import pdf_lines  # noqa: PLC0415 (vendored pypdf only when needed)
    page = tokens(" ".join(fbih_register.text_lines(raw)))
    other = tokens(" ".join(pdf_lines(pdf.read_bytes(), ARTICLE)))
    differences = 0
    for op, i1, i2, j1, j2 in difflib.SequenceMatcher(None, page, other, autojunk=False).get_opcodes():
        if op != "equal":
            differences += 1
            print(f"{op}: page {' '.join(page[max(0, i1 - 4):i2 + 2])!r} | pdf {' '.join(other[max(0, j1 - 4):j2 + 2])!r}")
    print(f"{differences} differences in {len(page)} tokens")
    return differences


def build(offline: bool, amendment_check: str) -> None:
    raw = source(offline)
    lines, joins = lines_of(raw)
    articles = split_articles(lines)
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"irregular article sequence: {problems}")
    if any(SIGNATURE in p for a in articles for p in a["paragraphs"]):
        raise SystemExit("signature lines left in the text")
    notes = [n.replace("AMENDMENT_CHECK", amendment_check) for n in NOTES]
    notes.append("Lines the page breaks inside a sentence, joined (whitespace only): " + "; ".join(joins) + ".")
    meta = {
        "title": TITLE,
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": GAZETTE,
        "source_urls": [URL] + ALSO,
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": notes,
    }
    base = folder()
    if (base / "meta.json").exists():   # keep what later stages added
        old = json.loads((base / "meta.json").read_text(encoding="utf8"))
        for k in ("norms_partial", "validity"):
            if old.get(k):
                meta[k] = old[k]
    meta["published"] = PUBLISHED
    with (base / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{base.relative_to(ROOT)}: {meta['articles']} articles")


AMENDMENT_CHECK = (
    "The act lists of Službene novine FBiH 2021–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match "
    "RACUNOVODSTV --match POPIS --match USAGLAS, read 2026-12-19, MH-611) list the law (15/21, 24. 2. 2021: 'Ukaz o "
    "proglašenju Zakona o računovodstvu i reviziji u Federaciji Bosne i Hercegovine') and no amending act; issues whose "
    "page lists no act and whose PDF was not conclusive are not covered: 2022/004, 005. Of the Federal Ministry of "
    "Finance's acts under it they list only the Pravilnik o sadržaju i načinu vođenja registra kvalificiranih lica i "
    "registara pravnih lica i poduzetnika koji pružaju knjigovodstvene i računovodstvene usluge (28/21, amended 102/22) "
    "and the Pravilnik o dodatnom računovodstvenom izvještaju za privredna društva - Aneksu (92/22, 99/23); no act on "
    "the inventory or the reconciliation of receivables (the 'popis' entries are authorities' decisions appointing their "
    "own inventory commissions)."
)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the page in raw/ instead of downloading it")
    parser.add_argument("--compare", type=Path, metavar="PDF", help="compare with the Tax Administration's PDF")
    args = parser.parse_args()
    if args.compare:
        return 1 if compare(source(True), args.compare) > 5 else 0
    build(args.offline, AMENDMENT_CHECK)
    return 0


if __name__ == "__main__":
    sys.exit(main())
