#!/usr/bin/env python3
"""Ingests the preschool and adult education laws of Kanton Sarajevo (MH-808) from Službene novine Kantona Sarajevo.

  python3 scripts/corpus/ks_education_other.py [--offline] [--only SLUG]

  * Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo, 26/08, with 21/09, 33/21 and 31/22 applied;
  * Zakon o obrazovanju odraslih, 40/15, with 40/20 applied.

Sources: gazette pages posted by the Ministry for Upbringing and Education (mo.ks.gov.ba, 'Propisi ministarstvo';
corpus/sources/canton-sarajevo.md, "Kanton Sarajevo: preschool and adult education laws (MH-808)"). All but 31/22 are
set in Type 3 fonts with no Unicode maps: type3_text.py reads them through a table of the 408 glyph drawings. 31/22
draws every run of text with a č, ć, đ, š or ž as vector outlines and keeps the rest as text: its amending law was
transcribed from renderings (scripts/corpus/transcribed/) and every word the text layer does give is checked against the
transcription. The rest is as in ks_education.py: running headers dropped, lines joined, line-end hyphens decided,
articles split and compared word for word with the cut text, the edit list applied by amend.py, every inserted text
found in the amending law.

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
import ks_education  # noqa: E402,F401  (its import widens usk_education's item patterns)
import pdf_text  # noqa: E402
import type3_text  # noqa: E402
import usk_education as usk  # noqa: E402
import zdk_education as zdk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-sarajevo"
GAZETTE_NAME = "Službene novine Kantona Sarajevo"
BASE = "https://mo.ks.gov.ba/sites/mo.ks.gov.ba/files/2024-06/"
TABLE = json.loads((HERE / "outline_glyphs" / "ks-sluzbene-novine-type3.json").read_text(encoding="utf8"))
TRANSCRIBED = HERE / "transcribed" / (
    "canton-sarajevo-zakon-o-izmjeni-i-dopunama-zakona-o-predskolskom-odgoju-i-obrazovanju-31-22.txt")

# The masthead and the running header, printed over the columns of each page.
RUNNING = re.compile(r"^(S L U ?Ž ?B E N E N O V I N E|Broj \d+ . Strana \d+ KANTONA SARAJEVO .*|"
                     r".* KANTONA SARAJEVO Broj \d+ . Strana \d+|Godina [XVI]+ . Br ?oj \d+|"
                     r"Četvrtak, \d+\. \w+ 20\d\d\. godine|S A R A J E V O( ISSN .*)?|ISSN .*|KANTON SARAJEVO)$")

# Each file read (2026-12-22): its name under BASE and the SHA-256 of the copy read.
FILES = {
    "26/08": ("zakon_o_predskolskom_odgoju_i_obrazovanju_u_kantonu_sarajevo_sn_ks_26_08.pdf",
              "be1f3432371890161ff8038e41aab1e0d6121e2b78512510bb393d8502b8fc9c"),
    "21/09": ("zakon_o_izmjenama_zakona_o_predskolskom_odgoju_i_obrazovanju_u_kantonu_sarajevo_sn_ks_21_09.pdf",
              "38cec23546be948e71db1cf25c5d50c03554c771c62d95ab8f3cb1934938d4fa"),
    "33/21": ("zakon_o_izmjenama_i_dopunama_zakona_o_predskolskom_odgoju_i_obrazovanju_u_kantonu_sarajevo_snks_br_33_21.pdf",
              "28f082d5e27e43afd6d22e13d90a36fcd0cfe513c59c8acb31e79708a2be622a"),
    "31/22": ("zakon_o_izmjeni_i_dopunama_zakona_o_predskolskom_odgoju_i_obrazovanju_u_kantonu_sarajevo.pdf",
              "1e2096ffe5a4f82b4e059eb3650b70001402aa6612416d949a080278191334fe"),
    "40/15": ("zakon_o_obrazovanju_odraslih_40_15.pdf",
              "b9aabaefee24e3fcf806bc60a694969ab187608305ce49f81d594ac7a8960e34"),
    "40/20": ("zakon_o_izmjenama_i_dopunama_zakona_o_obrazovanju_odraslih_40_20.pdf",
              "bd9790e91300427ebf11808b5a613ce1a22a02ad770db01e9c8c0cdefe1508de"),
}

# The signature line that closes each amending law read through the glyph table, and the line its text starts with.
AMENDING = {
    "21/09": ("U Zakonu o predškolskom odgoju i obrazovanju u Kantonu", "Broj 01-02-20944/09"),
    "33/21": ("(1) U Zakonu o predškolskom odgoju i obrazovanju u Kantonu", "Broj 01-02-30588/21"),
    "40/20": ("U Zakonu o obrazovanju odraslih (\"Službene novine", "Broj 01-02-37643/20"),
}

# 21/09 sets some letters apart inside a word as wide as a word space: read on the page as one word.
GAPPED = {"21/09": ("dje cu", "s a ovim")}

TOC = (
    "Amendment check (2026-12-22, MH-808): the act lists of every issue of Službene novine Kantona Sarajevo 2008–50/26 "
    "(scripts/corpus/gazette_toc.py --gazette ks; unchecked, no act listed and no conclusive PDF: 18/08, 14, 15 and "
    "17/09, 31/10, 14/13, 26–53/14, 5, 27, 36–43, 45, 46 and 49/15, 28 and 29/16, 20, 28 and 40/17, 28 and 43/18, "
    "8/19, 3/21) searched for ")

ACTS = {
    "zakon-o-predskolskom-odgoju-i-obrazovanju-u-kantonu-sarajevo": {
        "title": "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo",
        "issue": "26/08", "expected": 72, "signature": "Broj 01-02-23724/08",
        "published": ("2008-07-24", "the running header of the issue's pages ('Četvrtak, 24. jula 2008.') and the act "
                                    "list of the issue on sluzbenilist.ba (24.7.2008.)"),
        "compounds": ("finansijsko-materijalnog",), "divided": ("vaninstitucional-nog",),
        "amendments": ["21/09", "33/21", "31/22"],
        "notes": [
            "No consolidated text: the base is the law as the Assembly of Kanton Sarajevo published it in Službene "
            "novine Kantona Sarajevo 26/08 of 24. 7. 2008 (Broj 01-02-23724/08); its amending laws 21/09 (8. 7. 2009), "
            "33/21 (19. 8. 2021) and 31/22 (4. 8. 2022) were applied by scripts/corpus/amend.py from "
            "scripts/corpus/amendments/canton-sarajevo-zakon-o-predskolskom-odgoju-i-obrazovanju-u-kantonu-sarajevo.json, "
            "each inserted text checked word for word against the amending law. 21/09 replaces čl. 68; 33/21 changes "
            "čl. 14, 22, 26, 27, 35, 37, 40, 41, 58, 59 and 67; 31/22 replaces čl. 53 and inserts čl. 53a to 53h.",
            "Readings of the amendments: 33/21 čl. 1 replaces 'tačka a) alineja 1)' of čl. 14, applied to the item "
            "numbered 1) as named, though its words resemble item 2), which stays. 33/21 čl. 8 deletes 'Zavodu' in čl. 41 "
            "st. (3) and (4) only; st. (2) still names it, while the new čl. 40 st. (4) no longer defines 'Zavod'. 33/21 "
            "čl. 2 renames the Ministry in čl. 22 only; čl. 17, 57, 58 and 60 keep the old names. 31/22 čl. 2 announces "
            "'čl. 53a., 53b., 54c., 53d.' (53c. is meant; the inserted article is headed 'Član 53c.').",
            "Kept as printed: čl. 25 st. (1) opens '(1 Programi', without the closing bracket; čl. 47 has no item f); "
            "čl. 14 tač. a) and čl. 30 st. (1) have numbered items inside lettered ones; 'Pravilinik' (čl. 46 st. (7)), "
            "'realizairanje' (čl. 57 st. (2)), 'Ministravstvo' (čl. 59 st. (2)), 'čl. iz 63. i 64.' (čl. 66), 'donosi "
            "ministar … donosi ministar' (čl. 31 st. (2)); in 31/22 the quotation before 'Electronic Management "
            "Information System' is never closed (čl. 53a st. (1)), 'odgojno-obrazovanog' (čl. 53h st. (3)).",
        ],
        "check": "'PREDŠKOLSK': the law in 26/08, its amending laws 21/09, 33/21 and 31/22, and no act amending, "
                 "correcting or interpreting it after 31/22 (the later hits are bylaws and Government appointments).",
    },
    "zakon-o-obrazovanju-odraslih": {
        "title": "Zakon o obrazovanju odraslih",
        "issue": "40/15", "expected": 69, "signature": "Broj 01-02-26601/15",
        "published": ("2015-10-15", "the running header of the issue's pages ('Četvrtak, 15. oktobra 2015.')"),
        "compounds": ("didaktičko-metodičkim", "društveno-ekonomski", "higijensko-tehničke"),
        "divided": ("dokumen-tiranje", "dopunja-vanju", "ispunja-vanju", "logič-kog", "metodič-ke", "potvr-du",
                    "pro-vođenje", "profesio-nalnom", "stanov-ništa", "stu-dent", "tehnič-ko"),
        "amendments": ["40/20"],
        "notes": [
            "No consolidated text: the base is the law as the Assembly of Kanton Sarajevo adopted it on 7. 10. 2015 and "
            "published it in Službene novine Kantona Sarajevo 40/15 of 15. 10. 2015 (Broj 01-02-26601/15); the Zakon o "
            "izmjenama i dopunama Zakona o obrazovanju odraslih 40/20 of 8. 10. 2020 (Broj 01-02-37643/20) was applied "
            "by scripts/corpus/amend.py from scripts/corpus/amendments/canton-sarajevo-zakon-o-obrazovanju-odraslih.json, "
            "each inserted text checked word for word against the amending law.",
            "Readings of the amendments: 40/20 čl. 14 deletes item b) of čl. 37 and reletters the rest by a list that "
            "leaves out g) ('Dosadašnje tač. c), d), e), f), h) … postaju tač. b), c), d), e), f), h) …'); applied as "
            "written, so g) keeps its letter and stands before the new f). 40/20 čl. 2 renumbers nothing; the new st. (6) "
            "of čl. 9 lets private organisers finish 'dvije generacije polaznika' from the day 'ovog zakona' (40/20) "
            "enters into force. The items of the new čl. 8 are printed '(a)', '(b)'.",
            "Kept as printed: čl. 4 defines its terms in unnumbered lines; 'tekatu' (čl. 4), 'obavljane' (čl. 48), "
            "'prvi I)' (čl. 50 st. (2)), 'stiči' (čl. 45 st. (5), deleted by 40/20), 'iz st. (1) i (2) i ovoga člana' "
            "(čl. 64 st. (3)), brackets left open in čl. 68 tač. a), d) and f); 40/20 corrects 'Kantna' (čl. 9) and "
            "'obarazovanja' (čl. 22).",
        ],
        "check": "'ODRASLIH': the law in 40/15, its amending law 40/20, and no other act amending, correcting or "
                 "interpreting it (the later hits are the Ministry's rulebooks on public documents 24/16, 4/20, 3/22 "
                 "and 12/26).",
    },
}


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    name, sha = FILES[number]
    raw = usk.fetch(BASE + name, folder / "raw" / name, offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != sha:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {sha}")
    return raw


def lines_of(raw: bytes) -> list:
    return [(bottom, top, [line for line in lines if not RUNNING.match(line.text)])
            for bottom, top, lines in type3_text.page_lines(raw, TABLE)]


def act_articles(raw: bytes, act: dict) -> tuple[list[dict], dict]:
    lines, hyphens = usk.joined_lines(lines_of(raw))
    lines, _, joined = usk.rejoin(lines[lines.index("ZAKON"):lines.index(act["signature"])], hyphens)
    lines, decided = zdk.resolve_hyphens(lines, hyphens, act)
    articles = usk.unmask(split_articles(usk.mask(lines)))
    # a title set over two lines is split off its text; "(1)" is a paragraph's number, not a title
    numbered = [a for a in articles if a["paragraphs"] and re.match(r"^\(\d+\) ", a["paragraphs"][0])]
    headings = zdk.split_headings([a for a in articles if a not in numbered])
    first = next(i for i, line in enumerate(lines) if re.match(r"(POGLAVLJE )?I\. ", line))
    zdk.check_words(["Član 0."] + lines[first:], articles, act)
    return articles, {"joined": joined, "hyphens": decided, "headings": headings}


def amending_text(raw: bytes, number: str) -> str:
    """The amending law's text, each word divided at a line end joined, whitespace collapsed."""
    if number == "31/22":
        text = re.sub(r"=== str\. \d+\n", "", TRANSCRIBED.read_text(encoding="utf8"))
        text = " ".join(text.split())
        check_transcription(raw, text)
        return text
    start, signature = AMENDING[number]
    lines = [line.text for _, _, page in lines_of(raw) for line in page]
    first, last = lines.index(start), lines.index(signature)
    text = " ".join(re.sub(r"(?<=\w)-\n(?=[a-zčćđšž])", "", "\n".join(lines[first:last])).split())
    for gapped in GAPPED.get(number, ()):
        if text.count(gapped) != 1:
            raise SystemExit(f"{number}: {gapped!r} found {text.count(gapped)} times")
        text = text.replace(gapped, gapped.replace(" ", "", 1))
    return text


def check_transcription(raw: bytes, text: str) -> None:
    """Every word (or part of one) the text layer of 31/22 gives between the drawn ones is in the transcription, in order."""
    squeezed, at, checked = re.sub(r"\s", "", text), 0, 0
    runs = [line.text for _, _, page in pdf_text.page_lines(raw) for line in page]
    for run in runs[runs.index("ZAKON"):runs.index("Broj 01-02-29307/22") + 1]:
        if re.search(r"KANTONA SARAJEVO( Broj 31 - Strana 3)?$", run) or run == "N O V I N E":
            continue
        for word in run.split():   # a line's text can jump over drawn words: word by word
            found = squeezed.find(word, at)
            if not 0 <= found <= at + 400:   # at most a few drawn lines lie between two words
                raise SystemExit(f"31/22: {word!r} of {run!r} is not in the transcription after position {at}")
            at, checked = found + len(word), checked + 1
    print(f"31/22: {checked} words of the text layer found in the transcription, in order")


def build(slug: str, offline: bool) -> None:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    articles, report = act_articles(fetch(act["issue"], folder, offline), act)
    if count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['expected']}")
    texts = {number: amending_text(fetch(number, folder, offline), number) for number in act["amendments"]}
    edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
    usk.check_inserted(edits, texts)
    log = amend.apply(articles, edits)
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{slug}: after the amendments: {problems[:5]}")
    kept = sorted({w for k, words in report["hyphens"].items() if k.startswith("compound") for w in words})
    dropped = sorted({w for k, words in report["hyphens"].items() if k.startswith("divided") for w in words})
    numbers = [act["issue"]] + act["amendments"]
    meta = {
        "title": act["title"], "jurisdiction": JURISDICTION, "rank": "law",
        "gazette": f"{GAZETTE_NAME} " + ", ".join(numbers),
        "published": {"issue": act["issue"], "date": act["published"][0], "source": act["published"][1]},
        "source_urls": [BASE + FILES[n][0] for n in numbers],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": act["notes"] + [
            "Source: the gazette pages posted by the Ministry for Upbringing and Education of Kanton Sarajevo "
            "(Ministarstvo za odgoj i obrazovanje) in its list 'Propisi ministarstvo' "
            "(https://mo.ks.gov.ba/propisi-ministarstvo?page=12). Read 2026-12-22. SHA-256: "
            + "; ".join(f"{n} {FILES[n][1]}" for n in numbers) + ".",
            "Text as extracted (scripts/corpus/ks_education_other.py): the files set their text in Type 3 fonts without "
            "Unicode maps, read by scripts/corpus/type3_text.py through a table of the glyph drawings (408 shapes, each "
            "labelled from its drawing); word spaces from the gaps between glyphs; running headers dropped; the enacting "
            "clause above the title and the signature are left out."
            + (" 31/22 draws the runs with č, ć, đ, š or ž as outlines: transcribed from renderings, and the words its "
               "text layer gives found in the transcription." if "31/22" in numbers else ""),
            f"Lines rejoined where the layout step broke a paragraph ({len(report['joined'])}): "
            + "; ".join(report["joined"]) + ".",
            f"Hyphens at line ends kept as the hyphen of a compound ({len(kept)}): " + ", ".join(kept)
            + f"; dropped as a word division ({len(dropped)}): " + ", ".join(dropped) + ".",
        ] + ([f"Article titles printed over two lines, moved to the heading: {', '.join(report['headings'])}."]
             if report["headings"] else [])
        + [TOC + act["check"], "Edits applied: " + "; ".join(log) + "."],
    }
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{slug}: {count_articles(articles)} articles, {len(log)} edits")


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
