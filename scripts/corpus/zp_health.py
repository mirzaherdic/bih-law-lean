#!/usr/bin/env python3
"""Ingests the health care law of Županija Posavska (Posavski kanton) from Narodne novine Županije Posavske
(roadmap phase 5; MH-159).

  python3 scripts/corpus/zp_health.py [--offline]

The canton's one law in the field of health care (corpus/SOURCES.md, "Posavski kanton: health care laws"):

  * Zakon o zdravstvenoj zaštiti, 6/03 (3 December 2003), amended by the Zakon o izmjenama i dopunama Zakona o
    zdravstvenoj zaštiti 1/13, 13/19 and 7/26 (the citation of 7/26 čl. 1: "6/03,1/13,13/19"). No consolidated text
    was published; the amending laws are applied by amend.py from
    scripts/corpus/amendments/canton-posavski-zakon-o-zdravstvenoj-zastiti.json.

Source: the gazette archive the Government links on www.zupanijaposavska.ba ("Narodne Novine"), a public Proton
Drive share read by scripts/corpus/proton_drive.py. 6/03 is there as a Word 97 file (.doc): its text is read by
doc_text.doc_paragraphs, which writes out Word's automatic list labels ("1.", "-"), as the paragraphs of the issue
carry no labels in their text. Paragraphs are not numbered in the law and are cited by position ("stavak 2. ovog
članka"): each paragraph of the .doc that is not a list item is a paragraph, list items are joined to the paragraph
above them. The amending laws (1/13, 13/19, 7/26) are PDFs with a text layer; 1/13 and 13/19 draw ž, Ž, č, Č and
đ in some fonts as 'ţ', 'Ţ', 'ĉ', 'Ĉ' and 'Ď' / 'Ċ' (read as the letters they print). Every text an edit inserts
is checked against the amending act's text so read (whitespace and quotation marks aside).

--offline uses the files already in the act's raw/ folder.
"""
import argparse
import datetime
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import doc_text  # noqa: E402
import pdf_text  # noqa: E402

SHARE = "https://drive.proton.me/urls/H1RAMJGET8#YPeRivbQPWqx"
SLUG = "zakon-o-zdravstvenoj-zastiti"
OUT = ROOT / "corpus" / "canton-posavski" / SLUG
EDITS = HERE / "amendments" / f"canton-posavski-{SLUG}.json"
ISSUES = {
    "6/03": {"path": "2000-2009/2003/Broj 6-03.doc", "date": "2003-12-03", "masthead": "Orašje, 03. prosinca 2003. godine"},
    "1/13": {"path": "2010-2019/2013/Narodne Novine NN Broj 1-13.pdf"},
    "13/19": {"path": "2010-2019/2019/Narodne novine ŽP broj 13_.pdf"},
    "7/26": {"path": "2026/Narodne novine ŽP br. 7.pdf", "date": "2026-06-05", "masthead": "Orašje, 5. lipnja 2026. godine"},
}
NOTES = [
    "Not an official consolidated text: the original law, Narodne novine Županije Posavske 6/03 (the issue of 3 December 2003; adopted by the Assembly of the Županija, Skupština Županije Posavske, Broj 01-02-162/03, Domaljevac, 28.11.2003; in force on the eighth day after publication, čl. 136), with the three amending laws applied by scripts/corpus/zp_health.py through amend.py (79 edits, scripts/corpus/amendments/canton-posavski-zakon-o-zdravstvenoj-zastiti.json): the Zakon o izmjenama i dopunama Zakona o zdravstvenoj zaštiti 1/13 (issue of 7 February 2013; adopted at the Assembly's XI session on 31.01.2013, Broj 01-02-88/12; čl. 1-9), 13/19 (issue of 4 December 2019; adopted at the VIII session on 3.12.2019, Broj 01-02-108/19; čl. 1-20) and 7/26 (issue of 5 June 2026; adopted at the XXXII regular session on 26 May 2026, Broj 01-02-50/26; čl. 1-27). Each amending law enters into force on the eighth day after its publication (1/13 čl. 10, 13/19 čl. 21, 7/26 čl. 29). 7/26 cites the law as '6/03,1/13,13/19' (čl. 1). 7/26 čl. 28, a provision of the amending law not written into the act: 'Propise iz ovog zakona ministar će donijeti u roku od 90 dana od stupanja na snagu Zakona.' Every text an edit inserts was found in the amending act's gazette text (whitespace and quotation marks aside; where an edit adds punctuation around the quoted words, the words alone, field 'inserts').",
    "Source: the gazette archive the Government of the Županija links on its site (www.zupanijaposavska.ba, 'Narodne Novine'): a public Proton Drive share, end-to-end encrypted, read by scripts/corpus/proton_drive.py (the share's API answers plain HTTPS; SRP login with the password in the link, OpenPGP decryption). Files: '2000-2009/2003/Broj 6-03.doc' (Word 97), '2010-2019/2013/Narodne Novine NN Broj 1-13.pdf', '2010-2019/2019/Narodne novine ŽP broj 13_.pdf', '2026/Narodne novine ŽP br. 7.pdf' (PDFs with a text layer). 6/03 exists in the archive only as the .doc.",
    "Text of 6/03 as read from the .doc (scripts/corpus/doc_text.py doc_paragraphs): the list labels ('1.', '2.', … and the dashes) are Word's automatic numbering, not characters of the text; they are written out from the document's list tables (each list's level format and counter; bullets written '-'). Every numbered list of the base text runs 1, 2, 3, … (checked by the recipe). Paragraphs are not numbered in the law and are cited by position ('stavak 2. ovog članka'): each paragraph of the document that is not a list item is a paragraph, and list items are joined to the paragraph above them by line breaks. Part titles ('I TEMELJNE ODREDBE' … 'XVII PRIJELAZNE I ZAVRŠNE ODREDBE') are `part`; the titles printed between articles inside a part (e.g. '1. Zdravstvene ustanove primarne zdravstvene zaštite' and 'DOM ZDRAVLJA' above čl. 48, 'BOLNICA' above čl. 59) are `section`, joined by ' / ' where two stand above one article, and carried to the following articles until the next title. The enacting clause and the signature are left out. 1/13 and 13/19 draw ž, Ž, č, Č and đ in some fonts as 'ţ', 'Ţ', 'ĉ', 'Ĉ', 'Ď'/'Ċ'; they are read as the letters printed.",
    "Paragraph structure of inserted text: where an amending provision replaces or inserts one paragraph ('stavak') with text printed on several lines, the lines stay one paragraph joined by line breaks: 1/13 čl. 1 (čl. 40 st. 2, two lead-ins for the institutions of the Županija and of a municipality, each with dash items; replaced again by 13/19 čl. 11), 13/19 čl. 12 (čl. 48 'novi stavci 5,6,7 i 8', printed '5. Centar za mentalno zdravlje …', '6. …', '7. …', '8. …', each followed by unnumbered sentences: st. 5 to 8), 13/19 čl. 13 (čl. 84 st. 2, two lines). 7/26 čl. 5 inserts čl. 23 st. 3 and 4, printed '3. …' and '4. …', as paragraphs 3 and 4 with their printed numbers. Line breaks inside a sentence (13/19 čl. 1, čl. 4, čl. 12; 1/13 čl. 6; 7/26 čl. 7, čl. 25) are rejoined.",
    "Readings of the amending provisions: 13/19 čl. 5 numbers the new articles 'Članak 14 a.' … '14 d.' (ids čl. 14a-14d); the quotation marks it prints inside them are left out, as are 7/26's around čl. 108a. 13/19 čl. 7 changes the full stop at the end of čl. 24 t. 17 to a semicolon and adds t. 18-27 ('25. osobno dostojanstvo:' printed with a colon). 13/19 čl. 18 deletes 'odnosno drugih zdravstvenih djelatnika' in čl. 112 st. 1: removed with the comma before it; likewise 7/26 čl. 16 (', ali najviše za još jedno mandatno razdoblje', čl. 42 st. 2). Words 7/26 čl. 3, 6 and 11 delete ('zdravstva, rada i socijalne politike' after 'Ministarstvo') are removed with the space before them. 7/26 čl. 1 prints the inserted words as '„Ministarstvo zdravstva i socijalne politike Županije (u daljnjem tekstu: Ministarstvo“)': the parenthesis is kept closed. 7/26 čl. 4 adds words after 'specijalist pulmolog' in čl. 20 st. 2; a comma is set before them. 7/26 čl. 17 inserts 'Gradsko vijeće ili,' after 'odnosno' in čl. 44 st. 3, as printed. 7/26 čl. 18 adds 'grad' after 'Županija,' in čl. 55 st. 2, which reads 'Županija ili općina' (no comma): read as 'Županija, grad ili općina'. 7/26 čl. 20 adds 'fakultetu zdravstvenih studija,' after 'fakultetu' in čl. 73 (one occurrence, followed by a comma): 'farmaceutsko-biokemijskom fakultetu, fakultetu zdravstvenih studija, na višim …'. 7/26 čl. 22 adds words after 'zdravstveni inspektor' in čl. 104 st. 2, where the words occur twice: inserted after the first ('županijski zdravstveni inspektor'), before the parenthesis that defines the term; its new st. 3 to 5 are printed with the closing quotation mark after st. 3's sentence, st. 4 beginning 'Poslove iz stavka 1.'. 7/26 čl. 10 inserts čl. 34 st. 2 (no closing quotation mark printed); the former st. 2 becomes st. 3 by the insertion.",
    "Applied as printed, with consequences for later stages: 7/26 čl. 15 first replaces words in čl. 41 st. 2 and then replaces st. 2 and 3 by its two paragraphs. The 6/03 st. 4 ('Izuzetno, za vrijeme ratnog stanja … Vlada Županije, odnosno Općinsko vijeće') is not named and stays: čl. 41 now has two paragraphs on appointment in wartime (st. 3, the new one with 'Gradsko vijeće', and st. 4) and no paragraph on directors of the Županija's own institutions (6/03 st. 2, now the city and municipal one). 7/26 čl. 8 replaces čl. 32 (professional secrecy, which 1/13 čl. 6 had written into the new čl. 72a) with the patients' complaints committee. 13/19 čl. 19 deletes čl. 134 (entry '(brisano)'), 13/19 čl. 17 čl. 111 st. 3, 13/19 čl. 20 čl. 135 st. 1, 7/26 čl. 21 čl. 89 st. 2. 13/19 čl. 11 sets the board at '3 - 5 članova' with '1 - 3 (jedan do tri)' founder's members, replacing 1/13's five and three members.",
]

AMENDMENT_CHECK = (
    "Amendment check (2026-12-17, MH-159): the share holds the gazette from 1/96 to 14/26 (no issue after 14/26 on "
    "2026-12-17). The yearly 'Kronološki registar' of 1998-2009, 2015 and 2018-2025 list no law on health care or "
    "health institutions besides this law (2003) and its amending law of 2019; for the years without a register in the "
    "share (1996, 1997, 2010-2014, 2016, 2017, 2026) the text of every issue of Narodne novine was searched for law "
    "titles ('Zakon o …' with 'zdravstv', 'ljekarn', 'apotek', 'bolnic', 'lijekov', 'pacijent', 'zarazn', "
    "'medicin', 'lječilišt') and amending laws: none but 1/13 and 7/26. No correction (ispravak) and no decision of a "
    "constitutional court naming the act was found. Later issues cite it as '6/03, 1/13, 13/19, 7/26' (e.g. 13/26); "
    "the Government's work programme for 2026 (2/26) listed the amending law of 7/26 as planned. Decisions of the "
    "Constitutional Court of the Federation published only in Službene novine FBiH were not searched.")

WRONG_CODE_POINTS = str.maketrans({"ţ": "ž", "Ţ": "Ž", "ĉ": "č", "Ĉ": "Č", "Ď": "đ", "Ċ": "đ"})
PART = re.compile(r"^([IVX]+)\s+([A-ZČĆŽŠĐ][A-ZČĆŽŠĐ ,]+)$")
ARTICLE = re.compile(r"^Članak (\d+)\.$")


def fetch(offline: bool) -> dict[str, bytes]:
    raw_dir = OUT / "raw"
    raw_dir.mkdir(parents=True, exist_ok=True)
    files = {}
    share = None
    for number, issue in ISSUES.items():
        target = raw_dir / issue["path"].rsplit("/", 1)[1]
        if not target.exists():
            if offline:
                raise SystemExit(f"{target} missing (run without --offline)")
            if share is None:
                import proton_drive
                share = proton_drive.Share(SHARE)
            target.write_bytes(share.download(share.find(issue["path"].split("/"))))
        files[number] = target.read_bytes()
    return files


def title_like(text: str) -> bool:
    text = text.strip()
    return bool(PART.match(text)) or (len(text) < 120 and not text.endswith((".", ";", ",", ":")))


def base_articles(raw: bytes) -> list[dict]:
    """The 6/03 text of the law, from its title to its last article."""
    pairs = [(label, re.sub(r"\s+", " ", text).strip()) for label, text in doc_text.doc_paragraphs(raw, pairs=True)]
    start = next(i for i in range(len(pairs) - 1)
                 if pairs[i][1] == "ZAKON" and pairs[i + 1][1] == "o zdravstvenoj zaštiti")
    articles: list[dict] = []
    part = section = None
    pending: list[tuple[str, str]] | None = None  # lines after a blank line inside an article: titles or text

    def flush():
        for label, text in pending or []:
            add(label, text)

    def add(label, text):
        paragraphs = articles[-1]["paragraphs"]
        if label:
            if not paragraphs:
                raise ValueError(f"{articles[-1]['article']}: list item before any paragraph")
            paragraphs[-1] += "\n" + label + " " + text
        else:
            paragraphs.append(text)

    for label, text in pairs[start + 2:]:
        if not text:
            if articles:
                if pending and not all(title_like(lab + " " + tx) for lab, tx in pending):
                    flush()  # a blank line inside the article: what came before it is text
                    pending = []
                elif pending is None:
                    pending = []
            continue
        m = ARTICLE.match(text)
        if m:
            number = int(m.group(1))
            if number != len(articles) + 1:
                break  # the next act in the issue
            titles = [(lab + " " + tx).strip() for lab, tx in pending or []]
            if not all(title_like(x) for x in titles):
                flush()  # a blank line inside the article above, not titles
                titles = []
            for title in titles:
                pm = PART.match(title)
                if pm:
                    part, section = f"{pm.group(1)} {pm.group(2).strip()}", None
            rest = [x for x in titles if not PART.match(x)]
            if rest:
                section = " / ".join(rest)
            pending = None
            articles.append({"article": f"čl. {number}", **({"part": part} if part else {}),
                             **({"section": section} if section else {}), "paragraphs": []})
            continue
        if not articles:
            pm = PART.match(text)
            if not pm:
                raise ValueError(f"text before čl. 1: {text!r}")
            part = f"{pm.group(1)} {pm.group(2).strip()}"
            continue
        if pending is None and not label and re.search(r"[A-ZČĆŽŠĐ]", text) and text == text.upper():
            pending = []  # a title in capitals printed right under an article's text (above čl. 52, čl. 65)
        if pending is not None:
            pending.append((label, text))
            if articles[-1]["article"] == "čl. 136" and text.startswith("Ovaj Zakon stupa na snagu"):
                flush()
                pending = None
                break
            continue
        add(label, text)
        if articles[-1]["article"] == "čl. 136" and text.startswith("Ovaj Zakon stupa na snagu"):
            break
    else:
        flush()
    if len(articles) != 136:
        raise ValueError(f"{len(articles)} articles, expected 136")
    return articles


def check_lists(articles: list[dict]) -> list[str]:
    """Numbered list items of each paragraph must run 1, 2, 3, …"""
    problems = []
    for a in articles:
        for k, p in enumerate(a["paragraphs"], 1):
            numbers = [int(m.group(1)) for m in re.finditer(r"\n(\d+)\. ", p)]
            if numbers and numbers != list(range(1, len(numbers) + 1)):
                problems.append(f"{a['article']} st. {k}: items {numbers}")
    return problems


def gazette_text(raw: bytes) -> str:
    return " ".join(pdf_text.pdf_lines(raw)).translate(WRONG_CODE_POINTS)


def comparable(text: str) -> str:
    text = re.sub(r"[„“”\"«»]", "", text)
    text = text.replace("−", "-").replace("–", "-")
    return re.sub(r"\s+", "", text)


def inserted(old: str, new: str) -> str:
    """The part of `new` that is not `old`'s: the common start and end of the two cut off."""
    i = 0
    while i < min(len(old), len(new)) and old[i] == new[i]:
        i += 1
    j = 0
    while j < min(len(old), len(new)) - i and old[-1 - j] == new[-1 - j]:
        j += 1
    return new[i:len(new) - j]


def check_inserted(edits: list[dict], gazettes: dict[str, str]) -> list[str]:
    problems = []
    for edit in edits:
        issue = edit["by"].split()[0]
        if issue not in gazettes:
            continue
        texts = []
        if "unchecked" in edit:
            continue
        if "inserts" in edit:  # the words the amending article quotes, where the edit adds punctuation around them
            texts = edit["inserts"]
        elif edit["op"] == "replace":
            texts = [inserted(edit["old"], edit["new"])]
        elif edit["op"] in ("replace_paragraph", "insert_paragraph"):
            texts = [edit["text"]]
        elif edit["op"] == "replace_article":
            texts = edit["paragraphs"]
        elif edit["op"] == "insert_article":
            texts = edit["article"]["paragraphs"]
        haystack = gazettes[issue]
        for text in texts:
            for line in text.split("\n"):
                if line == "(brisano)" or len(comparable(line)) < 3:
                    continue
                if comparable(line) not in haystack:
                    problems.append(f"{edit['by']}: not in the gazette text: {line[:80]!r}")
    return problems


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    files = fetch(args.offline)
    articles = base_articles(files["6/03"])
    problems = check_lists(articles)
    edits = json.loads(EDITS.read_text(encoding="utf-8"))
    gazettes = {n: comparable(gazette_text(files[n])) for n in ("1/13", "13/19", "7/26")}
    problems += check_inserted(edits, gazettes)
    if problems:
        print("\n".join(problems), file=sys.stderr)
        return 1
    log = amend.apply(articles, edits)
    OUT.mkdir(parents=True, exist_ok=True)
    with open(OUT / "articles.jsonl", "w", encoding="utf-8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    meta_path = OUT / "meta.json"
    old = json.loads(meta_path.read_text(encoding="utf-8")) if meta_path.exists() else {}
    meta = {
        "title": "Zakon o zdravstvenoj zaštiti",
        "jurisdiction": "canton-posavski",
        "rank": "law",
        "gazette": "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26",
        "source_urls": [SHARE + " (" + ", ".join(i["path"] for i in ISSUES.values()) + ")"],
        "fetched_at": old.get("fetched_at") or datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": sum(1 for a in articles if re.fullmatch(r"čl\. \d+[a-z]?", a["article"])),
        "published": {"issue": "6/03", "date": ISSUES["6/03"]["date"],
                      "source": f"the issue's masthead ('{ISSUES['6/03']['masthead']}')"},
        "notes": NOTES + [AMENDMENT_CHECK],
    }
    if "repealed" in old:
        meta["repealed"] = old["repealed"]
    meta_path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{len(articles)} entries, {len(edits)} edits applied; {len(log)} log lines")
    return 0


if __name__ == "__main__":
    sys.exit(main())
