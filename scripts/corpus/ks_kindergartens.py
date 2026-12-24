#!/usr/bin/env python3
"""Ingests the two acts of Kanton Sarajevo on paying for places in kindergartens (MH-1520).

  python3 scripts/corpus/ks_kindergartens.py [--offline]

- DECREE: Uredba o subvencioniranju boravka djece u predškolskim ustanovama na području Kantona Sarajevo, Službene novine
  Kantona Sarajevo 9/20, with 16/21, 22/22, 46/22 and 46/23 applied from the edit list in amendments/. 9/20, 16/21 and
  22/22 are set in Type 3 fonts (type3_text.py); 46/22 is a scan, transcribed (transcribed/), rendered with
  'g4.py FILE 0 OUT.png --place'; 46/23 has a text layer whose fonts map č, Č, ž, Ž, đ to ĉ, Ĉ, ţ, Ţ, Ċ (LETTERS).
- PROGRAMME: Program sufinansiranja … u školskoj 2026/27. godini, 16/26, text layer. It has no articles: one entry 'Program',
  its printed titles on lines of their own (TITLES), the lines the layout step broke or ran together put right by JOINS.

--offline uses the files already in raw/.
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
import pdf_text  # noqa: E402
import type3_text  # noqa: E402
import usk_education as usk  # noqa: E402
import zdk_education as zdk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-sarajevo"
NAME = "Službene novine Kantona Sarajevo"
MO = "https://mo.ks.gov.ba/sites/mo.ks.gov.ba/files/"
MRSRI = "https://mrsri.ks.gov.ba/sites/mrsri.ks.gov.ba/files/"
TABLE = json.loads((HERE / "outline_glyphs" / "ks-sluzbene-novine-type3.json").read_text(encoding="utf8"))
LETTERS = ("ĉĈţŢĊ", "čČžŽđ")
READ = "2026-12-24"
RUNNING = re.compile(r"^(S L U Ž B E N E N O V I N E|Četvrtak, .* Strana \d+|Broj \d+ - Strana \d+ KANTONA SARAJEVO .*)$")

DECREE = "uredba-o-subvencioniranju-boravka-djece-u-predskolskim-ustanovama-na-podrucju-kantona-sarajevo"
DECREE_TITLE = "Uredba o subvencioniranju boravka djece u predškolskim ustanovama na području Kantona Sarajevo"
PROGRAMME = ("program-sufinansiranja-boravka-djece-predskolske-dobi-u-privatnim-predskolskim-ustanovama-na-podrucju-kantona-"
             "sarajevo-u-skolskoj-2026-27-godini")
PROGRAMME_TITLE = ("Program sufinansiranja boravka djece predškolske dobi u privatnim predškolskim ustanovama na području Kantona "
                   "Sarajevo u školskoj 2026/27. godini")

FILES = {   # issue: (address, SHA-256)
    "9/20": (MO + "2024-06/uredba_o_subvencioniranju_boravka_djece_u_predskolskim_ustanovama_na_podrucju_kantona_sarajevo_sn_ks_9_20.pdf",
             "d08f6f26d65d141904b52ef32095702f44db0f443d6f2dc91fe480dff8fbefdc"),
    "16/21": (MRSRI + "16_21.pdf", "11d55ffb93322ed8440631d68a9a8a81712c7aaf2a23cb83f0d9d0d198449c61"),
    "22/22": (MRSRI + "22-22.pdf", "3a1a31897189e5bc9cb2efd0a2cbe432b025ae2d3ec37f0b34cf1766c8465db2"),
    "46/22": (MRSRI + "46_22.pdf", "c4f2aaaa8b47e8b923d10e01eb8ab42499ef9c1f6b94e4b9380b186d420ea321"),
    "46/23": (MRSRI + "uredba.pdf", "031ff9d8924c924a291976ceb582e0554fc8ee21038a86d8ba93cfb91bc47ae9"),
    "16/26": (MO + "2026-04/PROGRAM%20SUFINANSIRANJA%20BORAVKA%20DJECE%20PRED%C5%A0KOLSKE%20DOBI%20U%20PRIVATNIM%20PRED%C5%A0KOLSKIM%20"
              "USTANOVAMA%20NA%20PODRU%C4%8CJU%20KANTONA%20SARAJEVO%20U%20%C5%A0KOLSKOJ%202026_27.%20GODINI.pdf",
              "3eb5220ed5c6b6fd00fad2507f9e855a9f61b185fb7408f2aef28cfbedde97bc"),
}
AMENDING = {   # issue: (last line of the title, number of the act)
    "16/21": ("NA PODRUČJU KANTONA SARAJEVO", "Broj 02-04-16490-3/21"),
    "22/22": ("NA PODRUČJU KANTONA SARAJEVO", "Broj 02-04-20333-14/22"),
    "46/23": ("NA PODRUČJU KANTONA SARAJEVO", "Broj 02-04-44125-2/23"),
}
SCAN = HERE / "transcribed" / "canton-sarajevo-uredba-o-izmjeni-uredbe-o-subvencioniranju-boravka-djece-46-22.txt"

TITLES = [
    "Osnov za donošenje, izvor finansiranja i nosioci realizacije Programa", "Cilj programa", "Online upis", "Ciljna grupa",
    "Način i uslovi sufinansiranja", "Iznos i uvjeti sufinansiranja", "Priprema za realizaciju Programa",
    "Proces registracije, prijave i upisa djece u predškolske ustanove", "Provjera i obrada pristiglih prijava/zahtjeva",
    "Opće napomene", "Kontrola i praćenje izvršenja ugovorenih obaveza",
]
JOINS = [   # (as the layout step gives it, as printed)
    ("obrazovnog sistema\nkoji se bavi", "obrazovnog sistema koji se bavi"),
    ("(u daljem tekstu:\nMinistarstvo)", "(u daljem tekstu: Ministarstvo)"),
    ("u skladu sa Četvrtak, 23. 4. 2026. KANTONA SARAJEVO Broj 16 - Strana 69 uzrastom", "u skladu sa uzrastom"),
    ("u skladu sa Četvrtak, 23. 4. 2026. KANTONA SARAJEVO Broj 16 - Strana 69\nuzrastom", "u skladu sa uzrastom"),
    ("prema predškolskim\nustanovama. Praćenje", "prema predškolskim ustanovama. Praćenje"),
    ("godine, do\n30. augusta", "godine, do 30. augusta"),
]


def read(issue: str, folder: Path, offline: bool) -> bytes:
    url, sha = FILES[issue]
    raw = usk.fetch(url, folder / "raw" / f"{issue.replace('/', '-')}.pdf", offline)
    if hashlib.sha256(raw).hexdigest() != sha:
        raise SystemExit(f"{issue}: the file is not the one read on {READ}")
    return raw


def page_lines(raw: bytes, issue: str) -> list:
    pages = (usk.translated(pdf_text.page_lines(raw), LETTERS) if issue == "46/23"
             else type3_text.page_lines(raw, TABLE))
    return [(bottom, top, [line for line in lines if not RUNNING.match(line.text)]) for bottom, top, lines in pages]


def amending_text(issue: str, folder: Path, offline: bool) -> str:
    raw = read(issue, folder, offline)
    if issue == "46/22":
        return " ".join(SCAN.read_text(encoding="utf8").split())
    lines = [line.text for _, _, page in page_lines(raw, issue) for line in page]
    title, number = AMENDING[issue]
    end = lines.index(number)
    start = max(i for i, line in enumerate(lines[:end]) if line == title)
    return " ".join(" ".join(lines[start + 1:end]).split())


def decree(folder: Path, offline: bool) -> tuple[list[dict], list[str]]:
    lines, hyphens = usk.joined_lines(page_lines(read("9/20", folder, offline), "9/20"))
    first = next(i for i, line in enumerate(lines) if "SUBVENCIONIRANJU BORAVKA DJECE U" in line)
    start = next(i for i, line in enumerate(lines) if i > first and line == "Član 1.")
    lines, _, joined = usk.rejoin(lines[start:lines.index("Broj 02-04-5509-26/20")], hyphens, continues=("2/98 i 48/99",))
    if any(f"{a}-{b}" in line for a, b in hyphens for line in lines):
        raise SystemExit("a hyphen at a line end is undecided")
    articles = usk.unmask(split_articles(usk.mask(lines)))
    moved = zdk.split_headings([a for a in articles if not re.match(r"^\(\d+\) ", a["paragraphs"][0])])
    zdk.check_words(lines, articles, {"title": DECREE_TITLE})
    if check_sequence(articles) or count_articles(articles) != 17 or any("heading" not in a for a in articles):
        raise SystemExit(f"{count_articles(articles)} articles, {check_sequence(articles)}")
    edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{DECREE}.json").read_text(encoding="utf8"))
    texts = {issue: amending_text(issue, folder, offline) for issue in ("16/21", "22/22", "46/22", "46/23")}
    check_inserted(edits, texts)
    log = amend.apply(articles, edits)
    return articles, [
        "Text as extracted (scripts/corpus/ks_kindergartens.py): 9/20, 16/21 and 22/22 are gazette pages in Type 3 fonts without Unicode "
        "maps, read by scripts/corpus/type3_text.py; 46/22 is a scan of the gazette's first page, transcribed from renderings; 46/23 has a "
        "text layer whose fonts give č, Č, ž, Ž, đ as ĉ, Ĉ, ţ, Ţ, Ċ, put back. Enacting clause, title and signature left out. "
        f"Lines rejoined: {'; '.join(joined) or 'none'}. Titles printed over two lines, moved to the heading: {', '.join(moved) or 'none'}.",
        "Edits applied: " + "; ".join(log) + ".",
    ]


def check_inserted(edits: list[dict], texts: dict[str, str]) -> None:
    """Every text an edit writes stands in the amending act; words of the base text kept by a 'replace' are left out."""
    for edit in edits:
        words = edit.get("text") or edit["new"]
        for piece in words.split("\n"):
            if piece in edit.get("old", ""):
                continue
            if edit["by"].startswith("46/22"):   # the comma it adds is ordered in words
                piece = piece.replace("sa djecom, ", "")
            if " ".join(piece.split()) not in texts[edit["by"].split()[0]]:
                raise SystemExit(f"{edit['by']}: {piece!r} is not in the amending act")


def programme(folder: Path, offline: bool) -> tuple[list[dict], list[str]]:
    lines = pdf_text.pdf_lines(read("16/26", folder, offline))
    text = "\n".join(lines[lines.index("2026/27. GODINI") + 1:lines.index("Broj 11-04-34-6650-3/26")])
    before = re.sub(r"Četvrtak, 23\. 4\. 2026\. KANTONA SARAJEVO Broj 16 - Strana 69", "", text)
    done = []
    for old, new in JOINS:
        if old in text:
            if text.count(old) != 1:
                raise SystemExit(f"{old!r} found {text.count(old)} times")
            text = text.replace(old, new)
            done.append(new)
    if len(done) != 5 or "Strana 69" in text:
        raise SystemExit(f"{len(done)} of the 5 breaks put right")
    paragraphs, titles = [], list(TITLES)
    for line in text.split("\n"):
        if titles and line.startswith(titles[0]):
            title = titles.pop(0)
            paragraphs.append(title)
            line = line[len(title):].strip()
        if line.startswith("- "):   # the three price bands belong to the sentence before them
            paragraphs[-1] += "\n" + line
        elif line:
            paragraphs.append(line)
    if titles or "".join("".join(paragraphs).split()) != "".join(before.split()):
        raise SystemExit(f"titles not found: {titles}, or words lost")
    return [{"article": "Program", "heading": "PROGRAM SUFINANSIRANJA BORAVKA DJECE PREDŠKOLSKE DOBI U PRIVATNIM PREDŠKOLSKIM USTANOVAMA "
             "NA PODRUČJU KANTONA SARAJEVO U ŠKOLSKOJ 2026/27. GODINI", "paragraphs": paragraphs}], [
        "The act has no articles: it is the entry 'Program', one paragraph per printed paragraph, each of its eleven titles (bold in the gazette, "
        "without numbers) a paragraph of its own. Two lists are numbered '1.' … ('Opće napomene' 1 to 9, 'Kontrola …' 1 to 11), and so are the two "
        "paragraphs of the first part; the number alone therefore does not identify a point.",
        "Text as extracted (scripts/corpus/ks_kindergartens.py, text layer); the running header of page 69 dropped; signature left out.",
    ]


DECREE_NOTES = [
    "Made by the Government of Kanton Sarajevo under čl. 26 and 28 st. (1) of the Zakon o Vladi Kantona Sarajevo (36/14, 37/14) and čl. 164 of the "
    "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (Službene novine Kantona Sarajevo 38/14 – prečišćeni tekst, 38/16, "
    "44/17, 28/18), not under the preschool law; Broj 02-04-5509-26/20 of 28. 2. 2020; in force on publication (12. 3. 2020), applied from 1. 4. 2020 (čl. 17). "
    "It repealed the decree of 23/02 (čl. 16).",
    "Amendments applied: 16/21 (22. 4. 2021; Broj 02-04-16490-3/21: čl. 5 tač. j), 22/22 (2. 6. 2022; Broj 02-04-20333-14/22: čl. 8), 46/22 (17. 11. "
    "2022; Broj 02-04-45291-1/22: čl. 6 st. (2)), 46/23 (2. 11. 2023; Broj 02-04-44125-2/23: čl. 5 tač. k). The first three in force on publication, 46/23 the "
    "day after it. Final provisions of 16/21, 22/22 and 46/23 not kept in the text: proceedings not finally decided by their entry into force end under "
    "their rules; 46/22 has no such provision.",
    "Kept as printed: the item i) of čl. 5 ends with a full stop and j) and k) after it have no punctuation (the amending acts print none inside the quotation "
    "marks); 46/22 prints no closing quotation mark after 'propisima.'; 'pozitivno - pravnim' with spaces.",
    "The social protection law of the canton, on which the decree rests and to whose definitions and pay limit čl. 2 st. (5) and čl. 6 st. (2) "
    "refer, was ingested in MH-1529, after the norms of the decree were extracted; it was amended after the decree (52/21, 40/22, 13/25).",
    "Amendment check (2026-12-24, MH-1520): the act lists of every issue of Službene novine Kantona Sarajevo 2020–2026 to 50/26 "
    "(scripts/corpus/gazette_toc.py --gazette ks; 3/21 lists no act) searched for 'SUBVENCION' and 'PREDŠKOLSK': the decree, the four amending acts, and no "
    "other act amending, correcting or repealing it.",
]
PROGRAMME_NOTES = [
    "Made by the Minister for Upbringing and Education of Kanton Sarajevo, Broj 11-04-34-6650-3/26 of 13. 4. 2026, published on 23. 4. 2026 (pp. 68–69); it names "
    "čl. 3 and 7 of the preschool law (26/08, 21/09, 33/21, 31/22) as its basis. It has no provision on its entry into force.",
    "Kept as printed: the co-financing runs from 1. 9. 2026 to 30. 8. 2027, but the halved month is 'augustu 2026. godine', before that period; 'web modul' as "
    "'web modula predškolsko'; 'previđenom roku'.",
    "The Instruction on enrolment for 2026/2027 ('Instrukcija o upisu djece u predškolske ustanove'), to which the Programme leaves the conditions and scoring of "
    "enrolment, was not looked for beyond the act lists and is not in the corpus.",
    "Amendment check (2026-12-24, MH-1520): the act lists of every issue of Službene novine Kantona Sarajevo 2026 to 50/26 (scripts/corpus/gazette_toc.py "
    "--gazette ks) searched for 'SUFINANSIRANJ' and 'PREDŠKOLSK': the Programme in 16/26 and no act amending or correcting it. An earlier programme, for "
    "2023/2024, is in 24/23.",
]


def write(slug: str, title: str, issues: list[str], published: tuple[str, str], articles: list[dict], notes: list[str]) -> None:
    folder = ROOT / "corpus" / JURISDICTION / slug
    meta = {
        "title": title, "jurisdiction": JURISDICTION, "rank": "bylaw", "gazette": f"{NAME} {', '.join(issues)}",
        "published": {"issue": issues[0], "date": published[0], "source": published[1]},
        "source_urls": [FILES[i][0] for i in issues],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "notes": notes + [f"Read {READ}. SHA-256: " + "; ".join(f"{i} {FILES[i][1]}" for i in issues) + "."],
    }
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{slug}: {meta['articles']} articles, {len(articles)} entries")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in each act's raw/ folder")
    args = parser.parse_args()
    base = ROOT / "corpus" / JURISDICTION
    source = "the running header of the gazette page ('Četvrtak, {}') and the act list of the issue on sluzbenilist.ba"
    articles, notes = decree(base / DECREE, args.offline)
    write(DECREE, DECREE_TITLE, ["9/20", "16/21", "22/22", "46/22", "46/23"], ("2020-03-12", source.format("12. 3. 2020.")), articles,
          DECREE_NOTES + notes)
    articles, notes = programme(base / PROGRAMME, args.offline)
    write(PROGRAMME, PROGRAMME_TITLE, ["16/26"], ("2026-04-23", source.format("23. 4. 2026.")), articles, PROGRAMME_NOTES + notes)
    return 0


if __name__ == "__main__":
    sys.exit(main())
