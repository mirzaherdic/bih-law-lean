#!/usr/bin/env python3
"""Ingests the FBiH Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata (MH-751).

  python3 scripts/corpus/fbih_planning_methodology.py [--offline] [--compare]

Decree of the Government of the Federation, Službene novine Federacije BiH 63/04, with 50/07 and 84/10. The cantonal
spatial planning laws leave the content and preparation of planning documents to it. Source: the Federal Ministry of
Spatial Planning (fmpu.gov.ba, Legislativa › Uredbe), one PDF of the gazette pages of the three acts, each in the
Croatian, Bosnian and Serbian versions; the Bosnian text is taken. The pages are set in the Latin YU font
(yu_fonts.py: CC-TimesRoman, latin-yu; the Serbian text in Times-C, cyrillic-yu, not used), decoded by yu_font.decode.
50/07 and 84/10 are applied by amend.py from scripts/corpus/amendments/fbih-<slug>.json.

The text layer breaks words where the typesetter kerned or hyphenated them inside a line ('Pro gram', 'infrastru -
kture'). WORDS puts them together: each entry is one broken spelling of the page. --compare prints the differences
between the rebuild and the Ministry's unofficial consolidated text (a Word file), word by word; that text is not
the source. --offline re-splits the PDF in raw/. Python 3 standard library only (and the vendored pypdf).
"""
import argparse
import datetime as dt
import difflib
import html
import json
import re
import sys
import urllib.parse
import urllib.request
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import pdf_text  # noqa: E402
from fetch_act import ROOT, USER_AGENT, check_sequence, count_articles  # noqa: E402
from yu_font import decode, decode_counts  # noqa: E402

SLUG = "uredba-o-jedinstvenoj-metodologiji-za-izradu-planskih-dokumenata"
UPLOADS = "https://fmpu.gov.ba/wp-content/uploads/"
PDF = UPLOADS + urllib.parse.quote("2023/07/Uredba-o-jedinstvenoj-metodologiji-za-izradu-dokumenata-prostornog-"
                                   "uređenja-SNFBiH-br-63-04-50-07-84-10.pdf")
CONSOLIDATION = UPLOADS + "precisceni/Uredba_o_jedinstvenoj_metodologiji_za_izradu_planskih_dokumenata-PT.docx"
EDITS = f"fbih-{SLUG}.json"
FOLDER = ROOT / "corpus" / "fbih" / SLUG

START = "Na osnovi člana 8. stav 2. Zakona o prostornom uređenju"
END = "Ova uredba stu pa na snagu osmog dana od dana objavljivanja"

# Words the text layer breaks: (as extracted, as printed). A hyphen kept here is one the page prints.
WORDS = [
    ("Pro - gram", "Program"), ("Pro gram", "Program"), ("pro gramiranje", "programiranje"), ("pro gram", "program"),
    ("pe - riod", "period"), ("pe riod", "period"), ("stu pa", "stupa"), ("stan dard", "standard"),
    ("pol ja", "polja"), ("Ur bana", "Urbana"), ("ur bana", "urbana"), ("ma rine", "marine"),
    ("min i - mum", "minimum"), ("min i mum", "minimum"), ("for mat", "format"), ("elab o rate", "elaborate"),
    ("Orig i nal", "Original"), ("regiona - lnih", "regionalnih"), ("hidro meteo - ro lo ški", "hidrometeorološki"),
    ("zdra vstvenu", "zdravstvenu"), ("kulturno- historijskog", "kulturno-historijskog"),
    ("vodo - privre dna", "vodoprivredna"), ("doku - mentacija", "dokumentacija"),
    ("police - ntričnom", "policentričnom"), ("vodosna - bdijevanje", "vodosnabdijevanje"),
    ("dokumentima/ strategijama", "dokumentima/strategijama"), ("prosto - rnog", "prostornog"),
    ("prosto - rnih", "prostornih"), ("etapu -period", "etapu - period"), ("na - slije đa", "naslijeđa"),
    ("infrastru - kture", "infrastrukture"), ("infrastru - ktura", "infrastruktura"),
    ("infrastru - kturu", "infrastrukturu"), ("infra strukturu", "infrastrukturu"),
    ("usmje ra - va njem", "usmjeravanjem"), ("ko mu nalnog", "komunalnog"), ("djela tno - sti", "djelatnosti"),
    ("obno - vljivih", "obnovljivih"), ("sposo - bno stima", "sposobnostima"), ("sposo - bnostima", "sposobnostima"),
    ("sposobno - stima", "sposobnostima"), ("norma - tivima", "normativima"), ("odgova raju - ćem", "odgovarajućem"),
    ("upotre - bne", "upotrebne"), ("šumskoprivrednih", "šumsko-privrednih"), ("podze - mne", "podzemne"),
    ("akumu - lacije", "akumulacije"), ("regu lacije", "regulacije"), ("rekultiva - ciju", "rekultivaciju"),
    ("konsu - ltacija", "konsultacija"), ("prihva - ćene", "prihvaćene"), ("Federa - cije", "Federacije"),
    ("ce - ntrom", "centrom"), ("zemlji - šta", "zemljišta"), ("zemlji - šno", "zemljišno"),
    ("saobra - ćajnog", "saobraćajnog"), ("saobraća - jnog", "saobraćajnog"), ("saobraća - jnice", "saobraćajnice"),
    ("fu nkci - onalno", "funkcionalno"), ("urba - nih", "urbanih"), ("kanaliza - cije", "kanalizacije"),
    ("po dru čja", "područja"), ("podru - čja", "područja"), ("povezi - vanje", "povezivanje"),
    ("komuna - lnom", "komunalnom"), ("robno- transpo - rtni", "robno-transportni"), ("obje - kti", "objekti"),
    ("hidro - me teorološki", "hidrometeorološki"), ("geolo ški za - vod", "geološki zavod"),
    ("podata ka,katastarskih", "podataka,katastarskih"), ("kana - li zacija", "kanalizacija"),
    ("prilago- đavanje", "prilagođavanje"), ("površi - na", "površina"),
    ("inženjersko- geo - lo ške", "inženjersko-geološke"), ("kara kte ristike", "karakteristike"),
    ("poljopri - vrednom", "poljoprivrednom"), ("prima - rnih", "primarnih"), ("posto - jećom", "postojećom"),
    ("nume - racijom", "numeracijom"), ("gradskog/ općinskog", "gradskog/općinskog"),
    ("prostora/ površina", "prostora/površina"), ("one - mogući", "onemogući"), ("pokaza - teljima", "pokazateljima"),
    ("– -površine", "– površine"), ("1: 25 000", "1:25 000"),
]

# A new paragraph or list title the text layer runs on after a list item with no full stop (first line indented).
SPLITS = ["Osim navedenog u prethodnom stavu", "Osnovom prostornog razvoja privredne javne infrastrukture usmjerava",
          "Osnovom prostornog razvoja okoline, odnosno", "Stanovanje:", "Saobraćaj i telekomunikacije:",
          "Mjere zaštite stanovnika i materijalnih dobara od prirodnih i ljudskim djelovanjem izazvanih nepogoda i "
          "katastrofa i ratnih djelovanja u skladu sa Zakonom o zaštiti i spašavanju ljudi i materijalnih dobara od "
          "prirodnih i drugih nesreća i drugim propisima:",
          "Mjere zaštite prava lica sa smanjenim tjelesnim sposobnostima u skladu", "Osim sadržaja iz stava 1.",
          "U slučaju nepostojanja potrebnih podataka"]
# Lines that go on the line before them: a sentence broken after an abbreviation or a number at a line end.
JOIN = re.compile(r"^(\d{1,2}\. ?[a-zA-Z]|Zakona o prostornom uređenju|utvrđenim gabaritom|Složene oznake i oznake|"
                  r"Digitalni prostorni podaci vode se|Uputstvo o obaveznoj)")

POSEBAN = "POSEBAN SADRŽAJ PROSTORNIH PLANOVA"
OSNOVNI = "OSNOVNI SADRŽAJ I DOKUMENTACIJA PROSTORNOG PLANA"
GRADSKI = "URBANISTIČKI PLAN"
DETALJNI = "DETALJNI PLANOVI PROSTORNOG UREĐENJA"
PARTS = {1: "I - OPĆE ODREDBE", 10: "II- SADRŽAJ DOKUMENATA PROSTORNOG UREĐENJA", 73: "III - KARTOGRAFSKI PRIKAZI",
         74: "IV - OBLICI DOKUMENATA PROSTORNOG UREĐENJA SA STANDARDOM ELABORATA DOKUMENATA PROSTORNOG UREĐENJA",
         79: "V - OBAVEZNI PROSTORNI POKAZATELJI", 80: "VI - PRIJELAZNE I ZAVRŠNE ODREDBE"}
SECTIONS = {1: [], 10: [OSNOVNI], 12: [OSNOVNI, "a) Postupak pripreme i izrade Prostorne osnove"],
            18: [OSNOVNI, "b) Postupak izrade prednacrta, nacrta i prijedloga Prostornog plana"], 27: [POSEBAN],
            28: [POSEBAN, "a) Prostorni plan Federacije BiH"], 31: [POSEBAN, "b) Prostorni plan kantona"],
            37: [POSEBAN, "c) Prostorni plan područja posebnih obilježja Federacije/kantona"],
            40: [POSEBAN, "d) Prostorni plan Grada"], 45: [GRADSKI], 47: [GRADSKI, "a) Prostorna osnova"],
            48: [GRADSKI, "b) Izrada prednacrta, nacrta i prijedloga Urbanističkog plana"], 56: [DETALJNI],
            57: [DETALJNI, "1) Regulacioni plan"],
            58: [DETALJNI, "1) Regulacioni plan", "a) Postupak pripreme i izrade Urbanističke osnove"],
            62: [DETALJNI, "1) Regulacioni plan", "b) Izrada prednacrta, nacrta i prijedloga Regulacionog plana"],
            69: [DETALJNI, "2) Urbanistički projekat"], 73: [], 75: ["1) Analogni oblik"], 78: ["2) Digitalni oblik"],
            79: []}
TITLE_LINES = {x for v in SECTIONS.values() for x in v} | {
    "II- SADRŽAJ DOKUMENATA PROSTORNOG UREĐENJA", "OSNOVNI SADRŽAJ I DOKUMENTACIJA", "PROSTORNOG PLANA",
    "I - OPĆE ODREDBE", "III - KARTOGRAFSKI PRIKAZI", "IV - OBLICI DOKUMENATA PROSTORNOG UREĐENJA",
    "SA STANDARDOM ELABORATA DOKUMENATA", "PROSTORNOG UREĐENJA", "V - OBAVEZNI PROSTORNI POKAZATELJI",
    "VI - PRIJELAZNE I ZAVRŠNE ODREDBE"}
# Paragraphs whose list has group titles ('Stanovništvo:', 'Tekstualni dio:'): everything from the line that starts
# so to the line that starts the next paragraph (None: the end of the article) is one paragraph, as the decree cites
# it ('sadržaja navedenog u članu 21. stav 2.', the whole list).
GROUPED = {21: ("Za projekciju prostornog razvoja", "Obim i nivo obrade"), 32: ("Projekcija prostornog uređenja", None),
           41: ("Projekcija prostornog uređenja", None),
           51: ("Za projekciju urbanog uređenja", "Ovisno o specifičnosti"),
           70: ("Urbanistički projekat koji se radi", None), 79: ("Način korištenja i uređenja", None)}
ITEM = re.compile(r"^(– |\d\) |[a-z]\) )")


def fetch(url: str) -> bytes:
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=90) as response:
        return response.read()


def raw_file(name: str, url: str, offline: bool) -> bytes:
    path = FOLDER / "raw" / name
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(fetch(url))
    return path.read_bytes()


def base_lines(encoded: list[str]) -> list[str]:
    """The Bosnian text of 63/04, one paragraph, list item or title per line, words put together."""
    lines = [decode(line) for line in encoded]
    start = next(i for i, line in enumerate(lines) if line.startswith(START))
    end = next(i for i, line in enumerate(lines) if i > start and line.startswith(END))
    text = "\n".join(lines[start:end + 1])
    text = text[:text.index(" V broj 514/04")]
    for old, new in WORDS:
        found = len(re.findall(r"(?<!\w)" + re.escape(old), text))
        if not found:
            raise SystemExit(f"broken word not found: {old!r}")
        text = re.sub(r"(?<!\w)" + re.escape(old), new, text)
    for words in SPLITS:
        text, n = re.subn(r"(?<=[,\w]) (?=" + re.escape(words) + ")", "\n", text)
        if not n:
            raise SystemExit(f"run-on line not found: {words!r}")
    out: list[str] = []
    for line in text.split("\n"):
        line = re.sub(r"\s+", " ", line).strip().replace("uređenju .", "uređenju.")
        if JOIN.match(line) and not re.match(r"^\d\) ", line):
            out[-1] += " " + line
        else:
            out.append(line)
    return out


def split(lines: list[str]) -> list[dict]:
    first = lines.index("Član 1.")
    if lines[1:4] != ["UREDBU", "O JEDINSTVENOJ METODOLOGIJI ZA IZRADU", "DOKUMENATA PROSTORNOG UREĐENJA"]:
        raise SystemExit("title of the decree not as expected")
    articles: list[dict] = [{"article": "preambula", "paragraphs": [lines[0]]}]
    seen_titles = set(lines[4:first])
    number, part, section, grouped = 0, "", [], False
    for line in lines[first:]:
        m = re.fullmatch(r"Član (\d+)\.", line)
        if m:
            number = int(m.group(1))
            part, section = PARTS.get(number, part), SECTIONS.get(number, section)
            entry = {"article": f"čl. {number}", "part": part}
            if section:
                entry["section"] = " / ".join(section)
            entry["paragraphs"] = []
            articles.append(entry)
            grouped = False
            continue
        if line in TITLE_LINES:
            seen_titles.add(line)
            continue
        paragraphs = articles[-1]["paragraphs"]
        opening, closing = GROUPED.get(number, (None, None))
        if opening and line.startswith(opening):
            grouped = True
            paragraphs.append(line)
        elif closing and line.startswith(closing):
            grouped = False
            paragraphs.append(line)
        elif paragraphs and (grouped or ITEM.match(line)):
            paragraphs[-1] += "\n" + line
        else:
            paragraphs.append(line)
    missing = TITLE_LINES - seen_titles - {OSNOVNI}
    if missing:
        raise SystemExit(f"titles not found on the page: {sorted(missing)}")
    return articles


NOTES: list[str] = [
    "Decree of the Government of the Federation of BiH (Vlada Federacije), Službene novine Federacije BiH 63/04, signed "
    "7. 10. 2004 (V broj 514/04) under čl. 8 st. 2 of the Zakon o prostornom uređenju 52/02, in force on the eighth day "
    "after publication (čl. 81). It sets the procedure of preparing and making planning documents and their content at "
    "every level of planning in the Federation (čl. 1). 50/07 čl. 1 renamed it from 'Uredba o jedinstvenoj metodologiji "
    "za izradu dokumenata prostornog uređenja'; some cantonal laws still cite the first title.",
    "Text (MH-751): the Federal Ministry of Spatial Planning's PDF of the gazette pages of 63/04, 50/07 and 84/10 "
    "(fmpu.gov.ba, Legislativa › Uredbe), each act in the Croatian, Bosnian and Serbian versions. The Bosnian version is "
    "taken; the Croatian and Serbian ones were not compared. Words the text layer breaks inside a line ('Pro gram', "
    "'infrastru - kture') are put together (WORDS in the recipe). The signatures and the acts printed beside the decree "
    "are left out. čl. 76 names 'oznake koje su označene u prilogu' and graphic indicators 'dati ovom Uredbom': the PDF "
    "holds no annex, so none is ingested, and whether the gazette printed one could not be checked.",
    "Layout: the decree numbers no paragraph and cites its paragraphs by position ('člana 24. stav 2. alineja 1.'), as "
    "here. A list with group titles ('Stanovništvo:', 'Tekstualni dio:') is one paragraph with its lead-in (čl. 21 st. 2, "
    "32, 41, 51 st. 1, 70, 79 st. 2), as the decree itself cites 'sadržaja navedenog u članu 21. stav 2.'.",
    "Not an official consolidated text: 63/04 with 50/07 and 84/10 applied by amend.py. The result was compared word by "
    "word with the Ministry's unofficial consolidated text (--compare). Beyond spelling, punctuation, abbreviations and "
    "titles, the two differ in these places, where the amending decree is followed: čl. 16 st. 11 'Nosilac pripreme "
    "usvaja' (50/07 čl. 7; the consolidation 'Nosilac priprema i usvaja'); čl. 42 st. 3 'povezivanje općine i naselja', "
    "'infrastrukture u općini' and the sub-title 'd) Prostorni plan Općine' (84/10 čl. 4; the consolidation keeps "
    "'grada', 'gradu', 'Grada'); čl. 56 st. 2 'detaljnih planskih dokumenata' (84/10 čl. 10; the consolidation keeps "
    "'detaljnih planova prostornog uređenja').",
    "Readings of the amending decrees: 50/07 čl. 2 replaces 'dokumenti prostornog uređenja' by 'planski dokumenti' in "
    "every case form in čl. 1 to 9 and 73 to 79 only: the titles of chapters II and IV and the other articles (čl. 10, "
    "15, 32, 41, 47, 52, 80) keep the old words, and the misprints 'dokumeti', 'dokumet', 'dokumetu' (čl. 74, 75) go with "
    "the replaced words. 50/07 čl. 3 quotes the new title of the law in the nominative; it is put in the genitive the "
    "sentence needs ('člana 24. Zakona o prostornom planiranju …'). 50/07 čl. 5 quotes '(i/ili Savjet plana)', printed "
    "'(i / ili Savjet plana)'. 50/07 čl. 9 quotes '15. stav 1. i 2.', printed '15. st. 1. i 2.'; the new words are taken "
    "as quoted. 50/07 čl. 8 made the periods of čl. 23 st. 4 and 5 four years; 84/10 čl. 2 returned st. 4 to "
    "'dvogodišnji' and left st. 5. 84/10 čl. 1 quotes 'br. 39/03', printed 'broj 39/03'. 84/10 čl. 4 replaces the word "
    "'grada' by 'općine' in the case each place needs; the adjective 'gradski' stays. 84/10 čl. 10 quotes the new item "
    "of čl. 56 without a comma; one is put as after the other items. 84/10 čl. 11 prints '56d.' without 'Član'.",
    "Left as printed though no longer fitting (no amending decree changed them): čl. 27 cites čl. 7 and 9 to 18 of the "
    "'Zakon o prostornom uređenju'; čl. 24 st. 1, 51, 53, 59, 60 and 66 cite the Uredba on barriers 10/04, which 48/09 "
    "replaced; čl. 73 st. 1 cites 'čl. 69 do 74. ove uredbe'; čl. 7 st. 3 'iz stava 1.'; čl. 19 'tri dijela' before four "
    "items; čl. 72 st. 3 'Urbanističkog plana' in the article on the urban project. Misprints kept: 'nanjamnje', "
    "'utvđeno' (čl. 8), 'prihavćene', 'testualni' (10), 'djeltnosti', 'sinteteznog' (13), 'prespektive' (14), "
    "'vijednosti' (24), 'infrastruktrurnu' (32, 41), 'infrastrukturne', 'entieta' (34), 'kluturne' (34, 42), 'navednog' (35, "
    "43), 'urbanističe' (35, 43), 'utrvđivanju' (37), 'infrastukture' (51), 'Urbnanističkog' (52), 'izagrađenim' (53), "
    "'utjicaj' (60), 'gabartima' (65), 'Analgni' (75), 'Odgovormo' (77), 'karografski' (78).",
    "Amendments: the act lists of Službene novine Federacije BiH 2004–2026 (gazette_toc.py --match METODOLOGIJ --match "
    "'PLANSKIH DOKUMEN', read 2026-12-22, MH-751) list 63/04 (12. 11. 2004), 50/07 (25. 7. 2007) and 84/10 (15. 12. 2010) "
    "and no later act amending or repealing it (issues 2012/072, 2018/090, 2019/059, 2019/061, 2022/004 and 2022/005 "
    "list no act and stay unchecked). The Ministry's page of decrees lists the same three.",
]
PUBLISHED = {"issue": "63/04", "date": "2004-11-12", "source": "the act list of Službene novine Federacije BiH 63/04 "
             "[12.11.2004.] on sluzbenilist.ba (gazette_toc.py, MH-751)"}


def build(offline: bool) -> None:
    raw = raw_file("63-04_50-07_84-10.pdf", PDF, offline)
    encoded = pdf_text.pdf_lines(raw)
    lines = base_lines(encoded)
    articles = split(lines)
    problems = check_sequence(articles)
    if problems or count_articles(articles) != 81:
        raise SystemExit(f"irregular article sequence: {problems}")
    log = amend.apply(articles, json.loads((HERE / "amendments" / EDITS).read_text(encoding="utf8")))
    counts = decode_counts("\n".join(encoded))
    meta = {
        "title": "Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata",
        "jurisdiction": "fbih",
        "rank": "bylaw",
        "gazette": "Službene novine Federacije BiH 63/04, 50/07, 84/10",
        "source_urls": [PDF, "https://fmpu.gov.ba/legislativa/uredbe/", CONSOLIDATION],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": NOTES + [
            "Latin YU font decoded (yu_font.decode), counts over the whole PDF: "
            + ", ".join(f"'{k}' {v}×" for k, v in counts.items() if v) + ".",
            f"Amendments applied (edits in scripts/corpus/amendments/{EDITS}): " + "; ".join(log) + "."],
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
    theirs: list[str] = []
    for p in re.findall(r"<w:p[ >].*?</w:p>", document, re.S):
        text = "".join(html.unescape(t) if t else " "
                       for t in re.findall(r"<w:t(?: [^>]*)?>([^<]*)</w:t>|<w:(?:tab|br)/>", p)).strip()
        if text:
            theirs.append(text)
    articles = [json.loads(line) for line in (FOLDER / "articles.jsonl").read_text(encoding="utf8").splitlines()]
    current, by_article = "", {}
    for line in theirs:
        m = re.fullmatch(r"Član (\d+[a-z]?)\.", line)
        if m:
            current = "čl. " + m.group(1)
            by_article[current] = []
        elif current:
            by_article[current].append(line)
    for a in articles[1:]:
        ours = words(re.sub(r"(?m)^(\d\)|[a-z]\)) ", "", "\n".join(a["paragraphs"])))
        other = words("\n".join(by_article.get(a["article"], [])))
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
