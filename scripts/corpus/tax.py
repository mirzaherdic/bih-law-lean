#!/usr/bin/env python3
"""Ingests the tax laws (roadmap phase 4, tax sweep) of the state and Brčko District (MH-73) and of FBiH (MH-288).

  python3 scripts/corpus/tax.py [--offline] [--only KEY]

  state-vat       Zakon o porezu na dodatu vrijednost: the Parliamentary Assembly's unofficial consolidated text
                  (april 2025.; 9/05 … 20/25), PDF from parlament.ba.
  state-excise    Zakon o akcizama u Bosni i Hercegovini: the same, august 2022. (49/09 … 50/22).
  state-enforced  Zakon o postupku prinudne naplate indirektnih poreza: the same, oktobar 2016. (89/05, 62/11).
  state-procedure Zakon o postupku indirektnog oporezivanja: the 89/05 text posted by the Indirect Taxation Authority
                  (uino.gov.ba) with 100/13 applied by amend.py.
  state-system    Zakon o sistemu indirektnog oporezivanja u Bosni i Hercegovini: the 44/03 Bosnian text posted
                  by the same, with 52/04, 34/07, 4/08, 49/09, 32/13 and 91/17 applied by amend.py.
  brcko-admin     Zakon o Poreznoj upravi Brčko distrikta Bosne i Hercegovine 11/20, PDF from the Assembly's register.
  brcko-profit    Zakon o porezu na dobit: the official consolidated text 17/22 with 38/22 applied by amend.py.
  brcko-income    Zakon o porezu na dohodak: the Assembly's unofficial consolidated version (60/10, 14/17, 24/20)
                  with 21/22, 45/22 and 5/25 applied by amend.py.

  fbih-income     Zakon o porezu na dohodak: the Tax Administration of FBiH's unofficial consolidated text (10/08, 9/10,
                  44/11, 7/13, 65/13), PDF from pufbih.ba, with two slips corrected to 65/13 by amend.py.
  fbih-profit     Zakon o porezu na dobit: the same (15/16, 15/20), one slip corrected to 15/20.
  fbih-admin      Zakon o Poreznoj upravi Federacije Bosne i Hercegovine: the same (33/02 … 44/22).

The FBiH texts are listed by the Tax Administration's site (a JavaScript app) through its API,
https://pufbih.ba/api/regulations/public/all: one entry per law, with the consolidated text ("main"), the original
("prociscena", despite the name) and the amending acts ("dopune"), each with a PDF link (MH-288).

The RS tax laws have no consolidated text on an official site; scripts/corpus/rs_tax.py builds them (MH-289). The state
Zakon o sistemu indirektnog oporezivanja u Bosni i Hercegovini is state-system below (MH-290): the UIO Bosnian text of
44/03 with 52/04, 34/07, 4/08, 49/09, 32/13 and 91/17 applied by amend.py.

fetch_act.py's splitter is used in-process, after corrections of the extracted lines, each written to meta.json notes:
  - "replace" and "join" (fetch_act.prepare): a line the PDF draws out of order, a title printed on one line with
    the article's text, a sentence broken across lines, characters of an old font;
  - an article title in parentheses printed on one line with the article's first sentence ("(Stupanje na snagu)
    Ovaj zakon …") goes on its own line;
  - "translate": characters a PDF font maps to wrong code points (the Symbol bullet U+F0B7 read as "•").
Edits of amending acts are in scripts/corpus/amendments/<jurisdiction>-<slug>.json.

--offline re-splits the originals already downloaded to corpus/<jurisdiction>/<slug>/raw/.
"""
import argparse
import datetime as dt
import json
import re
import sys
import urllib.parse
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import amend  # noqa: E402
from fetch_act import (ROOT, check_sequence, count_articles, download, lines_of, prepare, raw_name,  # noqa: E402
                       split_articles)

# "(Stupanje na snagu) Ovaj zakon …": an article title in parentheses followed by text on the same line.
TITLE_AND_TEXT = re.compile(r"^(\([^()]{2,120}\))\s+(\S.*)$")
HEADING = re.compile(r"^„?“?Član \d+[a-z]?\.?$")

PARLAMENT = "https://www.parlament.ba/law/"
UIO = "https://www.uino.gov.ba/portal/wp-content/uploads/PROPISI/"
BRCKO = "https://skupstinabd.ba/3-zakon/ba/"
PUFBIH = "https://www.pufbih.ba/v1/public/upload/zakoni/"
PUFBIH_CDN = "https://ik.imagekit.io/9qcwbg8wl/"   # the media store the Tax Administration's site links its PDFs from
PUFBIH_API = "https://pufbih.ba/api/regulations/public/all"


def brcko_url(folder: str, name: str) -> str:
    return BRCKO + urllib.parse.quote(f"{folder}/{name}")


def brcko_page(folder: str) -> str:
    return "https://skupstinabd.ba/index.php/ba/zakon.html?lang=ba&id=" + urllib.parse.quote("/" + folder)


VAT_67_NEW = ("3. Fizičko lice iz člana 54a. ovog zakona kojem bude naknadno naplaćen PDV čini prekršaj koji podliježe "
              "novčanoj kazni u rasponu od 5.000 KM do 10.000 KM.")

VAT_CHECKED = ("The act lists of Službeni glasnik BiH 2011–2026 (gazette_toc.py) show no act amending the law after 20/25 "
               "(checked 2026-12-14); the Indirect Taxation Authority (uino.gov.ba, 'Propisi / Porezi') lists the same "
               "amending acts.")

# Brčko Zakon o porezu na dohodak čl. 25: paragraph (15) printed on the line of (14).
CL25_14 = ("(14) Rezidentni porezni obveznik može lični odbitak uvećati i za iznos troškova školovanja djece. (15) Pod "
           "troškovima školovanja iz stava 14 ovoga člana podrazumijeva se uplata školarine.")

# The Assembly's letterhead, printed at the top of a page inside the text of a law.
BRCKO_LETTERHEAD = ["BOSNA I HERCEGOVINA", "БОСНА И ХЕРЦЕГОВИНА", "Brčko distrikt BiH Брчко дистрикт БиХ", "SKUPŠTINA",
                    "BRČKO DISTRIKTA BiH", "СКУПШТИНА", "БРЧКО ДИСТРИКТА БиХ",
                    "Mladena Maglova 2, 76100 Brčko distrikt BiH, telefon i faks: 049/215-516 Младена Маглова 2, 76100 "
                    "Брчко дистрикт БиХ, тел. и факс: 049/215-516"]

ACTS = {
    "state-vat": {
        "url": PARLAMENT + "DownloadDocument?lawDocumentId=5426be0d-4bfe-46ae-a2f1-d2a7545cce55&langTag=bs",
        "page": PARLAMENT + "LawDetails?lawId=1228",
        "jurisdiction": "state",
        "slug": "zakon-o-porezu-na-dodatu-vrijednost",
        "title": "Zakon o porezu na dodatu vrijednost",
        "gazette": "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25",
        "consolidated": True,
        "layout": {"title_below": True, "line_paragraphs": True},
        "join": [
            "Osnovica iz stava 3. ovog člana umanjuje se i za unaprijed plaćene iznose",
            "Porez na promet proizvoda i usluga u vezi s kojim se javlja obaveza obračunavanja do",
            "Liste popisanih zaliha s naznačenim porezom na promet obveznici dostavljaju UIO do",
            "Lica iz stava 1. ovog člana obavezna su zahtjev za registraciju podnijeti UIO",
            "Član 37. ovog zakona ne primjenjuje se na dobra na zalihama",
            "13. na fakturi ne iskaže PDV ili druge podatke iz kojih se iznos PDV može odbiti saglasno čl.",
        ],
        "edits": "state-zakon-o-porezu-na-dodatu-vrijednost.json",
        "replace": [
            # 20/25 čl. 2 adds a paragraph after čl. 67 st. 2; the consolidation prints it as point 3 of st. 1.
            (VAT_67_NEW, ""),
            ("Ovlašteno lice koje radi za pravno lice podliježe istoj novčanoj kazni kao i pravno lice kako je propisano "
             "prethodnim stavom.",
             "Ovlašteno lice koje radi za pravno lice podliježe istoj novčanoj kazni kao i pravno lice kako je propisano "
             "prethodnim stavom.\n" + VAT_67_NEW[3:]),
            ("Prestanak važenja propisa Od 1.1.2006. godine prestaje se primjenjivati Zakon o porezu na promet proizvoda "
             "i usluga (\"Službeni glasnik BiH\", broj 62/04).",
             "Prestanak važenja propisa\nOd 1.1.2006. godine prestaje se primjenjivati Zakon o porezu na promet "
             "proizvoda i usluga (\"Službeni glasnik BiH\", broj 62/04)."),
            ("Stupanje na snagu Ovaj Zakon stupa na snagu 15 dana od dana objavljivanja u \"Službenom glasniku BiH\", a "
             "primjenjuje se od 1.1.2006. godine, izuzev odredbi sadržanih u čl. 72. do 79. ovog zakona, koje se "
             "primjenjuju od 1.7.2005. godine.",
             "Stupanje na snagu\nOvaj Zakon stupa na snagu 15 dana od dana objavljivanja u \"Službenom glasniku BiH\", "
             "a primjenjuje se od 1.1.2006. godine, izuzev odredbi sadržanih u čl. 72. do 79. ovog zakona, koje se "
             "primjenjuju od 1.7.2005. godine."),
        ],
        "notes": [
            "Text: Parliamentary Assembly of BiH, 'Zakon o porezu na dodatu vrijednost - Neslužbeni prečišćeni tekst "
            "(april 2025.)' (lawId=1228), PDF with a text layer. Its footnote lists the acts it contains: the law 9/05 "
            "and the amending acts 35/05, 100/08, 33/17, 46/23, 80/23 and 20/25 (each marked in another type face, "
            "not kept), and says the consolidated text is unofficial and cannot be relied on for official purposes.",
            "Title as printed in the consolidated text and in the Bosnian edition of the amending acts 46/23, 80/23 "
            "and 20/25 ('dodatu'); the Croatian edition has 'dodanu', as the Indirect Taxation Authority's list does.",
            "Paragraphs are not numbered: each line that is not a list item is a paragraph (cited by position, "
            "'stava 2. ovog člana'). Points are numbered '1.', '2.' and kept with the paragraph that introduces them. "
            "The article titles are printed under the headings ('Član 1.' / 'Teritorijalna primjena').",
            "After čl. 83 the consolidated text quotes the final articles of the amending acts, each introduced by "
            "'*** \"Službeni glasnik BiH\", broj …'; they are not part of the law's text and are cut. Among them: 46/23 "
            "čl. 2 (in force on the eighth day, applied from the start of application of the rules under čl. 208 of "
            "the Zakon o carinskoj politici) is 33/17 čl. 2; 46/23 čl. 2 and 20/25 čl. 3 oblige the Upravni odbor UIO "
            "to adopt bylaws.",
            "The consolidation was compared with the Bosnian text of the last three amending acts, 46/23, 80/23 and "
            "20/25 (their Službeni glasnik BiH pages, posted by the Indirect Taxation Authority, uino.gov.ba), and "
            "with the original 9/05 for čl. 57 and čl. 67 "
            "(UIO copy). Three provisions were corrected to what the amending acts say (edits in "
            "scripts/corpus/amendments/state-zakon-o-porezu-na-dodatu-vrijednost.json, and two line moves above): "
            "čl. 5: 46/23 čl. 1 adds point 3 to st. 2 'nakon tačke 2.'; the consolidation prints it after st. 3, so "
            "it is moved into st. 2. čl. 57 st. 1: 80/23 čl. 1 replaces the words '50.000 KM' by '100.000 KM' in "
            "st. 1, which holds them twice; the consolidation replaced only the second. čl. 67: 20/25 čl. 2 adds a "
            "paragraph after st. 2 ('Dosadašnji stav 3. postaje stav 4.'); the consolidation prints it as point 3 "
            "of st. 1 and renumbers the points 3 to 14 of 9/05 as 4 to 15. Here the points keep their numbers 1 to "
            "14 and the new text is st. 3 ('Fizičko lice iz člana 54a. …'), after st. 2 ('Ovlašteno lice …') and "
            "before the former st. 3, now st. 4 ('Kazne koje su propisane st. 1. i 2. …'). The amending acts "
            "before 46/23 were not compared.",
            VAT_CHECKED,
        ],
    },
    "state-excise": {
        "url": PARLAMENT + "DownloadDocument?lawDocumentId=6ea2c02f-7013-4eed-abc3-48f331fb7372&langTag=bs",
        "page": PARLAMENT + "LawDetails?lawId=1186",
        "jurisdiction": "state",
        "slug": "zakon-o-akcizama-u-bosni-i-hercegovini",
        "title": "Zakon o akcizama u Bosni i Hercegovini",
        "gazette": "Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22",
        "consolidated": True,
        "layout": {},
        "join": [
            "(3) Odluka Upravnog odbora o specifičnoj akcizi iz stava (2) ovog člana",
            "(1) Uz novčanu kaznu pravnom licu i poduzetniku izreći će se zaštitna mjera",
        ],
        "replace": [
            ("(1) Osnovica akcize određena je:", ""),
            ("(Osnovica akcize)", "(Osnovica akcize)\n(1) Osnovica akcize određena je:"),
        ],
        "notes": [
            "Text: Parliamentary Assembly of BiH, 'Zakon o akcizama Bosne i Hercegovine - Neslužbeni prečišćeni tekst "
            "(august 2022.)' (lawId=1186), PDF with a text layer; the title inside the PDF and in the act is 'Zakon o "
            "akcizama u Bosni i Hercegovini'. Its footnote lists the acts it contains: the law 49/09 and the amending "
            "acts 49/14, 60/14, 91/17 and 50/22 (marked in other type faces, not kept), and says the text is for "
            "internal use and cannot be relied on officially.",
            "The act lists of Službeni glasnik BiH 2011–2026 (gazette_toc.py) show no act amending the law after 50/22 "
            "(checked 2026-12-14); the Indirect Taxation Authority (uino.gov.ba, 'Propisi / Porezi') lists the same "
            "amending acts.",
        ],
    },
    "state-enforced": {
        "url": PARLAMENT + "DownloadDocument?lawDocumentId=e023cdc1-8f2e-4edc-9c39-006b8af9552c&langTag=bs",
        "page": PARLAMENT + "LawDetails?lawId=1120",
        "jurisdiction": "state",
        "slug": "zakon-o-postupku-prinudne-naplate-indirektnih-poreza",
        "title": "Zakon o postupku prinudne naplate indirektnih poreza",
        "gazette": "Službeni glasnik BiH 89/05, 62/11",
        "consolidated": True,
        "layout": {},
        "join": [],
        "replace": [
            ("DIO III. POSTUPAK PROTIV ODGOVORNIH LICA OSIM GLAVNOG DU@NIKA I",
             "DIO III. POSTUPAK PROTIV ODGOVORNIH LICA OSIM GLAVNOG DUŽNIKA I"),
            ("DIO IV. POSEBNE I ZAVR[NE ODREDBE", "DIO IV. POSEBNE I ZAVRŠNE ODREDBE"),
        ],
        "notes": [
            "Text: Parliamentary Assembly of BiH, 'Zakon o postupku prinudne naplate indirektnih poreza - Neslužbeni "
            "prečišćeni tekst (oktobar 2016.)' (lawId=1120), PDF with a text layer. Its footnote lists the law 89/05 "
            "and the amending act 62/11 (marked in italics, not kept).",
            "Two division titles are set in an old font that prints 'Ž' as '@' and 'Š' as '[' ('DU@NIKA', 'ZAVR[NE'); "
            "corrected.",
            "Kept as published: čl. 2 st. 3 cites the Zakon o postupku indirektnog oporezivanja as '(\"Službeni glasnik "
            "BiH\", br. /05)', without the issue number.",
            "The act lists of Službeni glasnik BiH 2011–2026 (gazette_toc.py) show no act amending the law after 62/11 "
            "(checked 2026-12-14); the Indirect Taxation Authority (uino.gov.ba, 'Propisi / Prinudna naplata') lists "
            "89/05 and 62/11 only.",
        ],
    },
    "state-procedure": {
        "url": UIO + "1_UIO/3_Zakon_o_postupku_indirektnog_oporeivanja/1_Zakon/B/"
               "B-1-Zakon-o-postupku-indirektnog-oporezivanja-Sluzbeni-glasnik-BiH-broj-8905.pdf",
        "page": "https://www.uino.gov.ba/portal/wp-json/wp/v2/media?search=postupku%20indirektnog",
        "amendment_urls": [UIO + "1_UIO/3_Zakon_o_postupku_indirektnog_oporeivanja/1_Zakon/B/"
                           "B-1-1-Zakon-o-izmjenama-Zakona-o-postupku-indirektnog-oporezivanja-Sluzbeni-glasnik-BiH-"
                           "broj-10013.pdf"],
        "jurisdiction": "state",
        "slug": "zakon-o-postupku-indirektnog-oporezivanja",
        "title": "Zakon o postupku indirektnog oporezivanja",
        "gazette": "Službeni glasnik BiH 89/05, 100/13",
        "consolidated": False,
        "layout": {},
        "join": ["(1) Ako ovim zakonom nije drugačije propisano, na postupak indirektnog oporezivanja supsidijarno",
                 "b) zahtjevu stranke - od dana kada je zahtjev upućen preporučenom poštom, tj. uručen"],
        "replace": [],
        "edits": "state-zakon-o-postupku-indirektnog-oporezivanja.json",
        "notes": [
            "Text: the Indirect Taxation Authority of BiH (uino.gov.ba, its regulations folder '1_UIO', found through "
            "the site's WordPress media search), Bosnian text of the law as adopted (8. and 28. 11. 2005) and "
            "published in Službeni glasnik BiH 89/05: a typeset copy with a text layer, not the gazette page; not "
            "compared with the gazette (the act pages of sluzbenilist.ba start about 2009). The enacting clause above "
            "the title is left out.",
            "The Zakon o izmjenama Zakona o postupku indirektnog oporezivanja (100/13; UIO copy of the Bosnian text) is "
            "applied by amend.py: čl. 10 st. 1 (0,04%), čl. 11 st. 1 (5%), čl. 52 replaced. Its čl. 52 st. 4 and 5 each "
            "carry a second sentence on a line of its own, kept so; the closing quotation mark of the replaced "
            "article is dropped. The act lists of Službeni glasnik BiH 2011–2026 show no other act amending the law "
            "(checked 2026-12-14); the UIO lists 89/05 and 100/13 only.",
            "Kept as published: čl. 2 st. 1 cites the Zakon o upravnom postupku as '(\"Službeni glasnik BiH\", br. / "
            "29/02)'.",
        ],
    },
    "state-system": {
        "url": UIO + "1_UIO/1_Zakon_o_sistemu_indirektnog_oporezivanja_u_BiH/B/B-1-Zakon-o-sistemu-indirektnog-oporezivanja-u-BiH-Sluzbeni-glasnik-BiH-broj-4403.pdf",
        "page": "https://www.uino.gov.ba/portal/wp-json/wp/v2/media?search=sistemu%20indirektnog",
        "amendment_urls": [
            UIO + "1_UIO/1_Zakon_o_sistemu_indirektnog_oporezivanja_u_BiH/B/B-1-1-Zakon-o-izmjenama-i-dopunama-Zakona-o-sistemu-indirektnog-oporezivanja-u-BiH.pdf",
            UIO + "1_UIO/1_Zakon_o_sistemu_indirektnog_oporezivanja_u_BiH/B/B-1-2-Zakon-o-izmjenama-i-dopunama-Zakona-o-sistemu-indirektnog-oporezivanja-u-BiH.pdf",
            UIO + "1_UIO/1_Zakon_o_sistemu_indirektnog_oporezivanja_u_BiH/B/B-1-3-Zakon-o-izmjenama-i-dopunama-Zakona-o-sistemu-indirektnog-oporezivanja-u-BiH.pdf",
            UIO + "1_UIO/1_Zakon_o_sistemu_indirektnog_oporezivanja_u_BiH/B/B-1-4-Zakon-o-izmjenama-i-dopunama-Zakona-o-sistemu-indirektnog-oporezivanja-u-BiH.pdf",
            UIO + "1_UIO/1_Zakon_o_sistemu_indirektnog_oporezivanja_u_BiH/B/B-1-5-Zakon-o-Dopuni-Zakona-o-sistemu-indirektnog-oporezivanja-u-BiH.pdf",
            UIO + "1_UIO/1_Zakon_o_sistemu_indirektnog_oporezivanja_u_BiH/B/B-1-6-Zakon-o-izmjenama-i-dopunama-Zakona-o-sistemu-indirektnog-oporezivanja-u-BiH.pdf",
            "https://www.sluzbenilist.ba/page/akt/ogztz5k76kjn45hQ3w10fsfk=",
            "https://www.sluzbenilist.ba/page/akt/pk3dHIctLaY=",
        ],
        "jurisdiction": "state",
        "slug": "zakon-o-sistemu-indirektnog-oporezivanja-u-bosni-i-hercegovini",
        "title": "Zakon o sistemu indirektnog oporezivanja u Bosni i Hercegovini",
        "gazette": "Službeni glasnik BiH 44/03, 52/04, 34/07, 4/08, 49/09, 32/13, 91/17",
        "consolidated": False,
        "layout": {"title_below": True, "line_paragraphs": True},
        "join": [
            "Sjedište Uprave je u Banjoj Luci. U skladu sa Zakonom o pečatima institucija Bosne i",
            "Direktora imenuje Vijeće ministara u skladu sa Zakonom o ministarskim imenovanjima",
            "(i) ne primjenjuje se član 19. (2);",
            "Odbor se sastoji od šest članova.",
            "Vijeće ministara i vlade Federacije i Republike Srpske imenuju po jednog člana Odbora",
            "Uprava vodi jedinstveni račun.",
            "Uprava vodi jedinstveni račun.",
            "U roku od šest mjeseci od stupanja na snagu ovog zakona, Odbor je dužan završiti sljedeće zakone i druge propise:",
            "U roku od šest mjeseci od stupanja na snagu ovog zakona, Odbor je dužan završiti sljedeće zakone i druge propise:",
            "U roku od šest mjeseci od stupanja na snagu ovog zakona, Odbor je dužan završiti sljedeće zakone i druge propise:",
            "Izuzetno od odredbi člana 4. stav 1. ovog zakona, Uprava nije nadležna",
            "Izuzetno od odredbi člana 4. stav 1. ovog zakona, Uprava nije nadležna",
            "Izuzetno od odredbi člana 4. stav 1. ovog zakona, Uprava nije nadležna",
            "Izuzetno od odredbi člana 4. stav 1. ovog zakona, Uprava nije nadležna",
            "Izuzetno od odredbi člana 4. stav 1. ovog zakona, Uprava nije nadležna",
            "Nakon što zakon kojim se uvodi jedinstveni porez na dodatnu vrijednost",
            "Nakon što zakon kojim se uvodi jedinstveni porez na dodatnu vrijednost",
            "Danom stupanja na snagu ovog zakona, Uprava za indirektno oporezivanje, osnovana",
            "Zaposlenici podliježu i sljedećim izuzecima:",
            "Zaposlenici podliježu i sljedećim izuzecima:",
            "Zaposlenici podliježu i sljedećim izuzecima:",
            "Izuzetno od člana 16. ovog zakona, prvi predsjedavajući Odbora je dodatni član Odbora.",
            "Izuzetno od člana 16. ovog zakona, prvi predsjedavajući Odbora je dodatni član Odbora.",
        ],
        "replace": [
            ("Direktor je odgovoran za izradu godišnjeg plana rada koji odobrava Odbor. Direktor je odgovoran i za izradu Pravilnika o unutrašnjoj organizaciji i, nakon odobrenja Odbora, za njegovo objavljivanje. Pravilnikom se propisuje načelna organizaciona struktura Uprave.", "Direktor je odgovoran za izradu godišnjeg plana rada koji odobrava Odbor."),
            ("Izuzetno od odredbi Zakona o ministarstvima i Zakona o upravi, pravilnik ne podliježe odobravanju od Vijeća ministara.", "Direktor je odgovoran i za izradu Pravilnika o unutrašnjoj organizaciji i, nakon odobrenja Odbora, za njegovo objavljivanje. Pravilnikom se propisuje načelna organizaciona struktura Uprave. Izuzetno od odredbi Zakona o ministarstvima i Zakona o upravi, pravilnik ne podliježe odobravanju od Vijeća ministara."),
            ("Zakon o državnoj službi primjenjuje se na zaposlenike Uprave, uz sljedeće izuzetke:", "Zakon o državnoj službi primjenjuje se na zaposlenike Uprave, uz sljedeće izuzetke: (i) ne primjenjuje se član 19. (2); (ii) ne primjenjuje se Poglavlje V. i (iii) ne primjenjuje se Poglavlje VIII."),
            ("(i) ne primjenjuje se član 19. (2); (ii) ne primjenjuje se Poglavlje V. i (iii) ne primjenjuje se Poglavlje VIII. Izuzetno od tačke (ii) prethodnog stava, član 42. Zakona o državnoj službi se primjenjuje. Direktor izrađuje i podnosi na odobravanje Odboru propise kojima se uspostavlja platna struktura za obračunavanje plaća zaposlenika Uprave i različite platne razrede u koje se ti zaposlenici kategoriraju.", "Izuzetno od tačke (ii) prethodnog stava, član 42. Zakona o državnoj službi se primjenjuje. Direktor izrađuje i podnosi na odobravanje Odboru propise kojima se uspostavlja platna struktura za obračunavanje plaća zaposlenika Uprave i različite platne razrede u koje se ti zaposlenici kategoriraju."),
            ("Odbor je nadležan za:", "Odbor je nadležan za: (i) utvrđivanje prijedloga politike o indirektnom oporezivanju za provođenje u cijeloj Bosni i Hercegovini. Politiku utvrđuje Vijeće ministara Bosne i Hercegovine; (ii) informiranje Vijeća ministara, kao i vlada Federacije, Republike Srpske i Distrikta, o politici i provođenju u vezi s indirektnim porezima i nastalim implikacijama na javne prihode, kako bi se olakšala priprema fiskalno odgovornih budžeta; (iii) definiranje strateških ciljeva Uprave i ocjenu uspješnosti Uprave u postizanju tih ciljeva; (iv) odobravanje prijedloga budžeta Uprave u skladu s članom 13. ovog zakona. (v) odobravanje godišnjeg plana rada i Pravilnika o unutrašnjoj organizaciji, koje direktor pripremi u skladu s članom 8. stav 7. ovog zakona; (vi) donošenje odluka u spornim slučajevima u vezi s raspodjelom prihoda; (vii) sve druge zadatke predviđene zakonom."),
            ("(i) utvrđivanje prijedloga politike o indirektnom oporezivanju za provođenje u cijeloj Bosni i Hercegovini. Politiku utvrđuje Vijeće ministara Bosne i Hercegovine;", ""),
            ("(ii) informiranje Vijeća ministara, kao i vlada Federacije, Republike Srpske i Distrikta, o politici i provođenju u vezi s indirektnim porezima i nastalim implikacijama na javne prihode, kako bi se olakšala priprema fiskalno odgovornih budžeta;", ""),
            ("(iii) definiranje strateških ciljeva Uprave i ocjenu uspješnosti Uprave u postizanju tih ciljeva;", ""),
            ("(iv) odobravanje prijedloga budžeta Uprave u skladu s članom 13. ovog zakona.", ""),
            ("(v) odobravanje godišnjeg plana rada i Pravilnika o unutrašnjoj organizaciji, koje direktor pripremi u skladu s članom 8. stav 7. ovog zakona;", ""),
            ("(vi) donošenje odluka u spornim slučajevima u vezi s raspodjelom prihoda;", ""),
            ("(vii) sve druge zadatke predviđene zakonom.", ""),
            ("Odbor je nadležan za donošenje propisa potrebnih za provođenje aktivnosti navedenih u ovom članu. Odbor, na prijedlog direktora, usvaja instrukcije kojima će se propisani podaci ili dokumenti smatrati službenom tajnom u radu Odbora i Uprave, pri čemu će Odbor uzeti u obzir zakonske propise u primjeni u Bosni i Hercegovini, Federaciji, Republici Srpskoj i Distriktu.", "Odbor je nadležan za donošenje propisa potrebnih za provođenje aktivnosti navedenih u ovom članu.\nOdbor, na prijedlog direktora, usvaja instrukcije kojima će se propisani podaci ili dokumenti smatrati službenom tajnom u radu Odbora i Uprave, pri čemu će Odbor uzeti u obzir zakonske propise u primjeni u Bosni i Hercegovini, Federaciji, Republici Srpskoj i Distriktu."),
            ("Odbor se sastoji od šest članova. Članovi odbora su: (i) ministar finansija i trezora Bosne i Hercegovine, te ministri finansija Federacije i Republike Srpske ili osobe koje djeluju u tom svojstvu; i (ii) tri stručnjaka za indirektno oporezivanje. Članovi Odbora konsenzusom biraju predsjedavajućeg iz reda članova, na mandat od pet godina. Direktor Uprave, predstavnik iz Distrikta i predstavnik Centralne banke imat će status posmatrača u Odboru. Odbor se sastaje jednom mjesečno ili češće, ako to predsjedavajući smatra potrebnim. Uprava osigurava Odboru potrebna sredstva i pruža mu odgovarajuću podršku u osoblju, kako bi mu omogućila vršenje njegovih poslova prema ovom zakonu.", "Odbor se sastoji od šest članova.\nČlanovi odbora su: (i) ministar finansija i trezora Bosne i Hercegovine, te ministri finansija Federacije i Republike Srpske ili osobe koje djeluju u tom svojstvu; i (ii) tri stručnjaka za indirektno oporezivanje.\nČlanovi Odbora konsenzusom biraju predsjedavajućeg iz reda članova, na mandat od pet godina.\nDirektor Uprave, predstavnik iz Distrikta i predstavnik Centralne banke imat će status posmatrača u Odboru.\nOdbor se sastaje jednom mjesečno ili češće, ako to predsjedavajući smatra potrebnim.\nUprava osigurava Odboru potrebna sredstva i pruža mu odgovarajuću podršku u osoblju, kako bi mu omogućila vršenje njegovih poslova prema ovom zakonu."),
            ("Uprava vodi jedinstveni račun. Svi prihodi po osnovu indirektnih poreza, koje naplati ova uprava, uplaćuju se na jedinstveni račun. Uprava osigurava da stanje na jedinstvenom računu sadrži neophodni minimum potreban da joj omogući da izmiri sve obaveze koje se odnose na indirektne poreze koje naplaćuje, te da se podjela prema državnom budžetu i budžetima Federacije, Republike Srpske i Distrikta vrše redovno u skladu sa sljedećim: (i) da se iznos koji se prenosi državnom budžetu zasniva na iznosu u državnom budžetu za tekuću godinu; (ii) da se dio preostalog iznosa koji se prenosi Federaciji, Republici Srpskoj i Distriktu utvrđuje na osnovu njihovog udjela u krajnjoj potrošnji prikazanog u prijavama poreza na dodatnu vrijednost; i (iii) da se iznos koji je potreban za finansiranje obaveza vanjskog duga oduzme od udjela Federacije i Republike Srpske, te da se direktno uplaćuju u državni budžet.", "Uprava vodi jedinstveni račun.\nSvi prihodi po osnovu indirektnih poreza, koje naplati ova uprava, uplaćuju se na jedinstveni račun.\nUprava osigurava da stanje na jedinstvenom računu sadrži neophodni minimum potreban da joj omogući da izmiri sve obaveze koje se odnose na indirektne poreze koje naplaćuje, te da se podjela prema državnom budžetu i budžetima Federacije, Republike Srpske i Distrikta vrše redovno u skladu sa sljedećim: (i) da se iznos koji se prenosi državnom budžetu zasniva na iznosu u državnom budžetu za tekuću godinu; (ii) da se dio preostalog iznosa koji se prenosi Federaciji, Republici Srpskoj i Distriktu utvrđuje na osnovu njihovog udjela u krajnjoj potrošnji prikazanog u prijavama poreza na dodatnu vrijednost; i (iii) da se iznos koji je potreban za finansiranje obaveza vanjskog duga oduzme od udjela Federacije i Republike Srpske, te da se direktno uplaćuju u državni budžet."),
            ("Izuzetno od odredbi člana 4. stav 1. ovog zakona, Uprava nije nadležna za naplatu i raspodjelu sljedećih indirektnih poreza: (i) poreza na promet, uključujući i naknade za željeznice u Republici Srpskoj, na robe i usluge s izuzetkom: - poreza na promet, uključujući i naknade za željeznice u Republici Srpskoj, na alkohol i alkoholna pića, pivo, vino,bezalkoholna pića, kafu, naftu i naftne derivate koji se naplaćuju pri uvozu tih proizvoda; i - poreza na promet pri uvozu robe za krajnju potrošnju; (ii) poreza na promet, uključujući i naknade za željeznice u Republici Srpskoj, na duhanske proizvode na koje se porez na promet ili naknada za željeznice obračunava prilikom kupovine poreznih markica; (iii) akcize na alkohol i alkoholna pića, pivo, vino, bezalkoholna pića, kafu, naftu i naftne derivate; osim akciza koje se naplaćuju prilikom uvoza tih proizvoda; (iv) akcize na duhanske proizvode na koje se akciza obračunava prilikom kupovine poreznih markica; (v) putarine (u Federaciji), naknade na naftne derivate (u Republici Srpskoj) i naknade za puteve na naftne derivate (u Distriktu), osim prihoda koji se naplaćuju prilikom uvoza tih proizvoda. Naplata i raspodjela poreza koje ne naplati Uprava, u skladu s prethodnim stavom, naplaćuju se i njihova raspodjela vrši se na način na koji je to rađeno prije stupanja na snagu ovog zakona dok zakon iz člana 23. ne stupi na snagu, kada će Uprava preuzeti upravljanje nad svim indirektnim porezima.", "Izuzetno od odredbi člana 4. stav 1. ovog zakona, Uprava nije nadležna za naplatu i raspodjelu sljedećih indirektnih poreza: (i) poreza na promet, uključujući i naknade za željeznice u Republici Srpskoj, na robe i usluge s izuzetkom: - poreza na promet, uključujući i naknade za željeznice u Republici Srpskoj, na alkohol i alkoholna pića, pivo, vino,bezalkoholna pića, kafu, naftu i naftne derivate koji se naplaćuju pri uvozu tih proizvoda; i - poreza na promet pri uvozu robe za krajnju potrošnju; (ii) poreza na promet, uključujući i naknade za željeznice u Republici Srpskoj, na duhanske proizvode na koje se porez na promet ili naknada za željeznice obračunava prilikom kupovine poreznih markica; (iii) akcize na alkohol i alkoholna pića, pivo, vino, bezalkoholna pića, kafu, naftu i naftne derivate; osim akciza koje se naplaćuju prilikom uvoza tih proizvoda; (iv) akcize na duhanske proizvode na koje se akciza obračunava prilikom kupovine poreznih markica; (v) putarine (u Federaciji), naknade na naftne derivate (u Republici Srpskoj) i naknade za puteve na naftne derivate (u Distriktu), osim prihoda koji se naplaćuju prilikom uvoza tih proizvoda.\nNaplata i raspodjela poreza koje ne naplati Uprava, u skladu s prethodnim stavom, naplaćuju se i njihova raspodjela vrši se na način na koji je to rađeno prije stupanja na snagu ovog zakona dok zakon iz člana 23. ne stupi na snagu, kada će Uprava preuzeti upravljanje nad svim indirektnim porezima."),
            ("U slučaju odluka o uspostavi uvoznih i izvoznih dažbina te o bilo kakvim promjenama takvih dažbina potrebna je rosta većina glasova članova Odbora uključujući i gla inistra finansija i trezora Bosne i Hercegovine. U slučaju odluka o ostalim indirektnim porezima, uključujući i stope i strukture takvih poreza, potrebna je prosta većina glasova članova Odbora uključujući i glasove ministara finansija Republike Srpske i Federacije. Ovaj postupak glasanja također se primjenjuje na bilo koju odluku vezanu za izuzeća od ili promjene u indirektnim poreskim stopama i strukturama.", "U slučaju odluka o uspostavi uvoznih i izvoznih dažbina te o bilo kakvim promjenama takvih dažbina potrebna je prosta većina glasova članova Odbora uključujući i glas ministra finansija i trezora Bosne i Hercegovine. U slučaju odluka o ostalim indirektnim porezima, uključujući i stope i strukture takvih poreza, potrebna je prosta većina glasova članova Odbora uključujući i glasove ministara finansija Republike Srpske i Federacije. Ovaj postupak glasanja također se primjenjuje na bilo koju odluku vezanu za izuzeća od ili promjene u indirektnim poreskim stopama i strukturama."),
            ("Do usvajanja odgovarajućih zakona kojima se uređujub indirektni porezi u Bosni i Hercegovini, važeći zakoni, kojima se regulira indirektno oporezivanje u Federaciji, Republici Srpskoj i Distriktu, nastavljaju se primjenjivati ukoliko nisu u suprotnosti s ovim zakonom.", "Do usvajanja odgovarajućih zakona kojima se uređuju indirektni porezi u Bosni i Hercegovini, važeći zakoni, kojima se regulira indirektno oporezivanje u Federaciji, Republici Srpskoj i Distriktu, nastavljaju se primjenjivati ukoliko nisu u suprotnosti s ovim zakonom."),
            ("Ova zakon stupa na snagu osmog dana nakon objavljivanja u \"Službenom glasniku BiH\".", "Ovaj zakon stupa na snagu osmog dana nakon objavljivanja u \"Službenom glasniku BiH\"."),
            ("Zaključno s 31. decembrom 2003. godine, Federacija, Republika Srpska i Distrikt izmiruju sve operativne troškove za carinske aktivnosti, kao i sve potrebne troškove za održavanje I zamjenu opreme ranijih carinskih uprava na njihovim područjima, te troškove za plaće i naknade za zaposlenike ranijih carinskih uprava.", "Zaključno s 31. decembrom 2003. godine, Federacija, Republika Srpska i Distrikt izmiruju sve operativne troškove za carinske aktivnosti, kao i sve potrebne troškove za održavanje i zamjenu opreme ranijih carinskih uprava na njihovim područjima, te troškove za plaće i naknade za zaposlenike ranijih carinskih uprava."),
            ("PS BiH broj 132/03", ""),
            ("29. decembra 2003.godine Sarajevo", ""),
        ],
        "edits": "state-zakon-o-sistemu-indirektnog-oporezivanja-u-bosni-i-hercegovini.json",
        "notes": [
            "Text: the Indirect Taxation Authority of BiH (uino.gov.ba, folder '1_UIO/1_Zakon_o_sistemu_indirektnog_oporezivanja_u_BiH', Bosnian edition, found through the site's WordPress media search), the law as adopted on 29. 12. 2003 and published in Službeni glasnik BiH 44/03: a typeset copy with a text layer, not the gazette page. Službeni glasnik BiH has no free act text before about 2009, so 44/03 was not compared with the gazette. The enacting clause above the title and the signature ('PS BiH broj 132/03', '29. decembra 2003.godine Sarajevo') are left out. Not an official consolidation.",
            "Six amending acts are applied by amend.py, in the order the later acts cite them. 52/04, 34/07 and 4/08 are the Bosnian text of the laws the High Representative imposed (UIO copies; later Assembly acts cite them as in force, so they are applied). 4/08's PDF also holds the Croatian text and a Serbian text in a broken font; only the Bosnian articles are used. 49/09 is the UIO Bosnian copy: the issue page of Službeni glasnik BiH 49/09 (22. 7. 2009) lists the act and has no free text. 32/13 is the sluzbenilist.ba act page, which matches the UIO Bosnian PDF word for word in the operative sentences; the page says the act was not entered in Bosnian. 91/17 is the same act page (same notice); the UIO Bosnian PDF's text layer is corrupt ('priliodi', 'dmgih') and was not used. 52/04 inserts čl. 17 st. 4 and 5 (the old st. 4 becomes st. 6), rewrites čl. 25 st. 2 and adds čl. 37a (no heading). 34/07 replaces čl. 21 st. 3 and 4. 4/08 replaces čl. 16 st. 3 and the first sentence of čl. 28 st. 2. 49/09 inserts čl. 21 st. 3 (the toll) and rewrites tačka (iv) of the allocation paragraph, which becomes st. 4. 32/13 adds the four-year term to the first sentence of čl. 8 st. 8 and a sentence after it. 91/17 replaces that toll paragraph. The OHR decision that imposed 34/07 says the Board is deemed to have given the approval čl. 25 st. 4 requires; that is not a change of the article and is not written into it. 'stu pa' is only in the 52/04 decision's preamble, not in the articles.",
            "The Bosnian typesetter runs several stavs onto one line and breaks others where the font changes. Sentences broken across a line are rejoined. Lines are split so a stav a later provision cites is the sentence it names: čl. 8 st. 6 is the annual plan, st. 7 the rulebook and the exception to the laws on ministries and administration, st. 8 the operative directors (32/13 calls it stav (8)); čl. 14 st. 4 the instructions (čl. 24); čl. 16 st. 1 the six members, st. 2 the list (i) and (ii), st. 3 the chair (4/08 replaces it), st. 4 the observers (čl. 17) and st. 8 the rules of procedure (čl. 24); čl. 17's four paragraphs, so 52/04's old st. 4 becomes st. 6; čl. 21 st. 1 the single account, st. 2 the revenue paid into it, st. 3 the allocation (replaced by 34/07, then the toll, then 91/17) and st. 4 'Sistem raspodjele', which 49/09 makes st. 5; čl. 25 st. 2 the collection sentence (52/04) and st. 4 the sentence that an indirect tax needs the Board's approval; čl. 28 st. 1 the three sentences on the first chair and st. 2 the mandate (4/08); čl. 30 keeps points i., ii. and iii. in st. 2, which st. 4 cites with st. 3. A lowercase '(i)' is not a list item to the splitter, so each roman point stays on the line of the paragraph that introduces it. The Croatian and Serbian editions were read for missing letters and for where the Bosnian joiner glued sentences; their own paragraph breaks were not copied (the Croatian čl. 8 would put 'Prema potrebi' at st. 9, and 32/13 would miss).",
            "Letters restored where the same Bosnian wording, or the Croatian and the Serbian edition, shows them: čl. 29 'rosta većina' and 'gla inistra' (čl. 19 of this PDF prints 'prosta većina' and 'glas ministra'), čl. 34 'održavanje I zamjenu', čl. 37 'uređujub', čl. 38 'Ova zakon'. Kept as published: 'vino,bezalkoholna' (čl. 25) and 'račun;i (iv)' (čl. 24).",
            "The act lists of Službeni glasnik BiH 2009–2026 (gazette_toc.py, --match 'SISTEMU INDIREKTNOG' --match 'SUSTAVU NEIZRAVNOG') show 49/09, 32/13 and 91/17 and no other act amending the law (checked 2026-12-14). The same lists show the poslovnik of the Upravni odbor (14/09, 65/10, 24/12, 52/16), a bylaw of this law, not applied (tax bylaws are MH-74). Issues with no act list were not opened. The gazette numbers of 44/03, 52/04, 34/07 and 4/08 are the ones the later acts cite; 4/08's own PDF is headed 'Broj 4 / 15. januara 2008.'",
        ],
    },
    "brcko-admin": {
        "url": brcko_url("Zakon o Poreznoj upravi Brc--ko Distrikta BiH",
                         "011B11-20 Zakon  o poreznoj upravi Brcko distrikta BiH.pdf"),
        "page": brcko_page("Zakon o Poreznoj upravi Brc--ko Distrikta BiH"),
        "jurisdiction": "brcko",
        "slug": "zakon-o-poreznoj-upravi-brcko-distrikta-bosne-i-hercegovine",
        "title": "Zakon o Poreznoj upravi Brčko distrikta Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 11/20",
        "consolidated": False,
        "layout": {},
        "join": ["Ovaj zakon stupa na snagu osmog dana od dana objavljivanja"],
        "replace": [(line, "") for line in BRCKO_LETTERHEAD],
        "notes": [
            "Text: Assembly of Brčko District, laws register (skupstinabd.ba), the law as adopted on 11. 3. 2020 and "
            "published in Službeni glasnik Brčko distrikta BiH 11/20 (file '011B11-20'), PDF with a text layer. The "
            "enacting clause above the title and the signature are left out, and so is the Assembly's letterhead "
            "printed inside čl. 2 at the top of the second page.",
            "The register's folder holds this law only, no amending act (checked 2026-12-14). Čl. 86 repeals the "
            "earlier Zakon o Poreznoj upravi (3/02 … ).",
        ],
    },
    "brcko-profit": {
        "url": brcko_url("Zakon o porezu na dobit", "05B17-22 Zakon o porezu na dobit - prec--is--eni tekst.pdf"),
        "page": brcko_page("Zakon o porezu na dobit"),
        "amendment_urls": [brcko_url("Zakon o porezu na dobit",
                                     "06B38-22 Zakon o izmjeni i dopunama Zakona o porezu na dobit.pdf")],
        "jurisdiction": "brcko",
        "slug": "zakon-o-porezu-na-dobit",
        "title": "Zakon o porezu na dobit",
        "gazette": "Službeni glasnik Brčko distrikta BiH 17/22 (prečišćeni tekst: 60/10, 57/11, 33/12, 30/20), 38/22",
        "consolidated": False,
        "layout": {},
        "join": [],
        "replace": [],
        "edits": "brcko-zakon-o-porezu-na-dobit.json",
        "notes": [
            "Text: official consolidated text ('prečišćeni tekst') established by the Legislative Commission of the "
            "Assembly of Brčko District on 11. 5. 2022 (broj 01.3-02-2038/22), published as Službeni glasnik Brčko "
            "distrikta BiH 17/22 (file '05B17-22' in the Assembly's register), from the law 60/10 and its amendments "
            "57/11, 33/12 and 30/20 (the register's folder holds those files too); the Commission's enacting "
            "statement above the title is left out. Čl. 45 states the entry into force of the law (28. 12. 2010) and "
            "of its amendments.",
            "The Zakon o izmjeni i dopunama Zakona o porezu na dobit (38/22, adopted 2. 11. 2022, applied from 1. 1. "
            "2023; file '06B38-22') is applied by amend.py, so the text is not an official consolidation. Its čl. 3 "
            "adds čl. 43 st. 2 (the Director to align the bylaws within 60 days). Nothing later in the register "
            "(checked 2026-12-14).",
            "Kept as published: čl. 38 has no title; čl. 43 st. 1 is not numbered, as in 17/22, while the paragraph "
            "38/22 adds after it is printed '(2)'.",
        ],
    },
    "brcko-income": {
        "url": brcko_url("Zakon o porezu na dohodak",
                         "Nesluz--bena prec--is--c-ena verzija Zakona o porezu na dohodak B.pdf"),
        "page": brcko_page("Zakon o porezu na dohodak"),
        "amendment_urls": [
            brcko_url("Zakon o porezu na dohodak", "04B21-22 Zakon o izmjenama i dopuni Zakona o porezu na dohodak.pdf"),
            brcko_url("Zakon o porezu na dohodak", "05B45-22 Zakon o izmjeni Zakona o porezu na dohodak.pdf"),
            brcko_url("Zakon o porezu na dohodak", "06B05-25. Zakon o dopunama Zakona o porezu na dohodak.pdf"),
        ],
        "jurisdiction": "brcko",
        "slug": "zakon-o-porezu-na-dohodak",
        "title": "Zakon o porezu na dohodak",
        "gazette": "Službeni glasnik Brčko distrikta BiH 60/10, 14/17, 24/20, 21/22, 45/22, 5/25",
        "consolidated": False,
        "layout": {},
        "join": ["(6) Podatke iz stava 5 ovog člana poslodavac je dužan dostavljati Poreznoj upravi, do",
                 "(4) Akontacija poreza na dohodak od nesamostalne djelatnosti, koji se ostvaruje kod poslodavca kojem je",
                 "(3) Pravilnik iz stava 1 ovog člana objavljuje se u Službenom glasniku Brčko distrikta"],
        "replace": [
            ("PRAVA Član 21", "PRAVA\nČlan 21"),
            (".", ""),
            (CL25_14, CL25_14.replace(" (15) Pod troškovima", "\n(15) Pod troškovima")),
        ],
        "edits": "brcko-zakon-o-porezu-na-dohodak.json",
        "notes": [
            "Text: Assembly of Brčko District, 'Neslužbena prečišćena verzija' of the Zakon o porezu na dohodak from its "
            "laws register (skupstinabd.ba), which contains the law 60/10 and the amending acts 14/17 and 24/20, as "
            "its first line says (that line is left out). The amending acts 21/22, 45/22 and 5/25, in the same "
            "register folder, are applied by amend.py; no official consolidated text is in the register "
            "(checked 2026-12-14).",
            "The source puts amended text in quotation marks („…“). Where a whole article is quoted, the splitter "
            "drops the marks around it; marks around amended points or words (čl. 2 tač. e, čl. 16 st. 3 tač. j, "
            "čl. 16 st. 4 tač. i, …) are kept as published. Footnotes naming the amending act (24/20) are dropped.",
            "Čl. 50 (as consolidated) states the entry into force of the law (28. 12. 2010) and of 14/17 and 24/20; the "
            "later amending acts enter into force on the eighth day after publication (21/22 applied from 1. 8. 2022, "
            "45/22 from 1. 1. 2023).",
            "The heading 'Član 21' is printed on the line of the division title above it ('PRAVA Član 21'); split. "
            "A line holding only '.' after čl. 50 is left out. Čl. 25 st. 15 is printed on the line of st. 14; put on its "
            "own line.",
        ],
    },
}


# FBiH Zakon o porezu na dohodak čl. 37: paragraph (6) printed on the line of (5).
FBIH_INCOME_37_5 = "(5) Porez na dohodak od ulaganja kapitala plaća se prema mjestu gdje je takav prihod ostvaren."
FBIH_INCOME_37_6 = ("(6) Porez na dohodak od nagradnih igara i igara na sreću plaća se prema prebivalištu fizičkog lica kojem je "
                    "isplaćen dobitak ostvaren učešćem u nagradnoj igri i/ili igri na sreću, a kada se radi o fizičkom licu "
                    "koje nema prebivalište na teritoriji Federacije obračunati i obustavljeni porez na ostvareni dobitak "
                    "plaća se prema sjedištu isplatioca.")

FBIH_CHECKED = ("The act lists of Službene novine FBiH 2002–2026 (gazette_toc.py, --match 'POREZU NA DOHODAK' --match 'POREZU "
                "NA DOBIT' --match 'POREZNOJ UPRAVI') show the law and the amending acts named here and no other (checked "
                "2026-12-14; issues 2012/072, 2018/090, 2019/059, 2019/061, 2022/004 and 2022/005 list no act and stay "
                "unchecked).")

FBIH_ACTS = {
    "fbih-income": {
        "url": PUFBIH + "d9bf6-zakon-o-porezu-na-dohodak-ispravan-tekst.pdf",
        "page": PUFBIH_API,
        "amendment_urls": [PUFBIH + "788f3-10_08-bs.pdf", PUFBIH + "6f63b-zakon_9_10-bos.pdf",
                           PUFBIH + "6a87d-zakon_-44_11.pdf", PUFBIH + "528e6-zakon_7_13-hr_.pdf",
                           PUFBIH + "c0145-zakon_bs-65_13.pdf"],
        "jurisdiction": "fbih",
        "slug": "zakon-o-porezu-na-dohodak",
        "title": "Zakon o porezu na dohodak",
        "gazette": "Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13",
        "consolidated": True,
        "layout": {"lettered_titles": True},
        "translate": None,
        "join": [
            "(4) Poreznu osnovicu kod otuđenja nekret",
            "(2) Osnovicu za obračun poreza na dobitk",
            "(5) Izuzetno, zaposlenicima - rezidentni",
            "(8) Strane organizacije koje ne uživaju ",
            "(1) Akontacija poreza na dohodak od samo",
            "(4) Akontacija poreza na dohodak plaća s",
            "(3) Porez na dohodak od ustupanja imovin",
            "(7) Ukoliko je porezni obveznik u toku j",
            "(5) Godišnju poreznu prijavu nisu dužni ",
            "(3) Porez na dohodak od samostalne djela",
            "(5) Porez na dohodak od ulaganja kapital",
            "(3) Fizička i pravna lica i organizacije",
            "Po pitanju naplate, zatezne kamate, povr",
            "Izuzetno od odredbe člana 36. stav (1) o",
            "Ovaj Zakon stupa na snagu osmog dana od ",
        ],
        "replace": [
            (FBIH_INCOME_37_5 + " " + FBIH_INCOME_37_6, FBIH_INCOME_37_5 + "\n" + FBIH_INCOME_37_6),
            ("Predsjedavajući Doma naroda Parlamenta Federacije BiH Stjepan Krešić Predsjedavajući Predstavničkog doma "
             "Parlamenta Federacije BiH Safet Softić", ""),
        ],
        "edits": "fbih-zakon-o-porezu-na-dohodak.json",
        "notes": [
            "Text: Tax Administration of FBiH (Porezna uprava Federacije BiH, pufbih.ba), 'Zakon o porezu na dohodak - "
            "Prečišćena neslužbena verzija teksta' ('Službene novine Federacije BiH', broj: 10/08, 9/10, 44/11, 7/13 i "
            "65/13), PDF with a text layer, listed by the site's API (" + PUFBIH_API + ", entry 'Z3 - Porez na "
            "dohodak') with the original law and the four amending acts. Not gazette pages; the consolidation is "
            "unofficial. Its title lines and the signatures after čl. 53 are left out.",
            "Compared with the amending acts the Tax Administration posts: 65/13 (Bosnian) and 9/10 (Bosnian) word by "
            "word for the provisions they insert or replace; 7/13 is posted in its Croatian edition only, so its "
            "changes were checked for content, not wording; 44/11 is a scan with no text layer and was not compared. "
            "Two slips corrected to 65/13 (edits in scripts/corpus/amendments/fbih-zakon-o-porezu-na-dohodak.json): "
            "čl. 4 tač. 5 reads 'učešća' (the consolidation prints 'učešće'), and the section title over čl. 34 is "
            "'8. Obračun poreza na dohodak ostvaren učešćem u nagradnim igrama i igrama na sreću' (the consolidation "
            "prints '8. Obračun poreza na dohodak od nagradnih igara i igara na sreću').",
            "Not printed in the consolidation: čl. 51b, which 9/10 čl. 8 inserted ('Izuzetno od odredbe člana 35. stav "
            "(7) ovog zakona, povrat preplaćenog iznosa poreza na dohodak za 2009. godinu izvršit će se do 31. "
            "decembra 2010. godine.'). Whether 44/11 (not readable) or 7/13 repealed it could not be checked (7/13 does "
            "not name it), so it is left out as the consolidation prints the law, and čl. 51c follows čl. 51a.",
            "The lettered sub-titles of chapter II ('A. Dohodak od nesamostalne djelatnosti' … 'E. Dohodak od "
            "nagradnih igara i igara na sreću') are division titles (split_articles with lettered_titles, MH-288). Čl. 49 "
            "prints a formula over four lines ('100' / 'neto plaća uposlenika x 95' / 'Bruto= ---…--- = 1.52555' / "
            "'100 – zbirna stopa doprinosa iz plaće'), kept as lines of its paragraph. Čl. 37 st. 6 is printed on "
            "the line of st. 5; put on its own line.",
            "Kept as published: čl. 51a '31. decembra.2008. godine', 'rigistrovane'; čl. 23 st. 1 'proizvodu/ ima' "
            "(as in 65/13).",
            FBIH_CHECKED,
        ],
    },
    "fbih-profit": {
        "url": PUFBIH_CDN + "15-16_i_15-20-zakon-o-porezu-na-dobit-precisceni_07YP9wNd9.pdf",
        "page": PUFBIH_API,
        "amendment_urls": [PUFBIH_CDN + "15-16-zakon-o-porezu-na-dobit_1_TIDKtIiPQ.pdf",
                           PUFBIH_CDN + "15-20-izmjena-zakona-o-porezu-na-dobit_WppmLJCQR.pdf"],
        "jurisdiction": "fbih",
        "slug": "zakon-o-porezu-na-dobit",
        "title": "Zakon o porezu na dobit",
        "gazette": "Službene novine Federacije BiH 15/16, 15/20",
        "consolidated": True,
        "layout": {},
        "translate": None,
        "join": [
            'f) pojam "nadzorni organ" obuhvaća Agenc',
            "(1) Rashodi na osnovu reprezentacije, a koja",
            "(4) Osiguravajućim društvima i društvima",
            "e) hardver i softver i oprema za zaštitu",
            "(1) Izuzetno od člana 19. stav (1), pore",
            "(1) Ako je likvidacioni višak imovine ve",
            "(3) Umanjenje poreza na dobit predviđeno st.",
            "(2) Poreznom obvezniku koji izvrši inves",
            "(1) Porezni obveznik ima pravo na porezn",
            "(3) Zahtjev za odobrenje za porezno kons",
            "(4) Ukoliko su ispunjeni uvjeti iz st. o",
            "c) dva ili više pravnih lica ukoliko jed",
            "(2) Ako je porez koji je utvrđen i iskaz",
            "(2) Porezni obveznici iz člana 3. st. (2",
        ],
        "replace": [(line, "") for line in ["Predsjedavajuća Doma naroda Parlamenta Federacije BiH", "Lidija Bradara, s. r.",
                                            "Predsjedavajući Predstavničkog doma Parlamenta Federacije BiH",
                                            "Edin Mušić, s. r."]],
        "edits": "fbih-zakon-o-porezu-na-dobit.json",
        "notes": [
            "Text: Tax Administration of FBiH (pufbih.ba), 'Zakon o porezu na dobit ('Službene novine Federacije BiH', "
            "broj: 15/16 i 15/20) - prečišćena neslužbena verzija -', PDF with a text layer on the media store the "
            "site links (ik.imagekit.io), listed by the site's API (" + PUFBIH_API + ", entry 'Z2 - Porez na dobit') "
            "with the law 15/16 and the amending act 15/20. Not gazette pages; the consolidation is unofficial. Its "
            "title lines and the signatures after čl. 62 are left out. The same API entry lists the earlier Zakon o "
            "porezu na dobit (97/07, 14/08, 39/09) as 'NIJE U PRIMJENI'; čl. 61 of 15/16 repeals it.",
            "Compared with 15/20 (Tax Administration copy of the Bosnian text) word by word, and with the original "
            "15/16 where the consolidation looked odd: čl. 49 is as 15/16 and 15/20 make it. One slip corrected to "
            "15/20 čl. 3 (edits in scripts/corpus/amendments/fbih-zakon-o-porezu-na-dobit.json): čl. 19 st. 7 reads "
            "'imovine iz stava (1) ovog člana, koji', with the comma the amending act prints.",
            "Kept as published (also in the 15/16 copy): čl. 37 st. 1 'bruto' at a line end and '- plaće' on the next "
            "line, joined as 'bruto - plaće'; čl. 19 st. 2 tač. e prints its rate '- 33,3%,' on the next line, "
            "joined; 'knjigo-vodstveno', 'računo-vodstvenim', 'propisi-ma' in čl. 16 st. 1 as 15/20 prints them.",
            FBIH_CHECKED,
        ],
    },
    "fbih-admin": {
        "url": "https://pufbih.ba/v1/public/upload/zakoni/Zakon%20o%20poreznoj%20upravi%20FBiH-PRECISCEN%20TEKST%20-%20NOVI%2022.pdf",
        "page": PUFBIH_API,
        "amendment_urls": [PUFBIH + "6a36f-zakon_o_poreznoj_upravi_fbih__bs.pdf", PUFBIH + "73457-28_4-bs.pdf",
                           PUFBIH + "26bfe-57_-09-bs.pdf", PUFBIH + "1d633-40_10-bs.pdf", PUFBIH + "5b779-27_12-bs.pdf",
                           PUFBIH + "0656f-7_13-bs.pdf", PUFBIH + "21231-izmjena-71-14.pdf",
                           PUFBIH + "6203c-izmjena-zakona-o-poreznoj-upravi-91-15.pdf",
                           PUFBIH + "020ba-zakon-o-izmjenama-i-dopunama-44-22-bs.pdf"],
        "jurisdiction": "fbih",
        "slug": "zakon-o-poreznoj-upravi-federacije-bosne-i-hercegovine",
        "title": "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22",
        "consolidated": True,
        "layout": {"line_paragraphs": True},
        "translate": ("", "•"),
        "join": [
            "Direktor, uz saglasnost ministra a prema",
            "- u postupku otkrivanja, istraživanja, s",
            "Pravno lice ili organizacija iz Federaci",
            "Ukoliko porezni obveznik koji je trenutno registriran prema gore navedenim stavovima promi",
            "Organ uprave ili drugi nadležni organ koji vo",
            "Porezna prijava će se smatrati primljenom od Porezne uprave na da",
            "Lice koje kupi ili primi na poklon imovi",
            "Iznosi koji su naplaćeni, prema ovom pog",
            "Rješenje o naplati porezne obaveze iz novčanih sredstava je ",
            "Prihod od prodaje imovine poreznog obvez",
            "Obavijest se upisuje u sudske registre. ",
            "Na iznos porezne obaveze ili kazne koja ",
            "Povrat preplate koji porezni obveznik za",
            "Kada je porezna obaveza dospjela za napl",
            "Lice koje ne podnese obavijesnu prijavu ",
            "Zakon o Poreznoj upravi Federacije BiH (",
        ],
        "replace": [
            ("Član 77. Briše se", "Član 77.\n(brisano)"),
            ("Članovi 90.-93. brisani", "Član 90.\n(brisano)\nČlan 91.\n(brisano)\nČlan 92.\n(brisano)\nČlan 93.\n(brisano)"),
            ("Predsjedavajući Doma naroda Parlamenta Federacije BiH", ""),
        ],
        "edits": "fbih-zakon-o-poreznoj-upravi-federacije-bosne-i-hercegovine.json",
        "notes": [
            "Text: Tax Administration of FBiH (pufbih.ba), 'Zakon o Poreznoj upravi Federacije Bosne i Hercegovine "
            "('Službene novine FBiH', broj: 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15 i 44/22) - "
            "neslužbena prečišćena verzija -', PDF with a text layer, listed by the site's API (" + PUFBIH_API + ", "
            "entry 'Z1 - Zakon o Poreznoj upravi Federacije BiH') with the law 33/02 and the eight amending acts. Not "
            "gazette pages; the consolidation is unofficial. Its title lines and the signature line after čl. 99 are "
            "left out.",
            "Paragraphs are not numbered (cited by position, 'stava 2. ovog člana'): each line that is not a list item "
            "is a paragraph. Čl. 3 numbers its definitions '(1)' … '(14)' and prints the defining text as bullet "
            "items; the bullets are the Symbol font's U+F0B7, read as '•'.",
            "Compared with the amending acts the Tax Administration posts (Bosnian texts) word by word for the text "
            "they insert or replace and that still stands: 7/13 (čl. 39, 63), 91/15 and 44/22 (čl. 2 st. 1, čl. 12a, "
            "čl. 90 to 93) match; 57/09's text was replaced by 71/14. The consolidation rewords some text of 27/12 and "
            "71/14, corrected to the amending acts (edits in "
            "scripts/corpus/amendments/fbih-zakon-o-poreznoj-upravi-federacije-bosne-i-hercegovine.json): čl. 2 st. 2 "
            "(the gazette citations, 'Sl. novine' for 'Službene novine', and 'obveznicama Federacije BiH po osnovu' for "
            "'obveznicama Federacije Bosne i Hercegovine na osnovu'), čl. 50 ('zemljišnoknjižnog', 'prestaje' for "
            "'zemljišno-knjižnog', 'a prestaje'), čl. 54 st. 15 (several words), and the second paragraph 27/12 added "
            "to čl. 81, 84, 88, 94a and 94b ('odgovorna osoba u pravnom licu kaznit će se' for 'odgovorno lice u "
            "pravnom licu bit će kažnjeno'). Text inserted so keeps the amending act's straight quotation marks. In "
            "čl. 50 27/12 prints 'Zakonska hipoteka nastaje …' and 'Poreznom obvezniku čija je …' in one paragraph "
            "(as the copy's text layer reads); the consolidation's two paragraphs are kept. The copy of 40/10 is the "
            "Serbian edition ('Poreska uprava') and 28/04's provisions were replaced later, so these were checked for "
            "content only; the text that 40/10 and 33/02 wrote is the consolidation's.",
            "Deleted articles are printed 'Član 77. Briše se' (40/10 čl. 40) and on one line 'Članovi 90.-93. brisani' "
            "(44/22 čl. 3: 'Čl. 90. do 93. brišu se.'); each is an entry of its own with the text '(brisano)', as the "
            "other FBiH texts in corpus/ print a deleted article.",
            FBIH_CHECKED,
        ],
    },
}
ACTS.update(FBIH_ACTS)


def split_titles(lines: list[str]) -> tuple[list[str], list[str]]:
    """'Član 25.' followed by '(Stupanje na snagu) Ovaj zakon …': the title goes on its own line."""
    out: list[str] = []
    split = []
    for line in lines:
        m = TITLE_AND_TEXT.match(line)
        if m and out and HEADING.match(out[-1]):
            out += [m.group(1), m.group(2)]
            split.append(f"{out[-3]} {m.group(1)}")
        else:
            out.append(line)
    return out, split


def build(key: str, offline: bool) -> None:
    act = ACTS[key]
    folder = ROOT / "corpus" / act["jurisdiction"] / act["slug"]
    if offline:
        raws = sorted((folder / "raw").glob("*"))
        if len(raws) != 1:
            raise SystemExit(f"{key}: expected one file in {folder / 'raw'}, found {len(raws)}")
        raw, content_type, name = raws[0].read_bytes(), "", raws[0].name
    else:
        raw, content_type, name = download(act["url"])
        (folder / "raw").mkdir(parents=True, exist_ok=True)
        for old in (folder / "raw").glob("*"):
            old.unlink()
        (folder / "raw" / raw_name(name, content_type, raw)).write_bytes(raw)
    lines, notes = prepare(lines_of(raw, name, content_type), translate=act.get("translate"), replace=act["replace"],
                           join=act["join"])
    notes = act["notes"] + notes
    lines, split = split_titles(lines)
    if split:
        notes.append("Article titles printed on one line with the first sentence, put on their own line: "
                     + "; ".join(split) + ".")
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
        "source_urls": [act["url"], act["page"]] + act.get("amendment_urls", []),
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
