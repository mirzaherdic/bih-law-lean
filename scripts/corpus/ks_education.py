#!/usr/bin/env python3
"""Ingests the education laws of Kanton Sarajevo (roadmap phase 5; MH-220) from Službene novine Kantona Sarajevo.

  python3 scripts/corpus/ks_education.py [--offline] [--only SLUG]

The canton's laws on primary, secondary and higher education, each in its current version
(corpus/sources/canton-sarajevo.md, "Kanton Sarajevo: education laws (MH-220)"):

  * Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo, 27/24: one law for primary and
    secondary schools, which replaced the Zakon o osnovnom odgoju i obrazovanju and the Zakon o srednjem obrazovanju
    (both 23/17, amended 2017–2021); no amending act in the act lists 2024–2026;
  * Zakon o visokom obrazovanju, 36/22, with the Zakon o izmjenama i dopuni Zakona o visokom obrazovanju 28/25
    applied by amend.py (scripts/corpus/amendments/canton-sarajevo-zakon-o-visokom-obrazovanju.json).

Sources: gazette pages with a text layer. 27/24 is posted by the Ministry for Upbringing and Education
(mo.ks.gov.ba, 'Propisi ministarstvo'), 36/22 by the Ministry for Science, Higher Education and Youth
(mon.ks.gov.ba, 'Propisi'), 28/25 by the University of Sarajevo (unsa.ba), as neither ministry posts it. The recipe

  1. reads the text layer (pdf_text.page_lines); issue 27/24 draws č, Č, ž, Ž, đ in its fonts on wrong code points
     ('ĉ', 'Ĉ', 'ţ', 'Ţ', 'Ċ'), corrected before lines are joined;
  2. drops the running headers (pdf_text.drop_running), joins lines into paragraphs and rejoins lines broken at
     column and page ends (usk_education.joined_lines and rejoin, with zdk_education's reading of two-letter items);
  3. resolves each hyphen at a line end as zdk_education.resolve_hyphens does (kept where the act prints the
     compound with its hyphen inside a line, dropped where it prints the joined word inside a line, otherwise by
     the lists "compounds" and "divided", read on the page);
  4. cuts the act from its title to the signature ('Broj 01-02-…'), splits it with fetch_act.split_articles, moves
     article titles printed on the line of the text into the heading, checks that the articles hold the cut text
     word for word, applies the edit list (every inserted text checked against the amending act's text) and writes
     corpus/canton-sarajevo/<slug>/{meta.json,articles.jsonl}.

--offline uses the files already in each act's raw/ folder.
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
import usk_education as usk  # noqa: E402
import zdk_education as zdk  # noqa: E402  (its import also sets usk.broken to its reading of two-letter items)
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-sarajevo"
GAZETTE_NAME = "Službene novine Kantona Sarajevo"
WRONG_CODE_POINTS = ("ĉĈţŢĊ", "čČžŽđ")
# The higher education law čl. 3 letters its definitions on to four letters ('zzz)', 'aaaa)' … 'cccc)', each on a line
# of its own on page 4 of the file); usk_education reads items of up to three letters, so a four-letter item would be
# joined to the item before: both patterns are widened here (they are read when the functions run).
usk.ITEM = re.compile(pdf_text.ITEM.pattern + r"|^([a-zčćđšž])\2{1,3}\)\s")
usk.LETTERED = re.compile(r"^([a-zčćđšž]|([a-zčćđšž])\2{1,3})\)\s")

# Each file read (2026-12-21): its URL and the SHA-256 of the copy read.
FILES = {
    "27/24": {
        "url": "https://mo.ks.gov.ba/sites/mo.ks.gov.ba/files/2024-07/Zakon%20o%20osnovnom%20i%20srednjem%20obrazovanju.pdf",
        "file": "mo-ks-zakon-o-osnovnom-i-srednjem-obrazovanju-27-24.pdf",
        "sha256": "9c499ae6dc0cae9332738479ab3d0d67937deedde468af25f72c3b9795492e01",
        "date": "2024-07-11", "masthead": "Godina XXIX - Broj 27, Četvrtak, 11. 7. 2024. godine"},
    "36/22": {
        "url": "https://mon.ks.gov.ba/sites/mon.ks.gov.ba/files/2024-01/Zakon%20o%20visokom%20obrazovanju%202022..pdf",
        "file": "mon-ks-zakon-o-visokom-obrazovanju-36-22.pdf",
        "sha256": "e866dceac5c4912a66f89841660e375cf61cf8c6ddf49bc6d30e952bcf700678",
        "date": "2022-09-08", "masthead": "Godina XXVII - Broj 36, Četvrtak, 8. 9. 2022. godine"},
    "28/25": {
        "url": "https://unsa.ba/sites/default/files/dodatak/2025-07/ZVO%2028-25.pdf",
        "file": "unsa-zvo-28-25.pdf",
        "sha256": "4a6bdcd1442c44b1543dfd77c3c868febc571611ab488467bfa70140a97023a2",
        "date": "2025-07-17", "masthead": "Godina XXX - Broj 28, Četvrtak, 17. 7. 2025. godine"},
}

ACTS = {
    "zakon-o-odgoju-i-obrazovanju-u-osnovnoj-i-srednjoj-skoli-u-kantonu-sarajevo": {
        "title": "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo",
        "issue": "27/24", "expected": 141, "translate": WRONG_CODE_POINTS,
        "signature": "Broj 01-02-32271/24",
        # line-end hyphens the act prints nowhere else inside a line (read on the page)
        "compounds": ("Individualno-prilagođeni", "Ministarstvo-predsjednik", "e-učenje", "kreativno-produktivne",
                      "povijesno-kulturne"),
        "divided": (),
        # lines the layout step left apart inside a sentence (article, end of the line, start of the next): a
        # citation broken at a line end
        "rejoin": (("čl. 47", "Ograničenje iz st. (7), (8), (9),", "(10) i (11) ovog člana"),
                   ("čl. 83", "vrši se u skladu sa čl.", "63., 64., 65., 66., 67. i 68. ovog zakona."),
                   ("čl. 105", "(\"Službene novine Federacije BiH\", br.", "36/03, 37/03 –Ispravka"),
                   ("čl. 135", "definisana u stavu (5) tač.", "a) i b) ovog člana.")),
        "amendments": [],
    },
    "zakon-o-visokom-obrazovanju": {
        "title": "Zakon o visokom obrazovanju",
        "issue": "36/22", "expected": 180,
        "signature": "Broj 01-02-33095/22",
        "compounds": ("društveno-ekonomskih", "ekspertsko-konsultantske", "legislativno-institucionalni",
                      "pedagoško-metodičkih"),
        # printed joined inside lines far more often than with a hyphen ('naučnoistraživačkog' 31 times,
        # 'naučno-istraživačkog' once; 'umjetničkoistraživačkog' 13 times, 'umjetničko-istraživačkog' never)
        "divided": ("naučno-istraživačkog", "umjetničko-istraživačkog"),
        "rejoin": (("čl. 111", "iz stava (2) tač. a),", "b) i c) ovog člana"),
                   ("čl. 134", "iz člana 112. stav (3) tač. b) i", "c) ovog zakona")),
        "amendments": ["28/25"],
    },
}

# The amending acts: the line their text starts with after the title of the law, and their signature.
AMENDING = {
    "28/25": {"start": "O IZMJENAMA I DOPUNI ZAKONA O VISOKOM", "signature": "Broj 01-02-39639/25"},
}
# The running header of the amending act's second page, which pdf_text.drop_running leaves in a two-page file.
RUNNING = re.compile(r"^(S L U Ž B E N E N O V I N E|Broj \d+ - Strana \d+ KANTONA SARAJEVO .*|"
                     r".* KANTONA SARAJEVO Broj \d+ - Strana \d+)$")


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    info = FILES[number]
    raw = usk.fetch(info["url"], folder / "raw" / info["file"], offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != info["sha256"]:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {info['sha256']}")
    return raw


def act_articles(raw: bytes, act: dict) -> tuple[list[dict], dict]:
    pages = usk.translated(pdf_text.page_lines(raw, skip_white=True), act.get("translate"))
    lines, hyphens = usk.joined_lines(pages)
    start = lines.index("ZAKON")
    end = lines.index(act["signature"])
    lines, dropped, joined = usk.rejoin(lines[start:end], hyphens)
    if dropped:
        raise SystemExit(f"{act['title']}: masthead lines inside the act: {dropped}")
    lines, decided = zdk.resolve_hyphens(lines, hyphens, act)
    articles = usk.unmask(split_articles(usk.mask(lines)))
    headings = zdk.split_headings(articles)
    for article, a_end, b_start in act["rejoin"]:
        a = next(a for a in articles if a["article"] == article)
        found = [k for k, p in enumerate(a["paragraphs"]) if f"{a_end}\n{b_start}" in p]
        if len(found) != 1:
            raise SystemExit(f"{act['title']}: no line break {a_end!r} / {b_start!r} in {article}")
        a["paragraphs"][found[0]] = a["paragraphs"][found[0]].replace(f"{a_end}\n{b_start}", f"{a_end} {b_start}")
        joined.append(f"{article}: {a_end[-25:]!r} / {b_start[:25]!r}")
    # zdk.check_words reads from the first line opening with 'DIO ' or 'Član ': 27/24 opens its first division
    # 'I - OSNOVNE ODREDBE' before čl. 1, so the check starts at the first division title (or heading) after the
    # act's title; the line 'Član 0.' put before it holds no word the check compares
    first = next(i for i, line in enumerate(lines) if i and not re.fullmatch(r"[A-ZČĆŽŠĐ ]+", line))
    zdk.check_words(["Član 0."] + lines[first:], articles, act)
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{act['title']}: {problems[:5]}")
    return articles, {"joined": joined, "hyphens": decided, "headings": headings}


def amending_text(raw: bytes, number: str) -> str:
    """The amending act from its title to its signature, the running header dropped, whitespace collapsed."""
    spec = AMENDING[number]
    lines, hyphens = usk.joined_lines(pdf_text.page_lines(raw, skip_white=True))
    lines = [line for line in lines if not RUNNING.match(line)]
    start = lines.index(spec["start"])
    end = lines.index(spec["signature"])
    body, _, _ = usk.rejoin(lines[start:end], hyphens)
    return " ".join(" ".join(body).split())


SOURCE_NOTES = {
    "27/24": (
        "Source: the gazette pages of Službene novine Kantona Sarajevo 27/24 (the issue's first pages, from its "
        "masthead to the law's signature and the acts after it), posted by the Ministry for Upbringing and Education "
        "of Kanton Sarajevo (Ministarstvo za odgoj i obrazovanje) in its list 'Propisi ministarstvo' "
        "(https://mo.ks.gov.ba/propisi-ministarstvo, entry 'Zakon o osnovnom i srednjem obrazovanju', '27/24'): "
        f"{FILES['27/24']['url']} (SHA-256 {FILES['27/24']['sha256']}). Read 2026-12-21."),
    "36/22": (
        "Source: the gazette pages of Službene novine Kantona Sarajevo 36/22 (from the issue's masthead to the law's "
        "signature and the acts after it), posted by the Ministry for Science, Higher Education and Youth of Kanton "
        "Sarajevo (Ministarstvo za nauku, visoko obrazovanje i mlade) in its list 'Propisi' "
        "(https://mon.ks.gov.ba/propisi, entry 'Zakon o visokom obrazovanju 2022.'): "
        f"{FILES['36/22']['url']} (SHA-256 {FILES['36/22']['sha256']}). Read 2026-12-21. The amending law 28/25 is "
        "not on either ministry's list; it was read in the gazette pages of 28/25 (pages 1–2 of the issue: the "
        "amending law and the start of the next act) posted by the University of Sarajevo, a public institution "
        f"the law governs: {FILES['28/25']['url']} (SHA-256 {FILES['28/25']['sha256']})."),
}

NOTES = {
    "zakon-o-odgoju-i-obrazovanju-u-osnovnoj-i-srednjoj-skoli-u-kantonu-sarajevo": [
        "The law as the Assembly of Kanton Sarajevo adopted it on 9. 7. 2024 (16. Radna sjednica) and published it "
        "in Službene novine Kantona Sarajevo 27/24 of 11. 7. 2024 (Broj 01-02-32271/24); no act has amended it "
        "(amendment check below). One law governs primary and secondary schools; it replaced the Zakon o osnovnom "
        "odgoju i obrazovanju (23/17, 33/17, 30/19, 34/20, 33/21) and the Zakon o srednjem obrazovanju (23/17, "
        "30/19, 33/21), which its final provisions repeal.",
        "Printing slips kept as printed: 'budžetskihkorisnika' (čl. 127 st. (3), no space in the text layer), "
        "'Individualnizirani' (čl. 1 st. (4) tač. g)), 'Nastavni planje' and 'Nastavni programje' (čl. 28 st. (6) and "
        "(7)), 'Ministartsva' (čl. 1 st. (4) tač. bb)), 'pečetka' (čl. 86 st. (1)), 'može ima' (čl. 98 st. (3)); čl. 106 "
        "names the board's chair 'Ministarstva - predsjednik', 'Ministarstvo-predsjednik' and 'Ministarstva predsjednik' "
        "in st. (2), (3) and (4).",
        "Lines that begin a new sentence inside a paragraph or list item (čl. 1 st. (4) tač. i), čl. 10 st. (2), "
        "čl. 44 st. (6), čl. 84 st. (2), čl. 89 st. (2), čl. 127 st. (3)) are kept as lines of that paragraph, as "
        "the gazette prints them without a number of their own.",
    ],
    "zakon-o-visokom-obrazovanju": [
        "No consolidated text: the base is the law as the Assembly of Kanton Sarajevo adopted it on 30. 8. 2022 "
        "(54. Radna sjednica) and published it in Službene novine Kantona Sarajevo 36/22 of 8. 9. 2022 (Broj "
        "01-02-33095/22); the Zakon o izmjenama i dopuni Zakona o visokom obrazovanju (28/25 of 17. 7. 2025, adopted "
        "15. 7. 2025, Broj 01-02-39639/25; in force on the eighth day after its publication, its čl. 4) was applied "
        "by scripts/corpus/amend.py from scripts/corpus/amendments/canton-sarajevo-zakon-o-visokom-obrazovanju.json, "
        "each inserted text checked word for word against the amending law's text. 28/25 replaces čl. 31 (tuition "
        "fees), inserts čl. 172a (norms and standards) and replaces čl. 175 st. (5) and (11) (the dates 30.09.2025 "
        "become 30.09.2028).",
        "Lines that begin a new sentence inside a paragraph or list item (čl. 3 tač. m), the definitions of "
        "'mikrokvalifikacija' and the modules, čl. 24, 72 st. (6), 116 st. (5), 132 st. (2), 165 st. (7)) are kept "
        "as lines of that paragraph, as the gazette prints them without a number of their own. Kept as printed: "
        "'uzmnemiravanja' (čl. 10, čl. 39 tač. g)), 'cjelokupnominovacionom' (čl. 16 st. (1), no space in the text "
        "layer), 'umjetničkoistrživačkog' (čl. 28 st. (2)), 'seksulanog' (čl. 55, 108), 'odražvat' (čl. 58, 60, 68), "
        "'traje traje' (čl. 89 st. (3)), 'listi listi' (čl. 127 st. (2)), čl. 170 'Teološki fakulteti … zadržava'. The "
        "four-letter items of čl. 3 ('aaaa)' … 'cccc)') are lines of their own, as the page prints them.",
    ],
}

FBIH_CHECK = (
    "The act lists of Službene novine Federacije BiH 2022–2026 (gazette_toc.py --gazette fbih, 511 issues; 4 and 5/22 "
    "list no act and their PDFs were not conclusive) show no act whose title names 'VISOKOM OBRAZOVANJU' or 'OSNOVNOJ "
    "I SREDNJOJ', so no decision of the Constitutional Court of the Federation on either law was published there.")

AMENDMENT_CHECKS = {
    "27/24": (
        "Amendment check (2026-12-21, MH-220): the act lists of every issue of Službene novine Kantona Sarajevo "
        "2017–2026 (scripts/corpus/gazette_toc.py --gazette ks; 522 issues; 20, 28 and 40/17, 28 and 43/18, 8/19 and "
        "3/21 list no act and their PDFs were not conclusive) searched for 'OSNOVNOJ I SREDNJOJ', 'ODGOJU I "
        "OBRAZOVANJU', 'OSNOVNOM ODGOJU', 'SREDNJEM OBRAZOVANJU', 'OSNOVNOM I SREDNJEM': the law in 27/24 and no "
        "act amending, correcting or interpreting it (the later hits are bylaws and Government programmes under it: "
        "the pedagogical standards 3/25 and 29/25, rulebooks of 2024–2026). The Ministry's list (read 2026-12-21) "
        "posts the law as '27/24' alone. " + FBIH_CHECK),
    "36/22": (
        "Amendment check (2026-12-21, MH-220): the act lists of every issue of Službene novine Kantona Sarajevo "
        "2017–2026 (scripts/corpus/gazette_toc.py --gazette ks; 522 issues; 20, 28 and 40/17, 28 and 43/18, 8/19 and "
        "3/21 list no act and their PDFs were not conclusive) searched for 'VISOKOM OBRAZOVANJU': after 36/22 only "
        "the amending law 28/25 (the earlier hits are the replaced Zakon o visokom obrazovanju 33/17 and its "
        "amending laws and interpretation, 26/19, 35/20, 40/20, 39/21; and Government decisions naming working "
        "groups for a draft amending law, 6/24, 21/24, 28/24). " + FBIH_CHECK),
}
COURT_NOTES = {
    "36/22": [
        "Constitutional Court of FBiH (MH-1152; the Court's pages in the Internet Archive's copies, read "
        "2026-12-24): U-21/23 of 12. 3. 2024 (pid=898) found that the law (36/22) was adopted in conformity with "
        "the rules of procedure and the Constitution; U-14/23 of 10. 10. 2023 (pid=886) discontinued another "
        "request, withdrawn; no provision changed."],
}


def build(slug: str, offline: bool) -> int:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    raw = fetch(act["issue"], folder, offline)
    articles, report = act_articles(raw, act)
    if count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['expected']}")
    texts = {number: amending_text(fetch(number, folder, offline), number) for number in act["amendments"]}
    log: list[str] = []
    edits_path = HERE / "amendments" / f"{JURISDICTION}-{slug}.json"
    if act["amendments"]:
        edits = json.loads(edits_path.read_text(encoding="utf8"))
        usk.check_inserted(edits, texts)
        log = amend.apply(articles, edits)
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{slug}: after the amendments: {problems[:5]}")
    hyphens = report["hyphens"]
    kept = sorted(set(hyphens["compound (printed inside a line)"] + hyphens["compound (listed)"]))
    dropped = sorted(set(hyphens["divided (joined word inside a line)"] + hyphens["divided (listed)"]))
    print(f"{slug}: {count_articles(articles)} articles; joined {len(report['joined'])}; hyphens kept {len(kept)}, "
          f"dropped {len(dropped)}; {len(log)} edits")
    issue = FILES[act["issue"]]
    meta = {
        "title": act["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE_NAME} " + ", ".join([act["issue"]] + act["amendments"]),
        "published": {"issue": act["issue"], "date": issue["date"],
                      "source": f"the issue's masthead ('{issue['masthead']}')"},
        "source_urls": [issue["url"]] + [FILES[n]["url"] for n in act["amendments"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": NOTES[slug] + [
            SOURCE_NOTES[act["issue"]],
            "Text as extracted (scripts/corpus/ks_education.py): the issue's text layer; running headers dropped; the "
            "masthead and enacting clause above the title and the signature after the last article are left out."
            + (" Issue 27/24 draws č, Č, ž, Ž and đ in its fonts as 'ĉ', 'Ĉ', 'ţ', 'Ţ' and 'Ċ' (1 917, 191, 691, 36 "
               "and 348 times in the file); corrected (capital Đ is drawn as itself, once)." if act.get("translate")
               else ""),
            f"Lines rejoined where the layout step broke a paragraph at a column or page end or inside a citation "
            f"({len(report['joined'])}): " + "; ".join(report["joined"]) + ".",
            f"Hyphens at line ends: the gazette divides words at a line end and also breaks compounds after their "
            f"hyphen. Kept as the hyphen of a compound ({len(kept)}): " + ", ".join(kept) + f"; dropped as a word "
            f"division ({len(dropped)}): " + ", ".join(dropped) + ". A hyphen is kept where the act prints the "
            "compound with its hyphen inside a line too, dropped where it prints the joined word inside a line; the "
            "others were decided on the page (lists in the recipe).",
        ] + ([f"Article titles printed on the line of the text, moved to the heading: "
              + ", ".join(report["headings"]) + "."] if report["headings"] else [])
          + [AMENDMENT_CHECKS[act["issue"]]] + COURT_NOTES.get(act["issue"], [])
          + (["Edits applied: " + "; ".join(log) + "."] if log else []),
    }
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity"):
            if key in previous and key not in meta:
                meta[key] = previous[key]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for slug in ACTS:
        if args.only in (None, slug):
            build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
