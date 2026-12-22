#!/usr/bin/env python3
"""Ingests the police officials law of Hercegovačko-neretvanski kanton (roadmap phase 5; MH-784) from transcribed scans.

  python3 scripts/corpus/hnk_police_officials.py [--offline] [--diffs]

Zakon o policijskim službenicima Hercegovačko-neretvanske županije (Bosnian edition: Zakon o policijskim službenicima
Hercegovačko-neretvanskog kantona), Narodne novine HNŽ 9/07, with 9/12, 7/19, 5/22, 12/22, 5/23 and 12/25 applied
(corpus/sources/canton-hercegovacko-neretvanski.md, "HNK: police officials law (MH-784)"). The Croatian edition is the
base because the Ministry of Internal Affairs posts the amending laws from 7/19 on in that edition only. The recipe

  1. checks the files (SHA-256: the transcriptions were made from these copies);
  2. reads the hand transcriptions (scripts/corpus/transcribed/canton-hercegovacko-neretvanski-…txt): one line per printed
     paragraph or list item, '=== str. N' starts a page, '+CONT+ ' continues a paragraph;
  3. compares the transcriptions of 9/07 and 9/12, page by page and letter by letter, with the OCR text layer of the scan.
     Spaces, punctuation and diacritics are left out and the letters an OCR confuses are read as one
     (sbk_interior_law.fold); every difference left, in either direction, must be listed in
     scripts/corpus/hnk_readings/zakon-o-policijskim-sluzbenicima.json and every listed one must still occur. The later
     amending laws are scans without a text layer: nothing to compare them with;
  4. applies the edit list scripts/corpus/amendments/canton-hercegovacko-neretvanski-….json, each inserted text checked
     against the transcription of the amending law it names.

--offline uses the files in the act's raw/ folder; --diffs prints the differences of step 3 as the readings file holds them.
Python 3 standard library plus the vendored pypdf wheel (requirements.txt).
"""
import argparse
import datetime as dt
import difflib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
from hnk_internal_affairs import ASSETS, JURISDICTION, MINISTRY_PAGE, TABLE, check_inserted, fetch  # noqa: E402
from sbk_interior_law import fold  # noqa: E402

SLUG = "zakon-o-policijskim-sluzbenicima-hercegovacko-neretvanskog-kantona"
BASE = (ASSETS + "20260409_11_28-asset-639113308870528646.pdf", "Zakon-o-policijskim-sluzbenicima-HNZ.pdf",
        "94f4c65a40e2e81abd5cddb82f9a20cabaa98a9c95ccd79f38553c62a946d5da")
PREFIX = f"{JURISDICTION}-zakon-o-"
BASE_TEXT = PREFIX + "policijskim-sluzbenicima-9-07.txt"
FIRST_AMENDING = PREFIX + "izmjenama-i-dopunama-zakona-o-policijskim-sluzbenicima-9-12.txt"
# amending law -> (URL, file name, SHA-256; None: in the base file), date, item, pages, number and adoption, in force, transcription
AMENDING = {
    "9/12": (None, "31. 10. 2012", "395", "1–2", "02-01-XVIII-368/12, 10. 10. 2012", "8. 11. 2012", FIRST_AMENDING),
    "7/19": ((ASSETS + "20260409_11_28-asset-639113308870525804.pdf",
              "Zakon-o-izmjenama-i-dopunama-Zakona-o-policijskim-sluzbenicima-HNZ-K-7-19.pdf",
              "dde30bb7316beb0d6f82b19963abb4ab74984c35f078a8a947f9526fdaa10286"),
             "28. 10. 2019", "463", "1–2", "02-01-II-073/19, 15. 10. 2019", "5. 11. 2019",
             PREFIX + "izmjeni-i-dopunama-zakona-o-policijskim-sluzbenicima-7-19.txt"),
    "5/22": ((ASSETS + "20260409_11_28-asset-639113308870524187.pdf",
              "Zakon-o-izmjenama-i-dopunama-Zakona-o-policijskim-sluzbenicima-HNZ-K-5-22.pdf",
              "711ebc0822f58794c4f13bf51de13f4febe6cd3f4807c158059f7a3bcbc0b839"),
             "24. 6. 2022", "289", "3–4", "02-01-103/22, 15. 6. 2022", "2. 7. 2022",
             PREFIX + "izmjenama-zakona-o-policijskim-sluzbenicima-5-22.txt"),
    "12/22": ((ASSETS + "20260409_11_28-asset-639113308870522786.pdf",
               "Zakon-o-izmjenama-i-dopunama-Zakona-o-policijskim-sluzbenicima-HNZ_0.pdf",
               "0161063b26fd63a7aadec8badb820134a59db19c3745167527b3b81dc2e13682"),
              "22. 12. 2022", "745", "85", "02-01-230/22, 22. 12. 2022", "30. 12. 2022",
              PREFIX + "izmjenama-i-dopunama-zakona-o-policijskim-sluzbenicima-12-22.txt"),
    "5/23": ((ASSETS + "20260409_11_28-asset-639113308870521251.pdf",
              "Zakon-o-izmjeni-Zakona-o-policijskim-sluzbenicima-HNZ-K.pdf",
              "c4f20f333d7c89559cfb54820330542368fb487f78094cf361ed6457a618c2f5"),
             "10. 5. 2023", "206", "1", "02-01-060/23, 27. 4. 2023", "18. 5. 2023",
             PREFIX + "izmjeni-zakona-o-policijskim-sluzbenicima-5-23.txt"),
    "12/25": ((ASSETS + "20260409_11_28-asset-639113308870518399.pdf",
               "zakon-o-izmjenama-i-dopunama-zakona-o-policijskim-sluzbenicima-HNK-SN-12-25.pdf",
               "8294e7ac7179ed6a4b167e3cc14525f51eb9764b5b1d898ec283520fc9968f07"),
              "6. 8. 2025", "546", "2–4", "01-02-652/25, 31. 7. 2025", "14. 8. 2025",
              PREFIX + "izmjenama-i-dopunama-zakona-o-policijskim-sluzbenicima-12-25.txt"),
}
EDITS = HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json"
READINGS = HERE / "hnk_readings" / "zakon-o-policijskim-sluzbenicima.json"
EXPECTED = [f"čl. {n}" for n in range(1, 139)]
INSERTED = ["čl. 53a", "čl. 53b", "čl. 61a", "čl. 61b", "čl. 104a", "čl. 104b", "čl. 128a"]
REPEALED = {"čl. 128a": {"by": "12/25 čl. 14", "footnote": "Članak 128a briše se."}}

HEADING = re.compile(r"Članak (\d+)\.")
ITEM = re.compile(r"\d{1,2}\. |[a-zčćđšž]\) |- |[^|]+ \| ")   # the last: a row of the tables of čl. 101 and 112
PAGE = re.compile(r"=== str\. (\d+)")
RUNNING_HEAD = re.compile(r"^.*?Hercegovačko\s*-\s*neretvanske županije", re.S)


def pages(name: str) -> dict[int, list[str]]:
    """Page of the issue -> its transcribed lines."""
    out: dict[int, list[str]] = {}
    current: list[str] = []
    for line in (HERE / "transcribed" / name).read_text(encoding="utf8").splitlines():
        marker = PAGE.fullmatch(line)
        if marker:
            current = out.setdefault(int(marker.group(1)), [])
        elif line.strip() and not line.startswith("#"):
            current.append(line)
    return out


def lines_of(name: str) -> list[str]:
    out: list[str] = []
    for page in pages(name).values():
        for line in page:
            if line.startswith("+CONT+ "):
                out[-1] += " " + line[len("+CONT+ "):]
            else:
                out.append(line)
    return out


def title(text: str) -> str:
    """A division title with even spaces ('Odjeljak 7- Privremeno …', 'Odjeljak 2 —Promicanje …', '( PLAĆA')."""
    return re.sub(r"^(Odjeljak \d+)\s*([-–—])\s*", r"\1 \2 ", text).replace("( ", "(")


def split(lines: list[str]) -> list[dict]:
    articles: list[dict] = []
    division, chapter, section = "", "", ""
    i = 0
    while i < len(lines):
        line = lines[i]
        heading = HEADING.fullmatch(line)
        if line.startswith("DIO "):
            division, chapter, section = f"{line} - {lines[i + 1]}", "", ""
            i += 1
        elif line.startswith("POGLAVLJE "):
            chapter, section = title(line), ""
        elif line.startswith("Odjeljak "):
            section = title(line)
        elif heading:
            articles.append({"article": f"čl. {heading.group(1)}", "part": " / ".join(filter(None, (division, chapter, section))),
                             "heading": lines[i + 1], "paragraphs": []})
            i += 1
        elif ITEM.match(line):
            articles[-1]["paragraphs"][-1] += "\n" + line
        else:
            articles[-1]["paragraphs"].append(line)
        i += 1
    return articles


def differences(raw: bytes) -> list[list]:
    """[page, the letters before, ours, the layer's] for every difference between the folded texts. The running head of
    a page and, on the pages the law shares with other acts, the layer's text before and after ours are left out."""
    layer = pdf_text.page_lines(raw)
    found: list[list] = []
    jobs = [("9/07", n, body, n - 1) for n, body in pages(BASE_TEXT).items()]
    jobs += [("9/12", n, body, 28 + n) for n, body in pages(FIRST_AMENDING).items()]
    for issue, number, body, index in jobs:
        ours = fold("".join(body).replace("+CONT+ ", "").replace(" ", ""))
        text = "\n".join(line.text for line in layer[index][2])
        shorter, count = RUNNING_HEAD.subn("", text, count=1)
        if not count:
            raise SystemExit(f"{issue} str. {number}: no running head in the text layer")
        theirs = fold(re.sub(r"\s", "", shorter))
        shared = (issue, number) in {("9/07", 1), ("9/07", 29), ("9/12", 1), ("9/12", 2)}
        ops = difflib.SequenceMatcher(None, ours, theirs, autojunk=False).get_opcodes()
        for tag, i1, i2, j1, j2 in ops:
            if tag == "equal" or (shared and i1 == i2 and i1 in (0, len(ours))):
                continue
            found.append([f"{issue} str. {number}", ours[max(0, i1 - 20):i1], ours[i1:i2], theirs[j1:j2]])
    return found


def check_layer(raw: bytes, show: bool) -> int:
    found = differences(raw)
    if show:
        print("[\n" + ",\n".join("  " + json.dumps(d, ensure_ascii=False) for d in found) + "\n]")
        return len(found)
    listed = json.loads(READINGS.read_text(encoding="utf8"))["differences"]
    new = [d for d in found if d not in listed]
    gone = [d for d in listed if d not in found]
    if new or gone:
        raise SystemExit(f"transcriptions against the OCR layer: not listed {new[:5]}, listed but gone {gone[:5]}")
    return len(found)


NOTES = [
    "No consolidated text: the base is the law as published in Narodne novine Hercegovačko-neretvanske županije 9/07 (14. 11. "
    "2007, item 247, pp. 1–29; adopted 30. 10. 2007, Broj: 02-01-VIII-180/07; in force on the eighth day after publication, "
    "čl. 138, i.e. on 22. 11. 2007), with its six amending laws applied by scripts/corpus/amend.py from "
    f"scripts/corpus/amendments/{JURISDICTION}-{SLUG}.json.",
    "Language: every part is the Croatian edition (Narodne novine HNŽ). 9/07 and 9/12 are posted in both editions, the later "
    "amending laws only in the Croatian one, so the Croatian text is the base. The Bosnian edition (Službene novine HNK) is "
    "titled 'Zakon o policijskim službenicima Hercegovačko-neretvanskog kantona'; its scan (Zakon-o-policijskim-sluzbenicima-"
    "HNK.pdf) was not transcribed.",
    f"Source: the Ministry of Internal Affairs ({MINISTRY_PAGE}, 'Zakoni', rows from {TABLE}) lists the law as '9/07, 9/12, "
    "7/19, 5/22, 12/22, 5/23, 12/25' and posts scans of the gazette pages. The scan of 9/07 also holds 9/12 and has an OCR text "
    "layer; 7/19 to 12/25 have none. All were transcribed by hand from the page images (scripts/corpus/transcribed/). The "
    "transcriptions of 9/07 and 9/12 were compared letter by letter with the OCR layer (scripts/corpus/hnk_readings/"
    "zakon-o-policijskim-sluzbenicima.json lists what the layer shows otherwise); those of 7/19 to 12/25 have no second text.",
    "7/19 čl. 1 inserts the chapter Xa with čl. 104a and 104b, printed 'UMIROVLJENE' (for 'umirovljenje'), and čl. 2 replaces "
    "čl. 122 st. (1) tač. c). Its title is 'Zakon o izmjeni i dopunama …'.",
    "9/12 čl. 2 adds the words on the first cycle of higher education in čl. 46 tač. c) 'u trećem redu iza riječi „spreme“': after "
    "the second 'spreme' (VI. stupanj), and replaces 'školske' by 'stručne' at both places. 9/12 čl. 6 likewise replaces "
    "'školske' twice in čl. 76 st. (1) tač. 3. What 9/12 čl. 7 and 8 wrote in čl. 127 and 128 was "
    "replaced by 5/22.",
    "12/22 čl. 6: in čl. 71 st. (1) the words 'ili generalni inspektor policije' are to follow 'inspektor' in 'glavni inspektor "
    "policije koji je imenovan'. Applied word for word the sentence would read 'policije policije'; the word is written once "
    "('glavni inspektor ili generalni inspektor policije koji je imenovan'). Its changes to 'stavku (2)' and '(3)' are "
    "those of the former st. (2) and (3), which it then renumbers (3) and (4); the inserted st. (2) is printed without its number. "
    "čl. 72 st. (1) still cites 'članka 71. stavak 3.', now the paragraph on the loss of the rank at the end of the term.",
    "12/22 čl. 1 names in čl. 59 'iz riječi „komesara“' (iza). 12/22 čl. 8 adds 'glavnog' after 'činu' in čl. 85 st. (3): after the first "
    "'činu' (generalnog inspektora), not before 'policajca'; čl. 9 in čl. 126 st. (2) after the first 'čin' (generalnog "
    "inspektora).",
    "5/23 cites the earlier amending laws as '9/07, 9/12, 7/12, 5/22 i 12/22' ('7/12' for 7/19).",
    "12/25 čl. 3 deletes the word 'ili' in čl. 46 tač. g), printed 'ili/ i da nije': the slash goes with it. 12/25 čl. 9 adds a "
    "'stavak (2)' to čl. 61, whose first paragraph is printed without a number and is what the new one cites as 'stavka (1)'. "
    "12/25 čl. 6 adds 'internet stranici i' in čl. 52 st. (1). 12/25 čl. 5 moves the medical examination out of the tests of "
    "čl. 51 st. (2) (tač. c) and d) deleted, e) becomes c)). 12/25 čl. 14 deletes čl. 128a (kept empty, 'repealed').",
    "Quotation marks around the wording an amending law inserts are left out, those inside it kept. Words 5/22 sets without a "
    "space between them ('kantonaizvršit', 'osobasa', 'okaznenom', 'uupotrebi', 'visokogobrazovanja', 'ciklusomvisokog') and "
    "the labels '(1)Stupanjem', '(3)Točka' are written apart. Division titles are written with even spaces ('Odjeljak 7- "
    "Privremeno', 'Odjeljak 2 —Promicanje', 'NAKNADE ( PLAĆA').",
    "Printed so and kept: 'zapovjed' beside 'zapovijed' (čl. 9, 100); 'Koliko je provjera' (čl. 11 st. (1) tač. 4, for "
    "'ukoliko'); 'kaznenih dijela' (čl. 21); 'predmeta ,policijski' (čl. 22); 'spriječavanja' (čl. 28); 'kazneno djela' (čl. 46); "
    "'oglašenim brojem' (čl. 51 st. (4) tač. d)); 'sukladno ovim Zakonom' (čl. 56); 'komesara..' (čl. 64 st. (7)); 'mjerodavnog "
    "tijelo' (čl. 66 st. (3)); 'prijevremenog umirovljenju' (čl. 68 st. (5)); 'postupak koja' (čl. 68 st. (6)); 'usavršavanje,,' "
    "(čl. 107); 'mišljenu' (čl. 105 st. (5)); 'predsjdatelja' (čl. 108); 'kazna odT 30%' (čl. 112 st. (3)); 'uzastupice' (čl. 122); "
    "'mirovinskim i invalidskom', 'mirovinsko i invalidskom' (čl. 104a); 'Evidencija kontroliranih' (čl. 34 st. (1) tač. 32); "
    "'predhodno' (čl. 127).",
    "Numbering as printed: čl. 98 st. (2) has two items 'a)'; čl. 102 two paragraphs '(2)'; čl. 134 to 136 cite paragraphs both '1.' "
    "and '(1)'. čl. 47 st. (1) as 12/25 wrote it has one item a) and an unnumbered paragraph after it ('Nije dostojna …'), kept "
    "as a paragraph of its own between (1) and (2). čl. 131 to 133 cite the bases of the bylaws in brackets; čl. 131 still "
    "names 'članak 128. stavak 6.', which 5/22 left without such a paragraph.",
    "The tables in čl. 101 st. (2) and čl. 112 st. (3) are lines of their paragraph, one per row, the cells joined by ' | '.",
]


def amendment_check() -> str:
    return (
        "Amendment check (2026-12-22): the Ministry lists 12/25 as the last amendment. The Assembly's posts (skupstina-hnz-k.ba, "
        "wp-json search 'policijskim') report the adoption of the laws published in 7/19 (15. 10. 2019), 5/22 (16. 6. 2022), 12/22 "
        "(22. 12. 2022), 5/23 (27. 4. 2023) and 12/25 (31. 7. 2025) and none later; the titles of its posts from August 2025 to "
        "21. 12. 2026 name no other law on the police. The issues of the gazette themselves are not free, so an amending law no post "
        "reports would not be seen.")


def build(offline: bool, show: bool) -> None:
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    raw = fetch(BASE[0], folder / "raw" / BASE[1], BASE[2], offline)
    listed = check_layer(raw, show)
    if show:
        return
    texts = {}
    for number, (source, *_rest, name) in AMENDING.items():
        if source:
            fetch(source[0], folder / "raw" / source[1], source[2], offline)   # for the record; the text is the transcription
        texts[number] = "\n".join(lines_of(name))
    articles = split(lines_of(BASE_TEXT))
    if [a["article"] for a in articles] != EXPECTED:
        raise SystemExit("9/07: the articles are not čl. 1 to 138")
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    checked = check_inserted(edits, texts)
    log = amend.apply(articles, edits)
    ids = [a["article"] for a in articles]
    if sorted(ids) != sorted(EXPECTED + INSERTED):
        raise SystemExit(f"unexpected articles after the edits: {set(ids) ^ set(EXPECTED + INSERTED)}")
    empty = [a["article"] for a in articles if not a["paragraphs"]]
    if empty != list(REPEALED):
        raise SystemExit(f"articles with no text: {empty}")
    meta = {
        "title": "Zakon o policijskim službenicima Hercegovačko-neretvanske županije",
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": "Narodne novine Hercegovačko-neretvanske županije 9/07, " + ", ".join(AMENDING),
        "source_urls": [MINISTRY_PAGE, BASE[0]] + [v[0][0] for v in AMENDING.values() if v[0]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": len(articles),
        "notes": NOTES + [
            amendment_check(),
            "Amending laws (Croatian edition, scripts/corpus/transcribed/): " + "; ".join(
                f"{n} of {date}, item {item}, pp. {pp}, Broj: {number}, in force {force}"
                for n, (_s, date, item, pp, number, force, _t) in AMENDING.items()) + ".",
            f"Differences between the transcriptions and the OCR layer, looked up on the scan and listed: {listed}.",
            "Edits applied: " + "; ".join(log) + "."],
        "published": {"issue": "9/07", "date": "2007-11-14",
                      "source": "the running head of the issue ('14. studeni 2007. NARODNE NOVINE Broj 9 - Strana 1')"},
        "repealed": REPEALED,
    }
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity"):
            if key in previous:
                meta[key] = previous[key]
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{SLUG}: {len(articles)} articles; {len(log)} edits, {checked} inserted texts checked; {listed} readings listed")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in the act's raw/ folder")
    parser.add_argument("--diffs", action="store_true", help="print the differences from the OCR layer")
    args = parser.parse_args()
    build(args.offline, args.diffs)
    return 0


if __name__ == "__main__":
    sys.exit(main())
