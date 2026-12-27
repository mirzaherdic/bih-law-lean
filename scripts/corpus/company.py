#!/usr/bin/env python3
"""Ingests the company laws (roadmap phase 4, company sweep, stage 1; MH-79).

  python3 scripts/corpus/company.py [--offline] [--only KEY]

  brcko-enterprises  Zakon o preduzećima Brčko distrikta Bosne i Hercegovine: the official consolidated text 49/11
                     (established by the Assembly's Legislative Commission) with 11/20 applied by amend.py; PDFs from
                     the Assembly's register.
  fbih-registration  Zakon o registraciji poslovnih subjekata u Federaciji Bosne i Hercegovine: 27/05 (PDF) from the
                     Government of FBiH's register of laws with 68/05, 43/09 and 63/14 (the register's Bosnian pages)
                     and 85/21 (the FBiH Parliament's adopted text) applied by amend.py.
  brcko-registration Zakon o registraciji poslovnih subjekata u Brčko distriktu Bosne i Hercegovine 11/20, PDF from the
                     Assembly's register.
  fbih-companies     Zakon o privrednim društvima (FBiH): 81/15 from the Government of FBiH's register of laws (HTML,
                     read with fbih_register.text_lines), whose lists drop every paragraph number and point label; the
                     labels are carried over line by line from the Bosnian copy the FBiH Securities Commission posts
                     (restore_labels, MH-301); 75/21 (the FBiH Parliament's adopted text) applied by amend.py.
  state-registration Okvirni zakon o registraciji poslovnih subjekata u Bosni i Hercegovini 42/04 (MH-304), never amended: the
                     Bosnian PDF of the courts' register of business entities (bizreg.pravosudje.ba).
  rs-registration    Zakon o registraciji poslovnih subjekata u Republici Srpskoj 67/13, 15/16, 84/19, 1/26 (MH-302), built
                     as the RS education and tax laws are, by rs_education.build: the National Assembly's adopted text
                     of 67/13 (legacy .doc, its Word list numbers lost) is checked word by word against the 67/13 gazette
                     page APIF posted (Wayback Machine; its letters read with shifted_cyrillic.py), which gives back the
                     paragraph numbers, and the three amending laws are applied by amend.py (RS_ACTS).
  rs-companies       Закон о привредним друштвима (RS) 127/08 with 58/09, 100/11, 67/13, 100/17, 82/19, 17/23 and 45/25
                     (MH-303), built the same way: the Assembly's Latin text is corrected to the gazette page (a YU
                     Cyrillic font), written in Cyrillic and compared with it again keeping case and punctuation; its
                     division and section titles are read by companies_outline.

fetch_act.py's splitter is used in-process, after corrections of the extracted lines, each written to meta.json
notes ("replace" and "join", fetch_act.prepare). The Brčko Zakon o preduzećima has a fourth division level
(PODODJELJAK, under ODJELJAK), and numbered titles under some PODODJELJAK ("1. NADLEŽNOST I OVLAŠTENJA SKUPŠTINE"),
which the splitter does not know (it has three levels): each PODODJELJAK title, with the numbered title under it, is
written as one title with its ODJELJAK ("ODJELJAK 5: ORGANI DIONIČKOG DRUŠTVA / PODODJELJAK 4: SKUPŠTINA / 2. SAZIVANJE
SKUPŠTINE"), the ODJELJAK title joined first where it is wrapped over two lines (fold_subsections). Edits of amending acts are in scripts/corpus/amendments/<jurisdiction>-<slug>.json.

restore_labels (MH-301) takes the text from one source and the paragraph numbers ("(1)") and point labels ("a)", "1)")
from another copy of the same text: both are split per article, the article's lines must correspond one to one (same
count, each pair at least 90% alike once labels, spaces and punctuation are set aside), and each line takes the label of
its counterpart. Any article that does not correspond stops the run; so does a difference in wording outside the
articles the act's "labels" entry lists, so its notes stay true.

--offline re-splits the originals already downloaded to corpus/<jurisdiction>/<slug>/raw/ (the labelled copy is saved
there as labels-<name>).
"""
import argparse
import datetime as dt
import difflib
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import amend  # noqa: E402
from fetch_act import (ROOT, check_sequence, count_articles, download, lines_of, prepare, raw_name,  # noqa: E402
                       split_articles)
from tax import BRCKO_LETTERHEAD, brcko_page, brcko_url, split_lines  # noqa: E402
import fbih_register  # noqa: E402
import fetch_act  # noqa: E402
from property import BILLS, BILLS_2026, COURT, COURT_SOURCE  # noqa: E402
import rs_education  # noqa: E402

BRCKO_ENTERPRISES = "Zakon o preduzec-ima Brc--ko Distrikta BiH"
BRCKO_REGISTRATION = "Zakon o registraciji poslovnih subjekata"

FBIH_REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"
BIZREG = "https://bizreg.pravosudje.ba/i/htmldb/dokumenti/"
FBIH_PARLIAMENT = "https://parlamentfbih.gov.ba/v2/userfiles/file/"

BRCKO_CHECKED = ("The Assembly's register (folder '{folder}', checked 2026-12-15) lists no later amending act; the "
                 "Brčko gazette's act lists are not on a free official site, so that is the only check.")

ACTS = {
    "brcko-enterprises": {
        "url": brcko_url(BRCKO_ENTERPRISES, "000 49-11 Zakon o preduzec-ima Brc--ko distrikta BiH, prec--is--c-en "
                                            "tekst.pdf"),
        "page": brcko_page(BRCKO_ENTERPRISES),
        "amendment_urls": [brcko_url(BRCKO_ENTERPRISES, "010B11-20 Zakon o izmjenama i dopuni Zakona o preduzecima "
                                                        "Brcko distrikta BiH.pdf")],
        "jurisdiction": "brcko",
        "slug": "zakon-o-preduzecima-brcko-distrikta-bosne-i-hercegovine",
        "title": "Zakon o preduzećima Brčko distrikta Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 49/11, 11/20",
        "consolidated": False,
        "start": "DIO 1: OPĆE ODREDBE",
        "subsections": True,
        "layout": {"title_above": True},
        "join": [
            "(5) Član koji namjerava da proda svoj udio prvo će pismeno ponuditi udio",
            "(1) Članu koji je u zakašnjenju sa uplatom osnovnog uloga ili njegovog dijela",
            "Dioničari čiji je prigovor na promjenu oblika evidentiran u zapisniku",
            "(3) Kancelarija za privatizaciju Brčko distrikta Bosne i Hercegovine dostavit",
        ],
        "replace": [],
        "edits": "brcko-zakon-o-preduzecima-brcko-distrikta-bosne-i-hercegovine.json",
        "notes": [
            "Text: Službeni glasnik Brčko distrikta BiH 49/11, the consolidated text ('prečišćeni tekst') of the law "
            "11/01 with the amending acts 10/02, 14/02, 1/03, 8/03, 4/04, 19/07 and 34/07, established by the "
            "Assembly's Legislative Commission on 29 November 2011 (PDF with a text layer from the Assembly's "
            "register). The Commission's enacting lines above the title are left out. The earlier amending acts "
            "are in the same folder and were not compared with the consolidated text.",
            "Not an official consolidated text as a whole: the Zakon o izmjenama i dopuni Zakona o preduzećima Brčko "
            "distrikta BiH (11/20; in force on the eighth day after publication, applied from 1. 1. 2021) is applied "
            "by amend.py from its Assembly PDF: čl. 4 st. 1 and čl. 9 st. 5 replaced, čl. 9 st. 6 added, čl. 10, 11 "
            "and 12 deleted (kept as '(brisano)'), the title of the registration act in čl. 18 st. 1 replaced, čl. 343 "
            "st. 1 and čl. 373 st. 1 replaced. Its čl. 9 (entry into force) is not part of the law's text. 11/20 čl. 1 "
            "closes the quotation of the new čl. 4 st. 1 before the full stop ('… Bosne i Hercegovine“.'); the full stop "
            "is kept as the paragraph's own. 11/20 čl. 6 quotes the words it replaces in čl. 18 st. 1 as 'Brčko "
            "distrikta'; 49/11 prints 'Brčko dsitrikta', which is what was replaced.",
            "Kept as published in 49/11: čl. 135 st. 2 ends without a full stop; čl. 148 numbers its paragraphs (4) "
            "to (7) (the consolidation's numbering; the text has no paragraphs (1) to (3)); čl. 422 has one "
            "paragraph and no number. Paragraphs carry a second sentence on its own line in several articles "
            "(čl. 83, 95, 128, …), kept as a line of the paragraph.",
            "Division titles: DIO, GLAVA, ODJELJAK and PODODJELJAK; a PODODJELJAK is recorded with its ODJELJAK in "
            "one title ('ODJELJAK 5: ORGANI DIONIČKOG DRUŠTVA / PODODJELJAK 2: NADZORNI ODBOR'), and so is a numbered "
            "title under a PODODJELJAK ('… / PODODJELJAK 4: SKUPŠTINA / 1. NADLEŽNOST I OVLAŠTENJA SKUPŠTINE').",
            BRCKO_CHECKED.format(folder=BRCKO_ENTERPRISES),
        ],
    },
    "fbih-registration": {
        "url": FBIH_REGISTER + "2005/zakoni/16bos.pdf",
        "page": FBIH_REGISTER + "2005/zakoni%20registar%202005.htm",
        "amendment_urls": [FBIH_REGISTER + "2005/zakoni/37bos.htm", FBIH_REGISTER + "2009/zakoni/29bos.htm",
                           FBIH_REGISTER + "2014/zakoni/26.htm",
                           FBIH_PARLIAMENT + "Usvojeni%20materijali_2021/"
                           "Zak_o%20izmj_%20i%20dop_%20Zak_%20o%20reg_%20poslovnih_sub_%20bos.pdf",
                           BILLS + "Zakon%20o%20izmjenama%20zakona%20o%20registraciji%20poslovnih%20subjekata_bos.pdf",
                           BILLS_2026 + "prijedlog-zakona-regposlsubjekata-h_1769781062.pdf"],
        "jurisdiction": "fbih",
        "slug": "zakon-o-registraciji-poslovnih-subjekata-u-federaciji-bosne-i-hercegovine",
        "title": "Zakon o registraciji poslovnih subjekata u Federaciji Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 27/05, 68/05, 43/09, 63/14, 32/19 (presuda Ustavnog suda FBiH), 85/21",
        "consolidated": False,
        "start": "I - OPĆE ODREDBE",
        "layout": {"title_below": True},
        "join": ["Ovim Zakonom, u skladu sa Okvirnim zakonom o registraciji"],
        "replace": [(line, "") for line in ["PREDSJEDAVAJUĆI PREDSJEDAVAJUĆI", "DOMA NARODA PREDSTAVNIČKOG DOMA",
                                            "PARLAMENTA FEDERACIJE BIH PARLAMENTA FEDERACIJE BIH",
                                            "Slavko Matić Muhamed Ibrahimović"]],
        "edits": "fbih-zakon-o-registraciji-poslovnih-subjekata-u-federaciji-bosne-i-hercegovine.json",
        "notes": [
            "Text: the Government of FBiH's register of laws (fbihvlada.gov.ba, 'Hronološki registar zakona' 2005; "
            "scripts/corpus/fbih_register.py), Bosnian text of the law as published in Službene novine Federacije BiH "
            "27/05, a PDF with a text layer (not the gazette page). The signatures after čl. 86 are left out.",
            "Not an official consolidated text: the four amending acts are applied by amend.py. 68/05, 43/09 and 63/14 "
            "are read on the same register (its Bosnian pages: 68/05 2005/zakoni/37bos.htm, 43/09 2009/zakoni/29bos.htm, "
            "63/14 2014/zakoni/26.htm); 85/21 from the FBiH Parliament's PDF of the law as adopted (Usvojeni "
            "materijali_2021; the Government's 2021 register does not list it, and its old server 80.65.161.138 does "
            "not answer), not the gazette page. 68/05 čl. 1 replaces the words in čl. 86 ('istekom roka od 60 dana …' by 'kada se za to steknu "
            "tehnički uvjeti, a najkasnije do 31. 12. 2006. godine.'; the quoted words end with a full stop, which "
            "replaces the sentence's own).",
            "43/09 states each change as words to add ('poslije riječi … dodaju riječi …') and then restates the "
            "provision ('Nakon izmjene … glasi'); the words are added as instructed. In čl. 13 tač. 8 and čl. 17–20 "
            "the instruction adds 'notarski obrađen'/'notarski obrađenog' after 'datum', and the restatement reads "
            "'datum notarski obrađenog akta', taken. The restatements also differ from the base text in words the "
            "instructions do not touch (čl. 22 'registrovanog', 'ovlašćenih'; čl. 48 st. 1 'Osnivači … osobno' for "
            "'Osnivač(i) … lično'); those are not taken. In čl. 48 st. 1 the new sentence is quoted without a full "
            "stop; one is added. 43/09 čl. 2, 7–11, 13 and 16 are not applied: 63/14 replaces the provisions they "
            "change as a whole (čl. 15; čl. 22; čl. 23–26 st. 1; čl. 28; čl. 31 st. 1).",
            "63/14 replaces čl. 15 (with its title), 22, 23 st. 1, 24 st. 1, 25 st. 1, 26 st. 1, 28 (with its title), 31 "
            "st. 1, 42 and 74 (with its title), inserts čl. 15a and 32a, deletes čl. 51 (kept as '(brisano)'), adds "
            "čl. 39 st. 7 and čl. 84 st. 2 (st. 2 becoming st. 3), and deletes the words 'notarski obrađena' and "
            "'notarski obrađen(og)' that 43/09 inserted in many provisions. Where 63/14 čl. 10 deletes 'notarski "
            "obrađen' in čl. 29 tač. 5, the text after 43/09 reads 'notarski obrađena odluka'; the whole words "
            "'notarski obrađena' are deleted. Its replacement texts are taken from the register page, whose lines "
            "break inside sentences; the breaks are not kept. Kept as on the page: čl. 74 st. 3 'dostavljana', st. 6 "
            "'po poslovnog subjekta'; čl. 15a st. 1 tač. 7 'lica koje lično odgovaraju'.",
            "85/21 (in force the day after publication, applied from 1. 9. 2021) replaces čl. 3, 7, 10, 48, 49, 50, 59, "
            "60, 74, 76, 78, 82 and 84, inserts čl. 10a and 49a, replaces čl. 4 st. 1 tač. 8, čl. 68 st. 3 and čl. 81 st. 2, "
            "adds čl. 8 st. 9–12 and čl. 22 st. 1 tač. 10 (tač. 10 becoming tač. 11), adds 'posebnim' in čl. 5 st. 1 and "
            "'internet stranici registarskog suda' in čl. 73 st. 1. Its čl. 23 (deadlines for the bylaws) and čl. 24 "
            "(entry into force) are not part of the law's text. Its new titles are printed in parentheses; they are "
            "recorded without them, as 27/05 prints its titles; where the title of a replaced article is unchanged it "
            "stays. 85/21 quotes čl. 50, 74 and 82 without a closing quotation mark (the text runs to the next article "
            "of the amending act). In čl. 73 st. 1 the words are added right after the gazette's name, as instructed "
            "('… u «Službenim novinama Federacije BiH» internet stranici registarskog suda i na oglasnoj tabli suda'); "
            "no comma is added.",
            "The act lists of Službene novine FBiH 2005–2026 (gazette_toc.py; issues 2012/072, 2018/090, 2019/059, "
            "2019/061, 2022/004–005 and 2025/071 list no act and stay unchecked) show these four amending acts and no "
            "other (checked 2026-12-15).",
            COURT + "čl. 29 tač. 2 in the words 'notarski obrađen', tač. 3 in the words 'notarski utvrđen', and čl. 36 st. 1 in "
            "the words 'notarski obrađene' are not in conformity with the FBiH Constitution. The other provisions that ask for a "
            "notarial deed stand: the judgment did not name them." + COURT_SOURCE,
        ],
    },
    "brcko-registration": {
        "url": brcko_url(BRCKO_REGISTRATION, "02B11-20 Zakon o registraciji poslovnih subjekata Brcko distrikta "
                                             "BiH.pdf"),
        "page": brcko_page(BRCKO_REGISTRATION),
        "jurisdiction": "brcko",
        "slug": "zakon-o-registraciji-poslovnih-subjekata-u-brcko-distriktu-bosne-i-hercegovine",
        "title": "Zakon o registraciji poslovnih subjekata u Brčko distriktu Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 11/20",
        "consolidated": False,
        "start": "I - OPŠTE ODREDBE",
        "layout": {},
        "join": [
            "Ovim zakonom, u skladu s Okvirnim zakonom o registraciji poslovnih subjekata",
            "Opći podaci o poslovnim subjektima, koje nadležni registarski sud unosi u Glavnu knjigu",
        ],
        "replace": [(line, "") for line in BRCKO_LETTERHEAD],
        "notes": [
            "Text: the Assembly's PDF of the law as adopted on 11 March 2020 and published in Službeni glasnik Brčko "
            "distrikta BiH 11/20 (register file '02B11-20'); in force on the eighth day after publication, applied "
            "from 1. 1. 2021 (čl. 90). The Assembly's letterhead, printed at the top of some pages, is left out. It "
            "replaces the Zakon o registraciji poslovnih subjekata Brčko distrikta BiH 15/05 (čl. 89).",
            "Kept as published: čl. 66 numbers two paragraphs '(2)' (its paragraphs are (1), (2), (2), (3), (4)); "
            "čl. 49 st. 7, čl. 52 st. 1 and čl. 61 st. 5 end without a full stop; a second sentence printed on its "
            "own line inside a paragraph (čl. 2 tač. h, čl. 45 st. 2, čl. 63 st. 2) is kept as a line of it.",
            BRCKO_CHECKED.format(folder=BRCKO_REGISTRATION),
        ],
    },
    "state-registration": {
        "url": BIZREG + "bosanski/zakoni/1.Okvirni%20zakon%20o%20registraciji%20poslovnih%20subjekata%20u%20BiH,%2042_04,"
                        "%20BOS.pdf",
        "page": "https://bizreg.pravosudje.ba/pls/apex/f?p=186:20",
        "jurisdiction": "state",
        "slug": "okvirni-zakon-o-registraciji-poslovnih-subjekata-u-bosni-i-hercegovini",
        "title": "Okvirni zakon o registraciji poslovnih subjekata u Bosni i Hercegovini",
        "gazette": "Službeni glasnik BiH 42/04",
        "published": {"issue": "42/04", "date": "2004-09-10",
                      "source": "the issue page of Službeni glasnik BiH 42/04 on sluzbenilist.ba ('Broj 42/04 "
                                "10.9.2004.'; gazette_toc.py, MH-479)"},
        "consolidated": False,
        "start": "I - OPĆE ODREDBE",
        "end": "PS BiH broj 87 /04",
        "translate": ("ĉĈĊ", "čČđ"),
        "layout": {"title_above": True, "numbered_paragraphs": True},
        "join": ["1. Registar vode sudovi entiteta i Brčko Distrikta"],
        "replace": [("Supsidijarna društva Član 12.", "Supsidijarna društva\nČlan 12."),
                    ("Primjena Zakona Član 22.", "Primjena Zakona\nČlan 22.")],
        "text_replace": [("obliku. [tampana knjiga", "obliku. Štampana knjiga")],
        "notes": [
            "Framework law of the Parliamentary Assembly of BiH (House of Representatives 27 July 2004, House of Peoples "
            "29 July 2004; PS BiH broj 87/04), Službeni glasnik BiH 42/04; in force on the eighth day after publication, and "
            "to be published in the gazettes of the entities and Brčko District too (čl. 23); applied at the latest 180 "
            "days after its entry into force (čl. 22 st. 1). The entities and Brčko District regulate registration in "
            "accordance with it (čl. 13, 14, 17, 22).",
            "Text: the Bosnian PDF, with a text layer, among the laws posted on the courts' register of business entities "
            "(bizreg.pravosudje.ba, a judiciary domain), headed 'Službeni glasnik Bosne i Hercegovine br. 42/04'. It is a "
            "retyped copy, not the gazette page, which was not read: sluzbenilist.ba has no free act text of 2004 and its issue "
            "PDF needs a login (tried 2026-12-26). The enacting formula above čl. 1 and the signatures after čl. 23 are left "
            "out.",
            "Not used: the copy of the Foreign Investment Promotion Agency (FIPA, via the Wayback Machine). It prints 'ć' as "
            "'d', runs the definitions h) and i) of čl. 3 into one (losing the meaning of both), prints čl. 7 st. 3 twice, so "
            "that the paragraphs after it are numbered one too high, and drops the paragraph numbers of čl. 8.",
            "Compared on 2026-12-26 word by word with the FIPA copy (every difference is a slip or an abbreviation of that copy, or "
            "one of the differences named above) and with the register's Croatian PDF of the same act (the same "
            "paragraphs and items; it differs in the language edition's words).",
            "Kept as in the source: čl. 4 st. 1 tač. d 'članu 16.ovog zakona'; čl. 21 st. 3 'zakonima entiteta i Brčko Distrikt'; "
            "čl. 13 st. 3 'subjekata upisa'.",
            "Amendments: none in the act lists of Službeni glasnik BiH 2004–2026 (gazette_toc.py, MH-79), nor by title in those "
            "of 1996–2026 (MH-2299).",
        ],
    },
    "fbih-companies": {
        "url": FBIH_REGISTER + "2015/zakoni/12.html",
        "page": FBIH_REGISTER + "2015/zakoni%20registar%202015.htm",
        "register_html": True,
        "labels": {"url": "https://www.komvp.gov.ba/dokument/132",
                   "page": "https://www.komvp.gov.ba/legislativa/zakoni-i-propisi/zakon-o-privrednim-drustvima",
                   "differ": ["čl. 69", "čl. 247", "čl. 266", "čl. 300", "čl. 312", "čl. 356"]},
        "amendment_urls": [FBIH_PARLIAMENT + "Usvojeni%20materijali_2021/"
                           "Zakon%20o%20izmj%20i%20dop%20Zakona%20o%20privrednim%20drustvima-bos.pdf"],
        "jurisdiction": "fbih",
        "slug": "zakon-o-privrednim-drustvima",
        "title": "Zakon o privrednim društvima",
        "gazette": "Službene novine Federacije BiH 81/15, 75/21",
        "consolidated": False,
        "start": "DIO PRVI - (ZAJEDNIČKE ODREDBE)",
        "layout": {},
        "join": ["DIO PETI -"],
        "replace": [(line, "") for line in ["Predsjedavajuća", "Doma naroda", "Lidija Bradara", "Predsjedavajući",
                                            "Predstavničkog doma", "Edin Mušić"]],
        "edits": "fbih-zakon-o-privrednim-drustvima.json",
        "notes": [
            "Text: the Government of FBiH's register of laws (fbihvlada.gov.ba, 'Hronološki registar zakona' 2015; "
            "scripts/corpus/fbih_register.py), Bosnian HTML page of the law as published in Službene novine Federacije "
            "BiH 81/15 (not the gazette page). In force the day after publication, applied after 60 days (čl. 374). The "
            "signatures after čl. 374 are left out; article titles and division titles are kept with their parentheses, "
            "as printed. The page's HTML lists (<ol>) print no paragraph numbers ('(1)') and no point labels ('a)'), and "
            "some points are not nested under their paragraph (čl. 5 st. 2).",
            "Paragraph numbers and point labels: carried over line by line (company.py restore_labels) from the Bosnian "
            "copy of 81/15 the FBiH Securities Commission posts ('Zakon o privrednim društvima, Službene novine "
            "Federacije BiH br. 81/15', komvp.gov.ba/dokument/132; a retyped PDF with a text layer, not the gazette "
            "page). In every article the lines of the two copies correspond one to one; the wording is the register's. "
            "The copies differ in wording only in čl. 69 ('ioničarima' in the Commission's copy), čl. 247 st. 2 (register "
            "'na period četiri godine', the Commission's copy 'na period od četiri godine'), čl. 266 ('sprečenosti' / "
            "'spriječenosti'), čl. 300 (the Commission's copy breaks off after 'dioničarima'), čl. 312 ('docnje', "
            "'Isključeni' / 'docnije', 'Isključni') and čl. 356 ('vpovjeriocima'); the register's wording is kept. The "
            "register itself prints the labels 'r)' and 's)' of two points of čl. 367; they agree.",
            "Labels checked against the Croatian text as adopted (Zakon o gospodarskim društvima, House of Peoples, "
            "parlamentfbih.gov.ba/dom_naroda/…/usvojeni_p_14_18/Zakon_o_gospodarskim_drustvima_hr.pdf): the "
            "sequence of labels agrees in every article except čl. 297 st. 1, whose points the Croatian text labels '1)', "
            "'2)' and the Bosnian copy 'a)', 'b)' (the Bosnian labels are kept); the other differences were line breaks "
            "of the Croatian PDF. The Commission's unofficial consolidated text (komvp.gov.ba/dokument/130, "
            "'Neslužbeni prečišćeni tekst', not used as a source) labels čl. 62 st. 1–2 'a)', 'b)', čl. 122 st. 3 'c)' "
            "and the second-last point of čl. 234 st. 1 'q)', where the 81/15 copy and the Croatian text read '(1)', "
            "'(2)', '(3)' and 'r)'; it agrees word for word with the five articles 75/21 changes as applied here.",
            "Not an official consolidated text: the Zakon o izmjenama i dopunama Zakona o privrednim društvima "
            "(Službene novine Federacije BiH 75/21 of 22. 9. 2021; in force the day after publication) is applied by "
            "amend.py from the FBiH Parliament's PDF of the law as adopted (Usvojeni materijali_2021), not the gazette "
            "page: the Government's register links 75/21 on its old server 80.65.161.138, which does not answer, and the "
            "Commission's copy of the gazette page (komvp.gov.ba/dokument/131) has a three-column text layer that "
            "cannot be read in order (phrases of each new provision were found in it). 75/21 replaces čl. 6 (its title "
            "unchanged) and čl. 60 st. 3, adds čl. 304 st. 3 and čl. 305 st. 2, and inserts čl. 372a with its title "
            "'(Započeti postupci)'. Čl. 305 had one paragraph without a number; 75/21 čl. 4 adds 'novi stav (2)' 'iza "
            "stava (1)', and the new paragraph cites 'stava (1) ovog člana', so the existing text is numbered '(1)'. "
            "Its čl. 6 (entry into force) is not part of the law's text; the closing quotation marks and the full stop "
            "after them end the amending sentences and are left out.",
            "The act lists of Službene novine FBiH 2015–2026 (gazette_toc.py --match 'PRIVREDNIM DRU[SŠ]TVIMA'; issues "
            "2018/090, 2019/059, 2019/061 and 2022/004–005 list no act and stay unchecked) show 81/15 and 75/21 and no "
            "other act amending the law (checked 2026-12-15).",
        ],
    },
}

RS_ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
# APIF (Agencija za posredničke, informatičke i finansijske usluge, which runs the registration one-stop shop) posted the
# gazette pages of 67/13 and 15/16 under files/RPS; read from the Wayback Machine (timestamp, path).
APIF = "https://web.archive.org/web/{}id_/http://www.apif.net/files/RPS/"
RS_MASTHEAD = ("СЛУЖБЕНИ ГЛАСНИК\nРЕПУБЛИКЕ СРПСКЕ ", "552-030-00026976-18")

# Where the Assembly's adopted text of 15/16 words its text differently from the gazette page: (adopted wording, gazette
# wording), each found exactly once; the edits follow the gazette. Three are in text the law inserts (čl. 34 st. 7 tač. e
# 'prihvtanju', čl. 35 st. 1 tač. e 'ovlašćnog', čl. 53 st. 4 tač. b 'poslednje'); the others in its instructions.
# Found by the strict comparison (case and the marks . , ; : ( ) /, MH-381): the citation of the act, and a space the
# adopted text leaves out in the text the law inserts (čl. 34 st. 3, 15/16 čl. 14: 'vrijednostio davanju').
GAZETTE_STRICT_15_16 = [
    ("Srpske” broj 67/13), u članu", "Srpske”, broj 67/13) u članu"),
    ("od vrijednostio davanju", "od vrijednosti o davanju"),
    # the full stop that ends the new item n) of čl. 22 (15/16 čl. 9) and the new čl. 63 st. 5 (15/16 čl. 30), which
    # the adopted text leaves out of the quotation; the edits already have it
    ("spoljnotrgovinskog poslovanja”.\nČlan 10.", "spoljnotrgovinskog poslovanja.”.\nČlan 10."),
    ("elektronskom obliku“.\nČlan 31.", "elektronskom obliku.“.\nČlan 31."),
]
GAZETTE_WORDING_15_16 = [
    ("” briše se zapeta i riječi", "” brišu se zapeta i riječi"),
    ("dodaje se zapeta i nova tačka n)", "dodaju se zapeta i nova tačka n)"),
    ("U članu 24. stavu 1.", "U članu 24. stav 1."),
    ("U članu 32. stavu 1.", "U članu 32. stav 1."),
    ("U članu 33. stavu 1.", "U članu 33. stav 1."),
    ("U stavu 2. riječi: „sukcesivnog“ zamjenjuju se riječima:", "U stavu 2. riječ: „sukcesivnog“ zamjenjuje se riječju:"),
    ("o prihvtanju te dužnosti", "o prihvatanju te dužnosti"),
    ("potpis lica ovlašćnog za", "potpis lica ovlašćenog za"),
    ("„i“ briše se i dodaje zapeta", "„i“ briše se i dodaje se zapeta"),
    ("„Srpske“ dodaje se riječ: „i“", "„Srpske“ dodaju se riječ: „i“"),
    ("u poslednje tri godine", "u posljednje tri godine"),
    ("„o promjeni oblika” dodaje se zapeta", "„o promjeni oblika” dodaju se zapeta"),
    ("U članu 66. stavu 4.", "U članu 66. stav 4."),
    # commas and quotation marks in the inserted text (čl. 4, 5, 6, 9, 14, 20, 24–26, 28–30, 39 of 15/16)
    ("preuzela odluku suda, ne interesuje", "preuzela odluku suda ne interesuje"),
    ("u ''Službenom glasniku Republike Srpske'', objavljuje", "u ‘Službenom glasniku Republike Srpske’ objavljuje"),
    ("JP ''Pošte Republike Srpske''", "JP ‘Pošte Republike Srpske’"),
    ("rješenja u ''Službenom glasniku Republike Srpske''.", "rješenja u ‘Službenom glasniku Republike Srpske’."),
    ("u st. 2. i 3, subjekti", "u st. 2. i 3. subjekti"),
    ("Republike Srpske, mogu mijenjati", "Republike Srpske mogu mijenjati"),
    ("kapitala u novcu odnosno vrijednost", "kapitala u novcu, odnosno vrijednost"),
    ("hartijama od vrijednosti, banka prilaže", "hartijama od vrijednosti banka prilaže"),
    ("svojstva člana, prilaže", "svojstva člana prilaže"),
    ("društva sticaoca kao ni izvještaj", "društva sticaoca, kao ni izvještaj"),
    ("uz pripajanje, ne zahtijeva", "uz pripajanje ne zahtijeva"),
    ("poslovnog subjekta, primjenjuju se", "poslovnog subjekta primjenjuju se"),
    ("oznake ''u stečaju'', odnosno ''u likvidaciji''", "oznake ‘u stečaju’, odnosno ‘u likvidaciji’"),
    ("za registraciju, ukoliko ocijeni", "za registraciju ukoliko ocijeni"),
    ("međusobno suprotni, obavezno", "međusobno suprotni obavezno"),
    ("prijavljuju potraživanje, da solidarno", "prijavljuju potraživanje da solidarno"),
    ("njihov povrat, u postupku", "njihov povrat u postupku"),
    ("otvorenog akcionarskog društva pretvaranjem rezervi i neraspoređene dobiti u osnovni kapital, podnose",
     "otvorenog akcionarskog društva pretvaranjem rezervi i neraspoređene dobiti u osnovni kapital podnose"),
    ("po osnovu novih uloga, podnose", "po osnovu novih uloga podnose"),
    ("kod zatvorenog akcionarskog društva, podnose", "kod zatvorenog akcionarskog društva podnose"),
    ("zatvorenog akcionarskog društva pretvaranjem rezervi i neraspoređene dobiti u osnovni kapital, podnose",
     "zatvorenog akcionarskog društva pretvaranjem rezervi i neraspoređene dobiti u osnovni kapital podnose"),
    ("pretvaranjem potraživanja u ulog, podnose", "pretvaranjem potraživanja u ulog podnose"),
]

# (article, paragraph, adopted text, gazette): where the strict comparison (case and punctuation) finds the adopted
# text of 67/13 worded otherwise than the gazette page (MH-361): commas, 'Registar' and 'pravilnik'; the text follows
# the gazette.

RS_STRICT_67_13 = [
    ("čl. 5", 3, "pravilnikom koji", "pravilnikom, koji"),
    ("čl. 17", 2, "suda, svi", "suda svi"),
    ("čl. 18", 5, "osnivanja, podatke", "osnivanja podatke"),
    ("čl. 22", 1, "prebivalište odnosno", "prebivalište, odnosno"),
    ("čl. 23", 1, "promet, odnose", "promet odnose"),
    ("čl. 24", 1, "prebivalište odnosno", "prebivalište, odnosno"),
    ("čl. 24", 4, "sudu, na", "sudu na"),
    ("čl. 32", 1, "upisa, uvjerenje", "upisa uvjerenje"),
    ("čl. 62", 3, "u registar.", "u Registar."),
    ("čl. 66", 2, "u registar.", "u Registar."),
    ("čl. 69", 1, "u registar.", "u Registar."),
    ("čl. 70", 2, "u registar.", "u Registar."),
    ("čl. 71", 2, "podnese, ili", "podnese ili"),
    ("čl. 71", 4, "žalbi, prvostepeni", "žalbi prvostepeni"),
    ("čl. 76", 2, "u registar,", "u Registar,"),
    ("čl. 88", 1, "registraciji, vrši", "registraciji vrši"),
    ("čl. 88", 3, "Registra, da", "Registra da"),
    ("čl. 88", 3, "podatke odnosno", "podatke, odnosno"),
    ("čl. 89", 2, "donijeti Pravilnik iz", "donijeti pravilnik iz"),
]

RS_ACTS = {
    "rs-registration": {
        "slug": "zakon-o-registraciji-poslovnih-subjekata-u-republici-srpskoj",
        "title": "Zakon o registraciji poslovnih subjekata u Republici Srpskoj",
        "gazette": "Službeni glasnik Republike Srpske 67/13, 15/16, 84/19, 1/26",
        "strict": True,   # compared with the gazette page with case and punctuation too (rs_education.strict_words, MH-361)
        "published": {"issue": "67/13", "date": "2013-08-08",
                      "source": "the masthead of Službeni glasnik Republike Srpske 67/13 on its gazette page ('Четвртак, "
                                "8. август 2013. године')"},
        "base": {"act": "67/13", "url": RS_ASSEMBLY + "Zakon_o_regist_poslovnih_subjekata_0.zip",
                 "file": "Zakon_o_regist_poslovnih_subjekata_0.zip"},
        "labels_from_gazette": True,
        # The .doc prints the section titles of chapter II without their numbers, the title of section 3 as 'Postunje'
        # and that of section 4 over two lines; the gazette: '1. Покретање поступка', …, '3. Поступање надлежног
        # регистарског суда по пријави', '4. Поступак уписа у Регистар дијелова субјекта уписа и промјене сједишта
        # субјекта уписа'.
        "line_fixes": [("Pokretanje postupka", "1. Pokretanje postupka"),
                       ("Postupanje Agencije po prijavi", "2. Postupanje Agencije po prijavi"),
                       ("Postunje nadležnog registarskog suda po prijavi",
                        "3. Postupanje nadležnog registarskog suda po prijavi"),
                       ("Postupak upisa u Registar dijelova subjekta upisa i promjene",
                        "4. Postupak upisa u Registar dijelova subjekta upisa i promjene sjedišta subjekta upisa"),
                       ("sjedišta subjekta upisa", None)]
                      # division titles: the gazette prints 'I - ОСНОВНЕ ОДРЕДБЕ', the .doc 'I OSNOVNE ODREDBE'
                      + [(f"{n} {t}", f"{n} - {t}") for n, t in [
                          ("I", "OSNOVNE ODREDBE"), ("II", "POSTUPAK REGISTRACIJE"), ("III", "OBAVEZNI PODACI REGISTRA"),
                          ("IV", "ISPRAVE I DRUGI AKTI NEOPHODNI ZA UPIS U REGISTAR"),
                          ("V", "ISPRAVE NEOPHODNE ZA UPIS STATUSNIH PROMJENA I PROMJENA"),
                          ("VI", "ODLUKE NADLEŽNOG REGISTARSKOG SUDA"), ("VII", "PRAVNA SREDSTVA"),
                          ("VIII", "BRISANJE UPISA U REGISTAR I LIKVIDACIJA"), ("IX", "OBAVEZNA OBAVJEŠTENJA"),
                          ("X", "PRELAZNE I ZAVRŠNE ODREDBE")]],
        # Where the adopted text words a provision differently from the gazette page (typing errors of the adopted
        # text, a comma, a grammatical number), the gazette's wording.
        "text_fixes": [
            ("čl. 2", "na teritorji Republike", "na teritoriji Republike"),
            ("čl. 2", "koji sardži aktuelne", "koji sadrži aktuelne"),
            ("čl. 2", "pravni promet subjakata upisa", "pravni promet subjekata upisa"),
            ("čl. 13", "pribavi odgovorajuću ispravu", "pribavi odgovarajuću ispravu"),
            ("čl. 18", "registarski sud kojem su dostavljena", "registarski sud kojem je dostavljena"),
            ("čl. 18", "vratiti ih nadležnom", "vratiti je nadležnom"),
            ("čl. 20", "upisa koji provedu.", "upisa koji sprovedu."),
            ("čl. 24", "odnosno boraviše lica", "odnosno boravište lica"),
            ("čl. 25", "stranog pravnog lica, Agencija dostavlja", "stranog pravnog lica Agencija dostavlja"),
            ("čl. 27", "glavnu knjigu Registra, u slučaju", "glavnu knjigu Registra u slučaju"),
            ("čl. 28", "više poslovnih subjekta drugom", "više poslovnih subjekata drugom"),
            ("čl. 28", "subjekta upisa koje se pripaja", "subjekta upisa koji se pripaja"),
            ("čl. 28", "subjekta upisa koje prestaje da postoji pripajanjem drugom subjektu upisa, upisuje se",
             "subjekta upisa koji prestaje da postoji pripajanjem drugom subjektu upisa upisuje se"),
            ("čl. 28", "upisa upisuje se činjenica pripajanja", "upisa upisuju se činjenica pripajanja"),
            ("čl. 29", "– brisanja, upisuje se broj", "– brisanja, upisuju se broj"),
            ("čl. 31", "odnosno stečaja, pravosnažno rješenja suda", "odnosno stečaja pravosnažno rješenje suda"),
            ("čl. 31", "iz stava 3. ovog člana nadležni", "iz stava 3. ovog člana, nadležni"),
            ("čl. 47", "akcionara o povećanju osnovnog kapitala i", "akcionara o povećanju osnovnog kapitala,"),
            ("čl. 66", "svoje rješenje, ako su", "svoje rješenje ako su"),
            ("čl. 78", "Službenom glasniku Repulike Srpske", "Službenom glasniku Republike Srpske"),
            ("čl. 80", "rješenja likvidaconom dužniku", "rješenja likvidacionom dužniku"),
            ("čl. 86", "elektronskim putem proslijeđuje", "elektronskim putem prosljeđuje"),
            ("čl. 87", "objavljivanje statustnih promjena", "objavljivanje statusnih promjena"),
            ("čl. 89", "sudovi su dužni osigurati", "sudovi dužni su osigurati"),
        ],
        "gazette_pages": {
            "67/13": {"url": APIF.format("20150220024442") + "Zakon_O_RPS.pdf", "file": "Zakon_O_RPS.pdf",
                      "decode": "shifted_cyrillic",
                      "start": "З АКО Н\nО РЕГИСТРАЦИЈИ ПОСЛОВНИХ СУБЈЕКАТА У", "end": "Број: 01-1655/13",
                      "drop": [RS_MASTHEAD]},
            "15/16": {"url": APIF.format("20160626150452").replace("http://www.apif.net/", "http://www.apif.net:80/")
                             + "Zakon%20i%20izmjenama%20i%20dopunama%20zakona%20o%20RPS.pdf",
                      "file": "Zakon_i_izmjenama_i_dopunama_zakona_o_RPS.pdf",
                      "start": "ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О\nРЕГИСТРАЦИЈИ", "end": "Број: 02/1-021-131/16"},
        },
        "amendments": [
            {"act": "15/16", "url": RS_ASSEMBLY + "Zakon%20o%20izmjenama%20i%20dopunama%20Zakona%20o%20registraciji%20"
                                                  "poslovnih%20subjekata_la.zip",
             "file": "Zakon_o_izmjenama_i_dopunama_Zakona_o_registraciji_poslovnih_subjekata_la.zip",
             "end": "Broj: 02/1-021-131/16", "compare": True, "strict": True,
             "gazette_wording": GAZETTE_WORDING_15_16 + GAZETTE_STRICT_15_16,
             # the gazette's house style, found by the strict comparison (MH-381): a full stop after the quotation mark
             # that closes a quoted text, and "dodaje se novi stav 7, koji glasi:", "nova tačka n), koja glasi:"
             "gazette_wording_all": [('.”\n', '.”.\n', 22), ('.“\n', '.“.\n', 7), (". koji glas", ", koji glas", 8),
                                     (") koja glas", "), koja glas", 2)]},
            # No gazette page of 84/19 or 1/26 was found; their inserted text is checked against the adopted text only.
            {"act": "84/19", "url": RS_ASSEMBLY + "Zak%20o%20izmj%20i%20dop%20Zak%20o%20reg%20poslovnih%20subjekata%20u"
                                                  "%20RS_la.zip",
             "file": "Zak_o_izmj_i_dop_Zak_o_reg_poslovnih_subjekata_u_RS_la.zip", "end": "Broj: 02/1-021-927/19"},
            {"act": "1/26", "url": RS_ASSEMBLY + "la/Zak%20o%20izmj%20i%20dop%20Zak%20o%20regis%20posl%20subjekat.zip",
             "file": "Zak_o_izmj_i_dop_Zak_o_regis_posl_subjekat.zip", "end": "Broj: 02/1-021-1668/25"},
        ],
        "corrections": rs_education.gazette_corrections(RS_STRICT_67_13),
        "notes": [
            "Text: the National Assembly's adopted text of the Zakon o registraciji poslovnih subjekata u Republici Srpskoj "
            "(adopted 18 July 2013, published in Službeni glasnik Republike Srpske 67/13 of 8 August 2013; legacy .doc in a "
            "ZIP, narodnaskupstinars.net), 91 articles. In force on 1 December 2013 (čl. 91); čl. 90 repeals the earlier law "
            "(42/05, 118/09, 102/12). No official consolidated text exists on a free official site.",
            "Checked word by word, numbers included, against the 67/13 gazette page: the copy APIF (Agencija za "
            "posredničke, informatičke i finansijske usluge) posted (apif.net/files/RPS/Zakon_O_RPS.pdf, read from the "
            "Wayback Machine, 20 February 2015). Its text layer puts the Cyrillic letters on other code points (А…я 0x1D6 "
            "lower, U+023A–U+0279; Ј, Њ, ђ, ј, љ, њ, ћ on their own), decoded by scripts/corpus/shifted_cyrillic.py, and its "
            "printed lines are joined by the first-line indent (yu_font.paragraphs). The .doc keeps Word's list numbers "
            "outside its text: the paragraph numbers ('(1)') and point labels are taken from the gazette page, and so are "
            "the numbers of the section titles of chapter II ('1. Pokretanje postupka' …; the .doc also prints the title "
            "of section 3 as 'Postunje' and that of section 4 over two lines) and the ' - ' of the division titles "
            "('II - POSTUPAK REGISTRACIJE'). Where the gazette words a provision differently, the gazette is followed "
            "(the 24 'text_fixes' in scripts/corpus/company.py): typing errors of the adopted text (čl. 2 'teritorji', "
            "'sardži', 'subjakata'; čl. 13 'odgovorajuću'; čl. 24 'boraviše'; čl. 78 'Repulike'; čl. 80 'likvidaconom'; "
            "čl. 86 'proslijeđuje'; čl. 87 'statustnih'), grammatical number (čl. 18 st. 4 'kojem je dostavljena … vratiti "
            "je'; čl. 28, 29 'upisuju se'; čl. 28 'koji'), čl. 20 st. 7 'sprovedu' for 'provedu', čl. 31 st. 3 'rješenje' "
            "for 'rješenja', čl. 89 st. 1 word order, and commas (čl. 25, 27, 31, 47, 66). "
            "Compared again with case and the punctuation marks . , ; : ( ) / "
            "(rs_education.py 'strict', "
            "strict_words; MH-361; quotation marks, hyphens and dashes are not compared): "
            "the adopted text differs in 19 more places, each corrected to the gazette's wording (RS_STRICT_67_13 in "
            "company.py): commas (čl. 5, 17, 18, 22, 23, 24, 32, 71, 88), 'u Registar' (čl. 62, 66, 69, 70, 76) and "
            "'pravilnik' (čl. 89 st. 2). The decoded text layer keeps case: outside these places the adopted text's capitals "
            "match it everywhere. Two edits of 15/16 that quote the corrected words ('old' of čl. 10 and 12, on čl. 24 "
            "st. 1 t. d) and čl. 32 st. 1 t. v), amendments/rs-zakon-o-registraciji-poslovnih-subjekata-u-republici-"
            "srpskoj.json) now read as the gazette.",
            "Kept as published: cross-references as printed (67/13 cites wrong articles in several places, e.g. 'člana 30. "
            "stav 2.' for the documents of čl. 32; 15/16 corrects most of them), and the points of čl. 2 as 84/19 words "
            "it, which run '… t), ć), u), f), h)'.",
            "Not an official consolidated text: the Zakon o izmjenama i dopunama Zakona o registraciji poslovnih subjekata u "
            "Republici Srpskoj 15/16 (adopted 11 February 2016), 84/19 (adopted 27 September 2019) and 1/26 (adopted 24 "
            "December 2025), each in force on the eighth day after publication, are applied by amend.py from the "
            "Assembly's adopted texts (DOCX for 15/16 and 84/19, legacy .doc for 1/26); their articles on entry into force "
            "are not part of the law's text. 15/16 is compared word by word with its gazette page (APIF's copy, "
            "apif.net/files/RPS, Wayback Machine 26 June 2016), and every text it inserts is looked up in both; where the "
            "two differ (35 places: 'gazette_wording' in company.py; 3 in inserted words, 'prihvtanju', 'ovlašćnog', "
            "'poslednje', the others commas, the quotation marks ‘…’ the gazette prints inside inserted text for the "
            "adopted text's ''…'', and the grammar of the instructions) the gazette is followed. Compared again keeping case "
            "and the marks . , ; : ( ) / (rs_education option 'strict' for amending laws, MH-381), the amending law's own "
            "wording differs in the gazette's house style, each written as the gazette prints it (company.py, "
            "gazette_wording, gazette_wording_all): a full stop after the quotation mark that closes a quoted text (29 "
            "times), a comma before 'koji/koja glasi (glase)' after the number of a new paragraph or item (10 times) and in "
            "the citation of the act (čl. 1: 'Srpske”, broj 67/13) u članu'); in inserted text, a space the adopted text "
            "leaves out (čl. 34 st. 3, 15/16 čl. 14: 'vrijednostio davanju', now 'vrijednosti o davanju' as the gazette "
            "prints it) and the full stops that end the new čl. 22 tač. n and čl. 63 st. 5 inside the quotation, which the "
            "edits already had. Every inserted text was found in the gazette page with its case too. No gazette page of 84/19 "
            "or 1/26 was found; their inserted text is checked against the adopted text only.",
            "How the amendments were read: where a law adds a point 'poslije riječi …' at the end of a list (15/16 čl. 9: "
            "čl. 22 tač. n; 15/16 čl. 21: čl. 48 st. 1 tač. g; 1/26 čl. 6: čl. 22 tač. nj), the full stop that ended the "
            "list now ends the new point. 15/16 čl. 27 adds words to čl. 56 that end with a full stop, which replaces the "
            "sentence's own. 15/16 čl. 16 replaces 'člana 30. stav 1.' 'u odgovarajućem padežu', so in čl. 37, 39 and 41 "
            "'članom 30. stav 1.' becomes 'članom 32. stav 1.'. 15/16 čl. 34 deletes čl. 76 st. 2 tač. v (which ended "
            "with 'i') and relabels tač. g as v; tač. b keeps its comma. 15/16 čl. 39 adds st. 2–4 to čl. 83, whose one "
            "paragraph had no number: it is numbered '(1)' (84/19 says so expressly for čl. 8 and 21: 'dodaje se broj 1 u "
            "obostranoj zagradi'). 15/16 čl. 30 (new čl. 63): the adopted text breaks four paragraphs inside sentences, "
            "joined; st. 5 ends with the gazette's full stop. The new čl. 64 st. 1 (15/16 čl. 31) cites 'člana 30. st. 2. i "
            "3.' in both texts (čl. 63 is meant); kept. 15/16 čl. 23 deletes čl. 50 (kept as '(brisano)'). 15/16 čl. 12 "
            "changes čl. 32 st. 1 tač. b and v and deletes st. 3; 84/19 čl. 14 and 1/26 čl. 9 then replace čl. 32 as a "
            "whole. 84/19 čl. 3 and 19 renumber paragraphs (čl. 6 st. 3–4 become 9–10, čl. 66 st. 2–5 become 3–6); 84/19 "
            "čl. 16 deletes čl. 47 st. 1 tač. b and relabels v, g as b, v; 1/26 čl. 7 inserts čl. 23 tač. d and relabels "
            "d–e as đ–ž. Inserted articles (7a, 12a, 12b, 12v, 31a, 32a, 58a, 63a, 63b, 84a, 89a; 29a, 54a) take the "
            "division and section of the article before them.",
            "The Assembly's list of adopted laws (searched for 'registraciji poslovnih', 2026-12-15) shows 67/13, 15/16, "
            "84/19 and 1/26, and before them the amendments 118/09 and 102/12 of the repealed law; no other amending law. "
            "No search for Constitutional Court decisions on this law was made.",
        ],
        "recipe": "company.py",
        "other_urls": ["https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni?combine=registraciji%20poslovnih"],
    },
}

# The RS Ministry of Energy and Mining posts the gazette pages of the Zakon o privrednim društvima and of five of its amending
# laws (mper/PAO/Documents on vladars.rs); read from the Wayback Machine (vladars.rs does not answer from the runner).
MPER = "https://web.archive.org/web/{}id_/https://vladars.rs/sr-SP-Cyrl/Vlada/Ministarstva/mper/PAO/Documents/"

# Where the Assembly's adopted text of 127/08 words the law differently from the gazette page: (article, adopted wording,
# gazette wording, occurrences in the article[, title field]); amend.py replaces them (whole words) before the amendments.
# "drukčije" for the gazette's "drugačije" (25 places), "sati"/"sata" for "časova"/"časa", ekavian "izveštaj",
# "vrednosti", "poslednji", typing errors ("nadležog", "komlementara", "knjugu", "duštvo", "otvrenog", "usplate"), case
# and number (čl. 26 "kojom", 169 "dokumenta", 247 "kojim", 363 "članovima", 441 "članu"), and two article titles and
# one section title.
CORRECTIONS_127_08 = [
    ('čl. 26', 'kojim', 'kojom', 1),
    ('čl. 38', '(2) Informacija čije', '(2) Informacije čije', 1),
    ('čl. 50', 'drukčije', 'drugačije', 1),
    ('čl. 66', 'izveštaja', 'izvještaja', 1),
    ('čl. 70', 'drukčije', 'drugačije', 1),
    ('čl. 75', 'drukčije', 'drugačije', 1),
    ('čl. 78', 'drukčije', 'drugačije', 1),
    ('čl. 78', 'nadležog', 'nadležnog', 1),
    ('čl. 95', 'komlementara', 'komplementara', 1),
    ('čl. 115', 'knjugu', 'knjigu', 1),
    ('čl. 134', 'sati', 'časova', 1),
    ('čl. 140', 'drukčije', 'drugačije', 1),
    ('čl. 164', 'navođem', 'navođenjem', 1),
    ('čl. 169', 'dokumenata', 'dokumenta', 1),
    ('čl. 181', 'drukčije', 'drugačije', 1),
    ('čl. 209', 'drukčije', 'drugačije', 1),
    ('čl. 212', 'financijskih', 'finansijskih', 1),
    ('čl. 216', 'duštvo', 'društvo', 1),
    ('čl. 218', 'poslednji', 'posljednji', 1),
    ('čl. 231', 'smanjen osnovnog kapital', 'smanjen osnovni kapital', 1),
    ('čl. 238', 'registaru', 'registru', 1),
    ('čl. 244', 'registaru', 'registru', 1),
    ('čl. 247', 'kojem', 'kojim', 1),
    ('čl. 267', 'drukčije', 'drugačije', 1),
    ('čl. 269', 'sati', 'časova', 1),
    ('čl. 270', 'drukčije', 'drugačije', 1),
    ('čl. 275', 'sata', 'časa', 1),
    ('čl. 275', 'sati', 'časova', 2),
    ('čl. 281', 'drukčije', 'drugačije', 1),
    ('čl. 300', 'drukčije', 'drugačije', 1),
    ('čl. 302', 'upražnjeno mjesta', 'upražnjeno mjesto', 1),
    ('čl. 302', 'drukčije', 'drugačije', 1),
    ('čl. 303', 'drukčije', 'drugačije', 1),
    ('čl. 312', 'potpisuje', 'potpisuju', 1),
    ('čl. 323', 'kompletnostnosti', 'kompletnosti', 1),
    ('čl. 323', 'dostavljaju', 'dostavlja', 1),
    ('čl. 324', 'otvrenog', 'otvorenog', 1),
    ('čl. 334', 'drukčije', 'drugačije', 1),
    ('čl. 350', 'drukčije', 'drugačije', 1),
    ('čl. 351', 'drukčije', 'drugačije', 1),
    ('čl. 362', 'primjenjuje', 'primjenjuju', 1),
    ('čl. 363', 'ili članova društva podnijeti', 'ili članovima društva podnijeti', 1),
    ('čl. 364', 'odgovora', 'odgovara', 1),
    ('čl. 366', 'drukčije', 'drugačije', 1),
    ('čl. 368', 'podrazumijeva', 'podrazumijevaju', 1),
    ('čl. 372', 'vrednosti', 'vrijednosti', 1),
    ('čl. 374', 'dijeljenika', 'djeljenika', 2),
    ('čl. 374', 'društvo dijeljenik prenosi', 'društvo djeljenik prenosi', 1),
    ('čl. 374', 'drukčije', 'drugačije', 1),
    ('čl. 385', 'izještaju', 'izvještaju', 1),
    ('čl. 387', 'drukčije', 'drugačije', 2),
    ('čl. 388', 'vrednosti', 'vrijednosti', 1),
    ('čl. 399', 'drukčije', 'drugačije', 1),
    ('čl. 406', 'čije', 'čiji', 1),
    ('čl. 412', 'toj osnovi', 'tom osnovu', 1),
    ('čl. 413', 'toj osnovi', 'tom osnovu', 1),
    ('čl. 413', 'dijeljenika', 'djeljenika', 4),
    ('čl. 424', 'drukčije', 'drugačije', 1),
    ('čl. 441', 'usplate', 'isplate', 1),
    ('čl. 441', 'suprotno član 228. stav 5, čl.', 'suprotno članu 228. stav 5, čl.', 1),
    ('čl. 441', 'izveštaj', 'izvještaj', 1),
    ('čl. 441', 'suprotno član 228. stav 5. i član 230.', 'suprotno članu 228. stav 5. i članu 230.', 1),
    ('čl. 442', 'drukčije', 'drugačije', 1),
    ('čl. 259', 'Objava', 'Objavljivanje', 1, 'heading'),
    ('čl. 342', 'Objava', 'Objavljivanje', 1, 'heading'),
    ('*', 'između ortaka i društva', 'između ortaka društva', 5, 'section'),
]


def correction_edits(rows: list[tuple]) -> list[dict]:
    """The rows of CORRECTIONS_127_08 as amend.py edits."""
    out = []
    for row in rows:
        article, old, new, count = row[:4]
        edit = {"op": "replace", "article": article, "old": old, "new": new, "count": count, "word": True}
        if len(row) > 4:
            edit["field"] = row[4]
        out.append(edit)
    return out



# Where the Assembly's adopted text of 100/11 (Cyrillic) words its text differently from the gazette page: (adopted wording,
# gazette wording), each found exactly once; the edits follow the gazette. In inserted text: the point labels of the new
# čl. 3v st. 2 (the adopted text skips 'в)'), word order in čl. 108 st. 2 and čl. 438 st. 2, 'пуномоћ' (feminine) for
# 'пуномоћје' and 'унапријед' in the new čl. 278a, 'акције које' in čl. 438 st. 2 and 'члана 438б.' in čl. 438д st. 4; and
# commas.
GAZETTE_WORDING_100_11 = [
    ("г) лично име заступника пословне јединице и обим овлашћења заступника,\nд) назив, правну форму и сједиште оснивача "
     "пословне јединице,\nђ) назив и сједиште регистра у којем је оснивач пословне јединице регистрован,\nе) лично име "
     "заступника оснивача пословне јединице и\nж) податак",
     "в) лично име заступника пословне јединице и обим овлашћења заступника,\nг) назив, правну форму и сједиште оснивача "
     "пословне јединице,\nд) назив и сједиште регистра у којем је оснивач пословне јединице регистрован,\nђ) лично име "
     "заступника оснивача пословне јединице и\nе) податак"),
    ("основни капитал се може повећати до половине основног капитала друштва, који постоји",
     "основни капитал може се повећати до половине основног капитала друштва, који постоји"),
    ("додаје се запета и ријечи: „у складу са чланом 265", "додају се запета и ријечи: „у складу са чланом 265"),
    ("само на основу писаног пуномоћја које је дужна", "само на основу писане пуномоћи коју је дужна"),
    ("односно пуномоћја за гласање, који може бити", "односно пуномоћ за гласање, која може бити"),
    ("датих пуномоћја за гласање", "датих пуномоћи за гласање"),
    ("упутствима датим у пуномоћју", "упутствима датим у пуномоћи"),
    ("по пуномоћју својих клијената", "по пуномоћи својих клијената"),
    ("која по пуномоћју остварују", "која по пуномоћи остварују"),
    ("не могу се унапред искључити", "не могу се унапријед искључити"),
    ("ријеч : „потврђеног“ замјењују се", "ријеч: „потврђеног“ замјењује се"),
    ("друштва се одбијају од основног капитала", "друштва одбијају се од основног капитала"),
    ("акције који припадају неком другом лицу", "акције које припадају неком другом лицу"),
    ("и члан 438б. став 3.", "и члана 438б. став 3."),
    # commas (33 in inserted text, 2 in the amending sentences)
    ('његове пословне јединице,',
     'његове пословне јединице'),
    ('одржавање скупштине акционара,',
     'одржавање скупштине акционара'),
    ('који гласају писаним путем, ако',
     'који гласају писаним путем ако'),
    ('основног капитала),',
     'основног капитала)'),
    ('позива сваком акционару,',
     'позива сваком акционару'),
    ('става 1. овог члана, и',
     'става 1. овог члана и'),
    ('своје име а',
     'своје име, а'),
    ('својих клијената,',
     'својих клијената'),
    ('своје дјелатности,',
     'своје дјелатности'),
    ('име акционара,',
     'име акционара'),
    ('тачка в) која',
     'тачка в), која'),
    ('извршна директора,',
     'извршна директора'),
    ('извршни одбор,',
     'извршни одбор'),
    ('берзанско тржиште,',
     'берзанско тржиште'),
    ('извјештаје друштва,',
     'извјештаје друштва'),
    ('тржишној вриједности,',
     'тржишној вриједности'),
    ('глава Vа) која',
     'глава Vа), која'),
    ('одлуке о преносу акција, појединим',
     'одлуке о преносу акција појединим'),
    ('од управног одбора,',
     'од управног одбора'),
    ('примјерености висине накнаде,',
     'примјерености висине накнаде'),
    ('није потребан,',
     'није потребан'),
    ('Прије одржавања скупштине акционара, у',
     'Прије одржавања скупштине акционара у'),
    ('рада скупштине,',
     'рада скупштине'),
    ('одлуке за пренос акција, контролни',
     'одлуке за пренос акција контролни'),
    ('за побијање,',
     'за побијање'),
    ('акција у судски регистар, орган',
     'акција у судски регистар орган'),
    ('Централном регистру,',
     'Централном регистру'),
    ('правни интерес,',
     'правни интерес'),
    ('скупштине друштва,',
     'скупштине друштва'),
    ('акционар има,',
     'акционар има'),
    ('и друго) као',
     'и друго), као'),
    ('пријему захтјева понуди',
     'пријему захтјева, понуди'),
    ('1. овог закона,',
     '1. овог закона'),
    ('става 1. овог члана, средства',
     'става 1. овог члана средства'),
    ('новчане накнаде,',
     'новчане накнаде'),
    ('оснивачки акт,',
     'оснивачки акт'),
]


# The same for 67/13 (Latin adopted text, legacy .doc): the paragraph number '(2)' of the new čl. 243a, which the .doc keeps as
# Word list numbering outside its text, and the grammar of an amending sentence.
GAZETTE_WORDING_67_13 = [
    ("Poslije člana 243. dodaje se novi naziv", "Poslije člana 243. dodaju se novi naziv"),
    ("poreskog duga.\nPovećanje osnovnog kapitala iz stava 1.", "poreskog duga.\n(2) Povećanje osnovnog kapitala iz stava 1."),
]


# The same for 82/19: two typing errors in the new čl. 435 st. 6 and 7.
GAZETTE_WORDING_82_19 = [
    ("podatak o procijenjoj vrijednosti", "podatak o procijenjenoj vrijednosti"),
    ("a procijenja vrijednost akcija", "a procijenjena vrijednost akcija"),
]


DIO = re.compile(r"^Dio (prvi|drugi|treći)$")
ROMAN_CHAPTER = re.compile(r"^[IVX]+ [A-ZČĆŽŠĐ]")
DECIMAL_TITLE = re.compile(r"^(\d{1,2}(?:\.\d{1,2})*)\.?\s+[A-ZČĆŽŠĐ][^:;]*[^.,:;]$")


def companies_outline(lines: list[str]) -> tuple[list[str], list[tuple[str, str]]]:
    """The titles of the RS Zakon o privrednim društvima: three 'Dio' (each title on two lines: 'Dio drugi' / 'PRAVNE FORME
    PRIVREDNIH DRUŠTAVA', recorded 'Dio drugi - PRAVNE FORME PRIVREDNIH DRUŠTAVA'), chapters in capitals numbered in Roman
    figures ('III DRUŠTVO SA OGRANIČENOM ODGOVORNOŠĆU'), and section titles numbered in up to three levels ('9. Osnovni
    kapital i rezerve društva', '9.2. Povećanje osnovnog kapitala', '9.2.1. Osnovna načela'), recorded as the "section"
    'level 1 / level 2 / level 3'. A numbered line is a section title only where a title or an article heading follows
    within three lines (an article's own title stands between it and the heading). Returns the lines without these titles
    and the (part, section) of each article heading, in order."""
    out, places = [], []
    dio, chapter, sections = "", "", []
    i = 0
    while i < len(lines):
        line = lines[i]
        ahead = lines[i + 1:i + 4]
        if DIO.match(line):
            dio, chapter, sections = f"{line} - {lines[i + 1]}", "", []
            i += 2
            continue
        if ROMAN_CHAPTER.match(line) and fetch_act.is_division(line):
            chapter, sections = line, []
            i += 1
            continue
        m = DECIMAL_TITLE.match(line)
        if m and any(fetch_act.heading_of(a) or DECIMAL_TITLE.match(a) for a in ahead):
            number = m.group(1).split(".")
            sections = [s for s in sections if number[:len(s[0])] == s[0] and len(s[0]) < len(number)] + [(number, line)]
            i += 1
            continue
        if fetch_act.heading_of(line):
            places.append((" / ".join(t for t in (dio, chapter) if t), " / ".join(s for _, s in sections)))
        out.append(line)
        i += 1
    return out, places


# The same for 17/23: a case form in the new čl. 174 st. 3, one in čl. 416e st. 7 and "iz člana" printed twice in čl. 416z.
GAZETTE_WORDING_17_23 = [
    ("u istom roku se o tome obavještava člana društva", "u istom roku se o tome obavještava član društva"),
    ("vrijednosti primijenjeni prilikom", "vrijednosti primijenjene prilikom"),
    ("iz člana iz člana 416g.", "iz člana 416g."),
]


# (article, adopted text, gazette text): the adopted text of 127/08 differs from the gazette page in these marks and capitals
# (the comparison in Cyrillic, which keeps them)
MARKS_127_08 = [
    ("čl. 18", "a u postupku stečaja ''u stečaju''.", "a u postupku stečaja “u stečaju”."),
    ("čl. 165", "obavezu revizije finansijskih izvještaja,", "obavezu revizije finansijskih izvještaja."),
    ("čl. 260", "Smanjenje osnovnog odnosno upisanog", "Smanjenje osnovnog, odnosno upisanog"),
    ("čl. 309", "članova upravnog odbora uključujući", "članova upravnog odbora, uključujući"),
    ("čl. 309", "Internet stranici", "internet stranici"),
    ("čl. 312", "koji se ''uzdržao od glasanja'' i odluke", "koji se “uzdržao od glasanja” i odluke"),
    ("čl. 319", "saglasno sa odlukom osim ako", "saglasno sa odlukom, osim ako"),
    ("čl. 322", "za razrješenje ili bez njega", "za razrješenje ili bez njega."),
    ("čl. 326", "koga imenuje sud, određuje", "koga imenuje sud određuje"),
    ("čl. 329", "skupštine akcionara, ako:", "skupštine akcionara ako:"),
    ("čl. 337", "ili druge mjere, ako:", "ili druge mjere ako:"),
    ("čl. 344", "likvidacije djelatnosti, poslove", "likvidacije djelatnosti poslove"),
    ("čl. 363", "u Republici Srpskoj, koje ima", "u Republici Srpskoj koje ima"),
    ("čl. 363", "ili izvan nje, mora", "ili izvan nje mora"),
    ("čl. 363", "u budućnosti,;", "u budućnosti,"),
    ("čl. 365", "ovog zakona, sačinjava", "ovog zakona sačinjava"),
    ("čl. 374", "postaju akcionari odnosno", "postaju akcionari, odnosno"),
    ("čl. 380", "najviše 90 dana, prije", "najviše 90 dana prije"),
    ("čl. 390", "Društvo sticalac, akcije", "Društvo sticalac akcije"),
    ("čl. 391", "prema trećim licima prelazi", "prema trećim licima, prelazi"),
    ("čl. 393", "matičnim društvom ne primjenjuju", "matičnim društvom, ne primjenjuju"),
    ("čl. 415", "pravne forme društava, mogu", "pravne forme društava mogu"),
    ("čl. 432", "i obrnuto, primjenjuju", "i obrnuto primjenjuju"),
    ("čl. 439", "(većinski akcionar), obavezan", "(većinski akcionar) obavezan"),
    ("čl. 441", "od 500 KM do 3.000 KM", "od 500 KM do 3.000 KM."),
    ("čl. 442", "ovog zakona, postojeća", "ovog zakona postojeća"),
    ("čl. 444", "(1) Od dana primjene ovog zakona, osnivači", "(1) Od dana primjene ovog zakona osnivači"),
    ("čl. 444", "(2) Od dana primjene ovog zakona, osnivači", "(2) Od dana primjene ovog zakona osnivači"),
    ("čl. 445", "ovog zakona, prestaje", "ovog zakona prestaje"),
]


def companies_marks(act: dict, articles: list[dict]) -> list[str]:
    """Marks the adopted text of 127/08 prints otherwise than the gazette page throughout: quotation marks ("…" and „…“ for
    “…”), the point after an article or paragraph number before ')' in the penal provisions of čl. 441 ('(član 22)' for
    '(član 22.)'), and two section titles in capitals."""
    quotes = points = 0
    for a in articles:
        for i, p in enumerate(a["paragraphs"]):
            p, n = re.subn(r'"([^"„“”]*)"|„([^"„“”]*)“', lambda m: f"“{m[1] or m[2]}”", p)
            quotes += n
            if a["article"] == "čl. 441":
                p, n = re.subn(r"(?<=\d)\)(?=[,;. ]|$)(?<!\(\d\))", ".)", p)
                points += n
            a["paragraphs"][i] = p
        if a.get("section"):
            a["section"] = (a["section"].replace("1. STATUSNE PROMJENE", "1. Statusne promjene")
                            .replace("2. PROMJENA PRAVNE FORME PRIVREDNIH DRUŠTAVA", "2. Promjena pravne forme privrednih društava"))
    return [f"The adopted text of 127/08 was also given the gazette page's quotation marks ({quotes} pairs) and the points after the "
            f"numbers cited in parentheses in čl. 441 ({points})."]


RS_ACTS["rs-companies"] = {
    "slug": "zakon-o-privrednim-drustvima",
    "title": "Закон о привредним друштвима",
    "gazette": "Službeni glasnik Republike Srpske 127/08, 58/09, 100/11, 67/13, 100/17, 82/19, 17/23, 45/25",
    "published": {"issue": "127/08", "date": "2008-12-31",
                  "source": "the masthead of Službeni glasnik Republike Srpske 127/08 on its gazette page ('Сриједа, 31. "
                            "децембар 2008. године')"},
    "norms_partial": "MH-2575: čl. 1 to 178 "
                     "(general provisions, partnerships, limited liability company) have a norm on every paragraph and list item. Čl. 179 to 446 are not extracted yet (MH-2576).",
    "base": {"act": "127/08", "url": RS_ASSEMBLY + "Zakon_o_privrednim_drustvima_0.zip",
             "file": "Zakon_o_privrednim_drustvima_0.zip"},
    "outline": companies_outline,
    "title_above": True,
    "line_fixes": [("Čla 267.", "Član 267."), ("D i o d r u g i", "Dio drugi"), ("D i o t r e ć i", "Dio treći"),
                   ("1.Pojam", "1. Pojam"), ("9.1.1 Osnovna načela", "9.1.1. Osnovna načela"),
                   ("9.1.2 Rezerve društva", "9.1.2. Rezerve društva"),
                   # list items the .doc breaks over lines (hard line breaks), joined
                   ('g) osnivački akt ne sadrži podatke o poslovnom imenu društva, vrijednosti i',
                    'g) osnivački akt ne sadrži podatke o poslovnom imenu društva, vrijednosti i vrsti uloga svakog osnivača ili iznosa osnovnog kapitala koji je propisan ovim zakonom ili o djelatnosti društva,'),
                   ('vrsti uloga svakog osnivača ili iznosa osnovnog kapitala koji je propisan', None),
                   ('ovim zakonom ili o djelatnosti društva,', None),
                   ('b) njegovo dijete, roditelji, brat, sestra, unuk ili bračni drug bilo koga od',
                    'b) njegovo dijete, roditelji, brat, sestra, unuk ili bračni drug bilo koga od ovih lica,'),
                   ('ovih lica,', None),
                   ('nj) listu svih prenosa udjela uključujući i zalog i bilo koji drugi prenos',
                    'nj) listu svih prenosa udjela uključujući i zalog i bilo koji drugi prenos licu koje time ne postaje član društva i'),
                   ('licu koje time ne postaje član društva i', None),
                   ('v) istupanjem (povlačenjem) u skladu sa osnivačkim aktom ili ugovorom',
                    'v) istupanjem (povlačenjem) u skladu sa osnivačkim aktom ili ugovorom članova društva,'),
                   ('članova društva,', None),
                   ('g) istupanjem (povlačenjem) uz povredu osnivačkog akta ili ugovora članova',
                    'g) istupanjem (povlačenjem) uz povredu osnivačkog akta ili ugovora članova društva,'),
                   ('društva,', None),
                   ('a) ako društvo ima rezerve koje se mogu koristiti za ove namjene i ako ih',
                    'a) ako društvo ima rezerve koje se mogu koristiti za ove namjene i ako ih koristi za ova sticanja,'),
                   ('koristi za ova sticanja,', None),
                   ('v) sticanja akcija u postupku prinudne prodaje na osnovu sudske odluke za',
                    'v) sticanja akcija u postupku prinudne prodaje na osnovu sudske odluke za plaćanje duga akcionarskom društvu od strane akcionara, ako nema drugog načina naplate i'),
                   ('plaćanje duga akcionarskom društvu od strane akcionara, ako nema drugog', None),
                   ('načina naplate i', None),
                   ('i) finansijske izvještaje, izvještaje o poslovanju i izvještaj nezavisnog',
                    'i) finansijske izvještaje, izvještaje o poslovanju i izvještaj nezavisnog revizora,'),
                   ('revizora,', None),
                   ('v) sadrži poštansku adresu gdje se šalje prijava potraživanja od',
                    'v) sadrži poštansku adresu gdje se šalje prijava potraživanja od povjerioca i'),
                   ('povjerioca i', None),
                   ('l) povrijedi pravilo o ograničenju isplate i zabranjenim isplatama',
                    'l) povrijedi pravilo o ograničenju isplate i zabranjenim isplatama iz čl. 225. i 226. ovog zakona;'),
                   ('iz čl. 225. i 226. ovog zakona;', None),
                   ('lj) ne sazove sjednicu skupštine na način propisan ovim zakonom',
                    'lj) ne sazove sjednicu skupštine na način propisan ovim zakonom (čl. 133, 134, 267, 278. i 271),'),
                   ('(čl. 133, 134, 267, 278. i 271),', None),
                   ('m) ne drži i ne čuva akta i dokumenta na način propisan ovim',
                    'm) ne drži i ne čuva akta i dokumenta na način propisan ovim zakonom (čl. 169, 333. i 335) i'),
                   ('zakonom (čl. 169, 333. i 335) i', None),
                   # spaces around point labels
                   ('b)dio iznosa uplaćenog društvu za sticanje zamjenskih obveznica ili obveznica sa opcijom kupovine akcija koji prelazi nominalni iznos izdatih obveznica,',
                    'b) dio iznosa uplaćenog društvu za sticanje zamjenskih obveznica ili obveznica sa opcijom kupovine akcija koji prelazi nominalni iznos izdatih obveznica,'),
                   ('v ) prestaju sva ovlašćenja organa akcionarskog društva i',
                    'v) prestaju sva ovlašćenja organa akcionarskog društva i')],
    "text_fixes": MARKS_127_08,
    "fix": companies_marks,
    "gazette_pages": {
        "127/08": {"url": MPER.format("20260106222131") + "ZakonPrivrednaDru%C5%A1tva12708.pdf",
                   "file": "ZakonPrivrednaDrustva12708.pdf", "decode": "yu_cyrillic",
                   "start": "ЗАКОН\nО ПРИВРЕДНИМ ДРУШТВИМА\nДио први", "end": "Број: 01-1882/08",
                   "drop": [(" ЈУ Службени гласник Републике Српске, Бања Лука", "српског народа")]},
        "58/09": {"url": MPER.format("20260106203913") + "IzmeneZakonPrivrednaDru%C5%A1tva5809.pdf",
                  "file": "IzmeneZakonPrivrednaDrustva5809.pdf", "decode": "yu_cyrillic",
                  "start": "Члан 1.\n(1) У Закону о привредним друштвима", "end": "Број: 01-961/09",
                  "drop": [(" Страна 2 - Број 58", "30. јун 2009.")]},
        "100/11": {"url": MPER.format("20260106213841") + "IzmeneZakonPrivrednaDru%C5%A1tva10011.pdf",
                   "file": "IzmeneZakonPrivrednaDrustva10011.pdf",
                   "start": "ЗА КОН\nО ИЗ МЈЕ НА МА И ДО ПУ НА МА ЗА КО НА О", "end": "Број: 01-1417/11"},
        "67/13": {"url": MPER.format("20260106222022") + "IzmeneZakonPrivrednaDru%C5%A1tva6713.pdf",
                  "file": "IzmeneZakonPrivrednaDrustva6713.pdf",
                  "start": "ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О\nПРИВРЕДНИМ ДРУШТВИМА", "end": "Број: 01-1670/13",
                  "drop": [("8.08.2013. СЛУЖБЕНИ ГЛАСНИК", "Број 67 23")]},
        "82/19": {"url": MPER.format("20260107013710") + "Izmjene%20zakona%20o%20privrednim%20dru%C5%A1tvima%2082%2019.pdf",
                  "file": "Izmjene_zakona_o_privrednim_drustvima_82_19.pdf",
                  "start": "ЗАКОН\nО ИЗМЈЕНАМА ЗАКОНА О ПРИВРЕДНИМ ДРУШТВИМА", "end": "Број: 02/1-021-897/19",
                  "drop": [("14 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ", "Број 82 4.10.2019.")]},
        "17/23": {"url": MPER.format("20260106203921") + "Zakon%20o%20izmjenama%20zakona%20o%20privrednim%20dru%C5%A1tvima%2017%2023%20.pdf",
                  "file": "Zakon_o_izmjenama_zakona_o_privrednim_drustvima_17_23.pdf",
                  "start": "ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О\nПРИВРЕДНИМ ДРУШТВИМА", "end": "Број: 02/1-021-98/23",
                  "lookalikes": True},   # Latin 'o' and 'C' typed in Cyrillic words ('oроку')
    },
    "cyrillic": True,        # the gazette prints it in Cyrillic, the adopted text is Latin (MH-413's option)
    "division_dash": False,  # the page prints 'I - ОРТАЧКО ДРУШТВО', but 'Дио други' and its title on two lines
    "amendments": [
        # 58/09: the Assembly's law page prints the text and links no file
        {"act": "58/09", "url": "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/zakon-o-izmjenama-zakona-o-privrednim-"
                                "drustvima", "file": "zakon-o-izmjenama-zakona-o-privrednim-drustvima.html",
         "start": "Član 1.\n1) U Zakonu", "end": "Broj: 01-961/09", "compare": True},
        # 100/11: the Latin law page links the file of 67/13; the Cyrillic page (/ci/) links the adopted text, in Cyrillic
        {"act": "100/11", "url": RS_ASSEMBLY + "zakon_o_izmjenama_i_dopunama_zakona_oprivrednim_drustvima.zip",
         "file": "zakon_o_izmjenama_i_dopunama_zakona_oprivrednim_drustvima.zip", "end": "Број: 01-1417/11",
         "compare_spaced": True, "gazette_wording": GAZETTE_WORDING_100_11},
        {"act": "67/13", "url": RS_ASSEMBLY + "Zakon_o_izmj_i_dop_Zakona_o_privrednim_drustvima_1.zip",
         "file": "Zakon_o_izmj_i_dop_Zakona_o_privrednim_drustvima_1.zip", "end": "Broj: 01-1670/13", "compare": True,
         "gazette_wording": GAZETTE_WORDING_67_13},
        # 100/17: no gazette page found (not among the Ministry's copies)
        {"act": "100/17", "url": RS_ASSEMBLY + "Zakon%20o%20izmjenama%20i%20dopuni%20Zakona%20o%20privrednim%20drustvima_ci.zip",
         "file": "Zakon_o_izmjenama_i_dopuni_Zakona_o_privrednim_drustvima_ci.zip", "end": "Број: 02/1-021-1096/17", "cyrillic_text": True},
        {"act": "82/19", "url": RS_ASSEMBLY + "Zak%20o%20izmj%20Zak%20o%20privrednim%20drustvima_la.zip",
         "file": "Zak_o_izmj_Zak_o_privrednim_drustvima_la.zip", "end": "PREDSJEDNIK\nBroj: 02/1-021-897/19", "compare": True,
         "gazette_wording": GAZETTE_WORDING_82_19},
        {"act": "17/23", "url": RS_ASSEMBLY + "Zakon%20o%20izmj%20i%20dop%20Zakona%20o%20privrednim%20drustvima_la.zip",
         "file": "Zakon_o_izmj_i_dop_Zakona_o_privrednim_drustvima_la.zip", "end": "Broj: 02/1-021-98/23", "compare": True,
         "gazette_wording": GAZETTE_WORDING_17_23},
        # 45/25: no gazette page found; the Assembly's Cyrillic text
        {"act": "45/25", "url": RS_ASSEMBLY + "zakon_o_izmj_i_dop_zakona_o_privrednim_drustvima_ci.zip",
         "file": "zakon_o_izmj_i_dop_zakona_o_privrednim_drustvima_ci.zip", "end": "Број: 02/1-021", "cyrillic_text": True},
    ],
    "corrections": correction_edits(CORRECTIONS_127_08),
    "notes": [
        "No official consolidated text: the adopted text of 127/08 (National Assembly of Republika Srpska) corrected to the gazette "
        "page and written in Cyrillic, as Službeni glasnik Republike Srpske prints it, with the seven amending laws applied (58/09, "
        "100/11, 67/13, 100/17, 82/19, 17/23, 45/25).",
        "Gazette pages of 127/08, 58/09, 100/11, 67/13, 82/19 and 17/23: copies of the Ministry of Energy and Mining (vladars.rs, read "
        "in the Wayback Machine). None was found of 100/17 and 45/25: their edits were checked against the Assembly's Cyrillic text only.",
        "58/09 čl. 2 (čl. 446) put off the application of the law from 1 July 2009 to 1 January 2010.",
        "67/13 čl. 3 ('u odgovarajućem padežu'): 'sudski registar' replaced by 'registar poslovnih subjekata' in the whole text as it "
        "then stood; 67/13 čl. 19: 'kontrolni akcionar' by 'otkupilac' in čl. 438 to 438d.",
        "čl. 235 (17/23 čl. 29) and čl. 243a (100/17 čl. 5) were deleted: kept as '(брисано)' without their titles.",
        "Kept as printed: čl. 165 st. 2 and čl. 323 st. 2 have no item г); čl. 291 st. 1 v) ends with a point before the item g) that "
        "17/23 čl. 34 added; čl. 441 st. 3 has no 'и' before its last item after 17/23 čl. 49; 45/25 čl. 3 prints the heading of čl. "
        "443b as '443б.'; čl. 210 st. 6 still says 'тачка г)' although 67/13 čl. 8 made the dividend item д).",
        "17/23 čl. 50 and 45/25 čl. 3 add čl. 443a and 443b, whose 'овог закона' speaks of the entry into force of the amending law.",
    ],
    "recipe": "company.py",
    "other_urls": ["https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni?combine=privrednim%20dru%C5%A1tvima"],
}

MARKER = re.compile(r"^(DIO|GLAVA|ODJELJAK|PODODJELJAK)\s+\d+\s*:")
CAPITALS = re.compile(r"^[A-ZČĆŽŠĐ][A-ZČĆŽŠĐ ,-]+$")
NUMBERED_CAPITALS = re.compile(r"^\d+\.\s+[A-ZČĆŽŠĐ][A-ZČĆŽŠĐ ,-]+$")


def fold_subsections(lines: list[str]) -> list[str]:
    """Writes each PODODJELJAK title, and a numbered title under it, as one title with its ODJELJAK (module doc)."""
    out: list[str] = []
    odjeljak = pododjeljak = ""
    last = ""   # "odjeljak" or "pododjeljak" when the line before was such a title
    for line in lines:
        if line.startswith("ODJELJAK") and MARKER.match(line):
            odjeljak, pododjeljak, last = line, "", "odjeljak"
            out.append(line)
        elif last == "odjeljak" and CAPITALS.match(line) and not MARKER.match(line):   # a title wrapped over two lines
            odjeljak = out[-1] = f"{out[-1]} {line}"
        elif line.startswith("PODODJELJAK") and MARKER.match(line):
            if not odjeljak:
                raise SystemExit(f"PODODJELJAK before any ODJELJAK: {line!r}")
            pododjeljak, last = line, "pododjeljak"
            out.append(f"{odjeljak} / {pododjeljak}")
        elif pododjeljak and NUMBERED_CAPITALS.match(line):
            if last == "pododjeljak":
                out[-1] = f"{out[-1]} / {line}"
            else:
                out.append(f"{odjeljak} / {pododjeljak} / {line}")
            last = ""
        else:
            if MARKER.match(line):   # DIO, GLAVA
                odjeljak = pododjeljak = ""
            last = ""
            out.append(line)
    return out


LABEL = re.compile(r"^(\(\d+\)|\d{1,2}\)|[a-zčćžšđ]{1,2}\))(?:\s+|(?=[A-ZČĆŽŠĐ]))")
LABEL_TITLE = re.compile(r"^(DIO|GLAVA|POGLAVLJE|ODJELJAK)\s|^(Glava|Poglavlje|Odjeljak)\s+[IVXLC\dA-Z]+\.")
LABEL_ARTICLE = re.compile(r"^Član\s+(\d+[a-z]?)\.?(?:\s+(\(.*\)))?$")
# a paragraph number or point label the PDF's text layer runs into the line before ("… društva. (5) Prokura …"),
# not a reference ("stava (1) tač. b) i c)")
GLUED = re.compile(r"(?<=[.:;])(?<!tač\.)(?<!čl\.)(?<!st\.) (?=\(\d+\) [A-ZČĆŽŠĐ]|[a-z]{1,2}\) |\d{1,2}\) )")


def article_bodies(lines: list[str], glued: bool = False) -> dict[str, list[tuple[int, str]]]:
    """Each article's text lines (index in `lines`, text), the article heading and its title left out. Division titles
    end an article; a title whose parenthesis is still open goes on over the next lines ("POGLAVLJE VI. (… PODJELA" /
    "DIONIČKOG DRUŠTVA)"). With glued (a PDF's text layer): the title may follow the heading on its line ("Član 184.
    (Rezerve)") or run into the first line of text ("(Valjanost poslova) Poslovi …"), labels run into the line before
    are split off (GLUED), and a line that starts with a number after "čl."/"tač."/"st." continues the line before."""
    out: dict[str, list[tuple[int, str]]] = {}
    current = None
    title_needed = False
    open_title = 0
    for i, line in enumerate(lines):
        if open_title > 0:
            open_title += line.count("(") - line.count(")")
            continue
        m = LABEL_ARTICLE.match(line)
        if m:
            current = m.group(1)
            if current in out:
                raise SystemExit(f"restore_labels: article {current} twice")
            out[current] = []
            title_needed = not m.group(2)
            continue
        if LABEL_TITLE.match(line):
            current = None
            open_title = line.count("(") - line.count(")")
            continue
        if current is None:
            continue
        if title_needed:
            title_needed = False
            if glued:
                t = re.match(r"^\([^()]*(?:\([^()]*\)[^()]*)*\)\s*(.*)$", line)
                if t and not LABEL.match(line):
                    if t.group(1):
                        out[current].append((i, t.group(1)))
                    continue
            elif line.startswith("(") and line.endswith(")") and not LABEL.match(line):
                continue
        parts = GLUED.split(line) if glued else [line]
        for part in parts:
            body = out[current]
            if glued and body and re.match(r"\d", part) and re.search(r"\b(čl|tač|st)\.$", body[-1][1]):
                body[-1] = (body[-1][0], body[-1][1] + " " + part)
            else:
                body.append((i, part))
    return out


def comparable(text: str) -> str:
    return re.sub(r"[\W_]+", "", LABEL.sub("", text).lower())


def restore_labels(lines: list[str], labelled: list[str], differ: list[str]) -> tuple[list[str], list[str]]:
    """Gives each line of `lines` the paragraph number or point label of its counterpart in `labelled` (module doc).
    `differ`: the articles whose wording differs between the two (beyond spaces and punctuation); any other difference
    stops the run. Returns the lines and a note for meta.json."""
    base, other = article_bodies(lines), article_bodies(labelled, glued=True)
    if sorted(base) != sorted(other):
        raise SystemExit(f"restore_labels: articles only in the text {sorted(set(base) - set(other))}, only in the "
                         f"labelled copy {sorted(set(other) - set(base))}")
    out = list(lines)
    paragraphs = points = printed = 0
    differing = []
    for number, body in base.items():
        twin = other[number]
        if len(body) != len(twin):
            raise SystemExit(f"restore_labels: čl. {number} has {len(body)} lines in the text, {len(twin)} in the "
                             f"labelled copy")
        for (i, text), (_, labelled_text) in zip(body, twin):
            a, b = comparable(text), comparable(labelled_text)
            if difflib.SequenceMatcher(None, a, b, autojunk=False).ratio() < 0.9:
                raise SystemExit(f"restore_labels: čl. {number}: {text[:60]!r} does not match {labelled_text[:60]!r}")
            if a != b and f"čl. {number}" not in differing:
                differing.append(f"čl. {number}")
            m = LABEL.match(labelled_text)
            if not m:
                if LABEL.match(text):
                    raise SystemExit(f"restore_labels: čl. {number}: {text[:40]!r} has a label, its counterpart none")
                continue
            label = m.group(1)
            if text.startswith(label + " "):
                printed += 1
            elif LABEL.match(text):
                raise SystemExit(f"restore_labels: čl. {number}: {text[:40]!r}, but the labelled copy has {label!r}")
            else:
                out[i] = f"{label} {text}"
                if label.startswith("("):
                    paragraphs += 1
                else:
                    points += 1
    if differing != differ:
        raise SystemExit(f"restore_labels: wording differs in {differing}, expected {differ}")
    note = (f"Labels restored from the labelled copy: {paragraphs} paragraph numbers and {points} point labels, in "
            f"{len(base)} articles whose lines all correspond one to one; {printed} labels the text already printed "
            f"were checked.")
    return out, [note]


def build(key: str, offline: bool) -> None:
    act = ACTS[key]
    folder = ROOT / "corpus" / act["jurisdiction"] / act["slug"]
    labels = act.get("labels")
    if offline:
        raws = sorted(p for p in (folder / "raw").glob("*") if not p.name.startswith("labels-"))
        if len(raws) != 1:
            raise SystemExit(f"{key}: expected one file in {folder / 'raw'}, found {len(raws)}")
        raw, content_type, name = raws[0].read_bytes(), "", raws[0].name
        if labels:
            labelled_raws = sorted((folder / "raw").glob("labels-*"))
            if len(labelled_raws) != 1:
                raise SystemExit(f"{key}: expected one labels-* file in {folder / 'raw'}, found {len(labelled_raws)}")
            labelled_raw, labelled_type, labelled_name = labelled_raws[0].read_bytes(), "", labelled_raws[0].name
    else:
        raw, content_type, name = download(act["url"])
        if labels:
            labelled_raw, labelled_type, labelled_name = download(labels["url"])
        (folder / "raw").mkdir(parents=True, exist_ok=True)
        for old in (folder / "raw").glob("*"):
            old.unlink()
        (folder / "raw" / raw_name(name, content_type, raw)).write_bytes(raw)
        if labels:
            labelled_name = "labels-" + raw_name(labelled_name, labelled_type, labelled_raw)
            (folder / "raw" / labelled_name).write_bytes(labelled_raw)
    lines = fbih_register.text_lines(raw) if act.get("register_html") else lines_of(raw, name, content_type)
    if act.get("start"):
        lines = lines[lines.index(act["start"]):]
    if act.get("end"):
        lines = lines[:lines.index(act["end"])]
    lines, notes = prepare(lines, translate=act.get("translate"), replace=act["replace"], join=act["join"])
    for old, new in act.get("text_replace", []):
        hits = [i for i, line in enumerate(lines) if old in line]
        if len(hits) != 1:
            raise SystemExit(f"{key}: {len(hits)} lines hold {old!r}, expected 1")
        lines[hits[0]] = lines[hits[0]].replace(old, new)
        notes.append(f"A letter the PDF's text layer gives wrong corrected: {old!r} to {new!r}.")
    if labels:
        lines, label_notes = restore_labels(lines, lines_of(labelled_raw, labelled_name, labelled_type),
                                            labels["differ"])
        notes += label_notes
    lines, splits = split_lines(lines, act.get("split", []))
    if splits:
        notes.append("Lines that print two paragraphs or list items as one, split: " + "; ".join(splits) + ".")
    if act.get("subsections"):
        lines = fold_subsections(lines)
    notes = act["notes"] + notes
    articles = split_articles(lines, **act["layout"])
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{key}: irregular article sequence: {problems}")
    if act.get("edits"):
        edits_path = ROOT / "scripts" / "corpus" / "amendments" / act["edits"]
        log = amend.apply(articles, json.loads(edits_path.read_text(encoding="utf8")))
        notes.append(f"Amendments applied (edits in scripts/corpus/amendments/{act['edits']}): " + "; ".join(log) + ".")
    meta = {
        "title": act["title"],
        "jurisdiction": act["jurisdiction"],
        "rank": "law",
        "gazette": act["gazette"],
        "source_urls": ([act["url"], act["page"]] + ([labels["url"], labels["page"]] if labels else [])
                        + act.get("amendment_urls", [])),
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": act["consolidated"],
        "articles": count_articles(articles),
        "notes": notes,
    }
    if act.get("published"):
        meta["published"] = act["published"]
    if (folder / "meta.json").exists():   # keep what later stages added (MH-63, MH-259)
        old = json.loads((folder / "meta.json").read_text(encoding="utf8"))
        for k in ("norms_partial", "published", "validity"):
            if old.get(k):
                meta[k] = old[k]
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the originals from the acts' raw/ folders")
    parser.add_argument("--only", choices=sorted(ACTS) + sorted(RS_ACTS))
    parser.add_argument("--compare", action="store_true",
                        help="RS acts: print every word difference between the Assembly's text and the gazette page")
    args = parser.parse_args()
    for key in ACTS:
        if args.only in (None, key):
            build(key, args.offline)
    for key, act in RS_ACTS.items():
        if args.only in (None, key):
            rs_education.build(act, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
