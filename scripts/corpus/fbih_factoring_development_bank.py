#!/usr/bin/env python3
"""Ingests two FBiH laws on financial institutions and the Government's decree on supervising one of them (MH-3153).

  python3 scripts/corpus/fbih_factoring_development_bank.py [--offline] [--compare]

  zakon-o-faktoringu           14/16, 74/20: the Federal Ministry of Finance's unofficial consolidated text (Word file).
  zakon-o-razvojnoj-banci-…    37/08: the Government's old register of laws (HTML), no amendment.
  uredba-o-kriterijima-i-…     96/26: the gazette's own pages (PDF with a text layer) on the Banking Agency's site.

--compare prints every word difference between the sources: the factoring law against the register's page of 14/16 (what
74/20 changed is left over, and is to be read against the register's page of 74/20), the other law against the Ministry's
Word file. The register types many Latin letters with their Cyrillic look-alikes; they are compared by shape.
--offline reads the originals already in the acts' raw/ folders. Python 3 standard library only.
"""
import argparse
import difflib
import json
import re
import sys
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import banking_bylaws as bb  # noqa: E402
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
from fetch_act import docx_lines  # noqa: E402
from pdf_text import pdf_lines  # noqa: E402

LIST = "https://www.fmf.gov.ba/Content/Read/zakoni"
OPEN = "https://www.fmf.gov.ba/Content/Open/"
REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"
FACTORING_2016 = REGISTER + "2016/zakoni/1.html"
FACTORING_2020 = REGISTER + "2020/Zakoni/12.htm"
BANK_WORD = OPEN + "100977?n=Zakon_o_Razvojnoj_banci_FBiH.docx"
LOOKALIKES = str.maketrans("аеојсрАЕОЈСРВМНКТХ–", "aeojcpAEOJCPBMHKTX-")
CHECKED = ("Act lists of Službene novine Federacije BiH 2008 to 2026 (gazette_toc.py --gazette fbih, MH-3153, titles with FAKTORING "
           "or RAZVOJN; the 101 issues of 2026 listed on 2027-01-01 included): ")
OPEN_ISSUES = "Issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive. "


def original(act: dict, name: str, url: str, offline: bool) -> bytes:
    """The Ministry's server gives its Word files only with the page that links them as Referer."""
    path = labour_bylaws.folder(act) / "raw" / name
    if not offline:
        request = urllib.request.Request(url, headers={"User-Agent": labour_bylaws.USER_AGENT, "Referer": LIST})
        with urllib.request.urlopen(request, timeout=60) as response:
            raw = response.read()
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(raw)
    return path.read_bytes()


def repaired(act: dict, lines: list[str]) -> list[str]:
    text = "\n".join(lines)
    for old, new, times in act["repairs"]:
        if text.count(old) != times:
            raise SystemExit(f"{act['slug']}: {old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    return text.split("\n")


def read_factoring(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    return repaired(act, docx_lines(original(act, "source.docx", act["url"], offline), word_numbering=True)), []


def read_bank(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    return repaired(act, fbih_register.text_lines(original(act, "source.html", act["url"], offline))), []


def join_lead_ins(act: dict, articles: list[dict]) -> list[str]:
    """Two lines that are no paragraph: the English name after "koja glasi:" (čl. 1), the caption in čl. 10."""
    for article, start in (("čl. 1", '"Development Bank'), ("čl. 10", "Skupština odlučuje o pitanjima")):
        paragraphs = next(a for a in articles if a["article"] == article)["paragraphs"]
        at = next(i for i, p in enumerate(paragraphs) if p.startswith(start))
        if not paragraphs[at - 1].endswith(":"):
            raise SystemExit(f"{article}: {paragraphs[at - 1]!r} is no lead-in")
        paragraphs[at - 1:at + 1] = [paragraphs[at - 1] + "\n" + paragraphs[at]]
    return []


FACTORING = {
    "jurisdiction": "fbih",
    "slug": "zakon-o-faktoringu",
    "title": "Zakon o faktoringu",
    "gazette": "Službene novine Federacije BiH 14/16, 74/20",
    "url": OPEN + "100789?n=Zakon_o_faktoringu.docx",
    "also": [LIST, FACTORING_2016, FACTORING_2020],
    "read": read_factoring,
    "repairs": [("faaktoringa", "faktoringa", 1)],
    "start": "POGLAVLJE I. OPĆE ODREDBE",
    "amendments": [],
    "consolidated": True,
    "consolidation": {
        "status": "unofficial", "by": "Federal Ministry of Finance", "by_bs": "Federalno ministarstvo finansija",
        "label": "prečišćena neslužbena verzija",
        "evidence": "the Federal Ministry of Finance's unofficial consolidated text ('prečišćena neslužbena verzija')"},
    "published": {"issue": "14/16", "date": "2016-02-24", "source": "act list of Službene novine FBiH 14/16 on sluzbenilist.ba (gazette_toc.py, MH-3153)"},
    "notes": [
        "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 14/16, amended by 74/20. Text: the Federal Ministry "
        "of Finance's unofficial consolidated text ('prečišćena neslužbena verzija'), a Word file. Not an official consolidated text; "
        "the gazette pages were not read.",
        "Checked (--compare, MH-3153) word by word against the Government's register of laws, which has 14/16 and 74/20 as published: "
        "the two texts differ only by what 74/20 changed and by five places where the register's copy is damaged (four words run together or "
        "capitalised, and čl. 55 st. 4, where it lacks the words 'na rok od tri mjeseca, ako je to nužno zbog osiguranja'; the register's Croatian page has them).",
        "74/20 (in force on the eighth day after publication), read on the register's page and found in the text in full: čl. 11 st. 2 (the "
        "seller transfers 'iznos tražbine u visini isplaćenog avansa uvećan za kamatu', before 'razliku između tražbine i isplaćenog avansa "
        "umanjenog za kamatu … i naknade faktora'); new čl. 24a; čl. 102 st. 2 and 3 (appeal to the Agency's Drugostepena komisija; before, no "
        "appeal but an administrative dispute). It did not change čl. 39 st. 6, by which the decision on the licence is final and open to an "
        "administrative dispute.",
        "Repaired: the title of čl. 24a, 'faaktoringa' in the Ministry's file, 'faktoringa' in 74/20 čl. 2.",
        "As published: čl. 2 opens with a sentence outside the numbered paragraphs; čl. 14 st. 6 and čl. 15 st. 2 take the persons who may "
        "contract from čl. 2 st. 1, which defines factoring (the business entities are in st. 13); čl. 100 st. 1 c) cites čl. 96 st. 1 for the "
        "inspection of books that čl. 95 st. 3 provides; čl. 17 st. 2 'o kojoj' for the factor of whom the buyer was told; čl. 39 st. 4 tač. 10 "
        "has an unnumbered line under it.",
        CHECKED + "74/20 is the only amending law; no correction and no repeal. " + OPEN_ISSUES + "A draft of further amendments was reported in October 2026 and is not law. The Agency's bylaws under "
        "the law (70/16 and later) are listed in corpus/sources/fbih--banking.md.",
    ],
}

BANK = {
    "jurisdiction": "fbih",
    "slug": "zakon-o-razvojnoj-banci-federacije-bosne-i-hercegovine",
    "title": "Zakon o Razvojnoj banci Federacije Bosne i Hercegovine",
    "gazette": "Službene novine Federacije BiH 37/08",
    "url": REGISTER + "2008/zakoni/15bos.htm",
    "also": [BANK_WORD, LIST, "https://rbfbih.ba/wp-content/uploads/2020/06/Zakon-o-Razvojnoj-banci-FBiH.pdf"],
    "read": read_bank,
    "repairs": [("sa inozemstvon", "sa inozemstvom", 1), ("POKRlVANJE", "POKRIVANJE", 1),
                ("3. Finansijski izvještaj", "1. Finansijski izvještaj", 1), ("3. Dobit\n", "2. Dobit\n", 1)],
    "start": "I. OPĆE ODREDBE",
    "end": "PREDSJEDAVAJUĆI",
    "layout": {"line_paragraphs": True, "numbered_subtitles": True},
    "fix": join_lead_ins,
    "amendments": [],
    "published": {"issue": "37/08", "date": "2008-06-26", "source": "act list of Službene novine FBiH 37/08 on sluzbenilist.ba (gazette_toc.py, MH-3153)"},
    "notes": [
        "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 37/08, in force on the eighth day after publication "
        "(čl. 40). Text: the Bosnian page of the Government's old register of laws, its copy of the law as published; the gazette page was "
        "not read.",
        "Compared (--compare, MH-3153) word by word with the Word file of the Federal Ministry of Finance and the PDF on the bank's own site "
        "(rbfbih.ba). The PDF has the same words as the register. The Ministry's file differs in the repaired places below, in 'u ime' for 'uime' (čl. 3, 5), in capital "
        "letters ('Član' for a member), in čl. 16 st. 6 ('na koji' for 'na koje'), and in the dashes of lists, which it has lost.",
        "Repaired: 'inozemstvon' (čl. 1); 'POKRlVANJE' typed with a small l (title of part VII); the numbers of that part's first two titles, "
        "1. and 2. in the Ministry's file, where the register's page prints 3., 3., 3. (its Croatian page 3., 2., 4.).",
        "The act numbers no paragraph and cites them by position (paragraphs_by_position). The bank's English name after 'koja glasi:' (čl. 1) "
        "and the caption 'Nadležnost Skupštine:' (čl. 10) are joined to the paragraph they belong to.",
        "As published: čl. 10 st. 4 cites 'stava 1. tač. 2. i 5.' of its own article, whose "
        "list is in st. 3; čl. 15 st. 3 has the supervisory board appoint the executive directors by public competition, čl. 17 st. 1 on the "
        "proposal of the management's president; čl. 30 and 35 speak of a 'odluka' of the Government on supervision, which the Government "
        "adopted as a decree (57/08, now 96/26); čl. 1 st. 14 and čl. 36 st. 1 repeat each other, as do čl. 1 st. 15 and čl. 32 st. 4.",
        CHECKED + "no amending law, no correction and no repeal. " + OPEN_ISSUES + "A draft of a new law on the bank (2021, parlamentfbih.gov.ba) was not adopted according to these lists.",
    ],
}


def table(header: list[str], *rows: list[str]) -> list[str]:
    return [" | ".join(row) for row in (header, *rows)]


RATES = ["R. br.", "Dani kašnjenja", "Minimalni očekivani kreditni gubitak"]
ROW = re.compile(r"(\d+\.) (.+) (\d+(?:,\d)?%?)")


def rows(lines: list[str]) -> list[list[str]]:
    """Table rows of the text layer, number, text and value, which stand on one to three lines."""
    found, at = [], 0
    while at < len(lines):
        size = next(n for n in (1, 2, 3) if ROW.fullmatch(" ".join(lines[at:at + n])))
        found.append(list(ROW.fullmatch(" ".join(lines[at:at + size])).groups()))
        at += size
    if [row[0] for row in found] != [f"{n}." for n in range(1, len(found) + 1)]:
        raise SystemExit(f"table rows out of order: {found}")
    return found


def between(lines: list[str], first: str, until: str) -> tuple[int, int]:
    start = [i for i, line in enumerate(lines) if line.startswith(first)]
    if len(start) != 1:
        raise SystemExit(f"{first!r} found {len(start)} times")
    return start[0], next(i for i in range(start[0], len(lines)) if lines[i].startswith(until))


def read_decree(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = [re.sub(r"\s+", " ", line).strip() for line in pdf_lines(bb.source(act, offline))]
    lines = repaired(act, lines)
    a, b = between(lines, "UREDBU", "Član 1.")
    del lines[a:b]   # the title, in capitals
    a, b = between(lines, act["start"], act["end"])
    lines = lines[a:b + 1]   # without the gazette's heading and the signature
    # Tables: čl. 24, 25 and 59 read on the rendered pages 6, 7 and 17, the words taken from the text layer.
    a, b = between(lines, "Vrsta vanbilansne obaveze", "(2) ")
    cells = " ".join(lines[a:b])
    items = re.findall(r"(\d\.) (.+?) (\d,\d) (Korisnik Otvarajuća banka|Korisnik|Druga ugovorna strana)", cells)
    if [i[0] for i in items] != [f"{n}." for n in range(1, 8)]:
        raise SystemExit(f"čl. 24: {items}")
    lines[a:b] = table(["", "Vrsta vanbilansne obaveze", "Koeficijent konverzije", "Lice koje se cijeni - potencijalni klijent"],
                       *[list(i) for i in items])
    a, b = between(lines, "Imovina i vanbilansni kreditni ekvivalenti", "(2) ")
    cells = " ".join(lines[a:b])
    out = [["", "Imovina i vanbilansni kreditni ekvivalenti", "Stopa (ponder) rizika"]]
    for number, rate, texts in WEIGHTS:
        for text in texts:
            full = re.findall(re.escape(text[0]) + r".*?" + re.escape(text[1]), cells)
            if len(full) != 1:
                raise SystemExit(f"čl. 25: {text} found {len(full)} times")
            out.append([number, full[0], rate])
            cells = cells.replace(full[0], "", 1)
    left = re.sub(r"Stopa \(ponder\) rizika|Imovina i vanbilansni kreditni ekvivalenti|\d\.|\d+%|\s", "", cells)
    if left:
        raise SystemExit(f"čl. 25: words left over: {left}")
    lines[a:b] = table(*out)
    for first, head, until, header in (("Tabela 1. Minimalne", 2, "Tabela 2.", RATES), ("Tabela 2. Minimalne", 3, "(2) ", RATES),
                                       ("Tabela 3. Minimalne", 3, "(2) ", RATES),
                                       ("Tabela 4. Vrste", 3, "(5) ", ["R.br.", "Vrsta prihvatlјivog kolaterala", "Korektivni faktor (%)"])):
        a, b = between(lines, first, until)
        lines[a + 1:b] = table(header, *rows(lines[a + 1 + head:b]))
    a, b = between(lines, "Izloženost koja nije osigurana prihvatljivim", "(3) ")
    if b - a != 9:
        raise SystemExit("čl. 59: the diagram has changed")
    lines[a:b] = DIAGRAM
    # Lines of one sentence broken at a column's or page's end, and titles set on several lines.
    out, joined = [], []
    for line in lines:
        last = out[-1] if out else ""
        heading = line.isupper() and last.isupper() and re.match(r"\d+\. ", last) and not re.match(r"\d+\. ", line)
        broken = (not re.search(r"[.:;]$|[;,%\"] i$|ili$|^Član \d+", last) and not last.isupper() and " | " not in last
                  and not re.match(r"\(\d+\) |\d\) |[a-d]\) |gdje je:", line) and not ARTICLE.fullmatch(line))
        if heading or (out and " | " not in line and (broken or line.startswith(act["joins"])
                                                      or last.endswith(("(engl.", "u čl.", "(u daljem tekstu:", "alinejama")))):
            out[-1] += " " + line
            joined.append(line[:25])
        else:
            out.append(line)
    act["_sections"] = {}
    kept = []
    for i, line in enumerate(out):
        if re.match(r"\d+\. ", line) and line.isupper():
            act["_sections"]["čl. " + ARTICLE.fullmatch(out[i + 1]).group(1)] = line
        else:
            kept.append(line)
    if len(act["_sections"]) != 22:
        raise SystemExit(f"chapters: {act['_sections']}")
    return kept, [f"Lines of one sentence or title that a column or page breaks joined ({len(joined)}×): "
                  + "; ".join(repr(j) for j in joined) + "."]


ARTICLE = re.compile(r"Član (\d+)\.")
DIAGRAM = table(
    ["Izloženost koja nije osigurana prihvatljivim kolateralom", "Očekivani gubici u skladu sa Tabelom 2. ovog člana"],
    ["Izloženost koja je djelimično osigurana prihvatljivim kolateralom", "Neosigurani dio", "Očekivani gubici u skladu sa Tabelom 2. ovog člana"],
    ["Izloženost koja je djelimično osigurana prihvatljivim kolateralom", "Osigurani dio", "Očekivani gubici u skladu sa Tabelom 1. ovog člana"],
    ["Izloženost koja je u cijelosti osigurana prihvatljivim kolateralom", "Očekivani gubici u skladu sa Tabelom 1. ovog člana"])
WEIGHTS = [   # čl. 25: number, rate, (first words, last words) of each cell
    ("1.", "0%", [("novčana sredstva", ""), ("potraživanja od centralnih vlada", "Zone A"), ("potraživanja od CBBiH", "te zemlje"),
                  ("potraživanja ili dio", "kreditni posao")]),
    ("2.", "20%", [("potraživanja od banaka iz", "subordiniranih dugova"), ("potraživanja od banaka sa", "subordiniranih dugova"),
                   ("potraživanja od međunarodnih", "za razvoj"), ("potraživanja od institucija", "Zone A"),
                   ("finansijski instrumenti", "naplate")]),
    ("3.", "50%", [("potraživanja od banaka u BiH", "")]),
    ("4.", "100%", [("sva preostala", "ove uredbe")])]


def decree_sections(act: dict, articles: list[dict]) -> list[str]:
    section = None
    for a in articles:
        section = act["_sections"].get(a["article"], section)
        if section:
            a["section"] = section
    return ["The 22 numbered chapter titles ('1. UPRAVLJANJE KAPITALOM' …) are recorded in 'section'; the decree cites them as "
            "'Poglavlje'. čl. 1 to 11 stand before the first one."]


DECREE = {
    "jurisdiction": "fbih",
    "slug": "uredba-o-kriterijima-i-nacinu-vodjenja-nadzora-nad-poslovanjem-razvojne-banke-federacije-bosne-i-hercegovine",
    "title": "Uredba o kriterijima i načinu vođenja nadzora nad poslovanjem Razvojne banke Federacije Bosne i Hercegovine",
    "rank": "bylaw",
    "gazette": "Službene novine Federacije BiH 96/26",
    "url": bb.FBA + "/upload/docs/uredba_o_kriterijima_i_nacinu_vodenja_nadzora_nad_poslovanjem_razvojne_banke_federacije_bosne_i_hercegovine_V1Q.pdf",
    "also": [bb.FBA + "/bs/uredba-o-kriterijima-i-nacinu-vodenja-nadzora-nad-poslovanjem-razvojne-banke-federacije-bosne-i-hercegovine"],
    "read": read_decree,
    "repairs": [("izvješta-vanja", "izvještavanja", 1), ("dospje-lom", "dospjelom", 1),
                ("okvirom. umanjenog za ukupan iznos:", "okvirom.\numanjenog za ukupan iznos:", 1), (" gdje je:\n– KZ_OR", "\ngdje je:\n– KZ_OR", 1),
                ("slјedećom formulom:\ngdje je:", "slјedećom formulom:\nDo = (NPVo-NPVt) / NPVo\ngdje je:", 1)],
    "joins": ("21. - ", "21. ove", "105, odnosno", "3. (Upravljanje", "31. januara", "(Upravljanje", "(Poslovanje sa", "(Primjena propisa", "i) do k) ove", "POCI imovine, utvrdi"),
    "start": "Na osnovu člana 18",
    "end": "V. broj 1745/2026",
    "layout": {"numbered_paragraphs": True, "preamble_start": "Na osnovu člana 18"},
    "fix": decree_sections,
    "amendments": [],
    "published": {"issue": "96/26", "date": "2026-12-09", "source": "act list of Službene novine FBiH 96/26 on sluzbenilist.ba (gazette_toc.py, MH-3153)"},
    "notes": [
        "Decree of the Government of the Federation of BiH, V. broj 1745/2026 of 2 December 2026, Službene novine Federacije BiH 96/26, no. 1970; "
        "in force on the eighth day after publication (čl. 219). Basis: Zakon o Vladi čl. 18 st. 1 and Zakon o Razvojnoj banci FBiH čl. 30 st. 2. "
        "Text: the gazette's own pages (46, PDF with a text layer), posted on the Banking Agency's site.",
        "It repeals the decree of the same name, 57/08, 77/08, 62/10 and 59/14 (čl. 218 st. 1), and gives the bank six months to adapt (st. 2).",
        "The formula in čl. 53 st. 8 is a picture with no text: 'Do = (NPVo-NPVt) / NPVo', read on the rendered page 15 and written on one line.",
        "Tables (čl. 24, 25, 59, 60, 63) were read on the rendered pages or in the text layer: a line for each row, cells joined by ' | '; a cell "
        "that spans several rows (čl. 25: the rate and the number; the diagram of čl. 59 st. 2) is repeated in each.",
        "Repaired: two hyphens of a line's end left inside a word by the text layer ('izvještavanja', 'dospjelom').",
        "Kept as printed: čl. 105 numbers two paragraphs (3); čl. 65 st. 1 tač. 4 cites 'tačkom c)' of a list numbered 1) to 8); čl. 19 st. 2 has two lists 1) …, "
        "of what is added and what is deducted; the misprints 'zaštitini', 'odrebama', 'kredinih', 'iadekvatan nformacioni'. Many words have the "
        "Cyrillic 'ј' ('prihvatlјiv', 'slјedeće') and a few 'а', 'е', 'о': search for both spellings.",
        CHECKED + "no amendment and no correction of 96/26. " + OPEN_ISSUES,
    ],
}


def decree_validity() -> None:
    path = labour_bylaws.folder(DECREE) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    known = {"date": "2026-12-17", "evidence": "reckoned", "rule": "published_plus_8", "article": "čl. 219",
             "words": "Ova uredba stupa na snagu osmog dana od dana objavljivanja"}
    meta["validity"] = {
        "in_force": known,
        "applies_from": {**known, "rule": "from_in_force",
                         "note": "the act names no other day of application: applied from its entry into force"},
        "ends": {"unrepealed": "the act lists of Službene novine FBiH up to the last issue of 2026 listed on 2027-01-01 (gazette_toc.py "
                               "--gazette fbih, pattern RAZVOJN) list no act repealing it."},
        "issue": "MH-3153"}
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


def words(lines: list[str]) -> list[str]:
    return " ".join(lines).translate(LOOKALIKES).split()


def compare() -> None:
    def show(title: str, ours: list[str], theirs: list[str]) -> None:
        print(f"== {title}: {len(ours)} and {len(theirs)} words")
        for op, i, j, p, q in difflib.SequenceMatcher(None, ours, theirs, autojunk=False).get_opcodes():
            if op != "equal":
                print(f"{' '.join(ours[max(0, i - 5):i])} [{' '.join(ours[i:j])} | {' '.join(theirs[p:q])}]")
    show("14/16 on the register | the Ministry's consolidated text",
         words(fbih_register.text_lines(original(FACTORING, "14-16.html", FACTORING_2016, False))),
         words(docx_lines(original(FACTORING, "source.docx", FACTORING["url"], False), word_numbering=True)))
    print("== 74/20 on the register")
    print("\n".join(fbih_register.text_lines(original(FACTORING, "74-20.html", FACTORING_2020, False))))
    show("37/08 on the register | the Ministry's file",
         words(fbih_register.text_lines(original(BANK, "source.html", BANK["url"], False))),
         words(docx_lines(original(BANK, "ministry.docx", BANK_WORD, False), word_numbering=True)))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--compare", action="store_true", help="compare the sources word by word")
    args = parser.parse_args()
    if args.compare:
        compare()
        return 0
    for act in (FACTORING, BANK, DECREE):
        procurement.build_act(act, args.offline)
    path = labour_bylaws.folder(BANK) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["paragraphs_by_position"] = True
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    decree_validity()
    return 0


if __name__ == "__main__":
    sys.exit(main())
