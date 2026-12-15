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

BRCKO_ENTERPRISES = "Zakon o preduzec-ima Brc--ko Distrikta BiH"
BRCKO_REGISTRATION = "Zakon o registraciji poslovnih subjekata"

FBIH_REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"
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
                           "Zak_o%20izmj_%20i%20dop_%20Zak_%20o%20reg_%20poslovnih_sub_%20bos.pdf"],
        "jurisdiction": "fbih",
        "slug": "zakon-o-registraciji-poslovnih-subjekata-u-federaciji-bosne-i-hercegovine",
        "title": "Zakon o registraciji poslovnih subjekata u Federaciji Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 27/05, 68/05, 43/09, 63/14, 85/21",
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
    lines, notes = prepare(lines, translate=act.get("translate"), replace=act["replace"], join=act["join"])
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
    if (folder / "meta.json").exists():   # keep what later stages added (MH-63, MH-259)
        old = json.loads((folder / "meta.json").read_text(encoding="utf8"))
        for k in ("norms_partial", "published"):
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
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for key in ACTS:
        if args.only in (None, key):
            build(key, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
