#!/usr/bin/env python3
"""Ingests the FBiH Uredba o prostornim standardima … za sprječavanje stvaranja arhitektonsko-urbanističkih prepreka (MH-847).

  python3 scripts/corpus/fbih_accessibility.py [--offline] [--compare]

Decree of the Government of the Federation, Službene novine Federacije BiH 48/09, with 99/14: the accessibility standards
the cantonal spatial planning laws cite. Source: the Federal Ministry of Spatial Planning (fmpu.gov.ba, Legislativa ›
Uredbe), PDFs of the gazette pages of each act in three language versions; the Bosnian text of 48/09 is on PDF pages
89 to 101 (Croatian 1–13, Serbian 46–58), its annex (drawings, page images) on 102 to 130. 99/14 is applied by amend.py
from scripts/corpus/amendments/fbih-uredba-o-prostornim-standardima.json.

The font of 48/09 (CC-TimesRoman, Identity-H) has no usable ToUnicode table: the text layer gives glyph numbers, 29 below
the ASCII code of the letter, on which the Latin YU font then draws č, ć, đ, š, ž (YU; unlike in yu_font.SIMPLE, W, Q, X, w,
q and x are the letters themselves: "WC", "max.", "110 x 140 cm"). GlyphReader adds the 29. Word spaces are glyphs, so gaps in the kerned lines are not read as spaces.
Lines are joined by their indent. The annex's text and captions are transcribed by hand from the page images
(transcribed/fbih-uredba-o-prostornim-standardima-48-09-prilog.txt).

--compare prints the differences from the Ministry's unofficial consolidated text (a Word file, in Croatian), word by
word; that text is not the source. --offline reads the files in raw/. Python 3 standard library only (and pypdf, vendored).
"""
import argparse
import datetime as dt
import difflib
import html
import io
import json
import re
import sys
import unicodedata
import urllib.parse
import urllib.request
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import pdf_text  # noqa: E402
from fetch_act import ROOT, USER_AGENT, check_sequence, count_articles  # noqa: E402

SLUG = "uredba-o-prostornim-standardima-urbanisticko-tehnickim-uvjetima-i-normativima-za-sprjecavanje-stvaranja-prepreka"
FOLDER = ROOT / "corpus" / "fbih" / SLUG
EDITS = "fbih-uredba-o-prostornim-standardima.json"
ANNEX = "fbih-uredba-o-prostornim-standardima-48-09-prilog.txt"
UPLOADS = "https://fmpu.gov.ba/wp-content/uploads/"
# The server stores the first name with combining diacritics (NFD).
PDF = UPLOADS + "2020/08/" + urllib.parse.quote(unicodedata.normalize(
    "NFD", "Uredba-o-prostornim-standardima-urbanističko-tehničkim-uslovima-i-normativima-za-sprečavanje-stvaranja-"
           "arhitektonsko-urbanističkih-prepreka-za-lica-sa-umanjenim-tjelesnim-mogućnostima-SNFBiH-br-48-09-compressed.pdf"))
AMENDMENT = UPLOADS + "2021/07/" + urllib.parse.quote(
    "Uredba-o-prostornim-standardima-sprečavanje-stvaranja-arhitektonsko-urbanističkih-prepreka-SNFBiH-99-14.pdf")
CONSOLIDATION = UPLOADS + "precisceni/Uredba-o-prostornim-standardima-PT.docx"
PAGES = (89, 101)
COLUMNS = (59.6, 304.7)     # left edges of the two columns

SHIFT = 29                  # glyph number + 29 = ASCII code
YU = dict(zip("~`{}|^@[]\\", "čžšćđČŽŠĆĐ"))
GLYPHS = {"b": "`", "o": "– "}   # glyphs outside that rule: ž, and the dash of the single list item of čl. 62

# Words the text layer breaks: (as extracted, as printed).
WORDS = [("arhitekton sko", "arhitektonsko"), ("sprje čavati", "sprječavati"), ("šal ter", "šalter"),
         ("Šal ter", "Šalter"), ("ho tel", "hotel"), ("hos tel", "hostel"), ("mo tel", "motel"), ("park ing", "parking"),
         ("Park ing", "Parking"), ("apartman skih", "apartmanskih"), ("da tum", "datum"), ("stu pa", "stupa"),
         ("URBANISTI ČKIH", "URBANISTIČKIH"), ("urbanističko- tehnički", "urbanističko-tehnički"),
         ("stambeno- poslovne", "stambeno-poslovne")]

TITLE = re.compile(r"(I{1,3}|IV|V|VI|VII|[ABC])\. [A-ZČĆŠŽĐ]{3}")
ITEM = re.compile(r"(\d+\) |\d+\. [^\W\d]|[ABC]\. |– )")
LABEL = re.compile(r"^(\d+[.)]|[ABC]\.)(?=[^\W\d])")
# Lines without an item's label that belong to the paragraph before them: a sentence inside an item, the parts of
# the design a list is divided by (čl. 56, 57) and the form of the stamp (čl. 58).
INSIDE = re.compile(r"(Referentne grupe osoba|u (arhitektonskom|građevinskom|elektro)\b.*:$|"
                    r"OVAJ PROJEKAT|Naziv pravnog lica|Broj:|Mjesto i datum|Pečat pravnog lica)")


class ShiftedFont:
    """A font whose text layer gives glyph numbers: get_unicode_characters returns the letters they stand for."""

    def __init__(self, font):
        self._font = font

    def __getattr__(self, name):
        return getattr(self._font, name)

    def get_unicode_characters(self, codes):
        out = []
        for text in self._font.get_unicode_characters(codes):
            letters = ""
            for c in text:
                if c in GLYPHS:
                    letters += GLYPHS[c]
                elif 3 <= ord(c) <= 97:
                    letters += chr(ord(c) + SHIFT)
                else:
                    raise SystemExit(f"glyph not known: {c!r}")
            out.append(letters)
        return out


class GlyphReader(pdf_text.PageReader):
    def font(self, resources, name):
        found = super().font(resources, name)
        if found is None or not found[0].startswith("CC-Times"):
            return found
        return found[0], ShiftedFont(found[1])


def fetch(url: str) -> bytes:
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=300) as response:
        return response.read()


def raw_file(name: str, url: str, offline: bool) -> bytes:
    path = FOLDER / "raw" / name
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(fetch(url))
    return path.read_bytes()


def printed_lines(raw: bytes) -> list[str]:
    """The Bosnian text, one paragraph, list item or title per line; centred lines start with '@ '."""
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    interpreter = GlyphReader(reader)
    out: list[str] = []
    for number in range(PAGES[0], PAGES[1] + 1):
        baseline = None
        for line in pdf_text.to_lines(interpreter.page(reader.pages[number - 1]), space_gap=9):
            if line.y > 735:        # the running header
                continue
            text = "".join(YU.get(c, c) for c in pdf_text.unmark(line.text))
            text = LABEL.sub(r"\1 ", text)
            indent = line.x0 - COLUMNS[line.x0 >= 300]
            same_row = baseline is not None and abs(line.y - baseline[0]) < 1 and line.x0 >= baseline[1] - 10
            baseline = (line.y, line.x1)
            starts = (10 < indent < 20 or line.size > 10 or (indent < 5 and TITLE.match(text))
                      or (indent >= 20 and (re.match(r"\d+\) ", text) or INSIDE.match(text))))
            if same_row and out:                    # a line the page draws in two pieces
                out[-1] += ("" if text[0] in ",." else " ") + text
            elif indent > 50:
                out.append("@ " + text)
            elif starts or not out or out[-1].startswith("@ "):
                out.append(text)
            elif out[-1].endswith(" -"):            # a word divided at the line end
                out[-1] = out[-1][:-2] + text
            elif out[-1].endswith("-"):             # a compound's own hyphen
                out[-1] += text
            else:
                out[-1] += " " + text
    text = re.sub(r" ?_{5,}", "", "\n".join(re.sub(r"\s+", " ", x).strip() for x in out))
    for old, new in WORDS:
        text, count = re.subn(r"(?<!\w)" + re.escape(old) + r"(?!\w)", new, text)
        if not count:
            raise SystemExit(f"broken word not found: {old!r}")
    return text.split("\n")


def split(lines: list[str]) -> list[dict]:
    first = lines.index("@ Član 1.")
    if not lines[0].startswith("Na osnovu čl. 8. stav 1. i 112. stav 4.") or lines[1] != "@ UREDBU":
        raise SystemExit("opening of the decree not as expected")
    articles: list[dict] = [{"article": "preambula", "paragraphs": [lines[0]]}]
    part, section = "I. OPĆE ODREDBE", ""
    if lines[first - 1] != part:
        raise SystemExit("first chapter title not found")
    for line in lines[first:]:
        if line.startswith("@ Premijer"):
            break
        m = re.fullmatch(r"@ Član (\d+)\.", line)
        if m:
            entry = {"article": f"čl. {m[1]}", "part": part}
            if section:
                entry["section"] = section
            entry["paragraphs"] = []
            articles.append(entry)
            continue
        if TITLE.match(line):
            if line[0] in "ABC":
                section = line
            else:
                part, section = line, ""
            continue
        entry = articles[-1]
        if not entry["paragraphs"] and "heading" not in entry and (
                line.startswith("@ ") or line in HEADINGS):
            entry["heading"] = line.removeprefix("@ ")
        elif line.startswith("@ "):
            raise SystemExit(f"centred line inside {entry['article']}: {line!r}")
        elif entry["paragraphs"] and (ITEM.match(line) or INSIDE.match(line)):
            entry["paragraphs"][-1] += "\n" + line
        else:
            entry["paragraphs"].append(line)
    last = articles[-1]["paragraphs"]
    last[-1], cut = re.subn(r" V broj 502/09 16\. jula 2009\. godine Sarajevo$", "", last[-1])
    if cut != 1:
        raise SystemExit("signature line not found")
    return articles


# Titles set over the width of the column, not centred by indent.
HEADINGS = {"Induktivna petlja ili transmisijski obruč", "Orijentacioni plan za kretanje u građevini",
            "Unapređenje pristupačnosti građevina", "Iznimno odstupanje od propisanih uvjeta pristupačnosti"}


def annex() -> dict:
    """The entry "Prilog": the annex's text and captions, a list joined to its lead-in, the 25 signs to 'Slika 1.'."""
    text = (HERE / "transcribed" / ANNEX).read_text(encoding="utf8")
    lines = [x for x in text.splitlines() if x and not x.startswith(("#", "=== "))]
    paragraphs: list[str] = []
    for line in lines[2:]:
        if line.startswith("– "):
            paragraphs[-1] += "\n" + line
        else:
            paragraphs.append(line)
    signs = [int(m[1]) for p in paragraphs if (m := re.match(r"Slika 1\.(\d+)\.:", p))]
    figures = [int(m[1]) for p in paragraphs if (m := re.match(r"Slika (\d+)\. –", p))]
    if signs != list(range(1, 26)) or figures != list(range(2, 42)):
        raise SystemExit("captions of the annex not in sequence")
    return {"article": "Prilog", "heading": lines[1], "paragraphs": paragraphs}


NOTES: list[str] = [
    "Decree of the Government of the Federation of BiH (Vlada Federacije), Službene novine Federacije BiH 48/09, V broj "
    "502/09 of 16. 7. 2009, made under čl. 8 st. 1 and čl. 112 st. 4 of the Zakon o prostornom planiranju i korištenju "
    "zemljišta na nivou Federacije BiH; in force on the eighth day after publication (čl. 68). It replaced the decree "
    "10/04 (čl. 67). The cantonal spatial planning and building laws cite it for accessibility.",
    "Text (MH-847): the Federal Ministry of Spatial Planning's PDF of the gazette pages of 48/09 (fmpu.gov.ba, Legislativa "
    "› Uredbe; 130 PDF pages, the text and the annex in the Croatian, Serbian and Bosnian versions). The Bosnian version "
    "is taken (PDF pages 89 to 130, gazette pages from 127). Its fonts give glyph numbers instead of letters; the recipe "
    "decodes them. Words the text layer breaks inside a line ('šal ter', 'park ing') are put together (WORDS in the "
    "recipe); a space is set after the label of a list item. The title of the Serbian and Croatian versions differs in "
    "words ('osobe sa smanjenim tjelesnim mogućnostima', 'lica sa umanjenim tjelesnim mogućnostima').",
    "Annex: čl. 3 makes the 'prilog' an integral part of the decree. It is printed as page images: 25 signs (Slika 1.1 to "
    "1.25) and drawings (Slika 2 to 41). The entry 'Prilog' holds its text and captions, transcribed by hand; the drawings "
    "and the dimensions written in them are not in the text. The form of the stamp of čl. 58 st. 3 'u prilogu' is printed "
    "in čl. 58 itself.",
    "Layout: the decree numbers no paragraph and cites its paragraphs by position ('iz stava 2. ovoga člana'), its list "
    "items as 'tačka' or 'alineja', as here. Lists divided by parts of the design (čl. 56, 57: 'u arhitektonskom projektu:') "
    "are one paragraph with their lead-in; the groups '1.' to '16.' of čl. 44 st. 1 hold lists '1)', '2)', ….",
    "Not an official consolidated text: 48/09 with 99/14 (only the fines of čl. 60 to 63) applied by amend.py. 99/14 replaces "
    "a number ('7.000,00') by words that repeat the currency ('7.000,00 KM do 10.000,00 KM'); the 'KM' printed after the "
    "number is taken as replaced with it ('7.000,00. KM' in čl. 60 st. 1). In čl. 63 st. 2 99/14 čl. 4 replaces 'broj: "
    "\"1.000,00 KM\"', but 48/09 prints 1.500,00 KM there in all three language versions; the paragraph has no other number, "
    "so the range 1.000,00 KM to 5.000,00 KM is read in its place, as the Ministry's unofficial consolidation has it.",
    "Compared word by word with the Ministry's unofficial consolidated text (--compare), which follows the Croatian version "
    "and differs from the Bosnian in vocabulary throughout. Differences in substance between the versions of 48/09: čl. 60 "
    "st. 1 cites 'članom 65. st. 1. i 2.' (Bosnian, Serbian; the Croatian 'člankom 64 st. 1. i 2.'; čl. 65 sets the "
    "deadlines); čl. 18 st. 1 tač. 8 sets the flush control at 70 cm or a sensor (missing in the consolidation).",
    "Left as printed: stray numbers inside čl. 17 st. 1 tač. 3 ('za 4) savladavanje') and čl. 18 st. 1 tač. 20 ('20) "
    "dozvoljeno'); '(za 900, 1800)' in čl. 10 st. 2 tač. 4 (90° and 180°, the degree sign lost); 'u rasponu visine od 45 od "
    "50 cm' (19); 'iz čl. 1. i 3.' for paragraphs (26 st. 4); "
    "'iz č. 16.' (44); 'jednog WC- za' (49); 'stava 1. ovoga članka' (53); 'projekata iz čl. 55. do 58.' in čl. 58 itself, for "
    "čl. 55 to 57; 'člana 5. stav 1. tačke 1.' (49), where the list is in st. 2. Misprints kept: 'slabovidim' (4), 'elekto', "
    "'portafon' (15), 'pristupačn' (27), 'najviše180' (35), 'Rasksnica', 'člaka' (43), 'umanjenim tjelesnih "
    "mogućnosti' (62), 'realiziciju' (66).",
    "Amendments: the act lists of Službene novine Federacije BiH 2009–2026 (gazette_toc.py --match PREPREK --match BARIJER "
    "--match 'PROSTORNIM STANDARD', read 2026-12-22, MH-847) list 99/14 (5. 12. 2014) and no later act amending or repealing "
    "the decree. The site's list of 48/09 shows six acts and leaves this decree out, so the lists are not proof that nothing is "
    "missing; the Ministry's page of decrees also shows 48/09 and 99/14 only.",
]
PUBLISHED = {"issue": "48/09", "date": "2009-07-27", "source": "the header of the gazette pages ('Broj 48 – Stranica …, "
             "Ponedjeljak, 27. 7. 2009.') and the issue list on sluzbenilist.ba (gazette_toc.py, MH-847)"}


def build(offline: bool) -> None:
    articles = split(printed_lines(raw_file("48-09.pdf", PDF, offline)))
    problems = check_sequence(articles)
    if problems or count_articles(articles) != 68:
        raise SystemExit(f"irregular article sequence: {problems}")
    amendment = "\n".join(pdf_text.pdf_lines(raw_file("99-14.pdf", AMENDMENT, offline)))
    edits = json.loads((HERE / "amendments" / EDITS).read_text(encoding="utf8"))
    for edit in edits:
        if f'"{edit["new"]}"' not in amendment:
            raise SystemExit(f"99/14 does not print {edit['new']!r}")
    log = amend.apply(articles, edits)
    articles.append(annex())
    meta = {
        "title": "Uredba o prostornim standardima, urbanističko-tehničkim uvjetima i normativima za sprječavanje stvaranja "
                 "arhitektonsko-urbanističkih prepreka za osobe sa umanjenim tjelesnim mogućnostima",
        "jurisdiction": "fbih",
        "rank": "bylaw",
        "gazette": "Službene novine Federacije BiH 48/09, 99/14",
        "source_urls": [PDF, AMENDMENT, "https://fmpu.gov.ba/legislativa/uredbe/", CONSOLIDATION],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "paragraphs_by_position": True,
        "articles": count_articles(articles),
        "notes": NOTES + [f"Amendments applied (edits in scripts/corpus/amendments/{EDITS}): " + "; ".join(log) + "."],
        "published": PUBLISHED,
    }
    FOLDER.mkdir(parents=True, exist_ok=True)
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{SLUG}: {meta['articles']} articles, {len(log)} edits")


def words(text: str) -> list[str]:
    return re.findall(r"\w+|[^\w\s–\-„“”\"']", text)


def compare(offline: bool) -> None:
    """Prints where the rebuild and the Ministry's unofficial consolidation differ, word by word."""
    path = FOLDER / "raw" / "consolidation.docx"
    if not offline or not path.exists():
        raw_file("consolidation.docx", CONSOLIDATION, False)
    with zipfile.ZipFile(path) as z:
        document = z.read("word/document.xml").decode("utf8")
    current, by_article = "", {}
    for p in re.findall(r"<w:p[ >].*?</w:p>", document, re.S):
        line = "".join(html.unescape(t) if t else " "
                       for t in re.findall(r"<w:t(?: [^>]*)?>([^<]*)</w:t>|<w:(?:tab|br)/>", p)).strip()
        m = re.match(r"Članak (\d+)\.", line)
        if m:
            current = "čl. " + m[1]
            by_article[current] = []
        elif current and line:
            by_article[current].append(line)
    articles = [json.loads(line) for line in (FOLDER / "articles.jsonl").read_text(encoding="utf8").splitlines()]
    for a in articles[1:-1]:
        ours, other = words("\n".join(a["paragraphs"])), words("\n".join(by_article.get(a["article"], [])))
        for op, i, j, k, m in difflib.SequenceMatcher(None, other, ours, autojunk=False).get_opcodes():
            if op != "equal":
                print(f"{a['article']}: {' '.join(other[i:j])!r} -> {' '.join(ours[k:m])!r} "
                      f"(after {' '.join(ours[max(0, k - 4):k])!r})")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    parser.add_argument("--compare", action="store_true", help="print the differences from the Ministry's unofficial "
                                                               "consolidation (after a build)")
    args = parser.parse_args()
    if args.compare:
        compare(args.offline)
    else:
        build(args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
