#!/usr/bin/env python3
"""Ingests implementing bylaws of the tax laws in corpus/ (roadmap phase 4, tax sweep, stage 1b; MH-74).

  python3 scripts/corpus/tax_bylaws.py [--offline] [--only SLUG] [--list]

Scope: the main rulebooks of the tax laws in corpus/ whose text is freely available from an official source as text
(not a scan). The full list of bylaws looked at, with what could not be read and why, is in corpus/sources/
("Tax bylaws (MH-74)"); this file records, per ingested bylaw, its source, how the act is cut out of its source and
every correction, so the ingest can be repeated when a bylaw is amended (roadmap phase 6).

Sources:
  - state: act pages of Službeni glasnik BiH on sluzbenilist.ba (free HTML). The Indirect Taxation Authority's
    PDFs of the same acts (uino.gov.ba) are OCR'd scans ('Članl.', 'dužnrka') and are not used.
    The Pravilnik o primjeni Zakona o porezu na dodatu vrijednost (MH-294) has no act page for 93/05: its base text is the
    Authority's Bosnian PDF (with a text layer), and its thirteen amending rulebooks are applied by amend.py (VAT_AMENDMENTS):
    those of 2006–2010 from the Authority's PDFs, those of 2017 on from the free PDF of the whole gazette issue
    (gazette_issue(): the Bosnian text is cut out for the check that every inserted text is in the amending act).
    MH-296: the excise and excise-stamp rulebooks (50/09, no act page before 2011) likewise start from the Authority's
    PDFs, their amending rulebooks from the act pages (2011 on; 48/12 from its issue PDF); the registration rulebook
    (51/12, 68/16) from act pages only.
  - FBiH: the Tax Administration of FBiH's unofficial consolidated texts ('neslužbena prečišćena verzija'), PDFs with
    a text layer listed by its API (https://pufbih.ba/api/regulations/public/all, entries 'pravilnici'; see
    scripts/corpus/tax.py). Gazette pages of Službene novine FBiH need a subscription, and the Government's register
    of laws does not hold ministerial rulebooks. Not compared word by word with the amending rulebooks (the Tax
    Administration's consolidations of the laws were found to misapply some words, MH-291, MH-293); each act's notes
    say so. The Pravilnik o primjeni Zakona o porezu na dohodak is rebuilt instead (MH-295): the Tax Administration's
    copy of 48/21 with its seventeen amending rulebooks applied by amend.py (INCOME_AMENDMENTS), since its
    consolidation was found wrong in many places. The Pravilnik o primjeni Zakona o porezu na dobit (PROFIT_ACT, MH-297)
    stays the consolidation, compared provision by provision and corrected by an edit list checked against the acts in
    PROFIT_CHECKED: its 88/16 is posted only in the Croatian edition, so a rebuild would mix editions. MH-298: the
    forced-collection rulebook (COLLECTION_ACT) likewise (50/02 and 54/03 are Croatian); the other Tax Administration
    rulebooks and the Government's travel Uredba are rebuilt from the originals.
    MH-299: the identification rulebook (FBIH_ID_ACT) likewise stays the consolidation, corrected by an edit list checked
    against the amending rulebooks in ID_CHECKED: its 69/17 is a scan without a text layer, and 79/25 has no copy.
  - RS: gazette pages of Službeni glasnik Republike Srpske posted by the Ministry of Finance (vladars.net
    .../mf/PAO/PublishingImages/Pages/default/ and .../mf/Documents/), read from the Wayback Machine since
    vladars.net does not answer from the runner. Each act is cut from its enacting sentence ('На основу члана …',
    kept as the entry "preambula") to its signature line ('Број: …'), as in labour_bylaws.py. MH-298: rs_mf() builds
    the Wayback URL of a file in the PAO folder from its name; amending rulebooks posted there are applied by amend.py.
    MH-300: the last five RS rulebooks of the profit and income tax laws in that folder (inventory losses, market value,
    copyright costs with 17/22, tax returns and tax card, tax bookkeeping from mf/Documents/).
    MH-317: the rulebook on tax returns and the tax card is read from its new text, 17/24, which the Tax Administration of
    RS posts only as a scan without a text layer: the act is given as a transcription of a rendering ("transcription",
    one line per paragraph); the scan is still downloaded to raw/.

Forms and annexes (obrasci, prilozi, anexi with instructions for filling in forms) printed after an act's last article
are not ingested; each act's notes say so. --offline re-splits the originals already downloaded to
corpus/<jurisdiction>/<slug>/raw/.
"""
import argparse
import datetime as dt
import json
import re
import sys
import unicodedata
import urllib.parse
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import labour_bylaws as lb  # noqa: E402  (cut, sources, continuation joins and amendments are shared)
from fetch_act import ROOT, check_sequence, count_articles, split_articles  # noqa: E402

WAYBACK = "https://web.archive.org/web/{}id_/{}"
SL = "https://www.sluzbenilist.ba/page/akt/"
PUFBIH = "https://www.pufbih.ba/v1/public/upload/zakoni/"
PUFBIH_API = "https://pufbih.ba/api/regulations/public/all"
RS_MF = "https://www.vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mf/"
RS_MF_PAO = RS_MF + "PAO/PublishingImages/Pages/default/"
# The Tax Administration's footnotes on the dates of the amending rulebooks ('1 Objavljen u "Službenim novinama
# Federacije BiH" 15.12.2023. godine – stupio na snagu …'), which pdf_text.py leaves in the text of the first page.
FBIH_FOOTNOTE = re.compile(r"^\d{1,2} Objavljen ")
# List items labelled with lower-case Roman numerals ('ii) ne postoji obračun …'), which fetch_act.LIST_ITEM and
# labour_bylaws.LIST_ITEM do not all know (MH-298).
ROMAN_ITEM = re.compile(r"^(i{1,3}|iv|vi{0,3}|ix|x)\)\s")

STATE_SOURCE = ("Text: the act page of Službeni glasnik BiH on sluzbenilist.ba (free HTML). sluzbenilist.ba says the act "
                "'was not entered in Bosnian' ('Ovaj akt nije unešen na bosanskom jeziku'); the Latin text on the page is "
                "the one taken. The Indirect Taxation Authority posts the gazette pages (uino.gov.ba, PROPISI/…) as an "
                "OCR'd scan whose text layer misreads letters and joins words, so it was not used.")
FBIH_SOURCE = ("Text: the Tax Administration of FBiH's unofficial consolidated text ('neslužbena prečišćena verzija'), PDF "
               "with a text layer, listed by its API (" + PUFBIH_API + ", entry 'pravilnici'). It is not an official "
               "consolidation and was **not compared word by word** with the original and amending rulebooks (the Tax "
               "Administration posts them too, see source_urls); its consolidations of the tax laws misapplied some "
               "words (MH-291, MH-293). Gazette pages of Službene novine FBiH need a subscription. Footnotes of the PDF "
               "(which amending act changed a provision) are dropped by pdf_text.py.")
RS_SOURCE = ("Text: the gazette page as posted by the RS Ministry of Finance (vladars.net); vladars.net does not answer "
             "from the runner, so the PDF was read from the Wayback Machine snapshot named in source_urls. The PDF has a "
             "text layer (Cyrillic, extracted by pdf_text.py).")
RS_NO_LIST = ("Amendments: Službeni glasnik Republike Srpske has no free act lists (corpus/SOURCES.md) and the Ministry of "
              "Finance's archived folders (Wayback CDX of vladars.net/…/mf/, 2026-12-15) hold no amending act of this "
              "title, so a later amendment or repeal cannot be excluded.")
FBIH_TOC = ("Amendments: the gazette numbers are those the Tax Administration lists; the act lists of Službene novine FBiH "
            "2016–2026 (gazette_toc.py, MH-74, checked 2026-12-15; issues 2018/090, 2019/059, 2019/061, 2022/004–005 list "
            "no act and were not checked) show {}.")
STATE_TOC = ("Amendments: no amending act of this title in the act lists of Službeni glasnik BiH {} (gazette_toc.py, "
             "MH-74; issues with no act list and an inconclusive PDF not covered).")
UIO_VAT = "https://www.uino.gov.ba/portal/wp-content/uploads/PROPISI/2_Porezi/1_PDV/2_Pravilnici/"
VAT_GAZETTE = ("Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, "
               "45/26")
VAT_NOTES = [
    "Bylaw of the Governing Board of the Indirect Taxation Authority under Zakon o porezu na dodatu vrijednost čl. 70 and "
    "Zakon o sistemu indirektnog oporezivanja u BiH čl. 14 st. 3, adopted 12 December 2005; Službeni glasnik BiH 93/05. In "
    "force on the eighth day after publication, applied from 1 January 2006; it repealed the rulebook of the same title of "
    "52/05 (čl. 140).",
    "Base text: the Indirect Taxation Authority's PDF of 93/05 (uino.gov.ba, PROPISI/2_Porezi/1_PDV/2_Pravilnici/B/, the "
    "Bosnian edition), with a text layer (not a scan). It is a retyped copy, not the gazette page: free gazette PDFs on "
    "sluzbenilist.ba start in 2009. Not compared with the gazette page.",
    "Not an official consolidated text (none exists on an official site): 93/05 with the thirteen amending rulebooks applied "
    "by scripts/corpus/tax_bylaws.py (amend.py). The list of amending acts is the one each amending act gives in its first "
    "article (93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25 and, in 45/26, all "
    "of them), checked against the act lists of Službeni glasnik BiH (see the last note).",
    "Sources of the amending acts: 21/06, 60/06, 6/07, 35/08 and 65/10 from the Authority's Bosnian PDFs (text layer). The "
    "Authority's file names are shifted: its file '…broj-6006' repeats 21/06, the file '…broj-0607' holds 60/06 (65th "
    "session, 25 July 2006) and the file '…broj-10007' holds 6/07 (71st session, 5 December 2006); each was identified by "
    "its session and the list of earlier amendments it cites. 100/07 (83rd session, 4 December 2007) is posted only in the "
    "Croatian and Serbian editions; the Croatian text was applied, and 35/08 čl. 11 then replaced the whole of čl. 35, so "
    "none of its Croatian wording remains. 85/17, 44/20, 47/22, 87/22, 62/23, 25/25 and 45/26: the Bosnian text in the "
    "free PDF of the whole gazette issue on sluzbenilist.ba (65/10's issue PDF prints in the old YU font, so the "
    "Authority's copy was used).",
    "Text inserted by an amendment keeps the amendment's wording, so the act mixes 'poreski' (93/05) and 'porezni', "
    "'uslovi' and 'uvjeti'. Article titles of 93/05 are printed without parentheses, those inserted by amendments in "
    "parentheses (or without, as 25/25 prints them); each is kept as printed.",
    "Not ingested: the Normativ za utvrđivanje rashoda na koji se ne plaća PDV (čl. 11 st. 4, a separate annex), the "
    "Uputstvo za popunjavanje PDV prijave (6/07 čl. 14, 85/17, 47/22), Aneks 1 on leasing contracts (35/08 čl. 2) and all "
    "forms (P PDV, CD-PDV 1, 1M and 2, PDV-SL-1, PDV-SL-2, PDV-SPO, SPP-PDV, I-DH, ZKPS, IKPS). Also not part of the "
    "text: the amending acts' own transitional and final provisions (21/06 čl. 8, 25/25 čl. 25: applied 90 days after "
    "entry into force, 45/26 čl. 2), except where an amending act inserts them as articles of the rulebook (čl. 95a by "
    "44/20, čl. 132a by 60/06).",
    "Readings: 21/06 čl. 2 deletes čl. 54 st. 2 tač. d) together with its own words; c) keeps its comma. 60/06 čl. 2 "
    "inserts čl. 132a 'u poglavlju XIX – PRIJELAZNE I ZAVRŠNE ODREDBE ispred člana 133.', so it is given chapter XIX's "
    "title as 93/05 prints it ('XIX PRELAZNE I ZAVRŠNE ODREDBE'). 6/07 čl. 12 adds 'novi stav (3)' to čl. 78 without "
    "printing its number; '(3)' is added. 6/07 čl. 13 inserts words ending in a full stop in the middle of čl. 100 st. 1 "
    "tač. a); the stop is left out (25/25 later replaced the paragraph). 35/08 čl. 15 deletes čl. 73, kept as '(brisano)'. "
    "47/22 čl. 3 and čl. 6 print an instruction inside the quoted new text ('(3) Dosadašnji stav (2) postaje stav (3).', "
    "'U stavu (3), na početku stava, iza riječi \"Ispravka\", riječi \" prvobitnog odbitka\" se brišu.'); both are "
    "carried out as instructions, not inserted as text. 25/25 čl. 17 adds ', ' and tač. h) after the bracket closing tač. "
    "g) of čl. 80 st. 1; the full stop that ended g) ends h). 25/25 čl. 22 cites the form as \"PDV-SL2\" where čl. 105 "
    "prints „PDV-SL-2“; the form's name is kept as čl. 105 prints it.",
    "25/25 čl. 20 replaces 'kupac' and 'strano lice', in every case form, by 'strani državljanin' in the same case 'u "
    "nastavku tačke c) Poglavlja XIV' (čl. 96–105, after čl. 96 itself was replaced by čl. 19). Replaced, one edit each: "
    "čl. 98 'kupcu', čl. 99 'Kupac', čl. 100 st. 3 'kupcu', čl. 101 st. 1 'strana lica' (plural: 'strani državljani'), "
    "čl. 102 st. 1 'Kupcu' and st. 2 'strano lice', čl. 103 'kupac' and its title 'Obaveza kupca', čl. 104 st. 1–5 (five "
    "forms of 'kupac'), čl. 105 st. 1 'kupcima'. 'kupovine' (purchase) and 'kupljena' are other words and stay. An "
    "'absent' check confirms that no form of either word is left in čl. 96–105.",
    "The formulas of čl. 74 (35/08 čl. 16) are printed as fractions; the text keeps the lines in the order the PDF's text "
    "layer gives them (numerator and denominator on one line). Read them against the source PDF. 93/05 čl. 23 st. 2 "
    "(the recalculated rate) is kept likewise.",
    "Amendments: the act lists of Službeni glasnik BiH 2005–2026 (gazette_toc.py --match \"PRIMJENI ZAKONA O POREZU NA "
    "DODA\", MH-294, read 2026-12-15) show 52/05 (the rulebook 93/05 repealed), 93/05 and exactly the thirteen amending "
    "rulebooks applied here, the last 45/26 (30. 6. 2026). Not covered: about 70 issues of 2007–2026 that list no act and "
    "whose PDF does not say it has no official part (gazette_toc.py lists them), two of them too large to download on the "
    "runner. The Authority's folder also holds a 2024 draft ('…s-list-XX-XX-03-10-2024-TEST'), which no act list shows as "
    "published.",
]
UIO_VAT_B = UIO_VAT + "B/"


def gazette_issue(act: str, start: str, end: str) -> dict:
    number, year = act.split("/")
    return {"act": act, "file": f"{number}-{year}-issue.pdf", "start": start, "end": end,
            "url": f"https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja={number}&NivoIzdavanja_FK=1&GodinaIzdanja=20{year}"}


VAT_AMENDMENTS = [
    {"act": "21/06", "file": "21-06.pdf",
     "url": UIO_VAT_B + "B-1-11-Pravilnik-o-izmjenama-i-dopunama-Pravilnika-o-primjeni-Zakona-o-PDV-broj-2106.pdf"},
    {"act": "60/06", "file": "60-06.pdf",   # filed by the UIO as '0607'; its file '6006' repeats 21/06
     "url": UIO_VAT_B + "B-1-13-P-i-d-Pravilnika-o-primjeni-Zakona-o-PDV-uz-Uputstvo-za-popunjavanje-PDV-prijave-broj-0607.pdf"},
    {"act": "6/07", "file": "6-07.pdf",     # filed by the UIO as '10007'
     "url": UIO_VAT_B + "B-1-14-Pravilnik-o-dopunama-Pravilnika-o-primjeni-Zakona-o-PDV-broj-10007.pdf"},
    {"act": "100/07", "file": "100-07-h.pdf",  # only the Croatian and Serbian versions are posted
     "url": UIO_VAT + "H/H-1-14-Pravilnik-o-dopunama-Pravilnika-o-primjeni-Zakona-o-PDV-broj-10007.pdf"},
    {"act": "35/08", "file": "35-08.pdf",
     "url": UIO_VAT_B + "B-1-15-Pravilnik-o-dopunama-Pravilnika-o-primjeni-Zakona-o-PDV-broj-3508.pdf"},
    {"act": "65/10", "file": "65-10.pdf",   # the gazette issue PDF prints in the old YU font
     "url": UIO_VAT_B + "B-1-16-Pravilnik-o-dopunama-Pravilnika-o-primjeni-Zakona-o-porezu-na-dodatu-vrijednost-Sluzbeni-glasnik"
            "-BiH-broj-6510b.pdf"},
    # From 2017 on: the Bosnian text in the free PDF of the whole gazette issue (sluzbenilist.ba), cut from a line of its
    # first article that the Croatian version does not share to its signature.
    gazette_issue("85/17", "U Pravilniku o primjeni Zakona o porezu na dodatu vrijednost (\"Službeni glasnik BiH\", br. 93/05",
                  "Broj 02-17-86-2/17"),
    gazette_issue("44/20", "U Pravilniku o primjeni Zakona o porezu na dodanu vrijednost (\"Službeni glasnik BiH\", br. 93/05, "
                  "21/06, 60/06, 6/07, 100/07, 35/08, 65/10 i 85/17) član 93.", "Broj 02-02-04-1/20"),
    gazette_issue("47/22", "U Pravilniku o primjeni Zakona o porezu na dodanu vrijednost (\"Službeni glasnik BiH\", br. 93/05, "
                  "21/06, 60/06, 6/07, 65/10,100/07, 35/08, 85/17 i 44/20) u članu 8.", "Broj 02-02-42-1/22"),
    gazette_issue("87/22", "\" (5) Porezni obveznici koji imaju status \"velikih obveznika indirektnih poreza\"", "Broj 02-02-89-1/22"),
    gazette_issue("62/23", "U Pravilniku o primjeni Zakona o porezu na dodanu vrijednost (\"Službeni glasnik BiH\", br. 93/05, "
                  "21/06, 60/06, 6/07, 65/10, 100/07, 35/08, 85/17, 44/20, 47/22 i 87/22) iza člana 11.", "Broj 02-02-36-1/23"),
    gazette_issue("25/25", "U Pravilniku o primjeni Zakona o porezu na dodanu vrijednost (\"Službeni glasnik BiH\", br. 93/05, "
                  "21/06, 60/06, 6/07, 65/10, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22 i 62/23, u daljnjem tekstu: "
                  "Pravilnik) u članu 2a.", "Broj 02-02-56/24"),
    gazette_issue("45/26", "U Pravilniku o primjeni Zakona o porezu na dodatu vrijednost (\"Službeni glasnik BiH\", br. 93/05, "
                  "21/06, 60/06, 6/07, 65/10, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23 i 25/25)",
                  "Broj 02-02-25-5/25"),
]


def fbih_act(slug: str, title: str, gazette: str, law: str, url: str, start: str, end: str, notes: list[str],
             originals: list[str], source: str = FBIH_SOURCE, **extra) -> dict:
    act = {"jurisdiction": "fbih", "slug": slug, "title": title, "gazette": gazette, "law": law, "url": url,
           "start": start, "end": end, "preamble_start": "", "consolidated": True,
           "notes": notes[:1] + [source] + notes[1:], "also": originals,
           "layout": {"lettered_titles": True}, "drop_pattern": FBIH_FOOTNOTE}
    act.update(extra)
    return act


FBIH_ORIGINAL_SOURCE = (
    "Base text: the Tax Administration of FBiH's copy of {} (PDF with a text layer, listed by its API, " + PUFBIH_API
    + ", entry '{}', 'pravilnici', field 'prociscena', which despite the name holds the original rulebook). Not the "
    "gazette page: gazette pages of Službene novine FBiH need a subscription, and neither the Government of FBiH's "
    "register of laws nor the Federal Ministry of Finance (fmf.gov.ba, 'Propisi', 2026-12-15) posts the rulebook. Not "
    "compared with the gazette page.")
RESIDENCE_CONSOLIDATION = ("https://pufbih.ba/v1/public/upload/zakoni/b4848-7b55c-pravilnik-o-poreznoj-rezidentnosti-"
                           "precisceni-21-24.pdf")
FBIH_INCOME_SOURCE = (
    "Base text: the Tax Administration of FBiH's copy of 48/21 (PDF with a text layer, listed by its API, " + PUFBIH_API
    + ", entry 'Z3 - Porez na dohodak', 'pravilnici', field 'prociscena', which despite the name holds the original "
    "rulebook). Not the gazette page: gazette pages of Službene novine FBiH need a subscription, and neither the "
    "Government of FBiH's register of laws nor the Federal Ministry of Finance (fmf.gov.ba, 'Propisi', 2026-12-15) posts "
    "the rulebook. Not compared with the gazette page.")
# The seventeen amending rulebooks, from the same API entry ('dopune'); Bosnian files (the Croatian files of 77/21,
# 20/22, 36/24, 57/24, 11/25, 22/25, 33/25, 43/25, 60/25, 9/26 and 12/26 are the same text, MH-295).
INCOME_AMENDMENTS = [
    {"act": act, "file": act.replace("/", "-") + ".pdf", "url": url} for act, url in [
        ("77/21", PUFBIH + "7fd72-pravilnik-o-izmjeni-pravilnika-o-primjeni-zakona-o-porezuna-dohodak-77-21.pdf"),
        ("20/22", PUFBIH + "76273-pravilnik-o-izmjeni-pravilnika-o-primjeni-zakona-o-porezu-na-dohodak-20-22.pdf"),
        ("57/22", PUFBIH + "c36c6-57_22.pdf"),
        ("5/23", PUFBIH + "c31bd-pravilnik-o-izmjeni-pravilnika-o-prijeni-zakona-o-porezu-na-dohodak-05-23.pdf"),
        ("85/23", PUFBIH + "29834-pravilnik-o-izmjenama-i-dopunama-pravilnika-o-primjeni-zakona-o-porezu-na-dohodak-"
                           "85-23-v2.pdf"),
        ("97/23", PUFBIH + "35b1d-pravilnik-o-izmjenama-pravilnika-o-primjeni-zakona-o-porezu-na-dohodak-97-23.pdf"),
        ("36/24", PUFBIH + "5e27f-pravilnik-o-izmjenama-i-dopunama-pravilnika-o-primjeni-zakona-o-porezu-na-dohodak-"
                           "36-24-2-.pdf"),
        ("57/24", PUFBIH + "7e2fb-pravilnik-o-dopuni-pravilnika-o-primjeni-zakona-o-porezu-na-dohodak-57-24.pdf"),
        ("101/24", PUFBIH + "12b93-pravilnik-o-izmjenama-i-dopunama-zakona-o-porezu-na-dohodak-101-24-.pdf"),
        ("11/25", PUFBIH + "dae04-pravilnik-o-dopunama-pravilnika-o-primjeni-zakona-o-porezu-na-dohodak-11-25.pdf"),
        ("22/25", PUFBIH + "acdfa-pravilnik-o-dopunama-pravilnika-o-primjeni-zakona-o-porezu-na-dohodak-22-25.pdf"),
        ("33/25", PUFBIH + "96193-pravilnik-o-izmjenama-pravilnika-o-primjeni-zakona-o-porezu-na-dohodak-33-25.pdf"),
        ("43/25", PUFBIH + "0605c-pravilnik-o-izmjenama-i-dopuni-pravilnika-o-primjeni-zakona-o-porezu-na-dohodak-"
                           "43-25.pdf"),
        ("60/25", PUFBIH + "477ba-pravilnik-izmjeni-pravilnika-o-primjeni-zakona-o-porezu-na-dohodak-60-25.pdf"),
        ("9/26", "https://pufbih.ba/v1/public/upload/zakoni/0502206_Porez_na_dohodak_09_26/Pravilnik%20dopuni%20"
                 "Pravilnika%20o%20primjeni%20Zakona%20o%20porezu%20na%20dohodak%2009-26.pdf"),
        ("12/26", "https://pufbih.ba/v1/public/upload/zakoni/16_02_2026teksta%20Pravilnika%20o%20primjeni%20Zakona%20o%20"
                  "porezu%20na%20dohodak_12_26/16_02_2026_Pravilnik%20o%20dopuni%20Pravilnika%20o%20primjeni%20Zakona%20o"
                  "%20porezu%20na%20dohodak%2012-26.pdf"),
        ("62/26", "https://pufbih.ba/v1/public/upload/zakoni/04122026/04122026Pravilnik_izmjeni_Pravilnika_o_primjeni_"
                  "Zakona_o_porezu_na_dohodak_62-26.pdf"),
    ]
]
INCOME_CONSOLIDATION = ("https://pufbih.ba/v1/public/upload/zakoni/04122026/"
                        "04122026PRECISCENI_Pravilnik_o_primjeni_Zakona_o_porezu_na_dohodak_62-26.pdf")
INCOME_ACT = fbih_act(
    "pravilnik-o-primjeni-zakona-o-porezu-na-dohodak",
    "Pravilnik o primjeni Zakona o porezu na dohodak",
    "Službene novine Federacije BiH 48/21, 77/21, 20/22, 57/22, 5/23, 85/23, 97/23, 36/24, 57/24, 101/24, 11/25, "
    "22/25, 33/25, 43/25, 60/25, 9/26, 12/26, 62/26",
    "Zakon o porezu na dohodak (FBiH)",
    PUFBIH + "e575a-pravilnik-o-primjeni-zakona-o-porezu-na-dohodak.pdf",
    "POGLAVLJE I. OSNOVNE ODREDBE", "Broj 05-02-2- 4431/21-1",
    [
        "Bylaw of the Federal Minister of Finance implementing the Zakon o porezu na dohodak (FBiH), June 2021 "
        "(Broj 05-02-2-4431/21-1); it replaced the rulebook of 67/08 (and its amendments to 21/20), which the Tax "
        "Administration marks 'nije u primjeni'. In force on the eighth day after publication, some provisions "
        "applied later (čl. 86).",
        "Not an official consolidated text: 48/21 with the seventeen amending rulebooks applied by "
        "scripts/corpus/tax_bylaws.py (amend.py; MH-295), each from the Tax Administration's copy (PDF with a text "
        "layer, same API entry, field 'dopune'; source_urls). Until MH-295 the act was the Tax Administration's "
        "unofficial consolidation of 4 December 2026 (" + INCOME_CONSOLIDATION + "); compared with it provision by "
        "provision, it was wrong in many places, so the act was rebuilt (the differences are listed below).",
        "Annexes (ANEX 1–4 with instructions for filling in the forms PK-1001, MIP-1023, PMIP-1024 and GPZ-1052) and the "
        "forms are not ingested, nor the amending acts' changes to them (77/21 čl. 7, 20/22 čl. 6–8, 5/23 čl. 8, 85/23 "
        "čl. 7), nor the amending acts' own final articles on entry into force.",
        "The formula in čl. 50 st. 3 is printed in mathematical italic letters (U+1D400–1D7FF); they are mapped to plain "
        "letters (NFKC) and the formula kept on the line the PDF draws ('broi mjeseci' as printed).",
        "Readings (MH-295): 5/23 čl. 3 (čl. 20 st. 10–12 inserted, st. 10–19 renumbered) is not carried out, since "
        "85/23 čl. 1 replaced the whole of čl. 20 and prints the text 5/23 inserted as its st. 9–11; the earlier edits "
        "of čl. 20 st. 2 and 3 (77/21 čl. 3, 20/22 čl. 2) are applied before it. 20/22 čl. 5 names 'broj 66/02' where "
        "čl. 52 st. 1 tač. b) prints 'broj: 66/02', and 85/23 čl. 3 then names the citation as 'br. 66/09, 3/10 i 16/12' "
        "where 20/22 had written '38/10'; both replace the citation the article prints. 20/22 čl. 3 deletes 'za "
        "zaposlenike' in čl. 21 st. 1 with the space before it ('djelatnosti, obračunava'). 5/23 čl. 5 replaces 'iz "
        "člana 12. st. (1), (2) i (3). Zakona' in čl. 57 st. 5; its new words end with a full stop, which replaces the "
        "one that ended the sentence. 36/24 čl. 5 says 'U članu (10)' for čl. 57 st. (10). 36/24 čl. 6 replaces "
        "'Poreznoj upravi' at the end of čl. 59 st. 4 by words ending in a full stop, which replaces the sentence's. "
        "36/24 čl. 11 deletes 'u skladu sa njenim uputama' from čl. 75 st. 1 with one of its two commas (the source "
        "prints 'uputamа' with a Cyrillic 'а'). 101/24 replaces the date '1.1.2025. godine' in čl. 12 st. 7, 31 st. 6, 33 "
        "st. 4, 57 st. 11 and 64 st. 8, where 36/24 wrote '01.01.2025. godine'; the date is replaced. New list points "
        "keep the punctuation the amending acts print: in čl. 10 st. 1 tač. d) to g) each end with a full stop and h) "
        "(12/26, 62/26) with none, the full stop standing outside the quotation marks; in čl. 14 st. 2 tač. f) ends "
        "with a full stop before the g) that 43/25 added. 62/26 names 'broj; 10/26)' where h) prints 'broj 10/26)'. The "
        "amending acts renumber paragraphs without updating every reference to them: čl. 53 st. 4 (st. 3 before 85/23) "
        "still says 'osim u slučaju iz stava (4) ovog člana' and čl. 45 st. 8 'iz člana 53. stav (4)', meaning the "
        "paragraph that is st. 5 since 85/23; čl. 86 names čl. 12 st. (5), 31 st. (5), 57 st. (10) and 64 st. (7) as "
        "numbered in 48/21. Kept as amended.",
        "Compared (MH-295) with the Tax Administration's consolidation of 4 December 2026, article by article: outside "
        "the amended provisions the two texts agree word for word (they differ in spaces around hyphens, e.g. 'PK– 1002', "
        "and in line breaks). In the amended provisions the consolidation is wrong in these places, and the act now "
        "follows the amending rulebooks: čl. 57 st. 4 and 5 (5/23 čl. 5 not applied: 'iz stava (1)' for '(3)', 'st. (1), "
        "(2) i (3).'); čl. 53 still prints st. (5) on the 50% reduction to 31. 12. 2022, which 5/23 čl. 4 deleted, and "
        "reads 'ikojima' in st. 1; čl. 57 st. 9 drops the full stop; čl. 20 prints st. 11 as '11)' "
        "inside st. 10, so the paragraphs after it are numbered one higher than their place; čl. 21 st. 2 "
        "'ispolatiocu' for 'isplatiocu'; čl. 31 st. 7 ends with a stray quotation mark; čl. 52 st. 1 tač. b) opens "
        "'\"Uredbom'; the dates in čl. 12, 31, 33, 57 and 64 read '01.01.2026.' where 43/25 wrote '1.1.2026.'; čl. 14 st. "
        "2 tač. f) and čl. 10 st. 1 tač. h) end with a comma and a full stop the amending acts do not print. Its PDF "
        "also breaks čl. 45 st. 2 and čl. 74 st. 1 before '(7) i (8) Zakona' and '(2) Zakona', which the splitter read "
        "as new paragraphs, and the earlier corpus text carried the last words of čl. 1 ('GPZ-1052).') and of čl. 34 "
        "('OLP-1021).') as division titles of the articles after them; 48/21 is joined at those places (joins). čl. 59 "
        "st. 4 and čl. 82 st. 7 read 'ili elektronskim putem upotrebom kvalificirane elektronske potvrde', as 36/24 čl. 6 "
        "and 13 print it and the consolidation has it; until MH-311 pdf_text.py dropped those words, the first line of "
        "a column at the top of pages 2 and 3 of 36/24, as a running header, and the corpus text lacked them.",
        FBIH_TOC.format("exactly these seventeen amending rulebooks after 48/21 and nothing later (the amendments "
                        "listed there before 48/21, 52/16 … 21/20, are of the 67/08 rulebook)"),
    ],
    [],
    source=FBIH_INCOME_SOURCE,
    consolidated=False,
    math=True,
    amendments=INCOME_AMENDMENTS,
    joins=[
        # paragraphs the PDF breaks after an article number, 'br.', 'čl.', 'tač.' or '(Obrazac', and article titles
        # printed on two lines; a line ending '1.' or '(Obrazac' is not joined by labour_bylaws.join_continuations
        "(3) Sastavni dio ovo", "(3) Sastavni dio ovo", "1. preneseni porezni", "(2) U poreznu osnovi",
        "b) Zakona o posebnin", "(1) Isplatilac priho", "(3) Porezni obveznik koji", "d) vrijednosti priho",
        "(3) Mjesečna akontac", "(Sadržaj Obračunskog", "prihodima zaposlenik", "(6) Svaki red Obrasca GIP-1022", "(5) Isplatilac dohotka od samostalnog",
        "(1) Pored djelatnost", "(3) Poslovnim prihod", "(1) Poreznim obveznicima koji obavljaju samostalnu",
        "d) Evidencija potraživanja i obaveza (Obrazac", "(6) Popisna lista dugotrajne imovine (Obrazac",
        "(Popisna lista dugotrajne imovine (Obrazac", "(1) Porezni obveznik je dužan izvršiti popis",
        "(Evidencija potraživanja i obaveza (Obrazac", "(5) Izuzetno, porezn", "koji će dodijeliti P",
        "(1) Porez na dohodak od drugih samostalnih djelatnosti iz čl", "(1) Dohodak od zajed", "(1) Dohodak od zajed",
        "(3) Osnovicu za obračun poreza na dohodak od nagradnih igara", "(2) Dijete koje živi",
        "2) Popisnu listu dugotrajne imovine (Obrazac", "(3) Ako nakon odbitk",
        # a paragraph broken before a line that starts like a paragraph number ('st.' / '(7) i (8) Zakona')
        "(2) Izuzetno od stava (1) ovog člana, porezni obveznici koji samostalnu",
        "(3) Porez na dohodak od drugih samostalnih djelatnosti iz člana 12. stav (4)",
        "(3) Rezidentni porezni obveznik iz člana 2. st.",
        "e) kod dohotka od vremenski ograničenog ustupanja imovinskih prava",
    ],
)

def rs_act(slug: str, title: str, gazette: str, law: str, snapshot: str, url: str, start: str, end: str,
           notes: list[str], no_list: str = RS_NO_LIST, **extra) -> dict:
    act = {"jurisdiction": "rs", "slug": slug, "title": title, "gazette": gazette, "law": law,
           "url": WAYBACK.format(snapshot, url), "start": start, "end": end,
           "notes": notes[:1] + [RS_SOURCE] + notes[1:] + [no_list]}
    act.update(extra)
    return act


FBIH_SCAN = ("Amendments: the act lists of Službene novine FBiH 2017–2026 on sluzbenilist.ba (gazette_toc.py's issue pages, "
             "MH-296, read 2026-12-15; 5 issues list no act and were not checked: one of 2018, two of 2019, two of 2022) "
             "show {}.")
STATE_SCAN = ("Amendments: the act lists of Službeni glasnik BiH 2009–2026 on sluzbenilist.ba (gazette_toc.py's issue pages, "
              "titles matched for 'PRAVILNIK … AKCIZ | MARKIC | JEDINSTVENI REGISTAR', MH-296, read 2026-12-15) show {}. Issues "
              "whose page lists no act were not checked.")
UIO_EXCISE = "https://www.uino.gov.ba/portal/wp-content/uploads/PROPISI/2_Porezi/2_Akciza/2_Pravilnici/B/"
# The eight amending rulebooks: the act pages of Službeni glasnik BiH on sluzbenilist.ba (free HTML from 2011), except
# 48/12, whose act page prints '@@*' for some quotation marks: there the free PDF of the whole gazette issue (text layer).
EXCISE_AMENDMENTS = [
    {"act": "80/11", "file": "80-11.html", "url": SL + "gztz5k76kjn45hPHSR24jb4k="},
    gazette_issue("48/12", "U Pravilniku o primjeni Zakona o akcizama u Bosni i Hercegovini (\"Službeni glasnik BiH\", br. 50/09 i "
                  "80/11)", "Broj 02-02-38-2/12"),
    {"act": "74/14", "file": "74-14.html", "url": SL + "tlwZ7uTBB5o="},
    {"act": "85/17", "file": "85-17.html", "url": SL + "n21INzRmF2Q="},
    {"act": "4/18", "file": "4-18.html", "url": SL + "BRZYicBhN60="},
    {"act": "3/21", "file": "3-21.html", "url": SL + "m2vSx5jfvOk="},
    {"act": "62/21", "file": "62-21.html", "url": SL + "jaonSjohz4nh78h77LwhI="},
    {"act": "85/22", "file": "85-22.html", "url": SL + "jbnW4qSn3tk="},
]
EXCISE_ACT = {
    "jurisdiction": "state",
    "slug": "pravilnik-o-primjeni-zakona-o-akcizama-u-bosni-i-hercegovini",
    "title": "Pravilnik o primjeni Zakona o akcizama u Bosni i Hercegovini",
    "gazette": "Službeni glasnik BiH 50/09, 80/11, 48/12, 74/14, 85/17, 4/18, 3/21, 62/21, 85/22",
    "law": "Zakon o akcizama u Bosni i Hercegovini čl. 43; Zakon o sistemu indirektnog oporezivanja u BiH čl. 14",
    "url": UIO_EXCISE + "B-1-Pravilnik-o-primjeni-zakona-o-akcizama-u-Bosni-i-HercegoviniSluzbeni-glasnik-BiH-broj-5009.pdf",
    "start": "Na osnovu člana 14. Zakona o sistemu indirektnog oporezivanja u Bosni i Hercegovini („Službeni glasnik BiH, br. 44/03",
    "end": "Broj:50-4-66-36/09",
    "notes": [
        "Bylaw of the Governing Board of the Indirect Taxation Authority under Zakon o sistemu indirektnog oporezivanja u "
        "BiH čl. 14 and Zakon o akcizama u BiH čl. 43, adopted at its session of 18 June 2009 (Broj 50-4-66-36/09, signed "
        "19. 6. 2009); Službeni glasnik BiH 50/09 (29. 6. 2009). In force on the eighth day after publication; it repealed the "
        "rulebook of the same title of 18/05 and 45/05 (čl. 72).",
        "Base text: the Indirect Taxation Authority's PDF of 50/09 (uino.gov.ba, PROPISI/2_Porezi/2_Akciza/2_Pravilnici/B/, the "
        "Bosnian edition), with a text layer (not a scan). It is the Authority's copy, not the gazette page: free act pages on "
        "sluzbenilist.ba start in 2011 and the PDF of issue 50/09 is not free. Not compared with the gazette page.",
        "Not an official consolidated text (none exists on an official site): 50/09 with the eight amending rulebooks applied "
        "by scripts/corpus/tax_bylaws.py (amend.py; MH-296). Sources of the amending acts: the act pages of Službeni glasnik BiH "
        "on sluzbenilist.ba (80/11, 74/14, 85/17, 4/18, 3/21, 62/21, 85/22; free HTML, the publisher's Latin text) and, for "
        "48/12, the Bosnian text in the free PDF of the whole issue (its act page prints '@@*' for two quotation marks). The "
        "2012 and 2014 issue PDFs were compared with the act pages where the texts looked odd and print the same words "
        "('0.013 g/1', 'ne veći od od', '?' between two tariff codes of čl. 9 st. 3 tač. a), '0,20 KM/1', 'srazmjemo'); they "
        "are kept as printed.",
        "The amending acts' first articles list the earlier ones: 74/14 '50/09, 80/11 i 48/12', 85/17 '… i 74/14', 4/18 '… i "
        "85/17', 3/21 '… 85/17 i 4/18', 62/21 '… 4/18 i 3/21'. 85/22 lists '50/09, 80/11, 48/12, 74/14, 85/17 i 4/18' and "
        "leaves out 3/21 and 62/21, which only change tariff codes in čl. 3, 4, 6, 8, 9 and 10; both are applied.",
        "Readings: 48/12 čl. 1 replaces the definition of 'držalac skladišta ulja za loženje' in čl. 2 and 'adds' the term "
        "'Carinska tarifa Bosne i Hercegovine … CT BiH' without saying where; it is put after the last definition, with the "
        "quotation marks and full stop 48/12 prints. Article titles inserted or replaced keep the amending act's form "
        "('Kerozin (petrolej)' in čl. 5 is printed without parentheses). Where an amending act replaces a whole article or "
        "list and closes its quotation after the last item, a full stop printed outside the quotation marks is left out "
        "(čl. 3 st. 2 tač. e), čl. 5, čl. 49 st. 4, čl. 71a). 48/12 čl. 12 names 'stava (2) Pravilnika' where čl. 49 st. 3 "
        "tač. a) prints 'stava (2) pravilnika'; it is replaced by 'stava (1) tačka c) Pravilnika' (čl. 46, by then without "
        "numbered paragraphs, has the invoice clause in tač. c)). 48/12 čl. 13 replaces the full stop after 'iznosu' in čl. 50 "
        "st. 3 tač. c) by a comma and adds words; the sentence that followed ('Faktura koja ne sadrži …') is kept after a full "
        "stop. 48/12 čl. 14 deletes the mark 'EX 1' in čl. 51 st. 2 tač. a) together with the dash joining it "
        "('prijave–EX 1 s'). 74/14 čl. 2 adds ', fizičkog lica' after 'pravnog lica' in čl. 14 st. 2 and 4, where no comma "
        "follows 'pravnog lica' ('pravnog lica ili preduzetnika'). 4/18 čl. 2, 4 and 5 replace 'd) i e)' by 'd), e) i g)' in "
        "čl. 13, 29 and 34 st. 1. 3/21 čl. 2 replaces the two tariff codes '2710 20 15 00' and '2710 20 17 00' in čl. 4 tač. b) "
        "by one, '2710 20 16 00'. 85/22 čl. 1 deletes čl. 19 st. 1 and renumbers st. 2–6; čl. 19 st. 2 (st. 3 before) still "
        "says 'Na proizvode iz stava (2) ovog člana', meaning the paragraph that is st. 1 since 85/22; kept as amended.",
        "Not ingested: the forms (PPPA, PSA, PDA with its Uputstvo za popunjavanje prijave akcize as replaced by 85/17 and 4/18 "
        "čl. 8, SNA, PPLO, ZPLO, RSUL, IKUL, PUT-II to PUT-V) and the amending acts' own articles on entry into force.",
        STATE_SCAN.format("50/09 and exactly these eight amending rulebooks (80/11, 48/12, 74/14, 85/17, 4/18, 3/21, 62/21, "
                          "85/22), the last of 27. 12. 2022"),
    ],
    "consolidated": False,
    "amendments": EXCISE_AMENDMENTS,
    "published": {"issue": "50/09", "date": "2009-06-29",
                  "source": "act list of Službeni glasnik BiH 50/09 on sluzbenilist.ba (gazette_toc.py, MH-296)"},
    "joins": ["(2) Ostali proizvodi od kahve koji u sebi sadrže 50%"],
}

STAMPS_ACT = {
    "jurisdiction": "state",
    "slug": "pravilnik-o-akciznim-markicama-za-duhanske-preradjevine-alkoholna-pica-vocnu-prirodnu-rakiju-kahvu-i-vino",
    "title": "Pravilnik o akciznim markicama za duhanske prerađevine, alkoholna pića, voćnu prirodnu rakiju, kahvu i vino",
    "gazette": "Službeni glasnik BiH 50/09, 74/14, 85/22",
    "law": "Zakon o akcizama u Bosni i Hercegovini čl. 25 st. 3; Zakon o sistemu indirektnog oporezivanja u BiH čl. 14 st. 3",
    "url": UIO_EXCISE + "B-2-Pravilnik-o-akciznim-markicama-za-duhanske-preradevine-alkoholna-pica-vocnu-prirodnu-rakiju-kahvu-i-"
           "vino-Sluzbeni-glasnik-BiH-broj-5009.pdf",
    "start": "Na osnovu člana 14. stav (3) Zakona o sistemu indirektnog oporezivanja",
    "end": "Broj:50-4-66-35/09",
    "notes": [
        "Bylaw of the Governing Board of the Indirect Taxation Authority under Zakon o sistemu indirektnog oporezivanja u "
        "BiH čl. 14 st. 3 and Zakon o akcizama u BiH čl. 25 st. 3 (excise stamps on tobacco products, alcoholic drinks, fruit "
        "brandy, coffee and wine), adopted 18 June 2009 (Broj 50-4-66-35/09, signed 19. 6. 2009); Službeni glasnik BiH 50/09 "
        "(29. 6. 2009). In force on the eighth day after publication; it repealed the Pravilnik o poreznim markicama za "
        "duhanske prerađevine i kontrolnim markicama za alkoholna pića i vina (18/05, 38/05, 74/05; čl. 27).",
        "Base text: the Indirect Taxation Authority's PDF of 50/09 (uino.gov.ba, PROPISI/2_Porezi/2_Akciza/2_Pravilnici/B/), "
        "with a text layer; not the gazette page (the PDF of issue 50/09 is not free). Not compared with the gazette page. The "
        "Governing Board's letterhead printed above the enacting sentence is left out.",
        "Not an official consolidated text: 50/09 with 74/14 and 85/22 applied by scripts/corpus/tax_bylaws.py (amend.py; "
        "MH-296), both from their act pages on sluzbenilist.ba. 74/14 čl. 1 is compared with the free PDF of issue 74/14: both "
        "print 'd) za kahvu na obrascu ZI-KA.2.' (kept).",
        "Readings: 74/14 čl. 2 adds 'iz člana 12. stav (1) Zakona' after 'porezni obveznici' in čl. 18 st. 2, which begins "
        "'Porezni obveznici' with a capital. 85/22 čl. 2 deletes čl. 21 st. 1 tač. h) and renames i) h). 85/22 replaces čl. 19 "
        "st. 4 (the trezor's check that the excise was paid is dropped; only the printing price is checked), čl. 21 st. 2 and "
        "čl. 22 st. 1–3 and 7.",
        "Not ingested: the request forms ZI-DP, ZI-DZP, ZI-AL, ZI-KA (čl. 17 st. 3) and 74/14's form.",
        STATE_SCAN.format("50/09, 74/14 and 85/22 and no other act of this title"),
    ],
    "consolidated": False,
    "amendments": [
        {"act": "74/14", "file": "74-14.html", "url": SL + "LefpgSIXBVo="},
        {"act": "85/22", "file": "85-22.html", "url": SL + "6yQ0AWDJgtA="},
    ],
    "corrections": [("3) Izdavanje markica obavlja", "(3) Izdavanje markica obavlja",
                     "the source prints the paragraph number of čl. 19 st. 3 without its opening bracket, so the splitter "
                     "would read it as a point of st. 2; 85/22 čl. 1 counts the paragraph after it as st. (4)")],
}

REGISTRATION_ACT = {
    "jurisdiction": "state",
    "slug": "pravilnik-o-registraciji-i-upisu-u-jedinstveni-registar-obveznika-indirektnih-poreza",
    "title": "Pravilnik o registraciji i upisu u Jedinstveni registar obveznika indirektnih poreza",
    "gazette": "Službeni glasnik BiH 51/12, 68/16",
    "law": "Zakon o sistemu indirektnog oporezivanja u BiH čl. 14; Zakon o porezu na dodatu vrijednost čl. 44, 57–62; "
           "Zakon o postupku indirektnog oporezivanja",
    "url": SL + "2aEb0HD87is=",
    "start": "Na osnovu člana 14. Zakona o sistemu indirektnog oporezivanja u Bosni i Hercegovini (\"Službeni glasnik BiH\", br. "
             "44/03, 52/04 i 49/09)",
    "end": "Broj 02-02-39-2/12",
    "notes": [
        "Bylaw of the Governing Board of the Indirect Taxation Authority under Zakon o sistemu indirektnog oporezivanja u "
        "BiH čl. 14, Zakon o Upravi za indirektno oporezivanje čl. 15 st. 1 and 18 st. 2 and the VAT, excise and indirect "
        "taxation procedure laws (registration in the single register of indirect taxpayers), 5 June 2012 (Broj "
        "02-02-39-2/12); Službeni glasnik BiH 51/12 (3. 7. 2012). In force on the eighth day after publication; it ended the "
        "application of the rulebook of the same title of 28/07 and 54/10 (čl. 45).",
        "Text: the act page of Službeni glasnik BiH on sluzbenilist.ba (free HTML, the publisher's Latin text; it says the act "
        "'was not entered in Bosnian'). The Authority's PDF (uino.gov.ba, PROPISI/2_Porezi/1_PDV/2_Pravilnici/B/B-2-…) was not "
        "used. The Uputstvo za popunjavanje zahtjeva za registraciju, the form ZR1 and the model certificate printed after "
        "the signature are not ingested.",
        "Not an official consolidated text: 51/12 with the Pravilnik o izmjenama i dopunama (Službeni glasnik BiH 68/16, 13. 9. "
        "2016, Governing Board, 2 September 2016) applied by scripts/corpus/tax_bylaws.py (amend.py; MH-296, 77 edits), from "
        "its act page. Where the act page and the free PDF of issue 68/16 differ, the PDF was read: the new čl. 5 st. 4 is "
        "printed 'riješenje' in the PDF and 'iješenje' on the act page; 'riješenje' is kept (the check that inserted text is "
        "in the amending act skips that word). 68/16 čl. 23 (pending procedures finished under the new rules) and čl. 24 are "
        "the amending act's own provisions and are not part of the text.",
        "Readings: 68/16 čl. 2 deletes the full stop after 'oporezivanje' in čl. 2 and adds the definition of 'povezano lice' "
        "without other punctuation; it is put on a line of its own. 68/16 čl. 5 deletes 'želi dobrovoljno da' in čl. 12 st. 1 "
        "tač. b) alineje 1) and 3), which print the same words, and adds 'stav (1) i' after '57.' in both ('člana 57. stav (1) "
        "i stav (12)'). Its replacement of tač. d) alineje 4) to 7) (4)–6) deleted, a new 4), 7) renumbered 5) and extended) "
        "is one edit. 68/16 čl. 6 replaces čl. 13 tač. e) by words with no final punctuation; the semicolon that ended e) is "
        "kept. 68/16 čl. 8 adds the PIB/JIB clause after 'BiH' in čl. 15 st. 1 tač. f) alineja 2), before ', prethodnog "
        "vlasnika'. 68/16 čl. 17 deletes čl. 37, kept as '(brisano)' with its title. 68/16 čl. 19 adds '34,' after '33' and "
        "'36,' after '35.' in čl. 39 st. 1 ('čl. 33, 34, 35., 36, 38. i 40.'). 68/16 čl. 20 replaces 'lica koja' by 'obveznika "
        "koji' in čl. 41 st. 2, which prints 'lica koje obavlja'; read as that phrase ('obveznika koji obavlja'). 68/16 čl. 1 "
        "replaces 'Odsjek za pružanje usluga poreznim obveznicima' only in the provisions it names; čl. 34 st. 1 and čl. 39 st. "
        "3, which also printed it, are replaced by 68/16 čl. 15 and 19.",
        STATE_SCAN.format("51/12 and 68/16 and no other amending act of this title (54/10 amended the earlier rulebook of "
                          "28/07)"),
    ],
    "consolidated": False,
    # 68/16: its act page prints 'iješenje' in the new čl. 5 st. 4, where the gazette issue PDF prints 'riješenje';
    # the PDF's text layer in turn loses hyphens at line ends ('PDVu'), so the act page is the source checked against.
    "amendments": [{"act": "68/16", "file": "68-16.html", "url": SL + "SDILElzhtRA="}],
}

# MH-299: the identification rulebook stays the Tax Administration's consolidation, corrected by an edit list: its copy
# of 69/17 is a scan without a text layer, so there is no base text to rebuild from. The amending rulebooks the corrections
# are checked against (79/25 is listed by the API with no file).
ID_CHECKED = [
    {"act": act, "file": act.replace("/", "-") + ".pdf", "url": url} for act, url in [
        ("17/18", PUFBIH + "9905f-pravilnik-o-izmjenama-i-dopunama-pravilnika-o-dodjeljivanju-id-brojeva....pdf"),
        ("32/20", PUFBIH + "a36ee-izmjena-pravilnik-o-dodjeljivanju-id-brojeva-32-20.pdf"),
        ("89/22", PUFBIH + "6310b-pravilnik-o-izm-i-dop-pravilnika-o-dodjeljivanju-id-brojeva...-89-22.pdf"),
        ("36/24", PUFBIH + "7375b-pravilnik-o-izm-i-dop-pravilnika-o-por-registraciji-36-24.pdf"),
        ("27/25", PUFBIH + "4f9db-pravilnik-o-dopunama-pravilnika-o-dodjeljivanju-id-brojeva-registraciji-i-identifikaciji-i-"
                           "evidencijama-poreznih-obveznika-na-teritoriji-fbih.pdf"),
        ("19/26", "https://pufbih.ba/v1/public/upload/zakoni/19032026/19_03_2026_Pravilnik%20o%20izmjenama%20i%20dopunama%20"
                  "Pravilnika%20o%20dodjeljivanju%20id%20brojeva%2C%20registraciji%20i%20identifikaciji%20i%20evidencijama..%20"
                  "19-26.pdf"),
        ("35/26", "https://pufbih.ba/v1/public/upload/zakoni/15052026Pravilnik%20izm%20i%20dop%20Pravilnika%20o%20dodjeljivanju"
                  "%20ID%20brojeva%2035-26.pdf"),
    ]
]
# The Tax Administration's earlier consolidations, read for the comparison (Wayback Machine copies; MH-299).
ID_OLDER = [
    "https://web.archive.org/web/20180820181813id_/http://www.pufbih.ba:80/v1/public/upload/zakoni/677f8-pravilnik-o-"
    "dodjeljivanju-id-brojeva...precisceni.pdf",
    "https://web.archive.org/web/20220628181304id_/http://www.pufbih.ba/v1/public/upload/zakoni/5d870-pravilnik-o-"
    "dodjeljivanju-id-brojeva...precisceni-28.05_-002-.pdf",
    "https://web.archive.org/web/20240414055115id_/https://www.pufbih.ba/v1/public/upload/zakoni/5edfd-pravilnik-o-"
    "dodjeljivanju-id-brojeva...-89-22.pdf",
    "https://web.archive.org/web/20250515101332id_/https://www.pufbih.ba/v1/public/upload/zakoni/d573e-pravilnik-o-"
    "dodjeljivanju-id-brojeva-precisceni-novi-27-25.pdf",
]
FBIH_ID_ACT = fbih_act(
    "pravilnik-o-dodjeljivanju-identifikacionih-brojeva-registraciji-i-identifikaciji-i-evidencijama-poreznih-obveznika-na-"
    "teritoriji-federacije-bosne-i-hercegovine",
    "Pravilnik o dodjeljivanju identifikacionih brojeva, registraciji i identifikaciji i evidencijama poreznih obveznika na "
    "teritoriji Federacije Bosne i Hercegovine",
    "Službene novine Federacije BiH 69/17, 17/18, 32/20, 89/22, 36/24, 27/25, 79/25, 19/26, 35/26",
    "Zakon o Poreznoj upravi Federacije BiH čl. 95 st. 1",
    "https://pufbih.ba/v1/public/upload/zakoni/15052026PRAVILNIK%20O%20DODJELJIVANJU%20ID.pdf",
    "I. OSNOVNE ODREDBE", "Ministrica",
    [
        "Bylaw of the Federal Minister of Finance on taxpayer identification numbers, registration and the Tax "
        "Administration's registers, under Zakon o Poreznoj upravi Federacije BiH čl. 95 st. 1 (the enacting sentence as "
        "the scan of 69/17 prints it); Službene novine Federacije BiH 69/17 (13. 9. 2017). In force on the day after "
        "publication, applied from 1 October 2017 (čl. 46); it repealed the Pravilnik o dodjeljivanju identifikacionih "
        "brojeva i poreznoj registraciji poreznih obveznika na teritoriji Federacije Bosne i Hercegovine (čl. 45). The "
        "consolidation prints neither the enacting sentence nor the number and date under the signature, only 'Ministrica "
        "Jelka Milićević, s. r.' (left out).",
        "Version: the Tax Administration's consolidation of 15 May 2026, which lists 69/17 and eight amending rulebooks to "
        "'36/26' (35/26, see below). It stays the act's text, corrected by an edit list (below), and is not rebuilt: the "
        "Tax Administration's copy of 69/17 (d163c-…, source_urls) is a scan without a text layer, and no other copy of the "
        "base text as text was found (the Federal Ministry of Finance, fmf.gov.ba 'Propisi', posts only laws; gazette pages "
        "need a subscription).",
        "Compared (MH-299) with the Tax Administration's copies of the amending rulebooks (API entry of this rulebook, "
        "field 'dopune'; source_urls): 17/18 (listed under the misspelt title 'indentifikacionih'), 32/20, 89/22, 36/24, "
        "27/25, 19/26 and 35/26, all PDFs with a text layer. Every instruction of the seven acts was checked against the "
        "consolidation, also where a later act replaced the provision again. To see where the consolidation changed, the "
        "Tax Administration's earlier consolidations were read too (Wayback Machine copies of pufbih.ba, ID_OLDER in "
        "tax_bylaws.py): of 69/17 and 17/18 (2018), to 32/20 (2022), to 89/22 (2024) and to 27/25 (2025); each differs from "
        "the one before only where the amending act in between wrote, except that the 2022 text also applies 17/18 čl. 7 to "
        "the second 'ovjerena kopija' of čl. 14 st. 3 tač. a) (below). Every paragraph of the act was then checked: those an "
        "amending act wrote are word for word in that act; the others are word for word the 2018 consolidation, unchanged "
        "since. Where a reading needed the base text, the scan of 69/17 was read as page images (mupdf, 3x zoom): čl. 6 "
        "st. 2, 13 st. 7, 14 st. 3, 15 st. 3, 18 st. 3, 27 st. 3, 31 st. 2, 40 st. 2, 41 st. 3; its thirteen pages of text were "
        "also read once at page resolution against the provisions no amending act wrote, which agree word for word apart "
        "from the capital 'Ovog' corrected below, spaces in form numbers ('POR - 500' / 'POR-500'), dashes and quotation "
        "marks (single-letter slips may have been missed at that resolution).",
        "Corrections (MH-299; edits in scripts/corpus/amendments/fbih-pravilnik-o-dodjeljivanju-identifikacionih-brojeva-"
        "…json): čl. 22 st. 1 opens '1)' where 17/18 čl. 11 prints '(1)'; čl. 16 st. 8 'izdatiuvjerenje' (89/22 čl. 5: "
        "'izdati' + 'uvjerenje'); čl. 13b st. 5 tač. b) lacks the full stop of 19/26 čl. 2; čl. 19 st. 7 '(SM-SPR I "
        "SM-SPS)' where 19/26 čl. 4 prints 'i'; čl. 19 st. 6 ends with one full stop where 19/26 čl. 4 prints two "
        "('prava..', kept as printed); čl. 27 st. 3 tač. a) keeps the second '(ovjerena kopija)' (after 'brisanje') that "
        "17/18 čl. 15 replaces (reading below); čl. 30 st. 2 tač. c) ends with a comma, but 19/26 čl. 6 only adds tač. d) "
        "after it, so it keeps the full stop of 69/17 (as MH-295 kept such full stops); čl. 31 st. 2 reads '\"Službene "
        "novine Federacije BIH\" broj 81/15 i 75/21' and 'dodjeljeni', where 69/17 prints '\"Službene novine Federacije "
        "BiH\", broj 81/15' and 'dodijeljeni' and 89/22 čl. 10 replaces 'broj: 81/15)' by 'br. 81/15 i 75/21)' (the colon "
        "is not in 69/17; the words are replaced); čl. 13 st. 7, 15 st. 3 and 40 st. 2 print 'člana 7. Ovog pravilnika' "
        "('člana 9. Ovog') with a capital in 69/17, which the consolidation lowercases (st. 7 and st. 3 otherwise as 89/22 "
        "wrote them). The consolidation's PDF also breaks seven paragraphs inside a sentence (čl. 3 st. 9, 5 st. 2, 12 st. 9, "
        "13a st. 2, 13b st. 7, 19 st. 1, 23 st. 1), which the earlier corpus text kept as lines of the paragraph; joined as "
        "69/17 and the amending acts print them (continuations).",
        "79/25 (Pravilnik o izmjenama i dopunama, Službene novine FBiH 79/25): no copy found. The Tax Administration's API "
        "lists it with no file (the field holds the title), the Wayback Machine has no pufbih.ba file of it, and the "
        "Federal Ministry of Finance posts no rulebook. What the consolidation attributes to it is the difference between "
        "the 2025 and 2026 consolidations that 19/26 and 35/26 do not explain, and rests on the consolidation alone: čl. 2 "
        "tač. p) and r) (SM-SPR, SM-SPS), čl. 4 st. (3), the words 'stav (1)' and 'i stava (3)' in čl. 5 st. (2), čl. 15a, "
        "čl. 22 st. (5) and (6) (the former st. (5) now st. (7)), the deletion of čl. 23a, and čl. 23b st. (3). 19/26 names "
        "79/25 among the earlier acts and replaces čl. 19, which 79/25 may also have changed. Kept as the consolidation "
        "prints them: 'SM-SPS)\"' with a stray quotation mark in čl. 2 tač. r), 'pravog lica' (čl. 22 st. 5), 'Deponovaje' "
        "(st. 5), 'novoosonovana' (čl. 23b st. 3), 'orginal', 'registacionog', 'dodjeliti' (čl. 15a).",
        "Readings (MH-299): 17/18 čl. 7 and 15 replace the words 'ovjerena kopija' in čl. 14 st. 3 tač. a) and čl. 27 st. 3 "
        "tač. a), each of which prints them twice in 69/17; both are replaced in both points (the Tax Administration did so "
        "in čl. 14 from 2022 on, but in čl. 27 only the first). 17/18 čl. 1 quotes the words after which it adds the PI-508 "
        "form as '(Obrazac EB -507),' and its new words end with a comma; 69/17 ends čl. 1 st. 2 with '(Obrazac EB - 507).', "
        "so the full stop is deleted, the words added and the paragraph closed with a full stop, as the consolidation does. "
        "čl. 4 had one unnumbered paragraph in 69/17; since 36/24 čl. 2 adds st. (2), the consolidation numbers the first "
        "'(1)' (kept). 69/17 prints čl. 41 st. 3 as '3)'; the consolidation's '(3)' is kept (the paragraph 17/18 čl. 18 and "
        "89/22 čl. 11 address as 'stav (3)'). 36/24 čl. 8 says 'Dosadašnji st. (3) do (5) postaje st. (4) od (6)' (čl. 34); "
        "renumbered so. 35/26 prints its own heading as 'broj: 36/26' (see below).",
        "Kept as printed: čl. 6 st. 2 'PJIB i i FJIB' (findings/lint.json LINT-00033), as the scan of 69/17 prints it; čl. 13 "
        "st. 3 and 18 st. 3 'pravno lili fizičko lice', as 69/17 and 36/24 print it; čl. 23b st. 6 '3 radna dan' (36/24).",
        "The forms (POR-500 to POR-505, EB-506, EB-507, PI-508 and the others named in čl. 1 st. 2) are not ingested, nor the "
        "amending acts' own final articles on entry into force.",
        "The last amending rulebook is in issue 35/26 (13. 5. 2026, 'Pravilnik o izmjeni i dopuni …') by the act list of that "
        "issue; the Tax Administration's consolidation, its API and its copy of the act itself ('broj: 36/26' under the "
        "title) say 36/26, while the API's file name reads '35-26'. The gazette number of the act list is used.",
        FBIH_SCAN.format("69/17 and exactly the eight amending rulebooks 17/18, 32/20, 89/22, 36/24, 27/25, 79/25, 19/26 and 35/26"),
    ],
    [PUFBIH + "d163c-pravilnik-o-dodjeli-id-broja-novi.pdf"] + ID_OLDER,
    source=("Text: the Tax Administration of FBiH's unofficial consolidated text ('neslužbena prečišćena verzija'), PDF "
            "with a text layer, listed by its API (" + PUFBIH_API + ", entry 'pravilnici', field 'main'), corrected by "
            "scripts/corpus/tax_bylaws.py after a comparison with the amending rulebooks (MH-299, below). Gazette pages of "
            "Službene novine FBiH need a subscription. Footnotes of the PDF (which amending act changed a provision) are "
            "dropped by pdf_text.py."),
    amendments=ID_CHECKED,
    replace_lines=[
        ("Član 23a. se briše", "Član 23a.\n(brisano)",
         "the consolidation prints the heading with the words 'se briše' and no text; recorded as a deleted article"),
        ("Član 23c. se briše", "Član 23c.\n(brisano)",
         "the consolidation prints the heading with the words 'se briše' and no text; recorded as a deleted article"),
        ("VI. REGISTRI I EVIDENCIJE A. Registri Porezne uprave", "VI. REGISTRI I EVIDENCIJE\nA. Registri Porezne uprave",
         "the chapter title and the lettered sub-title are drawn on one line"),
    ],
    joins=["(2) Sastavni dio ovog pravilnika su obrasci: Prijava za registraciju pravnih lica",
           "(1) Dodjeljivanje identifikacionog broja poreznim obveznicima organima uprave"],
    continuations=[
        r"^Činjenica da su radovi vršeni od različitih lica",
        r"^PJIB\)\.$",
        r"^Ukoliko se po prijemu prijave za registraciju utvrdi da postoje nedostaci",
        r"^\(5\) ovog pravilnika, podnose poreznim administracijama",
        r"^Zakona\.$",
        r"^\(PJIB\):$",
        r"^Prijava podataka vrši se putem Obrasca POR-504\.$",
    ],
)
UREDBA_ACT = fbih_act(
    "uredba-o-naknadama-koje-nemaju-karakter-place",
    "Uredba o naknadama koje nemaju karakter plaće",
    "Službene novine Federacije BiH 29/25, 48/25",
    "not stated in the source (it prints no enacting sentence)",
    PUFBIH + "7e91a-uredba-o-naknadama-koje-nemaju-karakter-place-29-25.pdf",
    "Član 1.", "V. broj 686/2025",
    [
        "Decree of the Government of FBiH on allowances that are not salary (transport, separate life and lodging, severe "
        "disability or illness, overtime, night and holiday work) of civil servants and employees of federal administrative "
        "bodies, 16 April 2025 (V. broj 686/2025); Službene novine Federacije BiH 29/25, published 18. 4. 2025, in force the "
        "next day (čl. 9; dates from the Tax Administration's footnote). It repealed the Uredba o naknadama i drugim "
        "materijalnim pravima koja nemaju karakter plaće (63/10, 22/11, 66/11, 51/12, 99/22, 15/23, 68/23; čl. 8).",
        "Not an official consolidated text: 29/25 with the Uredba o dopuni (48/25, V. broj 1045/2025, 25 June 2025, published "
        "27. 6. 2025) applied by scripts/corpus/tax_bylaws.py (amend.py; MH-296), from the Tax Administration's copy. 48/25 čl. 1 "
        "adds words after 'bolesti' 'in the seventh line' of čl. 4 st. 2 and deletes the comma there: the only 'bolesti' of "
        "that paragraph followed by a comma ('druge teške bolesti, kao i'). Compared with the Tax Administration's "
        "consolidation (ed6f7-…-48-25.pdf): the same words, apart from its footnotes and line breaks.",
        "Kept as printed: čl. 2 st. 5 has a second, unnumbered paragraph ('Zloupotreba korištenja naknade …'), kept as a "
        "second line of st. 5.",
        FBIH_SCAN.format("29/25 and 48/25 and no other act of this title after 29/25 (99/22, 15/23 and 68/23 amended "
                     "the earlier Uredba of 63/10, which shares the short title 'Uredba o naknadama koje nemaju karakter plaće')"),
    ],
    [],
    source=("Base text: the Tax Administration of FBiH's copy of 29/25 (PDF with a text layer, listed by its API, " + PUFBIH_API +
        ", entry 'uredbe'). It begins with the title and gazette number and prints no enacting sentence, so the law the decree "
        "implements is not stated in the text read. Not the gazette page (gazette pages of Službene novine FBiH need a "
        "subscription); the Government's register of uredbe for 2025 (fbihvlada.gov.ba) lists the title with no text."),
    consolidated=False,
    amendments=[{"act": "48/25", "file": "48-25.pdf",
                 "url": PUFBIH + "3f74a-uredba-o-dopuni-uredbe-o-naknadama-koje-nemaju-karakter-place-48-25.pdf"}],
)


# MH-297: the profit tax rulebook stays the Tax Administration's consolidation, corrected by an edit list, since its 88/16
# is posted only in the Croatian edition (a rebuild would mix editions); the acts the corrections are checked against.
PROFIT_CHECKED = [
    {"act": act, "file": act.replace("/", "-") + ".pdf", "url": url} for act, url in [
        ("88/16", PUFBIH + "cbc44-pravilnik-o-primjeni-zakona-o-porezu-na-dobit.pdf"),
        ("94/19", PUFBIH + "919e8-izmjena-94-19.pdf"),
        ("87/20", PUFBIH + "374b4-pravilnik-dobit.pdf"),
        ("36/24", "https://pufbih.ba/v1/public/upload/zakoni/69fe8-pravilnik-o-izmjenama-i-dopunama-pravilnika-o-primjeni-"
                  "zakona-o-porezu-na-dobit-36-24.pdf"),
        ("75/25", "https://ik.imagekit.io/9qcwbg8wl/Pravilnik_o_primjeni_Zakona_o_porezu_na_dobit_75-25_izm_7DoerJAmu.pdf"),
    ]
]
PROFIT_OTHERS = [   # the other amending rulebooks, read for the comparison (11/17 is a scan without a text layer)
    PUFBIH + "e80b5-izmjena-pravilnika-dobit-11-17.pdf",
    PUFBIH + "71c74-izmjena-dobit-96-17.pdf",
    PUFBIH + "e08e5-izmjena-33-22.pdf",
    PUFBIH + "9976a-pravilnik-o-izmjeni-pravilnika-o-primjeni-zakona-o-porezu-na-dobit-84-24.pdf",
    PUFBIH + "00583-pravilnik-o-izmjenama-i-dopunama-pravilnika-zakona-o-porezu-na-dobit-101-24_.pdf",
    PUFBIH + "115dc-3840c-pravilnik-o-izmjeni-pravilnika-o-primjeni-zakona-o-porezu-na-dobit-43-25.pdf",
    "https://pufbih.ba/v1/public/upload/zakoni/03062026izmjena%20Pravilnik%20o%20izmjeni%20i%20dopuni%20pravilnika%20o%20"
    "primjeni%20zakona%20o%20porezu%20na%20dobit%20%20%2039-26.pdf",
]
PROFIT_ACT = fbih_act(
    "pravilnik-o-primjeni-zakona-o-porezu-na-dobit",
    "Pravilnik o primjeni Zakona o porezu na dobit",
    "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    "Zakon o porezu na dobit (FBiH) čl. 60 st. 1",
    "https://pufbih.ba/v1/public/upload/zakoni/03062026%20Pravilnik%20o%20primjeni%20Zakona%20o%20porezu%20na%20"
    "dobit%2039-26.pdf",
    "I. OSNOVNE ODREDBE", "Broj 05-02-6359/16",
    [
        "Bylaw of the Federal Minister of Finance under Zakon o porezu na dobit (FBiH) čl. 60 st. 1 (the enacting "
        "sentence of 88/16 as posted by the Tax Administration), October 2016 (Broj 05-02-6359/16); in force on the "
        "eighth day after publication (čl. 126).",
        "Version: the Tax Administration's consolidation dated 3 June 2026, which lists 88/16 and eleven amending "
        "rulebooks to 39/26.",
        "Forms printed after čl. 126 are not ingested, nor the amending acts' changes to them (11/17 čl. 1, 84/24 čl. 1, "
        "75/25 čl. 1 and 39/26 čl. 1 replace forms named in čl. 1 st. 2 and change no words of the text), nor the "
        "amending acts' own final articles on entry into force.",
        "Compared (MH-297) provision by provision with the Tax Administration's copies of 88/16 and of the eleven "
        "amending rulebooks (API entry 'Z2 - Porez na dobit', 'pravilnici', fields 'prociscena' and 'dopune'; source_urls). "
        "Its 88/16 ('Bosnian' and 'Croatian' files, the same PDF) is the **Croatian edition** ('Na temelju', 'osobe', "
        "'gospodarska društva', 'člankom', 'obveza'), while the consolidation and every amending act are in the Bosnian "
        "edition; outside the amended provisions the two texts agree word for word once the words the two editions "
        "print differently are set aside (osnovi/osnovu, člankom/članom, obveza/obaveza, izravno/direktno, "
        "gospodarska/privredna, gospodarstvenik/privrednik, bilanca/bilans, iznimkom/izuzetkom, izvješće/izvještaj and "
        "the like; the Bosnian edition keeps 'osoba', 'razdoblje', 'ovoga'), except čl. 26 (below). The Bosnian 88/16 "
        "was not found (the Tax Administration's older file names, Wayback CDX of pufbih.ba, lead to the same PDF; the "
        "gazette needs a subscription; the Federal Ministry of Finance posts no rulebook), so the Bosnian wording of "
        "the provisions no amending act wrote is the consolidation's, checked only against the Croatian edition. That "
        "is also why the act stays the consolidation, corrected by an edit list, and is not rebuilt from 88/16: a "
        "rebuild would put Bosnian amendments into a Croatian base. The API links 96/17 to the file of 11/17; the Tax "
        "Administration's own copy of 96/17 (71c74-izmjena-dobit-96-17.pdf, the same file under two other names, found "
        "through the Wayback CDX and still served) was read. 11/17 is a scan without a text layer; its four pages of "
        "text were read as page images, and the provisions it wrote (čl. 1 st. 2, 38, 89 st. 2 tač. a), 92 st. 2 tač. a), "
        "107 st. 3 tač. 9), 110, 118 st. 4) compared by eye. The amending acts' instructions were each checked against "
        "the consolidation, also where a later act replaced the provision again.",
        "Corrections (MH-297; edits in scripts/corpus/amendments/fbih-pravilnik-o-primjeni-zakona-o-porezu-na-dobit.json): "
        "the consolidation is wrong in eight places, each checked on its page image (so they are not text-layer "
        "errors): čl. 4 tač. j) ends with the closing quotation mark of 75/25 čl. 2; čl. 26 prints st. 9 as '9)' at the "
        "end of st. 8 (88/16 prints '(9)'; split off); čl. 47 st. 5 reads 'Zakona o provrednim društvima' with curly "
        "quotation marks (94/19 čl. 3: 'privrednim'); čl. 89 st. 2 tač. a) ends with a full stop 11/17 čl. 3 does not "
        "print; čl. 105 st. 2 tač. d) lacks the full stop of 87/20 čl. 8; čl. 107 st. 3 tač. 9) ends 'C2..' (11/17 čl. 5: "
        "'C2.'); čl. 110 st. 3 and 4 read 'OP-820' where 11/17 čl. 6 prints 'OP 820'; čl. 114 prints st. 4 as '4)' at the "
        "end of st. 3 (36/24 čl. 11 prints '(4)'; split off). The corrections from 11/17 are checked by eye (no text "
        "layer); the others against the text of 88/16, 94/19, 87/20, 36/24 and 75/25.",
        "Readings (MH-297), kept as the consolidation prints them: 11/17 čl. 4 replaces čl. 92 st. 2 tač. a) (the "
        "investment data with its points 1) to 5)) by the balance sheet data, so tač. a) and b) now both name 'podatke "
        "iz bilansa stanja' (b) as 88/16 prints it, with 'Bilansstanja'); in čl. 89 the same change was made to tač. "
        "a), which there held the balance sheet data, so 11/17 probably meant tač. b) of čl. 92, but it says a). 33/22 "
        "čl. 2 and 3 print čl. 41 st. 7 as '7)' and čl. 42 st. 2 as '2)', so those paragraphs stay inside st. 6 and st. 1 "
        "as printed. 36/24 čl. 5 ends čl. 108 st. 5 with 'kvalificirane elektronske.' (no 'potvrde') and čl. 15 names "
        "'Obrazac PE-807' in čl. 118 st. 6 (a form of čl. 117); kept. 75/25 čl. 6 adds 'ili na daljinu' after "
        "'elektronskim putem' in čl. 62 st. 3, which prints 'elektroničkim putem'; added there. 75/25 čl. 7 adds st. (2) "
        "to čl. 95, whose text 88/16 does not number; the consolidation labels it '(1)'. 101/24 and 43/25 change the "
        "date '1.1.2025.' in eleven paragraphs where 36/24 wrote '01.01.2025.'; the date is changed (now '1.1.2026.'). "
        "87/20 čl. 11 and 12 replace words in čl. 108 st. 1 and 109 st. 1 by 'Poreznoj upravi elektronskim putem.' and "
        "36/24 čl. 5 and 6 delete 'elektronskim putem.' again; the sentences end with the full stop they had. 96/17 "
        "deletes čl. 121 st. 2; st. 1 keeps its number. The last line of čl. 94 st. 4 and of čl. 110 st. 7 in 36/24 "
        "('elektronske potvrde.\"'), each at the foot of a column, is in the PDF's text layer; until MH-311 pdf_text.py "
        "dropped it as a running footer (MH-297 took it for text the text layer lacks, and also named čl. 108 st. 5, "
        "which ends 'kvalificirane elektronske.' as noted above). The consolidation has it.",
        "Not compared word for word: the consolidation's line breaks inside paragraphs, and spaces around hyphens in "
        "form numbers ('PP- 803', 'PG- 809'). Kept: čl. 107 st. 3 tač. 8) ends with a full stop the Croatian 88/16 does "
        "not print (the Bosnian edition may print it).",
        FBIH_TOC.format("exactly these eleven amending rulebooks and nothing later (36/24 is listed under the "
                        "Government of FBiH as issuing body)"),
    ],
    PROFIT_OTHERS,
    source=("Text: the Tax Administration of FBiH's unofficial consolidated text ('neslužbena prečišćena verzija'), PDF "
            "with a text layer, listed by its API (" + PUFBIH_API + ", entry 'Z2 - Porez na dobit', 'pravilnici', field "
            "'main'), corrected by scripts/corpus/tax_bylaws.py after a comparison with the original and amending "
            "rulebooks (MH-297, below). Gazette pages of Službene novine FBiH need a subscription. Footnotes of the PDF "
            "(which amending act changed a provision) are dropped by pdf_text.py."),
    amendments=PROFIT_CHECKED,
    corrections=[("Ukupna aktiva oznake AOP", "Ukupna aktiva oznake AOP 067",
                  "čl. 92 st. 2 tač. b): the number stands alone at the top of a column, and pdf_text.py drops it as a "
                  "page number")],
    parts=[("čl. 72", "čl. 75", "II. UTVRĐIVANJE POREZNE OSNOVICE / I. Statusne promjene",
            "the sub-title 'I. Statusne promjene' follows 'H. Porezno konsolidiranje' in chapter II; the splitter reads "
            "the letter I as the Roman numeral of a chapter")],
    continuations=[
        r"^Zakona\b",   # after 'člana 6.' / 'člana 11.' at a line end
        r"^Izjava o obračunatom porezu na isplaćene dividende",
        r"^CD, USB, DVD i drugi prenosivi uređaji\)",
        r"^b\) ovoga člana\.$",
        r"^Izvještaja o novčanim tokovima sačinjenog",
        r"^\(4\) Zakona, ili izvrši isplatu dividende",
        r"^\(2\) i \(4\) Zakona, gubi pravo na porezni poticaj",
        r"^- Obrazac PP-801 se sastoji",
        r"^- dobit poslovne godine, porezna osnovica",
        r"^– u zavisnosti od predznaka \(\+/-\) utvrđenog iznosa, na poziciji rednog broja 1\.",
        r"^Kapitalni (dobici|gubici) iz bilansa stanja - ",
        r"^ILI POREZNI GUBITAK (PRIJE|POSLIJE) TRANSFERNIH$",
        r"^CIJENA - ",
        r"^Oporeziva dobit (prije transfernih cijena - iznos|– iznos)",
        r"^- saglasno odgovarajućim odredbama Zakona i Pravilnika iz člana 46\.",
        r"^Uklanjanje dvostrukog oporezivanja ukoliko je iskazana",
        r"^72\. Oporeziva dobit\.$",
        r"^114\. i 115\. ovoga Pravilnika",
        r"^38\. stav \(2\) Zakona i usluge",
    ],
)


# MH-298: the forced-collection rulebook stays the Tax Administration's consolidation, corrected by an edit list: its
# copies of 50/02 and 54/03 are the Croatian edition ('Članak', 'prisilne', 'obveza'), so a rebuild would mix editions.
FBIH_SCAN_2016 = ("Amendments: the act lists of Službene novine FBiH 2016–2026 on sluzbenilist.ba (gazette_toc.py, MH-298, "
                  "read 2026-12-15; 1,123 issues; 5 issues list no act and were not checked: 2018/090, 2019/059 and 061, "
                  "2022/004 and 005) show {}.")
COLLECTION_CHECKED = [
    {"act": act, "file": act.replace("/", "-") + ".pdf", "url": PUFBIH + name} for act, name in [
        ("50/02", "3f33d-pravilnik-o-procedurama-prisilne-naplate-50_02.pdf"),
        ("54/03", "1e0d3-pravilnik-o-izmjeni-prav-procedure-prin-naplate.pdf"),
        ("31/11", "3d230-pravilnik-o-dopuni-pravilnika-31_11-bs.pdf"),
        ("38/16", "6ed01-pravilnik-o-izmjenama-i-dopuni-pravilnika-o-procedurama-prinudne-naplate-poreznih-obveza-38-16.pdf"),
        ("69/17", "826b5-prisilna_izmjena.pdf"),
        ("18/21", "575a4-pravilnik-o-izmjenama-i-dopunama-pravilnika-o-procedurama-prinudne-naplate.pdf"),
        ("30/24", "a6919-pravilnik-o-izm-i-dop-pravilnka-o-procedurama-prinudne-nap-30-24.pdf"),
        ("27/25", "82cca-pravilnik-o-izmjenama-i-dopunama-pravilnika-o-procedurama-prinudne-naplate-poreznih-obaveza-27-25.pdf"),
    ]
]
COLLECTION_ACT = fbih_act(
    "pravilnik-o-procedurama-prinudne-naplate-poreznih-obaveza",
    "Pravilnik o procedurama prinudne naplate poreznih obaveza",
    "Službene novine Federacije BiH 50/02, 54/03, 31/11, 38/16, 69/17, 18/21, 30/24, 27/25",
    "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine čl. 95, with čl. 43 st. 1",
    PUFBIH + "5c793-pravilnik-o-procedurama-prinudne-naplate-preciscen-27.pdf",
    "I - OPŠTE ODREDBE", "Broj 05-02-9413/02",
    [
        "Bylaw of the Federal Minister of Finance on the procedures of enforced collection of tax debts (Zakon o Poreznoj "
        "upravi Federacije BiH čl. 95, with čl. 43 st. 1, 44 st. 2, 49 st. 2, 52 st. 7, 54–57 and 62 by the enacting "
        "sentence of 50/02), 9 October 2002 (Broj 05-02-9413/02); Službene novine Federacije BiH 50/02. In force on the "
        "eighth day after publication (čl. 93). The consolidation prints neither the enacting sentence nor the signature.",
        "Compared (MH-298) with the Tax Administration's copies of 50/02 and of the seven amending rulebooks (same API "
        "entry, 'Z1 - Zakon o Poreznoj upravi Federacije BiH', 'pravilnici', fields 'prociscena' and 'dopune'; all with a "
        "text layer; source_urls). Its 50/02 and 54/03 are the **Croatian edition** ('Članak', 'prisilne naplate', "
        "'obveza', 'osoba', 'sukladno'), the later acts Bosnian, and the consolidation is Bosnian throughout; so the act "
        "stays the consolidation, corrected where the comparison shows it wrong, and is not rebuilt (a rebuild would put "
        "Bosnian amendments into a Croatian base). Article by article, outside the amended provisions the consolidation "
        "says what 50/02 says once edition wording is set aside (prinudne/prisilne, obaveza/obveza, lice/osoba, u skladu "
        "sa/sukladno, period/razdoblje, stav/stavak, ratama/obrocima, …). Differences that may be edition wording or "
        "slips of the consolidation, kept as the consolidation prints them since no Bosnian copy of 50/02 was found: čl. 1 "
        "'plaćanja u ratama' (50/02 'plaćanja duga u obrocima'); čl. 28 st. 1 tač. 5) '(patenti, licence i sl.)' (50/02 "
        "'(prava, licence i sl.)'); čl. 42 st. 3 'obuhvataju' (50/02 'obuhvata'); čl. 82 st. 3 tač. 3) ends with ';' "
        "(50/02 '.'); a few commas.",
        "The amended provisions agree with the amending acts (31/11, 38/16, 69/17, 18/21, 30/24 and 27/25 compared word "
        "by word; 54/03, Croatian, compared by content: čl. 18 st. 2, čl. 47 st. 1–3, čl. 50, čl. 51 st. 2 and 3, čl. 52, "
        "čl. 53 st. 1 and 2), except where the edit list corrects them (below). 54/03 čl. 4 replaced čl. 49, which 30/24 "
        "replaced again; 54/03 čl. 3 inserted a st. 2 into čl. 48, which 30/24 replaced as a whole.",
        "Corrections (edit list scripts/corpus/amendments/fbih-pravilnik-o-procedurama-prinudne-naplate-poreznih-obaveza"
        ".json): čl. 4 ends '(u daljem tekstu: glavni dužni' in the consolidation (the PDF itself cuts the word); "
        "'glavni dužnik).' as 50/02 prints it. čl. 48: the consolidation prints the article 30/24 čl. 3 wrote without "
        "its paragraph numbers (1)–(7); replaced by 30/24's text. Full stops the amending acts print and the "
        "consolidation drops or turns into a semicolon: čl. 17 st. 3 (69/17), čl. 38 st. 3 tač. 2) (30/24), čl. 53 st. 1 "
        "(54/03), čl. 64 st. 6 tač. 5) (18/21). čl. 52 st. 5 tač. 2. (38/16 čl. 3) is printed '2. 2. rate … Zakona;'; "
        "38/16 prints '2. rate se izmiruju u skladu sa članom 39. Zakona' with no semicolon (kept so). Paragraphs the "
        "consolidation breaks in two are joined, each checked against the act that wrote it: čl. 49 st. 4 (30/24), čl. 65 "
        "st. 5 (50/02) and st. 6 (18/21), čl. 67 st. 5 tač. 2) and čl. 74 st. 1 tač. 1) (50/02).",
        "Readings: the act does not number the paragraphs of the articles 50/02 wrote; each paragraph of the consolidation "
        "is one entry (line_paragraphs), as the amending acts count them (18/21 names čl. 64 st. (6) tačka 5), čl. 65 st. "
        "(4) and (6), čl. 69 st. (9); 69/17 čl. 17 st. (3)). Articles written by amending acts print numbered paragraphs "
        "(čl. 17 st. (3) only, čl. 48, 49, 76–78, 83–86). 69/17 writes 'prisline naplate' in čl. 17 st. 3, kept. 54/03 and "
        "the consolidation print 'l,000.000,00 KM' with a letter l in čl. 47 st. 2, kept. Sub-items 'i)' to 'v)' (čl. 20, "
        "55, 74) are lines of the paragraph they belong to; čl. 55 st. 1 prints 'iii)' inside the line of 'ii)', as 50/02 "
        "does. čl. 36 st. 5 prints the content of the order as one line, its indents ('alineje') separated by semicolons, "
        "as 50/02 does.",
        "The form of the decision on collection from bank accounts (čl. 35 st. 6, 'u prilogu ovog pravilnika') is not "
        "ingested.",
        FBIH_SCAN_2016.format("the amending rulebooks 38/16, 69/17 (dopuna), 18/21, 30/24 and 27/25 and no other act of "
                              "this title; 50/02, 54/03 and 31/11 predate the lists read"),
    ],
    [],
    source=("Text: the Tax Administration of FBiH's unofficial consolidated text ('neslužbena prečišćena verzija', "
            "Bosnian), PDF with a text layer, listed by its API (" + PUFBIH_API + ", entry 'Z1 - Zakon o Poreznoj upravi "
            "Federacije BiH', 'pravilnici', field 'main'), corrected by scripts/corpus/tax_bylaws.py after a comparison "
            "with the original and amending rulebooks (MH-298, below). Gazette pages of Službene novine FBiH need a "
            "subscription. Footnotes of the PDF (when the last two amending acts were published) are dropped."),
    amendments=COLLECTION_CHECKED,
    layout={"line_paragraphs": True},
    roman_items=True,
    move=[("Član 3.", "I - OPŠTE ODREDBE", "Član 5.",
           "the consolidation draws čl. 3 and 4 at the top of its first page, before the chapter title and čl. 1 and 2"),
          ("Garancija se vraća ili razdužuje", "IX - ŽALBE", "X - ZAVRŠNE RADNJE",
           "the consolidation prints this sentence as the last paragraph of čl. 89, before the title of chapter IX; 50/02 "
           "prints it as the last paragraph of čl. 90 ('… rješenje se odmah izvršava.Garancija se vraća ili razdužuje …', "
           "then 'X - ZAVRŠNE RADNJE'), and no amending act touched čl. 89 or 90")],
    corrections=[("2. 2. rate se izmiruju", "2. rate se izmiruju",
                  "čl. 52 st. 5: the consolidation prints the number of the point 38/16 čl. 3 inserted twice"),
                 ("u ovom članu,sa poreznim", "u ovom članu, sa poreznim", "a missing space; 31/11 prints 'članu, sa'"),
                 ("stu pa na snagu", "stupa na snagu", "a space inside a word, as 31/11 prints it"),
                 ("za pe riod do okončanja", "za period do okončanja", "a space inside a word, as 31/11 prints it")],
    parts=[(first, last, "II - POSTUPAK PODUZIMANJA MJERA PRINUDNE NAPLATE DUGA I USLOVI ZA NJIHOVU PRIMJENU / " + sub,
            "a numbered sub-title of chapter II; the splitter reads it as a chapter of its own")
           for first, last, sub in [("čl. 17", "čl. 25", "II - 1 POKRETANJE POSTUPKA PRINUDNE NAPLATE"),
                                    ("čl. 26", "čl. 46", "II - 2 PLJENIDBA IMOVINE")]]
          + [(first, last, "IV - SKLADIŠTENJE I PRODAJA ZAPLIJENJENE IMOVINE / IV - 1 PRODAJA ZAPLIJENJENE IMOVINE" + sub,
              "a sub-title of chapter IV and its unnumbered sub-titles in capitals; the splitter reads each as a chapter")
             for first, last, sub in [("čl. 62", "čl. 62", ""), ("čl. 63", "čl. 67", " / AUKCIJA"),
                                      ("čl. 68", "čl. 70", " / DIREKTNA PRODAJA"), ("čl. 71", "čl. 71", " / PRODAJA NA LICITACIJI"),
                                      ("čl. 72", "čl. 73", " / POSTUPAK NAKON PRODAJE"), ("čl. 74", "čl. 75", " / TROŠKOVI ZAPLJENE")]]
          + [("čl. 83", "čl. 86", "VII - KRITERIJI ZA ODREĐIVANJE DA LI DALJNJA NASTOJANJA NAPLATE POREZNE OBAVEZE IMAJU ILI "
              "NEMAJU SMISLA / VII - 1 NELIKVIDNOST DUŽNIKA", "a numbered sub-title of chapter VII")],
    replace_lines=[
        ("4) prerađene proizvode, sirovine i uplaćuje na propisani račun dužnih", "4) prerađene proizvode, sirovine i",
         "čl. 42 st. 3 tač. 4) and the end of a sentence of čl. 44 are drawn on the same two lines (two columns); "
         "50/02 prints 'sirovine i poluproizvode;' and 'isti uplaćuje na propisani račun dužnih prihoda.'"),
        ("poluproizvode; prihoda.", "poluproizvode;", "the same two lines"),
        ("Prihodi i dužnikov prihod od zakupnine plijene se dostavljanjem naloga za zapljenu dužniku i isplatiocu "
         "primanja. Isplatilac primanja zadržava novac i isti",
         "Prihodi i dužnikov prihod od zakupnine plijene se dostavljanjem naloga za zapljenu dužniku i isplatiocu "
         "primanja. Isplatilac primanja zadržava novac i isti uplaćuje na propisani račun dužnih prihoda.",
         "the end of the sentence, drawn in čl. 42 (above)"),
        ("III - ODGO\\ENO PLAĆANJE I", "III - ODGOĐENO PLAĆANJE I",
         "'\\' for 'Đ', a character of the old YU font"),
    ],
    joins=["Služba za prinudnu naplatu (u daljem tekstu:",
           "Plaćanje poreznih obaveza primarno se vrši putem banke",
           "Postupak prinudne naplate obustavlja se i u slučaju kada je osigurano",
           "Stopa zatezne kamate propisana je Zakonom",
           "(4) Garancija banke se dostavlja Poreznoj upravi",
           "Kupac imovine u roku od pet dana uplaćuje razliku",
           "Depoziti se mogu uplatiti u gotovom novcu do 5.000 KM",
           "5) Pravnu obavezu da se položi depozit",
           "2) traži od kupaca na aukciji da izvrše plaćanje",
           "1) Naknada za pomoć od strane firmi"],
    continuations=[r"^Zakona\b"],
)


OPINIONS_ACT = fbih_act(
    "pravilnik-o-misljenjima-porezne-uprave",
    "Pravilnik o mišljenjima Porezne uprave",
    "Službene novine Federacije BiH 32/24, 67/24",
    "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine čl. 7 (not stated in the source, which prints no enacting "
    "sentence)",
    PUFBIH + "9850f-pravilnik-o-misljenjima-porezne-uprave.pdf",
    "I. OPĆE ODREDBE", "Broj 05-02-02- 536/24-1",
    [
        "Bylaw of the Federal Minister of Finance on the Tax Administration's opinions (advance, general and specific "
        "tax opinions, answers to questions; čl. 2 names the EU directive it is aligned with), April 2024 (Broj 05-02-02-536/24-1); in force on the day after publication, applied from 1 June 2024 (čl. 36). It "
        "repealed the Pravilnik o uslovima, postupku i naknadama za mišljenja Porezne uprave (54/03; čl. 35). The Tax "
        "Administration's copy prints no enacting sentence.",
        "Not an official consolidated text: 32/24 with the Pravilnik o izmjeni (67/24, August 2024, Broj 05-02-2-536/24-6; "
        "the Tax Administration's copy, same API entry, field 'dopune'), whose only change (čl. 1) replaces the form "
        "'Obrazac ZM - Zahtjev za prethodno porezno mišljenje' named in čl. 1 st. 2 by a new form of the same name; no word "
        "of the text changes. The Tax Administration's consolidation (" + PUFBIH + "0a45d-pravilnik-o-misljenjima-porezne-"
        "uprave-preciscen.pdf) was compared line by line (MH-298): it prints the text of 32/24 word for word.",
        "Kept as printed: čl. 3 tač. a) 'I 44/22'; čl. 8 tač. d) 'koje su s dogodile'.",
        "The form ZM (čl. 1 st. 2, as replaced by 67/24) is not ingested.",
        FBIH_SCAN_2016.format("32/24 and 67/24 and no other act of this title"),
    ],
    [PUFBIH + "0a45d-pravilnik-o-misljenjima-porezne-uprave-preciscen.pdf",
     PUFBIH + "02f2d-pravilnik-o-izmjeni-pravilnika-misljenjima-porezne-uprave-67-24a.pdf"],
    source=FBIH_ORIGINAL_SOURCE.format("32/24", "Z1 - Zakon o Poreznoj upravi Federacije BiH"),
    consolidated=False,
    joins=["(2) Sastavni dio ovog pravilnika jeste Obrazac ZM"],
    continuations=[r"^- Odsjek za porezna mišljenja i edukaciju\.$", (r"^698, Union banka", ""),
                   (r"^BUDŽETSKA ORGANIZACIJA: 1603001$", "\n"), (r"^ŠIFRA OPĆINE: 077$", "\n")],
)
REFUND_ACT = fbih_act(
    "pravilnik-o-postupku-povrata-preplacenih-javnih-prihoda-i-obracunu-zatezne-kamate-u-postupcima-povrata",
    "Pravilnik o postupku povrata preplaćenih javnih prihoda i obračunu zatezne kamate u postupcima povrata",
    "Službene novine Federacije BiH 68/26",
    "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine (not stated in the source, which prints no enacting sentence)",
    "https://pufbih.ba/v1/public/upload/zakoni/11092026%20Pravilnik%20o%20postupku%20povrata%20prepla%C4%87enih%20javnih"
    "%20prihoda%20i%20obra%C4%8Dunu%20zatezne%20kamate...68-26.pdf",
    "I. OPĆE ODREDBE", "Broj 05-02-2-6012/26-1",
    [
        "Bylaw of the Federal Minister of Finance on the refund of overpaid public revenues within the Tax "
        "Administration's competence and the default interest in refund procedures, July 2026 (Broj 05-02-2-6012/26-1); "
        "in force on the day after publication (čl. 28).",
        FBIH_SCAN_2016.format("68/26 (2. 9. 2026) and no amending act"),
    ],
    [],
    source=("Text: the Tax Administration of FBiH's copy of 68/26 (PDF with a text layer, listed by its API, " + PUFBIH_API
            + ", entry 'Z1 - Zakon o Poreznoj upravi Federacije BiH', 'pravilnici', field 'main'); not the gazette page, "
            "which needs a subscription; not compared with it. It prints no enacting sentence; its footnote on the date "
            "of publication is dropped. The Tax Administration lists no amendment."),
    consolidated=False,
    continuations=[r"^\(4\) i \(5\) ovog pravilnika\.$", r"^- odluka US, 34/10", r"^1\. januara 2010\. godine, nadležni"],
)
CERTIFICATES_ACT = fbih_act(
    "pravilnik-o-izdavanju-uvjerenja-o-cinjenicama-iz-sluzbenih-evidencija-porezne-uprave-federacije-bosne-i-"
    "hercegovine",
    "Pravilnik o izdavanju uvjerenja o činjenicama iz službenih evidencija Porezne uprave Federacije Bosne i Hercegovine",
    "Službene novine Federacije BiH 68/26, 79/26",
    "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine (not stated in the source, which prints no enacting sentence)",
    "https://pufbih.ba/v1/public/upload/zakoni/23102026_Pravilnik_o_izdavanju_uvjerenja_68-26.pdf",
    "I. OPĆE ODREDBE", "Broj 05-02-02-5121-1/26",
    [
        "Bylaw of the Federal Minister of Finance on certificates of facts from the Tax Administration's official records "
        "(certificates of the state of tax obligations and others; forms 250 to 290), June 2026 (Broj 05-02-02-5121-1/26); "
        "in force on the eighth day after publication (čl. 29), applied from 1 January 2027 by 79/26.",
        "Not an official consolidated text: 68/26 with the Pravilnik o izmjeni i dopuni (79/26, September 2026, Broj "
        "05-02-02-5121-2/26; the Tax Administration's copy, same API entry, field 'dopune') applied by "
        "scripts/corpus/tax_bylaws.py (amend.py; one edit: čl. 29 'a primjenjuje se od 1.1.2027. godine.'). The Tax "
        "Administration's consolidation of 23 October 2026 (" + "https://pufbih.ba/v1/public/upload/zakoni/23102026_"
        "Pravilnik_o_izdavanju_uvjerenja_PRECISCEN.pdf) was compared line by line (MH-298): it prints 68/26 word for word "
        "and 79/26's change with no space after the comma ('BiH\",a primjenjuje').",
        "Kept as printed: čl. 13 st. 5 'rukovodiocu rganizacione jedinice'; čl. 16 numbers its paragraphs (1), (2), (6), "
        "(3) (so in 68/26 and in the consolidation); čl. 28 ends with no full stop.",
        "The forms (Obrazac 250 to 290, čl. 1 st. 2) are not ingested.",
        FBIH_SCAN_2016.format("68/26 (2. 9. 2026) and 79/26 (7. 10. 2026) and no other act of this title"),
    ],
    ["https://pufbih.ba/v1/public/upload/zakoni/23102026_Pravilnik_o_izdavanju_uvjerenja_PRECISCEN.pdf"],
    source=FBIH_ORIGINAL_SOURCE.format("68/26", "Z1 - Zakon o Poreznoj upravi Federacije BiH"),
    consolidated=False,
    amendments=[{"act": "79/26", "file": "79-26.pdf",
                 "url": "https://pufbih.ba/v1/public/upload/zakoni/23102026Pravilnik_o_izmjeni_i_dopuni_Pravilnika_o_"
                        "izdavanju_uvjerenja_79-26.pdf"}],    continuations=[r"^- Saglasnost za obradu ličnih podataka\.$", (r"^698, Union banka", ""),
                   (r"^BUDŽETSKA ORGANIZACIJA: 1603001$", "\n"), (r"^ŠIFRA OPĆINE: 077$", "\n")],
)
TRAVEL_ACT = fbih_act(
    "uredba-o-naknadama-troskova-za-sluzbena-putovanja",
    "Uredba o naknadama troškova za službena putovanja",
    "Službene novine Federacije BiH 44/16, 50/16, 31/23, 100/25",
    "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine čl. 17 and 34",
    PUFBIH + "18b1d-uredba-o-naknadama-troskova-za-sluzbena-putovanja2.pdf",
    "Na temelju čl. 17. i 34. Zakona o plaćama", "V. broj 1135/2016",
    [
        "Decree (uredba) of the Government of FBiH under Zakon o plaćama i naknadama u organima vlasti Federacije BiH "
        "čl. 17 and 34 (allowances for official travel of civil servants and employees of federal bodies, applied by čl. "
        "17 and 19–20 to office holders and other bodies), adopted at its 55th and 56th sessions (27 May and 3 June 2016; "
        "V. broj 1135/2016); in force on the eighth day after publication (čl. 23). It repealed the Uredba of the same "
        "title of 63/10, 9/11 and 80/11 (čl. 22). The Tax Administration lists it under the income tax (the tax-free "
        "allowances of the Zakon o porezu na dohodak refer to such decrees).",
        "Not an official consolidated text: 44/16 with the amending decrees 50/16 (čl. 18 deleted; its copy is worded "
        "like 44/16, '24. lipnja 2016.'), 31/23 (čl. 1 words deleted, čl. 4 st. 1 'obuhvaćaju'→'mogu uključivati', čl. 6 "
        "st. 4 deleted and st. 5 renumbered) and 100/25 (čl. 5 st. 2: 25 KM→45 KM) applied by scripts/corpus/tax_bylaws.py "
        "(amend.py; MH-298), each from the Tax Administration's copy (same API entry; source_urls). The Tax "
        "Administration's consolidation (12 October 2026, " + "https://pufbih.ba/v1/public/upload/zakoni/12_10_2026_UREDBA"
        "%20o%20naknadama%20troskova%20za%20sluzbena%20putovanja%20-%20100-25.pdf) was compared line by line: it applies "
        "the four acts as they say, but also changes words no amending act changed: čl. 15 st. 1 'stav (1)' for 'stavak "
        "(1)', čl. 16 'izvještaj' for 'izvješće' (three times); 44/16's words are kept.",
        "31/23 čl. 2 replaces 'obuhvataju' in čl. 4 st. 1, which prints 'obuhvaćaju'; read as that word. Paragraphs are not "
        "numbered in the source; each is one entry (31/23 counts them so: čl. 6 st. (4) and (5)).",
        "Not ingested: Prilog broj 1 (per diem rates abroad by country, čl. 5 st. 3), Prilog broj 2 (travel order form, čl. "
        "12 st. 3) and Prilog broj 3 (expense statement, čl. 16 st. 4).",
        FBIH_SCAN_2016.format("44/16 (8. 6. 2016), 50/16, 31/23 and 100/25 (31. 12. 2025) and no other act of this title"),
    ],
    [],
    source=("Base text: the Tax Administration of FBiH's copy of 44/16 (PDF with a text layer, listed by its API, "
            + PUFBIH_API + ", entry 'Z3 - Porez na dohodak', 'uredbe'); its 'Bosnian' and 'Croatian' links open the same "
            "file. Its wording is partly Croatian ('Na temelju', 'sukladno', 'izvješće', 'stavak', '03. lipnja 2016.') and "
            "partly Bosnian ('inostranstvo', 'člana'); it is kept as printed. Not the gazette page (Službene novine FBiH "
            "need a subscription); not compared with it."),
    consolidated=False,
    preamble_start="Na temelju čl. 17. i 34. Zakona o plaćama",
    layout={"line_paragraphs": True},
    amendments=[{"act": act, "file": act.replace("/", "-") + ".pdf", "url": url} for act, url in [
        ("50/16", PUFBIH + "89cee-uredba-o-naknadama-troskova-za-sluzbena-putovanja.pdf"),
        ("31/23", PUFBIH + "222ac-uredba-o-izmjeni-uredbe-o-naknadma-troskova-za-sluzbena-putovanja-31-23.pdf"),
        ("100/25", "https://pufbih.ba/v1/public/upload/zakoni/29012026/Uredba%20izmjeni%20Uredbe%20o%20naknadama%20tro"
                   "%C5%A1kova%20za%20slu%C5%BEbena%20putovanja.pdf"),
    ]],
)


def rs_mf(snapshot: str, name: str) -> str:
    """A PDF of the RS Ministry of Finance's gazette folder (mf/PAO/PublishingImages/Pages/default/), in the Wayback
    Machine snapshot named (MH-298)."""
    return WAYBACK.format(snapshot, RS_MF_PAO + urllib.parse.quote(name))


RS_EXEMPTIONS_ACT = rs_act(
    "pravilnik-o-postupku-nacinu-obracuna-i-ostvarivanja-prava-na-oslobadjanje-i-prava-na-odbitak-od-poreske-osnovice-"
    "poreza-na-dohodak",
    "Правилник о поступку, начину обрачуна и остваривања права на ослобађање и права на одбитак од пореске основице "
    "пореза на доходак",
    "Službeni glasnik Republike Srpske 68/18, 6/20, 17/22", "Zakon o porezu na dohodak (RS) čl. 10 st. 12",
    "20220120121118", RS_MF_PAO + urllib.parse.quote("Правилник о остваравању права на ослобађање од пореске основице "
                                                    "СГ РС 68-18.pdf"),
    "На основу члана 10. став 12. Закона о порезу на доходак", "Број: 06.05/020-2141/18",
    [
        "Bylaw of the RS Minister of Finance under Zakon o porezu na dohodak (RS) čl. 10 st. 12 (60/15, 66/18) "
        "(exemptions from income tax and deductions from its base: tax-free receipts, personal allowances, tax card), 17 "
        "July 2018 (Broj 06.05/020-2141/18); in force on 1 September 2018 (čl. 26). It repealed the Правилник о начину и "
        "поступку остваривања права на ослобађање и умањење пореске основице пореза на доходак (7/16; čl. 25). The "
        "Ministry's file of 68/18 is named 'Правилник о остваравању права на ослобађање од пореске основице'; the act's "
        "own title is the one above.",
        "Not an official consolidated text: 68/18 with the Правилник о измјенама и допуни (6/20, 23 January 2020) and the "
        "Правилник о измјенама и допунама (17/22, 17 February 2022) applied by scripts/corpus/tax_bylaws.py (amend.py; "
        "MH-298), both from the Ministry's gazette pages (Wayback; source_urls). 17/22 cites the rulebook as '… начину "
        "обрачунавања …' and lists 68/18 and 6/20 as its earlier versions.",
        "Readings: 6/20 čl. 1 inserts a new st. 1 in čl. 4 and renumbers st. 1 and 2 as 2 and 3; the paragraph numbers "
        "'(1)' and '(2)' printed in 68/18 are changed to '(2)' and '(3)'. 17/22 čl. 2 puts '(1)' before 'Доходак' in čl. "
        "3 and adds st. 2, whose last point ends with no full stop (as 17/22 prints it, the quotation closing before the "
        "full stop of the instruction); likewise the new čl. 14 tač. 17) (17/22 čl. 6). 6/20 and 17/22 replace "
        "references to 'став 1.' of čl. 4 by 'став 2.' in čl. 4 st. 3 (6/20), čl. 5, 6 st. 1 and 7 st. 1 and 2 (17/22); "
        "čl. 14 tač. 7) and 14) (cited by čl. 15 and 16) are not renumbered. 17/22 deletes čl. 19 st. 5 and čl. 20 st. 7 "
        "(the annex with examples), and 17/22 čl. 9 the annex itself.",
        "Not ingested: the annex (Прилог: how the personal allowance is calculated, with tables of examples), which 6/20 "
        "čl. 4 replaced and 17/22 čl. 9 deleted. 68/18 and 6/20 print the formulas of the annex only there.",
    ],
    no_list=RS_NO_LIST.replace("hold no amending act of this title", "hold no amending act of this title other than 6/20 "
                               "and 17/22"),
    consolidated=False,
    amendments=[{"act": act, "file": act.replace("/", "-") + ".pdf", "url": rs_mf(ts, name)} for act, ts, name in [
        ("6/20", "20220120135049", "Правилник о поступку, начину обрачуна и остваривања права на ослобађање СГ РС 6-20.pdf"),
        ("17/22", "20221129020109", "Правилник право на ослобађање и одбитак код пореза на доходак, измјене и допуне СГ "
                                    "РС 17-22.pdf"),
    ]],
    joins=["(1) Исплате једнократне помоћи из члана 4. став 1. т."],
)
RS_PROFIT_FORMS_ACT = rs_act(
    "pravilnik-o-formi-i-sadrzaju-obrazaca-i-poreskih-prijava-poreza-na-dobit",
    "Правилник о форми и садржају образаца и пореских пријава пореза на добит",
    "Službeni glasnik Republike Srpske 11/17, 77/19", "Zakon o porezu na dobit (RS) čl. 61 tač. 3 (now čl. 39 st. 4)",
    "20220120122122", RS_MF_PAO + urllib.parse.quote("Правилник о форми и садржају образаца и пореских пријава пореза на "
                                                    "добит СГ РС 11-17.pdf"),
    "На основу члана 61. тачка 3) Закона о порезу на добит", "Број: 06.05/020-231/17",
    [
        "Bylaw of the RS Minister of Finance under Zakon o porezu na dobit (RS) čl. 61 tač. 3 (94/15, 1/17) (form and "
        "content of the annual profit tax return, Образац 1101, its supplements, Образац 1102, and the advance payment "
        "form, Образац 1104), 27 January 2017 (Broj 06.05/020-231/17); in force on the eighth day after publication (čl. "
        "3).",
        "The Правилник о измјени (77/19, 11 September 2019, under čl. 39 st. 4 of the law as amended by 58/19; the "
        "Ministry's gazette page, Wayback, source_urls) replaces the form 1104 in Прилог 3 by a new one; no word of the "
        "text changes, so the text is that of 11/17.",
        "Not ingested: the forms 1101, 1102 and 1104 (Прилог 1–3, as replaced by 77/19).",
    ],
    also=[rs_mf("20220120113335", "Правилник о форми и садржају образаца и пореских пријава Пореза на добит СГ РС 77-19.pdf")],
)
RS_BOOKS_ACT = rs_act(
    "pravilnik-o-sadrzaju-i-nacinu-vodjenja-knjiga-i-evidencija-i-pravila-za-uskladjivanje-prihoda-i-rashoda-od-"
    "samostalne-djelatnosti",
    "Правилник о садржају и начину вођења књига и евиденција и правила за усклађивање прихода и расхода од самосталне "
    "дјелатности",
    "Službeni glasnik Republike Srpske 98/15", "Zakon o porezu na dohodak (RS) čl. 27 st. 6",
    "20220120111554", RS_MF_PAO + urllib.parse.quote("Правилник о садржају и начину вођења књига и евиденција и правила - "
                                                    "самосталне дјелатности СГ РС 98-15.pdf"),
    "На основу члана 27. став 6. Закона о порезу на доходак", "Број: 06.05/020-2780/15",
    [
        "Bylaw of the RS Minister of Finance under Zakon o porezu na dohodak (RS) čl. 27 st. 6 (60/15) (books and records "
        "of the self-employed and the rules for adjusting their income and expenses for the income tax base), 27 November "
        "2015 (Broj 06.05/020-2780/15); in force on the eighth day after publication (čl. 12).",
        "Kept as published: čl. 8 numbers its paragraphs (1), (3), (3), (4), (5), (6) (the last cites the norms of 'става "
        "2.', which the third paragraph, the second '(3)', sets); čl. 11 has two paragraphs numbered (6) (st. 7 cites 'става 6.'). "
        "It rests on the law as worded in 60/15; the law was later amended, and whether that calls for a new rulebook "
        "was not checked.",
        "Not ingested: the forms of the books and records (Прилог 1–4, čl. 11 st. 7).",
    ],
)

RS_INVENTORY_LOSS_ACT = rs_act(
    "pravilnik-o-primjeni-normativa-rashoda-za-utvrdjivanje-kala-rastura-kvara-i-loma",
    "Правилник о примјени норматива расхода за утврђивање кала, растура, квара и лома",
    "Službeni glasnik Republike Srpske 45/16", "Zakon o porezu na dobit (RS) čl. 11 st. 6",
    "20220120115756", RS_MF_PAO + urllib.parse.quote("Правилник о примјени норматива расхода за утврђивање кала, растура, "
                                                    "квара и лома СГ РС 45-16.pdf"),
    "На основу члана 11. став 6. Закона о порезу на добит", "Број: 06.05/020-1335/16",
    [
        "Bylaw of the RS Minister of Finance under Zakon o porezu na dobit (RS) čl. 11 st. 6 (94/15) (losses on inventory "
        "by shrinkage, scattering, spoilage and breakage, 'кало, растур, квар и лом', allowed as a tax-deductible expense up "
        "to a norm), 30 May 2016 (Broj 06.05/020-1335/16); in force on the eighth day after publication (čl. 3). Službeni "
        "glasnik Republike Srpske 45/16 (7. 6. 2016) pp. 8–9. The law's čl. 61 tač. 1 names it first among the rulebooks "
        "the Minister was to adopt. Not in the list of corpus/sources/rs.md; found in the Ministry's folder during MH-300.",
        "Not ingested: the Прилог (čl. 2), the table of norms in per cent by kind of goods (production; retail; wholesale "
        "at 50% of the retail norm). It carries the act's substance but is a table, which the PDF's text layer gives with "
        "rows and columns run together; read it in the source PDF.",
        "It rests on the law as worded in 94/15; čl. 11 st. 2 and 6 of the law in corpus/ (94/15 … 114/25) still provide "
        "for the norm and the rulebook.",
    ],
)
RS_MARKET_ACT = rs_act(
    "pravilnik-o-nacinu-utvrdjivanja-trzisne-vrijednosti-transakcija-izmedju-povezanih-lica",
    "Правилник о начину утврђивања тржишне вриједности трансакција између повезаних лица",
    "Službeni glasnik Republike Srpske 98/15", "Zakon o porezu na dohodak (RS) čl. 57 st. 3",
    "20220120110559", RS_MF_PAO + urllib.parse.quote("Правилник о начину утврђивања тржишне вриједности трансакција између "
                                                    "повезаних лица СГ РС 98-15.pdf"),
    "На основу члана 57. став 3. Закона о порезу на доходак", "Број: 06.05/020-2782/15",
    [
        "Bylaw of the RS Minister of Finance under Zakon o porezu na dohodak (RS) čl. 57 st. 3 (60/15) (the arm's length "
        "method for transactions between related persons of a self-employed taxpayer), 27 November 2015 (Broj "
        "06.05/020-2782/15); in force on the eighth day after publication (čl. 10). Službeni glasnik Republike Srpske 98/15 "
        "(1. 12. 2015) pp. 7–8 (MH-300).",
        "Kept as published: čl. 7 st. 1 tač. 5 speaks of the 'метода подјеле трансакционе добити' and then of the "
        "'метода подјеле дохотка' and 'заједничког дохотка'; čl. 9 st. 2 labels its points а), б), в).",
        "It rests on the law as worded in 60/15; the law was later amended (corpus/rs/zakon-o-porezu-na-dohodak), and "
        "whether that calls for a new rulebook was not checked. Čl. 57 st. 3 of the law in corpus/ still provides for it.",
    ],
    joins=["(2) Порески обвезник може да примијени и било коју другу методу"],
    corrections=[(" 8 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 98 1.12.2015.", "",
                  "the running header of p. 8, which the PDF draws at the end of a line of čl. 7 st. 1 tač. 5")],
)
RS_COPYRIGHT_ACT = rs_act(
    "pravilnik-o-vrsti-i-visini-troskova-neophodnih-za-ostvarivanje-prihoda-po-osnovu-autorskih-prava-prava-srodnih-"
    "autorskim-pravima-i-prava-industrijske-svojine",
    "Правилник о врсти и висини трошкова неопходних за остваривање прихода по основу ауторских права, права сродних "
    "ауторским правима и права индустријске својине",
    "Službeni glasnik Republike Srpske 98/15, 17/22", "Zakon o porezu na dohodak (RS) čl. 30 st. 3",
    "20220120103257", RS_MF_PAO + urllib.parse.quote("Правилник  остваривање прихода по основу ауторских права СГ РС "
                                                    "98-15.pdf"),
    "На основу члана 30. став 3. Закона о порезу на доходак", "Број: 06.05/020-2781/15",
    [
        "Bylaw of the RS Minister of Finance under Zakon o porezu na dohodak (RS) čl. 30 st. 3 (60/15) (the standard "
        "costs, 40%, 50% or 60% of the income, deducted from income from copyright, related rights and industrial "
        "property), 30 November 2015 (Broj 06.05/020-2781/15); in force on the eighth day after publication (čl. 3). "
        "Službeni glasnik Republike Srpske 98/15 (1. 12. 2015). The Ministry's file is named 'Правилник  остваривање "
        "прихода по основу ауторских права'; the act's own title is the one above (MH-300).",
        "Not an official consolidated text: 98/15 with the Правилник о измјени (17/22, 17 February 2022, Broj "
        "06.05/020-459-3/22; the Ministry's gazette page, Wayback, source_urls; file named 'Правилник о трошковима за "
        "приходе по основу ауторских права и индустријске својине, измјене') applied by scripts/corpus/tax_bylaws.py "
        "(amend.py). 17/22 cites the rulebook by its full title and '98/15', so it amends this act: its čl. 1 deletes čl. 2 "
        "st. 2 (contributions not counted in the income of an author not otherwise compulsorily insured).",
        "Reading: after 17/22 čl. 2 has one paragraph, still numbered '(1)' as 98/15 prints it; 17/22 does not renumber it.",
    ],
    no_list=RS_NO_LIST.replace("hold no amending act of this title", "hold no amending act of this title other than "
                               "17/22"),
    amendments=[{"act": "17/22", "file": "17-22.pdf", "url": rs_mf(
        "20221208201345", "Правилник о трошковима за приходе по основу ауторских права и индустријске својине, измјене "
                          "СГ РС 17-22.pdf")}],
    joins=["3) у висини од 40% од укупног прихода"],
)
PURS = "https://poreskaupravars.org/wp-content/uploads/"
# Službeni glasnik Republike Srpske 17/24 p. 8 (act 370), transcribed letter by letter from a pdf.js rendering of the Tax
# Administration's scan (JBIG2, no text layer; MH-317). One line per paragraph; the line break in 'Зах-тјева' (čl. 2)
# is undone and the spaced 'д о н о с и' written 'доноси', as corpus/README.md allows.
GAZETTE_17_24 = """\
На основу члана 63. Закона о порезу на доходак (“Службени гласник Републике Српске”, бр. 60/15, 5/16, 66/18, 105/19, \
123/20, 49/21, 119/21, 56/22 и 112/23) и члана 76. став 2. Закона о републичкој управи (“Службени гласник Републике \
Српске”, бр. 115/18, 111/21, 15/22, 56/22, 132/22 и 90/23), министар финансија доноси
ПРАВИЛНИК
О ОБЛИКУ И САДРЖАЈУ ПОРЕСКИХ ПРИЈАВА И ПОРЕСКЕ КАРТИЦЕ
Члан 1.
Овим правилником прописују се облик и садржај Мјесечне пријаве пореза по одбитку, Годишње пореске пријаве за порез на \
доходак, Пореске пријаве за малог предузетника, Аконтације пореза на доходак, Обавјештајне пријаве за доходак остварен \
по основу заједничког обављања самосталне дјелатности, Пореске пријаве за порез на доходак из страних извора, Захтјева \
за статус малог предузетника, Захтјева за издавање пореске картице, Пореске картице - извода за умањење пореске \
основице, Захтјева за статус малог пољопривредника и Захтјева за умањење пореске основице.
Члан 2.
Обрасци Мјесечне пријаве пореза по одбитку (Образац 1002), Годишње пореске пријаве за порез на доходак (Образац 1004), \
Пореске пријаве за малог предузетника (Образац 1007), Аконтације пореза на доходак (Образац 1008), Обавјештајне \
пријаве за доходак остварен по основу заједничког обављања самосталне дјелатности (Образац 1009), Пореске пријаве за \
порез на доходак из страних извора (Образац 1010), Захтјева за статус малог предузетника (Образац 1011), Захтјева за \
издавање пореске картице (Образац 1001), Пореске картице - извод за умањење пореске основице (Образац 1001/1), \
Захтјева за статус малог пољопривредника (Образац 1012) и Захтјева за умањење пореске основице (Образац 1000) налазе \
се у прилозима бр. 1, 2, 3, 4, 5, 6, 7, 8, 9, 10. и 11. овог правилника и чине његов саставни дио.
Члан 3.
Ступањем на снагу овог правилника престаје да важи Правилник о облику и садржају пореских пријава и пореске картице \
(“Службени гласник Републике Српске”, бр. 26/16, 77/18, 43/20, 92/21, 18/22, 19/22 и 23/23).
Члан 4.
Овај правилник ступа на снагу осмог дана од дана објављивања у “Службеном гласнику Републике Српске”.
Број: 06.05/020-124/24"""
RS_RETURNS_ACT = {
    "jurisdiction": "rs",
    "slug": "pravilnik-o-obliku-i-sadrzaju-poreskih-prijava-i-poreske-kartice",
    "title": "Правилник о облику и садржају пореских пријава и пореске картице",
    "gazette": "Službeni glasnik Republike Srpske 17/24, 45/24, 3/25",
    "law": "Zakon o porezu na dohodak (RS) čl. 63",
    "url": PURS + "2024/02/Scan23022024.pdf",
    "transcription": GAZETTE_17_24,
    "start": "На основу члана 63. Закона о порезу на доходак", "end": "Број: 06.05/020-124/24",
    "published": {"issue": "17/24", "date": "2024-02-22",
                  "source": "the page header of Službeni glasnik Republike Srpske 17/24 on its gazette page "
                            "('СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 17 22.2.2024.')"},
    "notes": [
        "Bylaw of the RS Minister of Finance under Zakon o porezu na dohodak (RS) čl. 63 (60/15 … 112/23) and Zakon o "
        "republičkoj upravi čl. 76 st. 2 (form and content of the income tax returns, the requests and the tax card: "
        "Образац 1000–1012), 12 February 2024 (Broj 06.05/020-124/24); in force on the eighth day after publication (čl. "
        "4), i.e. 1 March 2024, as the Tax Administration's notice says. Službeni glasnik Republike Srpske 17/24 (22. 2. "
        "2024) p. 8, act 370. It repeals the rulebook of the same title of 26/16 with its amendments 77/18, 43/20, 92/21, "
        "18/22, 19/22 and 23/23 (čl. 3), which this folder held until MH-317 (ingested in MH-300 from 26/16). Against "
        "26/16 it adds the Захтјев за статус малог пољопривредника (Образац 1012) and drops the Пореска картица - "
        "потврда о оствареном дохотку (Образац 1013).",
        "Text: the gazette page as posted by the Tax Administration of RS (poreskaupravars.org, 'Правилник о облику и "
        "садржају пореских пријава и пореске картице', notice of 23 February 2024, and its pages 'Прописи о порезу на "
        "доходак – подзаконски акти'): a scan of pages 8–29 of issue 17 (the act and its forms) without a text layer "
        "(JBIG2), rendered with pdf.js and transcribed letter by letter (GAZETTE_17_24 in scripts/corpus/tax_bylaws.py; "
        "the scan is kept in raw/). The RS Ministry of Finance's archived folders on vladars.net and vladars.rs (Wayback "
        "CDX, captures to November 2025, read 2026-12-15) hold no copy of 17/24, 45/24 or 3/25.",
        "Amendments: the act lists of Službeni glasnik Republike Srpske 2024–2026 (gazette_toc.py, read 2026-12-15; two "
        "issues of 2024, 74 and 104, list no act and were not checked) show two acts of this title after 17/24: the "
        "Правилник о измјени (45/24, 28. 5. 2024) and the Правилник о измјени (3/25, 17. 1. 2025). 3/25 (Broj "
        "06.05/020-3438/24, 10 January 2025, in force on the eighth day after publication; gazette pages 9–10, the Tax "
        "Administration's scan, source_urls, read from a rendering) cites the rulebook as 'број 17/24' and only replaces "
        "the form 1011 (Захтјев за статус малог предузетника) in Прилог 7; no word of the four articles changes.",
        "Not read: 45/24. No official free copy was found: not on the Tax Administration's site (its media library, "
        "searched for the title, '45-24' and uploads of May–July 2024, and its pages of income-tax bylaws and forms), not in "
        "the Ministry of Finance's archived folders; the gazette's own text needs a login. Its title says it amends one "
        "provision ('о измјени'). 3/25 and the Ministry's draft of it (December 2024, posted for public consultation on "
        "vladars.rs) cite the rulebook as '17/24' alone, and the Tax Administration's table of forms in force (page 'Порез "
        "на доходак', modified 30 September 2026) gives 17/24 for every form but 1011 (3/25), so 45/24 probably replaced a "
        "form that a later act replaced again or that the table does not record; that it leaves the four articles "
        "unchanged is not verified.",
        "Not ingested: the forms (Прилог 1–11, Прилог 7 as replaced by 3/25).",
    ],
    "also": [
        "https://poreskaupravars.org/pravilnik-o-obliku-i-sadrzaju-poreskih-prijava-i-poreske-kartice/",
        PURS + "2025/01/Scan22012025-1.pdf",
    ],
}
RS_TAX_BOOKKEEPING_ACT = rs_act(
    "pravilnik-o-sistemu-poreskog-knjigovodstva-u-republici-srpskoj",
    "Правилник о систему пореског књиговодства у Републици Српској",
    "Službeni glasnik Republike Srpske 109/16",
    "Zakon o budžetskom sistemu Republike Srpske čl. 59 st. 2; Zakon o poreskom postupku Republike Srpske (102/11) čl. 7 "
    "and 11",
    "20170305005451", RS_MF + "Documents/" + urllib.parse.quote("Правилник о систему пореског књиговодства, СГ 109-16.pdf"),
    "На основу члана 59. став 2. Закона о буџетском систему", "Број: 06.12/020-2672/16",
    [
        "Bylaw of the RS Minister of Finance under Zakon o budžetskom sistemu Republike Srpske čl. 59 st. 2 (121/12, 52/14, "
        "103/15, 15/16) and Zakon o poreskom postupku Republike Srpske čl. 7 and 11 (102/11 … 44/16) (the main and "
        "auxiliary books of tax records, the taxpayer's tax card, accounting documents and entries), 9 December 2016 (Broj "
        "06.12/020-2672/16); in force on the eighth day after publication (čl. 23). Službeni glasnik Republike Srpske "
        "109/16. It repealed the rulebook of the same title of 47/12, except for the financial statements for 2016 (čl. 22) "
        "(MH-300).",
        "Kept as published: the enacting sentence reads 'Закона пореском поступку' (without 'о').",
        "The Zakon o poreskom postupku of 102/11, one of its bases, was repealed by the Zakon o poreskom postupku Republike "
        "Srpske 78/20 (čl. 124; corpus/rs/zakon-o-poreskom-postupku-republike-srpske). That law keeps the bylaws in force "
        "until the acts it lists in čl. 122 are adopted (čl. 122 st. 4), and this rulebook is not among them; the law "
        "itself makes the Tax Administration keep 'poreske evidencije i poresko knjigovodstvo' (čl. 12 st. 1 tač. 11). "
        "Whether the rulebook is still in force on its other basis (the budget system law) or was replaced is not known: "
        "the Ministry's archived folders hold no later rulebook of this title. The budget system law is not in corpus/.",
    ],
    joins=["Ступањем на снагу овог правилника престаје да важи"],
    corrections=[("за ду- горочна", "за дугорочна", "a word hyphenated at the foot of a column"),
                 ("одређе- не категорије", "одређене категорије", "a word hyphenated at the foot of a column")],
)

# MH-1554: the amending rulebooks of the rulebook on applications for entry in the unified system, from the same API entry ('dopune')
UNIFIED_SYSTEM_AMENDMENTS = [
    {"act": act, "file": act.replace("/", "-") + ".pdf", "url": url} for act, url in [
        ("38/10", PUFBIH + "b3c72-pravilnik-38-10-bos.pdf"),
        ("77/10", PUFBIH + "d7866-pravilnik-77-10-bos.pdf"),
        ("9/11", PUFBIH + "59d75-pravilnik_js_9-11-bos.pdf"),
        ("1/13", PUFBIH + "bee30-pravilnik-1_13-bs.pdf"),
        ("83/14", PUFBIH + "9ce81-pravilnik-83_14.pdf"),
        ("1/15", PUFBIH + "67d9b-pravilnikao_jsrknd_01_15_bos.pdf"),
        ("48/16", PUFBIH + "ef7bb-pravilnik-o-izmjenama-i-dopunama-pravilnika-o-podnosenju-prijava-za-upis-i"
                 "-promjene-upisa-u-js.pdf"),
        ("25/17", PUFBIH + "751b6-pravilnik_o_izmjeni_i_dopuni_pravilnika_o_podnosenju_prijava_za_upis_i_pro"
                 "mjene_upisa_u_js.pdf"),
        ("53/19", PUFBIH + "41de9-pravilnik-o-dopuni-pravilnika-o-podnosenju-prijava-u-js-53-19.pdf"),
        ("93/19", PUFBIH + "6f566-pravilnik-o-izmjeni-pravilnika-o-podnosenju-prijava-za-upis-i-promjene-upi"
                 "sa-u-jedinstveni-sistem-registracije-kontrole-i-naplate-doprinosa-93-19.pdf"),
        ("105/21", PUFBIH + "e38cd-pravilnik-o-izm-i-dop-prav-o-podnosenju-prijava-za-upis-u-js-105-21.pdf"),
        ("20/22", PUFBIH + "53cf4-pravilnik-o-izm-i-dop-pravilnika-o-podnosenju-prijava-za-upis-u-js-20-22.p"
                 "df"),
        ("77/23", PUFBIH + "aebd1-pravilnik-o-izmjeni-i-dopuni-prav-o-podnosenju-prijava-za-upis-u-js-77-23."
                 "pdf"),
        ("86/26", "https://pufbih.ba/v1/public/upload/zakoni/09112026_Pravilnik_o_izmjeni_i_dopuni_"
                 "pravo_podnosenju_prijava_za_upis_u_JS_86-26.pdf"),
    ]
]
UNIFIED_SYSTEM_CONSOLIDATION = ("https://pufbih.ba/v1/public/upload/zakoni/09112026_pravilnik-o-podnosenju-prijav"
                 "a-u-js-precisceni-tekst-novi_86-26_FINAL.pdf")
UNIFIED_SYSTEM_ACT = fbih_act(
    "pravilnik-o-podnosenju-prijava-za-upis-i-promjene-upisa-u-jedinstveni-sistem-registracije-kontrole-i-naplate-doprinosa",
    "Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa",
    "Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26",
    "Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa (FBiH) čl. 16",
    PUFBIH + "7b781-pravilnik_o_podnosenju_prijava_73_09-_bos.pdf",
    "I - Opšte odredbe", "Broj :03-02-7218/09",
    [
        "Bylaw of the Federal Minister of Finance under čl. 16 of the Zakon o Jedinstvenom sistemu registracije, kontrole i "
        "naplate doprinosa (42/09), November 2009 (Broj 03-02-7218/09); in force on the day after publication (čl. 37). It says who "
        "files applications for entry, change and deregistration of insured persons, where, on which form and within which time.",
        "Not an official consolidated text: 73/09 with the fourteen amending rulebooks applied by scripts/corpus/tax_bylaws.py "
        "(amend.py; MH-1554), each from the Tax Administration's copy (PDF with a text layer, same API entry, field 'dopune'; "
        "source_urls). 83/14, 1/15 and 93/19 only replace or add forms and change no words of the text. No gazette page was read.",
        "The Tax Administration's unofficial consolidation to 86/26 ('Neslužbena prečišćena verzija', "
        + UNIFIED_SYSTEM_CONSOLIDATION + ") is not used. Compared with it article by article, it is wrong here: čl. 7 st. 3 still prints "
        "'druga cifra je 2' (77/10 čl. 1: '1'); čl. 9 st. 5 is the Croatian edition's text; čl. 9 st. 7 reads 'najkasnije dan prije "
        "od dana otpočinjanja rada' (48/16 čl. 3 replaces 'od dana' too); čl. 12 st. 2 and 3 are the text of 73/09, without 38/10 čl. 1; "
        "čl. 20 prints the paragraph 9/11 čl. 3 adds after st. 2 before it; čl. 36 st. 1 reads 'člana 34. i 35.' (38/10 čl. 3: 'čl. 34. "
        "i 35.') and its st. 3 and 4 are run together; čl. 36a has no paragraph numbers; the chapter title before čl. 18 lacks 'V'; "
        "čl. 28 reads 'risan'. Otherwise it differs in capitals, spaces, hyphens and line breaks.",
        "Readings (MH-1554): edits of a paragraph that a later rulebook replaced whole are not carried out: 9/11 čl. 1 (čl. 9 st. 3), "
        "1/13 čl. 1 and 48/16 čl. 1 (čl. 2 st. 1), 1/13 čl. 2 (čl. 6 st. 1), 1/13 čl. 8 and 48/16 čl. 8 (čl. 32 st. 1). 48/16 čl. 2 "
        "replaces st. 1 of čl. 6 by two paragraphs, and 20/22 čl. 2 still finds the second one 'u stavu 1.'; here they are st. 1 and 2, by "
        "position. 1/13 čl. 4 deletes item 2) of čl. 20 st. 1; the 'i' at the end of item 1) stays, as no act deletes it. 86/26 čl. 1 "
        "prints the new st. 1 of čl. 32 with the number '(1)', left out here, since the article's other paragraphs have none.",
        "Kept as amended: 1/13 čl. 4 changes 'Obrasce' to 'Obrazac' in čl. 20 st. 3. The references of čl. 6 st. 1, čl. 9 st. 6 and "
        "čl. 19 st. 1 to 'st. 1., 2., 3. i 4.' of čl. 9 were written when st. 4 was the paragraph on contribution payers seated in the "
        "Brčko District whose workers chose the federal pension institute; 25/17 čl. 1 inserted a new st. 4 and made that paragraph "
        "st. 5, and no act changed the references. Čl. 5 and 9 st. 1 cite the 'Pravilnik o poreznoj registraciji', the short name 73/09 "
        "gave in čl. 2 st. 1, which 20/22 čl. 1 replaced by a citation without a short name. Slips of the sources kept: 'is stava 1.' "
        "(čl. 31 st. 2), 'iz stav 1.' (čl. 30 st. 2), '22., i 24.' (čl. 36 st. 3), 'iz stava 1. Ovog člana' (čl. 32 st. 3).",
        "Not ingested: the forms (JS3100, JS3100E, JS3110, JS3120, JS3300, JS3300E, JS3310, JS3320, JS3510, JS3540, JS3600, JS3610, "
        "JS3610E, JS3650, JS3650E, JS3660, JS3660E, the statement on internet access), and the amending acts' own articles on forms "
        "and entry into force. Čl. 27 to 29, deleted by 1/13 čl. 7, are entries '(brisano)'.",
        "Paragraphs are not numbered and are cited by position ('stava 1. ovog člana'), except in čl. 36a, which 86/26 numbers.",
        "Amendments: the act lists of Službene novine FBiH 2009–2026 (gazette_toc.py, MH-1554, 2026-12-24; issues 2012/072, 2018/090, "
        "2019/059, 2019/061, 2022/004, 2022/005 not conclusive) show thirteen of the fourteen amending rulebooks and no other or "
        "replacing act; the lists of issues 73/09 (23. 11. 2009) and 77/10 (24. 11. 2010) name neither the rulebook nor its amendment, "
        "whose numbers are those the later amending acts cite.",
    ],
    [],
    source="Base text: the Tax Administration of FBiH's Bosnian copy of 73/09 (PDF with a text layer, listed by its API, " + PUFBIH_API
           + ", entry 'Z5 - Jedinstveni sistem registracije, kontrole i naplate doprinosa', 'pravilnici', field 'prociscena', which "
           "despite the name holds the original rulebook). Not the gazette page: gazette pages of Službene novine FBiH need a "
           "subscription.",
    consolidated=False,
    layout={"line_paragraphs": True},
    paragraphs_by_position=True,
    published={"issue": "73/09", "date": "2009-11-23",
               "source": "sluzbenilist.ba, act list of Službene novine FBiH 73/09 (the issue's date; the list does not name the act)"},
    amendments=UNIFIED_SYSTEM_AMENDMENTS,
    joins=["Ovim pravilnikom propisuje se postupak", "Registracija pravnih lica, drugih organizacija",
           "Porezna uprava izdaje uvjerenje o registraciji svakom", "Obveznik uplate doprinosa podnosi ovjerenu godišnju",
           "Obveznici uplate doprinosa su dužni prijave, koje su u upotrebi", "1) Podaci sadržani u prijavama zaključno"],
)

ACTS = [
    {
        "jurisdiction": "state",
        "slug": "pravilnik-o-disciplinskoj-i-materijalnoj-odgovornosti-zaposlenih-u-upravi-za-indirektno-oporezivanje",
        "title": "Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje",
        "gazette": "Službeni glasnik BiH 6/20",
        "law": "Zakon o Upravi za indirektno oporezivanje čl. 57 st. 4",
        "url": SL + "TRymaNEtbjs=",
        "start": "Na osnovu člana 16. i člana 61. stav (2) Zakona o upravi",
        "end": "Broj 01-02-2-219/20",
        "published": {"issue": "6/20", "date": "2020-01-28",
                      "source": "act list of Službeni glasnik BiH on sluzbenilist.ba: 6/20 [28.1.2020.]"},
        "corrections": [
            ("potrebne s\u0430radnje", "potrebne saradnje", "čl. 19 tač. h: the act page types the first a as a Cyrillic letter; "
             "in print the two look the same, and the Authority's PDF reads 'saradnje'"),
            ("neljubazan odnos prema građanima, s\u0430radnicima", "neljubazan odnos prema građanima, saradnicima",
             "čl. 19 tač. k: the same Cyrillic a"),
        ],
        "notes": [
            "Bylaw of the Director of the Indirect Taxation Authority under Zakon o Upravi za indirektno oporezivanje čl. 57 st. "
            "(4) and Zakon o upravi čl. 16 and 61 st. (2) (disciplinary procedure, breaches of duty, measures, suspension and "
            "material liability of the Authority's staff), 15 January 2020 (Broj 01-02-2-219/20); Službeni glasnik BiH 6/20 (28. "
            "1. 2020). In force on the eighth day after publication; it repealed the rulebook of the same title of 77/08 and "
            "80/11 (čl. 107), which still governs procedures begun before (čl. 108). The preamble names no approval of the "
            "Governing Board (Zakon o sistemu indirektnog oporezivanja čl. 12 asks for one).",
            "Text: the act page of Službeni glasnik BiH on sluzbenilist.ba (free HTML). Compared word by word with the Authority's PDF "
            "(uino.gov.ba, PROPISI/1_UIO/2_Zakon_o_Upravi_za_indirektno_oporezivanje/2_Pravilnici/B/B-3-Pravilnik-o-disciplinskoj-"
            "i-materijalnoj-odgovornosti-B-s-list-6-20-28-01-20.pdf), an OCR'd scan: it differs only in misread letters "
            "('odgovomosti', 'namjemo', 'VHI') and dots after chapter numbers.",
            "The forms Prilog 1 and Prilog 2 (disciplinary reports, čl. 37 st. 5 and 47 st. 4) are printed after the signature and "
            "are not ingested; the act page does not carry them, the Authority's PDF does.",
            "Kept as published: čl. 67 st. 1 cites 'člana 64. stav (1) tačka c)', where čl. 64 has a single unnumbered paragraph; "
            "čl. 76 st. 5 cites 'člana 74. stav (1) tačka d)', where st. (1) has no points and tačka d) is in st. (2); čl. 47 st. 2 "
            "cites 'člana 21. stav (1) tačka c)', where čl. 21 has a single unnumbered paragraph, and prints 'službene dužnost'; čl. 92 "
            "numbers its only paragraph '(1)'.",
            "Amendments: the act lists of Službeni glasnik BiH 2020–2026 (gazette_toc.py --match DISCIPLINSK --match 'UPRAV. ZA "
            "INDIREKTNO', MH-1848, read 2026-12-25) show 6/20 and no act amending or repealing it. Issues that list no act and whose "
            "PDF was not conclusive were not opened (about 40; the command lists them).",
        ],
    },
    {
        "jurisdiction": "state",
        "slug": "pravilnik-o-provodjenju-postupka-prinudne-naplate-indirektnih-poreza",
        "title": "Pravilnik o provođenju postupka prinudne naplate indirektnih poreza",
        "gazette": "Službeni glasnik BiH 35/20",
        "law": "Zakon o postupku prinudne naplate indirektnih poreza čl. 23 st. 3",
        "url": SL + "9BsmhtZT82Y=",
        "start": "Na osnovu člana 15. Zakona o Upravi za indirektno oporezivanje",
        "end": "Broj 01-02-2-504-9/20",
        "notes": [
            "Bylaw of the Director of the Indirect Taxation Authority, with the consent of its Governing Board, under "
            "Zakon o postupku prinudne naplate indirektnih poreza čl. 23 st. 3 and Zakon o Upravi za indirektno "
            "oporezivanje čl. 15 (procedure of enforced collection of indirect taxes), 10 June 2020 (Broj "
            "01-02-2-504-9/20). Službeni glasnik BiH 35/20 (19. 6. 2020).",
            STATE_SOURCE,
            STATE_TOC.format("2020–2026"),
        ],
    },
    {
        "jurisdiction": "state",
        "slug": "pravilnik-o-kontroli-i-ogranicenoj-provjeri-indirektnih-poreza",
        "title": "Pravilnik o kontroli i ograničenoj provjeri indirektnih poreza",
        "gazette": "Službeni glasnik BiH 68/16, 84/24",
        "law": "Zakon o sistemu indirektnog oporezivanja u BiH čl. 14; Zakon o postupku indirektnog oporezivanja čl. 88–91",
        "url": SL + "05gg8I2EKnc=",
        "start": "Na osnovu člana 14. Zakona o sistemu indirektnog oporezivanja",
        "end": "Broj UO 02-02-101/14",
        "notes": [
            "Bylaw of the Governing Board of the Indirect Taxation Authority under Zakon o sistemu indirektnog "
            "oporezivanja u Bosni i Hercegovini čl. 14 (limited checks under Zakon o postupku indirektnog oporezivanja "
            "čl. 88–91, and tax control), adopted at its 12th session on 2 September 2016. Službeni glasnik BiH 68/16 "
            "(13. 9. 2016).",
            STATE_SOURCE,
            "Not an official consolidated text: 68/16 with the Pravilnik o izmjenama i dopunama Pravilnika o kontroli i "
            "ograničenoj provjeri indirektnih poreza (Službeni glasnik BiH 84/24, 6. 12. 2024, Governing Board, 2 December "
            "2024; act page on sluzbenilist.ba) applied: čl. 6 replaced, a new st. 3 in čl. 12 (st. 3 and 4 renumbered 4 "
            "and 5 and reworded), words added in čl. 19 st. 2, čl. 23 st. 1 and čl. 35 st. 3. In čl. 19 st. 2 the words "
            "are put right after 'šef grupe za reviziju i kontrolu', as 84/24 čl. 3 says, before 'u regionalnom uredu'.",
            STATE_TOC.format("2016–2026 other than 84/24"),
        ],
        "amendments": [{"act": "84/24", "file": "84-24.html", "url": SL + "5qDnfmgbL40="}],
    },
    {
        "jurisdiction": "state",
        "slug": "pravilnik-o-primjeni-zakona-o-porezu-na-dodatu-vrijednost",
        "title": "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
        "gazette": VAT_GAZETTE,
        "law": "Zakon o porezu na dodatu vrijednost čl. 70; Zakon o sistemu indirektnog oporezivanja u BiH čl. 14",
        "url": UIO_VAT + "B/B-1-Pravilnik_o_primjeni_Zakona_o_PDV_9305-b.pdf",
        "start": "Na osnovu člana 70. Zakona o porezu na dodatu vrijednost",
        "end": "",
        "notes": VAT_NOTES,
        "layout": {"title_below": True},
        "sections": [("a) Redovni povrat PDV-a obveznicima PDV-a.", "čl. 89", "čl. 92"),
                     ("b) Povrat obveznicima PDV-a registrovanim u inostranstvu.", "čl. 93", "čl. 95"),
                     ("c) Povrat PDV-a stranim državljanima.", "čl. 96", "čl. 105")],
        "joins": ["(4) Rješenje kojim se utvrđuje obaveza plaćanja po posebnoj šemi",
                  "(1) Novosagrađenim građevinskim objektima, u smislu člana 4.",
                  "(1) Pored upotrebe dobara u vanposlovne svrhe navedenih u članu 5.",
                  "(1) Uobičajenom količinom poslovnih uzoraka",
                  "e) obavljanje drugih djelatnosti utvrđenih statutom",
                  "a) ispunjen CD-PDV 2, koji je sastavni dio ovog pravilnika",
                  "b) iznos paušalne naknade koju poreski obveznik iskaže",
                  "(2) Prijava PDV-a podnosi se na jedinstvenom obrascu",
                  "(1) Obveznici koji promet dobara i usluga naplaćuju gotovinski u skladu sa članovima"],
        "amendments": VAT_AMENDMENTS,
        "published": {"issue": "93/05", "date": "2005-12-30",
                      "source": "act list of Službeni glasnik BiH 93/05 on sluzbenilist.ba (gazette_toc.py, MH-294)"},
    },
    INCOME_ACT,
    EXCISE_ACT,
    STAMPS_ACT,
    REGISTRATION_ACT,
    FBIH_ID_ACT,
    UREDBA_ACT,
    PROFIT_ACT,
    COLLECTION_ACT,
    OPINIONS_ACT,
    REFUND_ACT,
    CERTIFICATES_ACT,
    UNIFIED_SYSTEM_ACT,
    TRAVEL_ACT,
    fbih_act(
        "pravilnik-o-transfernim-cijenama",
        "Pravilnik o transfernim cijenama",
        "Službene novine Federacije BiH 67/16, 92/24",
        "Zakon o porezu na dobit (FBiH)",
        PUFBIH + "ae0c4-pravilnik-o-transfernim-cijenama-preciscen-tekst.pdf",
        "I. OSNOVNE ODREDBE", "Broj 05-02-5188/16",
        [
            "Bylaw of the Federal Minister of Finance on transfer prices (Zakon o porezu na dobit (FBiH)), August 2016 "
            "(Broj 05-02-5188/16); in force on the day after publication, čl. 71–74 and 91 applied from 1 January 2018 "
            "(čl. 97).",
            "ANEX I (instructions for the annual report CBC-901) and the forms TP-900, TP-902 and CBC-901 printed after "
            "čl. 97 are not ingested.",
            "The formulas in čl. 14, 17, 23 and 26 are printed in the PDF as mathematical italic letters (U+1D400–1D7FF) "
            "laid out as fractions; the letters are mapped to plain ones (NFKC) and each formula's lines are kept in "
            "the order the PDF draws them, so a fraction's numerator and denominator follow each other on one line. "
            "Read them against the source PDF.",
            "Compared (MH-295) provision by provision with the Tax Administration's copies of 67/16 (Bosnian and Croatian "
            "files, the same text) and of 92/24: the consolidation prints 67/16 word for word, with 92/24 čl. 1 and 2 "
            "(čl. 70 st. 2, čl. 91 st. 3 and 4) applied as that act says, except in three places, corrected to 67/16 "
            "(edits in scripts/corpus/amendments/fbih-pravilnik-o-transfernim-cijenama.json): čl. 2 st. 1 ends '(u daljem "
            "tekstu: Zakon)' with no full stop (the consolidation adds one); čl. 3 tač. 9) reads 'smatra da je vlasni "
            "nematerijalne/materijalne imovine' in both copies of 67/16 (the consolidation corrects the slip to "
            "'vlasnik'; kept as 67/16 prints it); čl. 73 'finansijskoj aktivnosti MPL-a' (the consolidation 'MPLa'). "
            "Not compared: the formulas of čl. 14, 17 and 26, whose letters the text layer of the 67/16 PDF drops (it "
            "keeps only 'ℎ', 'š', 'č', 'ž' and the signs, which agree with the consolidation's formulas); and line breaks "
            "inside paragraphs. The consolidation stays the text because its formulas are legible.",
            FBIH_TOC.format("67/16 and 92/24 and nothing else of this title"),
        ],
        [],
        replace_lines=[
            ("IV. POSTUPAK DOKAZIVANJAA.", "IV. POSTUPAK DOKAZIVANJA",
             "the letter of the sub-title 'A. Dokumentacija' is drawn at the end of the chapter title"),
            ("Dokumentacija", "A. Dokumentacija", "that letter put back before the sub-title"),
            ("Princip van dohvata ruke", "A. Princip van dohvata ruke",
             "the consolidation drops the letter; the Tax Administration's copy of 67/16 prints 'III. UTVRĐIVANJE "
             "TRANSFERNIH CIJENAA.' over 'Princip van dohvata ruke', the letter drawn at the end of the chapter title"),
        ],
        math=True,
        amendments=[  # the acts the corrections are checked against (MH-295)
            {"act": "67/16", "file": "67-16.pdf", "url": PUFBIH + "24bd8-pravilnik-o-transfernim-cijenama.pdf"},
            {"act": "92/24", "file": "92-24.pdf",
             "url": PUFBIH + "80e33-pravilnik-o-izmjenama-pravilnika-o-transfernim-cijenama-92-24.pdf"},
        ],
    ),
    fbih_act(
        "pravilnik-o-poreznoj-rezidentnosti",
        "Pravilnik o poreznoj rezidentnosti",
        "Službene novine Federacije BiH 33/22, 89/22, 21/24",
        "Zakon o porezu na dohodak (FBiH), Zakon o porezu na dobit (FBiH)",
        PUFBIH + "6a572-pravilnik-o-poreznoj-rezidentnosti-33-22.pdf",
        "I. OSNOVNE ODREDBE", "Broj 05-02-2-2805/22",
        [
            "Bylaw of the Federal Minister of Finance on tax residence (for the double taxation treaties and other "
            "purposes; Zakon o porezu na dohodak (FBiH) čl. 2, Zakon o porezu na dobit (FBiH)), April 2022 (Broj "
            "05-02-2-2805/22); in force on the eighth day after publication, applied from 1 June 2022 (čl. 35). It "
            "repealed the Pravilnik o izdavanju potvrde o rezidentnosti (15/14; čl. 34).",
            "Not an official consolidated text: 33/22 with 89/22 and 21/24 applied by scripts/corpus/tax_bylaws.py "
            "(amend.py; MH-295), both from the Tax Administration's copies (PDF with a text layer, same API entry, field "
            "'dopune'; source_urls). Until MH-295 the act was the Tax Administration's unofficial consolidation "
            "(" + RESIDENCE_CONSOLIDATION + "); compared with it provision by provision, its text outside the amended "
            "provisions is that of 33/22, but it is wrong in three amended places, so the act was rebuilt: čl. 1 st. 2 "
            "lists COR-102 (A) and (B) and leaves out COR-102 (C), which 21/24 čl. 1 adds; čl. 20 prints st. (5) as '5)' "
            "inside st. (4), so the paragraphs after it are numbered one lower than their label; and the last words of "
            "čl. 22 st. 8 as 89/22 čl. 6 left it ('GPD-1051).') stood on a line of their own, which the splitter took for "
            "the division title of čl. 23–30.",
            "The heading 'Član 7.' is missing from the source: the Tax Administration's copy of 33/22 (both its "
            "'Bosnian' and 'Croatian' files) and its consolidated text go from čl. 6 to the title of chapter III and the "
            "article title '(Određivanje rezidentnosti fizičkih lica)' and then to čl. 8. The heading 'Član 7.' is "
            "inserted above that article title (insert_before).",
            "Readings (MH-295): 89/22 čl. 4 (čl. 20 st. 2 shortened, st. 3 and 4 inserted, st. 3–5 renumbered) is not "
            "carried out, since 21/24 čl. 2 replaced the whole of čl. 20. 21/24 čl. 1 replaces in čl. 1 st. 2 the forms "
            "'Potvrda o rezidentnosti fizičkih lica (Obrazac COR-102) i Potvrda o rezidentnosti pravnih lica (Obrazac "
            "COR-104)', which st. 2 names apart (with ZCOR-103 between them), by six new forms: the three COR-102 forms "
            "are put where COR-102 stood and the three COR-104 forms where COR-104 stood. Its replacement of the forms "
            "ZCOR-101 and ZCOR-103 and of the instructions of Anex 1 and 2 by new ones changes no words of the text, nor "
            "does 89/22 čl. 1 (new forms and instructions). 33/22 prints čl. 25 st. 2 as '2)' (no opening bracket); kept.",
            "Not ingested: the forms and the annexes with instructions (Anex 1–4 of 33/22, as replaced by 89/22 and "
            "21/24), and the amending acts' own final articles on entry into force.",
            FBIH_TOC.format("33/22, 89/22, 21/24 and nothing else of this title"),
        ],
        [],
        source=FBIH_ORIGINAL_SOURCE.format("33/22", "Z3 - Porez na dohodak"),
        consolidated=False,
        amendments=[
            {"act": "89/22", "file": "89-22.pdf",
             "url": PUFBIH + "37c2e-pravilnik-o-izmjenama-i-dopunama-pravilnika-poreznoj-rezidentnosti-89-22.pdf"},
            {"act": "21/24", "file": "21-24.pdf",
             "url": "https://pufbih.ba/v1/public/upload/zakoni/762a3-pravilnik-o-izmjenama-i-dopunama-pravilnika-o-"
                    "poreznoj-rezidentnosti-21-24.pdf"},
        ],
        joins=["(1) Ovim pravilnikom uređuje se postupak utvrđivanja rezid",
               "Zahtjev za izdavanje potvrde o rezidentnosti fizičkih lica (Obrazac ZCOR",
               "d) Zakon o porezu na dohodak - Zakon"],
        insert_before=[("(Određivanje rezidentnosti fizičkih lica)", "Član 7.")],
    ),
    {
        "jurisdiction": "fbih",
        "slug": "pravilnik-o-poreznim-prijavama",
        "title": "Pravilnik o poreznim prijavama",
        "gazette": "Službene novine Federacije BiH 36/24",
        "law": "Zakon o Poreznoj upravi Federacije BiH",
        "url": PUFBIH + "015d9-pravilnik-o-poreznim-prijavama.pdf",
        "start": "I. UVODNE ODREDBE",
        "end": "Broj 05-02-2-1448/24-1",
        "preamble_start": "",
        "also": [],
        "notes": [
            "Bylaw of the Federal Minister of Finance on tax returns and electronic filing with the Tax Administration "
            "(Zakon o Poreznoj upravi Federacije BiH), May 2024 (Broj 05-02-2-1448/24-1); in force on the eighth day "
            "after publication (čl. 38). The Tax Administration marks the earlier Pravilnik o postupku podnošenja "
            "poreznih prijava (66/02 … 87/20) 'nije u primjeni'.",
            "Text: the Tax Administration of FBiH's copy of 36/24 (PDF with a text layer, listed by its API, " + PUFBIH_API
            + "; not the gazette page, which needs a subscription; not compared with it). The Tax Administration lists "
            "no amendment.",
            "The source prints čl. 22 twice, word for word, at the foot of one page and the top of the next; the second "
            "copy is dropped (drop_repeat).",
            FBIH_TOC.format("36/24 and no amending act of this title"),
        ],
        "drop_repeat": [("Član 22.", 4)],
    },
    rs_act(
        "pravilnik-o-amortizaciji-stalnih-sredstava-u-poreske-svrhe",
        "Правилник о амортизацији сталних средстава у пореске сврхе",
        "Službeni glasnik Republike Srpske 96/17", "Zakon o porezu na dobit (RS) čl. 12a st. 8",
        "20220121164907", RS_MF_PAO + "%D0%9F%D1%80%D0%B0%D0%B2%D0%B8%D0%BB%D0%BD%D0%B8%D0%BA%20%D0%BE%20%D0%B0%D0%BC"
        "%D0%BE%D1%80%D1%82%D0%B8%D0%B7%D0%B0%D1%86%D0%B8%D1%98%D0%B8%20%D1%81%D1%82%D0%B0%D0%BB%D0%BD%D0%B8%D1%85%20"
        "%D1%81%D1%80%D0%B5%D0%B4%D1%81%D1%82%D0%B0%D0%B2%D0%B0%20%D1%83%20%D0%BF%D0%BE%D1%80%D0%B5%D1%81%D0%BA%D0%B5"
        "%20%D1%81%D0%B2%D1%80%D1%85%D0%B5%20%D0%A1%D0%93%20%D0%A0%D0%A1%2096-17.pdf",
        "На основу члана 12а. став 8. Закона о порезу на добит", "Број: 06.05/020-2367/17",
        [
            "Bylaw of the RS Minister of Finance under Zakon o porezu na dobit (RS) čl. 12a st. 8 (94/15, 1/17) "
            "(depreciation of fixed assets for tax purposes), 13 October 2017; in force on the eighth day after "
            "publication (čl. 11). Službeni glasnik Republike Srpske 96/17 pp. 11–12. It repealed the Правилник о "
            "примјени годишњих амортизационих стопа (47/16; čl. 10).",
            "The form ОА (Прилог, čl. 9) is not ingested.",
            "It rests on čl. 12 and 12a of the law as worded by 1/17; the law was later amended (58/19, 48/24, 114/25), "
            "and whether those amendments call for a new rulebook was not checked.",
        ],
    ),
    rs_act(
        "pravilnik-o-transfernim-cijenama-i-metodama-za-njihovo-utvrdjivanje",
        "Правилник о трансферним цијенама и методама за њихово утврђивање",
        "Službeni glasnik Republike Srpske 47/16", "Zakon o porezu na dobit (RS) čl. 35",
        "20220120131448", RS_MF_PAO + "%D0%9F%D1%80%D0%B0%D0%B2%D0%B8%D0%BB%D0%BD%D0%B8%D0%BA%20%D0%BE%20%D1%82%D1%80"
        "%D0%B0%D0%BD%D1%81%D1%84%D0%B5%D1%80%D0%BD%D0%B8%D0%BC%20%D1%86%D0%B8%D1%98%D0%B5%D0%BD%D0%B0%D0%BC%D0%B0%20"
        "%D0%B8%20%D0%BC%D0%B5%D1%82%D0%BE%D0%B4%D0%B0%D0%BC%D0%B0%20%D0%B7%D0%B0%20%D1%9A%D0%B8%D1%85%D0%BE%D0%B2%D0"
        "%BE%20%D1%83%D1%82%D0%B2%D1%80%D1%92%D0%B8%D0%B2%D0%B0%D1%9A%D0%B5%20%D0%A1%D0%93%20%D0%A0%D0%A1%2047-16.pdf",
        "На основу члана 35. Закона о порезу на добит", "Број: 06.05/020-1323/16",
        [
            "Bylaw of the RS Minister of Finance under Zakon o porezu na dobit (RS) čl. 35 (94/15) (transfer prices "
            "and methods for determining them), 2016. Službeni glasnik Republike Srpske 47/16 (gazette number from the "
            "Ministry's file name; the page header printed in the PDF is the page number only).",
            "Article titles are printed above the article headings ('Трансакције' above 'Члан 2.'; split_articles "
            "with title_above).",
            "The two-column layout draws the head of a form (the annual return of controlled transactions, 'Годишња "
            "пријава контролисаних трансакција с повезаним лицима', its table of loans from related persons) inside "
            "čl. 11 st. 3; those lines are dropped (from 'Назив пореског обвезника Адреса сједишта' to the form's column "
            "numbers '12 3 4 5 678 9 10'), and the form is not ingested.",
            "Kept as published: čl. 11 has two paragraphs numbered (4).",
        ],
        layout={"title_above": True},
        drop=[("Назив пореског обвезника Адреса сједишта", "дијаном распона")],
        joins=["(3) У случају када је релевантни финансијски индикатор, који је изведен"],
        corrections=[("са ме- дијаном", "са медијаном", "a word hyphenated at the foot of a column")],
    ),
    rs_act(
        "pravilnik-o-uslovima-i-nacinu-oporezivanja-porezom-po-odbitku",
        "Правилник о условима и начину опорезивања порезом по одбитку",
        "Službeni glasnik Republike Srpske 115/17", "Zakon o porezu na dobit (RS) čl. 52 st. 4",
        "20191017061625", RS_MF + "Documents/%D0%9F%D1%80%D0%B0%D0%B2%D0%B8%D0%BB%D0%BD%D0%B8%D0%BA%20%D0%BE%20%D1%83"
        "%D1%81%D0%BB%D0%BE%D0%B2%D0%B8%D0%BC%D0%B0%20%D0%B8%20%D0%BD%D0%B0%D1%87%D0%B8%D0%BD%D1%83%20%D0%BE%D0%BF%D0"
        "%BE%D1%80%D0%B5%D0%B7%D0%B8%D0%B2%D0%B0%D1%9A%D0%B0%20%D0%BF%D0%BE%D1%80%D0%B5%D0%B7%D0%BE%D0%BC%20%D0%BF%D0"
        "%BE%20%D0%BE%D0%B4%D0%B1%D0%B8%D1%82%D0%BA%D1%83%20%D0%A1%D0%93%20%D0%A0%D0%A1%20115_17.pdf",
        "На основу члана 52. став 4. Закона о порезу на добит", "Број: 06.05/020-3162/17",
        [
            "Bylaw of the RS Minister of Finance under Zakon o porezu na dobit (RS) čl. 52 st. 4 (94/15, 1/17) "
            "(withholding tax), December 2017. Službeni glasnik Republike Srpske 115/17 (23. 12. 2017).",
            "The forms (Прилог 1, Образац 10 / Form 10, and the others after the signature) are not ingested.",
        ],
        corrections=[(" 23.12.2017. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 115 35", "",
                      "the running header of p. 35, which the PDF draws at the end of čl. 4 tač. 4")],
    ),
    rs_act(
        "pravilnik-o-uslovima-nacinu-i-postupku-ostvarivanja-prava-na-oporezivanje-dohotka-iz-stranih-izvora",
        "Правилник о условима, начину и поступку остваривања права на опорезивање дохотка из страних извора",
        "Službeni glasnik Republike Srpske 98/15", "Zakon o porezu na dohodak (RS) čl. 46 st. 7",
        "20220120124720", RS_MF_PAO + "%D0%9F%D1%80%D0%B0%D0%B2%D0%B8%D0%BB%D0%BD%D0%B8%D0%BA%20%D0%BE%20%D1%83%D1%81"
        "%D0%BB%D0%BE%D0%B2%D0%B8%D0%BC%D0%B0%2c%20%D0%BD%D0%B0%D1%87%D0%B8%D0%BD%D1%83%20%D0%B8%20%D0%BF%D0%BE%D1%81"
        "%D1%82%D1%83%D0%BF%D0%BA%D1%83%20%D0%BE%D1%81%D1%82%D0%B2%D0%B0%D1%80%D0%B8%D0%B2%D0%B0%D1%9A%D0%B0%20%D0%BF"
        "%D1%80%D0%B0%D0%B2%D0%B0%20%D0%BD%D0%B0%20%D0%BE%D0%BF%D0%BE%D1%80%D0%B5%D0%B7%D0%B8%D0%B2%D0%B0%D1%9A%D0%B0"
        "%20%D0%B4%D0%BE%D1%85%D0%BE%D1%82%D0%BA%D0%B0%20%D0%B8%D0%B7%20%D1%81%D1%82%D1%80%D0%B0%D0%BD%D0%B8%D1%85%20"
        "%D0%B8%D0%B7%D0%B2%D0%BE%D1%80%D0%B0%20%D0%A1%D0%93%20%D0%A0%D0%A1%2098-15.pdf",
        "На основу члана 46. став 7. Закона о порезу на доходак", "Број: 06.05/020-2712/15",
        [
            "Bylaw of the RS Minister of Finance under Zakon o porezu na dohodak (RS) čl. 46 st. 7 (60/15) (taxation "
            "of a qualified investor's income from foreign sources), 24 November 2015; in force on the eighth day after "
            "publication (čl. 10). Službeni glasnik Republike Srpske 98/15 (1. 12. 2015) p. 2.",
            "The gazette's masthead, which the PDF draws between the enacting sentence and the title, is dropped "
            "(from 'СЛУЖБЕНИ ГЛАСНИК' to the title 'ПРАВИЛНИК').",
        ],
        drop=[("СЛУЖБЕНИ ГЛАСНИК", "ПРАВИЛНИК")],
        corrections=[(" 1.12.2015. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 98 3", "",
                      "the running header of p. 3, which the PDF draws at the end of čl. 6 st. 1 tač. 1")],
    ),
    RS_EXEMPTIONS_ACT,
    RS_PROFIT_FORMS_ACT,
    RS_BOOKS_ACT,
    RS_INVENTORY_LOSS_ACT,
    RS_MARKET_ACT,
    RS_COPYRIGHT_ACT,
    RS_RETURNS_ACT,
    RS_TAX_BOOKKEEPING_ACT,
]


def unique(act: dict, lines: list[str], test, what: str) -> int:
    hits = [i for i, line in enumerate(lines) if test(line)]
    if len(hits) != 1:
        raise SystemExit(f"{act['slug']}: {what} matches {len(hits)} lines")
    return hits[0]


def prepare_lines(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The act's lines after the cut and every listed correction, and the notes recording them."""
    raw = lb.source(act, offline)   # kept in raw/ also when the act is read from its transcription
    # a scan without a text layer is read from its transcription, one line per paragraph (RS 17/24, MH-317)
    lines = act["transcription"].split("\n") if act.get("transcription") else lb.text_lines(act, raw)
    notes = []
    for first, until, before, why in act.get("move", []):   # a block the source draws out of place (MH-298)
        a = unique(act, lines, lambda line: line.startswith(first), f"move {first!r}")
        b = next((i for i in range(a + 1, len(lines)) if lines[i].startswith(until)), None)
        if b is None:
            raise SystemExit(f"{act['slug']}: move end {until!r} not found")
        block, lines = lines[a:b], lines[:a] + lines[b:]
        c = unique(act, lines, lambda line: line.startswith(before), f"move before {before!r}")
        lines[c:c] = block
        notes.append(f"Lines from '{first}' to the line before '{until}' moved before '{before}' ({why}).")
    lines = lb.cut(act, lines)
    if act.get("drop_pattern"):
        dropped = [line for line in lines if act["drop_pattern"].match(line)]
        lines = [line for line in lines if not act["drop_pattern"].match(line)]
        if dropped:
            notes.append(f"Dropped {len(dropped)} line(s) of footnotes on the dates of the amending acts, which the "
                         f"source prints at the foot of a page and pdf_text.py leaves in the text: "
                         + " / ".join(dropped) + ".")
    for heading, count in act.get("drop_repeat", []):
        hits = [i for i, line in enumerate(lines) if line == heading]
        if len(hits) != 2 or lines[hits[0]:hits[0] + count + 1] != lines[hits[1]:hits[1] + count + 1]:
            raise SystemExit(f"{act['slug']}: drop_repeat {heading!r} does not find two equal blocks")
        del lines[hits[1]:hits[1] + count + 1]
    for old, new, why in act.get("replace_lines", []):
        i = unique(act, lines, lambda line: line == old, f"replace_lines {old!r}")
        lines[i:i + 1] = new.split("\n") if new else []
        notes.append(f"Line '{old}' replaced by '{new}' ({why})." if new else f"Line '{old}' dropped ({why}).")
    if act.get("math"):  # mathematical italic letters of the formulas → plain letters
        lines = ["".join(unicodedata.normalize("NFKC", c) if 0x1D400 <= ord(c) <= 0x1D7FF else c for c in line)
                 for line in lines]
    for before, new in act.get("insert_before", []):
        i = unique(act, lines, lambda line: line == before, f"insert_before {before!r}")
        lines.insert(i, new)
    for title, _first, _last in act.get("sections", []):  # recorded as section titles after the split (build)
        i = unique(act, lines, lambda line: line == title, f"section {title!r}")
        del lines[i]
    for first in act.get("joins", []):
        i = unique(act, lines[:-1], lambda line: line.startswith(first), f"join {first!r}")
        lines[i:i + 2] = [lines[i] + " " + lines[i + 1]]
    continued = []   # lines the source breaks off a sentence, appended to the line above (MH-297)
    for entry in act.get("continuations", []):
        # a pattern, or (pattern, separator): "" glues a number broken at a hyphen, "\n" keeps a line of the paragraph
        # that the splitter would otherwise read as a division title (MH-298)
        pattern, sep = entry if isinstance(entry, tuple) else (entry, " ")
        hits = [i for i, line in enumerate(lines) if i and re.match(pattern, line)]
        if not hits:
            raise SystemExit(f"{act['slug']}: continuation {pattern!r} matches no line")
        for i in reversed(hits):
            continued.append(f"'{lines[i][:30]}'")
            lines[i - 1:i + 1] = [lines[i - 1] + sep + lines[i]]
    lines, joined = lb.join_continuations(lines, ROMAN_ITEM if act.get("roman_items") else None)
    if continued:
        notes.append(f"Lines appended to the line above (a sentence broken before a word that the splitter would read as "
                     f"a new line, paragraph or list item, {len(continued)}): " + "; ".join(reversed(continued)) + ".")
    joined += [f"'{first[:30]}' + the next line" for first in act.get("joins", [])]
    if joined:
        notes.append(f"Lines joined (a paragraph broken in the source, {len(joined)}): " + "; ".join(joined) + ".")
    for old, new, why in act.get("corrections", []):
        i = unique(act, lines, lambda line: old in line, f"correction {old!r}")
        lines[i] = lines[i].replace(old, new)
        notes.append(f"Corrected: '{old}' → '{new}' ({why}).")
    return lines, notes


def build(act: dict, offline: bool) -> None:
    lines, extra = prepare_lines(act, offline)
    notes = list(act["notes"]) + extra
    articles = split_articles(lines, preamble_start=act.get("preamble_start", act["start"]), **act.get("layout", {}))
    for title, first, last in act.get("sections", []):
        ids = [a["article"] for a in articles]
        for a in articles[ids.index(first):ids.index(last) + 1]:
            a["section"] = title
        notes.append(f"The sub-title '{title}' (over {first}–{last}) ends with a full stop, which the splitter reads as "
                     "text; it is recorded as those articles' section title.")
    for first, last, part, why in act.get("parts", []):   # division titles the splitter misreads (MH-297)
        ids = [a["article"] for a in articles]
        for a in articles[ids.index(first):ids.index(last) + 1]:
            a["part"] = part
        notes.append(f"Division title of {first}–{last} set to '{part}' ({why}).")
    if act.get("roman_items"):   # sub-items 'i)', 'ii)', … of a list: lines of the paragraph above (MH-298)
        for a in articles:
            merged: list[str] = []
            for p in a["paragraphs"]:
                if merged and ROMAN_ITEM.match(p):
                    merged[-1] += "\n" + p
                else:
                    merged.append(p)
            a["paragraphs"] = merged
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{act['slug']}: irregular article sequence: {problems}")
    if act.get("amendments"):
        log = lb.apply_amendments(act, articles, offline)
        notes.append("Amendments applied by scripts/corpus/tax_bylaws.py (amend.py, edits in scripts/corpus/amendments/"
                     f"{act['jurisdiction']}-{act['slug']}.json; every inserted text was found in the amending act): "
                     + "; ".join(log) + ".")
    meta = {
        "title": act["title"],
        "jurisdiction": act["jurisdiction"],
        "rank": "bylaw",
        "gazette": act["gazette"],
        "source_urls": [act["url"]] + act.get("also", []) + [a["url"] for a in act.get("amendments", [])],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": act.get("consolidated", False),
        "articles": count_articles(articles),
        "notes": notes,
    }
    if act.get("paragraphs_by_position"):   # corpus/README.md (MH-1554)
        meta["paragraphs_by_position"] = True
    if act.get("published"):   # first publication, read by scripts/lint for deadlines (MH-259)
        meta["published"] = act["published"]
    base = lb.folder(act)
    old = base / "meta.json"
    if old.exists():  # keep notes added by later stages (norms_partial)
        previous = json.loads(old.read_text(encoding="utf8"))
        for key in ("norms_partial",):
            if key in previous:
                meta[key] = previous[key]
    with (base / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{base.relative_to(ROOT)}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS], help="ingest one act")
    parser.add_argument("--list", action="store_true", help="print the prepared lines of each act and stop")
    args = parser.parse_args()
    for act in ACTS:
        if args.only and act["slug"] != args.only:
            continue
        if args.list:
            print("\n".join(prepare_lines(act, args.offline)[0]))
            continue
        build(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
