#!/usr/bin/env python3
"""Ingests the FBiH Opšti uslovi za isporuku i snabdijevanje električnom energijom of FERK (59/24, 43/25; MH-1456).

  python3 scripts/corpus/fbih_electricity_supply.py [--offline]

Why: the bylaw under čl. 112 of the Zakon o električnoj energiji (60/23, fbih_electricity.py) decides who is connected to the
distribution network, buildings without a building permit included (čl. 17 and 44).

Text: the gazette pages 59/24 (text-layer PDF posted by FERK, the regulator), their Bosnian text; the amending decision 43/25,
read on its gazette page (Elektroprivreda BiH's copy), is applied from amendments/fbih-<slug>.json (amend.py). --offline uses the files in the act's raw/ folder.
Python 3 standard library only.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import amend  # noqa: E402
from fetch_act import ARTICLE, ROOT, USER_AGENT, check_sequence, count_articles, split_articles  # noqa: E402
from pdf_text import pdf_lines  # noqa: E402

SLUG = "opsti-uslovi-za-isporuku-i-snabdijevanje-elektricnom-energijom"
FOLDER = ROOT / "corpus" / "fbih" / SLUG
EDITS = Path(__file__).resolve().parent / "amendments" / f"fbih-{SLUG}.json"
FERK = "https://www.ferk.ba/_ba/images/stories/"
PAGES = FERK + "2024/63_opsti_uslovi_za_isporuku_i_snabdijevanje_elektricnom_energijom_59_24_bs.pdf"
PAGES_SHA256 = "36c68deec1cf20c1ca641141e7d524e2ed8d7045d565120af61b0cdb0991fe1c"
DECISION = ("https://mojaenergija.epbih.ba/wp-content/uploads/2023/12/FERK_Odluka-o-izmjenama-i-dopunama-Opstih-uslova-za-isporuku-"
            "i-snabdijevanje-el.-en.-Sl.-novine-FBiH-43-2025-od-11.06.2025-1.pdf")
DECISION_FERK = FERK + "2025/odluka_izmjena_opstih_uslova_bs.pdf"
DECISION_SHA256 = "79c34301f9a6427e520688e239160489acd8d99a9bd517b996c360104eb9bb1a"

HEADING = re.compile(r"Član \d+\.$")
ITEM = re.compile(r"\(\d+\)\s|[a-z]{1,2}\)\s|\d{1,2}\)\s")
DOUBLED = re.compile(r"(?<=[;,]) (?=([a-z])\1\) )")          # "…; aa) …": the extractor joins the items after z)
AFTER_POINT = re.compile(r"(?<=;) (?=uu\) )")                # čl. 3: uu) follows tt) 3)
# Hyphens of compounds divided at a line end, which the extractor drops (read in the PDF's lines).
HYPHENS = {"odgojnoobrazovnih": "odgojno-obrazovnih", "stambenoposlovne": "stambeno-poslovne", "ODSu ili": "ODS-u ili",
           "lice ODSa": "lice ODS-a"}
# Column and page breaks inside a sentence whose next line starts with a capital.
CONTINUED = ("FERK) propisuje:", "Metodologija).")

NOTES = [
    "Bylaw of the Regulatorna komisija za energiju u Federaciji Bosne i Hercegovine (FERK) under čl. 112 of the Zakon o električnoj "
    "energiji Federacije Bosne i Hercegovine (60/23), adopted on 24. 7. 2024 (broj 06-02-1-632-18/24), Službene novine Federacije BiH "
    "59/24 of 31. 7. 2024, in force on the eighth day after publication (čl. 86). It ended the Opšti uslovi za isporuku električne "
    "energije 89/14, 7/18, 84/19 and 101/22 (čl. 84, not ingested).",
    "Text: the Bosnian text of the gazette pages 59/24 (p. 33 on), a text-layer PDF posted by FERK, split by "
    "scripts/corpus/fbih_electricity_supply.py. Not compared with a second copy.",
    "43/25 (Odluka o izmjenama i dopunama, adopted on 29. 5. 2025, published on 11. 6. 2025, in force on the eighth day after "
    "publication, its čl. 6) is applied by the project, read on its gazette page 43/25 p. 96 (posted by Elektroprivreda BiH); FERK's own copy "
    "of the decision has the same wording: čl. 15, 24, 32, 40 and 71 "
    "(scripts/corpus/amendments/fbih-" + SLUG + ".json).",
    "NOT applied: a further amending decision FERK adopted on 22. 12. 2026 (broj 06-02-1-1164-14/26; čl. 7, 8, 14, 15, 32, 51, 56, 59, 62, "
    "63, 66, 74, 81 and 82), in force on the eighth day after publication. The act lists of Službene novine FBiH up to 100/26 "
    "(23. 12. 2026) do not show it (gazette_toc.py --gazette fbih, read 2026-12-24, MH-1456); they show no other act amending 59/24.",
    "Kept as published: Cyrillic 'ј' inside Latin words (čl. 51, 56, 57, 82); čl. 14 st. (3) and (4), of which (4) repeats (3) with two more "
    "rulebooks, and the unnumbered second sentence of st. (2); čl. 18 tač. h) 'faktorom snage (cos() nižim od 0,95', a lost letter φ; "
    "čl. 2 'Opštih uvjeta'; čl. 3 tač. x) and tt) without quotation marks; čl. 46 'i i investicionog'; čl. 71 st. (1) ends with a comma, as 43/25 deleted its last point only. The full stop and comma that end the "
    "Prilog ('godinu dana.,') are read as a full stop.",
    "The Prilog (methodology for unauthorised consumption, čl. 85) numbers its own articles 1 to 6; they are paragraphs of the entry "
    "'Prilog'. Its čl. 1 st. (2) cites 'zapisnika … iz člana 62. stav (4) ovih Opštih uslova'; čl. 62 has three paragraphs, and the "
    "record of the inspection is in čl. 63 st. (4).",
    "43/25 čl. 5 moved the points of čl. 71 st. (1) by one but left čl. 74 st. (1) ('od tačke e) do tačke j)') as it was; the decision "
    "of 22. 12. 2026 (čl. 12) corrects it to 'od tačke f) do tačke k)'.",
]


def source(name: str, url: str, sha256: str, offline: bool) -> bytes:
    path = FOLDER / "raw" / name
    if offline:
        raw = path.read_bytes()
    else:
        with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": USER_AGENT}), timeout=60) as response:
            raw = response.read()
    if hashlib.sha256(raw).hexdigest() != sha256:
        raise SystemExit(f"{url} is not the file that was read")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def title_and_text(line: str) -> list[str]:
    """'(Predmet) Opštim uslovima …' under an article heading: the title and the text on lines of their own."""
    depth = 0
    for i, c in enumerate(line):
        depth += (c == "(") - (c == ")")
        if depth == 0:
            return [part for part in (re.sub(r"\s+\)$", ")", line[:i + 1]), line[i + 1:].strip()) if part]
    raise SystemExit(f"unclosed title: {line}")


def act_lines(raw: bytes) -> tuple[list[str], list[str]]:
    """The lines of the articles and of the Prilog, one per paragraph, item or title."""
    lines = pdf_lines(raw, protect=ARTICLE)
    first = next(i for i, line in enumerate(lines) if line.startswith("DIO PRVI - "))
    last = next(i for i, line in enumerate(lines) if line.startswith("Na temelju članka 112."))
    out: list[str] = []
    for line in lines[first:last]:
        for old, new in HYPHENS.items():
            line = line.replace(old, new)
        previous = out[-1] if out else ""
        if previous.startswith(("DIO ", "POGLAVLJE ")) and line.isupper() and not line.startswith("POGLAVLJE "):
            out[-1] += " " + line
        elif HEADING.match(previous):
            out += title_and_text(line)
        elif line in CONTINUED or (line[:1].islower() and not ITEM.match(line)):
            out[-1] += " " + line
        else:
            out.append(line)
    out = [part for line in out for piece in DOUBLED.split(line)[::2] for part in AFTER_POINT.split(piece)]
    end = next(i for i, line in enumerate(out) if line.startswith("Broj 06-02-1-632-18/24"))
    return out[:end], out[out.index("PRILOG") + 1:]


def annex(lines: list[str]) -> dict:
    start = lines.index("Član 1.")
    paragraphs: list[str] = []
    for line in lines[start:]:
        if HEADING.match(line) or re.match(r"\(\d+\) ", line):
            paragraphs.append(line)
        elif not paragraphs[-1].count("\n") and HEADING.match(paragraphs[-1]):
            paragraphs[-1] += "\n" + line          # the article's title
        elif HEADING.match(paragraphs[-1].split("\n")[0]) and not ITEM.match(line):
            paragraphs.append(line)                # the text of an article without numbered paragraphs
        else:
            paragraphs[-1] += "\n" + line
    paragraphs[-1] = paragraphs[-1].removesuffix(",")
    return {"article": "Prilog", "heading": " ".join(lines[:start]), "paragraphs": paragraphs}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    raw = source("sn-fbih-59-2024.pdf", PAGES, PAGES_SHA256, args.offline)
    source("sn-fbih-43-2025.pdf", DECISION, DECISION_SHA256, args.offline)
    lines, prilog = act_lines(raw)
    sections = {lines[lines.index(line) + 1]: line for line in lines if line.startswith("Odjeljak ")}
    articles = split_articles([line for line in lines if not line.startswith("Odjeljak ")])
    if check_sequence(articles) or count_articles(articles) != 86:
        raise SystemExit(f"{count_articles(articles)} articles, expected 86: {check_sequence(articles)[:5]}")
    section = ""
    for k, a in enumerate(articles):               # "Odjeljak A.", "B." of one chapter
        section = sections.get(a["article"].replace("čl.", "Član") + ".", section if a["part"] == articles[k - 1]["part"] else "")
        if section:
            articles[k] = {"article": a["article"], "part": a["part"], "section": section,
                           "heading": a["heading"], "paragraphs": a["paragraphs"]}
    amend.apply(articles, json.loads(EDITS.read_text(encoding="utf8")))
    articles.append(annex(prilog))
    path = FOLDER / "meta.json"
    previous = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta = {
        "title": "Opšti uslovi za isporuku i snabdijevanje električnom energijom", "jurisdiction": "fbih", "rank": "bylaw",
        "gazette": "Službene novine Federacije BiH 59/24, 43/25", "source_urls": [PAGES, DECISION, DECISION_FERK],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": 86, "notes": NOTES,
        "published": {"issue": "59/24", "date": "2024-07-31",
                      "source": "the gazette pages ('Srijeda, 31. 7. 2024.', Broj 59) and the act list on sluzbenilist.ba (MH-1456)"},
    }
    meta.update({key: previous[key] for key in ("norms_partial", "validity") if key in previous})
    (FOLDER / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{FOLDER.relative_to(ROOT)}: {len(articles)} entries")
    return 0


if __name__ == "__main__":
    sys.exit(main())
