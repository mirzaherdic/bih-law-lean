#!/usr/bin/env python3
"""Ingests the preschool, adult education and foreign-qualification recognition laws of Srednjobosanski kanton (roadmap
phase 5; MH-767) from Službene novine Srednjobosanskog kantona.

  python3 scripts/corpus/sbk_education_acts.py [--offline]

  * Zakon o predškolskom odgoju i obrazovanju, 10/17 (item 523), with the Zakon o izmjenama i dopunama 11/21 (item 588)
    applied by amend.py (scripts/corpus/amendments/canton-srednjobosanski-zakon-o-predskolskom-odgoju-i-obrazovanju.json);
  * Zakon o obrazovanju odraslih osoba, 5/17 (item 185), with the Zakon o izmjenama i dopunama 10/21 (item 543) applied
    (scripts/corpus/amendments/canton-srednjobosanski-zakon-o-obrazovanju-odraslih-osoba.json);
  * Zakon o priznavanju inostranih obrazovnih isprava, 8/26 (item 616), as published; it repealed the Zakon o
    nostrifikaciji i ekvivalenciji obrazovnih isprava 10/02 (čl. 38), which is therefore not ingested.

Source: the whole issues on the Government's site (sbk-ksb.gov.ba, 'Dokumenti'), the Bosnian edition of each (the issues
print the Croatian, Bosnian and, from 2017, Serbian editions one after another; `pages` are those of the Bosnian text). The
reading is sbk_spatial.py's: lines joined into paragraphs, a hyphen at a line end kept (each joins a compound, listed in
`compounds`), the act cut from its title to the signature, lines broken at a page end rejoined, the articles split with
fetch_act.split_articles; what the page prints otherwise than the text layer or the splitter reads it is in `fixes`,
`drop` and `continues`. Every word the edits insert is checked to be in the amending act's text.

--offline uses the issues already in each act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import sbk_spatial as spatial  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = spatial.JURISDICTION
GAZETTE_NAME = spatial.GAZETTE_NAME
SITE = spatial.SITE
READ = "2026-12-22"

# Each issue: its path on the site, the file name in raw/, the SHA-256 of the file read and its date (masthead).
ISSUES = {
    "5/17": {"path": "/media/documents/sluzbene/2017/Sluzbene_novine_SBK_5_2017.pdf", "file": "sn-sbk-05-2017.pdf",
             "sha256": "880a2e9dcd03220aad9bfd0ebdee679ebe277a7570c21e5366e94d2dfe1b752a", "date": "2017-04-14"},
    "10/17": {"path": "/media/documents/sluzbene/2017/Sluzbene_novine_SBK_10_2017.pdf", "file": "sn-sbk-10-2017.pdf",
              "sha256": "2c920f00a373cc33b5d7402627a797ba24a44a5bee5165e2a1164b9fe028b2d7", "date": "2017-08-08"},
    "10/21": {"path": "/media/documents/sluzbene/2021/Slubene%20novine%20SBK%20br.10%20%20-%202021.pdf",
              "file": "sn-sbk-10-2021.pdf",
              "sha256": "9a20f05701096d71288482a12d79b324133ec4e653f7d18739f6c2943096f25f", "date": "2021-10-12"},
    "11/21": {"path": "/media/documents/sluzbene/2021/Slubene%20novine%20SBK%20br.11%20%20-%202021.pdf",
              "file": "sn-sbk-11-2021.pdf",
              "sha256": "f16e0440a967de08dfb773a804c407314f67968307c406092b750409df5ea48e", "date": "2021-11-23"},
    "8/26": {"path": "/images/NOVINE/NOVINE%208-26.pdf", "file": "sn-sbk-08-2026.pdf",
             "sha256": "98845d86212d2d9f3781ae4967a3aae5ac5e4b272989d57e36790f844f24ee57", "date": "2026-07-27"},
}

ACTS = {
    "zakon-o-predskolskom-odgoju-i-obrazovanju": {
        "title": "Zakon o predškolskom odgoju i obrazovanju",
        # pages: 0-based first, end; after: the line the act is cut after (its item number)
        "issue": "10/17", "pages": (138, 149), "after": "523", "start": "Z A K O N", "expected": 80,
        "compounds": ["PTT-usluga", "odgojno-obrazovne", "odgojno-obrazovni", "odgojno-obrazovnoga",
                      "zdravstveno-higijenske"],
        "drop": [], "continues": (),
        # a missing space before the text of čl. 70 st. (4); the title of čl. 26, printed with two closing parentheses,
        # which the reader joins to the text after it
        "fixes": [("(4)Rješenje iz stava", ["(4) Rješenje iz stava"]),
                  ("(Uvjeti za obavljanje djelatnosti)) Predškolska",
                   ["(Uvjeti za obavljanje djelatnosti)", "Predškolska"])],
        "amendment": {"issue": "11/21", "pages": (295, 297), "after": "588"},
    },
    "zakon-o-obrazovanju-odraslih-osoba": {
        "title": "Zakon o obrazovanju odraslih osoba",
        "issue": "5/17", "pages": (104, 114), "after": "185", "start": "Z A K O N", "expected": 49,
        "compounds": ["didaktičko-metodičke", "dopisno-konsultativnom,"],
        # the issue's title block, drawn at the foot of the first page, inside čl. 2
        "drop": ["5 Godina XXI.", "14. aprila 2017."],
        # "iz stavova" / "(1) i (2) člana 8. ovoga zakona" (čl. 9 st. (7), čl. 39 st. (2)): a line, not a paragraph
        "continues": ("(1) i (2) člana 8. ovoga zakona",),
        "fixes": [],
        "amendment": {"issue": "10/21", "pages": (62, 65), "after": "Broj: 01-02-818/21 PREDSJEDAVAJUĆI SKUPŠTINE"},
    },
    "zakon-o-priznavanju-inostranih-obrazovnih-isprava": {
        "title": "Zakon o priznavanju inostranih obrazovnih isprava",
        "issue": "8/26", "pages": (122, 131), "after": "616", "start": "ZAKON", "expected": 43,
        "compounds": ["O-ZOP,"],
        "drop": [],
        "continues": ("Zakona,",),                    # čl. 37 st. (1) c): "iz člana 24." / "Zakona,"
        # 'Član 2' without a full stop; the heading of čl. 13 printed '(Član 13.)', which the reader joins to čl. 12
        "fixes": [("Član 2", ["Član 2."]),
                  ("U postupku priznavanja inostranih obrazovnih isprava primjenjuju se odredbe Zakona o upravnom "
                   "postupku, ako ovim Zakonom nije drugačije određeno. (Član 13.) (Postupak stručnog / profesionalnog "
                   "priznavanja)",
                   ["U postupku priznavanja inostranih obrazovnih isprava primjenjuju se odredbe Zakona o upravnom "
                    "postupku, ako ovim Zakonom nije drugačije određeno.", "Član 13.",
                    "(Postupak stručnog / profesionalnog priznavanja)"])],
        "amendment": None,
    },
}


def issue_url(number: str) -> str:
    return SITE + ISSUES[number]["path"]


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    raw = usk.fetch(issue_url(number), folder / "raw" / ISSUES[number]["file"], offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != ISSUES[number]["sha256"]:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {ISSUES[number]['sha256']}")
    return raw


def act_articles(raw: bytes, act: dict) -> tuple[list[dict], dict]:
    lines, hyphens = usk.joined_lines(spatial.some_pages(raw, *act["pages"]), breaks=spatial.BREAKS)
    lines = spatial.cut(lines, act["after"], act["start"])
    for line in act["drop"]:
        if lines.count(line) != 1:
            raise SystemExit(f"{act['title']}: masthead line {line!r} found {lines.count(line)} times")
        lines.remove(line)
    lines, _, joined = usk.rejoin(lines, hyphens, act["continues"], breaks=spatial.BREAKS)
    for old, new in act["fixes"]:
        # a one-word heading must be the whole line; a longer start is replaced at the start of its line
        found = [i for i, line in enumerate(lines) if (line == old if old.startswith("Član") else line.startswith(old))]
        if len(found) != 1:
            raise SystemExit(f"{act['title']}: a line starting {old!r} found {len(found)} times")
        i = found[0]
        lines[i:i + 1] = new[:-1] + [new[-1] + lines[i][len(old):]]
    text = "\n".join(lines)
    kept = sorted({f"{a}-{b}" for a, b in hyphens if f"{a}-{b}" in text})
    if kept != sorted(act["compounds"]):
        raise SystemExit(f"{act['title']}: line-end hyphens {kept}, listed {sorted(act['compounds'])}")
    articles = usk.unmask(split_articles(usk.mask(lines, True)))
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{act['title']}: {problems[:5]}")
    return articles, {"joined": joined, "kept": kept}


NOTES = {
    "zakon-o-predskolskom-odgoju-i-obrazovanju": [
        "Original text: Službene novine Srednjobosanskog kantona 10/17 (8. 8. 2017, item 523; adopted by the Assembly of "
        "the canton at its XXIII session on 17. 7. 2017, Broj: 01-02-427/17 of 18. 7. 2017; promulgated by the Ukaz of "
        "18. 7. 2017, item 522, Broj: 01-02-426/17). In force on the eighth day after its publication (čl. 80), 16. 8. "
        "2017; it repeals the Zakon o predškolskom odgoju i obrazovanju 11/01 (čl. 79).",
        "Amended by the Zakon o izmjenama i dopunama Zakona o predškolskom odgoju i obrazovanju, 11/21 (23. 11. 2021, item "
        "588; Assembly, XXII session, 16. 11. 2021, Broj: 01-02-1034/21), in force on the eighth day after its "
        "publication (its čl. 4), 1. 12. 2021: čl. 25 st. (2) (the expert commission) deleted, st. (3) and (4) "
        "become (2) and (3) in new wording; new čl. 32 st. (4) and čl. 32a (playrooms, 'igraonica').",
        "Kept as printed: cross-references that count the articles one (čl. 61: two) lower than they are: čl. 58 st. (1) 'konkurs iz "
        "stava (3) ovoga člana' (the competition is in čl. 57 st. (3)); čl. 73 st. (1) (čl. 40, 49, 45, 47, 48, 61 for "
        "čl. 41, 50, 46, 48, 49, 63), čl. 75 (čl. 41 and čl. 56 st. (2) for čl. 42 and čl. 57 st. (2)), čl. 77 st. (1) "
        "tač. d), e) (čl. 54 st. (9), čl. 62 st. (3) for čl. 55 st. (9), čl. 63 st. (3)); slips 'o odjeci' (čl. 63), "
        "'odgovora za' (čl. 59). Čl. 72 and 73 have no title. The title of čl. 26 is printed with two closing "
        "parentheses, '(Uvjeti za obavljanje djelatnosti))'; one is kept.",
    ],
    "zakon-o-obrazovanju-odraslih-osoba": [
        "Original text: Službene novine Srednjobosanskog kantona 5/17 (14. 4. 2017, item 185; adopted by the Assembly of "
        "the canton at its XXI session on 20. 3. 2017, Broj: 01-02-169/17 of 22. 3. 2017; promulgated by the Ukaz of "
        "22. 3. 2017, item 184, Broj: 01-02-168/17). In force on the eighth day after its publication (čl. 49), 22. 4. "
        "2017.",
        "Amended by the Zakon o izmjenama i dopunama Zakona o obrazovanju odraslih osoba, 10/21 (12. 10. 2021, item 543; "
        "Assembly, XXI session, 15. 9. 2021, Broj: 01-02-819/21), in force on the eighth day after its publication (its "
        "čl. 5), 20. 10. 2021: čl. 8 st. (1) replaced, st. (2) deleted, st. (3)–(6) become (2)–(5); čl. 14 new st. (3) and "
        "(4), st. (3)–(7) become (5)–(9); čl. 18 title and st. (1); new čl. 47a.",
        "10/21 renumbers paragraphs without changing the references to them, kept as printed: čl. 14 st. (8) (before st. "
        "(6)) 'Programe iz stava (3)' meant the non-formal programmes, now st. (5); čl. 9 st. (7) and čl. 39 st. (2) cite "
        "'stavova (1) i (2) člana 8.', written for the formal and non-formal organisers of the former st. (1) and (2). "
        "'Ministarstvo' is defined again in čl. 8 st. (1) tač. m) as the Ministarstvo obrazovanja, nauke, mladih, "
        "kulture i sporta; st. (2) still names the Ministarstvo obrazovanja, nauke, kulture i sporta.",
        "The Constitutional Court of the Federation's opinion U-41/19 of 19. 1. 2021 (Službene novine SBK 3/21) on čl. 8 "
        "as it stood in 5/17: read with čl. 3 tač. 17, centres for adult education had access to formal adult "
        "education too; st. (1) was open to criticism, but its constitutionality was not in question. 10/21 then rewrote the "
        "provision.",
        "Kept as printed: 'članka' for 'člana' (čl. 41 st. (2), čl. 45 st. (2)), 'Ministarstava' (čl. 44), an unopened "
        "parenthesis '… u daljnjem tekstu: Vlada Kantona)' (čl. 8 st. (2)), 'programa,odustajanjem' (čl. 19 st. (2)), "
        "'koji,osim' (čl. 20 st. (2)), 'formalnog obrazovanje' (čl. 47a st. (2)).",
        "The issue's title block ('5 Godina XXI.', '14. aprila 2017.') is drawn inside čl. 2 on the first page of the "
        "text; left out.",
    ],
    "zakon-o-priznavanju-inostranih-obrazovnih-isprava": [
        "Original text, the current version: Službene novine Srednjobosanskog kantona 8/26 (27. 7. 2026, item 616; adopted "
        "by the Assembly of the canton at its XXVIII session on 14. 7. 2026, Broj: 01-02-743/26; promulgated by the Ukaz "
        "of 14. 7. 2026, item 615, Broj: 01-02-742/26). In force on the eighth day after its publication (čl. 43), 4. 8. "
        "2026; on that day the Zakon o nostrifikaciji i ekvivalenciji obrazovnih isprava (Službene novine SBK 10/02) "
        "ceased to apply (čl. 38), so that law, which the Ministry still posts as a scan, is not ingested.",
        "The application form printed after the signature ('Obrazac-POI', the request to the Ministry, with the lists of "
        "čl. 14 and 22) is left out; čl. 6 st. (2) names the form 'O-ZOP' and makes it part of the law.",
        "Kept as printed: '(Član 13.)' as the heading of čl. 13 (read as 'Član 13.') and 'Član 2' without a full stop; "
        "'Ministarstvo' defined in čl. 6 st. (2) as itself and by name only in čl. 8 st. (1), 'Kantonu (u daljnjem tekstu: "
        "Kanton)' (čl. 7 st. (8)); čl. 8 st. (2) cites čl. 2 'stava (6)' (the general definition of recognition) for "
        "academic recognition (st. (10)); čl. 19 st. (2) 'Potvrda iz stava (2)' for st. (1); slips 'KVAKIFIKACIJA' "
        "(title of DIO DRUGI), 'etičko' (čl. 3 tač. b)), 'istranih' (čl. 7 st. (4)), 'prije upisa ocjena' (čl. 17 tač. e)), "
        "'okočanja' (čl. 26, 28), 'ogan' (čl. 29), 'postupalk' (čl. 36).",
    ],
}

CHECK = {
    "zakon-o-predskolskom-odgoju-i-obrazovanju":
        "the only amending law is 11/21; later acts cite the law as '10/17 i 11/21' (2022–2026, the latest 14/26), "
        "some as '10/17' alone (7/26).",
    "zakon-o-obrazovanju-odraslih-osoba":
        "the only amending law is 10/21; later acts cite the law as '5/17 i 10/21' (2/25).",
    "zakon-o-priznavanju-inostranih-obrazovnih-isprava":
        "no amending law (issues 9/26 to 14/26).",
}


def build(slug: str, offline: bool) -> None:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    raw = fetch(act["issue"], folder, offline)
    articles, report = act_articles(raw, act)
    if count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['expected']}")
    issues, log = [act["issue"]], []
    amendment = act["amendment"]
    if amendment:
        issues.append(amendment["issue"])
        raw = fetch(amendment["issue"], folder, offline)
        lines, _ = usk.joined_lines(spatial.some_pages(raw, *amendment["pages"]))
        text = " ".join(" ".join(spatial.cut(lines, amendment["after"], "Z A K O N")).split())
        edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, {amendment["issue"]: text})
        log = amend.apply(articles, edits)
    meta = {
        "title": act["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE_NAME} {', '.join(issues)}",
        "published": {"issue": act["issue"], "date": ISSUES[act["issue"]]["date"],
                      "source": f"the masthead of the issue, {issue_url(act['issue'])}"},
        "source_urls": [issue_url(n) for n in issues],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": NOTES[slug] + [
            f"Source: the whole issues of {GAZETTE_NAME} on the Government's site ({SITE}/index.php/dokumenti), the "
            "Bosnian edition: " + "; ".join(f"{n}, SHA-256 {ISSUES[n]['sha256']}" for n in issues) + f". Read {READ}.",
            "Text as extracted (scripts/corpus/sbk_education_acts.py): the issue's text layer, lines joined into "
            "paragraphs, the enacting clause above the title and the signature below the last article left out."
            + (" Lines rejoined where the layout step broke a paragraph: " + "; ".join(report["joined"]) + "."
               if report["joined"] else "")
            + (" Line-end hyphens, each a compound's, kept: " + ", ".join(report["kept"]) + "." if report["kept"] else ""),
            f"Amendment check ({READ}, MH-767): the gazette's chronological registers on the Government's site (2016, "
            "2020–2025) and the text of the 225 issue files posted there (2013 to 13/26; 2/17 parts II and III have no "
            "text layer) and of 14/26 (18. 12. 2026) were searched for the law's title and for amending laws: " + CHECK[slug] + " Decisions of the "
            "Constitutional Court of the Federation published only in Službene novine FBiH were not searched.",
        ] + (["Edits applied: " + "; ".join(log) + "."] if log else []),
    }
    folder.mkdir(parents=True, exist_ok=True)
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
    print(f"{folder.relative_to(ROOT)}: {len(articles)} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the issues in each act's raw/ folder")
    args = parser.parse_args()
    for slug in ACTS:
        build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
