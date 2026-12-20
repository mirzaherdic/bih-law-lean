#!/usr/bin/env python3
"""Ingests the construction law of Hercegovačko-neretvanski kanton (roadmap phase 5; MH-208).

  python3 scripts/corpus/hnk_spatial.py [--offline]

The canton's laws on spatial planning and construction (corpus/sources/canton-hercegovacko-neretvanski.md, "HNK:
spatial planning and construction (MH-208)"), as the Ministry of Construction and Spatial Planning lists them in its
register 'Propisi' (mgpu-hnk.gov.ba):

  * Zakon o gradnji, Narodne novine HNŽ 4/13 (item 157; 91 articles; čl. 90 ends the application of the earlier
    cantonal law 5/04, which it names 'Zakon o gradnji' and the Assembly's 2004 list 'Zakon o građenju'), with the
    Zakon o dopuni Zakona o gradnji 16/25 (item 730: a new čl. 30 paragraph (3) on roof solar panels and charging
    points) applied by amend.py (scripts/corpus/amendments/canton-hercegovacko-neretvanski-zakon-o-gradnji.json):
    ingested here;
  * Zakon o prostornom uređenju, 4/04 (item 386), amended 4/14 and 16/25: the Ministry posts 4/04 only as a scan of
    the gazette pages (20 pages, no text layer) and no other copy was found; not ingested here, filed as MH-786 and MH-787.

Source: the gazette pages posted by the Ministry (Narodne novine Hercegovačko-neretvanske županije, the Croatian
edition; Word-made PDFs, two columns, a text layer with ToUnicode). The reading is usk_education.py's (MH-148): the
running header dropped ('7. svibanj, 2013. Broj 4 strana 1' / 'NARODNE NOVINE' / 'Hercegovačko-neretvanske
županije'), lines joined into paragraphs, a hyphen at a line end kept (the issue divides no word at a line end: its
line-end hyphens join compounds, listed in `compounds`), lines broken at a column or page end rejoined (also a line
ending in 'članka', 'stavak', 'točke' … before the number it cites, BROKEN_CITE), the act cut from its title to the
signature, the articles split with fetch_act.split_articles. The issue prints each article's title as a plain centred
line under 'Članak N.' (no parentheses, no other font), which the reader joins to an unnumbered paragraph after it:
the titles are listed (TITLES, read on the pages) and moved to `heading`. Every word the edits insert is checked to
be in the amending act's text in 16/25 (usk_education.check_inserted).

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
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-hercegovacko-neretvanski"
GAZETTE_NAME = "Narodne novine Hercegovačko-neretvanske županije"
MINISTRY = "https://www.mgpu-hnk.gov.ba"
REGISTER = MINISTRY + "/hr/propisi-hr/"

# Each file read (2026-12-20): its URL on the Ministry's site and the SHA-256 of the copy read.
FILES = {
    "nn-hnz-04-2013.pdf": {
        "url": MINISTRY + "/wp-content/uploads/2026/04/2013-broj-4-Narodne-novine-3-23.pdf",
        "sha256": "075da0ac208717e5712468b5f4e46e6cc15a5811cfb0666d1f5f392dee38d70d"},
    "nn-hnz-16-2025.pdf": {
        "url": MINISTRY + "/wp-content/uploads/2026/04/2025-broj-16-Narodne-novine-3.pdf",
        "sha256": "f937ed03321e6d9273ac3d4d411a0999f988b8de125ab4b4fdd890c7f53972eb"},
}

SLUG = "zakon-o-gradnji"
ACT = {
    "title": "Zakon o gradnji",
    "file": "nn-hnz-04-2013.pdf",
    "start": "ZAKON O GRADNJI", "end": "Bosna i Hercegovina Federacija Bosne i Hercegovine",
    "expected": 91,
    "compounds": ["građevno-instalaterske"],
    # line starts read on the pages otherwise than the text layer gives them: the heading of čl. 71 is printed
    # 'Čanak 71.' (page 17, right column); čl. 70 and čl. 71 print paragraph numbers with a space inside the
    # parentheses, '( 2)', '( 3)', which the splitter would not read as paragraph numbers
    "fixes": [("Čanak 71.", "Članak 71."), ("( 2) Za slučaj", "(2) Za slučaj"),
              ("( 3) Troškovi inspekcijskog", "(3) Troškovi inspekcijskog")],
    # a list item printed with no space after its label, at the start of a line (čl. 4 st. (2), page 2, right
    # column: 'a)mehanička otpornost i stabilnost,'), which the reader would join to the line before
    "breaks": ("a)mehanička",),
    # division titles printed over two lines, joined
    "divisions": [("II. TEHNIČKA SVOJSTVA BITNA ZA", "GRAĐEVINU")],
    # lines that are paragraphs of their own, not lines of the paragraph before (read on page 9, left column: each
    # starts indented, x = 64, like a paragraph's first line): čl. 30 numbers none of its three paragraphs, and 16/25
    # addresses them as 'stavka (2)' and 'stavak (3)'
    "own_paragraph": [("čl. 30", "Odobrenje za građenje nije potrebno ni za:"),
                      ("čl. 30", "Za građevine iz stava 1. i 2. ovog člana")],
}

# The title printed under each article heading (read on the pages; the articles not listed have none).
TITLES = {
    "čl. 1": "Predmet Zakona", "čl. 2": "Pojašnjenje izraza u ovom Zakonu", "čl. 4": "Sigurnost",
    "čl. 5": "Mehanička otpornost i stabilnost", "čl. 6": "Zaštita od požara i eksplozije",
    "čl. 7": "Zaštita života i ljudi", "čl. 8": "Uklanjanje arhitektonskih barijera", "čl. 9": "Zaštita od ozljeda",
    "čl. 10": "Zaštita od buke i vibracija", "čl. 11": "Ušteda energije i toplinska zaštita",
    "čl. 12": "Zaštita okoliša i zaštita od štetnog djelovanja okoliša",
    "čl. 13": "Odstupanje od tehničkih svojstava građevine", "čl. 15": "Novi proizvodi",
    "čl. 16": "Sudionici u gradnji", "čl. 17": "Investitor", "čl. 18": "Projektant", "čl. 19": "Izvođač",
    "čl. 20": "Nadzor nad gradnjom", "čl. 21": "Revident projekta", "čl. 22": "Stručni ispit",
    "čl. 23": "Inženjerska komora", "čl. 24": "Glavni projekt", "čl. 25": "Izvedbeni projekt",
    "čl. 26": "Označavanje i čuvanje projekta", "čl. 27": "Kontrola projekta", "čl. 28": "Nostrifikacija projekta",
    "čl. 29": "Odobrenje za gradnju", "čl. 31": "Nadležna tijela za izdavanje odobrenja za gradnju",
    "čl. 33": "Zahtjev za odobrenje za gradnju", "čl. 34": "Dokaz o pravu gradnje",
    "čl. 35": "Postupak izdavanja odobrenja za gradnju", "čl. 38": "Važenje odobrenja za gradnju",
    "čl. 39": "Izmjena i/ili dopuna odobrenja za gradnju", "čl. 41": "Gradnja u slučaju neposredne opasnosti",
    "čl. 42": "Načelno odobrenje za gradnju za složene građevine",
    "čl. 43": "Odobrenje za gradnju za pripremne radove", "čl. 44": "Odobrenje za gradnju za privremene objekte",
    "čl. 45": "Građevine izgrađene bez pravomoćnog odobrenja za gradnju", "čl. 46": "Prijava gradnje",
    "čl. 47": "Uređenje gradilišta", "čl. 48": "Dokumentacija na gradilištu", "čl. 49": "Uporabna dozvola",
    "čl. 50": "Zahtjev za izdavanje uporabne dozvole", "čl. 51": "Tehnički pregled",
    "čl. 54": "Postupak izdavanja uporabne dozvole", "čl. 64": "Rekonstrukcija postojeće građevine",
    "čl. 65": "Odobrenje za uklanjanje građevine", "čl. 66": "Postupak za izdavanje odobrenja za uklanjanje",
    "čl. 67": "Projekt uklanjanja građevine", "čl. 73": "Otklanjanje nepravilnosti", "čl. 74": "Obustava gradnje",
    "čl. 75": "Uklanjanje građevine", "čl. 76": "Zabrana uklanjanja građevine", "čl. 77": "Inspekcijsko rješenje",
}

# a line that ends with a citation keyword whose number the layout step put at the next line's start ('članka' /
# '33. do članka 38.', 'stavak' / '10. , 14. i 18.', 'točke' / 'a. članka 66.', 'čl. od' / '26. do 29.', 'člankom' /
# '47. Zakona o poljoprivrednom zemljištu', 'čl.' / '56., 57. i 58.')
BROKEN_CITE = (re.compile(r"\b(članka|članak|člankom|stavak|stavka|točke|točka|čl\.|čl\. od)$"),
               re.compile(r"^(\d+\.|[a-z]\.)[ ,]"))


def fetch(name: str, offline: bool) -> bytes:
    path = ROOT / "corpus" / JURISDICTION / SLUG / "raw" / name
    raw = usk.fetch(FILES[name]["url"], path, offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != FILES[name]["sha256"]:
        raise SystemExit(f"{name}: SHA-256 {digest}, expected {FILES[name]['sha256']}")
    return raw


def rejoin(lines: list[str], hyphens: list[tuple[str, str]]) -> tuple[list[str], list[str]]:
    """usk_education.rejoin (without its masthead, which this issue does not print), and BROKEN_CITE."""
    merged: list[str] = []
    joined: list[str] = []
    for line in lines:
        if merged and not line.startswith(ACT["breaks"]) and (
                usk.broken(merged[-1], line)
                or (BROKEN_CITE[0].search(merged[-1]) and BROKEN_CITE[1].match(line))):
            joined.append(f"{merged[-1][-25:]!r} / {line[:25]!r}")
            merged[-1] = usk.join(merged[-1], line, hyphens)
        else:
            merged.append(line)
    return merged, joined


def take_titles(articles: list[dict]) -> None:
    """Moves each article's printed title (TITLES) from the start of its first paragraph to `heading`."""
    for a in articles:
        title = TITLES.get(a["article"])
        if title is None:
            continue
        first = a["paragraphs"][0]
        if first == title:
            a["paragraphs"] = a["paragraphs"][1:]
        elif first.startswith(title + " "):
            a["paragraphs"][0] = first[len(title) + 1:]
        else:
            raise SystemExit(f"{a['article']}: title {title!r} not at the start: {first[:80]!r}")
        rest = a.pop("paragraphs")
        a["heading"] = title
        a["paragraphs"] = rest
    for a in articles:
        if a["article"] not in TITLES and not re.match(r"^\(\d+\)|^[A-ZČĆŠŽĐ]", a["paragraphs"][0]):
            raise SystemExit(f"{a['article']}: unexpected start {a['paragraphs'][0][:60]!r}")


def articles_of(raw: bytes) -> tuple[list[dict], dict]:
    lines, hyphens = usk.joined_lines(raw, breaks=ACT["breaks"])
    start = lines.index(ACT["start"])
    end = next(i for i in range(start, len(lines)) if lines[i].startswith(ACT["end"]))
    lines = lines[start:end]
    fixed = []
    for old, new in ACT["fixes"]:
        found = [i for i, line in enumerate(lines) if line.startswith(old)]
        if len(found) != 1:
            raise SystemExit(f"a line starting {old!r} found {len(found)} times")
        lines[found[0]] = new + lines[found[0]][len(old):]
        fixed.append(f"{old!r} read as {new!r}")
    for first, second in ACT["divisions"]:
        i = lines.index(first)
        if lines[i + 1] != second:
            raise SystemExit(f"division title {first!r} not followed by {second!r}")
        lines[i:i + 2] = [first + " " + second]
    lines, joined = rejoin(lines, hyphens)
    text = "\n".join(lines)
    kept = sorted({f"{a}-{b}" for a, b in hyphens if f"{a}-{b}" in text})
    if kept != sorted(ACT["compounds"]):
        raise SystemExit(f"line-end hyphens {kept}, listed {sorted(ACT['compounds'])}")
    articles = usk.unmask(split_articles(usk.mask(lines)))
    take_titles(articles)
    for article, opening in ACT["own_paragraph"]:
        a = next(a for a in articles if a["article"] == article)
        found = [(i, k) for i, p in enumerate(a["paragraphs"]) for k, line in enumerate(p.split("\n"))
                 if k and line.startswith(opening)]
        if len(found) != 1:
            raise SystemExit(f"{article}: {opening!r} found {len(found)} times as a line inside a paragraph")
        i, k = found[0]
        parts = a["paragraphs"][i].split("\n")
        a["paragraphs"][i:i + 1] = ["\n".join(parts[:k]), "\n".join(parts[k:])]
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{problems[:5]}")
    return articles, {"joined": joined, "kept": kept, "fixed": fixed}


def amending_text(raw: bytes) -> str:
    """The Zakon o dopuni Zakona o gradnji in 16/25 (item 730, the issue's first act), from its title to its
    signature, whitespace collapsed."""
    lines, _ = usk.joined_lines(raw)
    start = lines.index("ZAKON")
    if lines[start + 1] != "O DOPUNI ZAKONA O GRADNJI":
        raise SystemExit(f"16/25: unexpected title {lines[start + 1]!r}")
    end = lines.index("Broj: 01-02-892/25 Mostar, 28.10.2025. godine")
    return " ".join(" ".join(lines[start:end]).split())


NOTES = [
    "Original text: Narodne novine Hercegovačko-neretvanske županije 4/13 of 7. 5. 2013 (item 157, pages 1–21 of the "
    "issue; adopted by the Assembly of the canton on 13. 3. 2013, Broj: 02-01-XXII-078/13). It enters into force on "
    "the eighth day after its publication in the canton's official gazette (čl. 91); on that day the earlier law "
    "('Zakona o gradnji (“Narodne novine HNŽ”, br. 5/04)', čl. 90; listed as 'Zakon o građenju', item 417, in the "
    "Assembly's list of 2004) ceases to apply in the canton, its bylaws staying in force where not contrary to the "
    "new law until new ones are adopted (čl. 90). The Assembly's list of the acts adopted in "
    "2013 ('Popis usvojenih akata u Skupštini HNK u 2013. godini') lacks issue 4/13 (it goes from 5/13 to 3/13); the "
    "Ministry's register cites the law as '4/13 i 16/25'.",
    "Amended by the Zakon o dopuni Zakona o gradnji, 16/25 of 5. 11. 2025 (item 730; Assembly, 28. 10. 2025, Broj: "
    "01-02-892/25): its čl. 1 adds to čl. 30 after 'stavka (2)' a new paragraph (3) (the law does not apply to roof "
    "solar panels for own needs whose area does not exceed the existing roof, or to dismountable AC/DC charging "
    "points for at most two electric vehicles) and renumbers 'dosadašnji stavak (3)' as (4). It enters into force on "
    "the eighth day after its publication (its čl. 2): 13. 11. 2025. 16/25 cites the base law as '4/13' alone.",
    "Language edition: the gazette appears in two editions with the same issue numbers, Narodne novine "
    "Hercegovačko-neretvanske županije (Croatian) and Službene novine Hercegovačko-neretvanskog kantona (Bosnian); the "
    "Ministry posts the Croatian edition of 4/13 and of 16/25, which is read here (no Bosnian copy was found).",
    "Čl. 30 numbers none of its three paragraphs; 16/25 inserts '(3)' after 'stavka (2)' and makes 'dosadašnji stavak "
    "(3)' paragraph (4), so the article has two unnumbered paragraphs, the new '(3)' and the former third paragraph, "
    "given the number '(4)' the amending act assigns it. The new paragraph is printed with an opening quotation mark "
    "',,' and no closing one; both left out.",
]

AMENDMENT_CHECK = (
    "Amendment check (2026-12-20, MH-208): the Ministry of Construction and Spatial Planning's register 'Propisi' "
    f"({REGISTER}, read 2026-12-20) lists 'ZAKON O GRADNJI (Narodne novine HNŽ/K, broj: 4/13 i 16/25)'; the Assembly's "
    "yearly lists of adopted acts 1998–2024 (skupstina-hnz-k.ba, 'Popis usvojenih akata', 27 years, 2022 in two "
    "files), searched for 'gradnj', 'građenj', 'građevin' and 'graditelj', list no act amending or interpreting the "
    "law (they list the earlier Zakon o građenju in 5/04, item 417, and the Zakon o odobravanju građenja van granica "
    "nacionalnih spomenika … in 5/08, item 89; the 2013 list lacks issue 4/13). 16/25 cites the law as '4/13' alone. "
    "Not checked: issues of 2025 and 2026 other than 16/25 (the gazette has no free archive and the Assembly has posted "
    "no list for those years); decisions of the Constitutional Court of the Federation published only in Službene "
    "novine FBiH.")


def build(offline: bool) -> int:
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    raw = fetch(ACT["file"], offline)
    articles, report = articles_of(raw)
    if count_articles(articles) != ACT["expected"]:
        raise SystemExit(f"{SLUG}: {count_articles(articles)} articles, expected {ACT['expected']}")
    text = amending_text(fetch("nn-hnz-16-2025.pdf", offline))
    edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json").read_text(encoding="utf8"))
    usk.check_inserted(edits, {"16/25": text})
    log = amend.apply(articles, edits)
    meta = {
        "title": ACT["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE_NAME} 4/13, 16/25",
        "published": {"issue": "4/13", "date": "2013-05-07",
                      "source": "the running header of the issue's pages: '7. svibanj, 2013. Broj 4 strana 1'"},
        "source_urls": [FILES["nn-hnz-04-2013.pdf"]["url"], FILES["nn-hnz-16-2025.pdf"]["url"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": NOTES + [
            f"Source: the gazette pages posted by the Ministry of Construction and Spatial Planning of the canton "
            f"(Ministarstvo graditeljstva i prostornog uređenja HNŽ/K) in its register 'Propisi' ({REGISTER}, entry "
            f"'ZAKON O GRADNJI (Narodne novine HNŽ/K, broj: 4/13 i 16/25)'): 4/13 pages 1–21, "
            f"{FILES['nn-hnz-04-2013.pdf']['url']} (SHA-256 {FILES['nn-hnz-04-2013.pdf']['sha256']}); 16/25 page 1, "
            f"{FILES['nn-hnz-16-2025.pdf']['url']} (SHA-256 {FILES['nn-hnz-16-2025.pdf']['sha256']}). Read 2026-12-20.",
            "Text as extracted (scripts/corpus/hnk_spatial.py, reading as scripts/corpus/usk_education.py): the running "
            "header of each page dropped; the issuing body and the item number above the title, the enacting clause "
            "and the signature below čl. 91 left out; article titles (plain centred lines under each heading) moved to "
            "`heading`; the division title 'II. TEHNIČKA SVOJSTVA BITNA ZA GRAĐEVINU', printed over two lines, joined.",
            f"Lines rejoined where the layout step broke a paragraph at a column or page end ({len(report['joined'])}): "
            + "; ".join(report["joined"]) + ".",
            "Hyphens at line ends: the issue divides no word at a line end; its line-end hyphens join compounds and "
            "are kept: " + ", ".join(report["kept"]) + ".",
            "Printing slips, read on the pages: " + "; ".join(report["fixed"]) + ". Kept as printed: čl. 4 st. (2) "
            "prints its first item 'a)mehanička' with no space (kept on its own line, as on the page); čl. 89 and čl. "
            "90, articles of one paragraph, number it '(2)' and '(3)' (continuing čl. 88's '(1)'); čl. 30 lists its "
            "exempt works with bullets ('•').",
            AMENDMENT_CHECK,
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
        for key in ("norms_partial", "validity", "consolidation"):
            if key in previous and key not in meta:
                meta[key] = previous[key]
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles, {len(log)} edits; "
          f"joined {len(report['joined'])}")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in the act's raw/ folder")
    args = parser.parse_args()
    return build(args.offline)


if __name__ == "__main__":
    sys.exit(main())
