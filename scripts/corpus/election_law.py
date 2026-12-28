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

Ids keep the act's own numbers: "čl. 1.5", "čl. 1.2b", "čl. 20.9a"; norms ids are "#cl-1.5-6" (corpus/notes/state.md).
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
# Gazette texts the provisions were checked against and taken from (the amendments file names each edit's act).
GAZETTE_SOURCES = [
    "https://www.izbori.ba/Documents/documents/ZAKONI/Sl_gl_BiH_23_01/IZ-Sl_gl_23-01-bos.pdf",
    "https://www.izbori.ba/Documents/documents/ZAKONI/Sl_gl_BiH_07_02/Visoki_predstavnik-bos.pdf",
    "https://www.izbori.ba/Documents/documents/ZAKONI/Sl_gl_BiH_09_02/09_02-Visoki_predstavnik-bos.pdf",
    "https://www.izbori.ba/Documents/documents/ZAKONI/Sl_gl_BiH_09_02/09_02-Visoki_predstavnik_a-bos.pdf",
    "https://www.izbori.ba/Documents/documents/ZAKONI/Sl_gl_BiH_20_02/IZ-Sl_gl_20-2-bos.pdf",
    "https://www.izbori.ba/Documents/documents/ZAKONI/Sl_gl_BiH_25_02/IZ-Sl_gl_25-2-bos.pdf",
    "https://www.izbori.ba/Documents/documents/ZAKONI/Sl_gl_BiH_04_04/04-04_VISOKI_PREDSTAVNIK_IZ-bos.pdf",
    "https://www.izbori.ba/Documents/documents/ZAKONI/Sl_gl_BiH_04_04/IZ-Sl_gl_04-04-bos.pdf",
    "https://www.izbori.ba/Documents/documents/ZAKONI/Sl_gl_BiH_20_04/IZ-Sl_gl_20-04-bos.pdf",
    "https://www.izbori.ba/Documents/documents/ZAKONI/Sl_gl_BiH_25_05/25-05_VISOKI_PREDSTAVNIK_IZ-bos.pdf",
    "https://www.izbori.ba/Documents/documents/ZAKONI/Sl_gl_BiH_52_05/IZ-Sl_gl_52-05-bos.pdf",
    "https://www.izbori.ba/Documents/documents/ZAKONI/Sl_gl_BiH_65_05/IZ-Sl_gl_65-05-bos.pdf",
    "https://www.izbori.ba/Documents/documents/ZAKONI/Sl_gl_BiH_77_05/IZ-Sl_gl_77-05-bos.pdf",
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
    # "* Član 10.12": an asterisk printed before the heading hid it from HEADING, and čl. 10.12 ran on as the last
    # paragraph of čl. 10.11 (MH-250).
    starred = []
    for i, line in enumerate(lines):
        if re.match(r"^\*\s*Član\s+\d", line) and HEADING.match(line.lstrip("* ")):
            starred.append(f"'{line}'")
            lines[i] = line.lstrip("* ")
    if starred:
        notes.append("Headings printed with an asterisk before them read as headings: " + ", ".join(starred)
                     + " (čl. 10.12 had run on as the last paragraph of čl. 10.11).")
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
    "WORDING CHECKED AGAINST THE GAZETTE. The consolidated text does not always reproduce the Bosnian edition of "
    "the gazette (other words, commas, whole sentences missing or added, Serbian-variant words such as 'sa', "
    "'sprovodi', 'kvalifikovani', 'informisati', 'Zakona' for 'zakona'). Checked and put in gazette wording: the "
    "voter provisions (MH-243, below), everything the acts of 2016-2024 insert or replace and no later act changed "
    "again (MH-246, below), the same for the acts of 2008-2014: 33/08, 37/08, 32/10, 18/13 and 7/14 (MH-247, below; "
    "32/07 only adopts 4/04 and has no text of its own), for 24/06 and 11/06 (MH-248, below), for the acts of "
    "2002-2005 (MH-250, below), with the 23/01 text of čl. 1.6, 4.2 st. 1, 10.1, 10.2, 10.6 st. 1, 11.1 and 11.6 st. "
    "1, the 23/01 text of chapters 1-8 (MH-251, below) and of chapters 9-20 (MH-252, below). So every provision has "
    "been compared with the gazette text of the act that last wrote it; what was kept as consolidated, and why, is "
    "listed in the notes below.",
    "Checked against the 23/01 gazette text, chapters 9-20 (MH-252): the Central Election Commission's copy of 23/01 "
    "(izbori.ba, Sl_gl_BiH_23_01, text layer read with pdf_text.py). Read plainly, 25 of the 96 article headings of "
    "23/01 chapters 9-18 are lost or run into the text (headings at the tops of pages are taken for running headers, "
    "so čl. 11.2 runs on inside 11.1 and chapter 17 inside 16.9; 'Član 16. 3' starts its article's line); read with the "
    "headings protected (pdf_text.pdf_lines with the heading pattern) all 96 headings are there. Lines the text layer "
    "breaks before a numeral in parentheses ('najmanje četiri' / '(4), a najviše') were read as one. Article numbers "
    "were followed through the renumberings: 23/01 chapters 12-17 are chapters 13-18 (20/02 čl. 18), chapter 18 is "
    "chapter 20 (20/02, then the HR's decision in 4/04 čl. 3), čl. 9.2-9.12 are 9.1-9.11 and čl. 9.1 is 9.12 (24/06 "
    "čl. 71, 76), čl. 14.1 is 15.1a (24/24 čl. 85). Not in the text any more: replaced whole čl. 9.1 and 9.10 (24/06 "
    "čl. 77, 75), 12.7 and 12.12 (33/08 čl. 57, 60), 13.3 (24/06 čl. 86), 14.3 and 14.4 (24/24 čl. 87, 88), 14.10 "
    "(24/06), the whole of chapter 15 (media; 24/06 replaced chapter 16), 16.9 (24/06), 18.9 (now čl. 20.9, 37/08) "
    "and 18.13 (20/02); deleted čl. 9.4 (7/14), 12.8, 12.9, 17.4, 17.5 (20/04), 13.4, 18.1, 18.3-18.7, 18.10, 18.16 "
    "(24/06), 17.3 (24/24), 18.2 (25/05), 18.12 (20/02, then 33/08); 23/01 čl. 18.17 (entry into force, with the "
    "signatures) is left out by the consolidation (čl. 20.17 is a gap; čl. 20.18 'Ovaj Zakon će se objaviti …' is "
    "not 23/01 text and was not traced). Each of the other 60 articles was compared word by word with the "
    "consolidated article it became (paragraph and list labels stripped), and every difference was checked against "
    "the instruction lines of all 24 amending acts that cite the article (under its 23/01 or its later number); "
    "differences in passages a later act rewrote were left to that act. Put in gazette wording (171 edits '23/01 čl. "
    "N (now M)'): numerals in parentheses ('četrdeset dva (42)', 'četiri (4) godine', 'osam hiljada (8.000)', 'pet "
    "hiljada (5.000) konvertibilnih maraka' in čl. 15.7), čl. 15.7 st. 1 tač. 1 'inozemstvu' (33/08 čl. 65 replaced only the words after it), 'zakona'/'Zakona', 'poglavlja', 'registriran(i)' and "
    "'registrirati' where the consolidated text has 'registrovan(i) u Centralni birački spisak', 'upiše u Centralni "
    "birački spisak' or 'nalaziti u izvodu iz Centralnog biračkog spiska' (no act changed these words in chapters "
    "9-20), 'osoba'/'lice' and the forms agreeing with it, 'uvjet', 'kandidirati', 'sudjelovati', 'obavljanje', "
    "'centar za registraciju birača' (čl. 17.1, 17.5), 'Bosne i Hercegovine' for 'BiH', 'Distrikt(a) Brčko' and "
    "'Distrikt(u)' for 'Brčko distrikt(a) BiH' (čl. 9.2, 11.2, 18.1, 18.2), 'budžeta institucija Bosne i "
    "Hercegovine' (čl. 20.15), 'sa čl.' and 'sa stavom 2. člana' as 23/01 words the references, list items ending "
    "in '.' or ';' (čl. 9.2, 13.2, 13.3), čl. 9.6 tač. c 'iz prethodnog stava' (the points a)-c) are the "
    "consolidator's paragraphs), čl. 9.4 without 'Poglavlja 4' (24/06 čl. 73 deleted it), čl. 13.6 'koalicije, ili "
    "nezavisnih kandidata', and lines that break one gazette paragraph joined (čl. 9.1 st. 3, 10.2 st. 4, 11.3 st. 2, "
    "20.8 st. 7). Found on the way and put in the later act's wording: čl. 9.6 tač. a 'koalicije, koje su osvojile' "
    "(24/06 čl. 74 'stavlja se zarez'), čl. 13.11 'skupštine grada, odnosno' (33/08 čl. 59), čl. 15.8 st. 2 'ovog "
    "zakona' (24/06 čl. 87). Kept as consolidated: paragraph and list labels and the paragraph split (the consolidated "
    "text joins 23/01 paragraphs in čl. 9.1, 10.1, 11.1, 11.2 and 13.5 and splits them in 9.5 and 17.3); the numbers "
    "of cross-references a renumbering changed ('9.5', '9.6', '9.7', '9.8' for 23/01's '9.6' to '9.9' in chapters "
    "9-13; čl. 11.3 keeps '9.10' as 23/01 prints it), 'stavom (7)' (čl. 20.8); 'Centralna izborna komisija BiH'; "
    "čl. 15.1a tač. 3 'identitet lica koje je primilo takvu uplatu' (24/24 čl. 85 quotes these words so; the first "
    "'identitet osobe' is 23/01's); words of later acts with their own slips ('prilozima fizičkih i pravnih lica "
    "transparentnim prilozima' in čl. 15.1a, 'imena,broj' in čl. 17.5). Norms and findings unchanged.",
    "Checked against the 23/01 gazette text, chapters 1-8 (MH-251): the Central Election Commission's copy of 23/01 "
    "(izbori.ba, Sl_gl_BiH_23_01, text layer read with pdf_text.py; all 128 article headings of chapters 1-8 are in "
    "the text layer). Chapters 3 and 6 of 23/01 were replaced whole by 24/06 (čl. 31, 58), so none of their 23/01 "
    "text is left; čl. 4.8 (deleted by 33/08) and 8.5 (deleted by 24/06) are no longer in the text. Each of the "
    "other 103 articles was compared word by word with the consolidated article it became (paragraph labels "
    "stripped), and every difference was checked against the instruction lines of all 24 amending acts that cite the "
    "article; differences in passages a later act rewrote were left to that act (articles replaced whole: čl. 1.2, "
    "1.11, 1.13, 2.5, 2.8, 2.10, 2.16, 2.19, 4.9, 4.16, 4.20, 5.5, 5.13, 5.32, 7.1). Put in gazette wording (143 edits "
    "'23/01 čl. N'): 'zakona'/'Zakona', 'osoba'/'lice' and the forms agreeing with it ('Nijedna osoba koja … ne može "
    "biti upisano' in čl. 1.7, as 24/06 čl. 9 prints the replaced words; čl. 2.3 st. 1 tač. 1-3 and 5 'koja', 'kojoj', "
    "although 24/24 made the opening words 'imenovano lice'), numerals in parentheses ('četrdeset osam (48) sati', "
    "'sto deset (110) dana', 'dva (2) dana' before the words 24/06 adds after 'dva dana'), 'uvjeti'/'uslovi', "
    "'kandidirati', 'registrirati', 'provedba'/'provođenje', 'informiranja', 'utjecati', 'inozemstvu', "
    "'učestvovanje'/'učešće', 'Bosne i Hercegovine'/'BiH' (čl. 5.21; 'Predsjedništva Bosne i Hercegovine' in čl. 8.1, "
    "8.3 and 8.8, where 24/06 adds 'BiH' only after a bare 'Predsjedništva', and without the consolidator's '(u daljem "
    "tekstu: Predsjedništvo BiH)' in čl. 8.1), 'Brčko Distrikta', 'izvijestiti', 'dodijeli', 'zahtijeva', "
    "'originalni potpis', 'osobe(a) koja je odgovorna' (čl. 4.4 st. 4), 'u odsutnosti' (čl. 5.12 st. 2), 'van Bosne i "
    "Hercegovine', 'uvida u njih', semicolons before 'i' at the end of lists, čl. 1.8 st. 5 as 23/01 st. 4, čl. 2.12 "
    "st. 4 with 24/06 čl. 25 and 24/24 čl. 18, čl. 2.14 st. 2 'sa prethodnim stavom' (33/08 čl. 14 replaces only "
    "'prethodnog stava' in the next sentence), čl. 4.4 st. 5 'Da bi se ovjerila …, politička stranka ili nezavisni "
    "kandidat mora' (31/16 inserted only 'ili nezavisni kandidat'), čl. 4.11 'u skladu sa čl. 4.4. ovog zakona' (31/16 "
    "deleted 'i 4.8'), čl. 4.24 st. 4 'na osnovu čl. 9.7, 10.6 i člana 11.6.', čl. 5.12 st. 5 'lična karta; pasoš; "
    "vozačka dozvola;' (24/06 čl. 52 deleted tač. 4-6), čl. 5.17 tač. 5 'u članu 5.14.', čl. 1.10 st. 3 'dužan je "
    "podnijeti je' (33/08 čl. 7 moves the sentence and quotes it as 'da je podnese', without replacing it), lines of "
    "the consolidated text that break one gazette paragraph in two joined (čl. 4.21 st. 2, 4.24 st. 2, 5.15 st. 2, "
    "5.19 st. 3, 5.22 st. 3, 5.25 st. 2, 5.26 st. 1, 5.27 st. 1, 8.6). Found on the way and put in the later act's "
    "wording: čl. 1.10 st. 1 tač. 10 ends in ';' (24/24 čl. 8), čl. 4.5 st. 2 'ovog zakona' (24/06 čl. 34), čl. 4.12 st. "
    "5 final full stop (24/06 čl. 39), čl. 5.18 st. 2 'nepotvrđene-kovertirane' (33/08 čl. 35), čl. 5.32 st. 1 "
    "'ponovljenog brojanja' (33/08 čl. 43). Kept as consolidated: paragraph and list labels and the paragraph split "
    "(the 2001 pages print paragraphs without numbers; čl. 5.21 and 5.24 keep the consolidator's paragraphs); "
    "cross-references whose numbers a later renumbering changed ('9.7' for 23/01's '9.8' in čl. 4.24, 'Poglavlja 17' "
    "in čl. 5.6, 'stava (3)' for 'prethodnog stava' in čl. 5.12 st. 5, which 24/24 made point at its new st. 4); "
    "'Centralna izborna komisija BiH'; and the consolidator's reading where an instruction quotes the text in other "
    "words than 23/01 prints it: '150 dana' (čl. 1.14 st. 2: 24/06 replaces '170 dana' where 23/01 has 'sto "
    "sedamdeset (170) dana'), '135 dana' (čl. 4.6 st. 1, 4.10 st. 1), '25 dana' (čl. 4.21 st. 2), 'tri, pet ili sedam' "
    "(čl. 2.12 st. 1), 'sedam godina u trajanju od 21 mjesec' (čl. 2.6), 'o provođenju izbora' (čl. 2.9 tač. 18: 24/06 "
    "replaces 'stanju provođenja', 23/01 has 'stanju provedbe'), čl. 2.2 st. 1 'Član … je lice' (33/08 čl. 8 replaces "
    "'su lica', 23/01 has 'su osobe'), čl. 5.22 st. 3 'osobe sa najmanje tri godine' (24/06 čl. 56's words follow "
    "'sa'), čl. 4.18 st. 1 'kandidatsku listu na ovjeru.' and the end of čl. 4.10 st. 4 and 4.12 st. 5, where 24/06 "
    "inserts a sentence after 'roka' and the consolidated text drops the rest of the old sentence.",
    "Checked against the gazette texts of 2002-2005 (MH-250): the Central Election Commission's copies of the "
    "gazette pages (izbori.ba, Sl_gl_BiH_07_02, _09_02 (two HR decisions), _20_02, _25_02, _04_04 (the HR's "
    "decision and the law), _20_04, _25_05, _52_05, _65_05, _77_05; old YU font, decoded with yu_font.py; "
    "byte-identical to the copies MH-247 used). Every article these acts insert or replace whole was compared word "
    "by word with the consolidated article, every quoted passage of their instructions was located in the text and "
    "compared, and every difference was checked against the later acts that cite the article. Left to the later "
    "act where one changed the passage again or replaced the article: 4/04 (HR) čl. 19.2, 19.4-19.6 (41/20), 20/04 "
    "čl. 13.14 (33/08), 16.4, 16.7, chapter 3, 6.2, 6.6 (24/06), 2.12 st. 9 (32/10), 1.10 st. 2 (33/08), 2.19, 4.4, "
    "5.1, 5.22 st. 2 (24/24), 20/02 čl. 9.13-9.17 and 10.10 (67/22), 10.12 st. 2 (67/22), 4.19, 25/05 and 4/04 "
    "čl. 2.5 (replaced by 24/24), 77/05 čl. 14.3 (24/06), 7/02 čl. 18.9A/B (now 20.9A/B, rewritten by 11/06). 7/02 "
    "and 9/02 are the High Representative's interim decisions: 9/02 (the second decision) makes the same changes "
    "as 20/02, which the Parliamentary Assembly adopted later in its own words, so the wording of 20/02 is used "
    "(e.g. čl. 10.1 st. 3 'bit će zastupljeno u Predstavničkom domu Parlamenta Federacije', where 9/02 prints 'će "
    "biti zastupljeno u Predstavničkom domu Federacije'); 9/02's first decision only added a transitional "
    "paragraph to čl. 1.14 that 24/06 replaced. 25/05 deleted čl. 20.2 and the HR's paragraphs of čl. 20.1, no "
    "longer in the text; 52/05 adopts 25/05 and 65/05 corrects 52/05's preamble, neither has text of its own. Put "
    "in gazette wording (97 edits, and one in text 24/06 wrote: čl. 1.8 st. 4 'osim ako ovim zakonom nije drugačije regulirano', which the consolidated text gives as 'ovim Zakonom … regulisano'): 77/05 čl. 14.3a ('registriran za glasanje u odsustvu', where the consolidated "
    "text has 'registrovan u izvod iz Centralnog biračkog spiska za glasanje u odsustvu'; no act wrote those words "
    "into this article); 4/04 čl. 1.8 st. 2 and 3 ('u roku od 3 dana', 'Parlamentrne skupštine BiH' as printed); "
    "4/04 (HR) čl. 19.1, 19.3 ('jednu Izbornu komisiju'), 19.7; 20/04 čl. 1.2 and 1.2a ('provođenje', 'tijela' "
    "for 'organa', 'budžet BiH', 'Brčko Distrikta'), 1.9 st. 2, 2.15 st. 2 ('trideset (30) dana', 'sedam (7) dana "
    "od dana prestanka mandata prethodnog člana', where the consolidated text has 'mandata iz stava (1) ovog "
    "člana'), 2.16, 4.22 st. 2, 4.24 st. 1, 17.8, 18.1 st. 2; 20/02 (with 25/02 and 20/04 where they amend it) čl. "
    "10.1, 10.2, 10.6, 10.8a, 10.11-10.13, 10.15-10.18, 11.1, 11.6, 11.8a, 11.10-11.16 and 12.1-12.4: numerals in "
    "parentheses the consolidated text drops ('četiri (4) godine', 'devedeset osam (98)'), 'kvalificiran' for "
    "'kvalifikovan', 'tijelo' for 'organ', 'registriran' for 'registrovan u Centralni birački spisak', and without "
    "the words the consolidated text adds ('Republike Srpske' after 'Vijeće naroda' and 'Narodna skupština' in "
    "chapter 11.A, 'Parlamenta Federacije BiH' after 'Dom naroda', 'ovog Zakona' in čl. 11.12 st. 1); '(ama)', "
    "'(i)', '(ih)' forms as printed ('kvalificiranog(ne) kandidata(e) koji pripada(ju)'), and as printed "
    "'kvalificiranh' and 'mjesto(a) na listu' (without 'se prenosi') in čl. 10.6 st. 3, 'minimuna' in čl. 10.8a; "
    "čl. 11.14 st. 3 'u skladu s čl. 11.12 i 11.13' (20/04 čl. 31); čl. 11.13 st. 2 'u članu 9.5 Izbornog zakona "
    "Bosne i Hercegovine'. Kept as consolidated: paragraph and list labels (the 2002 pages print articles as one "
    "paragraph and number lists '1.', '2.'); cross-references whose numbers later renumbering changed ('članovima "
    "9.9 i 9.10', 'članom 9.8 stav (2)' in čl. 10.8a and 11.8a where 20/02 prints 'čl. 9.10 i 9.11', 'članom 9.9, "
    "stav 2.'; čl. 1.8 st. 3 'članom 9.10', 'članom 9.8 stav (2)' where 4/04 prints 'članom 9.11.' and 'stavom 2. "
    "člana 9.99.'); 'Centralna izborna komisija BiH' for the commission; where 20/04 čl. 29 says 'delegata' becomes "
    "'poslanika' 'in the second line' of čl. 11.11 st. 2, the consolidated choice of words; the final full stop of "
    "čl. 11.10 st. 2, which 25/02's replacement words leave out. Open points settled: čl. 2.4 keeps 'sedam (7) "
    "godina' - 33/08 čl. 9 replaced the word 'pet' ('u odgovarajućem padežu'), and the numeral that repeats the "
    "word is read with it (literally 'sedam (5)'); čl. 1.6 is 23/01's text with 24/06 čl. 8: 'Nijedna osoba koja "
    "… ne može biti upisana u Centralni birački spisak' (no act replaced 'osoba' by 'lice'), 'osobe oba spola', "
    "'iz prethodnog stava', 'uvjete za sudjelovanje', and as printed 'u bivšu Jugoslaviji'; čl. 4.2: 23/01's "
    "second paragraph ('Pod izbornom jedinicom … podrazumijeva se višečlana izborna jedinica') is the one 32/10 čl. "
    "14 deleted as 'stav (2)' (the article had only two paragraphs, the list being part of the first), so it stays "
    "out; 24/06 čl. 32, which adds words to it as 'stav 3.', is read as a miscount. Also corrected: čl. 10.12, "
    "printed with an asterisk before its heading, had been read as part of čl. 10.11 (see the corrections below).",
    "Checked against the gazette texts of 2006 (MH-248): 24/06 and 11/06 from the Central Election Commission's copies "
    "of the gazette pages (izbori.ba, Sl_gl_BiH_24_06, _11_06; old YU font, decoded with yu_font.py). Every article "
    "24/06 inserts or replaces whole (čl. 1.1a, 1.2b (now 1.2c), 1.3a, 1.7a, 2.6a, 2.8, 2.19, the whole of chapter 3, "
    "4.25, chapter 6, 9.9, 9.12, 9.12a-9.12i, 14.3, 15.10, chapter 16, 17.9, 17.10) was compared word by word with "
    "the consolidated article; the paragraphs and points it replaces with gazette_diff.py; every word it inserts "
    "('iza riječi … dodaju se riječi …', '… zamjenjuju se riječima …') was looked up in the cited article. A "
    "difference was left to the later act whenever a later act (to 24/24) changed that passage again or replaced the "
    "article or paragraph (čl. 2.19, 3.1, 3.2, 3.5, 3.11, 3.12, 3.14 tač. b, 3.15, 3.16, 5.29, 6.7, 16.2, 16.16, "
    "16.17; 2.12, 4.6 st. 3, 4.21, 14.1, 15.3, 15.8, whose 2006 wording later acts rewrote). Put in gazette wording: "
    "24/06 194 edits in čl. 1.1a, 1.2a, 1.3a, 1.7a, 1.10, 1.14, 2.2, 2.6a, 2.9, 2.11, 2.13, 2.16, 3.3, 3.4, 3.6, 3.7, "
    "3.8, 3.10, 3.13, 3.17, 4.2, 4.4, 4.10, 4.12, 4.15, 4.25, 5.7, 6.2-6.6, 6.8, 7.4, 9.9, 9.12a-9.12i, 10.8a, 11.8a, "
    "14.3, 15.1a, 15.10, 16.1, 16.3-16.5, 16.7-16.10, 16.12-16.15, 16.18, 17.9, 17.10 (mostly 's'/'sa', 'zakona'/"
    "'Zakona', 'poglavlja', commas, 'tijela'/'organa', 'dužnost'/'funkcija', 'pisanom obliku'/'pisanoj formi', "
    "'pravovremeno'/'blagovremeno', 'počinjeno'/'učinjeno', 'vrši se'/'sprovodi se', 'nominirati'/'da nominuje', "
    "'zvaničnici'/'funkcioneri', 'informirati', 'emitiranje', 'kandidira', 'kontrolira', 'osnovnu izbornu jedinicu' in "
    "čl. 1.1a tač. 3, where the consolidated text drops 'jedinicu', 'mnijenja' for the consolidated 'mijenja' in čl. "
    "16.10); 'spol' for 'pol' in čl. 2.9 tač. 4.a (24/06 and 33/08 čl. 11 write 'spolu') and čl. 3.10 st. 1 tač. d; "
    "11/06 5 (čl. 20.9A and 20.9B rewritten from the gazette: 'Nijedna osoba koja', 'Glave 14.', 'privremeno "
    "ovlaštenje', 'uvjeti', 'provođenje', 'da zauzima', 'Do 31. decembra 2007.' without 'godine' in 20.9A). As "
    "printed: 'Fedracije' (čl. 9.12b st. 1, 9.12c) and 'u skladu s članom 10.8' in čl. 11.8a st. 2 tač. a (24/06 čl. "
    "80 prints the same sentence as for čl. 10.8a; evidently čl. 11.8). Kept as consolidated: paragraph and list labels "
    "(the 2006 pages print no paragraph numbers and number lists 'i.', 'ii.'), the form of references to them ('stav "
    "(1)', 'tačka 3)' where 24/06 prints 'stav 1.', 'tačka 3.'), the dotted leaders in čl. 15.10, 'Centralna "
    "izborna komisija BiH' where 11/06 writes 'Izborna komisija (Bosne i Hercegovine)' (24/06 čl. 2 renamed the "
    "commission through the definition in čl. 1.2), a full stop the gazette leaves outside the closing quotation "
    "mark (čl. 1.2c), and čl. 17.9 st. 1 'u pisanoj formi', which 24/24 čl. 109 cites so (24/06 prints 'u pisanom "
    "obliku'). čl. 6.4 st. 1 keeps the consolidated 'povrede iz člana 7.2a, člana 7.3 …': 33/08 čl. 46's replacement "
    "drops 'iz', but 24/24 čl. 72 inserts 'člana 7.2a,' after 'povrede iz', so it reads the text with 'iz'. Not "
    "checked: čl. 1.6 st. 1 'upisano' (24/06 čl. 8 prints 'upisana'; the article's subject 'lice'/'osoba' comes from "
    "the 2002 acts; settled by MH-250, above), čl. 2.4 'sedam (7) godina' (settled by MH-250), and the place names 24/06 čl. 72 and 102 "
    "replace in čl. 9.3 and 20.13 (čl. 9.3 is no longer in the text, the electoral units are now in čl. 9.2a as 7/14 "
    "wrote it; čl. 20.13 in the consolidated text has no such paragraphs).",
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
    "resolved here: čl. 6.4 st. 1 and 'polu'/'spolu' in čl. 2.9 tač. 4.a (both settled by MH-248, below) and čl. 2.4 "
    "'sedam (7) godina' (33/08 replaced 'pet' in 'pet (5) godina'; settled by MH-250, above).",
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
    "2006 and 2008 ones are gazette pages in the old YU font, decoded with yu_font.py; Font check (MH-407, scripts/corpus/yu_fonts.py): "
    "every izbori.ba copy of 2002-2008 in that font sets the text in 'CC-Times Roman', a Latin face, i 273, l 273, f 328 "
    "per mille, so they are the Bosnian pages in Latin letters); 32/10, 31/16, 41/20, 38/22, "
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
    "Constitutional Court of BiH, U-14/12 (26 March 2015, Službeni glasnik BiH 38/15 of 12 May 2015; MH-238):"
    " čl. 9.13, 9.14, 9.16 and 12.3 were annulled and ceased to be in force on the day after publication (the"
    " Court's overview of rulings on acts of BiH, ustavnisud.ba, read 2026-12-23). The High Representative's "
    "decision 67/22 wrote čl. 9.13, 9.14 and 9.16 anew; the overview names no act that wrote čl. 12.3 "
    "(election of the President and Vice-Presidents of Republika Srpska) anew, yet the technical consolidated"
    " text prints it unmarked. It is kept as that text prints it, with no norm extracted: a reader must not "
    "take čl. 12.3 as law in force without checking this. The decision itself (read in MH-2716, ustavnisud.ba, "
    "U-14-12-734865.pdf) finds these articles contrary to the Constitution of BiH and Protocol 12 but says in § 74 "
    "that the Court will not annul them ('neće ukinuti'): the overview and the decision disagree, and the decision's "
    "own words count. So čl. 12.3 was found unconstitutional and not annulled by it.",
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
