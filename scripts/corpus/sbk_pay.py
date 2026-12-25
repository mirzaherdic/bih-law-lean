#!/usr/bin/env python3
"""Ingests the law of Srednjobosanski kanton on pay and fees in the bodies of government (MH-2078).

  python3 scripts/corpus/sbk_pay.py [--offline]

Zakon o platama i naknadama u organima vlasti Srednjobosanskog kantona, Službene novine Srednjobosanskog kantona 12/25 (item 1225, 52 articles): the
whole issue on the Government's site, Bosnian edition, only the law's pages read. The articles are made by canton_pay.split: the division titles (TITLES)
and the pay tables (TABLES, 'grade | post | coefficient', one line per grade) are typed here and must equal the page's text letter for letter once
spaces, hyphens and '|' are taken out. --offline uses the file in the act's raw/ folder.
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

import canton_pay  # noqa: E402
import sbk_spatial as sbk  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402

JURISDICTION = "canton-srednjobosanski"
SLUG = "zakon-o-platama-i-naknadama-u-organima-vlasti-srednjobosanskog-kantona"
TITLE = "Zakon o platama i naknadama u organima vlasti Srednjobosanskog kantona"
URL = "https://www.sbk-ksb.gov.ba/media/documents/novine%2012%20slz.pdf"
SHA256 = "b2a1c5c925106008bd0670f3eca4e1bda79f2455b814ffa6c85e33a05ca499e4"
PAGES = (0, 11)   # 0-based

# (level, title, lines it is printed on). DIO and POGLAVLJE go to `part`, Odjeljak to `section` (levels()).
TITLES = [
    ("part", "DIO PRVI. OSNOVNE ODREDBE", 1),
    ("part", "DIO DRUGI. PLATE I NAKNADE IZABRANIH DUŽNOSNIKA, NOSILACA IZVRŠNIH FUNKCIJA, SAVJETNIKA U ORGANIMA ZAKONODAVNE I IZVRŠNE VLASTI "
             "KANTONA TE KANTONALNOG PRAVOBRANIOCA I ZAMJENIKA KANTONALNOG PRAVOBRANIOCA", 6),
    ("section", "POGLAVLJE I. Plata", 1),
    ("section", "POGLAVLJE II. Naknade", 1),
    ("part", "DIO TREĆI. PLATE I NAKNADE DRŽAVNIH SLUŽBENIKA I NAMJEŠTENIKA", 2),
    ("section", "POGLAVLJE III. Osnovna plata", 1),
    ("section", "Odjeljak A. Dodaci na platu", 1),
    ("section", "Odjeljak B. Naknade", 1),
    ("section", "Odjeljak C. Iznos plate pripravnika i naknade lica na stručnom osposobljavanju bez zasnivanja radnog odnosa", 1),
    ("section", "Odjeljak D. Obračun i isplata plate", 1),
    ("part", "DIO ČETVRTI. NADZOR NAD PRIMJENOM OVOG ZAKONA", 2),
    ("part", "DIO PETI. KAZNENE ODREDBE", 1),
    ("part", "DIO ŠESTI. PRIJELAZNE I ZAVRŠNE ODREDBE", 1),
]
HEAD = canton_pay.HEAD
TABLES = {
    "čl. 9": [
        HEAD,
        "I. | predsjedavajući Skupštine Kantona premijer Kantona | 9,80",
        "II. | zamjenik predsjedavajućeg Skupštine Kantona | 9,30",
        "III. | ministar u Vladi Kantona | 9,30",
        "IV. | predsjednik kluba u Skupštini Kantona | 7,00",
        "V. | zastupnik u Skupštini Kantona | 6,80",
        "VI. | kantonalni pravobranilac | 7,60",
        "VII. | zamjenik kantonalnog pravobranioca | 7,00",
        "VIII. | savjetnik predsjedavajućeg Skupštine Kantona i savjetnik zamjenika predsjedavajućeg Skupštine Kantona savjetnik premijera Kantona | 5,70",
    ],
    "čl. 20": [
        HEAD,
        "I. | - sekretar Vlade Kantona - sekretar Skupštine Kantona | 6,50",
        "II. | - rukovodilac samostalne kantonalne uprave i samostalne kantonalne upravne organizacije - rukovodilac službe i ureda koje osniva Vlada Kantona "
        "- sekretar Kantonalnog suda u Novom Travniku - sekretar općinskog suda - sekretar/arhivar u Kantonalnom tužilaštvu Srednjobosanskog kantona "
        "- sekretar kantonalnog ministarstva - sekretar samostalne kantonalne uprave | 6,20",
        "III. | - pomoćnik kantonalnog ministra - pomoćnik predsjednika Kantonalnog suda u Novom Travniku - pomoćnik rukovodioca samostalne kantonalne uprave "
        "- sekretar samostalne kantonalne upravne organizacije | 5,70",
        "IV. | - rukovodilac kantonalnog organa uprave i kantonalne upravne organizacije koja se nalazi u sastavu kantonalnog ministarstva "
        "- pomoćnik rukovodioca kantonalne upravne organizacije - glavni kantonalni inspektor - rukovodeći državni službenik u uredu i službi koje osniva Vlada Kantona "
        "- stručni savjetnik – pomoćnik tužioca u Kantonalnom tužilaštvu Srednjobosanskog kantona - sudski stručni saradnik u Kantonalnom sudu u Novom Travniku "
        "- interni revizor | 5,20",
        "V. | - pomoćnik rukovodioca kantonalne uprave i kantonalne upravne organizacije u sastavu kantonalnog ministarstva, "
        "- sekretar kantonalne uprave i kantonalne upravne organizacije u sastavu kantonalnog ministarstva, | 4,85",
        "VI. | - rukovodilac osnovne organizacione jedinice kojom ne rukovodi rukovodeći državni službenik | 4,60",
        "VII. | - rukovodilac unutrašnje organizacione jedinice | 4,50",
        "VIII. | - kantonalni inspektor | 4,30",
        "IX. | - stručni savjetnik | 4,10",
        "X. | - viši stručni saradnik | 3,90",
        "XI. | - stručni saradnik | 3,70",
    ],
    "čl. 21": [
        HEAD,
        "I. | - šef unutrašnje organizacione jedinice (VŠS) | 3,20",
        "II. | - viši samostalni referent (VŠS) | 3,10",
        "III. | - samostalni referent (VŠS) | 3,00",
        "IV. | - šef unutrašnje organizacione jedinice (SSS) | 2,80",
        "V. | - viši referent (SSS) i VKV radnik | 2,70",
        "VI. | - referent (SSS) i KV radnik III i IV stepena | 2,60",
        "VII. | - pomoćni radnik i nekvalificirani radnik (NK radnik) | 1,85",
    ],
}

# The dash list of čl. 35 st. (2), one item a line (canton_pay.split reads only '– ' as a list mark).
INDENTS = {old: old.replace(" - ", "\n- ") for old in ("smatraju se: - bračni", "domaćinstvu; - dijete", "dob); - roditelji", "usvojitelji); - braća")}

NOTES = [
    "Published in 12/25 (26. 11. 2025, item 1225; Bosnian text on 0-based pages 2 to 10 of the file; adopted by the Assembly at its XXIV session on 19. 11. 2025, Broj: 01-02-1273/25; "
    "promulgated by the Ukaz of the same day, item 1224). In force on the eighth day after its publication, 4. 12. 2025 (čl. 52).",
    "Čl. 50 ends the law of the same title of 2012 (2/12, 3/12 - correction, 5/14, 7/14 - correction, 12/15, 15/17, 2/19 and 5/24), which is not in the corpus.",
    "The base and the point of čl. 5 are in the canton's law on the execution of the budget: for 2026 čl. 21 st. (2), 500,00 KM from 1. 7. 2026 (480 KM before).",
    "Printed as published: čl. 9 has a paragraph '(2)' and no '(1)' above its table; čl. 2 item i) has its quotation marks around the wrong words; čl. 5 st. (2) 'izvšavanju'; čl. 6 st. (5) 'odredit'; "
    "čl. 8 title 'u obavljaju'; čl. 47 item c) 'naknada' for 'naknade'; čl. 47 item a) names čl. 6 for the pay of a post, which čl. 19 gives.",
    "The tables of čl. 9, 20 and 21 are printed as tables: one line per grade, cells joined by ' | '; two or more posts of a grade stand in one cell, as on the page.",
    "Amendment check (2026-12-25, MH-2078): the texts of 13/25 and 1/26 to 15/26 hold no act amending, correcting or ending it.",
    "Bosnian edition; the Croatian and Serbian ones were not compared. Signature left out.",
]


def levels(articles: list[dict]) -> None:
    """canton_pay.split keeps one title under the part: a POGLAVLJE joins the part, an Odjeljak stays the section."""
    part = chapter = ""
    for a in articles:
        if a["part"] != part:
            part, chapter = a["part"], ""
        section = a.pop("section", "")
        if section.startswith("POGLAVLJE"):
            chapter, section = section, ""
        a["part"] = f"{part} / {chapter}" if chapter else part
        if section:
            a["section"] = section


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    raw = usk.fetch(URL, folder / "raw" / "sn-sbk-12-25.pdf", args.offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != SHA256:
        raise SystemExit(f"12/25: SHA-256 {digest}, expected {SHA256}")
    lines, hyphens = usk.joined_lines(sbk.some_pages(raw, *PAGES), breaks=sbk.BREAKS)
    start = lines.index(TITLES[0][1])
    end = next(i for i in range(start, len(lines)) if usk.SIGNATURE.match(lines[i]))
    if not lines[end].endswith("01-02-1273/25"):
        raise SystemExit(f"unexpected signature: {lines[end]!r}")
    act = {"titles": TITLES, "tables": TABLES, "after_table": "(2) ", "spaces": INDENTS}
    articles = canton_pay.split(act, lines[start:end])
    if count_articles(articles) != 52 or check_sequence(articles):
        raise SystemExit(f"{count_articles(articles)} articles, expected 52; {check_sequence(articles)[:5]}")
    levels(articles)
    ordered = [{k: a[k] for k in ("article", "part", "section", "heading", "paragraphs") if a.get(k)} for a in articles]
    path = folder / "meta.json"
    previous = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta = {
        "title": TITLE, "jurisdiction": JURISDICTION, "rank": "law",
        "gazette": "Službene novine Srednjobosanskog kantona 12/25", "source_urls": [URL],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "notes": NOTES,
        "published": {"issue": "12/25", "date": "2025-11-26", "source": "the issue's masthead ('26. novembra 2025. … Godina XXIX. Broj 12')"},
    }
    meta.update({key: previous[key] for key in ("norms_partial", "validity") if key in previous})
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in ordered), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {len(articles)} articles; hyphens at line ends: {hyphens}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
