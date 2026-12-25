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
  state-authority Zakon o Upravi za indirektno oporezivanje: the 89/05 Bosnian text posted by the same, a typeset copy in
                  the YU font with overprinted bold titles (yu_font.overprinted_lines, MH-1512).
  brcko-admin     Zakon o Poreznoj upravi Brčko distrikta Bosne i Hercegovine 11/20, PDF from the Assembly's register.
  brcko-profit    Zakon o porezu na dobit: the official consolidated text 17/22 with 38/22 applied by amend.py.
  brcko-income    Zakon o porezu na dohodak: the Assembly's unofficial consolidated version (60/10, 14/17, 24/20)
                  with 21/22, 45/22 and 5/25 applied by amend.py.

  fbih-income     Zakon o porezu na dohodak: the Tax Administration of FBiH's unofficial consolidated text (10/08, 9/10,
                  44/11, 7/13, 65/13), PDF from pufbih.ba, corrected by amend.py to the Bosnian texts of the five acts
                  on the Government of FBiH's register of laws (MH-291).
  fbih-profit     Zakon o porezu na dobit: the Tax Administration's consolidated text (15/16, 15/20), corrected by
                  amend.py to the Bosnian texts of both acts on the Government of FBiH's register of laws (MH-293).
  fbih-contributions Zakon o doprinosima: the Tax Administration's consolidated text (35/98 … 33/25), corrected by amend.py
                  to the Bosnian texts of the law and its thirteen amending acts (MH-665).
  fbih-admin      Zakon o Poreznoj upravi Federacije Bosne i Hercegovine: 33/02 from the Government of FBiH's register of
                  laws with 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15 and 44/22 applied by amend.py (MH-291).
  fbih-revenues   Zakon o pripadnosti javnih prihoda u Federaciji Bosne i Hercegovine: 22/06 from the Government of FBiH's
                  register of laws with 22/09, 35/14, 94/15 (same register) and 17/22 (new register) applied by amend.py;
                  43/08, applied only until 31. 12. 2008 (its čl. 3), is not applied (MH-695).
  fbih-gambling   Zakon o igrama na sreću: 48/15 from the Government of FBiH's register of laws with the correction 60/15
                  (the Tax Administration's copy) applied by amend.py (MH-703).
  fbih-registration Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa: the Tax Administration's Bosnian
                  copy of 42/09 with 109/12, 86/15, 30/16 and 96/21 applied by amend.py (MH-1542).

The Government of FBiH's old register of laws (fbihvlada.gov.ba/bosanski/zakoni/YYYY/, scripts/corpus/fbih_register.py)
has the Bosnian text of each law as published, 2002–2018; fbih-admin is built from it and fbih-income checked against it.
The FBiH consolidations are listed by the Tax Administration's site (a JavaScript app) through its API,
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
import fbih_register  # noqa: E402
import yu_font  # noqa: E402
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
        "edits": "state-zakon-o-akcizama-u-bosni-i-hercegovini.json",   # words the PDF prints struck through (MH-952)
        "amendment_urls": ["https://www.sluzbenilist.ba/page/akt/uFjzlhAmTZk="],
        "join": [
            "(3) Odluka Upravnog odbora o specifičnoj akcizi iz stava (2) ovog člana",
            "(1) Uz novčanu kaznu pravnom licu i poduzetniku izreći će se zaštitna mjera",
            "(2) U slučaju utvrđivanja nepravilnosti, postupak obračuna i naplate akcize je u nadležnosti",   # "UIO." (MH-1808)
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
            "Deleted text taken out (MH-952): the Assembly's PDF prints words that amending laws deleted with a "
            "line drawn over them, and the first extraction read them as law. They were found with "
            "scripts/corpus/struck_text.py and each deletion was read in the amending law: 50/22 (its act page).",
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
        "edits": "state-zakon-o-postupku-prinudne-naplate-indirektnih-poreza.json",   # words the PDF prints struck through (MH-952)
        "amendment_urls": ["https://www.sluzbenilist.ba/page/akt/nPUAICqWacE="],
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
            "Deleted text taken out (MH-952): the Assembly's PDF prints words that amending laws deleted with a "
            "line drawn over them, and the first extraction read them as law. They were found with "
            "scripts/corpus/struck_text.py and each deletion was read in the amending law: 62/11 (its act page). "
            "The PDF also strikes the number '(1)' of čl. 20 st. 1; 62/11 čl. 6 gives the paragraph as '(1)', so "
            "it stays.",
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
    "state-authority": {
        "url": UIO + "1_UIO/2_Zakon_o_Upravi_za_indirektno_oporezivanje/1_Zakon_o_UINO/B/"
               "B-1-Zakon-o-Upravi-za-indirektno-oporezivanje-Sluzbeni-glasnik-BiH-broj-8905.pdf",
        "page": "https://www.uino.gov.ba/portal/wp-json/wp/v2/media?search=Upravi%20za%20indirektno",
        "reader": "yu_overprint",
        "jurisdiction": "state",
        "slug": "zakon-o-upravi-za-indirektno-oporezivanje",
        "title": "Zakon o Upravi za indirektno oporezivanje",
        "gazette": "Službeni glasnik BiH 89/05",
        "consolidated": False,
        "layout": {},
        "join": ["(2) Organizaciona struktura UIO određuje se tako da osigura efikasno izvršavanje poslova iz nadležnosti",
                 "(1) Probni rad je period uvođenja u posao zaposlenog tokom kojeg se vrši ocjena radnih sposobnosti."],
        "replace": [],
        "notes": [
            "Text: the Indirect Taxation Authority of BiH (uino.gov.ba, folder "
            "'1_UIO/2_Zakon_o_Upravi_za_indirektno_oporezivanje/1_Zakon_o_UINO', Bosnian edition, found through the site's "
            "WordPress media search), the law as adopted on 21. and 22. 12. 2005 (PSBiH broj 254/05) and published in "
            "Službeni glasnik BiH 89/05 (23. 12. 2005): a typeset copy with a text layer, not the gazette page; not "
            "compared with the gazette, whose act pages on sluzbenilist.ba start about 2009. The enacting clause above "
            "the title and the signature are left out. Not a consolidated text: no amending act was found.",
            "The text layer is in the Latin YU font (yu_font.decode) and draws bold titles four times, a quarter of a point "
            "apart; yu_font.overprinted_lines reads each glyph once. The paragraphs were checked against the copy's line "
            "spacing: čl. 52 st. 1 is one paragraph of two sentences, the second on a line of its own but with no space above.",
            "The act lists of Službeni glasnik BiH 2005–2026 (gazette_toc.py, --match 'UPRAVI ZA INDIREKTNO' --match "
            "'UPRAVI ZA NEIZRAVNO', read 2026-12-24) show the law in 89/05 and no act amending or repealing it. Issues whose "
            "act list is empty and whose PDF was not conclusive were not opened (the command lists them); the other acts "
            "it lists are bylaws and decisions that name the Authority.",
            "The Croatian edition of the same folder (Zakon o Upravi za neizravno oporezivanje, 89/05) has the same 70 articles, "
            "paragraphs and points; it prints čl. 40 without the '(1)' of the Bosnian text.",
            "Kept as published: čl. 33 st. 6 labels its first point '(a)' and the others 'b)' to 'f)'; 'infomaciju' (čl. 36), "
            "'indirektih' (čl. 22), 'ovlašetnim slušbenim' (čl. 29), 'zasposleni' and 'predalaže' (čl. 52), 'sručni' (čl. 53), "
            "'diciplinskoj' (čl. 57), 'krvičnom' (čl. 63), 'nezadovaljavajućih' (čl. 50); the points skip q, w, x and y, and "
            "čl. 58 st. 3 cites 'stava (1)' for the serious breaches that st. 2 lists.",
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
FBIH_ADMIN_COURT = (
    "Constitutional Court of FBiH (MH-1152; the Court's pages in the Internet Archive's copies, read 2026-12-24): "
    "U-50/17 of 9. 5. 2018 (pid=546) found the words 'uz saglasnost ministra' of čl. 4 st. 5 in conformity with "
    "the Constitution; no provision changed.")
FBIH_PROFIT_COURT = (
    "Constitutional Court of FBiH (MH-1152; the Court's pages in the Internet Archive's copies, read 2026-12-24): "
    "U-18/17 of 24. 1. 2023 (pid=801) discontinued the review of the words 'zaključno sa obračunskim periodom "
    "2015. godine' in čl. 61 st. 1; no provision changed.")

FBIH_PARLIAMENT = "https://parlamentfbih.gov.ba/v2/userfiles/file/"   # adopted texts (Usvojeni materijali_YYYY)
FBIH_REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"   # the Government of FBiH's old register (fbih_register.py)
FBIH_NEW_REGISTER = "https://fbihvlada.gov.ba/bs/"   # the Government of FBiH's register from 2019 (/bs/zakoni)
FBIH_REVENUES_NOTES = [   # MH-695
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 22/06 (8. 5. 2006), in force on the day "
    "after publication and applied from January 2006 (čl. 26). It sets which public revenues belong to the Federation, "
    "the cantons and the local self-government units (čl. 1), the shares of the revenue from the single account of the "
    "Indirect Taxation Authority (čl. 6), of income tax (čl. 10, 13, 24) and of profit tax (čl. 4, 10), and the formulas "
    "for the cantons' and municipalities' single-account shares (čl. 9, 12, 12a). The Pravilnik o načinu uplate, "
    "pripadnosti i raspodjele javnih prihoda u FBiH (54/20 …) is its bylaw (čl. 19 st. 2).",
    "Text (MH-695): the law as published, 22/06, from the Government of FBiH's register of laws (" + FBIH_REGISTER +
    "2006/zakoni/19bos.htm, Bosnian; scripts/corpus/fbih_register.py), with 22/09 (2009/zakoni/13bos.htm), 35/14 "
    "(2014/zakoni/11.html), 94/15 (2015/zakoni/25.html) from the same register and 17/22 from the Government's new "
    "register (/bs/3-zakon-o-izmjeni-zakona-o-pripadnosti-javnih-prihoda-u-federaciji-bosne-i-hercegovine) applied by "
    "amend.py. These are the Government's copies of the texts as published, not gazette pages. The Tax Administration's "
    "Bosnian copies of the six acts (pufbih.ba API, entry 'JP - Javni prihodi') agree with them in substance; they "
    "were read, not used as the text.",
    "43/08 (14. 7. 2008) replaced čl. 6 ('Prihodi sa jedinstvenog računa koji pripadaju Federaciji, raspoređuju se, "
    "i to:' 3,05% for the demobilised soldiers' benefits, Federacija 34,93%, kantoni 49,7%, jedinice lokalne samouprave "
    "8,42%, Direkcija cesta 3,9%; the register prints the items without letters), and its čl. 3 says 'Rješenja iz ovog "
    "Zakona primjenjivat će se do 31.12.2008.godine.' It is not applied: from 1. 1. 2009 čl. 6 of 22/06 governs again. "
    "Read so because the later acts amend the 22/06 wording of čl. 6, which 43/08 does not have: 35/14 čl. 3 replaces "
    "'Direkcija za ceste' in 'tački d)' (22/06: 'd) Direkcija za ceste 3,9%'; 43/08: 'Direkcija cesta', fifth item) and "
    "94/15 čl. 1 rewrites 'tačka b)' as the cantons' share, 51,23% (22/06: 'b) finansiranje funkcija kantona 51,48%'; "
    "43/08's second item is the Federation's 34,93%) and adds e) 'Iza tačke d)'. So read, the shares are 36,2 + 51,23 + "
    "8,42 + 3,9 + 0,25 = 100%, as the payment rulebook prints them (tač. 2.1.3).",
    "The Tax Administration's unofficial consolidation (8afcc-zakon-o-pripadnosti-jp-u-bih-precisceni.pdf, '22/06, "
    "43/08, 22/09, 35/14, 94/15 i 17/22') is not followed: it keeps 43/08's čl. 6 and applies 94/15 to it, printing "
    "'a) … 3,05%', 'b) finansiranje funkcija Federacije 34,93%', 'c) finansiranje funkcija kantona 51,23%', 'd) … "
    "8,42%', 'e) finansiranje funkcija Grada Sarajeva 0,25%' and a second 'e) Upravitelji cesta 3,9%' (101,78% in "
    "all); it also keeps 22/06's heading 'Raspodjela prihoda Kantona Sarajevo' over čl. 24, as amend.py does here.",
    "Amendments as printed: 22/09 čl. 2 and 3 and 94/15 čl. 1 rewrite list items with no closing punctuation (čl. 10 "
    "tač. b, čl. 13 st. 1 tač. a, čl. 6 tač. b and e: 'b) finansiranje funkcija kantona 51,23%'), kept so; 22/09 čl. 4 "
    "replaced čl. 24 st. 2, and 35/14 čl. 12 then replaced the whole čl. 24. 17/22 čl. 1 ('broj \"1,9658\" zamijeniti "
    "brojem \"1,5\", brisati tačku i dodati tekst') gives čl. 9 st. 2 '… iznosi 1,5 te će se …' (a space where the "
    "full stop was; the Tax Administration's consolidation prints '1,5, te'). 35/14 čl. 6 inserts čl. 12a with its "
    "formula and legend as lines of st. 1, since st. 2 cites 'formule iz stava 1.'. Čl. 21 and 23 are '(brisano)' "
    "(35/14 čl. 9, 11).",
    "Kept as published (22/06): čl. 4 tač. a '(Službeni glasnik BiH\", broj 55/04)' without an opening quotation mark; "
    "čl. 10 tač. a ends 'ovog Zakona.;'; čl. 13 st. 1 tač. h ends 'samouprave..'; čl. 15 st. 1 prints its last item "
    "'17 robne rezerve.' without a full stop after the number; čl. 17 cites 'robne rezerve Federacije iz člana 14. "
    "tačka 17.', which are čl. 15 st. 1 tač. 17 (čl. 14 has no points); čl. 11 prints 'druge potrebe utvrđene "
    "planovima rashoda …' on its own line after '5. socijalna problematika; i,' (joined to it here as the end of the "
    "sentence); čl. 26 'primjenjuje se od januara 2006. godine' (published 8. 5. 2006).",
    "The act lists of Službene novine FBiH 2006–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match "
    "'PRIPADNOSTI JAVNIH PRIHODA' --match 'PRIPADNOSTI PRIHODA', read 2026-12-19, MH-695) list the law (22/06, 8. 5. 2006) "
    "and exactly the five amending acts applied or read here: 43/08 (14. 7. 2008), 22/09 (6. 4. 2009), 35/14 (9. 5. "
    "2014), 94/15 (9. 12. 2015), 17/22 (4. 3. 2022); besides them a Government decision 'ODLUKU O RASPODJELI SREDSTAVA OD "
    "3,05% IZ ČLANA 1. STAV 1. TAČKA A) ZAKONA O IZMJENAMA O DOPUNAMA ZAKONA O PRIPADNOSTI JAVNIH PRIHODA' (16/09, 18. 3. "
    "2009; not read: it may distribute the 3,05% collected in 2008, or show that the Government applied 43/08 after "
    "31. 12. 2008) and two Government decisions appointing a working group for a new law (83/11, 55/12). Issues "
    "2012/072, 2018/090, 2019/059, 061, 2022/004, 005 list no act and were not checked. No repeal was found.",
    "Constitutional Court of FBiH (MH-1152; the Court's pages in the Internet Archive's copies, read 2026-12-24), "
    "all without effect on the text: U-13/06 of 13. 9. 2006 found čl. 3, 6, 12, 13, 16, 20, 21 and 22 of 22/06 "
    "not contrary to the Constitution; U-18/08 of 4. 11. 2008 found čl. 1 st. 1 tač. a) of 43/08 not in "
    "conformity and let it apply only until 10. 12. 2008 (43/08 is not applied here in any case, see the note on "
    "it); U-12/21 of 20. 1. 2022 (pid=723) refused the request of Tešanj on čl. 12 st. 2 and 4; U-14/22 of 26. "
    "10. 2022 (pid=772) found that 17/22 does not breach local self-government, and U-17/22 of 13. 6. 2023 "
    "(pid=841) that 17/22 was adopted in conformity with the Constitution.",
    "Paragraphs are not numbered; the amending acts cite them by position ('u članu 9. u stavu 3.', 'u članu 12. u "
    "stavu 4.', 'u članu 13. u stavu 2.'), so 'st. P' is the P-th paragraph. Lists 'a)' to 'h)', '1.' to '17.', "
    "'a.' to 'd.' and dashes stay in their paragraph.",
]
FBIH_REGISTRATION_CHECKED = (
    "The act lists of Službene novine FBiH 2009–2026 (gazette_toc.py, --match 'SISTEMU REGISTRACIJE' --match 'SUSTAVU "
    "REGISTRACIJE' --match 'NAPLATE DOPRINOSA', checked 2026-12-24) show the law, 42/09 of 6. 7. 2009, and exactly the four "
    "amending acts named here: 109/12 of 19. 12. 2012, 86/15 of 6. 11. 2015, 30/16 of 20. 4. 2016 and 96/21 of 1. 12. 2021. "
    "Issues 2012/072, 2018/090, 2019/059, 2019/061, 2022/004 and 2022/005 list no act and stay unchecked. The lists give "
    "titles only, so an amendment inside another act would not show.")
FBIH_REGISTRATION_NOTES = [   # MH-1542
    "Text (MH-1542): the law as published, 42/09, from the Tax Administration's Bosnian copy (pufbih.ba, PDF with a text "
    "layer, listed by the site's API under 'Z5 - Jedinstveni sistem registracije, kontrole i naplate doprinosa'), with "
    "109/12, 86/15, 30/16 and 96/21 (the Tax Administration's Bosnian copies) applied by amend.py (edits in "
    "scripts/corpus/amendments/fbih-zakon-o-jedinstvenom-sistemu-registracije-kontrole-i-naplate-doprinosa.json). These are "
    "the Tax Administration's copies of the texts as published, not gazette pages. 42/09, 109/12, 86/15 and 30/16 were "
    "compared word for word with the Government of FBiH's old register of laws (bosanski/zakoni/2009/zakoni/28bos.htm, "
    "2012/zakoni/32.html, 2015/zakoni/18.html, 2016/zakoni/9.html, read in the Internet Archive's copies, as the site "
    "answered with a browser check on 2026-12-24): the texts agree (one typing slip in the citation of the law in 109/12 "
    "čl. 1, 'inaplate'). 96/21 was read in the Tax Administration's copy only.",
    "The Tax Administration's unofficial consolidation ('neslužbena prečišćena verzija', 490ad-…-preciscen-96-21.pdf, the "
    "same file text under the Croatian link) is not used: it puts the item '2) mjesečnu prijavu podataka o doprinosima' that "
    "109/12 čl. 3 adds to čl. 13 st. 5 (the pension institute) into st. 6 (the statistics institute), and prints the upper "
    "fine of čl. 30 st. 3 as '20.00,00 KM'; otherwise it differs in punctuation, line breaks and hyphens.",
    "Readings: 109/12 čl. 1 adds 'uključujući pravno i fizičko lice … osiguranje,' after 'lice' in čl. 3 tač. 7: a comma is put "
    "before it, as the sentence needs and the consolidation prints; 109/12 čl. 5 deletes 'godišnje prijave podataka o "
    "doprinosima' in čl. 16, and one of the two commas around it goes too; 109/12 čl. 6 (čl. 18) is not applied, as 30/16 čl. 3 "
    "replaces the whole article. Items left last in a list after 109/12's deletions keep their ';' (čl. 13 st. 2, čl. 30 st. 1).",
    "Kept as published: čl. 30 st. 1 'od 5000,00 KM' (86/15 čl. 1, no thousands separator); čl. 13 st. 6 'fizička lica "
    "-poduzetnike'; čl. 31 st. 1 tač. 3 '(čl.12., 14. i 15.)'. Čl. 15, deleted by 109/12 čl. 4, is an entry '(brisano)'; "
    "čl. 31 st. 1 tač. 1 to 3 still cite it (findings/lint.json).",
    "Paragraphs are not numbered and are cited by position ('stava 1. ovog člana'); the items '1.' to '17.' of čl. 3 and the "
    "lists '1)' stay in their paragraph.",
    FBIH_REGISTRATION_CHECKED,
]
FBIH_GAMBLING_NOTES = [   # MH-703
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 48/15 (24. 6. 2015), in force on the "
    "eighth day after publication (čl. 137); it repealed the Zakon o igrama na sreću 01/02, 40/10 (čl. 136). It governs "
    "who may organise games of chance in the Federation and how: the Lutrija BiH, a limited liability company of the "
    "Federation, holds the right to all games (čl. 8 st. 2, 19) and alone organises the classical (lottery) games (čl. 14), "
    "companies seated in the Federation organise casino games, betting and slot-machine games on the Ministry's approval "
    "(čl. 10, 54, 76, 94), and internet games (čl. 109); the fees are revenue of the Federation (čl. 7). The Pravilnik o "
    "načinu uplate, pripadnosti i raspodjele javnih prihoda u FBiH (54/20 …) cites it for the fees (tač. 5.1.2 …).",
    "Text (MH-703): the law as published, 48/15, from the Government of FBiH's register of laws (" + FBIH_REGISTER +
    "2015/zakoni/5.html, Bosnian, UTF-8; scripts/corpus/fbih_register.py), with the correction of 60/15 ('Ispravka Zakona o "
    "igrama na sreću (objavljenog na bosanskom jeziku)', Službene novine FBiH 60/15, 5. 8. 2015, issued by the secretaries "
    "of both Houses) applied by amend.py from the Tax Administration's copy (pufbih.ba API, entry 'Z7 - Igre na sreću', "
    "61d96-zakon-o-igrama-nasrecu-60_15.pdf; the register has no page for it). These are the Government's and the Tax "
    "Administration's copies of the texts as published, not gazette pages.",
    "Compared word by word with the Tax Administration's copy of 48/15 (09644-zakon-o-igrama-na-srecu-2015.pdf, headed "
    "'Službene novine Federacije BiH, broj 48/15', text layer): about sixty differences, nearly all case, spacing and "
    "hyphens ('Ovog'/'ovog' in čl. 12, 68, 89, 92, 119, 'Stav' in čl. 11; '2%'/'2 %'; 'online'/'on-line'; 'jack-pota'/'jackpota') or slips of "
    "one copy (that copy: čl. 17 'Ukupna vrijednog', čl. 18 'u kojma', čl. 59 'od djela', čl. 54 'drugačije uređe', čl. 89 "
    "'podnošenja'; the register: čl. 7 st. 6 'zatim i Odboru', čl. 92 st. 5 '10-ogu', čl. 113 'obezbijediti' for "
    "'obezbjediti'). The register is followed except in čl. 52 st. 3, where it ends the sentence at 'do dvadesetog dana u "
    "tekućem': 'mjesecu za prethodni mjesec.' is supplied from the other copy (as čl. 6 st. 3 words the same duty).",
    "Paragraphs are not numbered; the law and the correction cite them by position ('U članu 89. stavu 3. tački 3)', 'U članu "
    "107. … u stavu 6.', 'U članu 116. … u stavu 3.', 'u stavu 4. u tački 10)'), so 'st. P' is the P-th paragraph. The "
    "register's paragraphs are kept: they give the correction's numbering, where the other copy breaks some paragraphs "
    "after a sentence (čl. 57, 63, 67, 68, 71, 89, 93, 95, 103, 104, 107, 116: 'Odobrenje se može produžiti i oduzeti …' "
    "on its own line) or joins two (čl. 35, 84). Lines the page breaks before a capital are joined (čl. 17 st. 1, 19, 57, "
    "78, 128). Lists '1)' stay in their paragraph; the formula line '(ULOG = UPLATA – NAKNADA 5% NA TERET IGRAČA)' under "
    "čl. 3 tač. 19 is part of that item's paragraph. Titles printed under the heading without parentheses are `heading`; "
    "a title stands over a group of articles ('Srećka' over čl. 41, 'Loto, keno …' over čl. 42–44).",
    "60/15 corrects 'trrente' and 'holden' in čl. 3 tač. 10 and the cross-references of čl. 7, 52, 68, 89, 90, 92, 93, 95, "
    "96, 102, 104, 106–110, 115–118, 125, 129–132 (the law was renumbered before publication: 'iz člana 92.' for the fees "
    "now in čl. 91, '(čl. 110. do 120.)' for the internet games now in čl. 109 to 119; 109 st. 2 the other way, '75.' to "
    "'76.'). Applied as the numbers and words it names. Where its quotes differ from the text in punctuation or spacing, "
    "the text's punctuation is kept: čl. 7 st. 3 tač. 6 and čl. 131 tač. 2 '93. stav 3.;' (60/15 '93. stav 3;'), čl. 89 "
    "st. 3 tač. 3 'iz člana 94. Ovog zakona' (60/15 'član 94. ovog zakona'), čl. 116 st. 1 'ovog zakona.' and čl. 132 'i "
    "110. ovog zakona.' (60/15 ','), čl. 129 tač. 15 '(čl.95. do 108.)'; and where its new words change only punctuation "
    "(čl. 115 st. 2 adds ',', čl. 116 st. 1 and čl. 118 st. 1 end the reference with '.', čl. 129 tač. 13 and čl. 131 tač. "
    "1 drop the ',', čl. 129 tač. 16 '(član 100)'), only the number is changed, since a full stop there would end the "
    "sentence. The Tax Administration's consolidation agrees with every number so corrected.",
    "The Tax Administration's unofficial consolidation (026e6-zakon-o-igrama-na-srecu-preciscen-ispravan-tekst.pdf, "
    "'48/15 i 60/15-ispravka', '- prečišćena neslužbena verzija -') was read, not followed: it leaves out čl. 7 st. 2 "
    "tač. 6 'promoviranje kulture' (both copies of 48/15 print it) and renumbers 7) to 10) as 6) to 9), and corrects "
    "'hold,em' in čl. 57 st. 1, which 60/15 does not.",
    "Kept as published (both copies of 48/15): čl. 78 st. 4 'Ministarstvo finansija može u slučaju sumnje na "
    "nepravilnosti, zatražiti provjeru slučajnosti' printed a second time, whole, as st. 5; čl. 57 st. 1 'texas hold,em "
    "poker'; čl. 74 st. 4 'od osnovice za obračun naknade iz stava 4. ovog člana' (the base is defined in st. 5); čl. 3 "
    "tač. 10 'chemin der fer', 'carps', 'carriben poker'; čl. 7 st. 3 tač. 6 ends 'stav 2.),' with a closing "
    "parenthesis and no opening one; čl. 52 st. 3 'Sportska društva' with a capital.",
    "The act lists of Službene novine FBiH 2015–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match 'IGRAMA NA "
    "SRE' --match 'IGARA NA SRE' --match 'IGRAMA' --match 'KOCK', read 2026-12-20, MH-703) list the law ('UKAZ O PROGLAŠENJU "
    "ZAKONA O IGRAMA NA SREĆU', 48/15, 24. 6. 2015) and its correction (60/15, 5. 8. 2015) and no amending or repealing "
    "act; besides them the Ministry's rulebooks under the law (58/15, 91/15, 13/16, 14/16, 23/16, 40/16, 59/16, 72/16, "
    "63/19, 49/22, 23/24), the Government's Uredba on the distribution of the fees (89/15, 11/17, 87/22) and its yearly "
    "decisions on the beneficiaries. Issues 2018/090, 2019/059, 061, 2022/004, 005 list no act and were not checked; a "
    "decision of the Constitutional Court of FBiH on the law would not show in these titles and was not searched.",
    "Constitutional Court of FBiH (MH-1152; the Court's pages in the Internet Archive's copies, read 2026-12-24): "
    "U-29/17 of 25 September 2018 (pid=556) found in conformity with the FBiH Constitution čl. 4, 8 st. 2 and 3, "
    "14, 19 st. 3 and 4, 28, 30, 54 st. 1, 55, 70, 71, 72 st. 1, 73, 74 st. 1, 76, 84, 89-93, 94 st. 1, 95 st. 2, "
    "97, 102, 104-107, 109 st. 1 and 2, 116, 117 and 118 (the position of Lutrija BiH); no provision changed.",
]
GAMBLING_52_4 = ("uplati mjesečne naknade dužni su dostaviti nadležnom uredu Porezne uprave najkasnije do dvadesetog dana "
                 "u tekućem")   # čl. 52 st. 3, the page's second line
FBIH_ADMIN_CONSOLIDATED = ("https://pufbih.ba/v1/public/upload/zakoni/"
                           "Zakon%20o%20poreznoj%20upravi%20FBiH-PRECISCEN%20TEKST%20-%20NOVI%2022.pdf")
FBIH_ADMIN_NOTES = [
    "Text (MH-291): the law as published, 33/02, from the Government of FBiH's register of laws (" + FBIH_REGISTER +
    "2002/zakoni/33_bos.htm, Bosnian; scripts/corpus/fbih_register.py), with the eight amending acts applied by "
    "amend.py (edits in scripts/corpus/amendments/fbih-zakon-o-poreznoj-upravi-federacije-bosne-i-hercegovine.json): "
    "28/04, 57/09, 40/10, 27/12 and 7/13 from the same register (Bosnian), 71/14, 91/15 and 44/22 from the Tax "
    "Administration's copies (pufbih.ba, Bosnian, text layer; the register has no later pages). These are the "
    "Government's and the Tax Administration's copies of the texts as published, not gazette pages. The Tax "
    "Administration's copy of 33/02 (6a36f-…_bs.pdf) agrees with the register's word for word, except 'zemljišnoknjižnog' "
    "for 'zemljišno-knjižnog' in čl. 50 st. 3, which 27/12 replaced.",
    "Until MH-291 the text was the Tax Administration's unofficial consolidation ('neslužbena prečišćena verzija', " +
    FBIH_ADMIN_CONSOLIDATED + "). Compared with this text it differs in over a hundred places: it rewords text of "
    "33/02 that no act amended (čl. 85: 'dužno je … platiti kaznu od' for 'dužna je … platiti i kaznu u iznosu od'; "
    "čl. 11 'zaposleniku' for 'radniku'), and of 40/10 (čl. 4 st. 2 'Vlada Federacije Bosne i Hercegovine' for 'Vlada "
    "Federacije,'; čl. 4 st. 5 'u Federacije BiH (\"Sl. novine'; čl. 1 st. 2 'poreza I doprinosa'; čl. 66 st. 7 'kako' "
    "for 'da'), lower-cases the defined terms of čl. 3, corrects slips the published text prints, and splits or joins "
    "paragraphs (čl. 5 st. 4, čl. 54). The old consolidation is no longer used.",
    "Kept as published (in both copies of 33/02): čl. 3 tač. (9) 'na bilo kojom nivou', tač. (14) 'ured Poreze uprave na "
    "bilo kojoj razini'; čl. 5 st. 6 'aktivnosti. a posebno'; čl. 15 'od kojg se', 'identifikacion broj'; čl. 34 "
    "'njein nasljednik'; čl. 39 st. 1 'plačanje'; čl. 63 'podatci'; čl. 64 st. 3 ends without a full stop; čl. 85 "
    "'prijavljjene', 'iz stava 1.'; čl. 86 'propisan l članom'. From 40/10: čl. 15a 'dodijele'; čl. 47 st. 2 point '2.' "
    "between points '1)' and '3)' (40/10 čl. 22 replaces it so); čl. 73 st. 1 and 2 and čl. 74 st. 1: the indents 40/10 "
    "replaces end as quoted, without ';' or '; i'. From 27/12: the indents it adds to čl. 3 tač. (4) follow indents that "
    "end with a full stop.",
    "Readings: 40/10 čl. 2 replaces 'radnik' with 'zaposlenik' in čl. 3 tač. (9), printed 'Radnik' (capitalised, so "
    "'Zaposlenik'); 40/10 counts the line 'Postoje:' with its points 1) to 3) in čl. 47 as indent 5 of st. 1 and the "
    "paragraph after it as st. 2 (here st. 2 and 3, as the page prints them); 40/10 čl. 26 calls the paragraph of čl. "
    "54 it amends st. 11 and 27/12 adds st. 15 'iza stava 14.': the page prints čl. 54 in one paragraph more, so they "
    "are st. 12 and 16 here; 40/10 čl. 24 (čl. 50) is not applied, 27/12 čl. 8 replaces the whole article; 27/12 čl. 2 "
    "adds 'uručenje dokumenata,' after 'akti' and čl. 3 'odgovorno lice u pravnom licu,' after 'pravno lice' (a comma "
    "before, as the sentence needs); 57/09 prints the full stop of its new čl. 2 st. 2 after the closing quotation "
    "mark, kept, as 27/12 čl. 2 replaces 'tačka' at its end; 71/14 quotes the words it replaces as '… dospjelih a "
    "nenaplaćenih … br. 25 /06)' and 91/15 '… broj 48/01, 52/01 i 42/06)', where the text reads 'dospjelih, a', "
    "'broj 25/06)' and 'br. 48/01, …' (applied to them), and the full stop inside 71/14's new words is left out as the "
    "paragraph goes on; 7/13 čl. 2 quotes 'kamate na osnovni dug i konačno izmirenje poreznih obaveza' where čl. 63 st. "
    "2 reads '… i konačno, za izmirenje …'.",
    "Layout: paragraphs are not numbered (cited by position, 'stava 2. ovog člana'): each line that is not a list item "
    "is a paragraph. Čl. 3 prints each definition as '(1) Porez' followed by an indent '- novčani iznos …'. The seven "
    "definitions 40/10 puts into čl. 3 tač. (1) are printed with a bullet in the Tax Administration's copy of 40/10 "
    "(Serbian edition, Symbol font) and without one on the register's page; they are items '•' here. Čl. 5 st. 4 holds "
    "two sentences, as both copies print it and as 40/10 čl. 4 counts the paragraphs (seven in 33/02). Čl. 76 st. 1 "
    "and 2 are printed on one line; split, as 40/10 čl. 39 replaces st. 2 and 3 and renumbers st. 4. The page breaks "
    "lines inside sentences (<br>); those are joined (listed below). Deleted articles ('Član 77. briše se', 40/10; "
    "'Čl. 90. do 93. brišu se', 44/22) are entries '(brisano)'. The signatures after čl. 99 are left out.",
    "Constitutional Court of FBiH (MH-1480, read 2026-12-25): U-14/10 of 9. 3. 2011 (29/11) reviewed čl. 50 and "
    "čl. 16 of an amending law; 27/12 čl. 8 has since replaced čl. 50, so no provision changed. The judgment "
    "itself was not read; it is known from the Court's own list of judgments not carried out (letter S-16-1/20 "
    "of 25. 2. 2020, parlamentfbih.gov.ba, 'odg_aner_5_sjednica.pdf').",
]

FBIH_CONTRIBUTIONS_NOTES = [
    "Text (MH-665): Tax Administration of FBiH (Porezna uprava Federacije BiH, pufbih.ba), 'Zakon o doprinosima - "
    "prečišćena neslužbena verzija' ('Službene novine Federacije BiH' broj: 35/98, 54/00, 16/01, 37/01, 1/02, 17/06, "
    "14/08, 91/15, 104/16, 34/18, 99/19, 4/21, 06/23 i 33/25), PDF with a text layer, listed by the site's API (" +
    PUFBIH_API + ", entry 'Z4 - Doprinosi') with the original law and the thirteen amending acts. Not gazette pages; "
    "the consolidation is unofficial, and no official consolidated text was found. Its title lines, its footnote on "
    "33/25 ('Objavljen … 07.05.2025. … primjenjuje se od 01.07.2025. godine') and the signatures after čl. 23 are "
    "left out.",
    "Compared (MH-665) line by line with the Bosnian text of the act that last wrote each provision, every amending "
    "instruction checked against the text it produces: 35/98 with the Government of FBiH's register page (" +
    FBIH_REGISTER + "1998/zakoni/45%20b%20zakon.htm) and the Tax Administration's copy (57298-…-35_98-bs.pdf), "
    "which hold the same text: both are retyped without č, ć, ž, š, đ and dashes and print each article as one "
    "paragraph (and 'kantonizupanije', 'Federalni ministar finansija Federalni ministar financija', the two "
    "language forms run together). So the words of 35/98 that no act changed (čl. 1 st. 1 and 3, čl. 2, čl. 4 st. 2, "
    "most of čl. 5, čl. 6 tač. 2-9 and 12, čl. 7 st. 3, čl. 8 st. 1 and 5, čl. 9 st. 3, čl. 18, 19, 21, 23 and the "
    "chapter titles) were compared with diacritics, dashes and case ignored, and all agree; their diacritics and "
    "the division of the articles into paragraphs are the consolidation's, which agree with how the amending acts "
    "count paragraphs (1/02 on čl. 7 st. 2 and 3, 14/08 on čl. 7 st. 5 and čl. 8, 17/06 on čl. 1 st. 2, 33/25 on čl. "
    "7 and 9) but are not checked against the gazette page of 35/98, which is not free. 54/00 (the High "
    "Representative's decision; the register of 2000 has no page for it), 16/01, 37/01, 1/02 and 17/06: the Tax "
    "Administration's Bosnian copies (with diacritics), checked against the register's pages of 16/01, 37/01 "
    "(2001, without diacritics), 1/02 and 17/06; 14/08, 91/15, 104/16, 34/18 and 4/21: the register's Bosnian pages "
    "(the Tax Administration's 4/21 is the Croatian edition, '31. prosinca 2022.'); 99/19: the Tax Administration's "
    "copy (the register's 2019 link leads to the home page); 6/23 and 33/25: the Government's new register.",
    "Corrected (edits in scripts/corpus/amendments/fbih-zakon-o-doprinosima.json): čl. 11 st. 1 begins with the "
    "sentence 14/08 čl. 11 adds ('Doprinosi se obračunavaju pri obračunu plaće.'), which the consolidation leaves "
    "out; čl. 11 st. 1 'fizičko lice koje samostalno' (91/15 čl. 3 deletes '- rezident Federacije'; consolidation "
    "'fizičko lice - koje') and 'obveznici doprinosa i to:' (37/01, no comma); čl. 13 'obaveznog penzijskog i "
    "invalidskog osiguranja, zdravstvenog osiguranja i osiguranja od nezaposlenosti' (16/01 čl. 5; the "
    "consolidation has the Croatian 'mirovinskog', 'neuposlenosti'); čl. 20a 'u periodu do 31.12.2022. godine.' (4/21 "
    "čl. 1, Bosnian; consolidation 'do 31. decembra 2022.'); čl. 10 tač. 2 '- 2,50% …', '- 2,00% …' and čl. 10b "
    "'- 19,50% …', '- 14,50% …' as 33/25 čl. 4 and 5 print them (consolidation '2.50 %', '19.50 %'), and čl. 10 tač. 2 "
    "ending '(… član 8.):' (14/08 čl. 9; consolidation ');'); čl. 8 st. 4 'Doprinosi iz st. 1., 2. i 3.' (14/08 čl. 7; "
    "consolidation 'stava'); čl. 7 st. 3 'zaposlenih u Federaciji u skladu sa članom 6.a' (no comma, 14/08 čl. 5 "
    "replacing 35/98's 'po posljednjem objavljenom podatku'); čl. 7 st. 1 and čl. 8 st. 1 'radnika', as 35/98 "
    "prints them (no act replaces them; consolidation 'zaposlenika'); čl. 17a 'izreči', as both Bosnian copies of "
    "14/08 print it (Croatian 'izreći'); čl. 21 'Danom početka primjene' (see readings); and the final punctuation "
    "listed below.",
    "Readings: 17/06 čl. 3 replaces 'radnik' in čl. 6 tač. 1, 3, 4, 7, 10 and 11; tač. 4 holds no such word and tač. 5 "
    "is not named, so tač. 5 keeps 'radnika' (the consolidation replaces it). 17/06 čl. 2 replaces 'radnik' 'u drugom "
    "redu' of čl. 5 st. 3 al. 1, which prints 'radnike' twice ('zapošljava radnike, za radnike'): both are "
    "'zaposlenike', as in the consolidation (which one the gazette's second line holds is unchecked). 14/08 čl. 5 "
    "replaces 'prema posljednjem objavljenom podatku Federalnog zavoda za statistiku' in čl. 7 st. 2, 3 and 4; st. 4 "
    "(now st. 3) reads 'po posljednjem objavljenom podatku' (35/98), and those words are replaced. 14/08 čl. 13 "
    "replaces 'iz plaće' in čl. 11b, which reads 'iz plaća' (37/01): applied to it. 14/08 čl. 21 replaces 'stupanja "
    "na snagu' in čl. 21, which holds it twice: both are replaced (the consolidation replaces only the second). 14/08 "
    "čl. 11 adds 'ili' after 'zanimanje' in čl. 11 st. 1 tač. b), where a comma follows: 'zanimanje ili, koje se "
    "bavi', as written (the consolidation drops the comma); it deletes 'Obračun i' at the start of the sentence, "
    "and 'Uplatu' is capitalised, as in the consolidation. Text an amending act inserts ends as it is quoted: čl. 5 "
    "st. 1 al. 6 without ';' (14/08 čl. 2), čl. 6 tač. 10 '0,30.' (6/23 čl. 1), tač. 11 'djelatnost.' (14/08 čl. 3); "
    "čl. 5 st. 3 al. 2 and čl. 8 st. 2 tač. f) keep the full stop that ended them before 14/08 čl. 2 and 91/15 čl. 2 "
    "added items after them (the consolidation puts ';' in all five). 17/06 čl. 1 and 14/08 čl. 20 print the full "
    "stop after the closing quotation mark (čl. 1 st. 2, čl. 20 st. 3): kept at the end, as in the consolidation. "
    "33/25 čl. 4 and 5 quote the rates they replace as '6,00%', where 14/08 printed '6,00 %': applied. 37/01: the "
    "register's page reads 'zaposlen u nerezidenta, Federacije' (čl. 11 st. 1 tač. c) and 'stava 1.' (čl. 11b), the "
    "Tax Administration's copy 'zaposlen kod nerezidenta Federacije' and 'stav 1.', kept (so 54/00 and the "
    "consolidation). 91/15: the register's page reads 'stav 2. I koeficijenta' (čl. 8 st. 2 tač. g), the Tax "
    "Administration's copy 'i', kept.",
    "Kept as published: čl. 6 tač. 10 'lzuzetno' (6/23, a lower-case L, on the register's page and the Tax "
    "Administration's copy); '6.a' and '6a.' as each amending act prints them. Layout: paragraphs are not numbered "
    "(cited by position, 'stav 2. ovog člana'): each line that is not a list item is a paragraph. The headings "
    "'Član 6.a', 'Član 10.a', 'Član 10.b' (14/08) are čl. 6a, 10a, 10b. Čl. 3, deleted by 99/19 čl. 1 ('član 3. "
    "briše se'), is an entry '(brisano)'. The Tax Administration's copy of 14/08 is headed 'broj 19/08'; the "
    "register lists the act in 14/08, and every later act cites 14/08.",
    "References as printed (MH-665): čl. 10 tač. 4 cites 'člana 7. stav 4.' and čl. 20 st. 3 'člana 7. st. 2., 3. i 4.', "
    "both written by 14/08 when čl. 7 had four paragraphs; 33/25 čl. 1 deleted st. 3 of čl. 7 and renumbered st. 4 "
    "as st. 3 without changing either citation, so čl. 7 has three paragraphs (findings/lint.json). Čl. 9 st. 3 "
    "'obuhvaćene stavom 1. ovog člana' was written for the paragraph that is st. 2 since 33/25 čl. 3 inserted a new "
    "st. 1. Čl. 11b and 14c cite 'člana 1. stav 1. tač. b) i c)' (54/00, 37/01), and čl. 1 lists no points.",
    "The act lists of Službene novine FBiH 1998–2026 (gazette_toc.py --match DOPRINOS, checked 2026-12-19) show the law (35/98 "
    "of 3. 9. 1998) and exactly the thirteen amending acts named here, 14/08 in the issue of 24. 3. 2008; the other acts with "
    "'Zakona o doprinosima' in their titles are a Ministry of Finance decision appointing a commission to draft a new law "
    "(71/11) and a Government decision appointing a working group on amendments for the textile, footwear and leather "
    "wages (5/14), neither of which amends it. Issues 2012/072, 2018/090, 2019/059, 2019/061, 2022/004 and 2022/005 list no "
    "act and stay unchecked.",
    "Constitutional Court of FBiH (MH-1152; the Court's pages in the Internet Archive's copies, read 2026-12-24): "
    "U-22/21 of 21. 3. 2023 (28/23 of 19. 4. 2023; pid=805) found čl. 7 st. 2 and 3 (the base for part-time work) "
    "not in conformity with the Constitution and gave the Parliament six months; a later ruling (on the same "
    "page) says the judgment was not carried out. 33/25 čl. 1 has since replaced st. 2 and deleted st. 3, so "
    "nothing is left to remove. U-16/25 of 21. 10. 2025 (pid=988) found čl. 6 tač. 11 and čl. 10a in conformity.",
]

FBIH_ACTS = {
    "fbih-income": {
        "url": PUFBIH + "d9bf6-zakon-o-porezu-na-dohodak-ispravan-tekst.pdf",
        "page": PUFBIH_API,
        "amendment_urls": [FBIH_REGISTER + "2008/zakoni/4bos.htm", FBIH_REGISTER + "2010/zakoni/17bos.htm",
                           FBIH_REGISTER + "2011/zakoni/11bos.html", FBIH_REGISTER + "2013/zakoni/2.html",
                           FBIH_REGISTER + "2013/zakoni/20bos.html",
                           PUFBIH + "788f3-10_08-bs.pdf", PUFBIH + "6f63b-zakon_9_10-bos.pdf",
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
        # paragraphs and points the PDF prints on one line (10/08 prints each on its own line)
        "split": [("(4) Amortizacija se priznaje", "(5) Ministar donosi"),
                  ("(2) Rezidentni porezni obveznici iz člana 2.", "1) 0,5 osnovnog"),
                  ("4) 0,9 osnovnog ličnog odbitka", "5) 0,3 osnovnog"),
                  ("(4) Akontacija poreza na dohodak plaća se mjesečno", "(5) Porezna uprava može"),
                  ("Ministar će u roku od 60 dana", "1) Pravilnik o primjeni"),
                  ("1) Pravilnik o primjeni Zakona o porezu na dohodak, kojim", "2) Propis o obračunu"),
                  ("2) Propis o obračunu ubrzane", "3) Propis o utvrđivanju")],
        "edits": "fbih-zakon-o-porezu-na-dohodak.json",
        "notes": [
            "Text: Tax Administration of FBiH (Porezna uprava Federacije BiH, pufbih.ba), 'Zakon o porezu na dohodak - "
            "Prečišćena neslužbena verzija teksta' ('Službene novine Federacije BiH', broj: 10/08, 9/10, 44/11, 7/13 i "
            "65/13), PDF with a text layer, listed by the site's API (" + PUFBIH_API + ", entry 'Z3 - Porez na "
            "dohodak') with the original law and the four amending acts. Not gazette pages; the consolidation is "
            "unofficial. Its title lines and the signatures after čl. 53 are left out.",
            "Compared (MH-291) article by article with the Bosnian texts of the law and its four amending acts on the "
            "Government of FBiH's register of laws (fbihvlada.gov.ba/bosanski/zakoni/YYYY/, scripts/corpus/fbih_register.py; "
            "the Government's copies of the texts as published): 10/08 for every provision no later act wrote, 9/10, 44/11, "
            "7/13 and 65/13 for the provisions they insert or replace, and every amending instruction checked against the "
            "text it produces. The section and division titles match 10/08 (čl. 34's as 65/13 wrote it). Corrected "
            "(edits in scripts/corpus/amendments/fbih-zakon-o-porezu-na-dohodak.json): to 10/08, čl. 10 st. 1 'brutoplaća' "
            "and čl. 49 'brutoiznosu', 'brutoiznosa', 'netoplaće u brutoplaću' (the consolidation prints 'bruto plaća', "
            "'bruto iznosu' …); to 9/10, čl. 24 st. 5 'alimentaciju' (consolidation 'alimetaciju') and čl. 15 st. 5 tač. 7 "
            "ending 'propisima,' (';'); to 44/11, the full stop that ends čl. 35 st. 8; to 7/13, čl. 2 st. 5 'u smislu ovog "
            "Zakona smatra' (no comma), čl. 24 st. 1, 2 and 6 'iz člana 2. st. (3) i (4)' (consolidation 'stav'), čl. 24 "
            "st. 7 'iz člana 2. stav (3) ovog Zakona, se' (the consolidation leaves out 'ovog Zakona,'), čl. 37 st. 1 and 2 "
            "'ovoga Zakona' ('ovog'), and čl. 5 tač. 9 'isplata osigurane sume ili druge naknade, štete': 7/13 čl. 3 puts "
            "the comma inside the quoted words in its Bosnian, Croatian and Serbian editions, so it is applied as written. "
            "Čl. 6 tač. 9 ends 'za statistiku,' as tač. 7 does (9/10 čl. 2 adds words ending 'statistiku.' after "
            "'takmičenjima' in both points; the consolidation keeps the comma of 10/08 at the end of tač. 7 and drops it in "
            "tač. 9). Čl. 16, 24, 29 and 48: paragraphs and points the PDF prints on one line are split as 10/08 prints them "
            "(čl. 16 and 29 have five paragraphs).",
            "Čl. 51b, which 9/10 čl. 8 inserted, was deleted by 44/11 čl. 3 ('Član 51b., briše se.'); the consolidation does "
            "not print it, and it is an entry '(brisano)' here, as the other FBiH texts in corpus/ print a deleted article.",
            "Readings kept from the consolidation: 44/11 čl. 2 quotes the words it replaces in čl. 35 st. 7 as 'u roku od 20 "
            "dana od dana isteka roka …' where the text reads 'u roku od 20 radnih dana …' (applied to the whole phrase: 'u "
            "roku od 90 dana od dana isteka roka za podnošenje porezne prijave'); 7/13 čl. 11 quotes 'nerezidenti Federacije "
            "BiH' where čl. 37 st. 2 reads 'nerezidenti Federacije'; 44/11 adds čl. 35 st. 8 without its number, printed "
            "'(8)' as the other paragraphs; 9/10 čl. 3 replaces čl. 10 st. 4 tač. 5 with text ending 'statistiku.' and no "
            "closing quotation mark, kept as 'statistiku,' before tač. 6. The formula of čl. 49 is on neither the "
            "Government's page nor the Tax Administration's copy of 10/08 (an image in the gazette, probably) and is the "
            "consolidation's, unchecked.",
            "The lettered sub-titles of chapter II ('A. Dohodak od nesamostalne djelatnosti' … 'E. Dohodak od "
            "nagradnih igara i igara na sreću') are division titles (split_articles with lettered_titles, MH-288). Čl. 49 "
            "prints a formula over four lines ('100' / 'neto plaća uposlenika x 95' / 'Bruto= ---…--- = 1.52555' / "
            "'100 – zbirna stopa doprinosa iz plaće'), kept as lines of its paragraph. Čl. 37 st. 6 is printed on "
            "the line of st. 5; put on its own line.",
            "Kept as published: čl. 51a '31. decembra.2008. godine', 'rigistrovane'; čl. 23 st. 1 'proizvodu/ ima' "
            "(as in 65/13).",
            "Constitutional Court of FBiH (MH-1480, read 2026-12-25): seven judgments of 18. 3. 2015 on requests "
            "of courts (U-21/14, U-22/14, U-23/14, U-25/14, U-26/14, U-27/14, U-28/14; Službene novine "
            "Bosansko-podrinjskog kantona Goražde 4/15) found čl. 10 st. 2 to 4, 48 and 49 in conformity and "
            "rejected the rest as decided by U-12/14 of 9. 12. 2014; no provision changed.",
            FBIH_CHECKED,
        ],
    },
    "fbih-profit": {
        "url": PUFBIH_CDN + "15-16_i_15-20-zakon-o-porezu-na-dobit-precisceni_07YP9wNd9.pdf",
        "page": PUFBIH_API,
        "amendment_urls": [PUFBIH_CDN + "15-16-zakon-o-porezu-na-dobit_1_TIDKtIiPQ.pdf",
                           PUFBIH_CDN + "15-20-izmjena-zakona-o-porezu-na-dobit_WppmLJCQR.pdf",
                           FBIH_REGISTER + "2016/zakoni/2h.html", FBIH_REGISTER + "2020/Zakoni/2.htm",
                           FBIH_PARLIAMENT + "Usvojeni%20materijali_2020/"
                           "Zakon%20o%20izmjenama%20i%20dopunama%20Zakona%20o%20porezu%20na%20dobit_bos.pdf",
                           "https://parlamentfbih.gov.ba/dom_naroda/bos/parlament/propisi/usvojeni_p_14_18/"
                           "Zakon%20o%20porezu%20na%20dobit_hr.pdf"],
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
            "Compared (MH-293) article by article with the Bosnian texts on the Government of FBiH's register of laws "
            "(scripts/corpus/fbih_register.py; the Government's copies of the texts as published): 15/16 "
            "(" + FBIH_REGISTER + "2016/zakoni/2h.html; the register labels it 'bosanski jezik', 2.html is the "
            "Croatian) for every provision 15/20 did not write, and 15/20 (" + FBIH_REGISTER + "2020/Zakoni/2.htm, "
            "linked from the 2020 register on /bs/zakoni) for čl. 16 st. 1 and 2, čl. 18 st. 4, čl. 19 and čl. 49, "
            "every amending instruction checked against the text it produces. Section and division titles, paragraph "
            "numbers and list items match 15/16 (čl. 19 and 49 as 15/20 renumbers them). Corrected (edits in "
            "scripts/corpus/amendments/fbih-zakon-o-porezu-na-dobit.json): to 15/16, čl. 3 st. 1 'inozemnom tržištu' "
            "(the consolidation 'inostranom'), čl. 41 st. 2 'pod uvjetom da' ('uslovom'), čl. 17 st. 2 'iz člana 9. "
            "stav (1)' (no full stop after 9), 'uime' in čl. 6 st. 6 and in čl. 38 st. 4 and 5 and čl. 48 st. 3 ('u "
            "ime'; 15/16 writes 'uime' throughout, also in the Croatian texts), čl. 26 st. 2 'porezno-pravnog' and čl. "
            "37 st. 1 'bruto-plaće' (the consolidation 'porezno - pravnog', 'bruto - plaće'); to 15/20 čl. 1, čl. 16 "
            "st. 1 'knjigovodstveno', 'računovodstvenim', 'propisima' (the consolidation keeps its PDF's line-end "
            "hyphens: 'knjigo-vodstveno', 'računo-vodstvenim', 'propisi-ma') and its second sentence ('Prihodi po "
            "osnovu umanjenja …') on its own line, as the register and the Parliament's adopted text print it; to 15/20 "
            "čl. 3, čl. 19 st. 7 'imovine iz stava (1) ovog člana, koji', with the comma the amending act prints.",
            "Readings of the Bosnian register page not followed, where the Tax Administration's copy of 15/16 and the "
            "Croatian texts (the register's 2.html and the Parliament's adopted text, usvojeni_p_14_18/'Zakon o porezu "
            "na dobit_hr.pdf') agree with the consolidation: čl. 2 st. 2 tač. a–c 'obveznik\"znači', 'lice\"znači' (no "
            "space after the quotation mark), čl. 17 st. 1 'člana 9. Stav (1)', čl. 22 st. 1 'tužbu iliprijedlog', čl. 38 "
            "st. 6 'brutoiznos', čl. 58 st. 2 tač. g 'čl. Od 44.': kept as 'obveznik\" znači', 'stav', 'ili prijedlog', "
            "'bruto iznos', 'od'. In 15/20 čl. 3 the register page reads 'imovine iz stave (1)'; the Tax Administration's "
            "copy and the Parliament's adopted text (Usvojeni materijali_2020) read 'stava', kept.",
            "Kept as published (also in the register's 15/16 page): čl. 19 st. 2 tač. e prints its rate '- 33,3%,' on "
            "the next line, joined.",
            FBIH_CHECKED,
            FBIH_PROFIT_COURT,
        ],
    },
    "fbih-contributions": {
        "url": PUFBIH + "2dcc6-zakon-o-doprinosima-precisceni-tekst-25.pdf",
        "page": PUFBIH_API,
        "amendment_urls": [FBIH_REGISTER + "1998/zakoni/45%20b%20zakon.htm", PUFBIH + "57298-zakon_o_doprinosima-35_98-bs.pdf",
                           PUFBIH + "14105-zakon-54-00-bs.pdf", PUFBIH + "b9abd-zakon-16_01-bs.pdf",
                           PUFBIH + "4cf81-37-01-bs.pdf", PUFBIH + "66852-1-02-bs.pdf", PUFBIH + "113b8-17-06-bs.pdf",
                           FBIH_REGISTER + "2001/zakoni/2%20bih.htm", FBIH_REGISTER + "2001/zakoni/16%20bos.htm",
                           FBIH_REGISTER + "2002/zakoni/o%20izmjenama%20i%20dopunama%20zakona%20o%20doprinosima_bos.htm",
                           FBIH_REGISTER + "2006/zakoni/12bos.htm", FBIH_REGISTER + "2008/zakoni/5bos.htm",
                           FBIH_REGISTER + "2015/zakoni/20.html", PUFBIH + "944b2-izmjena-zakona-o-doprinosima-91-15.pdf",
                           FBIH_REGISTER + "2016/zakoni/30.html", FBIH_REGISTER + "2018/zakoni/8.htm",
                           PUFBIH + "a85e0-zakon-o-izmjenama-zakona-o-doprionosima-99-19.pdf",
                           FBIH_REGISTER + "2021/Zakoni/4-4.htm",
                           "https://fbihvlada.gov.ba/bs/4-zakon-o-izmjeni-zakona-o-doprinosima-15658",
                           "https://fbihvlada.gov.ba/bs/19-zakon-o-izmjenama-i-dopunama-zakona-o-doprinosima"],
        "jurisdiction": "fbih",
        "slug": "zakon-o-doprinosima",
        "title": "Zakon o doprinosima",
        "gazette": ("Službene novine Federacije BiH 35/98, 54/00, 16/01, 37/01, 1/02, 17/06, 14/08, 91/15, 104/16, 34/18, "
                    "99/19, 4/21, 6/23, 33/25"),
        "consolidated": True,
        # list items of one paragraph the splitter would read as paragraphs: čl. 4 st. 1 tač. 1.1 and 1.2 (sub-items of
        # tač. 1) and čl. 10 tač. 4 ('4. Poseban doprinos …', opening with a capital as 14/08 prints it)
        "layout": {"line_paragraphs": True,
                   "list_item": re.compile(r"^(1\.[12]\. d|4\. Poseban doprinos za zdravstveno osiguranje)")},
        "translate": None,
        # sentences the PDF breaks across lines (the line starting so is joined to the next)
        "join": [
            "Status rezidenta ima i fizičko lice koje je kao šef",
            "11. svako pojedinačno primanje od članstva",
            "Za obveznika koji je u radnom odnosu sa poslodavcem",
            "Isplatioci plaća, drugih ličnih primanja i fizička lica iz člana 11.",
            "Poslodavac - isplatilac plaće i drugih ličnih primanja",
            "Doprinosi se uplaćuju po vrsti na propisane uplatne račune",
            "Federalni ministar finansija do 31. decembra tekuće godine",
        ],
        "replace": [
            ("Član 3. - briše se", "Član 3.\n(brisano)"),
            # 14/08 prints the headings 'Član 6.a', 'Član 10.a', 'Član 10.b' (the consolidation 'Član 6.a', 'Član10a.',
            # 'Član 10.b'); the splitter reads a letter after the number only without a dot between them
            ("Član 6.a", "Član 6a."),
            ("Član10a.", "Član 10a."),
            ("Član 10.b", "Član 10b."),
            ('1 Objavljen u "Službenim novinama Federacije BiH" 07.05.2025. godine – stupio na snagu 08.05.2025. godine '
             "a primjenjuje se od 01.07.2025. godine", ""),
            ("Predsjedavajući Doma naroda Parlamenta Federacije BiH Mariofil Ljubić, s. r.", ""),
            ("Predsjedavajući Predstavničkog doma Parlamenta Federacije BiH Enver Kreso, s. r.", ""),
        ],
        # list items and paragraphs the PDF prints on one line (14/08 prints each on its own line)
        "split": [("1.1. doprinosi za penzijsko i invalidsko osiguranje,", "1.2. dodatni doprinos"),
                  ("Federalni ministar finansija do 31. decembra tekuće godine", "Izuzetno, od odredbe stava 2.")],
        "edits": "fbih-zakon-o-doprinosima.json",
        "notes": FBIH_CONTRIBUTIONS_NOTES,
    },
    "fbih-admin": {
        "url": FBIH_REGISTER + "2002/zakoni/33_bos.htm",
        "page": FBIH_REGISTER + "2002/zakoni%20registar%202002.htm",
        "amendment_urls": [FBIH_REGISTER + "2004/zakoni/13bos.htm", FBIH_REGISTER + "2009/zakoni/37bos.htm",
                           FBIH_REGISTER + "2010/zakoni/26bos.html", FBIH_REGISTER + "2012/zakoni/11.html",
                           FBIH_REGISTER + "2013/zakoni/3.html", PUFBIH + "21231-izmjena-71-14.pdf",
                           PUFBIH + "6203c-izmjena-zakona-o-poreznoj-upravi-91-15.pdf",
                           PUFBIH + "020ba-zakon-o-izmjenama-i-dopunama-44-22-bs.pdf", FBIH_ADMIN_CONSOLIDATED,
                           PUFBIH + "6a36f-zakon_o_poreznoj_upravi_fbih__bs.pdf", PUFBIH + "1d633-40_10-bs.pdf"],
        "jurisdiction": "fbih",
        "slug": "zakon-o-poreznoj-upravi-federacije-bosne-i-hercegovine",
        "title": "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22",
        "consolidated": False,
        "reader": "fbih_register",
        "layout": {"line_paragraphs": True},
        "translate": None,
        # čl. 98 is broken over three lines ('br.' / '18/96 i 32/00) … ovog' / 'Zakona.')
        "join": ["Zakon o Poreznoj upravi Federacije BiH (''Službene"] * 2,
        "replace": [(line, "") for line in ["Predsjedavajući", "Doma naroda", "Parlamenta Federacije BiH",
                                            "prof. dr. Ivo Komšić, s.r.", "Predstavničkog doma", "Ismet Briga, s.r."]],
        # čl. 76: the page prints st. 1 and 2 on one line; 40/10 čl. 39 replaces st. 2 and 3 ('Porezni obveznik ulaže
        # žalbu …', 'Žalbu u prvom stupnju …') and renumbers st. 4 ('Žalba odlaže …') as st. 5
        "split": [("Na rješenje Porezne uprave kojim se utvrđuje dodatno", "Porezni obveznik ulaže žalbu")],
        "edits": "fbih-zakon-o-poreznoj-upravi-federacije-bosne-i-hercegovine.json",
        "notes": FBIH_ADMIN_NOTES + [FBIH_CHECKED, FBIH_ADMIN_COURT],
    },
    "fbih-revenues": {
        "url": FBIH_REGISTER + "2006/zakoni/19bos.htm",
        "page": FBIH_REGISTER + "2006/zakoni%20registar%202006.htm",
        "amendment_urls": [FBIH_REGISTER + "2008/zakoni/18bos.htm", FBIH_REGISTER + "2009/zakoni/13bos.htm",
                           FBIH_REGISTER + "2014/zakoni/11.html", FBIH_REGISTER + "2015/zakoni/25.html",
                           FBIH_NEW_REGISTER + "3-zakon-o-izmjeni-zakona-o-pripadnosti-javnih-prihoda-u-federaciji-bosne-i-"
                           "hercegovine", PUFBIH_API,
                           "https://pufbih.ba/v1/public/upload/zakoni/8afcc-zakon-o-pripadnosti-jp-u-bih-precisceni.pdf",
                           "https://pufbih.ba/v1/public/upload/zakoni/7c3fd-zakon-o-pripadnosti-javnih-prihoda-22-06.pdf"],
        "jurisdiction": "fbih",
        "slug": "zakon-o-pripadnosti-javnih-prihoda-u-federaciji-bosne-i-hercegovine",
        "title": "Zakon o pripadnosti javnih prihoda u Federaciji Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 22/06, 43/08, 22/09, 35/14, 94/15, 17/22",
        "consolidated": False,
        "reader": "fbih_register",
        # items printed "1. Parlament …" (capital) and "a. Općine …", and "17 robne rezerve." (no full stop), stay in
        # their paragraph
        "layout": {"line_paragraphs": True, "list_item": re.compile(r"^(\d{1,2}\.?\s+\S|[a-d]\.\s)")},
        "unwrap_keep": ["1. Pripadnost javnih prihoda Federaciji", "a. Općine", "b. Općine", "c. Općine", "d. Općine"],
        "titles": ["Definicija javnih prihoda", "Raspodjela javnih prihoda",
                   "Učešće kantona u raspodjeli prihoda sa jedinstvenog računa",
                   "Učešće kantona u ostalim javnim prihodima",
                   "Učešće jedinica lokalne samouprave u raspodjeli prihoda sa jedinstvenog računa",
                   "Učešće jedinica lokalne samouprave u ostalim javnim prihodima", "Finansiranje iz Budžeta Federacije",
                   "Izrada formula", "Raspodjela prihoda Kantona Sarajevo"],
        "translate": None,
        # čl. 15 tač. 15 is broken before a capital ('koje osniva' / 'Federacija,'), which unwrap() does not join
        "join": ["15. ustanove za izvršenje krivičnih i prekršajnih sankcija koje osniva"],
        "replace": [(line, "") for line in ["Predsjedavajući Predsjedavajući", "Doma naroda Predstavničkog doma",
                                            "Parlamenta Federacije BiH Parlamenta Federacije BiH",
                                            "Slavko Matić Muhamed Ibrahimović"]],
        "edits": "fbih-zakon-o-pripadnosti-javnih-prihoda-u-federaciji-bosne-i-hercegovine.json",
        "notes": FBIH_REVENUES_NOTES,
    },
    "fbih-registration": {
        "url": PUFBIH + "a6d4e-zakon_ojedinstvenom_sistemu_registracije_kontrole_i_naplate_doprinosa_bosanski_jezik.pdf",
        "page": PUFBIH_API,
        "amendment_urls": [PUFBIH + "7140f-zakon_o_izmjenama_i_dopunama_zakona_o_jedinstvenom_sistemu_registracije_kontrole_"
                           "i_naplate_doprinosa__bs.pdf", PUFBIH + "0293a-zakon-js-bs.pdf",
                           PUFBIH + "b353b-16-30-zakon-o-izmjeni-zakona-o-js.pdf",
                           PUFBIH + "c1518-zakon-o-izmjeni-js-96-21.pdf", FBIH_REGISTER + "2009/zakoni/28bos.htm",
                           FBIH_REGISTER + "2012/zakoni/32.html", FBIH_REGISTER + "2015/zakoni/18.html",
                           FBIH_REGISTER + "2016/zakoni/9.html",
                           PUFBIH + "490ad-zakon-o-js-registracije-kontrole-i-naplate-doprinosa-preciscen-96-21.pdf"],
        "jurisdiction": "fbih",
        "slug": "zakon-o-jedinstvenom-sistemu-registracije-kontrole-i-naplate-doprinosa",
        "title": "Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa",
        "gazette": "Službene novine Federacije BiH 42/09, 109/12, 86/15, 30/16, 96/21",
        "consolidated": False,
        # čl. 3: items '1. Jedinstveni sistem …' (capital) stay in their paragraph
        "layout": {"line_paragraphs": True, "list_item": re.compile(r"^\d{1,2}\.\s+\S")},
        "paragraphs_by_position": True,
        "translate": None,
        # lines broken before a capital or a number
        "join": ["1. Jedinstveni sistem registracije, kontrole i naplate doprinosa (u daljnjem tekstu:",
                 "7. Obveznik uplate doprinosa je svaki poslodavac",
                 "2) ne podnese prijavu o prestanku osiguranja ili je podnese"],
        "replace": [(line, "") for line in ["PREDSJEDAVAJUĆI", "DOMA NARODA", "PARLAMENTA FEDERACIJE BiH Stjepan Krešić",
                                            "PREDSTAVNIČKOG DOMA", "PARLAMENTA FEDERACIJE BiH", "Safet Softić"]],
        "edits": "fbih-zakon-o-jedinstvenom-sistemu-registracije-kontrole-i-naplate-doprinosa.json",
        "notes": FBIH_REGISTRATION_NOTES,
    },
    "fbih-gambling": {
        "url": FBIH_REGISTER + "2015/zakoni/5.html",
        "page": FBIH_REGISTER + "2015/zakoni%20registar%202015.htm",
        "amendment_urls": [PUFBIH + "61d96-zakon-o-igrama-nasrecu-60_15.pdf", PUFBIH_API,
                           PUFBIH + "09644-zakon-o-igrama-na-srecu-2015.pdf",
                           PUFBIH + "026e6-zakon-o-igrama-na-srecu-preciscen-ispravan-tekst.pdf"],
        "jurisdiction": "fbih",
        "slug": "zakon-o-igrama-na-srecu",
        "title": "Zakon o igrama na sreću",
        "gazette": "Službene novine Federacije BiH 48/15, 60/15",
        "consolidated": False,
        "reader": "fbih_register",
        # čl. 3: the formula line printed under item 19) ('(ULOG = UPLATA – …)') stays in its paragraph
        "layout": {"line_paragraphs": True, "list_item": re.compile(r"^\(ULOG = ")},
        # printed under the article heading without parentheses (one title over a group of articles: 'Srećka' over čl. 41)
        "titles": [
                   "Predmet zakona", "Značenje pojedinih pojmova", "Vrste igara na sreću", "Učesnik u igri na sreću",
                   "Naknade", "Raspodjela dijela prihoda po osnovu naknada od igara na sreću", "Priređivanje igara",
                   "Postupak izdavanja odobrenja", "Isplata dobitaka", "Zabavne igre", "Nagradne igre",
                   "Zabranjene aktivnosti", "Registracija i djelatnost", "Upravljanje", "Skupština", "Nadzorni odbor",
                   "Uprava", "Odbor za reviziju", "Statut", "Pravila klasičnih lutrijskih igara na sreću",
                   "Izvlačenje dobitaka", "Fond dobitaka", "Štampanje srećaka, listića", "Srećka",
                   "Loto, keno i druge varijante ove igre", "Sportska prognoza – Toto", "TV tombola – Bingo",
                   "Tombola - Bingo u zatvorenom prostoru", "Pravo priređivanja", "Vrsta i obim igara",
                   "Prostorni, tehnički i drugi uslovi za casino", "Pravila kasina i igara na sreću u kasinima",
                   "Preseljenje kasina na novu lokaciju", "Odobrenje za priređivanje igara na sreću u casinu",
                   "Osnivački kapital, novčana osiguranja i naknade", "Vrsta i obim kladioničkih igara",
                   "Primanje uplata za klađenje", "Prostorni i tehnički uslovi za kladionice",
                   "Pravila kladionice i pravila klađenja", "Odobrenje za priređivanje kladioničkih igara",
                   "Igre na sreću automatima i pravo priređivanja", "Sistem automata",
                   "Vrste igara na sreću u automat klubovima",
                   "Prostorni, tehnički i drugi uslovi za priređivanje igara na sreću na automatima",
                   "Pravila automat klubova", "Osnivački kapital", "Dostavljanje evidencija",
                   "Pravo priređivanja i zaprimanja uplata putem interneta",
                   "Odobrenje za priređivanje igara na sreću u automat klubovima",
                   "Odobrenje za priređivanje igara na sreću putem interneta",
                   "Prostorni, tehnički i drugi uslovi za priređivanje igara putem interneta",
                   "Sprečavanje pranja novca i finansiranja terorizma",
                   "Tajnost podataka o igračima i njihovim dobicima",
                   "Zabrana oglašavanja igara na sreću u štampanim i elektronskim medijima za mlade",
                   "Obaveza usklađivanja poslovanja", "Započeti postupci", "Provedbeni propisi",
                   "Prestanak primjene važećih propisa"],
        "title_counts": {"Naknade": 4, "Isplata dobitaka": 2, "Pravo priređivanja": 2},
        # the sub-section title under the part title IV is not part of it
        "unwrap_keep": ["1. Igre u kasinima"],
        "translate": None,
        # sentences the page breaks before a capital ('Federacije' / 'BiH", br. 23/99 …'; 'računarskim sistemom' /
        # 'Porezne uprave'), which unwrap() does not join
        "join": ["Na pitanja koja nisu obuhvaćena ovim zakonom, a koja se odnose na poslovanje Lutrije BiH",
                 "Ako se u kasinu priređuju igre na sreću na automatima, priređivač je dužan imati Centralni",
                 # čl. 17 st. 1 ('po 1,5% Crvenom križu,' / '"Caritasu", …'; st. 5 cites st. 3, the SMS paragraph),
                 # čl. 78 st. 1 ('(RNG Random' / 'Number Generator).'), čl. 128 st. 1 ('nalog' / 'Ministarstva.')
                 "ne naplaćuje posebno, da se nagrade isplaćuju u proizvodima ili uslugama",
                 "Priređivači iz člana 76. stav 1. tačka 2. ovog zakona na uplatnom mjestu na osnovu odobrenja",
                 "Inspektori su dužni pored redovnih inspekcijskih kontrola"],
        "replace": [(line, "") for line in ["Predsjedavajuća", "Predsjedavajući", "Doma naroda", "Predstavničkog doma",
                                            "Parlamenta Federacije BiH", "Lidija Bradara", "Edin Mušić"]] + [
            # čl. 52 st. 3: the page drops the sentence's last words at a line break; the Tax Administration's copy of
            # 48/15 prints them, as čl. 6 st. 3 does
            (GAMBLING_52_4, GAMBLING_52_4 + " mjesecu za prethodni mjesec.")],
        # titles the page prints on one line with the article's first sentence (the Tax Administration's copy of 48/15
        # prints them on their own line)
        "split": [("Odobrenje za priređivanje igara na sreću u automat klubovima", "Igre na sreću na automatima"),
                  ("Odobrenje za priređivanje igara na sreću putem interneta", "Igre na sreću klađenja putem interneta")],
        "edits": "fbih-zakon-o-igrama-na-srecu.json",
        "notes": FBIH_GAMBLING_NOTES,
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


def split_lines(lines: list[str], splits: list[tuple[str, str]]) -> tuple[list[str], list[str]]:
    """(START, AT): the one line that starts with START and holds AT is split before AT."""
    done = []
    for start, at in splits:
        hits = [i for i, line in enumerate(lines) if line.startswith(start) and at in line[len(start):]]
        if len(hits) != 1:
            raise SystemExit(f"split: {len(hits)} lines start with {start!r} and hold {at!r}, expected 1")
        i = hits[0]
        k = lines[i].index(at, len(start))
        done.append(f"{lines[i][max(0, k - 25):k].strip()!r} / {at!r}")
        lines[i:i + 1] = [lines[i][:k].rstrip(), lines[i][k:]]
    return lines, done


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
    if act.get("reader") == "fbih_register":   # the Government of FBiH's old register pages (windows-1250 HTML)
        lines = fbih_register.text_lines(raw)
    elif act.get("reader") == "yu_overprint":   # a typeset copy in the YU font with overprinted bold (MH-1512)
        lines = yu_font.overprinted_lines(raw)
    else:
        lines = lines_of(raw, name, content_type)
    lines, notes = prepare(lines, translate=act.get("translate"), replace=act["replace"], join=act["join"])
    if act.get("reader") == "fbih_register":
        lines, joins = fbih_register.unwrap(lines, keep=tuple(act.get("unwrap_keep", ())))
        if joins:
            notes.append(f"Lines the page breaks inside a sentence joined ({len(joins)}×): " + "; ".join(joins) + ".")
    lines, splits = split_lines(lines, act.get("split", []))
    if splits:
        notes.append("Lines that print two paragraphs or list items as one, split: " + "; ".join(splits) + ".")
    notes = act["notes"] + notes
    lines, split = split_titles(lines)
    if split:
        notes.append("Article titles printed on one line with the first sentence, put on their own line: "
                     + "; ".join(split) + ".")
    articles = split_articles(lines, **act["layout"])
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{key}: irregular article sequence: {problems}")
    moved = []
    for title in act.get("titles", []):   # an article title printed without parentheses on the line under the heading
        hits = [a for a in articles if not a.get("heading") and len(a["paragraphs"]) > 1 and a["paragraphs"][0] == title]
        expected = act.get("title_counts", {}).get(title, 1)   # a title several articles share ('Naknade', MH-703)
        if len(hits) != expected:
            raise SystemExit(f"{key}: title {title!r} opens {len(hits)} articles, expected {expected}")
        for hit in hits:
            hit["heading"] = hit["paragraphs"].pop(0)
            moved.append(f"{hit['article']} {title!r}")
    if moved:
        notes.append("Article titles printed on their own line under the heading, without parentheses, kept as the "
                     "article's title: " + "; ".join(moved) + ".")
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
    if act.get("paragraphs_by_position"):   # corpus/README.md
        meta["paragraphs_by_position"] = True
    if (folder / "meta.json").exists():   # keep what later stages added (MH-63, MH-259)
        old = json.loads((folder / "meta.json").read_text(encoding="utf8"))
        for k in ("norms_partial", "published", "validity", "consolidation"):   # consolidation: MH-673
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
