#!/usr/bin/env python3
"""Builds the Izborni zakon Bosne i Hercegovine (MH-243) from the Parliamentary Assembly's consolidated text.

  python3 scripts/corpus/election_law.py [--offline]

The Election Law numbers its articles per chapter ("Član 1.5", "Član 3.18", "Član 9.12a"), and is cited
that way ("član 1.5 stav (2)"). fetch_act.py's splitter reads only plain numbers ("Član 12a."), so this
recipe:
  1. downloads the "Tehnički prečišćeni tekst (maj 2024.)" PDF from parlament.ba (lawId=1214) into the act's
     raw/ folder (--offline reads it from there) and extracts its lines with pdf_text.py, keeping the dotted
     article headings apart;
  2. corrects the extraction and the source's slips, each written to meta.json notes (CORRECTIONS): a heading
     printed twice, "(l)" for "(1)", headings with a stray dot or space ("Član 1.2.b", "Član 17. 1"), a letter
     "l" for the digit 1 ("Član 7.la") and suffix letters in Cyrillic or capitals ("1.8а", "10.8A");
  3. takes the chapter and sub-chapter titles ("Potpoglavlje A") out as each article's part, encodes each heading "Član C.N[x]" as "Član C*1000+N[x]." so that fetch_act.split_articles splits the act
     (parts from the "POGLAVLJE" titles, paragraphs, list items), then decodes the ids back to "čl. C.N[x]";
  4. checks that article numbers grow within each chapter and lists the gaps (articles the amendments repealed
     and the consolidation leaves out, e.g. čl. 4.8);
  5. writes corpus/state/izborni-zakon-bosne-i-hercegovine/{meta.json,articles.jsonl}.

Ids keep the act's own numbers: "čl. 1.5", "čl. 1.2b", "čl. 20.9a"; norms ids are "#cl-1.5-6" (corpus/README.md).
"""
import argparse
import contextlib
import io
import datetime as dt
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import amend  # noqa: E402
import pdf_text  # noqa: E402
from fetch_act import ROOT, count_articles, download, split_articles  # noqa: E402

TITLE = "Izborni zakon Bosne i Hercegovine"
FOLDER = ROOT / "corpus" / "state" / "izborni-zakon-bosne-i-hercegovine"
URL = "https://www.parlament.ba/law/DownloadDocument?lawDocumentId=fdd4db2f-5eb7-4d48-8261-876caa441e63&langTag=bs"
EDITS = ROOT / "scripts" / "corpus" / "amendments" / "state-izborni-zakon-bosne-i-hercegovine.json"
# Gazette texts the voter provisions were checked against and taken from (the amendments file names each edit's act).
GAZETTE_SOURCES = [
    "https://www.izbori.ba/Documents/documents/ZAKONI/Sl_gl_BiH_23_01/IZ-Sl_gl_23-01-bos.pdf",
    "https://www.izbori.ba/Documents/documents/ZAKONI/Sl_gl_BiH_24_06/IZ-Sl_gl_24-06-bos.pdf",
    "https://www.izbori.ba/Documents/documents/ZAKONI/Sl_gl_BiH_33_08/IZ-Sl_gl_33-08-bos.pdf",
    "https://www.izbori.ba/Documents/documents/ZAKONI/Sl_gl_BiH_37_08/IZ-Sl_gl_37-08-bos.pdf",
    "https://www.sluzbenilist.ba/page/akt/kpKLdqR6Wm0=",
    "https://www.izbori.ba/Documents/documents/ZAKONI/Sl_gl_BiH_18_13/IZ-Sl_gl_18-13-bos.pdf",
    "https://www.izbori.ba/Documents/documents/ZAKONI/Sl_gl_BIH_07_14/IZ-Sl_gl_7-14-bos.pdf",
    "https://www.sluzbenilist.ba/page/akt/sC6t1HFl2Bg=",
]
RAW_NAME = "izborni-zakon-bih-tehnicki-preciscen-tekst-maj-2024.pdf"
GAZETTE = ("Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, "
           "24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24")
# Article headings as printed: "Član 1.5", "Član 1.2.b", "Član 17. 1", "Član 3.18.", "Član 7.la", "Član 1.8а".
HEADING = re.compile(r"^Član\s+(\d+)\s*\.\s*(\d+|l)\s*\.?\s*([a-zA-Zа-яА-Я]?)\s*\.?$")
CYRILLIC_LOOKALIKE = str.maketrans("асеоА", "aceoa")
ENCODED = re.compile(r"^čl\. (\d+)(\d{3})([a-z]?)$")


def heading_id(line: str) -> str | None:
    """'1.5', '1.2b', '7.1a', '10.8a' for a heading line, or None."""
    m = HEADING.match(line)
    if not m:
        return None
    chapter, number, suffix = m.groups()
    if number == "l":
        return None
    suffix = suffix.translate(CYRILLIC_LOOKALIKE).lower()
    return f"{chapter}.{number}{suffix}"


def correct(lines: list[str]) -> tuple[list[str], list[str]]:
    """The source's slips and extraction artefacts, corrected and reported (meta.json notes)."""
    notes = []
    # "Član 7.la": a letter l for the digit 1 (the article between 7.1 and 7.1b).
    hits = [i for i, line in enumerate(lines) if line == "Član 7.la"]
    if len(hits) != 1:
        raise SystemExit(f"expected one heading 'Član 7.la', found {len(hits)}")
    lines[hits[0]] = "Član 7.1a"
    notes.append("Heading 'Član 7.la' (a letter l for the digit 1, between čl. 7.1 and 7.1b) read as čl. 7.1a.")
    # "Član 1.14" printed twice: once over st. (1), again over st. (2) and (3).
    hits = [i for i, line in enumerate(lines) if line == "Član 1.14"]
    if len(hits) != 2 or not lines[hits[1] + 1].startswith("(2) "):
        raise SystemExit("expected the heading 'Član 1.14' twice, the second over '(2) …'")
    del lines[hits[1]]
    notes.append("The heading 'Član 1.14' is printed twice, once over st. (1) and again over st. (2) and (3); the "
                 "second is dropped, so čl. 1.14 has three paragraphs.")
    # "(l)" for "(1)" at the start of čl. 3.1.
    hits = [i for i, line in enumerate(lines) if line.startswith("(l) ")]
    if len(hits) != 1 or not lines[hits[0] - 1] == "Član 3.1":
        raise SystemExit("expected one paragraph starting '(l) ', in čl. 3.1")
    lines[hits[0]] = "(1) " + lines[hits[0]][4:]
    notes.append("čl. 3.1: the paragraph number '(l)' (a letter l) read as '(1)'.")
    # A cross-reference broken after "stavom" ("u skladu s članom 5.13, stavom" / "(2) i (3);"): pdf_text.py
    # joins lines ending in "stav", "stava", "stavu", not "stavom", so the rest looked like a new paragraph.
    joined = []
    for i in range(len(lines) - 1, 0, -1):
        if re.search(r"\bstavom$", lines[i - 1]) and re.match(r"^\(\d+\)", lines[i]):
            joined.append(f"'…{lines[i - 1][-25:]}' / '{lines[i][:20]}…'")
            lines[i - 1:i + 1] = [lines[i - 1] + " " + lines[i]]
    if joined:
        notes.append("Lines broken inside a cross-reference ending in 'stavom' rejoined: " + "; ".join(reversed(joined)) + ".")
    notes.append("čl. 10.11 numbers its paragraphs (1), (2), (3), (2) as published; the second '(2)' (the division of "
                 "each constituent people's population by 1, 3, 5, 7 …) is kept so.")
    # pdf_text.py undoes hyphenation at line ends, which also takes the hyphen out of a compound broken there.
    count = sum(line.count("diplomatskokonzular") for line in lines)
    if count:
        lines = [line.replace("diplomatskokonzular", "diplomatsko-konzular") for line in lines]
        notes.append(f"'diplomatskokonzular…' ({count}×: a compound broken at its hyphen at a line end, which the "
                     "extraction joined without it) written 'diplomatsko-konzular…', as elsewhere in the text.")
    # "Člаn 16.14а": Cyrillic look-alike letters inside the word "Član" hide a heading from HEADING, and the
    # article would run on as the last paragraph of the one before it (MH-246).
    hidden = []
    for i, line in enumerate(lines):
        if re.match(r"^Č\S{2}n\s+\d", line) and not HEADING.match(line) and HEADING.match(line.translate(CYRILLIC_LOOKALIKE)):
            hidden.append(f"'{line}'")
            lines[i] = line.translate(CYRILLIC_LOOKALIKE)
    if hidden:
        notes.append("Headings written with Cyrillic look-alike letters in the word 'Član' read as headings: "
                     + ", ".join(hidden) + " (čl. 16.14a, which 24/24 čl. 102 inserted).")
    odd = []
    for i, line in enumerate(lines):
        if HEADING.match(line):
            ident = heading_id(line)
            clean = f"Član {ident}"
            if line != clean:
                odd.append(f"'{line}' as čl. {ident}")
    if odd:
        notes.append("Headings written irregularly in the source are read by their number, suffix letters in Latin "
                     "lower case (some are Cyrillic look-alike letters or capitals): " + "; ".join(odd) + ".")
    notes.append("The text otherwise stays as published, including Cyrillic look-alike letters inside Latin words "
                 "('о', 'а', 'с', 'је', 'ВiН') in some passages; quotes in norms.jsonl copy them so.")
    return lines, notes


CHAPTER_TITLE = re.compile(r"^(POGLAVLJE|Potpoglavlje)\s+\S+")


def is_caps(line: str) -> bool:
    letters = [c for c in line if c.isalpha()]
    return len(letters) >= 3 and all(c.isupper() for c in letters)


def take_titles(lines: list[str]) -> tuple[list[str], list[str]]:
    """Takes the chapter titles ("POGLAVLJE 9" / "PARLAMENTARNA SKUPŠTINA …") and sub-chapter titles
    ("Potpoglavlje A" / "PREDSTAVNIČKI DOM …", which fetch_act.py does not know) out of the lines; returns the
    lines and, for each article heading in order, its part: "POGLAVLJE 9 - … / Potpoglavlje A - …"."""
    out, parts = [], []
    chapter = sub = ""
    i = 0
    while i < len(lines):
        line = lines[i]
        if CHAPTER_TITLE.match(line):
            words = [line]
            i += 1
            while i < len(lines) and is_caps(lines[i]) and not CHAPTER_TITLE.match(lines[i]) and not HEADING.match(lines[i]):
                words.append(lines[i])
                i += 1
            title = words[0] + (" - " + " ".join(words[1:]) if len(words) > 1 else "")
            if line.startswith("POGLAVLJE"):
                chapter, sub = title, ""
            else:
                sub = title
            continue
        if HEADING.match(line):
            parts.append(" / ".join(filter(None, [chapter, sub])))
        out.append(line)
        i += 1
    return out, parts


def encode(lines: list[str]) -> list[str]:
    out = []
    for line in lines:
        ident = heading_id(line) if HEADING.match(line) else None
        if ident:
            chapter, rest = ident.split(".")
            number, suffix = re.fullmatch(r"(\d+)([a-z]?)", rest).groups()
            if int(number) >= 1000:
                raise SystemExit(f"article number too large to encode: {line}")
            out.append(f"Član {int(chapter) * 1000 + int(number)}{suffix}.")
        elif line.startswith("Član ") and re.match(r"^Član\s+\d", line):
            raise SystemExit(f"unrecognised article heading: {line!r}")
        else:
            out.append(line)
    return out


def decode(articles: list[dict]) -> list[dict]:
    for a in articles:
        m = ENCODED.match(a["article"])
        if not m:
            raise SystemExit(f"unexpected article id {a['article']!r}")
        a["article"] = f"čl. {int(m.group(1))}.{int(m.group(2))}{m.group(3)}"
    return articles


def sequence(articles: list[dict]) -> list[str]:
    """Raises on numbers that go back or repeat within a chapter; returns the gaps."""
    gaps = []
    last: tuple[int, int, str] | None = None
    for a in articles:
        chapter, rest = a["article"].removeprefix("čl. ").split(".")
        number, suffix = re.fullmatch(r"(\d+)([a-z]?)", rest).groups()
        key = (int(chapter), int(number), suffix)
        if last and key <= last:
            raise SystemExit(f"{a['article']} does not follow čl. {last[0]}.{last[1]}{last[2]}")
        if last and key[0] == last[0] and not suffix and key[1] > last[1] + 1:
            gaps.append(f"čl. {chapter}.{last[1] + 1}" + (f"–{chapter}.{key[1] - 1}" if key[1] - 1 > last[1] + 1 else ""))
        if last and key[0] != last[0] and key[1] != 1:
            gaps.append(f"chapter {chapter} starts at {a['article']}")
        last = key
    return gaps


def build(offline: bool) -> int:
    raw_path = FOLDER / "raw" / RAW_NAME
    if offline:
        raw = raw_path.read_bytes()
    else:
        raw, _, _ = download(URL)
        raw_path.parent.mkdir(parents=True, exist_ok=True)
        raw_path.write_bytes(raw)
    lines = pdf_text.pdf_lines(raw, HEADING)
    lines = [re.sub(r"\s+", " ", line).strip() for line in lines if line.strip()]
    start = lines.index("POGLAVLJE 1")
    lines, notes = correct(lines[start:])
    lines, parts = take_titles(lines)
    with contextlib.redirect_stderr(io.StringIO()):   # its warnings about the encoded numbers' gaps
        articles = decode(split_articles(encode(lines), allow_irregular=True))
    if len(parts) != len(articles):
        raise SystemExit(f"{len(parts)} headings but {len(articles)} articles")
    for a, part in zip(articles, parts):
        a.pop("part", None)
        a.pop("section", None)
        rest = {k: a.pop(k) for k in list(a) if k != "article"}
        a.update({"part": part, **rest})
    gaps = sequence(articles)
    log = amend.apply(articles, json.loads(EDITS.read_text(encoding="utf8")))
    meta = {
        "title": TITLE,
        "jurisdiction": "state",
        "rank": "law",
        "gazette": GAZETTE,
        "source_urls": [URL] + GAZETTE_SOURCES,
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": True,
        "articles": count_articles(articles),
        "notes": NOTES + notes + ["Gazette wording put in (edits in " + EDITS.relative_to(ROOT).as_posix() + "): "
                                  + "; ".join(log) + ".", 
            "Article numbers not in the text (repealed by amendments and left out by the consolidation, or never "
            "used): " + "; ".join(gaps) + ".",
        ],
    }
    meta["norms_partial"] = NORMS_PARTIAL
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{FOLDER.relative_to(ROOT)}: {meta['articles']} articles")
    return 0


NORMS_PARTIAL = ("Norms extracted only for the provisions on who may vote and register, residence, voters abroad and "
                 "dual citizens (MH-243): čl. 1.1a tač. 9, 14, 15, 19, 20; čl. 1.4; čl. 1.5; čl. 3.2; čl. 3.9; čl. 3.15; "
                 "čl. 3.16 - the provisions also checked against the gazette texts (see notes).")
NOTES = [
    "Text: Parliamentary Assembly of BiH, 'Izborni zakon Bosne i Hercegovine - Tehnički prečišćeni tekst (maj "
    "2024.)', dated 23. 5. 2024 (parlament.ba, law/LawDetails?lawId=1214), Bosnian edition. Its first footnote lists "
    "the texts it consolidates: the law (Službeni glasnik BiH 23/01) and the amending acts 7/02, 9/02, 20/02, 25/02 "
    "(ispravka), 4/04, 20/04, 25/05, 52/05, 65/05 (ispravka), 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, "
    "7/14, 31/16, 41/20, the High Representative's decisions enacting amendments 38/22, 51/22, 67/22 and 24/24, and "
    "the correction of the 2024 decision (24/24). The footnote says the text is for internal use and that decisions "
    "may cite only the law, not the consolidated text: findings cite the gazette numbers. The Central Election "
    "Commission publishes the same technical consolidated text (izbori.ba, 'Tehnicki_precisceni_tekst_IZ_BiH_05_2024-"
    "bos.pdf', with a scanned CEC conclusion establishing it); split the same way it differs from the parlament.ba "
    "copy in five lines only (punctuation, 'predsjednikâ', and two words in čl. 2.13 and 3.14).",
    "WORDING NOT RELIABLE IN TEXT WRITTEN BY THE 2001-2006 ACTS. The consolidated text does not always reproduce "
    "the Bosnian edition of the gazette (other words, commas, whole sentences missing or added). Checked and put in "
    "gazette wording so far: the voter provisions (MH-243, below), everything the acts of 2016-2024 insert or "
    "replace and no later act changed again (MH-246, below), and the same for the acts of 2008-2014: 33/08, 37/08, "
    "32/10, 18/13 and 7/14 (MH-247, below; 32/07 only adopts 4/04 and has no text of its own). Text that the acts "
    "of 2001-2006 wrote (23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06) "
    "and no later act replaced is not checked yet (follow-up MH-248): before quoting such a provision in a finding, "
    "check it against the gazette text of the act that last amended it.",
    "Checked against the gazette texts of 2008-2014 (MH-247): 33/08 and 37/08 from the Central Election Commission's "
    "copies of the gazette pages (izbori.ba, Sl_gl_BiH_33_08, _37_08; old YU font, decoded with yu_font.py), 32/10 "
    "from sluzbenilist.ba (act page kpKLdqR6Wm0=), 18/13 and 7/14 from the CEC's copies (text layer). The 2008 pages "
    "print quoted paragraphs run together; they were split at 'glasi:'/'glase:' and at paragraph and list markers "
    "before gazette_diff.py compared every inserted line, and every inserted word ('iza riječi … dodaju se riječi "
    "…', '… zamjenjuju se riječima …') was looked up in the cited article, case included. A difference was left to "
    "the later act whenever a later act (to 24/24) cites the article and changed that passage again, or replaced "
    "the article (e.g. čl. 1.2a st. 6, 2.5, 2.19, 3.15, 5.2, 5.13, 5.32, 7.1, 15.8, 16.16, 19.8, 19.9). Put in "
    "gazette wording: 33/08 44 edits (čl. 1.3a, 2.9, 2.12, 3.5, 4.9, 4.10, 4.24, 5.28, 6.6, 6.9, 7.2, 9.7a, 9.12c, "
    "13.7, 13.12, 13.14, 14.2, 15.1a, 16.9, 17.4, 20.12b: mostly commas, 'registrirano'/'registrovano', "
    "'konstituisanja', 'kandidira', 'sponzorira', 'informiranja', 'subjekat', 'Prigovor ili žalbu koje', 'Pri "
    "raspodjeli', 'žrebanjem' as printed), 32/10 9 (čl. 2.6a, 2.15, 6.2, 7.2 st. 2 without the consolidator's 'BiH', "
    "and the sentence of 32/10 čl. 32 that the consolidated text leaves out of čl. 16.14 st. 3: 'Zabranjeno je "
    "vođenje izborne kampanje putem elektronskih i printanih medija koja je stereotipnog i uvredljivog sadržaja …'), "
    "7/14 4 (čl. 9.2a: 's teritorije', 'općina: Derventa', 'Brčko Distrikta'; tač. c and 'Stanari' as 31/16 wrote "
    "them), 37/08 1 (čl. 20.9 '2008. godine'). Rebuilt from the gazette texts where the paragraph was older: čl. 4.19 "
    "st. 3 (23/01 st. 4 with 18/13 čl. 3: 'spola', 'spolova', 'na kandidatskoj liste na sljedeći način: najmanje "
    "jedan (1) kandidat …' as printed; the consolidated text has 'pola', 'polova', 'slijedeći' and drops the "
    "numerals) and čl. 4.3 (23/01 with 20/04, 33/08 and 37/08: 'registrirana', 'registrirala'; 'koji nije stariji od "
    "60 dana' twice, because 33/08 and 37/08 each insert it). 31/16 čl. 23 writes the new references in čl. 4.23 st. "
    "2 and 3 'člana 4.21 stav (4) ovog zakona' (lower case; 2 edits). Kept as consolidated: paragraph and list labels "
    "(the 2008 pages print čl. 1.5 st. 2 and 3.12a without numbers, čl. 17.4 st. 1 tač. 2 as '2.'), čl. 1.1a item "
    "numbers, the conjunction 'i' at the end of čl. 3.10 st. 1 tač. j, the missing space in 33/08's 'imena,broj' "
    "(čl. 17.5 st. 5), and čl. 2.2 st. 5 'obuci iz stava (4)': 32/10 čl. 4 wrote 'stava (5)', and 24/24 čl. 12 "
    "deleted st. (4) without renumbering, so the reference and the paragraph numbers are the consolidator's. Not "
    "resolved (MH-248, with the older text): čl. 6.4 st. 1 (33/08 čl. 46 replaces 'iz člana 7.3 stav 1. tačka 7.' by "
    "words that begin '7.3 stav (1) …', so the literal result lacks 'iz'), čl. 2.4 'sedam (7) godina' (33/08 replaced "
    "'pet' in 'pet (5) godina'), and 'polu'/'spolu' in čl. 2.9 tač. 4.a.",
    "Checked against the gazette texts on sluzbenilist.ba (MH-246): the HR's decision of 2024 (Službeni glasnik BiH "
    "24/24, act page sC6t1HFl2Bg=) and its correction (24/24, L3WRNB2fZDw=), the decisions of 2022 (38/22 "
    "En7B5gztz5k76kjn45hpJiGE=, 51/22 QidjcTeQQMI=, 67/22 gKRLWorke1I=) and the laws 31/16 (b32vHuiDyTI=) and 41/20 "
    "(hPc1sEXgOf0=): every line of text they insert or replace was matched to the closest line of the articles and "
    "compared word by word (scripts/corpus/gazette_diff.py), and the words that instructions insert ('iza riječi … "
    "dodaju se riječi …') were looked up in the text. Lines a later act changed again were left to the later act. "
    "Differences put in gazette wording (edits in the amendments file, 'by' naming the act and its article): 24/24 "
    "97 edits, among them whole sentences (čl. 2.19 st. 3, 5.22 st. 2), other words ('javni poziv'/'javni konkurs' "
    "in čl. 2.5, 'ostvariti uvid'/'izvršiti uvid' and 'pisanoj formi'/'pisanom obliku' in 3.13, 'pravo glasa'/'pravo "
    "da glasaju' in 3.14, 'spolova'/'polova', 'utjecati'/'uticati', 'promatranja'/'posmatranja', 'prometu'/"
    "'transakcijama sa' in 15.1d, 'online'/'onlajn', 'provjera'/'potvrđivanje rezultata' in 5.32, 'kampanje za "
    "prijevremene izbore'/'preuranjene izborne kampanje' in 7.3 st. 3), a phrase printed twice in čl. 4.20, and "
    "words lost in the PDF's text layer in čl. 7.1c and 7.2a ('u tave izborne kampanje' for 'u periodu …', 'u tave "
    "vremenu' for 'u radnom vremenu', 'koju tave e osobe' for 'koju provode osobe', 'tave (1)' for 'stava (1)'); "
    "čl. 20.16b as the correction prints it; 31/16 23 edits (čl. 1.2, 2.2, 2.15, 4.4, 4.12, 4.16, 4.19, 4.21, 4.24 "
    "'pola'/'spola', 6.6, 13.5); 41/20 7 (čl. 19.2, 19.4); 51/22 5 (čl. 7.2a st. 1 and 3, 7.3 st. 1); 38/22 1 (čl. "
    "1.2a st. 8 'sprečava'); 67/22 1 (čl. 9.15 'kandidatâ'). Lines of the consolidated text that a sentence broke in "
    "two where the gazette prints one paragraph are joined (čl. 5.22 st. 2, 7.1, 15.1c st. 2).",
    "Kept as in the consolidated text although the gazette differs (MH-246): paragraph and list labels - 24/24 "
    "prints the replaced opening words of čl. 2.3 st. 1 and 15.7 st. 1 without '(1)', numbers čl. 1.1a tač. 32 and "
    "33 '(32)', '(33)' among items '31)', and čl. 15.1a st. 1 tač. 1 '1)' in a list numbered '2.', '3.'; it prints "
    "'(l)' for '(1)' in čl. 3.1 (as the consolidated PDF does, corrected above); 67/22 prints the new čl. 10.16 "
    "stav (3) as '(2)'. Quotation-mark style and Cyrillic look-alike letters were not changed; text put in from the "
    "gazette keeps the gazette's characters, look-alike letters included. Where an instruction inserts words and "
    "the comma placement is the consolidator's choice, the text was left as consolidated (čl. 15.1a st. 1 tač. 2), "
    "except čl. 5.19 st. 3 ('štampanim slovima i navesti svoj jedinstveni matični broj (JMB) na izvod') and čl. 5.32 "
    "st. 1 ('nivou vlasti, u pravilu u roku'), where the consolidated text had reworded the inserted words. čl. 19.9 "
    "st. 1 tač. 9 reads 's članom 3 stavom (1) tačkom 2' as 24/24 prints it (evidently čl. 7.3).",
    "Provisions checked against the gazette texts and put in their gazette wording (MH-243): čl. 1.4 (23/01, as "
    "amended by 24/06 čl. 6), čl. 1.5 (st. 1: 24/06 čl. 7; st. 2-5: 33/08 čl. 5; st. 6: 23/01 st. 3 as amended by "
    "24/06 čl. 7), čl. 3.9 (24/06 čl. 31, which replaced chapter 3), čl. 3.2, 3.15 and 3.16 (24/24 čl. 24, 33 and 34, "
    "which replaced them). In čl. 1.4, 1.5 st. 1, 2, 6 and 3.9 the gazette texts print the paragraphs without "
    "numbers (the 2001 and 2006 style); the numbers '(1)' … are the consolidated text's and are kept so that "
    "paragraphs can be cited as the later amendments cite them ('član 1.5 stav (2)'). In čl. 1.1a: tač. 15 (33/08 "
    "čl. 1 as tač. 10, 'sa statusom' changed to 'u statusu' by 32/10 čl. 1), tač. 19 and 20 (32/10 čl. 1 as tač. 14 "
    "and 15; renumbered by 51/22 and 24/24) put in their gazette wording; tač. 9 (24/24 čl. 1) and tač. 14 (33/08, "
    "as amended by 37/08) differ from the gazette only in quotation marks and are kept. Sources of the gazette texts: 23/01, 24/06 and 33/08 from the copies the "
    "Central Election Commission posts (izbori.ba, Documents/documents/ZAKONI/Sl_gl_BiH_23_01, _24_06, _33_08; the "
    "2006 and 2008 ones are gazette pages in the old YU font, decoded with yu_font.py); 32/10, 31/16, 41/20, 38/22, "
    "51/22, 67/22 and 24/24 from sluzbenilist.ba. The 24/24 HTML has a control character U+001F for the hyphen in "
    "'diplomatsko-konzularnom' (čl. 3.15 st. 11), written as a hyphen.",
    "Which amending acts touched these provisions: the texts of all 24 amending acts were searched for čl. 1.4, 1.5, "
    "3.2, 3.9, 3.15, 3.16 and 20.8 (the CEC's copies of 7/02 … 37/08 and 18/13, 7/14; sluzbenilist.ba for 32/10, "
    "31/16, 41/20, 38/22, 51/22, 67/22, 24/24): čl. 1.4 was changed only by 24/06; čl. 1.5 by 24/06 and 33/08; "
    "čl. 3.9 only by 24/06 (chapter 3 replaced); čl. 3.15 by 24/06, 33/08, 32/10 and then replaced by 24/24.",
    "The footnote also says that provisions which ceased to be in force are struck through and the Constitutional "
    "Court's rulings marked in bold italics. The PDF has neither: its pages draw no line over any text (no path "
    "operators besides clipping rectangles, no strike-out annotations) and the only bold-italic glyphs are single "
    "punctuation marks; so no provision is marked as repealed in this text, and none was dropped here. The CEC lists "
    "the Constitutional Court decisions on the law it applies (izbori.ba, 'Odluke i rješenja Ustavnog suda BiH': "
    "U-9/09, U-4/11, U-23/14, AP-4273/22 and others); none concerns voters' registration or residence.",
    "Amendment check (2026-12-14, gazette_toc.py --gazette bih 2024-2026, patterns 'IZBORN', 'VISOK'): the HR's "
    "decision enacting the 2024 amendments and its correction are both in Službeni glasnik BiH 24/24 (5. 4. 2024; the "
    "correction's title cites the decision's own number 17/24); no later act amending the law appears in the act "
    "lists of 2024, 2025 and 2026 to issue 87/26 (issues 1, 30, 45, 76/24, 19, 27, 55, 61, 80/25 and 1, 5/26 list no "
    "act and their PDFs were not conclusive). The Council of Ministers formed a working group for draft amendments "
    "(70/25). Decisions of the Constitutional Court of BiH published in 2024-2026 are listed under generic titles "
    "('Odluku o dopustivosti i meritumu') and were not read.",
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the PDF from the act's raw/ folder")
    args = parser.parse_args()
    return build(args.offline)


if __name__ == "__main__":
    sys.exit(main())
