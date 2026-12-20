#!/usr/bin/env python3
"""Ingests the police officials law of Srednjobosanski kanton / Kanton Središnja Bosna (roadmap phase 5; MH-197).

  python3 scripts/corpus/sbk_internal_affairs.py [--offline]

Zakon o policijskim službenicima Kantona Središnja Bosna (Croatian edition; the Bosnian edition is titled Zakon o
policijskim službenicima Srednjobosanskog kantona), in its current version: 12/06 with 1/08 and 12/09 as the
Ministry of Internal Affairs posts it, with the amending laws 9/18 and 7/24 applied by amend.py from
scripts/corpus/amendments/canton-srednjobosanski-zakon-o-policijskim-sluzbenicima-kantona-sredisnja-bosna.json
(the acts of 2025 and 2026 cite the law as "broj: 12/06, 1/08, 12/09, 9/18 i 7/24").

Sources:
  * the Ministry's 'Zakoni' page (https://www.mupsbk-ksb.gov.ba/zakoni/?prikaz=zakoni) links a 45-page PDF with a text
    layer (a Word export, Arial): the law as adopted (Broj: 01-02-434/06, 16. 10. 2006) with the amendments 1/08
    and 12/09 worked in, followed by notes naming the three issues and what 1/08 and 12/09 changed. The issues 12/06,
    1/08 and 12/09 are on no free official site (the Government's gazette archive starts in 2013), so the Ministry's
    text is the base. Its notes are left out.
  * the issues 9/18 and 7/24 of Službene novine Kantona Središnja Bosna, as the Government's archive posts them
    (whole issues, text layer, three editions: Bosnian, Croatian and, in 7/24, Serbian Cyrillic). The Croatian edition
    of each amending law is applied, as the base text is Croatian; every text an edit inserts is checked word for
    word against that edition.

The interior law (Zakon o unutarnjim poslovima, 3/97 … 4/05), which the Ministry posts as a scan of the gazette pages
with no usable text layer, is not ingested here (follow-up issue).

--offline uses the files already in the act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import fetch_act  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402

JURISDICTION = "canton-srednjobosanski"
SLUG = "zakon-o-policijskim-sluzbenicima-kantona-sredisnja-bosna"
TITLE = "Zakon o policijskim službenicima Kantona Središnja Bosna"
GAZETTE_NAME = "Službene novine Kantona Središnja Bosna"
MINISTRY_LIST = "https://www.mupsbk-ksb.gov.ba/zakoni/?prikaz=zakoni"
BASE_URL = ("https://www.mupsbk-ksb.gov.ba/wp-content/uploads/2026/11/"
            "Zakon-o-policijskim-sluzbenicima-Srednjobosanskog-kantona.pdf")
BASE_SHA = "0693eaae971882012a1fd17d978bdb1268379e52bbccb45525949242920ff1ce"

# amending law -> (URL of the whole issue, file name, SHA-256, date of the issue, item, Croatian pages, first and last
# words of the Croatian edition's text, read from the article that names the law to the signature's number)
AMENDING = {
    "9/18": ("https://www.sbk-ksb.gov.ba/media/documents/sluzbene/2018/Slubene%20novine%20SBK%20br.9.pdf",
             "sn-sbk-09-2018.pdf", "e0e21ef3dce4acc56c940d49be4a66ca6b07cd06c920a3ab5c5fa572c7859c02",
             "2018-08-13", "417", "2550–2551",
             "U Zakonu o policijskim službenicima Kantona Središnja Bosna („Službene novine Kantona Središnja Bosna“, "
             "broj: 12/06, 1/08 i 12/09) iza poglavlja X.", "Broj: 01-02-457/18"),
    "7/24": ("https://www.sbk-ksb.gov.ba/media/documents/SN%207-24.pdf",
             "sn-sbk-07-2024.pdf", "237b1efe7f400c11aa0c4cfab9625cfe81ccf41f89658f5ea2a74c3689b568f2",
             "2024-06-14", "775", "2980–2988",
             "U Zakonu o policijskim službenicima Kantona Središnja Bosna („Službene novine Kantona Središnja Bosna“, "
             "broj: 12/06, 1/08, 12/09 i 9/18; u daljnjem tekstu: Zakon)", "Broj: 01-02-579/24"),
}

# lines the Ministry's PDF breaks inside a sentence (end of the line, start of the next; read in the PDF)
REJOIN = (
    ("sukladno članku", "33. ovoga zakona."),                       # čl. 34 st. (2)
    ("iz članka 75. stavak", "(2) tačaka b) i c). ovoga zakona"),    # čl. 74 st. (3)
    ("osim ako drugačije nije propisano u stavku", "(4) ovoga članka ."),  # čl. 80 st. (3)
    ("određena sukladno članku", "85. stavku (1) ovoga zakona"),     # čl. 86 tač. a)
    ("koeficijente činova iz članka 85. stavka", "(4) ovoga zakona, te kriterije"),  # čl. 95
    ("nakon provedenoga internog postupka iz članka", "108. ovoga zakona."),  # čl. 109 st. (1)
    ("(članak 37. stavak", "(2) ovoga zakona);"),                   # čl. 133 tač. d)
    ("(članak 99. stavak", "(5) ovoga zakona);"),                   # čl. 133 tač. n)
)
# article titles the PDF prints on the line of the text (čl. 104, 134), and the heading of čl. 16 printed without a
# space ("Članak16."); the inserted čl. 130a printed in the amending law's quotation marks ("“Članak 130 a." …
# "Ministarstva.”")
TITLE_SPLIT = ("(Beneficirani mirovinski staž)", "(Propisi policijskoga komesara)")
LINE_FIXES = (
    ("Članak16.", "Članak 16."),
    ("“Članak 130 a.", "Članak 130a."),
    ("b) da je završio osnovnu policijsku obuku, na koju je upućen od strane Ministarstva.”",
     "b) da je završio osnovnu policijsku obuku, na koju je upućen od strane Ministarstva."),
)
# items labelled with a digraph or a letter with a diacritic, which the layout step joins to the line before (čl. 107
# st. (1); each on a line of its own in the PDF)
JOINED_ITEMS = ("č", "lj", "nj", "š")
EXPECTED = 145  # čl. 1–139 and 130a of the Ministry's text, 104a, 104b (9/18), 40a, 66a, 66b (7/24)


def fetch(url: str, path: Path, sha: str, offline: bool) -> bytes:
    if offline or path.exists():
        raw = path.read_bytes()
    else:
        request = urllib.request.Request(url, headers={"User-Agent": fetch_act.USER_AGENT})
        with urllib.request.urlopen(request, timeout=300) as response:
            raw = response.read()
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(raw)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != sha:
        raise SystemExit(f"{path.name}: SHA-256 {digest}, expected {sha} (the source changed: read it again)")
    return raw


def base_articles(raw: bytes) -> tuple[list[dict], list[str]]:
    lines = fetch_act.lines_of(raw, "base.pdf", "")
    lines = lines[:lines.index("NAPOMENA:")]  # the Ministry's notes after the signature
    report = []
    for end, start in REJOIN:
        hits = [i for i in range(len(lines) - 1) if lines[i].endswith(end) and lines[i + 1].startswith(start)]
        if len(hits) != 1:
            raise SystemExit(f"rejoin {end!r} / {start!r}: {len(hits)} places")
        i = hits[0]
        lines[i:i + 2] = [lines[i] + " " + lines[i + 1]]
        report.append(f"'{end} / {start}'")
    for title in TITLE_SPLIT:
        hits = [i for i, line in enumerate(lines) if line.startswith(title + " ")]
        if len(hits) != 1:
            raise SystemExit(f"title {title!r}: {len(hits)} lines")
        i = hits[0]
        lines[i:i + 1] = [title, lines[i][len(title) + 1:]]
    for old, new in LINE_FIXES:
        hits = [i for i, line in enumerate(lines) if line == old]
        if len(hits) != 1:
            raise SystemExit(f"line {old!r}: {len(hits)} lines")
        lines[hits[0]] = new
    articles = fetch_act.split_articles(lines)
    for a in articles:
        if a["article"] == "čl. 107":
            text = a["paragraphs"][0]
            for label in JOINED_ITEMS:
                text, n = re.subn(rf"; ({label}\) )", r";\n\1", text)
                if n != 1:
                    raise SystemExit(f"čl. 107: item {label}) found {n} times")
            a["paragraphs"][0] = text
    return articles, report


def amending_text(raw: bytes, first: str, last: str) -> str:
    """The Croatian edition of the amending law, from its first article's opening words to the signature."""
    from pdf_text import pdf_lines  # noqa: PLC0415
    text = " ".join(" ".join(pdf_lines(raw, fetch_act.ARTICLE)).split())
    i = text.find(first)
    j = text.find(last, i)
    if i < 0 or j < 0:
        raise SystemExit(f"amending text not found: {first[:40]!r} … {last!r}")
    return text[i:j]


NOTES = [
    "No consolidated text: the base is the Ministry of Internal Affairs' text of the law, which works in the "
    "amendments 1/08 and 12/09; the amending laws 9/18 and 7/24 were applied by scripts/corpus/amend.py from "
    f"scripts/corpus/amendments/{JURISDICTION}-{SLUG}.json, each edit checked against the Croatian edition of the act "
    "it names in its issue (every inserted text found word for word).",
    "Source of the base: the Ministry of Internal Affairs of Srednjobosanski kanton posts the law on its 'Zakoni' page "
    f"({MINISTRY_LIST}) as {BASE_URL}: a PDF with a text layer, the Croatian edition, not gazette pages. It prints the "
    "law as adopted (enacting clause of the Sabor Kantona Središnja Bosna, 'Broj: 01-02-434/06', 16. listopada 2006, "
    "Mirko Batinić) and then notes: 'Zakon o Policijskim službenicima Kantona Središnja Bosna, objavljen u Službenim "
    "novinama Kantona Središnja Bosna broj: 12/06'; 'PRVA IZMJENA Broj: 01-02-48/08 22. siječnja 2008. … - U članku "
    "46. brisana točka h). - Mijenjao se članak 135. … objavljene u Službenim novinama Kantona Središnja Bosna broj: "
    "1/08'; 'DRUGA DOPUNA Broj 01-02-479/09 01.12.2009 … - Iza članka 130 dodaje se 130 a) … broj: 12/09'. The text "
    "has čl. 46 without an item h), čl. 135 in its amended wording and čl. 130a in the quotation marks of the amending "
    "law. Its notes are left out. The issues 12/06, 1/08 and 12/09 were read nowhere: the Government's gazette archive "
    "(https://www.sbk-ksb.gov.ba/index.php/dokumenti) holds the issues from 2013, the Assembly lists the laws from "
    "2023. Whether the Ministry's text agrees word for word with the gazette is not verified; the amending laws 9/18 "
    "and 7/24 cite the same three issues, and their edits all apply to its wording (with the exceptions below).",
    "The law enters into force on the eighth day after its publication (čl. 139). 9/18 (Zakon o dopunama, adopted "
    "on 3. 7. 2018, item 417) enters into force on the eighth day after its publication (its čl. 2), i.e. on "
    "21. 8. 2018; 7/24 (Zakon o izmjenama i dopunama, adopted on 4. 6. 2024, item 775) on the day after its "
    "publication (its čl. 40), i.e. on 15. 6. 2024. 7/24 čl. 38 (procedures begun before its entry into force end "
    "under the law they began under) and čl. 39 (ranks awarded before it are kept) are provisions of the amending "
    "law only, not applied.",
    "7/24 applied where its quotation of the text to change differs from the Ministry's text (read as the change it "
    "names): čl. 64 st. (4) (7/24 replaces '(2) točki b)' by '(3)'; the text reads 'stavku 2. točki b)', so '2. točki "
    "b)' is replaced); čl. 70 st. (2) (7/24 inserts after 's najmanje VI. stupnjem školske spreme'; the text reads "
    "'stupanjom'); čl. 72 st. (1) (7/24 inserts after 'sukladno ovome zakonom'; the text reads 'zakonu'); čl. 101 st. "
    "(1) (7/24 deletes 'ovisno o duljini radnoga iskustva'; the comma before the words is deleted with them); čl. "
    "112 st. (6) (7/24 deletes 'množe faktorom 0,2'; the text reads 'množe s faktorom 0,2', deleted with the space "
    "after it, so the paragraph reads 'zbrajaju se, te pribrajaju'). The words 7/24 inserts are as it prints them, "
    "also 'najmanje180' (čl. 70 st. (2), 75 st. (3)) and 'izvan zavodskim' (čl. 34 st. (1) tač. bb)).",
    "The new čl. 117 st. (2) (7/24 čl. 35) holds a second sentence printed on a line of its own inside the "
    "paragraph's quotation ('U slučajevima težih povreda službene dužnosti koje imaju obilježja korupcije, …'): kept "
    "as a line of st. (2). The table of fines of čl. 112 st. (3) (7/24 čl. 32) is printed as three column headings "
    "and five rows; each heading and each row is a line, as printed.",
    "Lists: čl. 107 st. (1) labels its items a), b), c), č), d), …, l), lj), m), n), nj), o), p), r), s), š), t), "
    "u), v), z) (as the Croatian alphabet without ć, dž, đ, ž); čl. 34 st. (1) (7/24) runs a) … v), z), aa) … kk); "
    "čl. 101 st. (2) (7/24) has items a) to c) with sub-items 1), 2), ….",
    "As printed (Ministry's text): 'Hecegovine' (čl. 3), 'obuhvača' (čl. 4), 'ovlašten da provjeriti' (čl. 11), "
    "'ponašanja' (čl. 18), 'Međunarodni kaznenog sud' (čl. 46, deleted by 7/24), 'tačaka b) "
    "i c). ovoga zakona' (čl. 74), 'strariji' (čl. 75, replaced by 7/24), 'ramenogaa', 'jgrb' (čl. 73), 'promaknuča' "
    "(čl. 77), 'pravomočnosti' (čl. 117), 'jednici' (čl. 116), 'osobiro' (čl. 107), 'mišljenu' (čl. 105), 'dopnama' "
    "(čl. 135), the article titles of čl. 104 and čl. 134 printed on the line of their text (moved to the heading); "
    "unnumbered sentences printed on a line of their own inside a numbered paragraph (čl. 13 st. (1), 22 st. (2), "
    "24 st. (1), 65 st. (1), 66 st. (3), 130 st. (5)) are kept as lines of that paragraph.",
]


def amendment_check() -> str:
    return (
        "Amendment check (2026-12-20): the act lists and texts of the issues of Službene novine SBK/KSB posted by the "
        "Government (2013 to 13/26; text read for MH-195 for 10/24, 11/24, 1–13/25 in part and 1–13/26) searched for "
        "citations of the law with their gazette numbers: the bylaws of 2025 and 2026 cite it as '12/06, 1/08, "
        "12/09, 9/18 i 7/24' (2025: 1/25, 3/25; 13/26, the Uredba of the Government's 142nd session; 13/25 still "
        "cites '12/06, 1/08, 12/09 i 9/18'); the chronological registers of 2016, 2023, 2024 and 2025 list no law "
        "on police officials but 7/24 (2024); the Assembly's lists of laws 2023–2026 "
        "(https://skupstina.sabor.sbk-ksb.gov.ba/index.php/hr/rad-sabora/zakoni/zakoni-2023 … -2026) list 7/24 as "
        "the one law on police officials. Not checked: the issues of 2006–2012 (not posted) and after 13/26.")


def build(offline: bool) -> int:
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    raw = fetch(BASE_URL, folder / "raw" / "Zakon-o-policijskim-sluzbenicima-Srednjobosanskog-kantona.pdf",
                BASE_SHA, offline)
    articles, rejoined = base_articles(raw)
    texts = {}
    for number, (url, name, sha, _date, _item, _pages, first, last) in AMENDING.items():
        texts[number] = amending_text(fetch(url, folder / "raw" / name, sha, offline), first, last)
    edits_path = HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json"
    edits = json.loads(edits_path.read_text(encoding="utf8"))
    usk.check_inserted(edits, texts)
    log = amend.apply(articles, edits)
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{SLUG}: {problems[:5]}")
    if count_articles(articles) != EXPECTED:
        raise SystemExit(f"{SLUG}: {count_articles(articles)} articles, expected {EXPECTED}")
    print(f"{SLUG}: {count_articles(articles)} articles; rejoined {len(rejoined)}; {len(log)} edits")
    meta = {
        "title": TITLE,
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE_NAME} 12/06, 1/08, 12/09, 9/18, 7/24",
        "source_urls": [BASE_URL] + [AMENDING[n][0] for n in AMENDING],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": NOTES + [
            "Text as extracted (scripts/corpus/sbk_internal_affairs.py): the Ministry PDF's text layer split by "
            "fetch_act.py; the title and enacting clause above čl. 1, the signature and the notes after čl. 139 are "
            f"left out. Lines rejoined where the PDF breaks a sentence before a number ({len(rejoined)}): "
            + "; ".join(rejoined) + ". Items č), lj), nj), š) of čl. 107 st. (1), which the layout step joined to "
            "the line before, put back on lines of their own (each is a line in the PDF).",
            amendment_check(),
            "Amending issues read (Croatian edition): " + "; ".join(
                f"{n} ({AMENDING[n][3]}), item {AMENDING[n][4]}, pp. {AMENDING[n][5]}" for n in AMENDING) + ".",
            "Edits applied: " + "; ".join(log) + ".",
        ],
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
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    return build(args.offline)


if __name__ == "__main__":
    sys.exit(main())
