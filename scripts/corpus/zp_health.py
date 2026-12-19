#!/usr/bin/env python3
"""Ingests the health care law of Županija Posavska (Posavski kanton) and its implementing bylaws from Narodne novine
Županije Posavske (roadmap phase 5; MH-159, MH-522).

  python3 scripts/corpus/zp_health.py [--offline] [--only SLUG]

The canton's one law in the field of health care (corpus/sources/canton-posavski.md, "Posavski kanton: health care laws"):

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

The bylaws (MH-522; corpus/sources/canton-posavski.md, "Posavski kanton: health care laws") are the acts of the cantonal minister of
health adopted under the law and still in force, found by searching the text of every issue from 6/03 to 14/26 (BYLAWS
below). Each is cut from its issue: from the act's title to the signature block ('Bosna i Hercegovina Federacija
Bosne i Hercegovine'); the PDFs are read as the USK recipes read theirs (usk_education.joined_lines: glyphs filled in
white left out, lines joined by the layout, a hyphen at a line end kept and listed), the .doc of 2004 by
doc_text.doc_paragraphs. Lines the layout step left apart are joined where the next line begins in lower case (and is
no list item) and where a bylaw lists the line's start under "continues" (each read on the page); each join is
written into the act's notes. Articles are "Članak N." (9/13: "Članak N" without the full stop), points of a decision
"I." (ids čl. I …); titles of the act's divisions ("I. TEMELJNE ODREDBE") are `part`, a parenthesised title under the
article's number (or at the start of its first line) is `heading`. Paragraphs numbered "(1)" are paragraphs, and so
is, where an article numbers none, each line that is not a list item ("a)", "1.", dashes).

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


def build_law(args) -> int:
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


# ---------------------------------------------------------------------------------------------------------------
# Implementing bylaws (MH-522)

SIGNATURE_BLOCK = ("Bosna i Hercegovina Federacija Bosne i Hercegovine", "Bosna i Hercegovina")
PDF_TRANSLATE = ("ţŢĉĈĊĎ\uf02d", "žŽčČđđ-")
BYLAW_ARTICLE = re.compile(r"^Članak (\d+)\.?$")
POINT = re.compile(r"^([IVX]+)\.$")
DIVISION = re.compile(r"^([IVX]+)\.\s?([A-ZČĆŽŠĐ][A-ZČĆŽŠĐ ,]+)$")
CAPS = re.compile(r"^[A-ZČĆŽŠĐ][A-ZČĆŽŠĐ ,]+$")
HEADING = re.compile(r"^\(([^()]*[^\W\d_][^()]*)\)$")
INLINE_HEADING = re.compile(r"^(\([^()]*[^\W\d_][^()]*\))\s+(\S.*)$")
NUMBERED = re.compile(r"^\((\d+)\)\s")
BYLAW_ITEM = re.compile(r"^([a-z]\)|\d+\.|[−–•-])\s")

AMENDMENT_SEARCH = (
    "Amendment check (2026-12-17, MH-522): the text of every issue of Narodne novine Županije Posavske from 6/03 to 14/26 "
    "(the share's last issue on 2026-12-17; the Word files of 2003-2009 and the PDFs from 2010, each with a text layer) "
    "was searched for the act's title words and for acts adopted under the Zakon o zdravstvenoj zaštiti; ")
COURT = (" No correction (ispravak) and no decision of a constitutional court naming the act was found; decisions published "
         "only in Službene novine FBiH were not searched.")
SHARE_NOTE = (
    "Source: the gazette archive the Government of the Županija links on its site (www.zupanijaposavska.ba, 'Narodne "
    "Novine'), a public Proton Drive share read by scripts/corpus/proton_drive.py; file '{path}'.")
PDF_NOTE = (
    "Text as extracted: the issue's text layer (usk_education.joined_lines; running headers and page numbers dropped); "
    "the enacting clause above the title and the signature below the last article are left out, and so are the "
    "annexes unless an entry below says otherwise.")

BYLAWS = {
    "pravilnik-o-pripravnickom-stazu-i-strucnom-ispitu-zdravstvenih-djelatnika-vise-i-srednje-strucne-spreme": {
        "title": "Pravilnik o pripravničkom stažu i stručnom ispitu zdravstvenih djelatnika više i srednje stručne spreme",
        "issue": {"number": "3/25", "path": "2025/Narodne novine ŽP br. 3.pdf", "date": "2025-03-21",
                  "masthead": "Orašje, 21. ožujka 2025. godine"},
        "kind": "PRAVILNIK",
        "start": "o pripravničkom stažu i Stručnom ispitu",
        "continues": ["(2) ovog članka, na zahtjev"],
        "notes": [
            "Original text: Narodne novine Županije Posavske 3/25 (issue of 21 March 2025), adopted by the cantonal "
            "Minister of Health and Social Policy (Ministar zdravstva i socijalne politike, Damir Živković) 'Na temelju "
            "članka 80., članka 126. točke 1., 2.,3. Zakona o zdravstvenoj zaštiti (\"Narodne novine Županije Posavske\" "
            "broj: 6/03,1/13,13/19)'; signed Broj: 07-02-113-2/25, Orašje, 19.3.2025; in force on adoption (čl. 29: "
            "'stupa na snagu danom donošenja'). The title is printed 'o pripravničkom stažu i Stručnom ispitu …' (capital "
            "S). Čl. 28 repeals the Pravilnik o vježbeničkom stažu i stručnom ispitu zdravstvenih djelatnika (4/04, 9/13, "
            "1/14) from its entry into force. No amending act to 14/26.",
            "Annexes not ingested: Prilog 1 (the plan and programme of the internship of health workers of secondary "
            "education, about 550 printed lines: a general part of 7 weeks and special parts for eleven profiles), "
            "Prilog 2 (the internship booklet), Prilog 3 (the application form), Prilog 4 (the record of the exam), "
            "Prilog 5 (the certificate of the passed exam), Prilog 6 (the register form) and Prilog 7 (the licence for "
            "independent work, issued by the chamber; its enacting line cites the rulebook as '»Narodne novine Županije "
            "Posavske«, broj:___________'). Norms on čl. 3, 9, 11, 17, 21-23 say so.",
            "Printed as in the gazette (not corrected): 'uvjete što ih moraju ispunjavati' (čl. 1), 'može ga se uputit' "
            "and the reference to 'uvjete propisane u članku 4.' (čl. 7 st. 2; the institutions' conditions are in "
            "čl. 5), 'organizacione jedinice' (čl. 9 st. 6), 'troškovi ponovnog izlazka' (čl. 13 st. 2), 'presjednik' "
            "(čl. 17 st. 3), 'ovim Ppravilnikom' (čl. 18 st. 4), 'sa:“položio stručni ispit“ ili :“ nije položio' "
            "(čl. 19 st. 1), 'prestaje da važiti' (čl. 28), the space before the closing parenthesis of the headings of "
            "čl. 5 and 14 and after the opening one of čl. 27. The division title printed 'IV.SADRŽAJ …' is written "
            "'IV. SADRŽAJ …'.",
            SHARE_NOTE.format(path="2025/Narodne novine ŽP br. 3.pdf"),
            PDF_NOTE,
            AMENDMENT_SEARCH + "no amending act, the act is cited only in its own annex (Prilog 7) and in the "
            "Kronološki registar 2025." + COURT,
        ],
    },
    "pravilnik-o-uvjetima-i-nacinu-priznavanja-vjezbenickog-staza-i-strucnog-ispita-zdravstvenih-djelatnika-sa-zavrsenom-visom-i-srednjom-strucnom-spremom-koji-je-obavljen-i-polozen-u-inozemstvu": {
        "title": "Pravilnik o uvjetima i načinu priznavanja vježbeničkog staža i stručnog ispita zdravstvenih djelatnika sa "
                 "završenom višom i srednjom stručnom spremom koji je obavljen i položen u inozemstvu",
        "issue": {"number": "9/13", "path": "2010-2019/2013/Narodne Novine NN Broj 9-13.pdf", "date": "2013-11-20",
                  "masthead": "Orašje, 20. studeni 2013. godine"},
        "kind": "PRAVILNIK",
        "start": "o uvjetima i načinu priznavanja vježbeničkog",
        "continues": ["Federacija BiH).", "Ministarstvu zdravstva, rada i socijalne politike Županije Posavske (u daljnjem",
                      "Ukoliko viša, odnosno srednja", "3. ovog Pravilnika, odnosno"],
        "notes": [
            "Original text: Narodne novine Županije Posavske 9/13 (issue of 20 November 2013), adopted by the cantonal "
            "Minister of Health, Labour and Social Policy (Ministar zdravstva, rada i socijalne politike, Blaž Župarić) "
            "'Na temelju članka 77a. Zakona o zdravstvenoj zaštiti („Narodne novine Županije Posavske\", broj: 06/03 i "
            "1/13)' (čl. 77a st. 5, inserted by 1/13); signed Broj: 07-37-386/13, Orašje, 19.09.2013; in force on the "
            "eighth day after publication (čl. 12). No amending act to 14/26.",
            "Paragraphs: the rulebook numbers no paragraph and cites them by position ('iz stava 1. ovog članka'); each "
            "printed paragraph (a line ending short of the column's edge, the next line starting a new sentence) is a "
            "paragraph. Čl. 5 st. 2 lists its documents '1.' to '4.'; the sentence 'Ukoliko viša, odnosno srednja škola "
            "…', printed indented under item 1, stays in item 1.",
            "Later law: čl. 4 and čl. 11 refer to the Pravilnik o vježbeničkom stažu i stručnom ispitu zdravstvenih "
            "djelatnika (4/04), which the Pravilnik o pripravničkom stažu i stručnom ispitu zdravstvenih djelatnika više "
            "i srednje stručne spreme (3/25) repealed from 19.3.2025 (its čl. 28); 3/25 does not name this rulebook, and "
            "its own čl. 25 deals with an internship done in BiH outside the Županija. Kept as printed.",
            "Printed as in the gazette's text layer (not corrected): 'koji gaje donio' (čl. 5 st. 2 tač. 2, for 'ga je'), "
            "'vježbeničkog staža,odnosno' (čl. 10), 'Zahtjevi podnijeti' (čl. 10), 'iz člana 4. Pravilnika' (čl. 7) and "
            "'stava'/'stavka', 'člana'/'članka' mixed as printed. The issue's fonts draw ž, Ž, č, Č and đ as 'ţ', 'Ţ', "
            "'ĉ', 'Ĉ', 'Ċ' (read as the letters printed).",
            SHARE_NOTE.format(path="2010-2019/2013/Narodne Novine NN Broj 9-13.pdf"),
            PDF_NOTE,
            AMENDMENT_SEARCH + "no amending act; no later issue names it (its title words occur elsewhere only in "
            "the power the amending law 1/13 wrote into čl. 77a st. 5 of the law)." + COURT,
        ],
    },
    "pravilnik-o-uvjetima-rada-zdravstvenih-djelatnika-u-javnim-zdravstvenim-ustanovama-izvan-punog-radnog-vremena": {
        "title": "Pravilnik o uvjetima rada zdravstvenih djelatnika u javnim zdravstvenim ustanovama izvan punog radnog "
                 "vremena",
        "issue": {"number": "7/04", "path": "2000-2009/2004/Broj 7-04.doc", "date": "2004-11-19",
                  "masthead": "Orašje, 19. studeni 2004. godine"},
        "doc": True,
        "kind": "PRAVILNIK",
        "start": "o uvjetima rada zdravstvenih djelatnika u javnim",
        "titles": ["PRIJELAZNE I ZAVRŠNE ODREDBE"],
        "continues": [],
        "notes": [
            "Original text: Narodne novine Županije Posavske 7/04 (issue of 19 November 2004), adopted by the cantonal "
            "Minister of Health, Labour and Social Policy (Blaž Župarić) 'Na temelju članka 126. stavak 4. Zakona o "
            "zdravstvenoj zaštiti (\"Narodne novine Županije Posavske\", broj: 6/03) i članka 51. i 53. Zakona o upravi "
            "u Županiji Posavskoj (\"Narodne novine Županije Posavske\", broj: 5/98)' (the law's čl. 126 lists the power "
            "as item 4 of its first paragraph, with čl. 70 st. 3); signed Broj: 07-37-892/04, Orašje, 22.10.2004; in "
            "force on the eighth day after publication (čl. 14). Čl. 13 repeals all earlier regulations of the Županija "
            "on work outside full working hours. No amending act to 14/26.",
            "Text of 7/04 as read from the issue's Word 97 file (scripts/corpus/doc_text.py doc_paragraphs): the dashes "
            "of čl. 2, 4 and 5 are typed in the text; the items '1.' to '4.' of čl. 8 st. 1 are Word's automatic "
            "numbering, written out. The title 'PRIJELAZNE I ZAVRŠNE ODREDBE' above čl. 12 is the `part` of čl. 12-14.",
            "Printed as in the gazette (not corrected): 'stavka 1., točke 1.' in čl. 2 st. 2 (st. 1 lists its two "
            "cases with dashes), 'iz stavka 1., a iznimno iz stavka 2. članka 2.' (čl. 4), 'specijalističko- "
            "konzultativnoj' (čl. 4), 'zdravstvenom djelatniku iz članka 1. ovog članka' (čl. 9 st. 3), 'medicinsko - "
            "tehničke' (čl. 4); double spaces of the Word file are reduced to one.",
            SHARE_NOTE.format(path="2000-2009/2004/Broj 7-04.doc"),
            "The enacting clause above the title and the signature below the last article are left out.",
            AMENDMENT_SEARCH + "no amending act and no later act naming it (the words 'izvan punog radnog vremena' "
            "occur after 7/04 only in a chamber's statute, 4/10). Whether čl. 70 st. 3 and čl. 126 st. 1 tač. 4 of the "
            "law, and so this rulebook, still apply beside the FBiH Zakon o zdravstvenoj zaštiti (46/10) was not "
            "assessed." + COURT,
        ],
    },
    "naputak-o-radnom-vremenu-u-zdravstvenim-ustanovama-zupanije-posavske": {
        "title": "Naputak o radnom vremenu u zdravstvenim ustanovama Županije Posavske",
        "issue": {"number": "11/25", "path": "2025/Narodne novine ŽP br. 11.pdf", "date": "2025-09-05",
                  "masthead": "Orašje, 5. rujna 2025. godine"},
        "kind": "NAPUTAK",
        "start": "o radnom vremenu u zdravstvenim ustanovama",
        "continues": ["Županije Posavske (u daljnjem tekstu: Zavod)"],
        "notes": [
            "Original text: Narodne novine Županije Posavske 11/25 (issue of 5 September 2025), adopted by the cantonal "
            "Minister of Health and Social Policy (Damir Živković) 'Na temelju članka 68. stavak 9. Zakona o "
            "zdravstvenoj zaštiti („Narodne novine Županije Posavske“, broj: 6/03, 1/13, 13/19)'; signed Broj: "
            "07-33-406/25, Orašje, 6. 8. 2025; in force on adoption (čl. 17: 'stupa na snagu danom donošenja'), i.e. "
            "before its publication. Čl. 16 repeals the Naputak o radnom vremenu u zdravstvenim ustanovama Županije "
            "Posavske (7/04), adopted under čl. 68 st. 9 and čl. 127 of the law. No amending act to 14/26.",
            "Paragraphs numbered '(1)' are paragraphs; čl. 2, 4, 6, 7, 9, 16 and 17 number none (one paragraph each, "
            "the dash items of čl. 2 and 6 in it). Dashes are printed '−' (U+2212) and kept.",
            "Printed as in the gazette (not corrected): 'važećem Federalnom Zakonu o radu' (čl. 3, 10), 'Zakonu' as the "
            "short name (čl. 1 st. 2: 'u daljnjem tekstu: Zakonu'), 'odluci ravnatelja' (čl. 8), 'specijalističko – "
            "konzilijarnoj' (čl. 2), and the quotation marks ''Narodnim novinama …'' (čl. 17).",
            SHARE_NOTE.format(path="2025/Narodne novine ŽP br. 11.pdf"),
            PDF_NOTE,
            AMENDMENT_SEARCH + "no amending act; no later issue names it." + COURT,
        ],
    },
    "odluka-o-utvrdivanju-visine-naknade-upravnih-vijeca-zdravstvenih-ustanova-u-zupaniji-posavskoj": {
        "title": "Odluka o utvrđivanju visine naknade upravnih vijeća zdravstvenih ustanova u Županiji Posavskoj",
        "issue": {"number": "4/23", "path": "2023/Narodne novine ŽP br. 4_.pdf", "date": "2023-03-31",
                  "masthead": "Orašje, 31. ožujka 2023. godine"},
        "kind": "ODLUKU",
        "start": "o utvrđivanju visine naknade upravnih vijeća",
        "points": True,
        "continues": [],
        "notes": [
            "Original text: Narodne novine Županije Posavske 4/23 (issue of 31 March 2023), adopted by the cantonal "
            "Minister of Health and Social Policy (Damir Živković) 'Na temelju članka 40. stavak 4. Zakona o "
            "zdravstvenoj zaštiti (\"Narodne novine Županije Posavske\", broj:6/03,1/13,13/19)'; signed Broj: "
            "07-02-142-2/23, Orašje, 20.03.2023; in force on adoption and applied from 1.4.2023 (point IV). Point III "
            "repeals the Odluka o utvrđivanju visine mjesečne naknade za rad predsjednika i članova Upravnih vijeća "
            "ustanova zdravstvene zaštite u Županiji Posavskoj (2/12). A general decision of the minister setting the "
            "board members' monthly fees of every health institution of the Županija under čl. 40 st. 4 of the law, "
            "ingested as a bylaw (MH-522). No amending act to 14/26.",
            "The decision's points 'I.' to 'IV.' are stored as čl. I to čl. IV (as the FBiH Odluka o osnovnom paketu). "
            "The dashes of point I are the Symbol font's private-use U+F02D, written '-'.",
            SHARE_NOTE.format(path="2023/Narodne novine ŽP br. 4_.pdf"),
            PDF_NOTE,
            AMENDMENT_SEARCH + "no amending act; the act is named only in the Kronološki registar 2023." + COURT,
        ],
    },
    "pravilnik-izgledu-sadrzaju-i-nacinu-vodenja-registra-zdravstvenih-ustanova-i-privatne-prakse-u-zdravstvu-na-podrucju-zupanije-posavske": {
        "title": "Pravilnik izgledu, sadržaju i načinu vođenja Registra zdravstvenih ustanova i privatne prakse u "
                 "zdravstvu na području Županije Posavske",
        "issue": {"number": "12/26", "path": "2026/Narodne novine ŽP br. 12.pdf", "date": "2026-10-30",
                  "masthead": "Orašje, 30. listopada 2026. godine"},
        "kind": "PRAVILNIK",
        "start": "izgledu, sadržaju i načinu vođenja Registra",
        "continues": [],
        "annex": {"start": "Prilog 1.", "end": "MINISTARSTVO POLJOPRIVREDE", "name": "Prilog 1"},
        "notes": [
            "Original text: Narodne novine Županije Posavske 12/26 (issue of 30 October 2026), adopted by the cantonal "
            "Minister of Health and Social Policy (Damir Živković) 'Na temelju članka 39.a. Zakona o zdravstvenoj zaštiti "
            "(\" Narodne novine Županije Posavske\" broj: 6/03, 1/13, 13/19, 7/26)' (čl. 39a st. 2, inserted by 7/26; "
            "7/26 čl. 28 gave the minister 90 days from its entry into force); signed Broj: 07-02-525-2/26, Orašje, "
            "14.10. 2026; in force on adoption (čl. 8). The title is printed without 'o' ('PRAVILNIK / izgledu, sadržaju "
            "i načinu vođenja Registra …'), and the slug follows it. No amending act to 14/26.",
            "Prilog 1 (the register's form, which čl. 2 makes part of the rulebook) is the entry 'Prilog 1': its heading "
            "is the form's title ('OBRAZAC REGISTRA ZDRAVSTVENIH USTANOVA I PRIVATNE PRAKSE U ZDRAVSTVU'); its first "
            "paragraph the ministry's name printed above it, its second the thirteen numbered fields, one per line, "
            "with the blanks ('____') as printed; the lines that are only blanks are left out.",
            SHARE_NOTE.format(path="2026/Narodne novine ŽP br. 12.pdf"),
            PDF_NOTE,
            AMENDMENT_SEARCH + "no amending act; 13/26 and 14/26 do not name it." + COURT,
        ],
    },
}


def bylaw_fetch(slug: str, spec: dict, offline: bool) -> bytes:
    path = spec["issue"]["path"]
    target = ROOT / "corpus" / "canton-posavski" / slug / "raw" / path.rsplit("/", 1)[1]
    if not target.exists():
        if offline:
            raise SystemExit(f"{target} missing (run without --offline)")
        import proton_drive
        share = proton_drive.Share(SHARE)
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(share.download(share.find(path.split("/"))))
    return target.read_bytes()


def bylaw_lines(raw: bytes, spec: dict) -> tuple[list[str], list[str], dict]:
    """The act's lines from its title (the line under the word PRAVILNIK / NAPUTAK / ODLUKU) to the signature block,
    the hyphenated words kept at line ends, and the characters translated (counts)."""
    if spec.get("doc"):
        lines = [re.sub(r"\s+", " ", (label + " " + text) if label else text).strip()
                 for label, text in doc_text.doc_paragraphs(raw, pairs=True)]
        lines = [line for line in lines if line]
        hyphens: list[tuple[str, str]] = []
        counts: dict = {}
    else:
        import usk_education
        plain = usk_education.joined_lines(raw)[0]
        lines, hyphens = usk_education.joined_lines(raw, PDF_TRANSLATE)
        counts = {c: sum(line.count(c) for line in plain) for c in PDF_TRANSLATE[0]}
        lines = [re.sub(r"\s+", " ", line).strip() for line in lines]
    start = next(i for i in range(1, len(lines)) if lines[i - 1] == spec["kind"] and lines[i].startswith(spec["start"]))
    end = next(i for i in range(start, len(lines)) if lines[i].startswith(SIGNATURE_BLOCK))
    act = lines[start + 1:end]
    text = "\n".join(act)
    kept = sorted({f"{a}-{b}" for a, b in hyphens if f"{a}-{b}" in text})
    annex = []
    if spec.get("annex"):
        first = next(i for i in range(end, len(lines)) if lines[i] == spec["annex"]["start"])
        last = next(i for i in range(first, len(lines)) if lines[i].startswith(spec["annex"]["end"]))
        annex = lines[first:last]
    return act, kept, {"counts": {c: n for c, n in counts.items() if n}, "annex": annex}


def bylaw_rejoin(lines: list[str], continues: list[str]) -> tuple[list[str], list[str]]:
    """Joins a line to the one before where it begins in lower case (and is no list item) or with one of `continues`;
    each of `continues` must be used once. Returns the lines and the joins made."""
    out: list[str] = []
    joins: list[str] = []
    unused = list(continues)
    for line in lines:
        hit = next((c for c in unused if line.startswith(c)), None)
        if out and (hit or (line[:1].islower() and not BYLAW_ITEM.match(line))):
            if hit:
                unused.remove(hit)
            joins.append(f"'{out[-1][-30:]}' / '{line[:30]}'")
            out[-1] = out[-1] + " " + line
        else:
            out.append(line)
    if unused:
        raise SystemExit(f"continues not found: {unused}")
    return out, joins


def bylaw_articles(lines: list[str], points: bool = False, titles: tuple[str, ...] = ()) -> list[dict]:
    articles: list[dict] = []
    part = None
    pending_part: list[str] | None = None
    header = POINT if points else BYLAW_ARTICLE
    for line in lines:
        m = header.match(line)
        if m:
            if pending_part:
                part = " ".join(pending_part)
                pending_part = None
            expected = len(articles) + 1
            number = m.group(1)
            if not points and int(number) != expected:
                raise SystemExit(f"article {number} after {expected - 1}")
            articles.append({"article": f"čl. {number}", **({"part": part} if part else {}), "paragraphs": []})
            continue
        d = DIVISION.match(line)
        if d and not points:
            pending_part = [f"{d.group(1)}. {d.group(2).strip()}"]
            continue
        if line in titles:
            pending_part = [line]
            continue
        if pending_part is not None and CAPS.match(line):
            pending_part.append(line)
            continue
        if not articles:
            raise SystemExit(f"text before the first article: {line!r}")
        a = articles[-1]
        if not a["paragraphs"] and "heading" not in a:
            h = HEADING.match(line)
            if h:
                a["heading"] = line
                continue
            h = INLINE_HEADING.match(line)
            if h and not NUMBERED.match(line):
                a["heading"] = h.group(1)
                line = h.group(2)
        if a["paragraphs"] and BYLAW_ITEM.match(line):
            a["paragraphs"][-1] += "\n" + line
        else:
            a["paragraphs"].append(line)
    for a in articles:
        if "heading" in a:   # put heading before paragraphs, as the other recipes write it
            a["paragraphs"] = a.pop("paragraphs")
        numbers = [int(NUMBERED.match(p).group(1)) for p in a["paragraphs"] if NUMBERED.match(p)]
        if numbers and numbers != list(range(1, len(a["paragraphs"]) + 1)):
            raise SystemExit(f"{a['article']}: paragraphs numbered {numbers} of {len(a['paragraphs'])}")
    return articles


def annex_entry(name: str, lines: list[str]) -> dict:
    """The register's form (12/26 Prilog 1): 'Prilog 1.', the ministry's name, the title in capitals (two lines), then
    the numbered fields, one per line; lines that are only blanks are left out."""
    body = lines[1:]
    title = []
    k = 1
    while CAPS.match(body[k]):
        title.append(body[k])
        k += 1
    fields = [line for line in body[k:] if line.strip("_ ")]
    return {"article": name, "heading": " ".join(title), "paragraphs": [body[0], "\n".join(fields)]}


def build_bylaw(slug: str, offline: bool) -> int:
    spec = BYLAWS[slug]
    out = ROOT / "corpus" / "canton-posavski" / slug
    raw = bylaw_fetch(slug, spec, offline)
    lines, kept, extra = bylaw_lines(raw, spec)
    lines, joins = bylaw_rejoin(lines, spec.get("continues", []))
    articles = bylaw_articles(lines, spec.get("points", False), tuple(spec.get("titles", ())))
    if extra["annex"]:
        articles.append(annex_entry(spec["annex"]["name"], extra["annex"]))
    with open(out / "articles.jsonl", "w", encoding="utf-8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    meta_path = out / "meta.json"
    old = json.loads(meta_path.read_text(encoding="utf-8")) if meta_path.exists() else {}
    issue = spec["issue"]
    reading = ["Lines joined where the layout step left a paragraph apart (" + str(len(joins)) + "): "
               + ("; ".join(joins) if joins else "none") + "."]
    if kept:
        reading.append("Hyphens at line ends kept as the compound's (the line ends in the first part of a compound): "
                       + ", ".join(kept) + ".")
    if extra["counts"]:
        reading.append("Characters the issue's fonts map to wrong code points, corrected: "
                       + ", ".join(f"'{c}' {n}×" for c, n in extra["counts"].items()) + ".")
    meta = {
        "title": spec["title"],
        "jurisdiction": "canton-posavski",
        "rank": "bylaw",
        "gazette": f"Narodne novine Županije Posavske {issue['number']}",
        "source_urls": [f"{SHARE} ({issue['path']})"],
        "fetched_at": old.get("fetched_at") or datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": sum(1 for a in articles if re.fullmatch(r"čl\. (\d+[a-z]?|[IVX]+)", a["article"])),
        "published": {"issue": issue["number"], "date": issue["date"],
                      "source": f"the issue's masthead ('{issue['masthead']}')"},
        "notes": spec.get("notes", []) + reading,
    }
    meta_path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{slug}: {len(articles)} entries, {len(joins)} joins")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", help="build only this act (its slug)")
    args = parser.parse_args()
    slugs = [SLUG] + list(BYLAWS)
    if args.only:
        if args.only not in slugs:
            raise SystemExit(f"unknown slug {args.only}; one of {slugs}")
        slugs = [args.only]
    status = 0
    for slug in slugs:
        status |= build_law(args) if slug == SLUG else build_bylaw(slug, args.offline)
    return status


if __name__ == "__main__":
    sys.exit(main())
