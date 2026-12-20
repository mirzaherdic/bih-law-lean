#!/usr/bin/env python3
"""Ingests the health care laws of Zeničko-dobojski kanton (roadmap phase 5; MH-177) from Službene novine ZDK.

  python3 scripts/corpus/zdk_health.py [--offline] [--only SLUG]

The canton's laws on health care and health institutions in force, found in the gazette's chronological registers and
in the text of its issues (MH-177; corpus/sources/canton-zenicko-dobojski.md, "Zeničko-dobojski kanton: health care
laws"):

  * Zakon o uvjetima koje treba ispunjavati kantonalna bolnica, 7/20 (13 April 2020, item 162; no amending law to
    29/26), which repealed the law of the same title 4/17 (its čl. 53);
  * Zakon o osnivanju javne ustanove Institut za zdravlje i sigurnost hrane Zenica, 5/15 (6 August 2015, item 196),
    with the Zakon o izmjenama i dopunama 10/18 (13 July 2018, item 205) applied by amend.py
    (scripts/corpus/amendments/canton-zenicko-dobojski-<slug>.json).

Source: the whole issues (Bosnian edition) in the gazette archive on the Government's site (zdk.ba, 'Preuzimanja →
Službene novine'), each file at '/component/advlisting/?view=download&format=raw&fileId=N'. The issues have a text
layer whose fonts map č, Č, ž, Ž and đ to 'ĉ', 'Ĉ', 'ţ', 'Ţ' and 'Ď' or 'Ċ' (as in older issues of Službeni glasnik
USK), corrected before lines are joined. The reading is usk_education.py's: lines joined into paragraphs, every
hyphen at a line end kept (the gazette divides no word at a line end), the act cut from its title to the signature
('Broj:'), lines broken at a column or page end rejoined, the articles split with fetch_act.split_articles; each text
an edit inserts is checked word for word against the amending law in its issue.

--offline uses the issues already in each act's raw/ folder.
"""
import argparse
import collections
import datetime as dt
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

JURISDICTION = "canton-zenicko-dobojski"
GAZETTE_NAME = "Službene novine Zeničko-dobojskog kantona"
SITE = "https://zdk.ba/component/advlisting/?view=download&format=raw&fileId="

# č, Č, ž, Ž, đ drawn on wrong code points (both 'Ď' and 'Ċ' stand for a lower-case 'đ': 'utvrĎuje', 'provoĊenje';
# the capital 'Đ' is printed as such, 'RUKOVOĐENjA'), as usk_education.WRONG_CODE_POINTS_4_21
TRANSLATE = usk.WRONG_CODE_POINTS_4_21

# Each issue: the archive's file id and name, its date and its masthead line (read on the first page).
ISSUES = {
    "5/15": {"id": 7369, "file": "slzdk-05-2015-bs.pdf", "date": "2015-08-06",
             "masthead": "Godina XX - Broj 5 ZENICA, četvrtak, 06.08.2015.god."},
    "10/18": {"id": 7469, "file": "slzdk-10-2018-bs.pdf", "date": "2018-07-13",
              "masthead": "Godina XXIII - Broj 10 ZENICA, petak, 13.07.2018.god."},
    "7/20": {"id": 7555, "file": "slzdk-07-2020-bs.pdf", "date": "2020-04-13",
             "masthead": "Godina XXV - Broj 7 ZENICA, ponedeljak, 13.04.2020.god."},
}

ACTS = {
    "zakon-o-uvjetima-koje-treba-ispunjavati-kantonalna-bolnica": {
        "title": "Zakon o uvjetima koje treba ispunjavati kantonalna bolnica",
        "issue": "7/20", "number": "162.", "start": "Z A K O N", "expected": 54,
        # Read in the text: a reference to an article of the federal Pravilnik or law broken at a column end after the
        # article number, which the layout leaves as two paragraphs (čl. 9 st. (1), čl. 11, čl. 46, čl. 49)
        "continues": ["Pravilnika, te dodatno specifičnim prostorom", "Pravilnika.", "217. Pravilnika.",
                      "Zakona o zdravstvenoj zaštiti i godišnjim planom"],
        # čl. 40 st. (2): 'bihemijski analizator-' / 'selektivni (minimalno 100 analiza/sat)', a selective biochemical
        # analyser: the hyphen joins two words, it divides none ('analizatorselektivni' is no word)
        "compounds": ["analizator-selektivni"],
        "amendments": [],
    },
    "zakon-o-osnivanju-javne-ustanove-institut-za-zdravlje-i-sigurnost-hrane-zenica": {
        "title": "Zakon o osnivanju javne ustanove Institut za zdravlje i sigurnost hrane Zenica",
        "issue": "5/15", "number": "196.", "start": "ZAKON", "expected": 46,
        "continues": [],
        # Line-end hyphens the issue does not settle (neither form printed inside a line elsewhere), each read in its
        # sentence as a word divided: a word of the standard language written as one ('anali-zom', 'ovlaš-tenja,',
        # 'radio-nukleida', 'jedan-put', 'protiv-epidemijske', the last as the issue's own 'protivepidemijske' would be
        # printed whole), or a syllable break inside a compound whose own hyphen is printed inside the line
        # ('higijensko-epidemio-loške', 'higije-nsko-epidemioloških')
        "divisions": ["administra-tivne,", "anali-zom", "dostu-pnim", "higijensko-epidemio-loške",
                      "higije-nsko-epidemioloških", "hor-mona,", "jedan-put", "kontinui-rane", "latini-com:",
                      "mikrobio-lošku", "nepo-kretnom", "neza-raznih", "organiza-cionih", "organi-zacionoj", "otpa-dne",
                      "ovlaš-tenja,", "postavlja-nje", "profesi-onalnog", "protiv-epidemijske", "prouzro-kuje",
                      "radio-nukleida", "raspo-redom", "saobra-ćaju,", "toksi-kološke", "vakci-ne”,“Tekući",
                      "vanre-dnih", "zajmo-va"],
        "amendments": [
            {"number": "10/18", "item": "205.", "divisions": ["dijagnosti-ciranja"],
             "title": "Zakon o izmjenama i dopunama Zakona o osnivanju javne ustanove Institut za zdravlje i sigurnost "
                      "hrane Zenica"},
        ],
    },
}


def issue_url(number: str) -> str:
    return SITE + str(ISSUES[number]["id"])


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    return usk.fetch(issue_url(number), folder / "raw" / ISSUES[number]["file"], offline)


# Two-letter list labels after 'z)' run 'aa)', 'ab)', … 'ae)' (5/15 čl. 9 st. (1), čl. 20): each starts a line of its
# own, where usk_education's item pattern reads only doubled letters ('aa)', 'bb)') and would join 'ab) …' to the item
# before.
usk.ITEM = re.compile(usk.ITEM.pattern + r"|^a[a-zčćđšž]\)\s")
usk.LETTERED = re.compile(usk.LETTERED.pattern + r"|^a[a-zčćđšž]\)\s")

PUNCTUATION = ".,;:()„“\"”«»!?"


def inline_words(pages: list) -> collections.Counter:
    """Every word printed inside a line of the issue (not the last word of a line that ends in a hyphen, nor the
    first word of a line, which may end a word divided on the line before), lower case, outer punctuation stripped;
    and, under '#', each part of a hyphenated word."""
    words = collections.Counter()
    for _, _, lines in pages:
        for line in lines:
            tokens = line.text.split()
            if tokens and tokens[-1].endswith("-"):
                tokens = tokens[:-1]
            for token in tokens[1:]:
                token = token.strip(PUNCTUATION).lower()
                words[token] += 1
                for part in token.split("-"):
                    words["#" + part] += 1
    return words


def dehyphenate(lines: list[str], hyphens: list[tuple[str, str]], words: collections.Counter,
                act: dict) -> tuple[list[str], list[str], list[str]]:
    """Drops the hyphen of each word the issue divides at a line end and keeps the hyphen of each compound so joined.
    usk_education keeps every line-end hyphen (Službeni glasnik USK divides no word); Službene novine ZDK 5/15 and
    10/18 do divide words ('zako-' / 'nom', '(„Služ-' / 'bene'), 7/20 does not. A hyphen is a compound's when the
    hyphenated form is printed inside a line elsewhere in the issue and the joined one is not ('Zeničko-dobojskog'),
    a division's in the opposite case ('Insti-tuta': 'Instituta'), first for the whole words around it, then for the
    two parts next to the hyphen ('Zeni-čko-dobojskog': 'Zeničko'). A hyphen neither reading settles must be listed
    in the act's "divisions" or "compounds" (each read in its sentence); returns (lines, divisions, compounds)."""
    text = "\n".join(lines)
    divisions, compounds, unread = [], [], []
    for a, b in dict.fromkeys(hyphens):
        if a.startswith("REPEATED ") or f"{a}-{b}" not in text:
            continue
        hyphenated, joined = f"{a}-{b}", a + b
        whole_h, whole_j = hyphenated.strip(PUNCTUATION).lower(), joined.strip(PUNCTUATION).lower()
        last, first = a.split("-")[-1].strip(PUNCTUATION).lower(), b.split("-")[0].strip(PUNCTUATION).lower()
        if hyphenated in act.get("divisions", ()):
            verdict = "division"
        elif hyphenated in act.get("compounds", ()):
            verdict = "compound"
        elif words[whole_h] and not words[whole_j]:
            verdict = "compound"
        elif words[whole_j] and not words[whole_h]:
            verdict = "division"
        elif words["#" + last + first] and not words[last + "-" + first]:
            verdict = "division"
        elif words[last + "-" + first] and not words["#" + last + first]:
            verdict = "compound"
        else:
            unread.append(hyphenated)
            continue
        if verdict == "division":
            if words[whole_h]:
                raise SystemExit(f"{act['title']}: {hyphenated!r} is printed inside a line too, not a division")
            text = text.replace(hyphenated, joined)
            divisions.append(hyphenated)
        else:
            compounds.append(hyphenated)
    if unread:
        raise SystemExit(f"{act['title']}: line-end hyphens to read and list: {unread}")
    for listed in list(act.get("divisions", ())) + list(act.get("compounds", ())):
        if listed not in divisions + compounds:
            raise SystemExit(f"{act['title']}: listed hyphen {listed!r} not found at a line end")
    return (text.split("\n"), sorted({d.strip(PUNCTUATION) for d in divisions}),
            sorted({c.strip(PUNCTUATION) for c in compounds}))


def issue_pages(raw: bytes) -> list:
    return usk.translated(usk.pdf_text.page_lines(raw, skip_white=True), TRANSLATE)


def act_articles(raw: bytes, act: dict) -> tuple[list[dict], dict]:
    pages = usk.pdf_text.page_lines(raw, skip_white=True)
    plain = usk.cut(usk.joined_lines(pages)[0], act)
    counts = {c: sum(line.count(c) for line in plain) for c in TRANSLATE[0]}
    lines, hyphens = usk.joined_lines(pages, TRANSLATE)
    lines = usk.cut(lines, act)
    lines, dropped, joined = usk.rejoin(lines, hyphens, tuple(act["continues"]))
    for start in act["continues"]:
        if not any(f"/ {start[:25]!r}" in j for j in joined):
            raise SystemExit(f"{act['title']}: no line {start!r} joined to the line before")
    lines, divisions, compounds = dehyphenate(lines, hyphens, inline_words(issue_pages(raw)), act)
    articles = usk.unmask(split_articles(usk.mask(lines)))
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{act['title']}: {problems[:5]}")
    return articles, {"dropped": dropped, "joined": joined, "divisions": divisions, "compounds": compounds,
                      "translated": counts}


def amending_text(raw: bytes, amendment: dict) -> tuple[str, list[str], list[str]]:
    """The amending law in its issue, from its item number to its signature ('Broj:'), its divided words joined as in
    the act (dehyphenate), whitespace collapsed."""
    lines, hyphens = usk.joined_lines(usk.pdf_text.page_lines(raw, skip_white=True), TRANSLATE)
    start = lines.index(amendment["item"])
    end = next(i for i in range(start, len(lines)) if usk.SIGNATURE.match(lines[i]))
    body, divisions, compounds = dehyphenate(lines[start:end], hyphens, inline_words(issue_pages(raw)), amendment)
    return " ".join(" ".join(body).split()), divisions, compounds


SOURCE_NOTE = (
    "Source: the whole issue{s} of Službene novine Zeničko-dobojskog kantona (Bosnian edition; the archive also holds "
    "the Croatian edition of each issue) in the gazette archive on the Government's site, zdk.ba ('Preuzimanja → "
    "Službene novine', https://zdk.ba/preuzimanja/sluzbene-novine), each file downloaded through "
    "'/component/advlisting/?view=download&format=raw&fileId=N': {files}. Read 2026-12-20.")

NOTES = {
    "zakon-o-uvjetima-koje-treba-ispunjavati-kantonalna-bolnica": [
        "Original text, the current version: Službene novine ZDK 7/20 (13 April 2020, item 162; adopted by the Assembly "
        "at its 20th (urgent) session on 10. 4. 2020 under čl. 37 st. (1) tač. f) of the Constitution of the canton and "
        "čl. 100 st. 1 of the FBiH Zakon o zdravstvenoj zaštiti, 46/10 and 75/13; Broj: 01-02-5376/20); in force on the "
        "eighth day after publication (čl. 54). It repealed the law of the same title, 4/17 (čl. 53), which is not "
        "ingested. The hospital it governs is the Javna ustanova Kantonalna bolnica Zenica, whose founder's rights the "
        "Assembly took over by the Odluka o preuzimanju prava i obaveza osnivača i usklađivanju organizacije i "
        "poslovanja Javne ustanove Kantonalna bolnica (11/12, item 264), a decision, not ingested; the Zakon o Javnoj "
        "ustanovi Kantonalna bolnica (11/97, 2/98) was repealed by the Zakon o prestanku važenja of 11/12 (item 262). "
        "No amending law (see the amendment check).",
        "Printed as in the gazette (not corrected): 'Fedracije' (čl. 3 st. (3)), 'sitematizaciju' (čl. 4 st. (5)), "
        "'oprema' for 'opreme' in the federal Pravilnik's title (čl. 7), 'organizacionica jedinica' (čl. 12 st. (1)), "
        "'Laboratorij ima sredinu koji' (čl. 12 st. (3)), 'može koristi' (čl. 23), 'lektrokauter' and 'aparat "
        "smartdoop' (čl. 35 st. (2)), 'operacioni mikroskop' and 'UZV aparat' twice in one list (čl. 36 st. (6)), "
        "'mikroskop, rektoskop' twice and 'novoođenčeta' (čl. 37 st. (3)), 'aprat' (čl. 38 st. (2)), 'bihemijski "
        "analizator-selektivni' (čl. 40 st. (2)), the temperatures '(+40 C)', '(-200 C)', '(+37)-(+440)' as the text "
        "layer gives them (čl. 42 st. (2): degree signs printed as a raised '0'), 'opreacijske', 'transporetni' and items "
        "c), d) ending in a comma (čl. 44 st. (2)), 'Državne regulatorne agencija' (čl. 20 st. (5)), 'izvjestiti' "
        "(čl. 47 st. (1)).",
    ],
    "zakon-o-osnivanju-javne-ustanove-institut-za-zdravlje-i-sigurnost-hrane-zenica": [
        "Original text: Službene novine ZDK 5/15 (6 August 2015, item 196; adopted by the Assembly at its 12th session on "
        "16. 7. 2015 under čl. 37 st. 1 tač. f) of the Constitution of the canton and čl. 3 of the Zakon o ustanovama, "
        "Službeni list RBiH 6/92, 8/93 and 13/94; Broj: 01-02-14476/15); in force on the day after publication (čl. 46). "
        "The Institute succeeds the Zavod za javno zdravstvo Zeničko-dobojskog kantona (čl. 3; the Zakon o Javnoj "
        "ustanovi Kantonalni zavod za javno zdravstvo, 11/97 and 2/98, was repealed by the Zakon o prestanku važenja of "
        "11/12, item 263) and takes over the tasks of the cantonal veterinary institute (čl. 2 st. (2)). No official "
        "consolidated text: the amending law 10/18 is applied here.",
        "Applying 10/18 (Zakon o izmjenama i dopunama Zakona o osnivanju javne ustanove Institut za zdravlje i sigurnost "
        "hrane Zenica, item 205, adopted on 28. 6. 2018, Broj: 01-02-10664/18; in force on the day after its "
        "publication on 13. 7. 2018, its čl. 5): čl. 1 (čl. 2: new st. (3)), čl. 2 (čl. 8: the full stop at the end "
        "replaced by a comma and the words 'kao i djelatnosti zaštite zdravlja bilja.' added), čl. 3 st. (1) (čl. 9: new "
        "st. (3), items a) to i); st. (3) becomes st. (4)), čl. 3 st. (2) (the former st. (3), now (4): '(1) i (2)' "
        "becomes '(1), (2) i (3)', a new item c) after b), items c) to i) become d) to j)), čl. 4 (čl. 13 st. (1): 'i "
        "zaštita zdravlja bilja' added after 'veterinarstva'; st. (2) replaced). 10/18 prints the new čl. 2 st. (3) "
        "inside quotation marks that close after its last words ('… iz ove oblasti“.'), the new item c) of čl. 9 st. (4) "
        "with a capital ('c) Implementacija projekata iz oblasti ruralnog razvoja', no closing punctuation), and the "
        "item labels of čl. 9 st. (3) in the forms it gives ('identifikacija', 'identifikaciji'); kept as printed.",
        "Printed as in the gazette (not corrected): 'stanovništa' (čl. 2 st. (1)), the hyphen of 'Zeničko-' printed "
        "again at the start of the next line ('-dobojskog', čl. 3), kept once, the title of chapter VI 'ORGANI UPRAVLJANJA I RUKOVOĐENjA' (the text layer gives 'nj' in "
        "lower case), the quotation marks '\"Institut za zdravlje i sigurnost hrane Zenica“' (čl. 7 st. (2)), the "
        "list of čl. 9 st. (1) lettered a) to v), z), aa) to ae) and of čl. 20 a) to v), z), aa), ab) (no 'q', 'w', "
        "'x', 'y', as the BiH alphabet), 'razdjelu' and 'razdjeljku' (čl. 14 st. (2), (3)), the closing quotation "
        "marks in čl. 14 st. (3) and the '«…»' of čl. 45.",
    ],
}

AMENDMENT_CHECK = {
    "zakon-o-uvjetima-koje-treba-ispunjavati-kantonalna-bolnica": (
        "Amendment check (2026-12-20, MH-177): the gazette's chronological registers of 2020–2025 (Hronološki registar, "
        "every act of each issue, with a text layer) list the law once, item 2 of the Assembly's acts of 2020 ('ZAKON O "
        "UVJETIMA KOJE TREBA ISPUNJAVATI KANTONALNA BOLNICA 7 478'), and no act amending it; the text of every issue of "
        "2020–2026 in the archive (1/26 to 29/26; 2026 has no register yet) was searched for 'uvjetima koje treba "
        "ispunjavati' and 'uslovima koje treba ispunjavati': found only in 7/20 (Bosnian and Croatian editions). "
        "Decisions of the Constitutional Court of the Federation published only in Službene novine FBiH were not "
        "searched."),
    "zakon-o-osnivanju-javne-ustanove-institut-za-zdravlje-i-sigurnost-hrane-zenica": (
        "Amendment check (2026-12-20, MH-177): the gazette's chronological registers of 2015–2025 (Hronološki registar, "
        "with a text layer) list the law (2015, item 5 of the Assembly's acts, '5 489') and one amending law (2018: "
        "'ZAKON O IZMJENAMA I DOPUNAMA ZAKONA O OSNIVANJU JAVNE USTANOVE INSTITUT ZA ZDRAVLJE I SIGURNOST HRANE ZENICA "
        "10 913'); the text of every issue of 2015–2026 in the archive (to 29/26) was searched for the law's title: "
        "later acts cite it as '5/15 i 10/18' (e.g. the Government's decisions of 2026, 1/26, 4/26, 28/26), none as "
        "amended again. Decisions of the Constitutional Court of the Federation published only in Službene novine FBiH "
        "were not searched."),
}


def build(slug: str, offline: bool) -> int:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    issue = ISSUES[act["issue"]]
    raw = fetch(act["issue"], folder, offline)
    articles, report = act_articles(raw, act)
    if count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['expected']}")
    texts, amending_hyphens = {}, []
    for amendment in act["amendments"]:
        texts[amendment["number"]], divided, kept = amending_text(fetch(amendment["number"], folder, offline),
                                                                  amendment)
        amending_hyphens.append(f"{amendment['number']}: divisions {divided or 'none'}, compounds {kept or 'none'}")
    log = []
    if act["amendments"]:
        edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, texts)
        log = amend.apply(articles, edits)
    numbers = [act["issue"]] + [a["number"] for a in act["amendments"]]
    files = "; ".join(f"{n}: fileId={ISSUES[n]['id']}, '{ISSUES[n]['file'][:-4]}'" for n in numbers)
    meta = {
        "title": act["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE_NAME} " + ", ".join(numbers),
        "source_urls": [issue_url(n) for n in numbers],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        # the text as published (7/20), or the original with the amending law applied here (5/15, 10/18)
        "consolidated": False,
        "articles": count_articles(articles),
        "published": {"issue": act["issue"], "date": issue["date"],
                      "source": f"the issue's masthead ('{issue['masthead']}')"},
        "notes": NOTES[slug] + [
            SOURCE_NOTE.format(s="s" if len(numbers) > 1 else "", files=files),
            "Text as extracted (scripts/corpus/zdk_health.py, reading as scripts/corpus/usk_education.py): the issue's "
            "text layer; the running headers and page numbers dropped; the enacting clause above the title and the "
            "signature below the last article are left out.",
            "Characters the issue's fonts map to wrong code points were corrected before the lines were joined: "
            + ", ".join(f"'{a}' to '{b}' ({report['translated'][a]}×)" for a, b in zip(*TRANSLATE)
                        if report["translated"].get(a))
            + " (both 'Ď' and 'Ċ' stand for a lower-case 'đ', 'utvrĎuje', 'provoĊenje'; the capital 'Đ', the 'č' of "
            "some lines and 'ć' are drawn on their own code points and kept).",
            f"Lines rejoined where the layout step broke a paragraph at a column or page end ({len(report['joined'])}): "
            + "; ".join(report["joined"]) + ".",
            "Hyphens at line ends (zdk_health.dehyphenate): a hyphen is kept where it joins a compound and dropped "
            "where it divides a word, read from the issue itself (the hyphenated or the joined form printed inside a "
            "line elsewhere in it) or, where the issue does not settle it, from the word in its sentence (the act's "
            "'divisions' and 'compounds' in the recipe). "
            + (f"Divided words joined ({len(report['divisions'])}): " + ", ".join(report["divisions"]) + ". "
               if report["divisions"] else f"{act['issue']} divides no word at a line end. ")
            + f"Compounds kept ({len(report['compounds'])}): " + ", ".join(report["compounds"]) + "."
            + (" The amending law's text, read the same way before its inserted words were checked: "
               + "; ".join(amending_hyphens) + "." if amending_hyphens else ""),
            AMENDMENT_CHECK[slug],
        ] + (["Edits applied: " + "; ".join(log) + "."] if log else []),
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
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles; joined {len(report['joined'])}; "
          f"{len(log)} edits")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the issues in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted(ACTS), help="build this act alone")
    args = parser.parse_args()
    status = 0
    for slug in ([args.only] if args.only else ACTS):
        status = build(slug, args.offline) or status
    return status


if __name__ == "__main__":
    sys.exit(main())
