#!/usr/bin/env python3
"""Ingests the law on the survey and cadastre of land in force in the Federation of BiH (MH-1470).

  python3 scripts/corpus/fbih_land_cadastre.py [--offline]

Zakon o premjeru i katastru zemljišta, "Službeni list SRBiH" 14/78, taken over from the Socialist Republic, with the
Federation's Zakon o dopunama 61/22 applied by amend.py (scripts/corpus/amendments/fbih-<slug>.json). The sister law on
real property is built by fbih_cadastre.py, whose reader and gazette-page helper this script uses.

Sources: the page of laws of the Federal Administration for Geodetic and Property-Legal Affairs (fgu.com.ba), which
posts a scan of the law as adopted and the gazette page of 61/22. The scan was rendered by jbig2.py and transcribed by
hand (scripts/corpus/transcribed/). This script checks that the downloaded files are the ones that were read (SHA-256),
splits the transcription into articles and applies the edits, each inserted text checked word for word against the
gazette page. What is not in the text: meta.json, notes.

--offline uses the files already in the act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import usk_education as usk  # noqa: E402
from fbih_cadastre import JURISDICTION, SITE, gazette_text, lines_of  # noqa: E402
from fetch_act import count_articles, split_articles  # noqa: E402

SLUG = "zakon-o-premjeru-i-katastru-zemljista"
TITLE = "Zakon o premjeru i katastru zemljišta"
EXPECTED = 99
FIRST_PART = "I — OPŠTE ODREDBE"   # split_articles drops the title printed before the first article

FILES = {
    "14/78": {"file": "Zakon-o-premjeru-i-katastru-zemljista.pdf",
              "sha256": "2317fc9d933b4e4f2f74b694a10ec3d005f04ef36b1b09a077b95b3b0ecdb0e8"},
    "61/22": {"file": "Zakon-o-dopunama-zakona-o-premjeru-i-katastru-zemljista.pdf",
              "sha256": "1619c495791f6c307faf80a228720a3dd036c285a0622f29d2909e219c17f033"},
}

NOTES = [
    "NOT a complete text of the law in force. Four amending acts were not found on any official site and are not "
    "applied: \"Službeni list SRBiH\" 12/87 and 26/90, and \"Službeni list RBiH\" 4/93 (a decree with the force of "
    "law) and 13/94. The text is 14/78 as adopted with 61/22 applied. An advocate's compilation that lists all of "
    "them (advokat-prnjavorac.com) was compared word by word, as a check only, not as a source. It differs in "
    "substance in the fines: čl. 92 st. 1 3.000 to 25.000 dinars (here 50.000), čl. 92 st. 2 1.000 to 4.000 (here "
    "up to 3.000), čl. 93 300 to 1.000 (here 3.000); do not cite those amounts from here. In čl. 76 st. 1 it reads "
    "'Pod biljegama premjera' (14/78 prints 'oznakama' in both paragraphs) and in čl. 32 st. 3 'izmjene granice' "
    "('zamjene'); it does not say whether these are amendments or its own corrections, and 14/78 is kept. Its other "
    "differences are corrected misprints and spelling. That the four acts changed nothing else rests on that "
    "compilation, which is not official.",
    "Where it applies: only where no real property cadastre has been established. The Zakon o premjeru i katastru "
    "nekretnina (corpus/fbih/zakon-o-premjeru-i-katastru-nekretnina) keeps the earlier rules there until it is "
    "(čl. 198 st. 2), and where it is established this law ceases to apply, except čl. 97 (čl. 211). The "
    "Federation's Parliament amended this law in 2022 (61/22), and the Federal Administration for Geodetic and "
    "Property-Legal Affairs lists it among the laws in force.",
    "Base text: \"Službeni list SRBiH\" 14/78 as reprinted in the scan on fgu.com.ba (26 pages, printed 55–80), "
    "transcribed by hand from the rendered pages and compared word by word with the scan's OCR layer and with the "
    "compilation named above. The scan names neither the gazette issue nor its date; the issue is taken from 61/22, "
    "which cites the law, and the date of publication was not found (no `published`).",
    "Printed as in the source (not corrected): 'podake' (čl. 10, 11), 'označavju', 'pgdacima' (čl. 12), 'neophoda', "
    "'mogu koristi' (čl. 15), 'nazivma' (čl. 17), 'opštinspom' (čl. 23), 'njihovovg', 'oblika površine' without a "
    "comma (čl. 26), 'mesta' (čl. 29), 'novo katastarskog klasiranje', 'određivtanje' (čl. 35), 'katastraskim' (čl. "
    "43), 'izlaganza' (čl. 47), 'saoštavanja', 'prigovra' (čl. 49), 'prehtodnog' (čl. 68), 'skupšitine' (čl. 90), "
    "'koij', 'novizgrađenog', 'izmješanju', 'nedostatske' (čl. 92). In čl. 69 st. 2 'Troškove koji nisu nastali "
    "uslijed proširenog obima' is printed with 'nisu', although the sense seems to ask for 'su'.",
    "The act numbers no paragraph and cites them by position (paragraphs_by_position); 61/22 numbers the paragraphs "
    "it adds ('(4)', '(5)' in čl. 26, '(4)' in čl. 60), kept. 61/22 čl. 2 makes the former paragraph 4 of čl. 60 "
    "paragraph 5: it is the fifth entry, printed without a number. List dashes are written '-'. In 61/22 čl. 1 a few "
    "letters of 'Sadržaj', 'održavanje' and 'distribucija' are typed in Cyrillic; written here in Latin.",
    "Names in the text are those of 1978: 'Republička geodetska uprava', 'nadležni opštinski organ uprave', "
    "'Izvršno vijeće'. The addition of 2022 names the 'Federalna uprava za geodetske i imovinsko-pravne poslove' (čl. "
    "26 st. 5). No act was read here that says which body took over which task.",
    "61/22: Službene novine Federacije BiH 61/22 of 3 August 2022, item 1430, p. 25 (Ukaz Broj 01-02-1-358-01/22 of "
    "29 July 2022), in force on the eighth day after publication (its čl. 3). The gazette page was read (text layer) "
    "and agrees with the Government register's copy (item 36 of 2022).",
    "Amendment check (2026-12-24): the scan of the act lists of Službene novine FBiH 1994–2026 made the same day in "
    "MH-1464 (gazette_toc.py --gazette fbih --from 1994 --to 2026 --match KATAST --match PREMJER --match GEODETSK) "
    "lists the two amending laws of 61/22 (this law and the law on real property) and no law replacing them. A new "
    "Zakon o izmjeri i katastru nekretnina is only a draft.",
]


def url(key: str) -> str:
    return SITE + FILES[key]["file"]


def act_articles() -> list[dict]:
    """The articles of 14/78 as adopted."""
    lines = [re.sub(r"^— ", "- ", line) for line in lines_of("14-78", SLUG)]
    if lines[0] != FIRST_PART:
        raise SystemExit("the title of part I is not where it was")
    articles = split_articles(lines, line_paragraphs=True)
    return [a if "part" in a else {"article": a["article"], "part": FIRST_PART, **a} for a in articles]


def consolidated(gazette: str) -> tuple[list[dict], list[str]]:
    articles = act_articles()
    edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json").read_text(encoding="utf8"))
    usk.check_inserted(edits, {"61/22": gazette})
    return articles, amend.apply(articles, edits)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in the act's raw/ folder")
    args = parser.parse_args()
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    for key, source in FILES.items():
        raw = usk.fetch(url(key), folder / "raw" / source["file"], args.offline)
        if hashlib.sha256(raw).hexdigest() != source["sha256"]:
            raise SystemExit(f"{key}: not the file that was transcribed; compare the transcription with it again")
    articles, log = consolidated(gazette_text(folder / "raw" / FILES["61/22"]["file"]))
    if count_articles(articles) != EXPECTED:
        raise SystemExit(f"{count_articles(articles)} articles, expected {EXPECTED}")
    meta = {
        "title": TITLE,
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": "Službeni list SRBiH 14/78, 12/87, 26/90 (the last two not applied); Službeni list RBiH 4/93, "
                   "13/94 (not applied); Službene novine Federacije BiH 61/22",
        "source_urls": [url(key) for key in FILES] + [
            "https://www.fgu.com.ba/zakoni-i-pravilnici/",
            "https://fbihvlada.gov.ba/bs/36-zakon-o-dopunama-zakona-o-premjeru-i-katastru-zemljista"],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "paragraphs_by_position": True,
        "notes": NOTES + ["Edits applied: " + "; ".join(log) + "."],
    }
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for article in articles:
            f.write(json.dumps(article, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles; {len(log)} edits")
    return 0


if __name__ == "__main__":
    sys.exit(main())
