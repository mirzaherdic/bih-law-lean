#!/usr/bin/env python3
"""Ingests the two FBiH rulebooks on veterinary charges that the payment rulebook cites in tač. 5.12.2 and 5.12.5 (MH-707).

  python3 scripts/corpus/fbih_veterinary_charges.py [--offline] [--only exams|certificate] [--dump]

  exams        Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i
               kontrolu na teritoriji Federacije Bosne i Hercegovine, Službene novine Federacije BiH 51/11, with 55/12,
               5/16 and 62/21 applied by amend.py (scripts/corpus/amendments/fbih-<slug>.json).
  certificate  Pravilnik o visini i načinu raspodjele naknada za svjedodžbu o zdravstvenom stanju životinja, Službene
               novine Federacije BiH 55/12, as published (no amending act).

Source: the Federal Ministry of Agriculture, Water Management and Forestry, page 'Veterinarstvo pravilnici'
(https://fmpvs.gov.ba/veterinarstvo-pravilnici/), which links each act as a PDF of its gazette pages. Each PDF holds
the Bosnian, Croatian and Serbian texts (and other acts of the same pages); the Bosnian text is taken, from its
preamble to the signature.

- 51/11 (vet-prav5111.pdf) is set in the Latin YU font (yu_fonts.py: CC-TimesRoman, latin-yu; the Serbian text in
  Times-C, cyrillic-yu, not used), decoded by yu_font.decode. Its Bosnian columns are justified so tightly that
  pdf_text's default word gap (0.2 em) runs words together ('vodoprivredeišumarstvadonosi'); 0.08 em reads them, as
  ks_spatial.py does for another tight gazette. The few spots still run together are set apart by FIXES_EXAMS, each
  checked against the Croatian text of the same page, which prints them with spaces.
- 55/12 (vet-prav5512a.pdf: the amending rulebook, no. 1212, and the certificate rulebook, no. 1213;
  vet-prav5512.pdf: the end of 1212 in Serbian and 1213 in all three languages) and 5/16 (vet-prav516a.pdf) are
  gazette pages in Times New Roman with a Unicode text layer.
- 62/21 (vet-prav6221.pdf) is two gazette pages; the first is cut by the page's crop box (other acts), the second
  holds the Bosnian, Croatian and Serbian texts in full.

The tables of amounts are read row by row as the pages lay them out; where pdf_text puts a row's amount on a line of its
own (a label of two lines) or several rows on one line, FIXES_* set them back as the page shows them (rows by their
baselines, scripts in corpus/sources/fbih.md, MH-707). The annexed forms (Obrasci 1-5 of 51/11, the form of the
certificate rulebook) are not ingested: they are forms, not provisions, and the edits of 55/12 čl. 7-8 and 62/21 čl. 3-4
to the forms are recorded in the notes and not applied.

The Ministry's server sends no intermediate certificate, so its files are fetched without checking the chain (as
fbih_forests.py does); --offline re-splits the files in raw/.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import pdf_text  # noqa: E402
from fbih_forests import fetch  # noqa: E402
from fetch_act import ROOT, check_sequence, count_articles, prepare, split_articles  # noqa: E402
from yu_font import decode, decode_counts  # noqa: E402

PAGE = "https://fmpvs.gov.ba/veterinarstvo-pravilnici/"
FILES = "https://fmpvs.gov.ba/wp-content/uploads/2017/Veterinarstvo/Veterinarstvo-pravilnici/"
URLS = {
    "vet-prav5111.pdf": FILES + "vet-prav5111.pdf",
    "vet-prav5512a.pdf": FILES + "vet-prav5512a.pdf",
    "vet-prav516a.pdf": FILES + "vet-prav516a.pdf",
    "vet-prav6221.pdf": "https://fmpvs.gov.ba/wp-content/uploads/2021/08/vet-prav6221.pdf",
    "vet-prav5512.pdf": FILES + "vet-prav5512.pdf",
}
SPACE_GAP = 0.08
LIST_ITEM = re.compile(r"^(\d{1,2}\.{0,2}\s|\d{1,2}\.?-|-\S|[a-z]\)\S)")
MARK = "\u0001"   # put before table rows during the split, so that "2. Od 10 do 25 t 300,00 KM" is no section title

EXAMS = "pravilnik-o-visini-naknade-i-nacinu-raspodjele-sredstava-za-obavljene-veterinarsko-zdravstvene-preglede-i-" \
        "kontrolu-na-teritoriji-federacije-bosne-i-hercegovine"
CERTIFICATE = "pravilnik-o-visini-i-nacinu-raspodjele-naknada-za-svjedodzbu-o-zdravstvenom-stanju-zivotinja"

# Lines of 51/11 as pdf_text gives them, set back to the page's rows and words (old line, new lines).
FIXES_EXAMS = [
    ("– veterinarsko-zdravstveni pregled i kontrola konzumnih jaja i meda: podrazumijeva pregled jaja i meda prilikom "
     "otpreme u odobreni objekt, prilikom prispijeća u odobreni objekt te tokom tehnološkog",
     "– veterinarsko-zdravstveni pregled i kontrola konzumnih jaja i meda: podrazumijeva pregled jaja i meda prilikom "
     "otpreme u odobreni objekt, prilikom prispijeća u odobreni objekt te tokom tehnološkog procesa, pregled propisane "
     "dokumentacije, vođenje propisanih evidencija, ovjera, izdavanje i evidentiranje propisane dokumentacije;"),
    ("procesa, pregled propisane dokumentacije, vođenje propisanih evidencija, ovjera, izdavanje i evidentiranje "
     "propisane dokumentacije;", ""),
    ("5. - perad (ako se dnevno kolje do 2000 komada ) 0,04 KM -perad (ako se dnevno kolje od 2001 do uključujući "
     "10 000 komada)",
     "5. - perad (ako se dnevno kolje do 2000 komada ) 0,04 KM\n-perad (ako se dnevno kolje od 2001 do uključujući "
     "10 000 komada) 0,03 KM"),
    ("0,03 KM", ""),
    ("- divlji papkari iznad 12 kg do uključujući 18 kg žive težine",
     "- divlji papkari iznad 12 kg do uključujući 18 kg žive težine 6,00 KM"),
    ("6,00 KM", ""),
    ("I -OPŠTE ODREDBE", "I - OPŠTE ODREDBE"),
    ("2. od3do10tona 8,00 KM", "2. od 3 do 10 tona 8,00 KM"),
    ("a) od 10 do 25 t 12,00 KM b)od5do10t 10,00 KM", "a) od 10 do 25 t 12,00 KM\nb) od 5 do 10 t 10,00 KM"),
    ("1 Medvjed 50,00 KM 2 Divlja svinja 20,00 KM 3 Srna 10,00 KM 4 Jelen 16,00 KM 5 Muflon, divokoza 10,00 KM "
     "6Maladivljač 1,00 KM",
     "1 Medvjed 50,00 KM\n2 Divlja svinja 20,00 KM\n3 Srna 10,00 KM\n4 Jelen 16,00 KM\n5 Muflon, divokoza 10,00 KM\n"
     "6 Mala divljač 1,00 KM"),
    ("3. svježe morske bijele ribe i slatkovodne ribe (po ulovu ili izlovu), rakova i ulov glavonožaca",
     "3. svježe morske bijele ribe i slatkovodne ribe (po ulovu ili izlovu), rakova i ulov glavonožaca 0,05 KM"),
    ("0,05 KM", ""),
    ("2. od5do10t 50,00 KM", "2. od 5 do 10 t 50,00 KM"),
    ("2. od5do10t 60,00 KM", "2. od 5 do 10 t 60,00 KM"),
    ("2. od5do10t 15,00 KM", "2. od 5 do 10 t 15,00 KM"),
]


def split(lines: list[str], preamble_start: str) -> list[dict]:
    """split_articles with every unnumbered paragraph its own entry and the rows of the tables ("1. do 3 tone 10,00
    KM", "- goveda …", "1 Medvjed 50,00 KM") kept in their paragraph: fetch_act would read a row with no closing
    punctuation as a numbered section title over the next article."""
    marked = [MARK + line if LIST_ITEM.match(line) else line for line in lines]
    articles = split_articles(marked, preamble_start=preamble_start, line_paragraphs=True,
                              list_item=re.compile(MARK))
    for a in articles:
        if any(MARK in str(v) for k, v in a.items() if k != "paragraphs"):
            raise SystemExit(f"{a['article']}: a table row taken for a title")
        a["paragraphs"] = [p.replace(MARK, "") for p in a["paragraphs"]]
    return articles


JOINS_EXAMS = [
    "1. objekti za sakupljanje,konzerviranje", "2. objekti za sakupljanje,konzerviranje",
    "3. objekti za sakupljanje,konzerviranje", "4. objekti za sakupljanje,konzerviranje",
    "Kad veterinarsko-zdravstveni pregled i kontrolu obavljaju veterinari iz veterinarskih organizacija",
    "Direktor veterinarske organizacije koju je", "Direktor veterinarske organizacije koju je",
    "Danom stupanja na snagu ovog pravilnika prestaje",
]


def raw_file(folder: Path, name: str, offline: bool) -> bytes:
    path = folder / "raw" / name
    if offline:
        return path.read_bytes()
    raw, _, _ = fetch(URLS[name])
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def lines_of(raw: bytes) -> list[str]:
    pages = pdf_text.page_lines(raw, space_gap=SPACE_GAP)
    return pdf_text.paragraphs(pdf_text.drop_footnotes(pdf_text.drop_running(pages)))


def block(lines: list[str], start: str, end: str, after: str = "") -> list[str]:
    """The lines from the first starting with `start` (after the first starting with `after`) up to the first
    starting with `end` (excluded)."""
    i0 = 0
    if after:
        i0 = next(i for i, line in enumerate(lines) if line.startswith(after))
    i = next(i for i in range(i0, len(lines)) if lines[i].startswith(start))
    j = next(j for j in range(i + 1, len(lines)) if lines[j].startswith(end))
    return lines[i:j]


def build_exams(offline: bool, dump: bool) -> None:
    folder = ROOT / "corpus" / "fbih" / EXAMS
    raws = {name: raw_file(folder, name, offline)
            for name in ("vet-prav5111.pdf", "vet-prav5512a.pdf", "vet-prav516a.pdf", "vet-prav6221.pdf")}
    encoded = lines_of(raws["vet-prav5111.pdf"])
    counts = decode_counts("\n".join(encoded))
    lines = [decode(line) for line in encoded]
    lines = block(lines, "Na osnovu odredaba Zakona o veterinarstvu u Bosni", "Broj 06-24/1-1346-2/11")
    joined = sum(line.count("veterinarskozdravstven") for line in lines)
    lines = [line.replace("veterinarskozdravstven", "veterinarsko-zdravstven") for line in lines]
    if dump:
        print("\n".join(lines))
        return
    lines, prepared = prepare(lines, replace=FIXES_EXAMS, join=JOINS_EXAMS)
    notes = EXAMS_NOTES + [
        "Latin YU font decoded (yu_font.decode): " + ", ".join(f"'{k}' {v}×" for k, v in counts.items() if v) +
        " (counted over the whole PDF, the Croatian text and the other acts on its pages included).",
        f"'veterinarsko-zdravstven…' printed with its hyphen at a line end, which pdf_text takes for a word break and "
        f"drops ('veterinarskozdravstveni'), restored ({joined}×).",
    ] + prepared
    articles = split(lines, "Na osnovu odredaba")
    write(folder, EXAMS, "Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene "
          "preglede i kontrolu na teritoriji Federacije Bosne i Hercegovine",
          "Službene novine Federacije BiH 51/11, 55/12, 5/16, 62/21", [PAGE] + [URLS[n] for n in raws], articles, notes,
          repealed={"čl. 23": {"by": "55/12 čl. 3", "footnote": "Član 23. briše se."}},
          published={"issue": "51/11", "date": "2011-08-10", "source": "the gazette page head of 51/11 ('Srijeda, "
                     "10.8.2011') in the Ministry's PDF (vet-prav5111.pdf), MH-707"})


def build_certificate(offline: bool, dump: bool) -> None:
    folder = ROOT / "corpus" / "fbih" / CERTIFICATE
    raw = raw_file(folder, "vet-prav5512.pdf", offline)
    lines = block(lines_of(raw), "Na osnovu člana 118. stav 1. tačka 2. Zakona o veterinarstvu", "Broj 06-02/1-1346-8/11")
    if dump:
        print("\n".join(lines))
        return
    joined = sum(line.count("veterinarskozdravstven") for line in lines)
    lines = [line.replace("veterinarskozdravstven", "veterinarsko-zdravstven") for line in lines]
    lines = replace_block(lines, *TABLE_CERTIFICATE)
    prepared = [f"'veterinarsko-zdravstven…' printed with its hyphen at a line end, which pdf_text drops, restored "
                f"({joined}×).",
                "Čl. 3: the table of amounts set back to its rows, a label and its amount on one baseline as the page "
                "prints them (pdf_text gives each group's labels and then its amounts on one line); the column header "
                "'Visina naknade' (two lines) and the unit 'KM' printed beside it are joined to the row '1. Kopitari', "
                "the 'KM' beside the bees' first amount to that row; the labels' numbering 1-11, 15 is as printed."]
    articles = split(lines, "Na osnovu člana 118.")
    write(folder, CERTIFICATE, "Pravilnik o visini i načinu raspodjele naknada za svjedodžbu o zdravstvenom stanju "
          "životinja", "Službene novine Federacije BiH 55/12", [PAGE, URLS["vet-prav5512.pdf"]], articles,
          CERTIFICATE_NOTES + prepared,
          published={"issue": "55/12", "date": "2012-06-27", "source": "the gazette page head of 55/12 ('Srijeda, "
                     "27. 6. 2012.') in the Ministry's PDF (vet-prav5512.pdf), MH-707"})


# 55/12 čl. 3: the table of amounts as pdf_text gives it (each group's labels, then its amounts on one line) and as
# the page lays it out (a label and its amount on one baseline; vet-prav5512.pdf p. 1, rows read by their baselines).
TABLE_CERTIFICATE = (
    ["1. Kopitari Visina naknade", "KM", "a) konj", "b) ždrijebe do 3 mjeseca starosti", "c) magarac, mazga i mula",
     "6,00 3,00 3,00", "2. Papkari KM", "a) govedo", "b) tele", "c) svinja", "d) prase do 2 mjeseca starosti",
     "e) ovca i koza", "f) janje i jare do 2 mjeseca starosti", "6,00 3,00 2,5 1,00 1,00 0,5", "3. Perad KM",
     "a) perad do 10 dana starosti", "b) brojler", "c) 18-esto sedmične pilenke", "d) noj", "0,005 0,015 0,016 1,00",
     "e) ostala perad", "f) rasplodna jaja (po komadu)", "0,04 0,001", "4. Pas 4,00 KM", "5. Mačka 3,00 KM",
     "6. Kunići KM", "a) za rasplod", "b) kunić mladi", "0,2 0,1", "7. Pčele", "a) pčele (po košnici)", "b) matice",
     "0,8 0,5", "KM", "8. Žive ribe, rakovi, školjke, mekušci, puževi, žabe (po kg) 0,04 KM",
     "9. Dlakava divljač (mesojedi i papkari) 5,00 KM", "10. Dlakava divljač (glodari) i pernata divljač 3,00 KM",
     "11. Krznašice iz uzgoja 0,5 KM", "15. Sobne i egzotične ptice, te druge kućne životinje, izuzev pasa i mačaka",
     "1,00 KM"],
    ["1. Kopitari Visina naknade KM", "a) konj 6,00", "b) ždrijebe do 3 mjeseca starosti 3,00",
     "c) magarac, mazga i mula 3,00", "2. Papkari KM", "a) govedo 6,00", "b) tele 3,00", "c) svinja 2,5",
     "d) prase do 2 mjeseca starosti 1,00", "e) ovca i koza 1,00", "f) janje i jare do 2 mjeseca starosti 0,5",
     "3. Perad KM", "a) perad do 10 dana starosti 0,005", "b) brojler 0,015", "c) 18-esto sedmične pilenke 0,016",
     "d) noj 1,00", "e) ostala perad 0,04", "f) rasplodna jaja (po komadu) 0,001", "4. Pas 4,00 KM",
     "5. Mačka 3,00 KM", "6. Kunići KM", "a) za rasplod 0,2", "b) kunić mladi 0,1", "7. Pčele",
     "a) pčele (po košnici) 0,8 KM", "b) matice 0,5", "8. Žive ribe, rakovi, školjke, mekušci, puževi, žabe (po kg) 0,04 KM",
     "9. Dlakava divljač (mesojedi i papkari) 5,00 KM", "10. Dlakava divljač (glodari) i pernata divljač 3,00 KM",
     "11. Krznašice iz uzgoja 0,5 KM",
     "15. Sobne i egzotične ptice, te druge kućne životinje, izuzev pasa i mačaka 1,00 KM"],
)


def replace_block(lines: list[str], old: list[str], new: list[str]) -> list[str]:
    hits = [i for i in range(len(lines) - len(old) + 1) if lines[i:i + len(old)] == old]
    if len(hits) != 1:
        raise SystemExit(f"table block found {len(hits)} times, expected once")
    return lines[:hits[0]] + new + lines[hits[0] + len(old):]


ACT_LISTS = ("the act lists of Službene novine Federacije BiH 2009-2026 (gazette_toc.py --gazette fbih --match 'ZDRAVSTVENE "
             "PREGLEDE' --match SVJEDO --match 'STANJU ZIVOTINJA' --match 'VISINI NAKNAD' --match VETERINARSTV; issues "
             "2012/072, 2018/090, 2019/059, 061, 2022/004, 005 list no act and stay unchecked; MH-707)")
EXAMS_NOTES = [
    "Rulebook of the Federal Minister of Agriculture, Water Management and Forestry under čl. 118 st. 1 tač. 2 of the "
    "Zakon o veterinarstvu (Službene novine Federacije BiH 46/00) and čl. 27 st. 2-3 and čl. 30 st. 2 of the state "
    "Odluka o veterinarskoj svjedodžbi (33/03, 14/04, 35/05), Službene novine Federacije BiH 51/11 (10. 8. 2011), in "
    "force on the day after publication (čl. 34); it replaced the rulebook 18/09, 57/09, 66/09, 5/10, 28/10 (čl. 33). It "
    "sets the charges for the obligatory veterinary-health examinations and controls in the Federation (čl. 5-19), who "
    "carries them out (čl. 26: the cantonal veterinary inspectors and the veterinarians of veterinary organisations), "
    "and where the charges go: 80% canton and 20% Federation when the cantonal inspectors carry them out (čl. 20), the "
    "veterinary organisation's own revenue, paid to its account, when its veterinarians do (čl. 22 as 55/12 worded it). "
    "The payment rulebook's tač. 5.12.5 names it as '51/11, 55/12 i 5/16'.",
    "Text (MH-707): the Bosnian text of the gazette pages, from the Federal Ministry of Agriculture, Water Management "
    "and Forestry's PDFs linked on its page 'Veterinarstvo pravilnici' (" + PAGE + "): 51/11 (vet-prav5111.pdf, gazette "
    "pp. 22-, Latin YU font), with the amending rulebooks 55/12 (vet-prav5512a.pdf, no. 1212), 5/16 (vet-prav516a.pdf, "
    "no. 107, p. 121) and 62/21 (vet-prav6221.pdf, p. 2) applied by amend.py; the Croatian and Serbian texts on the same "
    "pages were read to check the Bosnian where the text layer runs words together and for the wording of the "
    "amendments. No official consolidated text was found. Paragraphs are not numbered: 'stav N' is the N-th "
    "paragraph as the gazette prints them (one per line that is not a list item), as the act counts them ('stav 1. "
    "tač. 1., 2., 3., 8. i 9.' of čl. 5, 'st. 1., 2., 3. i 4.' of čl. 7).",
    "Amending rulebooks (MH-707): 55/12 (27. 6. 2012) replaces čl. 21 st. 1 and čl. 22, deletes čl. 23 (without "
    "renumbering; the entry is kept empty, meta.json 'repealed'), deletes ' i 22.' in čl. 24 st. 1 and 2, ends čl. 25 "
    "after '(PDV)' and deletes words of čl. 28; its čl. 7 and 8 change the forms (Obrazac 1-3), not ingested, and are not "
    "applied. It names the act '… na području Federacije Bosne i Hercegovine', the act's title says 'na teritoriji'. 5/16 "
    "(22. 1. 2016) replaces čl. 3 alineja 2 and čl. 24 st. 2 and adds čl. 24 st. 3. 62/21 (6. 8. 2021) deletes čl. 27 "
    "alineja 2 and replaces čl. 28; its čl. 3 and 4 change Obrazac 3 and 4 (not applied); its title and čl. 1 name the "
    "act 'Pravilnik o visini i načinu raspodjele sredstava …' (without 'naknade'), as the gazette's act list does too. The "
    "payment rulebook cites the act as '51/11, 55/12 i 5/16', without 62/21, which changes no provision on payment. The "
    "replacement texts are copied as the amending rulebooks print them, with their own spelling ('Kad veterinarsko - "
    "zdravstveni', '- Pravilnikom' with a hyphen where the act's list uses '–', 'člana 20. ovog Pravilnika'), and "
    "55/12's new čl. 21 st. 1 names the 'Pravilnik o načinu naplate javnih prihoda', as all three language versions do.",
    "Gazette and end (MH-707): " + ACT_LISTS + " show 51/11 (10. 8. 2011), 55/12 (27. 6. 2012), 5/16 (22. 1. 2016) and "
    "62/21 (6. 8. 2021), the rulebook it replaced with its amendments (18/09, 57/09, 66/09, 5/10, 28/10), and no later "
    "amending or repealing act. The Ministry's site also posts a draft new rulebook on the charges ('4-NOVI-PRAVILNIK-O-"
    "VISINI-NAKNADE-11-02-2019', Propisi u pripremi), not adopted as far as the act lists show.",
    "Not ingested: the forms annexed to the act (Obrazac 1-5, čl. 32), which hold no provision.",
]
CERTIFICATE_NOTES = [
    "Rulebook of the Federal Minister of Agriculture, Water Management and Forestry under čl. 118 st. 1 tač. 2 of the "
    "Zakon o veterinarstvu (46/00), the state Zakon o veterinarstvu u BiH (34/02) and čl. 27 st. 2-3 and čl. 30 st. 2 of "
    "the state Odluka o veterinarskoj svjedodžbi (33/03, 14/04, 35/05), Službene novine Federacije BiH 55/12 (27. 6. "
    "2012), no. 1213, in force on the day after publication (čl. 17); it replaced the rulebook 18/09, 57/09 (čl. 16). It "
    "sets the charges for the animal health certificate (čl. 3), the examination of imported animals by the cantonal "
    "veterinary inspection (čl. 5), the examination at loading (čl. 6) and the certificate for subsidies (čl. 7), who "
    "carries out the examinations (čl. 10: the cantonal inspectors for imported animals in slaughterhouses and "
    "quarantine, the veterinary organisations in all other cases) and where the charges go (čl. 8: those of čl. 3, 6 "
    "and 7 to the veterinary organisation, those of čl. 5 to the budgets, 20% Federation and 80% canton). The payment "
    "rulebook's tač. 5.12.2 names it as '55/12'.",
    "Text (MH-707): the Bosnian text of the gazette pages, from the Federal Ministry of Agriculture, Water Management "
    "and Forestry's PDF linked on its page 'Veterinarstvo pravilnici' (" + PAGE + "), vet-prav5512.pdf (pp. 76-, the "
    "Bosnian, Croatian and Serbian texts; the Bosnian text agrees line for line with the copy in vet-prav5512a.pdf). "
    "Paragraphs are not numbered: 'stav N' is the N-th paragraph as the gazette prints them, as the act counts them "
    "('stava 1.' of čl. 3, 'člana 3. stav 1. tač. 9. i 10.' in čl. 4). Kept as printed: '1..' (čl. 5, 6), '3. od 2,5 do "
    "t 17 KM' (čl. 5 st. 1 b, the '5' missing; čl. 6 prints 'od 2,5 do 5 t'), the labels of čl. 3 numbered 1-11 and "
    "then 15, and the mixed 'Proračuna Federacije' and 'budžeta kantona' of čl. 8.",
    "Gazette and end (MH-707): " + ACT_LISTS + " show 55/12 (27. 6. 2012) and the rulebook it replaced (18/09), and no "
    "amending or repealing act.",
    "Not ingested: the forms annexed to the act (Obrazac 3, the certificate for subsidies and the report on issued "
    "certificates), which hold no provision.",
]


def write(folder: Path, slug: str, title: str, gazette: str, urls: list[str], articles: list[dict],
          notes: list[str], published: dict, repealed: dict | None = None) -> None:
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{slug}: irregular article sequence: {problems}")
    edits_path = HERE / "amendments" / f"fbih-{slug}.json"
    if edits_path.exists():
        log = amend.apply(articles, json.loads(edits_path.read_text(encoding="utf8")))
        notes = notes + [f"Amendments applied (edits in scripts/corpus/amendments/{edits_path.name}): " +
                         "; ".join(log) + "."]
    meta = {
        "title": title,
        "jurisdiction": "fbih",
        "rank": "bylaw",
        "gazette": gazette,
        "source_urls": urls,
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": notes,
        "published": published,
    }
    if repealed:
        meta["repealed"] = repealed
    if (folder / "meta.json").exists():   # keep what later stages added
        old = json.loads((folder / "meta.json").read_text(encoding="utf8"))
        for k in ("norms_partial", "validity", "consolidation"):
            if old.get(k):
                meta[k] = old[k]
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the PDFs from the acts' raw/ folders")
    parser.add_argument("--only", choices=["exams", "certificate"])
    parser.add_argument("--dump", action="store_true", help="print the Bosnian lines before the fixes and stop")
    args = parser.parse_args()
    if args.only in (None, "exams"):
        build_exams(args.offline, args.dump)
    if args.only in (None, "certificate"):
        build_certificate(args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
