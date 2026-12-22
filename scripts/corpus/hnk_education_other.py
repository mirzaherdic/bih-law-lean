#!/usr/bin/env python3
"""Ingests Hercegovačko-neretvanski kanton's adult education, preschool, recognition and education inspection laws (MH-780).

  python3 scripts/corpus/hnk_education_other.py [--offline] [--compare]

All four are posted by the canton's Ministry of Education, Science, Culture and Sport in its register 'Propisi'
(monkshnk.gov.ba; corpus/sources/canton-hercegovacko-neretvanski.md, "HNK: adult education, preschool, recognition and
education inspection laws (MH-780)"):

  * Zakon o obrazovanju odraslih HNK, 4/18: the gazette pages, Bosnian edition, text layer. --compare lists the articles
    whose paragraphs, lines or numbers differ from the Croatian edition's.
  * Zakon o prosvjetnoj inspekciji, 4/04: the Ministry's typed copy (Bosnian, text layer), with the Zakon o izmjenama 9/22
    (gazette page, text layer), which deletes čl. 6, 7 and 8, applied by amend.py.
  * Zakon o nostrifikaciji i ekvivalenciji inozemnih obrazovnih isprava, 5/05: the Ministry's typed copy (Croatian).
  * Zakon o predškolskom odgoju, 5/00: a scan of the gazette pages with no text layer (Croatian), transcribed by hand
    (scripts/corpus/transcribed/…); the recipe checks the scan's SHA-256 and reads the transcription.

The PDFs are read by usk_education.joined_lines; hyphens at line ends are kept for compounds and dropped for the divided
words of DIVIDED; every line joined to the one before is listed in meta.json. --offline uses the files in the acts' raw/
folders. Python 3 standard library.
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

JURISDICTION = "canton-hercegovacko-neretvanski"
STORAGE = "https://www.monkshnk.gov.ba/storage/propisi/"
REGISTER = "https://www.monkshnk.gov.ba/hr/propisi"
ADULT = "zakon-o-obrazovanju-odraslih-hercegovacko-neretvanskog-kantona"
INSPECTION = "zakon-o-prosvjetnoj-inspekciji"
RECOGNITION = "zakon-o-nostrifikaciji-i-ekvivalenciji-inozemnih-obrazovnih-isprava"
PRESCHOOL = "zakon-o-predskolskom-odgoju"

FILES = {   # read 2026-12-22
    "sn-hnk-04-2018.pdf": ("01K99KS8022QBE32SA63F7HWTW.pdf",
                           "90b21541a3e9e8b782b64c0dd3c73b685d589fa273e43a8e9e2f7e4f372ea06f"),
    "nn-hnz-04-2018.pdf": ("01K99KR9EG7XSYNVF79MRNC2VW.pdf",
                           "e9176a70b74bab65f34870cb8320778ca6fb93603a808cf601a3e031c62e9c29"),
    "prosvjetna-inspekcija-04-2004.pdf": ("01K94RXXCHW703PN7SN72NHGZ0.pdf",
                                          "bde918b3f6823976e249def5c7ff902af72345c13206b71dee38d4a0e49d54c8"),
    "sn-hnk-09-2022.pdf": ("01K94SBVH7J1WTV81Z6CEQJSCX.pdf",
                           "72fab2d871f5ff05dbe3083fe8bad61d4fc2e54b1be148f0145fb79b222038ca"),
    "nn-hnz-09-2022.pdf": ("01K94SAFNMCER7M3M861HDGH2Q.pdf",
                           "0c6c8af5a5c790eaf4f867b558220a4b2abafd97c024a6973ceccdbadc8305a9"),
    "nostrifikacija-05-2005.pdf": ("01M48BK7QDA93REW5GYZMCM3PS.pdf",
                                   "f3be57fb13eb4ecffbcc0fd5945e4c4985b50966c2b3e53ac2705f9415e727e4"),
    "nn-hnz-05-2000.pdf": ("01M48BDRSCP6MTDF7M4AZR6WHG.pdf",
                           "d3af1cbd323e1d6441added1acf5e2c3501cb9a1f178c445c0306c396ea02b59"),
}
TRANSCRIPTION = HERE / "transcribed" / f"{JURISDICTION}-{PRESCHOOL}-5-00.txt"
EDITS = HERE / "amendments" / f"{JURISDICTION}-{INSPECTION}.json"

DIVIDED = {"odras-lih": "odraslih", "interakcijsko-komuni-kacijskom": "interakcijsko-komunikacijskom"}
HEADING = re.compile(r"Čl(?:an|anak) (\d+)\.")
PART = re.compile(r"[IVX]+(?:\.| -) [A-ZČĆĐŠŽ]")
TITLE = re.compile(r"(\([A-ZČĆĐŠŽ][^()]*\))(?: (.+))?")          # adult law: '(Predmet Zakona) Ovim Zakonom …'
NUMBERED = re.compile(r"\(\d+\) ")
ITEM = re.compile(r"(- |\d+\. (?!i \d)|[a-zčćđšž]\) ?|i{1,3}\. )")
SIGNATURE = "Bosna i Hercegovina"


def fetch(slug: str, name: str, offline: bool) -> bytes:
    stored, expected = FILES[name]
    data = usk.fetch(STORAGE + stored, ROOT / "corpus" / JURISDICTION / slug / "raw" / name, offline)
    digest = hashlib.sha256(data).hexdigest()
    if digest != expected:
        raise SystemExit(f"{name}: SHA-256 {digest}, expected {expected}")
    return data


def pdf_lines(data: bytes) -> list[str]:
    """The act's lines from its first article (or the part title above it) to the signature."""
    lines = usk.joined_lines(data)[0]
    text = "\n".join(lines)
    for old, new in DIVIDED.items():
        text = text.replace(old, new)
    lines = text.split("\n")
    first = next(i for i, line in enumerate(lines) if HEADING.fullmatch(line))
    if PART.match(lines[first - 1]):
        first -= 1
    return lines[first:next(i for i in range(first, len(lines)) if lines[i].startswith(SIGNATURE))]


def transcribed_lines() -> list[str]:
    out: list[str] = []
    for line in TRANSCRIPTION.read_text(encoding="utf8").splitlines():
        if not line.strip() or line.startswith(("#", "=== str. ")):
            continue
        if line.startswith("+CONT+ "):
            out[-1] += " " + line[len("+CONT+ "):]
        else:
            out.append(line)
    return out[out.index("I. OPĆE ODREDBE"):]


def split(lines: list[str], numbered: bool, relines: tuple[tuple[str, str], ...] = ()) -> tuple[list[dict], list[str]]:
    """(articles, joins). numbered: paragraphs open with '(1)' where an article has several (the adult education law);
    otherwise every line that is no list item is a paragraph. A line that continues the one before (it opens with a small
    letter or follows a line with no end mark) is joined to it."""
    articles: list[dict] = []
    joined: list[str] = []
    part = section = None
    for old, new in relines:
        found = [i for i, line in enumerate(lines) if old in line]
        if len(found) != 1:
            raise SystemExit(f"{old!r} found {len(found)} times")
        lines[found[0]:found[0] + 1] = lines[found[0]].replace(old, new).split("\n")
    previous = "title"
    for line in lines:
        heading = HEADING.fullmatch(line)
        if heading:
            articles.append({"article": f"čl. {heading[1]}", "part": part, "paragraphs": []})
            if section:
                articles[-1]["section"] = section
            previous = "heading"
            continue
        if PART.match(line) and line == line.upper():
            part, section, previous = line, None, "part"
            continue
        if previous == "part" and line == line.upper():
            part += " " + line   # a title wrapped over two lines
            continue
        if line.startswith("§ "):
            section, previous = line[2:], "section"
            continue
        a = articles[-1]
        if previous == "heading" and numbered:
            title = TITLE.fullmatch(line)
            if not title:
                raise SystemExit(f"{a['article']}: no title: {line!r}")
            a["heading"], line = title[1], title[2]
            previous = "text"
            if not line:
                continue
        previous = "text"
        paragraphs = a["paragraphs"]
        last = paragraphs[-1].split("\n")[-1] if paragraphs else ""
        item = ITEM.match(line)
        if last and not item and not NUMBERED.match(line) and (
                line[0].islower() or re.search(r"(tekstu|broj):$|\bIII\.$", last) or (numbered and not re.search(r"[.:;]$", last))):
            if last.endswith("auto-"):
                paragraphs[-1] += line
            else:
                paragraphs[-1] += " " + line
            joined.append(f"{a['article']}: '…{last[-25:]}' / '{line[:25]}…'")
        elif item and paragraphs:
            paragraphs[-1] += "\n" + line
        elif numbered and paragraphs and not NUMBERED.match(line):
            raise SystemExit(f"{a['article']}: line neither item, paragraph nor continuation: {line!r}")
        else:
            paragraphs.append(line)
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, len(articles) + 1)]:
        raise SystemExit("irregular article sequence")
    for a in articles:
        if not a.get("part"):
            a.pop("part")
    order = ("article", "part", "section", "heading", "paragraphs")
    return [{k: a[k] for k in order if k in a} for a in articles], joined


def adult(offline: bool) -> tuple[list[dict], list[str]]:
    # čl. 24 st. (2): item m) printed on the line of item l) with no space ('… nauke i tehnologije m)programe …')
    return split(pdf_lines(fetch(ADULT, "sn-hnk-04-2018.pdf", offline)), True,
                 (("nauke i tehnologije m)programe", "nauke i tehnologije\nm)programe"),))


def compare(articles: list[dict], offline: bool) -> list[str]:
    """Articles whose paragraphs, lines or numbers differ from the Croatian edition's (read by hand)."""
    other, _ = split(pdf_lines(fetch(ADULT, "nn-hnz-04-2018.pdf", offline)), True)
    out = []
    for a, b in zip(articles, other, strict=True):
        shapes = [[len(p.split("\n")) for p in x["paragraphs"]] for x in (a, b)]
        numbers = [re.findall(r"\d+", " ".join(x["paragraphs"])) for x in (a, b)]
        if shapes[0] != shapes[1] or numbers[0] != numbers[1]:
            out.append(f"{a['article']}: {shapes[0]} / {shapes[1]}; numbers {'same' if numbers[0] == numbers[1] else 'differ'}")
    return out


CHECKED = (
    "Amendment check (2026-12-22, MH-780): the Assembly's yearly lists of the acts it adopted ('Popis usvojenih akata u "
    "Skupštini HNK u YYYY. godini', 1998–2024, skupstina-hnz-k.ba; the 2000 list lacks issue 5/00, the 2013 list issue 4/13) were "
    "searched for 'predško', 'odrasl', 'nostrif', 'ekvival' and 'inspekcij', its news of 2025–2026 (67 posts) for the same "
    "subjects, and the Ministry's register 'Propisi' (43 entries) was read whole: {found} Not checked: the gazette's issues "
    "of 2025 and 2026 (no list and no free archive) and decisions of the Constitutional Court of the Federation.")
SITE = (
    "Source: the register 'Propisi' of the canton's Ministry of Education, Science, Culture and Sport ({register}); "
    "{files}. Read 2026-12-22 by scripts/corpus/hnk_education_other.py.")
UNNUMBERED = (
    "The law numbers no paragraph and cites them by position ('{cite}'): each entry of 'paragraphs' is one printed paragraph "
    "with its list items ({items}).")


def files_note(names: list[str]) -> str:
    return "; ".join(f"{STORAGE}{FILES[n][0]} (SHA-256 {FILES[n][1]})" for n in names)


def write(slug: str, articles: list[dict], title: str, gazette: str, names: list[str], notes: list[str],
          published: dict | None, extra: dict | None = None) -> None:
    folder = ROOT / "corpus" / JURISDICTION / slug
    meta = {
        "title": title, "jurisdiction": JURISDICTION, "rank": "law", "gazette": gazette,
        **({"published": published} if published else {}),
        "source_urls": [STORAGE + FILES[n][0] for n in names],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": len(articles), "notes": notes, **(extra or {}),
    }
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity"):
            if key in previous:
                meta[key] = previous[key]
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles),
                                           encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {len(articles)} articles")


def build_adult(offline: bool, show: bool) -> None:
    articles, joined = adult(offline)
    if show:
        print("\n".join(compare(articles, offline)))
    write(ADULT, articles, "Zakon o obrazovanju odraslih Hercegovačko-neretvanskog kantona",
          "Službene novine Hercegovačko-neretvanskog kantona 4/18", ["sn-hnk-04-2018.pdf", "nn-hnz-04-2018.pdf"], [
        "Original text, the current version: Službene novine Hercegovačko-neretvanskog kantona 4/18 of 3. 5. 2018 (item 145, "
        "pages 1–14; Assembly, 22. 3. 2018, Broj: 02-01-XXXI-076/18), in force on the eighth day after publication (čl. 61: "
        "11. 5. 2018). On that day chapter VI of the Zakon o osnovnom odgoju i obrazovanju and chapter III of the Zakon o "
        "srednjoškolskom odgoju i obrazovanju ceased to be in force (čl. 60).",
        SITE.format(register=REGISTER, files="the gazette pages with a text layer: " + files_note(
            ["sn-hnk-04-2018.pdf", "nn-hnz-04-2018.pdf"])) + " The Bosnian edition is the text here; the Croatian edition "
        "(Narodne novine HNŽ 4/18) was split the same way and compared (paragraphs, lines and numbers of every article).",
        "Differences between the editions (--compare), all of layout: the Croatian edition prints 'm)Dokvalifikacija …' on the line of item "
        "l) in čl. 4 and 'm)programe …' on that of item l) in čl. 24 st. (2) (so does the Bosnian one there), and breaks čl. 15 st. (3) "
        "before '(2) ovoga članka'; no number differs.",
        "Running headers dropped; the enacting clause above the title and the signature are left out. Article titles in "
        "parentheses are the 'heading'. Lines rejoined at a column or page end: " + "; ".join(joined) + ". Hyphens at line ends: "
        "kept in 'Hercegovačko-neretvanskog', 'ustanovama-organizatorima' (čl. 4 tač. g) and 'didaktičko-metodičke' (čl. 25 "
        "tač. k); dropped in the divided words 'odras-lih' and 'komuni-kacijskom' (čl. 4 tač. a, d). čl. 24 st. (2) prints 'm)programe …' on the line "
        "of item l): put on a line of its own.",
        "Kept as printed: čl. 19 numbers two paragraphs '(3)' and čl. 44 two '(2)'; čl. 46 st. (1) sends to 'člana 44.' for the right to "
        "educational leave, which is čl. 45; 'u skladu sa ovome Zakonu' (čl. 37 st. (1)); 'imenuje ministar' of a commission in the plural "
        "'koje' (čl. 29 st. (4)).",
        CHECKED.format(found="the law is item 145 of 2018 (its draft item 714 of 2016), and nothing amends it."),
    ], {"issue": "4/18", "date": "2018-05-03", "source": "the running header of the issue's pages: '03. maj, 2018. … Broj 4 - "
                                                         "Strana 1'"})


def build_inspection(offline: bool) -> None:
    articles, joined = split(pdf_lines(fetch(INSPECTION, "prosvjetna-inspekcija-04-2004.pdf", offline)), False)
    if joined:
        raise SystemExit(f"{INSPECTION}: {joined}")
    clauses = {}
    for name in ("sn-hnk-09-2022.pdf", "nn-hnz-09-2022.pdf"):
        clauses[name] = split(pdf_lines(fetch(INSPECTION, name, offline)), False)[0]
    amending = {a["article"]: a["paragraphs"][0] for a in clauses["sn-hnk-09-2022.pdf"]}
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    repealed = {}
    for e in edits:
        words = amending[e["by"].split(" ", 1)[1]]
        if not re.search(rf"\b[Čč]lan {e['article'][4:]}\. briše se\.$", words):
            raise SystemExit(f"{e['by']}: {words!r}")
        repealed[e["article"]] = {"by": e["by"], "footnote": words}
    log = amend.apply(articles, edits)
    write(INSPECTION, articles, "Zakon o prosvjetnoj inspekciji", "Službene novine Hercegovačko-neretvanskog kantona 4/04, 9/22",
          ["prosvjetna-inspekcija-04-2004.pdf", "sn-hnk-09-2022.pdf", "nn-hnz-09-2022.pdf"], [
        "No consolidated text: the law of 4/04 (8. 6. 2004, item 385, from p. 14; Assembly, 24. 5. 2004, Broj: 02-01-X-089/04; in "
        "force on the eighth day after publication, čl. 39: 16. 6. 2004) with the Zakon o izmjenama Zakona o prosvjetnoj "
        "inspekciji 9/22 (6. 10. 2022, item 525, p. 7; Assembly, 5. 10. 2022, Broj: 02-01-175/22; in force 14. 10. 2022) applied by "
        "scripts/corpus/amend.py. 9/22 only deletes čl. 6 (conditions for inspectors), čl. 7 (their four-year term) and čl. 8 "
        "(recruitment, appointment of the chief inspector). Its other articles still speak of them: čl. 36 of the 'uslove iz člana 6'.",
        SITE.format(register=REGISTER, files="4/04 as the Ministry's typed copy (9 pages, Bosnian, a text layer; not the "
                    "gazette pages, which were not found), 9/22 as the gazette page in both editions: " + files_note(
                        ["prosvjetna-inspekcija-04-2004.pdf", "sn-hnk-09-2022.pdf", "nn-hnz-09-2022.pdf"])),
        "Wording of the deleted articles before 9/22: čl. 6 'Za inspektora može biti postavljena osoba koja ima najmanje pet (5) "
        "godina radnog staža na poslovima odgoja i obrazovanja, visoku stručnu spremu, položen stručni ispit i položen stručni "
        "upravni ispit.'; čl. 7 'Mandat inspektora traje četiri (4) godine i može se obnoviti. …'; čl. 8 'Prijem inspektora obavlja se "
        "konkursom što ga raspisuje Ministarstvo …'; 'Glavnog prosvjetnog inspektora imenuje i postavlja Vlada Kantona na prijedlog "
        "ministra …'.",
        UNNUMBERED.format(cite="U slučaju iz stava 4. ovog člana', 'iz prethodnog stava", items="dashes"),
        "Kept as printed: two parts are numbered VI ('VI - VRSTE I POSTUPAK NADZORA', 'VI - KAZNENE ODREDBE'); čl. 10 'upotreba "
        "jezika', 'organizacija i raspored rada' (nominative in a list of accusatives); 'zapovijediti' and 'zapovjediti' (čl. 18); "
        "'vanrednuh' (čl. 29), 'daljnjeg postupa' (čl. 31); čl. 39 leaves the gazette's name without a closing quotation mark.",
        "Edits applied: " + "; ".join(log) + ".",
        CHECKED.format(found="the law is item 385 of 2004 and 9/22 item 525 of 2022 ('Zakon o izmjeni …'); no other act amends "
                       "it. A draft of a new law on education inspection was before the Assembly in 2017 (item 197, a "
                       "Zaključak na Nacrt); no such law is on a list."),
    ], {"issue": "4/04", "date": "2004-06-08", "source": "the running header of the issue's pages ('utorak, 8. lipnja 2004. … Broj 4 - "
        "Strana 19'), read on pp. 19–38 of the same issue posted by the Ministry of Construction (MH-208)"},
          {"paragraphs_by_position": True, "repealed": repealed})


def build_recognition(offline: bool) -> None:
    articles, joined = split(pdf_lines(fetch(RECOGNITION, "nostrifikacija-05-2005.pdf", offline)), False)
    if joined:
        raise SystemExit(f"{RECOGNITION}: {joined}")
    write(RECOGNITION, articles, "Zakon o nostrifikaciji i ekvivalenciji inozemnih obrazovnih isprava",
          "Narodne novine Hercegovačko-neretvanske županije 5/05", ["nostrifikacija-05-2005.pdf"], [
        "Original text, the current version: Narodne novine Hercegovačko-neretvanske županije 5/05 (item 106, p. 1; the Assembly's "
        "list gives the Bosnian title 'Zakon o nostrifikaciji i ekvivalenciji inostranih obrazovnih isprava'; Assembly, 21. 6. 2005, "
        "Broj: 02-01-XV-045/05), in force on the eighth day after publication (čl. 26). The issue's date was not found, so "
        "'published' is not set.",
        SITE.format(register=REGISTER, files="the Ministry's typed copy (5 pages, a text layer; the Croatian text, though the "
                    "register gives no edition), not the gazette pages, which were not found: " + files_note(
                        ["nostrifikacija-05-2005.pdf"])),
        UNNUMBERED.format(cite="iz st. 1. ovoga članka", items="dashes"),
        "Kept as printed: 'zahtijev' (čl. 5), 'tekstu:visokoškolska' (čl. 6), 'obrazovne isprava' (čl. 10), 'dokatorat' (čl. 11), 'potpisinik' "
        "(čl. 13).",
        CHECKED.format(found="the law is item 106 of 2005, and nothing amends it. The higher education law 4/12 also regulates the "
                       "recognition of foreign higher education documents; whether it replaced provisions here is a question "
                       "for the candidate search (documentation/leads/mh-780-hnk-education.md)."),
    ], None, {"paragraphs_by_position": True})


def build_preschool(offline: bool) -> None:
    fetch(PRESCHOOL, "nn-hnz-05-2000.pdf", offline)   # the transcription was made from this copy
    articles, joined = split(transcribed_lines(), False)
    if joined:
        raise SystemExit(f"{PRESCHOOL}: {joined}")
    write(PRESCHOOL, articles, "Zakon o predškolskom odgoju", "Narodne novine Hercegovačko-neretvanske županije 5/00",
          ["nn-hnz-05-2000.pdf"], [
        "Original text, the current version: Narodne novine Hercegovačko-neretvanske županije 5/00 of 7. 8. 2000 (item 57, pp. 1–11; "
        "adopted at the Assembly's 11th session, 27. 6. 2000, Broj: 02-01-XI-093/00; proclaimed by the Ukaz of 25. 7. 2000, Broj: "
        "01-I-079/00), in force on the eighth day after publication (čl. 92: 15. 8. 2000).",
        SITE.format(register=REGISTER, files="a scan of the gazette pages, the Croatian edition (one JPEG 2000 image a page, no text "
                    "layer): " + files_note(["nn-hnz-05-2000.pdf"])),
        "Transcribed by hand (MH-780) from renderings of the pages: scripts/corpus/transcribed/" + TRANSCRIPTION.name + ". The print is "
        "clear on every page. There is no second text to compare with; a second reader compared the transcription with "
        "all 11 pages and found no difference. Words divided at a line end are joined.",
        UNNUMBERED.format(cite="iz stavka 1. ovog članka", items="'1.', and 'a)' under čl. 17 item 2"),
        "Kept as printed: 'posebnm' (čl. 17), 'osigurnja' (čl. 41), 'pribavljane', 'pribavljanu', 'organiziraja' (čl. 54, 55), "
        "'navršene,u pravilu,' (čl. 28), 'pripravnik' for the 'vježbenik' (čl. 35); čl. 40 st. 2 cites 'stavku 1. članka 38.' for the "
        "yearly medical examination, which is čl. 40 st. 1; čl. 42 item 1 cites 'članka 40. stavka 3.', where the refusal that ends "
        "employment is st. 4; čl. 52 st. 3 item 5 lets the educators' council 'donosi' the yearly plan that čl. 25 st. 3 gives to the "
        "governing board.",
        CHECKED.format(found="no act amends the law on any list (its bylaws are in 2/04 (item 356), 4/04 (item 408) and 6/05 (item 156)). "
                       "A new Zakon o predškolskom odgoju i obrazovanju is only a draft: the Assembly accepted the Nacrt on "
                       "13. 5. 2025 and ordered a public debate of 60 days; no later post reports its adoption."),
    ], {"issue": "5/00", "date": "2000-08-07", "source": "the running header of the issue's pages: 'Ponedjeljak, 7. kolovoza 2000. … "
        "Broj 5/2000 - Strana 1'"}, {"paragraphs_by_position": True})


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in the acts' raw/ folders")
    parser.add_argument("--compare", action="store_true", help="list the adult education law's articles whose paragraphs, "
                        "lines or numbers differ from the Croatian edition's")
    args = parser.parse_args()
    build_adult(args.offline, args.compare)
    build_inspection(args.offline)
    build_recognition(args.offline)
    build_preschool(args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
