#!/usr/bin/env python3
"""Ingests the rulebook of Kanton Sarajevo on entry in and deletion from the Register of research institutes (MH-1288),
Službene novine Kantona Sarajevo 22/22, made under čl. 19 st. (8) of the Zakon o naučnoistraživačkoj djelatnosti (26/16).

  python3 scripts/corpus/ks_research_register.py [--offline]

Source: gazette pages 55 and 56, posted by the Ministry for Science, Higher Education and Youth (mon.ks.gov.ba). Their fonts
map č, Č, ž, Ž, đ to ĉ, Ĉ, ţ, Ţ, Ċ: LETTERS puts the letters back. The act runs from the line after its title to its number
('Broj 27-02-35-19721/22'). The form of the Register, printed after the signature, is an image without text: FORM is its
transcription, one line per row of the form, the cells joined by ' | '. --offline uses the file already in raw/.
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

import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

SLUG = "pravilnik-o-postupku-upisa-i-brisanja-naucnoistrazivackog-instituta-kao-ustanove-iz-registra-naucnoistrazivackih-subjekata"
TITLE = ("Pravilnik o postupku upisa i brisanja naučnoistraživačkog instituta kao ustanove iz Registra naučnoistraživačkih "
         "subjekata na području Kantona Sarajevo")
URL = ("https://mon.ks.gov.ba/sites/mon.ks.gov.ba/files/2022-10/"
       "Pravilnik%20o%20upisu%20i%20brisanju%20iz%20Registra.pdf")
SHA = "5014d9dfe9490db6108b1eddfce5a1e9f64f9aa9ca1fce6c1d067f7d06654d2c"
READ = "2026-12-24"
LETTERS = ("ĉĈţŢĊ", "čČžŽđ")
RUNNING = re.compile(r"^S L U Ž B E N E N O V I N E$|KANTONA SARAJEVO.*Strana \d+$|Strana \d+ KANTONA SARAJEVO")
LAST_TITLE_LINE = "SUBJEKATA NA PODRUČJU KANTONA SARAJEVO"
SIGNATURE = "Broj 27-02-35-19721/22"
BROKEN = ("propisan članom 35. st.", "(2) i (3) Zakona utvrdi")   # a line of čl. 5 that starts with '(2)' continues the sentence
DIVIDED = ("prestanku/zab-rani",)   # the one word divided at a line end

FORM = [
    "a) Broj knjige: | Redni broj: | Datum upisa:",
    "Registar naučnoistraživačkih subjekata na području Kantona Sarajevo | Napomene:",
    "b) Naziv",
    "c) Sjedište i adresa",
    "d) Naziv osnivača",
    "e) Broj i datum akta nadležnog organa o davanju saglasnosti na elaborat o opravdanosti osnivanja (odluka Vlade i Skupštine)",
    "f) Broj i datum rješenja Ministarstva o ispunjavanju uslova za početak rada",
    "g) Broj i datum rješenja Ministarstva o upisu u registar",
    "h) Broj i datum akta nadležnog organa o prestanku/zabrani rada",
    "i) Napomena",
]

NOTES = [
    "Made by the Minister for Science, Higher Education and Youth of Kanton Sarajevo under čl. 19 st. (8) of the Zakon o "
    "naučnoistraživačkoj djelatnosti (26/16); Broj 27-02-35-19721/22, signed 13. 5. 2022, published 2. 6. 2022, in force that day "
    "(čl. 6). As published; no amending act found.",
    "The form of the Register (čl. 4 st. (11): 'Obrazac registra se nalazi u prilogu ovog pravilnika') is the entry 'Prilog', "
    "transcribed from the image printed after the signature: one paragraph per row, cells joined by ' | ', empty cells left out. "
    "It has nine lettered rows a) to i), while čl. 4 st. (2) lists eight columns a) to h): the form adds g), the decision on the entry, "
    "so that the act on the end or ban of work is g) in čl. 4 and h) in the form, and the note h) and i).",
    "Kept as printed: 'Registar se vodi se u formi knjige' (čl. 4 st. (1)), 'iz ovog stava (2) ovog člana' (čl. 4 st. "
    "(11)), 'pogrešno upisani tekst' also for a change of data (čl. 4 st. (5)); the title speaks of entry in ('upisa') and deletion "
    "'iz Registra'.",
    "Amendment check (2026-12-24, MH-1288): the act lists of every issue of Službene novine Kantona Sarajevo 2022 (52 issues), 2023 "
    "(55), 2024 (52), 2025 (52) and 2026 to 50/26 (50) (scripts/corpus/gazette_toc.py --gazette ks) searched for 'NAUČNOIST' and "
    "'REGISTRA NAUČ': the rulebook in 22/22 and no act amending, correcting or repealing it. Working groups for a bill amending the "
    "law of 26/16 were named in 6/24, 21/24 and 28/24; no such law is listed.",
    f"Source: the gazette pages 55 and 56 posted by the Ministry in its list https://mon.ks.gov.ba/propisi. Read {READ}. SHA-256: {SHA}.",
]


def act_lines(raw: bytes) -> tuple[list[str], list[str]]:
    """The act's lines between its title and its number, with the letters put back; and the breaks rejoined."""
    pages = usk.translated(pdf_text.page_lines(raw), LETTERS)
    pages = [(bottom, top, [line for line in lines if not RUNNING.search(line.text)]) for bottom, top, lines in pages]
    lines, hyphens = usk.joined_lines(pages)
    start, end = next(i for i, line in enumerate(lines) if line.endswith(LAST_TITLE_LINE)), lines.index(SIGNATURE)
    body, _, joined = usk.rejoin(lines[start + 1:end], hyphens)
    text = "\n".join(body)
    if text.count("\n".join(BROKEN)) != 1:
        raise SystemExit(f"{BROKEN} not found once")
    text = text.replace("\n".join(BROKEN), " ".join(BROKEN))
    joined.append(" / ".join(map(repr, BROKEN)))
    for word in DIVIDED:
        if text.count(word) != 1:
            raise SystemExit(f"{word!r} found {text.count(word)} times")
        text = text.replace(word, word.replace("-", ""))
    left = [f"{a}-{b}" for a, b in hyphens if f"{a}-{b}" in text]
    if left or re.search("[ĉĈţŢĊ]", text):
        raise SystemExit(f"hyphens at line ends undecided: {left}, or a letter not put back")
    return text.split("\n"), joined


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the file in the act's raw/ folder")
    args = parser.parse_args()
    folder = ROOT / "corpus" / "canton-sarajevo" / SLUG
    raw = usk.fetch(URL, folder / "raw" / "22-22.pdf", args.offline)
    if hashlib.sha256(raw).hexdigest() != SHA:
        raise SystemExit(f"the file is not the one read on {READ}")
    lines, joined = act_lines(raw)
    articles = usk.unmask(split_articles(usk.mask(lines)))
    if check_sequence(articles) or count_articles(articles) != 6:
        raise SystemExit(f"{count_articles(articles)} articles, {check_sequence(articles)}")
    written = re.sub(r"\s", "", "".join(a.get("heading", "") + "".join(a["paragraphs"]) for a in articles))
    for line in lines:   # nothing lost by the splitter
        if not re.fullmatch(r"Član \d+\.", line) and re.sub(r"\s", "", line) not in written:
            raise SystemExit(f"line lost: {line!r}")
    articles.append({"article": "Prilog", "heading": "OBRAZAC REGISTRA", "paragraphs": FORM})
    meta = {
        "title": TITLE, "jurisdiction": "canton-sarajevo", "rank": "bylaw",
        "gazette": "Službene novine Kantona Sarajevo 22/22",
        "published": {"issue": "22/22", "date": "2022-06-02",
                      "source": "the running header of the gazette page ('Četvrtak, 2. 6. 2022.') and the act list of the issue on "
                                "sluzbenilist.ba"},
        "source_urls": [URL],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "notes": NOTES + [
            "Text as extracted (scripts/corpus/ks_research_register.py): the fonts' ĉ, Ĉ, ţ, Ţ, Ċ read as č, Č, ž, Ž, đ; running headers "
            "dropped; the enacting clause and title above the articles and the signature left out. Word divided at a line end, joined: "
            "prestanku/zabrani. Lines rejoined where the layout step broke a paragraph: " + ("; ".join(joined) or "none") + "."],
    }
    path = folder / "meta.json"
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
