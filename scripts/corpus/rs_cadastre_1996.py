#!/usr/bin/env python3
"""Ingests the RS Zakon o održavanju premjera i katastra zemljišta (roadmap phase 4, inheritance and property sweep, stage 1;
MH-409, the remainder of MH-403).

  python3 scripts/corpus/rs_cadastre_1996.py [--offline]

The law applies only in part: the Zakon o premjeru i katastru Republike Srpske (corpus/rs/zakon-o-premjeru-i-katastru-
republike-srpske) keeps the cadastre of land established on the survey in Gauss-Krüger projection under this law in use
and maintained until the cadastre of real property is established (its čl. 189), repeals the law except its provisions on
the use and maintenance of that register (čl. 198), and ends the register where the new cadastre begins to apply (čl.
187); the Zakon o premjeru i katastru nepokretnosti (corpus/rs/zakon-o-premjeru-i-katastru-nepokretnosti, čl. 51) had
already repealed čl. 6 and 7. meta.json says so.

No official consolidated text exists, and the National Assembly's list of adopted laws begins in December 2003, after the
law (19/96). The only free official copy found is one PDF that the Republic Administration for Geodetic and Property
Affairs of RS (rgurs.org, 'Propisi → Zakoni') posts as the law 'sa izmjenama i dopunama': pages 1-3 are the gazette pages
of 19/96 (pp. 819-821 of issue 19) as a fax scan with no text layer, page 4 the gazette page of the amending law 15/10 (pp.
20-21 of issue 15) with a text layer in the YU Cyrillic font. This recipe:
  1. checks that the PDF is the one transcribed (its SHA-256, and no text on pages 1-3) and reads the text of 19/96 from
     its hand transcription, scripts/corpus/transcribed/rs-zakon-o-odrzavanju-premjera-i-katastra-zemljista-19-96.txt
     (made from renderings by scripts/corpus/g4.py; not machine-checked), and splits it into articles (paragraphs
     unnumbered, list items '1.' after a line ending ':' kept in their paragraph);
  2. checks every text 15/10 inserts against its gazette page (yu_font.cyrillic_paragraphs) and the National Assembly's
     page of the law (HTML, Latin), then applies scripts/corpus/amendments/rs-zakon-o-odrzavanju-premjera-i-katastra-
     zemljista.json with amend.py (first the repeal of čl. 6 and 7 by 34/06 čl. 51);
  3. writes corpus/rs/zakon-o-odrzavanju-premjera-i-katastra-zemljista/{meta.json,articles.jsonl} ("consolidated": false).

--offline uses the files already in the act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import io
import json
import re
import ssl
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import rs_education  # noqa: E402
from fetch_act import USER_AGENT, check_sequence, count_articles, lines_of  # noqa: E402
from rs_cadastre import RUGIPP, RUGIPP_INTERMEDIATE  # noqa: E402
from yu_font import cyrillic_paragraphs  # noqa: E402

SLUG = "zakon-o-odrzavanju-premjera-i-katastra-zemljista"
FOLDER = ROOT / "corpus" / "rs" / SLUG
EDITS = HERE / "amendments" / f"rs-{SLUG}.json"
TRANSCRIPTION = HERE / "transcribed" / "rs-zakon-o-odrzavanju-premjera-i-katastra-zemljista-19-96.txt"
# "83_1. Закон о одржавању премјера и катастра земљишта са измјенама и допунама.pdf"
URL = (RUGIPP + "83_1.%20%D0%97%D0%B0%D0%BA%D0%BE%D0%BD%20%D0%BE%20%D0%BE%D0%B4%D1%80%D0%B6%D0%B0%D0%B2%D0%B0%D1%9A%D1%83"
       "%20%D0%BF%D1%80%D0%B5%D0%BC%D1%98%D0%B5%D1%80%D0%B0%20%D0%B8%20%D0%BA%D0%B0%D1%82%D0%B0%D1%81%D1%82%D1%80%D0%B0%20"
       "%D0%B7%D0%B5%D0%BC%D1%99%D0%B8%D1%88%D1%82%D0%B0%20%D1%81%D0%B0%20%D0%B8%D0%B7%D0%BC%D1%98%D0%B5%D0%BD%D0%B0%D0%BC"
       "%D0%B0%20%D0%B8%20%D0%B4%D0%BE%D0%BF%D1%83%D0%BD%D0%B0%D0%BC%D0%B0.pdf")
FILE = "RUGIPP_Zakon_o_odrzavanju_premjera_i_katastra_zemljista_sa_izmjenama.pdf"
# The file the transcription was made from (fetched 2026-12-16): a different file needs a new reading.
SHA256 = "8444289a1ef7710aa35cbb253e14f1590c114b85d58381de628dc4cc3a23418f"
ASSEMBLY_URL = ("https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/"
                "zakon-o-izmjenama-i-dopunama-zakona-o-odrzavanju-premera-i-katastra-zemljista")
ASSEMBLY_FILE = "NSRS_15-10.html"
LIST = "https://www.rgurs.org/sr-lat/zakon/1/zakoni"

ARTICLE = re.compile(r"^Члан (\d+)\.$")
PART = re.compile(r"^[IVX]+ - ")
ITEM = re.compile(r"^(\d+)\. ")
# 15/10 on its gazette page, from the ukaz's number to the signature, and on the Assembly's page, from čl. 1
UKAZ_15_10, SIGNATURE_15_10 = "Број: 01-020-153/10", "Број: 01-1353/09"


def fetch(source: str, name: str, offline: bool) -> bytes:
    path = FOLDER / "raw" / name
    if offline:
        return path.read_bytes()
    context = None
    if source.startswith("https://www.rgurs.org/"):
        # rgurs.org sends no intermediate certificate: fetched from the address its certificate names (rs_cadastre.py).
        context = ssl.create_default_context()
        with urllib.request.urlopen(RUGIPP_INTERMEDIATE, timeout=60) as response:
            context.load_verify_locations(cadata=ssl.DER_cert_to_PEM_cert(response.read()))
    request = urllib.request.Request(source, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=180, context=context) as response:
        raw = response.read()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def check_scan(raw: bytes) -> None:
    """The PDF is the file transcribed, and its pages 1-3 carry images and no text."""
    digest = hashlib.sha256(raw).hexdigest()
    if digest != SHA256:
        raise SystemExit(f"{FILE}: SHA-256 {digest}, not the transcribed file's {SHA256}: read the new file again")
    from pdf_text import pypdf  # noqa: PLC0415
    reader = pypdf.PdfReader(io.BytesIO(raw))
    for n in range(3):
        if reader.pages[n].extract_text().strip() not in ("", "Index"):
            raise SystemExit(f"{FILE}: page {n + 1} has a text layer; the transcription assumed a scan")


def transcribed_lines() -> tuple[list[str], list[str]]:
    """The transcription's lines (pages joined, '+CONT+' lines appended to the line above) and its uncertain
    readings ([[x]], unbracketed)."""
    lines, uncertain, page = [], [], ""
    for line in TRANSCRIPTION.read_text(encoding="utf8").split("\n"):
        if not line.strip() or line.startswith("#"):
            continue
        if line.startswith("=== str. "):
            page = line.split()[2]
            continue
        if line.startswith("+CONT+ "):
            lines[-1] += " " + line[len("+CONT+ "):]
        else:
            lines.append(line)
        for m in re.finditer(r"\[\[(.*?)\]\]", line):
            uncertain.append(f"p. {page}: '{line[max(0, m.start() - 30):m.start()]}[[{m.group(1)}]]"
                             f"{line[m.end():m.end() + 12]}…'")
    return [re.sub(r"\[\[(.*?)\]\]", r"\1", line) for line in lines], uncertain


def articles_of(lines: list[str]) -> list[dict]:
    """Splits the law's lines ('ЗАКОН', its title, then part titles and articles) into articles. Each line is a
    paragraph, except a line numbered 'N. ' after a line ending ':' (or after such an item), which is a list item kept
    in its paragraph."""
    if lines[:2] != ["ЗАКОН", "О ОДРЖАВАЊУ ПРЕМЕРА И КАТАСТРА ЗЕМЉИШТА"]:
        raise SystemExit(f"transcription starts {lines[:2]!r}")
    articles: list[dict] = []
    part = ""
    for t in lines[2:]:
        m = ARTICLE.match(t)
        if m:
            articles.append({"article": f"čl. {m.group(1)}", "part": part, "paragraphs": []})
            continue
        if PART.match(t):
            part = t
            continue
        paragraphs = articles[-1]["paragraphs"]
        last = paragraphs[-1].split("\n")[-1] if paragraphs else ""
        mi = ITEM.match(t)
        if mi and (last.endswith(":") or ITEM.match(last)):
            expected = int(ITEM.match(last).group(1)) + 1 if ITEM.match(last) else 1
            if int(mi.group(1)) != expected:
                raise SystemExit(f"{articles[-1]['article']}: item {mi.group(1)} after {last[:30]!r}")
            paragraphs[-1] += "\n" + t
        else:
            paragraphs.append(t)
    return articles


def amending_text(raw: bytes) -> str:
    """15/10 on its gazette page, from the ukaz to the signature (Cyrillic)."""
    text = "\n".join(t for t, _ in cyrillic_paragraphs(raw))
    start = text.index(UKAZ_15_10)
    return text[start:text.index(SIGNATURE_15_10, start)]


# (Assembly's wording, gazette's wording): the National Assembly's page of 15/10 words these places differently from the
# gazette page; the edits follow the gazette. Each must be found exactly once.
ASSEMBLY_WORDING = [
    ("(„Sl. glasnik RS“, br. 34/06 i 110/08)", "(„Službeni glasnik Republike Srpske“, br. 34/06 i 110/08)"),   # čl. 2
    ("ovlašteni geodeta i geodetske radnje", "ovlašćeni geodeta i geodetske radnje"),                          # čl. 2
    ("(u daljem tekstu: Zakon), ne mogu", "(u daljem tekstu: Zakon) ne mogu"),                                 # čl. 2
    ("katastarskom operatu provode se i na osnovu", "katastarskom operatu sprovode se i na osnovu"),          # čl. 4
]


def assembly_text(raw: bytes) -> str:
    """15/10 on the National Assembly's page, from čl. 1 to the signature (Latin), in the gazette's wording."""
    text = "\n".join(lines_of(raw, ASSEMBLY_FILE, "text/html"))
    start = text.index("Član 1.\nU Zakonu o održavanju premera")
    text = text[start:text.index("Broj: 01-1353/09", start)]
    for old, new in ASSEMBLY_WORDING:
        if text.count(old) != 1:
            raise SystemExit(f"{ASSEMBLY_FILE}: {old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    return text


NOTES = [
    "Applies only in part (MH-409). The Zakon o premjeru i katastru Republike Srpske (6/12 …; corpus/rs/zakon-o-premjeru-i-"
    "katastru-republike-srpske) keeps in use and maintained, until the cadastre of real property is established, the "
    "'katastar zemljišta uspostavljen na osnovu premjera u Gaus-Krigerovoj projekciji u skladu sa odredbama Zakona o "
    "održavanju premjera i katastra zemljišta („Službeni glasnik Republike Srpske“, br. 19/96 i 15/10)' (čl. 189); it "
    "repeals this law on entering into force (the eighth day after 26 January 2012, čl. 201) 'osim odredaba tih zakona "
    "koje se odnose na korišćenje i održavanje evidencija iz člana 189. ovog zakona' (čl. 198); and in a cadastral "
    "municipality (or part) where the cadastre of real property is established, that register ceases on the day the new "
    "cadastre begins to apply there (čl. 187). So the provisions of this law on the use and maintenance of the cadastre of "
    "land still apply where the cadastre of real property is not yet established; which article is such a provision is a "
    "matter of reading for later stages, not marked here: the whole text is kept as last amended. Before that, the Zakon o premjeru i katastru nepokretnosti (34/06; corpus/rs/zakon-o-"
    "premjeru-i-katastru-nepokretnosti) repealed čl. 6 and 7 of this law on entering into force (the eighth day after 19 "
    "April 2006, its čl. 52): 'i odredbe čl. 6. i 7. Zakona o održavanju premjera i katastra zemljišta' (its čl. 51). They "
    "are kept with their number and no text, and meta.json 'repealed' records them (amend.py op 'repeal').",
    "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid). The text is "
    "the Закон о одржавању премера и катастра земљишта as published in Službeni glasnik Republike Srpske 19/96 (Monday, 26 "
    "August 1996, pp. 819-821; adopted by the National Assembly on 17 August 1996, Број: 02-1070/96; ukaz 01-1165/96 of 23 "
    "August 1996, signed by the acting President of the Republic, Biljana Plavšić; in force on the eighth day after "
    "publication, čl. 36), with the repeal by 34/06 čl. 51 and one amending law applied by hand (MH-409), as recorded edit by "
    "edit in scripts/corpus/amendments/rs-zakon-o-odrzavanju-premjera-i-katastra-zemljista.json and rebuilt by "
    "scripts/corpus/rs_cadastre_1996.py: the Закон о измјенама и допунама Закона о одржавању премера и катастра земљишта "
    "15/10 (26 February 2010, pp. 20-21; adopted at the Assembly's 33rd session on 23 September 2009, Број: 01-1353/09; the "
    "Council for the Protection of Vital Interest of the Constitutional Court found no breach of the vital national "
    "interest of the Bosniak people, УВ-5/09 of 26 January 2010; ukaz 01-020-153/10 of 22 February 2010; 10 articles; in "
    "force on the eighth day after publication, its čl. 10).",
    "Amendments and decisions: {toc}",
    "Sources. rgurs.org, 'Propisi → Zakoni', file '83_1. Закон о одржавању премјера и катастра земљишта са измјенама и "
    "допунама.pdf' (4 pages, SHA-256 {sha256}; rgurs.org sends its certificate without the intermediate, which the recipe "
    "fetches from the address the certificate names, as rs_cadastre.py does). Pages 1-3 are the gazette pages of 19/96 "
    "(819-821) as a fax scan: each page is 13 CCITT Group 4 image strips 1504 pixels wide (about 200 dpi) and has no text "
    "layer. The runner has no OCR and no image library, so scripts/corpus/g4.py (MH-409) decodes the strips with the "
    "standard library and writes the page as a PNG, and the text was transcribed by hand from those renderings, zoomed "
    "where in doubt, then proofread against them word by word, numbers and punctuation included, in a second, independent "
    "reading (scripts/corpus/transcribed/rs-zakon-o-odrzavanju-premjera-i-katastra-zemljista-19-96.txt, one line per "
    "paragraph, list item or title). The transcription is not machine-checked. Readings the scan leaves uncertain: "
    "{uncertain}. Page 4 is the gazette page of 15/10 (issue pages 20-21), whose text layer is set in the YU Cyrillic font "
    "('CirTimes New Roman', Cyrillic letters on ASCII keys), read with yu_font.cyrillic_paragraphs. yu_fonts.py (MH-407) "
    "classifies the fonts of the file: 'CirTimes_New_Roman' cyrillic-yu (glyph widths i 529, l 526, f 647; 2,773 glyphs, the "
    "text of 15/10), 'CHelv' latin-yu (50 glyphs, only the page's running footer 'SLU@BENI GLASNIK REPUBLIKE SRPSKE', not "
    "read), 'YUTimesNewRoman' plain (the Roman numeral 'XL' in the ukaz) and 'Helvetica-Bold' plain (the word 'Index' on the "
    "scanned pages 1-3): so 15/10 is the Cyrillic edition and is recorded in Cyrillic, as 19/96 is. The National Assembly "
    "prints 15/10 on its page of the law (HTML, Latin): every text 15/10 inserts was found both there and on the gazette "
    "page (ignoring script, whitespace, hyphens and quotation marks), and on the gazette page with its case. The inserted "
    "texts follow the gazette, which differs from the Assembly's page in words ('овлашћени' for 'ovlašteni' in čl. 10 st. "
    "4, 'спроводе се' for 'provode se' in čl. 20 st. 2, no comma after '(у даљем тексту: Закон)') and has quotation marks "
    "“…”; the decoded page joins 'имовинско-' 'правне' at a line end, written with its hyphen as the Assembly's page and the "
    "law print it.",
    "The base text as transcribed: the ukaz before the law and the signature after it are left out; the text runs from "
    "the title to čl. 36. The 19/96 text is ekavian (премер, промена, решење, вредности), as the gazette printed it in 1996; "
    "15/10 inserts ijekavian text (премјера, Промјене), kept as written. Paragraphs are not numbered; each indented line "
    "is a paragraph. čl. 26 lists its offences as items '1.'-'16.' after a line ending ':', kept in that paragraph one per "
    "line. Articles have no titles; part titles ('I - ОПШТЕ ОДРЕДБЕ' … 'IV - ПРЕЛАЗНЕ И ЗАВРШНЕ ОДРЕДБЕ', Roman numerals in "
    "Latin letters) are recorded as 'part'. Kept as printed: 'Републичка управа за геодетско и имовинско-правне послове' "
    "(čl. 13 st. 2), 'Пријаве о променама на земљишту примљене од 31. августа' (čl. 16 st. 1; st. 2 deals with reports "
    "received 'после 31. августа', so 'до' is meant), '(члан 10. став. 6.)' (čl. 26 t. 3), 'трајним и видним белегама' "
    "(čl. 26 t. 6; čl. 15: 'видљивим').",
    "How 15/10 was read. čl. 1 adds 'посредним и непосредним' to čl. 3 'послије ријечи: “податке о”': the words occur "
    "twice ('мерне и описне податке о некретнинама и податке о корисницима тих некретнина'); added before 'корисницима' "
    "(the indirect and direct users; before 'некретнинама' the words would make no sense). čl. 2 replaces čl. 10 st. 4 and defines 'Закон' as the "
    "Zakon o premjeru i katastru nepokretnosti (34/06, 110/08); the 'Закона' that 15/10 čl. 7 and 8 put into čl. 24, 25 "
    "and 29 is that law (itself repealed by 6/12 save as its čl. 198 says). čl. 3 replaces 'некретнина' by 'непокретности' "
    "'у одговарајућем падежу' in čl. 18 st. 1, 20 st. 1, 21 st. 1, 23 st. 1, 29 st. 1 and 2 and 32 (катастар некретнина, "
    "права на некретнинама: one place in each); in čl. 29 st. 1 the second 'некретнина', in the title 'Закона о премеру и "
    "катастру некретнина', is replaced with that title by čl. 7. čl. 4 adds čl. 20 st. 2; čl. 5 deletes čl. 22, 27, 28 and "
    "30 (kept as '(брисано)'); čl. 6 deletes čl. 23 st. 3; čl. 7 replaces the title of the Zakon o premjeru i katastru "
    "nekretnina by 'Закона' in čl. 24 and 29 st. 1; čl. 8 replaces čl. 25. čl. 9 replaces the opening words of čl. 26 by "
    "'Прекршај у смислу овог закона чини онај ко' (the colon stays) and deletes the word 'ако' 'у т. 1. до 16.': all 18 "
    "occurrences, also the second in t. 8 ('односно ако не врши') and t. 15 ('односно ако о уништењу'), as the clause "
    "names the word; it adds st. 2-4 with fines in KM (the fines in dinars of čl. 26-28 are gone: čl. 27 and 28 are "
    "deleted). čl. 27 and 28, which applied fines to the citizen-user and the responsible person, are deleted; the new st. "
    "3 fines a natural person for t. 5, 6, 7 and 15 as čl. 27 did. References elsewhere to the deleted or changed "
    "provisions were not changed by 15/10 and are kept as printed.",
    "Language as published: Cyrillic; ekavian with ijekavian insertions by 15/10. The title is recorded as printed in "
    "19/96 ('премера'); 15/10 and the cadastre laws cite it as 'Zakon o održavanju premera i katastra zemljišta' (15/10) and "
    "'Zakon o održavanju premjera i katastra zemljišta' (6/12, 34/06); the slug follows 6/12.",
]

# The act lists of Službeni glasnik Republike Srpske, read for this act (MH-409); 2006-2011 were read in MH-403 and
# 2011-2026 in MH-391 (see the notes of corpus/rs/zakon-o-premjeru-i-katastru-nepokretnosti).
TOC_NOTE = (
    "the act lists of Službeni glasnik Republike Srpske 1996-2005 (gazette_toc.py --gazette rs --from 1996 --to 2005 --match "
    "'ODRZAVANJU PREM' --match 'PREMERU I KATASTRU' --match 'PREMJERU I KATASTRU', read 2026-12-16, MH-409; 697 issues) list "
    "no act on this law: they list only the Zakon o premjeru i katastru nepokretnosti (55/03, with the National Assembly's "
    "Zaključak on its draft in 32/03) and its amending laws 46/04 and 67/05. The lists of the 1990s are incomplete: the list "
    "of issue 19/1996 names two notices of the statistics institute and neither this law nor the Zakon o premjeru i "
    "katastru nekretnina printed in the same issue, and 105 issues of 1996-2004 list no act at all and were not checked "
    "(1996: 8, 1997: 13, 1998: 14, 1999: 15, 2000: 10, 2001: 37, 2002: 3, 2003: 4, 2004: 1). The lists of 2006-2011 (read "
    "for MH-403 with --match 'ODRZAVANJU PREMJERA' --match 'ODRZAVANJU PREMERA') list 15/10 and no other act on this law, "
    "and those of 2011-2026 (MH-391) none; the Zakon o premjeru i katastru Republike Srpske (6/12) repealed it in part. "
    "The amending laws and the later laws cite the law as '19/96' (34/06 čl. 51; 15/10 čl. 1) and '19/96 i 15/10' (6/12 "
    "čl. 189 and 198), naming no other amendment and no decision of the Constitutional Court. No consolidated text is "
    "listed. The National Assembly's list of adopted laws begins in December 2003 and shows 15/10 alone for this law."
)


def build(offline: bool) -> int:
    raw = fetch(URL, FILE, offline)
    check_scan(raw)
    lines, uncertain = transcribed_lines()
    articles = articles_of(lines)
    sequence = check_sequence(articles)
    if sequence:
        raise SystemExit("irregular article sequence in the transcription:\n  " + "\n  ".join(sequence))
    gazette = amending_text(raw)
    assembly = assembly_text(fetch(ASSEMBLY_URL, ASSEMBLY_FILE, offline))
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    problems = rs_education.check_insertions([e for e in edits if e["by"].startswith("15/10 ")],
                                             {"15/10": [assembly, gazette]}, strict={"15/10": gazette})
    if problems:
        raise SystemExit("inserted text not found in 15/10:\n  " + "\n  ".join(problems))
    try:
        log = amend.apply(articles, edits)
    except amend.EditError as e:
        raise SystemExit(str(e))
    # the articles 34/06 čl. 51 repealed are kept without text
    sequence = [p for p in check_sequence(articles) if p not in ("čl. 6 has no text", "čl. 7 has no text")]
    if sequence:
        raise SystemExit("irregular article sequence:\n  " + "\n  ".join(sequence))
    sha = hashlib.sha256(raw).hexdigest()
    notes = [n.replace("{toc}", TOC_NOTE).replace("{sha256}", sha).replace("{uncertain}", "; ".join(uncertain) or "none")
             for n in NOTES]
    repeal = ("Stupanjem na snagu ovog zakona prestaje da važi Zakon o premjeru i katastru nepokretnosti (“Službeni glasnik "
              "Republike Srpske”, br. 55/03, 46/04 i 67/05) i odredbe čl. 6. i 7. Zakona o održavanju premjera i katastra "
              "zemljišta (“Službeni glasnik Republike Srpske”, broj 19/96).")
    by = "34/06 čl. 51 (Zakon o premjeru i katastru nepokretnosti, in force on the eighth day after 19 April 2006, its čl. 52)"
    FOLDER.mkdir(parents=True, exist_ok=True)
    meta = {
        "title": "Закон о одржавању премера и катастра земљишта",
        "jurisdiction": "rs",
        "rank": "law",
        "gazette": "Službeni glasnik Republike Srpske 19/96, 15/10",
        "published": {"issue": "19/96", "date": "1996-08-26",
                      "source": "the running header of Službeni glasnik Republike Srpske 19/96 on its gazette page "
                                "('Понедељак, 26. августа 1996. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ Број 19 - Страна 819')"},
        "source_urls": [URL, ASSEMBLY_URL, LIST],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": notes,
        "repealed": {a: {"by": by, "footnote": repeal, "kind": "act"} for a in ("čl. 6", "čl. 7")},
    }
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with open(FOLDER / "articles.jsonl", "w", encoding="utf8") as out:
        for article in articles:
            if not article["part"]:
                del article["part"]
            article["paragraphs"] = article.pop("paragraphs")
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{FOLDER.relative_to(ROOT)}: {meta['articles']} articles ({len(log)} edits applied)")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in the act's raw/ folder")
    args = parser.parse_args()
    return build(args.offline)


if __name__ == "__main__":
    sys.exit(main())
