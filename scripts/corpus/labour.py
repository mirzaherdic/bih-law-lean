#!/usr/bin/env python3
"""Ingests the labour laws (roadmap phase 4, labour sweep, MH-67) of the state, FBiH and Brčko District.

  python3 scripts/corpus/labour.py [--offline] [--only state|fbih|brcko]

  state  Zakon o radu u institucijama Bosne i Hercegovine: the Parliamentary Assembly's unofficial consolidated
         text (juni 2025.; 26/04 … 88/23), PDF from parlament.ba.
  brcko  Zakon o radu Brčko distrikta Bosne i Hercegovine: the official consolidated text established by the
         Assembly's Legislative Commission (Službeni glasnik Brčko distrikta BiH 12/25; 34/19, 2/21, 6/21, 15/22),
         PDF from the Assembly's register.

  fbih   Zakon o radu (FBiH): no official consolidated text; the 26/16 text as adopted (Parliament of FBiH) with
         89/18, 44/22 and 39/24 applied by amend.py from scripts/corpus/amendments/fbih-zakon-o-radu.json.

The RS Zakon o radu (1/16 and five amending laws) needs hand consolidation too: filed as its own issue by MH-67.

fetch_act.py's splitter is used in-process (split_articles), after these corrections of the extracted lines,
each written to meta.json notes:
  - a line starting with a lower-case letter that is not a list item ("dvanaest mjeseci neprekidno.") continues
    the line above (the PDF breaks the paragraph there);
  - an article title printed on one line with the article's first sentence ("(Definicije) Pojedini izrazi …",
    Brčko) goes on its own line;
  - state: "Član 71." is drawn after the first lines of its own text and is moved back above them;
  - state: headings printed "Član 53.a" (articles inserted by 60/10 and 32/13) are read as čl. 53a; a heading
    run into the line above or below is split off; the numbered section titles ("1. Zaključivanje ugovora o
    radu") and lettered sub-titles ("a) Sadržaj ugovora o radu") are taken out of the text and recorded as each
    article's "section", because the act numbers its paragraphs "1.", "2." too and the splitter cannot tell them
    apart.

--offline re-splits the originals already downloaded to corpus/<jurisdiction>/<slug>/raw/.
"""
import argparse
import contextlib
import datetime as dt
import io
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import amend  # noqa: E402
import pdf_text  # noqa: E402
from fetch_act import ARTICLE, ROOT, check_sequence, count_articles, download, split_articles  # noqa: E402

LOWER_CONTINUATION = re.compile(r"^[a-zčćžšđ]")
LIST_ITEM = re.compile(r"^[a-zčćžšđ]{1,2}[).]\s?")
# "(Definicije) Pojedini izrazi …": an article title in parentheses followed by text on the same line.
TITLE_AND_TEXT = re.compile(r"^(\([^()]{2,120}\))\s+(\S.*)$")
# State: "Član 53.a", "Član 86.b Ne smatra se …", "c) Zabrana diskriminacije Član 86.a".
STATE_HEADING = re.compile(r"^(?P<before>.*?)\s*Član (?P<n>\d+)\.(?P<x>[a-z]?)(?:\s+(?P<after>\S.*))?$")
SECTION = re.compile(r"^(\d{1,2})\.\s+([A-ZČĆŽŠĐ][^.;:!?]*)$")
SUBTITLE = re.compile(r"^([a-z])\)\s*([A-ZČĆŽŠĐ][^.;:!?]*)$")
# Article headings kept on their own lines by pdf_text (also "Član 53.a").
PROTECT = re.compile(ARTICLE.pattern + r"|^Član \d+\.[a-z]$")
# State: headings the PDF draws below lines of their own article: (heading, the line it belongs above).
STATE_MOVES = [("Član 71.", "1. Radni odnos prestaje:")]
DIVISION = re.compile(r"^[IVX]+ - [A-ZČĆŽŠĐ ,]+$")

ACTS = {
    "state": {
        "url": "https://www.parlament.ba/law/DownloadDocument?lawDocumentId=be39add2-d591-4d43-807d-333b8e2eb5a0&langTag=bs",
        "page": "https://www.parlament.ba/law/LawDetails?lawId=1229",
        "jurisdiction": "state",
        "slug": "zakon-o-radu-u-institucijama-bosne-i-hercegovine",
        "title": "Zakon o radu u institucijama Bosne i Hercegovine",
        "gazette": "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23",
        "start": "I - OSNOVNE ODREDBE",
        "numbered_paragraphs": True,
        "corrections": [("penzionoinvalidskog", "penziono-invalidskog")],
        "notes": [
            "Text: Parliamentary Assembly of BiH, 'Zakon o radu u institucijama Bosne i Hercegovine - Neslužbeni "
            "prečišćeni tekst (juni 2025.)' (parlament.ba lawId=1229). Its first footnote lists the acts it includes: "
            "26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22 and 88/23, each marked in the PDF by its own type style "
            "(bold, italic, underlined …), and says the text is for internal use and cannot be relied on in official "
            "use. The type styles are not kept. The two latest amendments were checked against their act pages on "
            "sluzbenilist.ba (59/22: čl. 43 st. 1; 88/23: čl. 38; same words, the consolidation numbers the "
            "paragraphs '1.' where 59/22 prints '(1)'); the earlier amending acts were not compared.",
            "The final articles of the amending laws, quoted after the last article ('*', '“Službeni glasnik BiH“ "
            "broj 7/05', 'Član 2. Ovaj zakon stupa na snagu …'), are cut (fetch_act.split_articles).",
            "Paragraphs are numbered '1.', '2.' (cited 'stav 2. ovog člana'). The PDF's footnote 2 says the amending "
            "act gave no number to the paragraph after čl. 16 st. 4 ('Izuzetno od odredbi stava 4. …'; 'nedostaje broj "
            "5. kao oznaka stava'): it is kept unnumbered as the fifth entry of čl. 16's paragraphs. Čl. 19 and čl. 29 "
            "print their first paragraph without '1.' and the second as '2.', kept as published. Footnote 3 says the "
            "section numbering error (two sections '6.', none '5.'; section '12.' has only sub-titles 'd)' to 'f)') is "
            "in the gazette's Bosnian edition of 26/04; kept as published.",
            "Kept as published (no space in the source PDF): 'održavnoj' (čl. 1 st. 2 b), 'inaknade' (čl. 98), "
            "'ouvođenju' (čl. 102 st. 1 h), 'zkona' (čl. 105 st. 2), 'doktraju' (čl. 16 st. 3), possibly others; čl. 102 st. 1 runs items 's)' and 'š)' on one line.",
            "Sections ('1. Zaključivanje ugovora o radu', 'a) Sadržaj ugovora o radu') are given as 'section', with "
            "the lettered sub-title after ' / '; chapter titles ('III - PRAVA, OBAVEZE I ODGOVORNOSTI ZAPOSLENIKA') as "
            "'part'.",
            "Amendments: the act lists of Službeni glasnik BiH 2022-2026 (gazette_toc.py, 2026-12-14) show 59/22 and "
            "88/23 and no later amending act (issues listing no act and not checked: 2/22, 7/22, 9/22, 20/22, 32/22, "
            "34/22, 36/22, 48/22, 52/22, 58/22, 61/22, 63/22, 88/22, 33/23, 67/23, 69/23, 73/23, 89/23, 1/24, 30/24, "
            "45/24, 76/24, 19/25, 27/25, 55/25, 61/25, 80/25, 1/26, 5/26). The "
            "Zakon o plaćama i naknadama u institucijama BiH, the Zakon o državnoj službi u institucijama BiH and the "
            "entity laws on health and pension insurance (čl. 104) govern related matters and are not ingested.",
        ],
    },
    "fbih": {
        "url": "https://parlamentfbih.gov.ba/dom_naroda/bos/parlament/propisi/usvojeni_p_14_18/Zakon%20o%20radu_bos.pdf",
        "page": "https://parlamentfbih.gov.ba/dom_naroda/bos/parlament/propisi/usvojeni_p_14_18/",
        "amendment_urls": [
            "https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2018/Zakon%20o%20izmjenama%20i%20dopunama%20Zakona%20o%20radu_bos.pdf",
            "https://fbihvlada.gov.ba/bs/25-zakon-o-izmjenama-zakona-o-radu",
            "https://fbihvlada.gov.ba/bs/zakon-o-dopunama-zakona-o-radu",
            "https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2024/B%20-%20Zakon_rad%20-objava.pdf",
            "https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2021/Zakon%20o%20mirnom%20rjesavanju%20radnih%20sporova%20bos.pdf",
            "https://fuzip.gov.ba/wp-content/uploads/2022/10/Zakon_o_reprezentativnosti_sindikata_i_udruzenja_poslodavaca_sl_novine_fbih_br_103_21-2.pdf",
        ],
        "jurisdiction": "fbih",
        "slug": "zakon-o-radu",
        "title": "Zakon o radu",
        "gazette": "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24",
        "start": "I - OSNOVNE ODREDBE",
        "end": "PREDSJEDAVAJUĆA",
        "numbered_paragraphs": False,
        "title_above": True,
        "edits": "fbih-zakon-o-radu.json",
        "notes": [
            "Not an official consolidated text (none is published by the Parliament or the Government of FBiH). Base "
            "text: the law as adopted by the Parliament of FBiH, published on the House of Peoples' site (term "
            "2014-2018, 'Zakon o radu_bos.pdf'), Službene novine Federacije BiH 26/16; the gazette page needs a "
            "subscription and was not read, so the gazette's wording is not checked. The signatures after čl. 184 "
            "are left out; article titles are printed above 'Član N.' (split with title_above).",
            "Applied by amend.py: 89/18 (Zakon o izmjenama i dopunama Zakona o radu; text as adopted, Parliament of "
            "FBiH, 'Usvojeni materijali_2018'; gazette page not read), 44/22 (Zakon o izmjenama Zakona o radu, text "
            "from the Government of FBiH's law register, in force the day after publication) and 39/24 (Zakon o "
            "dopunama Zakona o radu, Government register and the Parliament's 'B - Zakon_rad -objava.pdf'; in force "
            "the eighth day after publication).",
            "89/18 čl. 9 (čl. 114 st. 1 'može' → 'dužan je'; st. 3 exception for 'otkaza ugovora o radu') ceased to "
            "have effect by decision U-16/18 of the Constitutional Court of FBiH of 26. 2. 2020 (Službene novine "
            "Federacije BiH 23/20; the decision itself was not read: known from secondary sources and from 44/22, "
            "which puts back the 26/16 wording). Both 89/18 čl. 9 and 44/22 čl. 1 are applied, so čl. 114 reads as in "
            "26/16; either reading gives the same text.",
            "Provisions that no longer apply but whose text stands (not textual amendments, so the text is kept): "
            "čl. 150-155 (peaceful settlement of collective labour disputes) cease to apply from the entry into force "
            "of the Zakon o mirnom rješavanju radnih sporova (Službene novine Federacije BiH 49/21, čl. 32; text as "
            "adopted, Parliament of FBiH), and čl. 122-136 (representativeness of trade unions and employers' "
            "associations) from the entry into force of the Zakon o reprezentativnosti sindikata i udruženja "
            "poslodavaca (103/21, čl. 34; copy published by the Federal Pension and Disability Insurance "
            "Institute, fuzip.gov.ba). Proceedings begun under them are finished under them. Čl. 175 of this law "
            "announced both. Do not read these articles as norms in force.",
            "Legal-reading choices in applying 89/18: čl. 1 adds its words after 'pravo' at the end of čl. 19 st. 3, "
            "so the full stop moves to the end ('najpovoljnije pravo osim ako to ovim zakonom nije izričito "
            "zabranjeno.'); čl. 4 deletes from čl. 42 st. 4 'Bosne i Hercegovine (u daljnjem tekstu: Federacije)', "
            "which the adopted 26/16 text prints 'Bosne i Hercegovine (u daljem tekstu: Federacija)' (čl. 20a st. 2 "
            "of 89/18 now defines 'Federacija'); čl. 10 inserts 'Vlada Federacije' after 'zaključuju' in čl. 138 st. 1 "
            "without a comma, as written; čl. 12 replaces the title and text of čl. 168; čl. 13 inserts item 53 in "
            "čl. 171 st. 1 and renumbers 53-71 as 54-72; čl. 14 deletes čl. 172 (kept as '(brisano)'). 89/18 and "
            "39/24 give the new articles 20a, 138a and 166a no title. '(1)Radnik' (no space after the paragraph "
            "number) and similar spacing are as published in the base text.",
            "Which adoption the base PDF records is not certain: the law was first proclaimed in Službene novine "
            "Federacije BiH 62/15, annulled by the Constitutional Court of FBiH for the House of Peoples' procedure "
            "(reported by secondary sources; decision not read), and adopted again as 26/16, which every later act "
            "cites. Every passage 89/18 amends is in the base text word for word, and a word-by-word comparison with "
            "an unofficial consolidated text of 26/16 with 89/18 posted by a public school (osprvail.edu.ba, not a "
            "source of text) finds only article titles, its own slips and three readings: čl. 42 st. 2 and 3 'izmedu' "
            "(base) / 'između'; čl. 171 st. 1 item 37 'ljekarski pregleda' (base) / 'pregled'; čl. 175 printed as "
            "two unnumbered lines (base) / '(1)', '(2)'. The base text is kept as published.",
            "The 89/18 PDF prints 'Ekonomsko-' at a line end in čl. 7; the edit keeps the hyphen ('Ekonomsko-socijalnim', "
            "as in its next paragraph).",
            "Amendments: the act lists of Službene novine Federacije BiH 2015-2026 (gazette_toc.py, 2026-12-14; "
            "issues 90/18, 59/19, 61/19, 4/22, 5/22 list no act and were not checked) show the proclamations of 62/15, "
            "26/16, 89/18 (9. 11. 2018), 44/22 (8. 6. 2022) and 39/24 (29. 5. 2024) and nothing later; the "
            "Government's law registers 2019-2026 list 44/22 and 39/24 and no later act on this law. A new Zakon o radu was in preparation "
            "(Government pre-draft, September 2025) and is not adopted as far as these lists show.",
        ],
    },
    "brcko": {
        "url": "https://skupstinabd.ba/3-zakon/ba/Zakon%20o%20radu%20Brc--ko%20Distrikta%20BiH/03B12-25%20Zakon%20o%20radu%20Brc--ko%20distrikta%20Bosne%20i%20Hercegovine%20-%20prec--is--c-eni%20tekst.pdf",
        "page": "https://skupstinabd.ba/index.php/ba/zakon.html?lang=ba&id=/Zakon%20o%20radu%20Brc--ko%20Distrikta%20BiH",
        "jurisdiction": "brcko",
        "slug": "zakon-o-radu-brcko-distrikta-bosne-i-hercegovine",
        "title": "Zakon o radu Brčko distrikta Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 12/25 (prečišćeni tekst: 34/19, 2/21, 6/21, 15/22)",
        "start": "DIO PRVI – OSNOVNE ODREDBE",
        "numbered_paragraphs": False,
        "notes": [
            "Text: official consolidated text ('prečišćeni tekst') established by the Legislative Commission of the "
            "Assembly of Brčko District on 25. 3. 2025 (broj 01.3-02-465/25) under the Assembly's authorisation "
            "(Službeni glasnik Brčko distrikta BiH 35/17), from the Zakon o radu Brčko distrikta BiH (34/19) and its "
            "amendments 2/21, 6/21 and 15/22; published as Službeni glasnik Brčko distrikta BiH 12/25 (file '03B12-25' "
            "in the Assembly's register). The Commission's enacting statement above the title is left out.",
            "The Assembly's register lists the original (34/19), the three amending acts and the consolidated text, "
            "nothing after 12/25 (checked 2026-12-14). Čl. 181 states the entry into force of the law (1. 1. 2020) "
            "and of its amendments (6. 3. 2021, 13. 5. 2021, 4. 6. 2022).",
        ],
    },
}


def join_continuations(lines: list[str]) -> tuple[list[str], list[str]]:
    out: list[str] = []
    joined = []
    for line in lines:
        if out and LOWER_CONTINUATION.match(line) and not LIST_ITEM.match(line):
            joined.append(f"'{out[-1][-30:]}' + '{line[:30]}'")
            out[-1] = out[-1] + " " + line
        else:
            out.append(line)
    return out, joined


def split_titles(lines: list[str]) -> tuple[list[str], list[str]]:
    """'Član 23' followed by '(Obaveza obavještavanja) Poslodavac je dužan …': the title goes on its own line."""
    out: list[str] = []
    split = []
    for line in lines:
        m = TITLE_AND_TEXT.match(line)
        if m and out and re.match(r"^Član \d+[a-z]?$", out[-1]):
            out += [m.group(1), m.group(2)]
            split.append(f"{out[-3]} {m.group(1)}")
        else:
            out.append(line)
    return out, split


def state_headings(lines: list[str]) -> tuple[list[str], list[str]]:
    """'Član 53.a' → 'Član 53a.'; text before or after a heading on its line goes on a line of its own."""
    out: list[str] = []
    fixed = []
    for line in lines:
        m = STATE_HEADING.match(line)
        if not m or (m.group("before") and not SUBTITLE.match(m.group("before"))):
            out.append(line)
            continue
        heading = f"Član {m.group('n')}{m.group('x')}."
        if m.group("x") or m.group("before") or m.group("after"):
            fixed.append(line[:60])
        if m.group("before"):
            out.append(m.group("before"))
        out.append(heading)
        if m.group("after"):
            out.append(m.group("after"))
    return out, fixed


def move_headings(lines: list[str]) -> tuple[list[str], list[str]]:
    """The PDF draws 'Član 71.' after the first two lines of its text (page 21: y 444.7 after 428.8 and 412.9);
    put it back above '1. Radni odnos prestaje:'."""
    moved = []
    for heading, above in STATE_MOVES:
        i, j = lines.index(heading), lines.index(above)
        if j < i:
            lines = lines[:j] + [heading] + lines[j:i] + lines[i + 1:]
            moved.append(f"'{heading}' above '{above}'")
    return lines, moved


def take_sections(lines: list[str]) -> tuple[list[str], list[tuple[str, str]]]:
    """Removes chapter titles, numbered section titles and lettered sub-titles; returns, for each article
    heading in order, its (part, section)."""
    out: list[str] = []
    structure: list[tuple[str, str]] = []
    part = section = sub = ""
    i = 0
    while i < len(lines):
        line = lines[i]
        nxt = lines[i + 1] if i + 1 < len(lines) else ""
        heading_next = nxt.startswith("Član ")
        if DIVISION.match(line):
            part, section, sub = line, "", ""
        elif re.match(r"^12\. Disciplinska odgovornost d\)\s*Povrede službene dužnosti$", line):
            # Printed on one line in the source (sub-title 'd)' under section '12.', as in the gazette).
            section, sub = "12. Disciplinska odgovornost", "d) Povrede službene dužnosti"
        elif SECTION.match(line) and (heading_next or SUBTITLE.match(nxt)):
            section, sub = line, ""
        elif SUBTITLE.match(line) and heading_next:
            sub = re.sub(r"^([a-z])\)\s*", r"\1) ", line)
        else:
            if line.startswith("Član "):
                structure.append((part, section + (" / " + sub if sub else "")))
            out.append(line)
        i += 1
    return out, structure


def build(key: str, offline: bool) -> None:
    act = ACTS[key]
    folder = ROOT / "corpus" / act["jurisdiction"] / act["slug"]
    raw_path = folder / "raw" / "zakon-o-radu.pdf"
    if offline:
        raw = raw_path.read_bytes()
    else:
        raw, _, _ = download(act["url"])
        raw_path.parent.mkdir(parents=True, exist_ok=True)
        raw_path.write_bytes(raw)
    with contextlib.redirect_stderr(io.StringIO()):   # the footnotes it drops are recorded in the notes
        lines = pdf_text.pdf_lines(raw, PROTECT)
    lines = [re.sub(r"\s+", " ", line).strip() for line in lines if line.strip()]
    lines = lines[lines.index(act["start"]):]
    if act.get("end"):
        lines = lines[:lines.index(act["end"])]
    # The amending laws' final articles quoted after the last article, from the first line of asterisks.
    stars = [i for i, line in enumerate(lines) if line and not line.strip("*")]
    if stars:
        lines = lines[:stars[0]]
    notes = list(act["notes"])
    for old, new in act.get("corrections", []):
        hits = [i for i, line in enumerate(lines) if old in line]
        if len(hits) != 1:
            raise SystemExit(f"{key}: correction {old!r} matches {len(hits)} lines")
        lines[hits[0]] = lines[hits[0]].replace(old, new)
        notes.append(f"Corrected: '{old}' → '{new}' (a hyphen at a line end that pdf_text.py took for a word break).")
    lines, joined = join_continuations(lines)
    if joined:
        notes.append("Lines joined (a paragraph broken in the PDF): " + "; ".join(joined) + ".")
    structure = None
    if key == "state":
        lines, fixed = state_headings(lines)
        lines, moved = move_headings(lines)
        notes.append("Lines put back in reading order (drawn out of order in the PDF): " + "; ".join(moved) + ".")
        notes.append("Headings read as čl. Na (printed 'Član N.a') or split from the text on their line: "
                     + "; ".join(fixed) + ".")
        lines, structure = take_sections(lines)
    elif key == "brcko":
        lines, split = split_titles(lines)
        if split:
            notes.append("Article titles printed on one line with the first sentence, put on their own line: "
                         + "; ".join(split) + ".")
    articles = split_articles(lines, numbered_paragraphs=act["numbered_paragraphs"],
                              title_above=act.get("title_above", False))
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{key}: irregular article sequence: {problems}")
    if structure is not None:
        if len(structure) != len(articles):
            raise SystemExit(f"{key}: {len(structure)} headings but {len(articles)} articles")
        for a, (part, section) in zip(articles, structure):
            rest = {k: a.pop(k) for k in list(a) if k not in ("article", "part", "section")}
            a.pop("part", None)
            a.pop("section", None)
            a.update({"part": part} if part else {})
            a.update({"section": section} if section else {})
            a.update(rest)
    if key == "state":
        # Footnote 2 of the PDF: the amending act gave the paragraph after čl. 16 st. 4 no number ('nedostaje broj 5.').
        a16 = next(a for a in articles if a["article"] == "čl. 16")
        head, sep, tail = a16["paragraphs"][3].partition("\nIzuzetno od odredbi stava 4.")
        if not sep:
            raise SystemExit("state: čl. 16 st. 4 no longer ends with the unnumbered paragraph")
        a16["paragraphs"][3:4] = [head, "Izuzetno od odredbi stava 4." + tail]
    if act.get("edits"):
        edits_path = ROOT / "scripts" / "corpus" / "amendments" / act["edits"]
        log = amend.apply(articles, json.loads(edits_path.read_text(encoding="utf8")))
        notes.append(f"Amendments applied (edits in scripts/corpus/amendments/{act['edits']}): " + "; ".join(log) + ".")
    meta = {
        "title": act["title"],
        "jurisdiction": act["jurisdiction"],
        "rank": "law",
        "gazette": act["gazette"],
        "source_urls": [act["url"], act["page"]] + act.get("amendment_urls", []),
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": not act.get("edits"),
        "articles": count_articles(articles),
        "notes": notes,
    }
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the PDFs from the acts' raw/ folders")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for key in ACTS:
        if args.only in (None, key):
            build(key, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
