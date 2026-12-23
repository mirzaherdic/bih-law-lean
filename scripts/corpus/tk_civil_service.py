#!/usr/bin/env python3
"""Ingests the civil service law of Tuzlanski kanton (MH-932) from Službene novine Tuzlanskog kantona.

  python3 scripts/corpus/tk_civil_service.py [--offline]

  * Zakon o državnoj službi u Tuzlanskom kantonu, prečišćeni tekst: the consolidated text the Assembly's Legislative
    Commission (Zakonodavno-pravna komisija) established on 26. 7. 2024 and published in 11/24 (item 637, Serbian
    edition, Cyrillic). It covers the law 7/17 and the amending laws 10/17, 10/18, 14/18, 8/21, 10/22, 14/22, 17/23 and
    7/24 (its čl. 110); no later amending law was found to 14/26. Taken as published: no edit list.

The issue is read as tk_education.py reads them (MH-166): the text layer joined into paragraphs, the act cut from its
title ('З А К О Н') to the enacting clause of the next act, lines broken inside a sentence rejoined (REJOIN), and the
articles split. --offline uses the issue already in the act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import tk_education as tk  # noqa: E402
from fetch_act import count_articles  # noqa: E402

usk = tk.usk
SLUG = "zakon-o-drzavnoj-sluzbi-u-tuzlanskom-kantonu"
ISSUE = "11/24"
FILE = "2024/SluzbenenovineTKBR.11-2024.pdf"
MASTHEAD = "ГОДИНА 31 • ТУЗЛА, ЧЕТВРТАК, 8. АВГУСТ 2024. ГОДИНЕ • ИЗДАЊЕ НА СРПСКОМ ЈЕЗИКУ • БРОЈ 11"
SHA256 = "499fd7e52431483ea6af27d437fc43a08469619b6f577faa400c288b8e8658dc"
FIRST_ISSUE = "2017/Sluzbene%20novine%20TK%20br.%207%20-%202017.pdf"

# Lines the layout step breaks before a citation in parentheses or an item letter, which would read as a paragraph
# or a list item of its own (end of the line, start of the next).
REJOIN = (
    ("Државни службеник и лице из члана 9. ставови", "(2) и (3) овог закона дужни су"),        # čl. 30 st. (7)
    ("О правима и дужностима лица из члана 9. ставови", "(2) и (3) одлучује орган"),            # čl. 31 st. (9)
    ("прописаних у члану 10. став (1) тачке б) до", "к) овог закона, ако постоји"),              # čl. 33 st. (3)
    ("За вријеме одсуства с рада, у складу са ставовима (1),", "(4) и (6) овог члана"),          # čl. 53 st. (7)
)
ACT = {
    "title": "Закон о државној служби у Тузланском кантону",
    "issue": ISSUE, "item": "637", "expected": 111,
    "end": "На основу члана 61. Колективног уговора",
    "rejoin": REJOIN,
}
TITLE_LINES = ["О ДРЖАВНОЈ СЛУЖБИ У", "ТУЗЛАНСКОМ КАНТОНУ", "(пречишћени текст)"]
FIRST_PART = "ПОГЛАВЉЕ I - ОСНОВНЕ ОДРЕДБЕ"   # joined to the title by the layout step: put back on čl. 1–9


def masthead_printed(raw: bytes, masthead: str = MASTHEAD) -> bool:
    """Whether the issue's first page prints the masthead (in white on a coloured bar: skip_white off)."""
    import io
    pdf_text = usk.pdf_text
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    page = pdf_text.PageReader(reader, None, False).page(reader.pages[0])
    return any(masthead in " ".join(line.text.split()) for line in pdf_text.to_lines(page))


def build(offline: bool) -> int:
    folder = tk.ROOT / "corpus" / tk.JURISDICTION / SLUG
    url = tk.SITE + FILE
    raw = usk.fetch(url, folder / "raw" / tk.raw_name(ISSUE), offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != SHA256:
        raise SystemExit(f"{SLUG}: {ISSUE} has SHA-256 {digest}, expected {SHA256}")
    if not masthead_printed(raw):
        raise SystemExit(f"{SLUG}: masthead {MASTHEAD!r} not on the first page of {ISSUE}")
    lines, _ = tk.issue_lines(raw, ISSUE)
    title = lines.index(TITLE_LINES[0], lines.index(ACT["item"]))
    if lines[title:title + 5] != TITLE_LINES + [FIRST_PART, "Члан 1."]:
        raise SystemExit(f"{SLUG}: title lines {lines[title:title + 5]!r}")
    articles, report = tk.act_articles(raw, ACT)
    if count_articles(articles) != ACT["expected"]:
        raise SystemExit(f"{SLUG}: {count_articles(articles)} articles, expected {ACT['expected']}")
    for a in articles[:9]:
        if "part" in a:
            raise SystemExit(f"{SLUG}: {a['article']} already has part {a['part']!r}")
        a["part"] = FIRST_PART
        a.update({k: a.pop(k) for k in ("heading", "paragraphs") if k in a})   # key order of split_articles
    joined = [j for j in report["joined"] if "(пречишћени текст)" not in j]
    print(f"{SLUG}: {count_articles(articles)} articles; joined {len(joined)}; kept {report['kept']}")
    meta = {
        "title": ACT["title"],
        "jurisdiction": tk.JURISDICTION,
        "rank": "law",
        "gazette": f"{tk.GAZETTE_NAME} {ISSUE} – prečišćeni tekst",
        "source_urls": [url],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "published": {"issue": "7/17", "date": "2017-05-10",
                      "source": f"{tk.SITE}{FIRST_ISSUE} (masthead: 'ТУЗЛА, СРИЈЕДА 10. МАЈА 2017. ГОДИНЕ'), item 250"},
        "consolidated": True,
        "consolidation": {
            "status": "official",
            "by": "Assembly of Tuzlanski kanton (its Legislative Commission, Zakonodavno-pravna komisija)",
            "by_bs": "Zakonodavno-pravna komisija Skupštine Tuzlanskog kantona",
            "label": "(пречишћени текст)",
            "evidence": EVIDENCE,
        },
        "articles": count_articles(articles),
        "notes": NOTES + [
            "Text as extracted (scripts/corpus/tk_civil_service.py, the layout functions of tk_education.py): the "
            "issue's text layer; running headers and page numbers dropped; the Commission's enacting clause and "
            "signature above the title and the title's line '(пречишћени текст)' are left out.",
            f"Lines rejoined where the layout step broke a sentence ({len(joined)}): " + "; ".join(joined) + ".",
            "Hyphens at line ends kept, as compounds' (" + ", ".join(report["kept"]) + ").",
            CHECK,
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
            if key in previous:
                meta[key] = previous[key]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


EVIDENCE = "Законодавно-правна комисија Скупштине Тузланског кантона, на сједници одржаној 26.7.2024. godine утврдила је пречишћени текст"
NOTES = [
    "Official consolidated text (prečišćeni tekst): Službene novine Tuzlanskog kantona 11/24 (8. 8. 2024, Serbian "
    "edition, Cyrillic), item 637, p. 1429. Its enacting clause: 'На основу члана 19. Закона о измјенама и допунама "
    "Закона о државној служби у Тузланском кантону („Службене новине Тузланског кантона”, бр. 7/24) и чланова 171. и "
    "174. Пословника Скупштине Тузланског кантона („Службене новине Тузланског кантона”, бр. 13/19 и 5/20), "
    + EVIDENCE + " Закона о државној служби у Тузланском кантону.' (Број: 02-02-375-2/24; 'godine' in Latin letters, "
    "as printed).",
    "Acts consolidated (čl. 110 of the text): the law 7/17 (item 250) and the amending laws 10/17 (397), 10/18 (472), "
    "14/18 (673), 8/21 (437), 10/22 (438), 14/22 (675), 17/23 (980) and 7/24 (444). All nine were read in their issues "
    "(MH-932), to know which law wrote a provision and when it entered into force; the text itself is the official "
    "consolidation, taken as published, not compared with them word for word.",
    "Numbering: the consolidation gives the article 53a that 14/18 inserted the number 54 and moves every later article "
    "of 7/17 up by one (old čl. 54–100 are čl. 55–101), old čl. 100a (8/21) is čl. 102, čl. 103–108 are transitional "
    "articles of 8/21 (28, 29) and 7/24 (15–18), and čl. 109 is old čl. 101. The amending laws cite the old numbers: "
    "7/24 čl. 10 changed 'члан 84. став (1)', here čl. 85 st. (1), and čl. 106 of the text still calls it 'члана 84.'.",
    "Entry into force: 7/17 on 18. 5. 2017 (published 10. 5. 2017, its čl. 102: the eighth day); 10/17 on 7. 7. 2017 "
    "(published 6. 7. 2017, the next day); 10/18 on 21. 6. 2018 (published 13. 6. 2018, the eighth day); 14/18 on "
    "28. 9. 2018 (published 20. 9. 2018), applied from 1. 1. 2019; 8/21 on 11. 5. 2021 (the day of publication); 10/22 on "
    "21. 5. 2022 (published 20. 5. 2022, the next day); 14/22 on 2. 8. 2022 (published 25. 7. 2022); 17/23 on 11. 11. "
    "2023 (published 3. 11. 2023); 7/24 on 17. 5. 2024 (published 9. 5. 2024). Čl. 111: the consolidated text applies "
    "from its publication, and the validity of its provisions is the one the consolidated laws set.",
    "Kept as printed: čl. 80 st. (6) ends without a full stop; čl. 28 st. (6) and čl. 30 st. (5) close with a sentence on a "
    "line of its own, without a number; čl. 50 st. (1) 'одуство'; čl. 76 st. (1) 'радна мјеста'; čl. 84 st. (5) 'одребама'; "
    "čl. 85 st. (1) 'неспопјивост'; čl. 97 st. (2) 'Тузланског кантон'; čl. 98 st. (1) 'Тузлнског'; čl. 101 "
    "'Тузанског'; čl. 110 tač. е) 'измјенам'; čl. 111 'законим'; čl. 95 st. (1)–(6), (9) '2.000, 00'; čl. 95 st. (1)–(4) "
    "end with a semicolon.",
    "References left behind by the amendments, kept as printed: čl. 31 st. (10) grants an objection against the decision "
    "'из става (8)', where st. (8) is the Appeals Board's final decision and the appointing body decides under st. (9) "
    "(7/24 čl. 3 renumbered the paragraphs without changing the reference); čl. 95 st. (10) tač. б) cites čl. 31 st. (7) "
    "for the duty to carry out the Appeals Board's final decision, now st. (8) (7/24); čl. 95 st. (10) tač. д) cites "
    "čl. 42 st. (8) for sending the appointment decision to the Agency, now st. (11), and čl. 43 st. (5) cites the "
    "reserve list 'из члана 42. став (3)', now st. (5) and (6) (both since 8/21 čl. 10 inserted three paragraphs).",
    "Source: the whole issue 11/24 on the Assembly's site (skupstinatk.gov.ba, 'Službene novine TK', "
    f"/Dokumenti/sl_novine/{FILE}), downloaded on 2026-12-22 (SHA-256 {SHA256}).",
]
CHECK = (
    "Amendment check (2026-12-22, MH-932): the Assembly's chronological registers 2017–2025 were searched for the law's "
    "title: they list the ten acts named above and no later one (2025: none); the text of every issue of 2026 on the site "
    "(1/26 to 14/26; 15/26 to 19/26 return 404) was searched for the title in Latin and Cyrillic: no act amends the law, "
    "and 8/26 and 13/26 cite it as '11/24'. The pay law 2/25 cites it as '11/24' too. Not checked: issues after 14/26.")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    return build(args.offline)


if __name__ == "__main__":
    sys.exit(main())
