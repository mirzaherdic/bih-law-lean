#!/usr/bin/env python3
"""Ingests the FBiH Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene
djelatnosti u zdravstvenim ustanovama, Službene novine FBiH 5/20 (MH-495).

  python3 scripts/corpus/fbih_health_facilities.py [--offline]

The Federal Minister of Health's rulebook under čl. 55 st. (4) of the Zakon o zdravstvenoj zaštiti (46/10, 75/13).
The issue MH-495 asked for the rulebook of 26/12 with its amendments (23/13, 90/13, 15/14, 82/14, 83/15, as the USK
Zakon o uvjetima za rad Kantonalne bolnice 12/17 čl. 6 cites it); the act lists of Službene novine FBiH show two
further amendments (58/18, 89/18) and a new rulebook of the same title in 5/20 (22. 1. 2020), whose čl. 221 repeals
26/12 with all eight acts. The act in force is 5/20 as amended by the Pravilnik o izmjenama i dopunama in 1/26
(9. 1. 2026), whose text was not found: it is not applied (meta.json notes and validity say so).

Source: uip-zzh.com (Uprava za inspekcijske poslove Županije Zapadnohercegovačke, the cantonal inspection
administration, 'Legislativa → Inspektorat zdravstva i veterinarstva'), which posts the gazette pages 73-102 of
5/20: the end of the Bosnian text (čl. 219-222), the **whole Croatian text**, and the start of a judgment of the
Constitutional Court of the Federation (Serbian). The Bosnian and Serbian texts (pp. 44-72) were not found. The
Federal Ministry of Health posts only the repealed 26/12 (its law page) and names 5/20 in its list of regulations.

fetch_act.py's splitter is used in-process after these corrections, all written to meta.json notes:
  - the text starts at the Croatian preamble ('Na temelju članka 55. …'), so the Bosnian tail is left out; the
    signature after čl. 222 ends the act (fetch_act's SIGNATURE), so the Court's judgment is left out;
  - division titles are taken out before splitting and set on the articles here (divisions): chapters
    ('POGLAVLJE'), sections ('Odjeljak A.'), subsections ('Pododjeljak A.1.' with the title on the next line),
    joined in "part", and the lettered sub-titles over articles ('a) Djelatnost obiteljske medicine') as
    "section"; the splitter does not know 'Pododjeljak' and nests the lettered sub-titles;
  - an article without numbered paragraphs prints its title in parentheses on the line above the text, and the
    text layer joins the two ('(Sanitarni čvor) Sanitarni čvor …'): the title is split off (SPLIT_TITLE), as it
    is on its own line in the articles whose paragraphs are numbered.

--offline re-splits the original already downloaded to raw/.
"""
import argparse
import datetime as dt
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import fetch_act  # noqa: E402

ROOT = HERE.parent.parent
SLUG = "pravilnik-o-blizim-uvjetima-prostora-opreme-i-kadra-za-osnivanje-i-obavljanje-zdravstvene-djelatnosti-u-zdravstvenim-ustanovama"
FOLDER = ROOT / "corpus" / "fbih" / SLUG
TITLE = ("Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti "
         "u zdravstvenim ustanovama")
GAZETTE = "Službene novine Federacije BiH 5/20"
URL = "https://uip-zzh.com/Datoteke/Legislativa/5_20251117_1012_pravilnik-o-blizim-uvjetima-prostora-opreme-i-kadra-za-5-20.pdf"
RAW = "5_20251117_1012_pravilnik-o-blizim-uvjetima-prostora-opreme-i-kadra-za-5-20.pdf"
START = ("Na temelju članka 55. stavak (4) Zakona o zdravstvenoj zaštiti (\"Službene novine Federacije BiH\", "
         "br. 46/10 i 75/13), federalni ministar zdravstva donosi")
# "(Title) Text …" on the line after an article heading: the title of an article without numbered paragraphs.
SPLIT_TITLE = re.compile(r"^(\([^()]+\)) ([A-ZČĆŽŠĐ].*)$")
REPLACE: list[tuple[str, str]] = []
# Sentences the text layer breaks at a column or page end, read on the pages: the ranges 'čl. 2.-' / '17.' (čl. 78
# st. (1)) and 'čl. 136.-' / '148.' (čl. 150 st. (1)), whose second number would start a list item; čl. 215 st. (1) ('… u smislu članka 57.
# st.' / '(2) i (3) Zakona …', which would start a paragraph), and the lines inside a paragraph or list item whose
# sentence goes on in the next column (čl. 11, 23, 36 st. (1), 43 st. (1), 51 st. (6), 119 st. (1), 134 st. (2), 135
# st. (1), 137 st. (2), 150 (the delivery room's equipment), 151 item b), 155 item v), 187, 215 st. (2) item e)).
JOIN = ["(1) Zahtjev za utvrđivanje ispunjenosti uvjeta prostora, opreme i kadra za osnivanje",
        "(Telekomunikacijski uređaji) Zdravstvene ustanove, s obzirom na",
        "(Stručni kadar) Za osnivanje doma zdravlja potrebno je imati uposlen",
        "(1) Za djelatnost polivalentnih patronažnih sestara-tehničara",
        "(1) Ordinacija za ginekološke preglede i liječenje ima sljedeću opremu",
        "(6) U stomatološkoj ordinaciji u kojoj se obavlja inhalacijska sedacij",
        "(1) Za djelatnost ortodontsko-tehničkog laboratorija osigurava se slje",
        "- koji ne zahtijevaju posebnu intraoperacijsku skrb i poslijeoperacijs",
        "(1) Ukoliko poliklinika pruža uslugu po načelu dnevne bolnice mora ima",
        "(2) Uvjeti prostora, kadra i opreme za kantonalnu bolnicu uređuju se k",
        "b) Odjel urologije treba imati na raspolaganju operacijsku salu sa opr",
        "v) na bolničkim odjelima u kojima je osnovan telemedicinski pristupni ",
        "(Oprema za preradu, čuvanje i distribuciju krvi i krvnih sastojaka) Za",
        "e) dokazi o uspostavljenom sustavu upravljanja medicinskim otpadom suk",
        "Rađaona mora imati sljedeću opremu: instrumentarij za ginekološki",
        "(1) Za osnivanje i rad ustanova za palijativnu njegu mora ispunjavati",
        "(1) Opća bolnica se može oformiti i obavljati zdravstvenu djelatnost"]
# A word broken at the column end that the join above leaves with its hyphen and a space (čl. 119 st. (1)).
WORD_JOINS = [("mikromo- torom", "mikromotorom")]
# Division titles: 'POGLAVLJE III. UVJETI GLEDE PROSTORA, OPREME' (its title may go on in capitals on the next
# line), 'Odjeljak A. Dom zdravlja', 'Pododjeljak A.2.' with its title on the next line, and lettered sub-titles
# ('a) Djelatnost obiteljske medicine') right above an article heading: a capital after the letter, no colon and
# no final punctuation (list items that end an article are lower case or end in '.').
# Compounds broken at a line end after their hyphen ('sestra-' / 'tehničar'), which pdf_text.py joins without it:
# the hyphen is put back (the first part, the second part's start, the number of such joins). Each is a compound the
# text prints with its hyphen inside a line too, or an adverb-adjective compound written with one in Croatian
# ('administrativno-financijskih', 'prostorno-komunikacijski'; 'sestara-tehničara-' / 'služba sestara u zajednici', čl. 36). Words joined at a line end that are one word
# ('dijagno-' / 'stike', 'mikrobio-' / 'loške', 'uro-' / 'katetere', which the text also prints 'urokatetere') stay joined.
COMPOUNDS = [("sestra", "tehničar", 10), ("sestara", "tehničar", 5), ("sestre", "tehničar", 4),
             ("medicinsko", "biokemijsk", 1), ("medicinsko", "tehničk", 2), ("sanitarno", "tehničk", 2),
             ("specijalističko", "konzultativn", 2), ("administrativno", "financijsk", 3),
             ("prostorno", "komunikacijsk", 1), ("tehničara", "služba", 2)]
CHAPTER = re.compile(r"^POGLAVLJE [IVX]+\. ")
SECTION = re.compile(r"^Odjeljak [A-Z]\. ")
SUBSECTION = re.compile(r"^Pododjeljak [A-Z]\.\d+\.$")
SUBTITLE = re.compile(r"^[a-z]\) [A-ZČĆŽŠĐ][^:]*[^.,;:]$")

NOTES = [
    "Text: the Croatian version of the gazette pages of Službene novine Federacije BiH 5/20 (22. 1. 2020, pp. 73-102), "
    "as posted by uip-zzh.com (Uprava za inspekcijske poslove Županije Zapadnohercegovačke, 'Legislativa', file "
    "uploaded 17. 11. 2025): a text layer with proper Unicode. The pages hold the end of the Bosnian text (čl. 219-222 "
    "and the signature), the whole Croatian text (its own signature: 'Broj 05-02-5887-1/19, 14. siječnja 2020. "
    "godine, Sarajevo, Ministar Doc. dr. Vjekoslav Mandić, v. r.') and the start of a judgment of the Constitutional "
    "Court of the Federation; only the Croatian text is ingested. The Bosnian (pp. 44-72) and Serbian texts were not "
    "found on an official site (MH-495; see corpus/SOURCES.md). Adopted by the Federal Minister of Health under čl. 55 "
    "st. (4) of the Zakon o zdravstvenoj zaštiti (46/10, 75/13); in force on the eighth day after publication (čl. 222), "
    "30. 1. 2020.",
    "Repeal: čl. 221 repeals the Pravilnik of the same title in 26/12 with its amendments 23/13, 90/13, 15/14, 82/14, "
    "83/15, 58/18 and 89/18 (each in the act lists of Službene novine FBiH, gazette_toc.py). That earlier rulebook is "
    "the one the USK Zakon o uvjetima za rad Kantonalne bolnice (12/17, čl. 6) cites; its 26/12 gazette pages (all "
    "three versions, pp. 37-104) are on the Federal Ministry of Health's page of the Zakon o zdravstvenoj zaštiti "
    "(fmoh.gov.ba/uploads/files/Pravilnik_uvjetima_za_zdravstvene_ustanove.pdf), not ingested.",
    "**The Pravilnik o izmjenama i dopunama Pravilnika o bližim uvjetima prostora, opreme i kadra za osnivanje i "
    "obavljanje zdravstvene djelatnosti u zdravstvenim ustanovama, Službene novine Federacije BiH 1/26 (9. 1. 2026), is "
    "not applied: its text was not found on a free official site**, so the articles it changes are not known and this "
    "text is the 5/20 text as published, not the text in force. The act list of 1/26 names it (after the Naredba o "
    "izmjenama i dopunama Naredbe o standardima i normativima, before a judgment of the Constitutional Court of the "
    "Federation); searched on 2026-12-17: sluzbenilist.ba (act texts and issue PDFs need a subscription), fmoh.gov.ba "
    "(the law's page, the list of regulations of 20. 7. 2023, the Wayback Machine's 2025-2026 captures of the site), "
    "uip-zzh.com (its legislation page, uploads of November 2025 and later), dztuzla.ba (media library; its scan of the "
    "Naredba 1/26 holds gazette pp. 106-133 only, MH-411) and web searches.",
    "Amendments: the act lists of Službene novine FBiH 2020-2026 (to 97/26; gazette_toc.py --match \"BLIZIM UVJETIMA "
    "PROSTORA\" and \"PROSTORA, OPREME I KADRA\"; issues 2022/004, 005 not conclusive) list one act amending 5/20, the "
    "Pravilnik o izmjenama i dopunama in 1/26 (not applied, above). The Federal Ministry of Health's list of regulations "
    "(updated 20. 7. 2023) cites the rulebook as 5/20.",
    "Printed as in the gazette: the heading of čl. 87 is 'Član 87.' (Bosnian) in the Croatian text.",
    "Article titles: each article has a title in parentheses. Where the article's paragraphs are numbered the title is "
    "a line of its own; where they are not, the text layer joins it to the first line of the text ('(Sanitarni čvor) "
    "Sanitarni čvor za pacijente …'), and scripts/corpus/fbih_health_facilities.py splits it off before splitting the "
    "articles.",
]

ENTRY = "Ovaj pravilnik stupa na snagu osmog dana od dana objave u \"Službenim novinama Federacije BiH\"."
VALIDITY = {
    "in_force": {"date": "2020-01-30", "evidence": "reckoned", "rule": "published_plus_8", "article": "čl. 222",
                 "words": ENTRY},
    "applies_from": {"date": "2020-01-30", "evidence": "reckoned", "rule": "from_in_force", "article": "čl. 222",
                     "words": ENTRY,
                     "note": "the act names no other day of application: applied from its entry into force"},
    "ends": {"unrepealed": "the act lists of Službene novine FBiH 2020–2026 (gazette_toc.py --gazette fbih --match "
                           "'BLIZIM UVJETIMA PROSTORA' --match 'PROSTORA, OPREME I KADRA', read 2026-12-17, MH-495; "
                           "issues 2022/004, 005 not conclusive) list the rulebook (5/20), the Pravilnik o izmjenama i "
                           "dopunama in 1/26 and no act repealing it."},
    "note": "The Pravilnik o izmjenama i dopunama, Službene novine FBiH 1/26 (9. 1. 2026), changes provisions not known "
            "here (its text was not found, MH-495): their own dates are not recorded.",
    "issue": "MH-495",
}


def get(url: str, path: Path, offline: bool) -> bytes:
    if offline:
        return path.read_bytes()
    req = urllib.request.Request(url, headers={"User-Agent": fetch_act.USER_AGENT})
    with urllib.request.urlopen(req, timeout=120) as r:
        data = r.read()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)
    return data


def split_titles(lines: list[str]) -> tuple[list[str], int]:
    """The title '(…)' joined to the first line of an article's text is put on a line of its own."""
    out: list[str] = []
    count = 0
    for i, line in enumerate(lines):
        m = SPLIT_TITLE.match(line)
        if m and i and fetch_act.ARTICLE.match(lines[i - 1]):
            out += [m.group(1), m.group(2)]
            count += 1
        else:
            out.append(line)
    return out, count


def divisions(lines: list[str]) -> tuple[list[str], dict[str, tuple[str, str]]]:
    """Division title lines taken out of the text; for each article heading ('Članak 27.') its part (chapter /
    section / subsection, outermost first) and its lettered sub-title (corpus/README.md "section")."""
    out: list[str] = []
    found: dict[str, tuple[str, str]] = {}
    chapter = section = subsection = subtitle = ""
    i = 0
    while i < len(lines):
        line = lines[i]
        if CHAPTER.match(line):
            title = line
            while i + 1 < len(lines) and lines[i + 1].isupper() and not SECTION.match(lines[i + 1]):
                i += 1
                title += " " + lines[i]
            chapter, section, subsection, subtitle = title, "", "", ""
        elif SECTION.match(line):
            section, subsection, subtitle = line, "", ""
        elif SUBSECTION.match(line):
            i += 1
            subsection, subtitle = f"{line} {lines[i]}", ""
        elif SUBTITLE.match(line) and i + 1 < len(lines) and fetch_act.ARTICLE.match(lines[i + 1]):
            subtitle = line
        else:
            m = fetch_act.ARTICLE.match(line)
            if m:
                found["čl. " + m.group(3) + m.group(4)] = (" / ".join(filter(None, [chapter, section, subsection])),
                                                           subtitle)
            out.append(line)
        i += 1
    return out, found


def rehyphenate(articles: list[dict]) -> list[str]:
    """Puts back the hyphen of the COMPOUNDS; checks the number of each."""
    done = []
    for first, second, expected in COMPOUNDS:
        word = re.compile(rf"\b({first})({second})")
        count = 0
        for a in articles:
            for key in ("heading",):
                if key in a:
                    a[key], n = word.subn(r"\1-\2", a[key])
                    count += n
            for i, p in enumerate(a["paragraphs"]):
                a["paragraphs"][i], n = word.subn(r"\1-\2", p)
                count += n
        if count != expected:
            raise SystemExit(f"{first}-{second}…: {count} joins, expected {expected}")
        done.append(f"{first}-{second}… ({count})")
    for old, new in WORD_JOINS:
        count = 0
        for a in articles:
            for i, p in enumerate(a["paragraphs"]):
                count += p.count(old)
                a["paragraphs"][i] = p.replace(old, new)
        if count != 1:
            raise SystemExit(f"{old!r}: found {count} times, expected 1")
    return done


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--offline", action="store_true")
    args = ap.parse_args()
    raw = get(URL, FOLDER / "raw" / RAW, args.offline)
    lines, fix_notes = fetch_act.prepare(fetch_act.lines_of(raw, RAW, "application/pdf"), None, REPLACE,
                                         start=START, join=JOIN)
    lines, split = split_titles(lines)
    lines, structure = divisions(lines)
    articles = fetch_act.split_articles(lines, numbered_paragraphs=False, preamble_start="Na temelju članka 55.")
    for a in articles:
        if a["article"] == "preambula":
            continue
        part, subtitle = structure[a["article"]]
        a.pop("part", None)
        a.pop("section", None)
        rest = {k: a.pop(k) for k in list(a) if k != "article"}
        if part:
            a["part"] = part
        if subtitle:
            a["section"] = subtitle
        a.update(rest)
    compounds = rehyphenate(articles)
    problems = fetch_act.check_sequence(articles)
    if problems:
        raise SystemExit("irregular article sequence: " + "; ".join(problems))
    untitled = [a["article"] for a in articles if "heading" not in a and a["article"] != "preambula"]
    if untitled:
        raise SystemExit(f"articles without a title: {untitled}")
    meta_path = FOLDER / "meta.json"
    old = json.loads(meta_path.read_text(encoding="utf8")) if meta_path.exists() else {}
    meta = {
        "title": TITLE,
        "jurisdiction": "fbih",
        "rank": "bylaw",
        "gazette": GAZETTE,
        "source_urls": [URL],
        "fetched_at": old.get("fetched_at") if args.offline and old.get("fetched_at")
        else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": fetch_act.count_articles(articles),
        "published": {"issue": "5/20", "date": "2020-01-22",
                      "source": "act list of Službene novine FBiH 5/20 on sluzbenilist.ba (gazette_toc.py) and the "
                                "gazette pages' running headers"},
        "notes": NOTES + [f"Titles split off the first line of the text: {split} articles.",
                          "Compounds broken at a line end after their hyphen, the hyphen kept: " + ", ".join(compounds)
                          + "; 'mikromo-' / 'torom' at a column end (čl. 119 st. (1)) is joined as 'mikromotorom'"
                          + "; other words broken at a line end are joined without the hyphen (e.g. 'dijagnostike', "
                          "'mikrobiološke', 'urokatetere', as the text also prints it inside a line)."] + fix_notes,
    }
    meta["validity"] = VALIDITY
    for key in ("norms_partial",):
        if old.get(key):
            meta[key] = old[key]
    FOLDER.mkdir(parents=True, exist_ok=True)
    meta_path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    print(f"{FOLDER.relative_to(ROOT)}: {len(articles)} articles")


if __name__ == "__main__":
    main()
