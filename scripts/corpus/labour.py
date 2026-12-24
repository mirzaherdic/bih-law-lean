#!/usr/bin/env python3
"""Ingests the labour laws (roadmap phase 4, labour sweep, MH-67, MH-256) of the state, FBiH, Brčko District and RS.

  python3 scripts/corpus/labour.py [--offline] [--only state|fbih|brcko|rs] [--compare]

  state  Zakon o radu u institucijama Bosne i Hercegovine: the Parliamentary Assembly's unofficial consolidated
         text (juni 2025.; 26/04 … 88/23), PDF from parlament.ba.
  brcko  Zakon o radu Brčko distrikta Bosne i Hercegovine: the official consolidated text established by the
         Assembly's Legislative Commission (Službeni glasnik Brčko distrikta BiH 12/25; 34/19, 2/21, 6/21, 15/22),
         PDF from the Assembly's register.

  fbih   Zakon o radu (FBiH): no official consolidated text; the 26/16 text as adopted (Parliament of FBiH) with
         89/18, 44/22 and 39/24 applied by amend.py from scripts/corpus/amendments/fbih-zakon-o-radu.json.

  rs     Zakon o radu (RS, MH-256): no official consolidated text; the National Assembly's adopted text of 1/16,
         checked word by word against the gazette page and corrected to its wording, with 66/18, 119/21, 112/23,
         39/24, 59/26 and the Constitutional Court's decisions 91/21 (U-66/20) and 28/26 (U-53/25) applied by amend.py
         from scripts/corpus/amendments/rs-zakon-o-radu.json. Built by rs_education.build (the RS recipe for laws in the
         Assembly's DOCX), whose checks it shares; --compare prints every word difference from the gazette page.

fetch_act.py's splitter is used in-process (split_articles), after these corrections of the extracted lines,
each written to meta.json notes:
  - a line starting with a lower-case letter that is not a list item ("dvanaest mjeseci neprekidno.") continues
    the line above (the PDF breaks the paragraph there);
  - an article title printed on one line with the article's first sentence ("(Definicije) Pojedini izrazi …",
    Brčko) goes on its own line;
  - state: "Član 71." is drawn after the first lines of its own text and is moved back above them;
  - state: headings printed "Član 53.a" (articles inserted by 60/10 and 32/13) are read as čl. 53a; a heading
    run into the line above or below is split off; the numbered section titles ("1. Zaključivanje ugovora o
    radu") and lettered sub-titles ("a) Sadržaj ugovora o radu") are taken out of the text and recorded as each
    article's "section", because the act numbers its paragraphs "1.", "2." too and the splitter cannot tell them
    apart.

These corrections concern the PDFs (state, fbih, brcko); the RS act's are in RS (line_fixes, RS_GAZETTE_1_16).

--offline re-splits the originals already downloaded to corpus/<jurisdiction>/<slug>/raw/.
"""
import argparse
import contextlib
import datetime as dt
import io
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import amend  # noqa: E402
import pdf_text  # noqa: E402
import rs_education  # noqa: E402
from fetch_act import ARTICLE, ROOT, check_sequence, count_articles, download, split_articles  # noqa: E402

LOWER_CONTINUATION = re.compile(r"^[a-zčćžšđ]")
LIST_ITEM = re.compile(r"^[a-zčćžšđ]{1,2}[).]\s?")
# "(Definicije) Pojedini izrazi …": an article title in parentheses followed by text on the same line.
TITLE_AND_TEXT = re.compile(r"^(\([^()]{2,120}\))\s+(\S.*)$")
# State: "Član 53.a", "Član 86.b Ne smatra se …", "c) Zabrana diskriminacije Član 86.a".
STATE_HEADING = re.compile(r"^(?P<before>.*?)\s*Član (?P<n>\d+)\.(?P<x>[a-z]?)(?:\s+(?P<after>\S.*))?$")
SECTION = re.compile(r"^(\d{1,2})\.\s+([A-ZČĆŽŠĐ][^.;:!?]*)$")
SUBTITLE = re.compile(r"^([a-z])\)\s*([A-ZČĆŽŠĐ][^.;:!?]*)$")
# Article headings kept on their own lines by pdf_text (also "Član 53.a").
PROTECT = re.compile(ARTICLE.pattern + r"|^Član \d+\.[a-z]$")
# State: headings the PDF draws below lines of their own article: (heading, the line it belongs above).
STATE_MOVES = [("Član 71.", "1. Radni odnos prestaje:")]
DIVISION = re.compile(r"^[IVX]+ - [A-ZČĆŽŠĐ ,]+$")

ACTS = {
    "state": {
        "url": "https://www.parlament.ba/law/DownloadDocument?lawDocumentId=be39add2-d591-4d43-807d-333b8e2eb5a0&langTag=bs",
        "page": "https://www.parlament.ba/law/LawDetails?lawId=1229",
        "jurisdiction": "state",
        "slug": "zakon-o-radu-u-institucijama-bosne-i-hercegovine",
        "title": "Zakon o radu u institucijama Bosne i Hercegovine",
        "gazette": "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23",
        "start": "I - OSNOVNE ODREDBE",
        "numbered_paragraphs": True,
        "consolidated": True,
        "edits": "state-zakon-o-radu-u-institucijama-bosne-i-hercegovine.json",   # articles the PDF prints struck through (MH-952)
        "amendment_urls": ["https://www.sluzbenilist.ba/page/akt/CS2tnHcaBzU="],
        "corrections": [("penzionoinvalidskog", "penziono-invalidskog")],
        # Čl. 46 st. 3 printed on the line of st. 2's last words, with no space ('sposobnosti.3. Ako'; MH-277).
        "line_breaks": [("reintegraciju njegove radne sposobnosti.", "3. Ako poslodavac nema mogućnosti")],
        "notes": [
            "Text: Parliamentary Assembly of BiH, 'Zakon o radu u institucijama Bosne i Hercegovine - Neslužbeni "
            "prečišćeni tekst (juni 2025.)' (parlament.ba lawId=1229). Its first footnote lists the acts it includes: "
            "26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22 and 88/23, each marked in the PDF by its own type style "
            "(bold, italic, underlined …), and says the text is for internal use and cannot be relied on in official "
            "use. The type styles are not kept. The two latest amendments were checked against their act pages on "
            "sluzbenilist.ba (59/22: čl. 43 st. 1; 88/23: čl. 38; same words, the consolidation numbers the "
            "paragraphs '1.' where 59/22 prints '(1)'); the earlier amending acts were not compared.",
            "The final articles of the amending laws, quoted after the last article ('*', '“Službeni glasnik BiH“ "
            "broj 7/05', 'Član 2. Ovaj zakon stupa na snagu …'), are cut (fetch_act.split_articles).",
            "Paragraphs are numbered '1.', '2.' (cited 'stav 2. ovog člana'). The PDF's footnote 2 says the amending "
            "act gave no number to the paragraph after čl. 16 st. 4 ('Izuzetno od odredbi stava 4. …'; 'nedostaje broj "
            "5. kao oznaka stava'): it is kept unnumbered as the fifth entry of čl. 16's paragraphs. Čl. 19 and čl. 29 "
            "print their first paragraph without '1.' and the second as '2.', kept as published. Footnote 3 says the "
            "section numbering error (two sections '6.', none '5.'; section '12.' has only sub-titles 'd)' to 'f)') is "
            "in the gazette's Bosnian edition of 26/04; kept as published.",
            "Kept as published (no space in the source PDF): 'održavnoj' (čl. 1 st. 2 b), 'inaknade' (čl. 98), "
            "'ouvođenju' (čl. 102 st. 1 h), 'zkona' (čl. 105 st. 2), 'doktraju' (čl. 16 st. 3), possibly others; čl. 102 st. 1 runs items 's)' and 'š)' on one line.",
            "Sections ('1. Zaključivanje ugovora o radu', 'a) Sadržaj ugovora o radu') are given as 'section', with "
            "the lettered sub-title after ' / '; chapter titles ('III - PRAVA, OBAVEZE I ODGOVORNOSTI ZAPOSLENIKA') as "
            "'part'.",
            "Amendments: the act lists of Službeni glasnik BiH 2022-2026 (gazette_toc.py, 2026-12-14) show 59/22 and "
            "88/23 and no later amending act (issues listing no act and not checked: 2/22, 7/22, 9/22, 20/22, 32/22, "
            "34/22, 36/22, 48/22, 52/22, 58/22, 61/22, 63/22, 88/22, 33/23, 67/23, 69/23, 73/23, 89/23, 1/24, 30/24, "
            "45/24, 76/24, 19/25, 27/25, 55/25, 61/25, 80/25, 1/26, 5/26). The "
            "Zakon o plaćama i naknadama u institucijama BiH, the Zakon o državnoj službi u institucijama BiH and the "
            "entity laws on health and pension insurance (čl. 104) govern related matters and are not ingested.",
            "Deleted text taken out (MH-952): the Assembly's PDF prints words that amending laws deleted with a "
            "line drawn over them, and the first extraction read them as law. They were found with "
            "scripts/corpus/struck_text.py and each deletion was read in the amending law: 60/10 (its act page). "
            "The PDF also strikes the sub-titles 'b) Otkaz ugovora o radu' and 'c) Forma i trajanje otkaznog "
            "roka'; 60/10 deletes the articles only, so the titles stay.",
        ],
    },
    "fbih": {
        "url": "https://parlamentfbih.gov.ba/dom_naroda/bos/parlament/propisi/usvojeni_p_14_18/Zakon%20o%20radu_bos.pdf",
        "page": "https://parlamentfbih.gov.ba/dom_naroda/bos/parlament/propisi/usvojeni_p_14_18/",
        "amendment_urls": [
            "https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2018/Zakon%20o%20izmjenama%20i%20dopunama%20Zakona%20o%20radu_bos.pdf",
            "https://fbihvlada.gov.ba/bs/25-zakon-o-izmjenama-zakona-o-radu",
            "https://fbihvlada.gov.ba/bs/zakon-o-dopunama-zakona-o-radu",
            "https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2024/B%20-%20Zakon_rad%20-objava.pdf",
            "https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2021/Zakon%20o%20mirnom%20rjesavanju%20radnih%20sporova%20bos.pdf",
            "https://fuzip.gov.ba/wp-content/uploads/2022/10/Zakon_o_reprezentativnosti_sindikata_i_udruzenja_poslodavaca_sl_novine_fbih_br_103_21-2.pdf",
        ],
        "jurisdiction": "fbih",
        "slug": "zakon-o-radu",
        "title": "Zakon o radu",
        "gazette": "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24",
        "start": "I - OSNOVNE ODREDBE",
        "end": "PREDSJEDAVAJUĆA",
        "numbered_paragraphs": False,
        "title_above": True,
        "edits": "fbih-zakon-o-radu.json",
        "notes": [
            "Not an official consolidated text (none is published by the Parliament or the Government of FBiH). Base "
            "text: the law as adopted by the Parliament of FBiH, published on the House of Peoples' site (term "
            "2014-2018, 'Zakon o radu_bos.pdf'), Službene novine Federacije BiH 26/16; the gazette page needs a "
            "subscription and was not read, so the gazette's wording is not checked. The signatures after čl. 184 "
            "are left out; article titles are printed above 'Član N.' (split with title_above).",
            "Applied by amend.py: 89/18 (Zakon o izmjenama i dopunama Zakona o radu; text as adopted, Parliament of "
            "FBiH, 'Usvojeni materijali_2018'; gazette page not read), 44/22 (Zakon o izmjenama Zakona o radu, text "
            "from the Government of FBiH's law register, in force the day after publication) and 39/24 (Zakon o "
            "dopunama Zakona o radu, Government register and the Parliament's 'B - Zakon_rad -objava.pdf'; in force "
            "the eighth day after publication).",
            "89/18 čl. 9 (čl. 114 st. 1 'može' → 'dužan je'; st. 3 exception for 'otkaza ugovora o radu') ceased "
            "to have effect by decision U-16/18 of the Constitutional Court of FBiH of 26. 2. 2020 (Službene "
            "novine Federacije BiH 23/20; read 2026-12-24 on the Court's page in the Internet Archive's copy, "
            "pid=683, MH-1152; the same judgment found čl. 124 in conformity with the Constitution; U-48/19 of "
            "21. 4. 2020, pid=686, says that 89/18 čl. 9 is not applied in pending court cases either). 44/22 "
            "puts back the 26/16 wording. Both 89/18 čl. 9 and 44/22 čl. 1 are applied, so čl. 114 reads as in "
            "26/16; either reading gives the same text.",
            "Provisions that no longer apply but whose text stands (not textual amendments, so the text is kept): "
            "čl. 150-155 (peaceful settlement of collective labour disputes) cease to apply from the entry into force "
            "of the Zakon o mirnom rješavanju radnih sporova (Službene novine Federacije BiH 49/21, čl. 32; text as "
            "adopted, Parliament of FBiH), and čl. 122-136 (representativeness of trade unions and employers' "
            "associations) from the entry into force of the Zakon o reprezentativnosti sindikata i udruženja "
            "poslodavaca (103/21, čl. 34; copy published by the Federal Administration for Inspection "
            "Affairs, fuzip.gov.ba). Proceedings begun under them are finished under them. Čl. 175 of this law "
            "announced both. Do not read these articles as norms in force.",
            "Legal-reading choices in applying 89/18: čl. 1 adds its words after 'pravo' at the end of čl. 19 st. 3, "
            "so the full stop moves to the end ('najpovoljnije pravo osim ako to ovim zakonom nije izričito "
            "zabranjeno.'); čl. 4 deletes from čl. 42 st. 4 'Bosne i Hercegovine (u daljnjem tekstu: Federacije)', "
            "which the adopted 26/16 text prints 'Bosne i Hercegovine (u daljem tekstu: Federacija)' (čl. 20a st. 2 "
            "of 89/18 now defines 'Federacija'); čl. 10 inserts 'Vlada Federacije' after 'zaključuju' in čl. 138 st. 1 "
            "without a comma, as written; čl. 12 replaces the title and text of čl. 168; čl. 13 inserts item 53 in "
            "čl. 171 st. 1 and renumbers 53-71 as 54-72; čl. 14 deletes čl. 172 (kept as '(brisano)'). 89/18 and "
            "39/24 give the new articles 20a, 138a and 166a no title. '(1)Radnik' (no space after the paragraph "
            "number) and similar spacing are as published in the base text.",
            "Which adoption the base PDF records is not certain: the law was first proclaimed in Službene novine "
            "Federacije BiH 62/15, annulled by the Constitutional Court of FBiH for the House of Peoples' procedure "
            "(reported by secondary sources; decision not read), and adopted again as 26/16, which every later act "
            "cites. Every passage 89/18 amends is in the base text word for word, and a word-by-word comparison with "
            "an unofficial consolidated text of 26/16 with 89/18 posted by a public school (osprvail.edu.ba, not a "
            "source of text) finds only article titles, its own slips and three readings: čl. 42 st. 2 and 3 'izmedu' "
            "(base) / 'između'; čl. 171 st. 1 item 37 'ljekarski pregleda' (base) / 'pregled'; čl. 175 printed as "
            "two unnumbered lines (base) / '(1)', '(2)'. The base text is kept as published.",
            "The 89/18 PDF prints 'Ekonomsko-' at a line end in čl. 7; the edit keeps the hyphen ('Ekonomsko-socijalnim', "
            "as in its next paragraph).",
            "Čl. 98 item 'c. obraćanje radnika zbog opravdane sumnje na korupciju …' ends without a full stop in the "
            "base text (kept as published); it is the last item of čl. 98, not part of the title of čl. 99 printed "
            "below it (fetch_act.titles_above stops at a list item, MH-277).",
            "Amendments: the act lists of Službene novine Federacije BiH 2015-2026 (gazette_toc.py, 2026-12-14; "
            "issues 90/18, 59/19, 61/19, 4/22, 5/22 list no act and were not checked) show the proclamations of 62/15, "
            "26/16, 89/18 (9. 11. 2018), 44/22 (8. 6. 2022) and 39/24 (29. 5. 2024) and nothing later; the "
            "Government's law registers 2019-2026 list 44/22 and 39/24 and no later act on this law. A new Zakon o radu was in preparation "
            "(Government pre-draft, September 2025) and is not adopted as far as these lists show.",
        ],
    },
    "brcko": {
        "url": "https://skupstinabd.ba/3-zakon/ba/Zakon%20o%20radu%20Brc--ko%20Distrikta%20BiH/03B12-25%20Zakon%20o%20radu%20Brc--ko%20distrikta%20Bosne%20i%20Hercegovine%20-%20prec--is--c-eni%20tekst.pdf",
        "page": "https://skupstinabd.ba/index.php/ba/zakon.html?lang=ba&id=/Zakon%20o%20radu%20Brc--ko%20Distrikta%20BiH",
        "jurisdiction": "brcko",
        "slug": "zakon-o-radu-brcko-distrikta-bosne-i-hercegovine",
        "title": "Zakon o radu Brčko distrikta Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 12/25 (prečišćeni tekst: 34/19, 2/21, 6/21, 15/22)",
        "start": "DIO PRVI – OSNOVNE ODREDBE",
        "numbered_paragraphs": False,
        "notes": [
            "Text: official consolidated text ('prečišćeni tekst') established by the Legislative Commission of the "
            "Assembly of Brčko District on 25. 3. 2025 (broj 01.3-02-465/25) under the Assembly's authorisation "
            "(Službeni glasnik Brčko distrikta BiH 35/17), from the Zakon o radu Brčko distrikta BiH (34/19) and its "
            "amendments 2/21, 6/21 and 15/22; published as Službeni glasnik Brčko distrikta BiH 12/25 (file '03B12-25' "
            "in the Assembly's register). The Commission's enacting statement above the title is left out.",
            "The Assembly's register lists the original (34/19), the three amending acts and the consolidated text, "
            "nothing after 12/25 (checked 2026-12-14). Čl. 181 states the entry into force of the law (1. 1. 2020) "
            "and of its amendments (6. 3. 2021, 13. 5. 2021, 4. 6. 2022).",
            "Čl. 165 st. 3 ends without its last words ('… način vođenja registra izdatih radnih knjižica, oblik i "
            "način izrade', then 'Član 166'): so printed in the consolidated text and in the Assembly's text of the "
            "law as adopted (register file '007B34-19 Zakon o radu.pdf'); none of 2/21, 6/21 and 15/22 amends čl. 165. "
            "Kept as published, nothing supplied (MH-277). The gazette pages of 34/19 and 12/25 themselves were not "
            "read (bdcentral.net, which publishes the gazette, did not answer; no archived copy).",
        ],
    },
}


# RS: no official consolidated text; built by rs_education.build (the Assembly's adopted text checked word by word
# against the gazette page, amending laws applied by amend.py from scripts/corpus/amendments/rs-zakon-o-radu.json,
# every inserted text looked up in the amending law's adopted text and gazette page where one was found).
RS_ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/"
# The Ministry of Labour and Veterans' and Disabled Persons' Protection (mpb) posted the gazette pages of the law and
# of its amending laws; vladars.net is unreachable, so they are read from the Wayback Machine.
RS_MPB = "https://web.archive.org/web/{}id_/https://www.vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mpb/PAO/Documents/"
MASTHEAD = ("СЛУЖБЕНИ ГЛАСНИК\nРЕПУБЛИКЕ СРПСКЕ Језик", "Hypo-Alpe-Adria Bank")
# (article, paragraph, adopted text, gazette text): the Assembly's adopted text of 1/16 differs from the gazette page in
# these words (typing slips, ekavian forms, "ovlašteno"/"ovlašćeno", numbers in figures); the text follows the gazette.
RS_GAZETTE_1_16 = [
    ("čl. 2", 1, "nije dukčije određeno", "nije drugačije određeno"),
    ("čl. 3", 5, "o Pravilnku zatraži", "o pravilniku zatraži"),
    ("čl. 3", 6, "nadležni organi poslodavca", "nadležni organ poslodavca"),
    ("čl. 5", 2, "fizičko lica kod", "fizičko lice kod"),
    ("čl. 6", 1, "1) Sindikatom, u", "1) Sindikat, u"),
    ("čl. 7", 2, "o sitematizaciji je", "o sistematizaciji je"),
    ("čl. 16", 1, "radniku obezbjedi obavljanje", "radniku obezbijedi obavljanje"),
    ("čl. 22", 1, "usavršavanj,", "usavršavanje,"),
    ("čl. 22", 2, "i ništavne.", "i ništave."),
    ("čl. 27", 3, "člana koja se", "člana koje se"),
    ("čl. 27", 3, "se nalaze evidenciji", "se nalazi na evidenciji"),
    ("čl. 32", 1, "lice ovlašteno za", "lice ovlašćeno za"),
    ("čl. 32", 1, "za zatupanje i", "za zastupanje i"),
    ("čl. 32", 2, "lice koga ovlasti", "lice koje ovlasti"),
    ("čl. 32", 2, "lice ovlašteno za", "lice ovlašćeno za"),
    ("čl. 33", 1, "neodređeno vrijema, a", "neodređeno vrijeme, a"),
    ("čl. 37", 5, "rada se vrši", "rada vrši"),
    ("čl. 61", 3, "ugovorom se može utvrditi", "ugovorom može se utvrditi"),
    ("čl. 67", 5, "U eviedenciji iz", "U evidenciji iz"),
    ("čl. 80", 2, "drugim osnovama u", "drugim osnovima u"),
    ("čl. 84", 3, "dio godišljeg odmora", "dio godišnjeg odmora"),
    ("čl. 109", 1, "bolest, doškolovanje, specijalizacija", "bolest, doškolovavanje, specijalizacija"),
    ("čl. 116", 1, "za kojega nakon", "za kojeg nakon"),
    ("čl. 116", 1, "oporavka, ovlašteni doktor", "oporavka, ovlašćeni doktor"),
    ("čl. 116", 3, "ponuđeni ugovora o", "ponuđeni ugovor o"),
    ("čl. 116", 6, "otkazi ugovora o", "otkazi ugovor o"),
    ("čl. 117", 2, "1. ovoga člana", "1. ovog člana"),
    ("čl. 117", 4, "bolešću, poslodavc ne", "bolešću poslodavac ne"),
    ("čl. 117", 4, "otkazi ugovora o", "otkazi ugovor o"),
    ("čl. 118", 1, "može obezbjediti odgovarajuće", "može obezbijediti odgovarajuće"),
    ("čl. 118", 1, "ovog Zakonom, bez", "ovog zakona, bez"),
    ("čl. 123", 2, "nije drukčije uređeno", "nije drugačije uređeno"),
    ("čl. 126", 2, "se isplaćuje samo", "se isplaćuju samo"),
    ("čl. 131", 1, "propusta poslodaca da", "propusta poslodavca da"),
    ("čl. 136", 2, "radnika provodi se", "radnika sprovodi se"),
    ("čl. 138", 2, "1. tačka 1", "1. t. 1"),
    ("čl. 139", 1, "po poslodvaca i", "po poslodavaca i"),
    ("čl. 143", 2, "može zahtjevati naknadu", "može zahtijevati naknadu"),
    ("čl. 151", 1, "isteku udaljenje iz", "isteku udaljenja iz"),
    ("čl. 153", 1, "smislu člana 149", "smislu čl. 149"),
    ("čl. 157", 1, "je donešen opšti", "je donesen opšti"),
    ("čl. 158", 3, "neposredno obavješteni o", "neposredno obaviješteni o"),
    ("čl. 161", 1, "za rešavanje socijalno", "za rješavanje socijalno"),
    ("čl. 165", 1, "ih obavjesti o", "ih obavijesti o"),
    ("čl. 170", 1, "višak obezbjedio ostvarivanje", "višak obezbijedio ostvarivanje"),
    ("čl. 170", 2, "obavljanje zahtjeva ista", "obavljanje zahtijeva ista"),
    ("čl. 171", 4, "od 6 mjeseci", "od šest mjeseci"),
    ("čl. 172", 2, "drugo mesto rada", "drugo mjesto rada"),
    ("čl. 172", 2, "od mesta u", "od mjesta u"),
    ("čl. 172", 2, "i obezbjeđena naknada", "i obezbijeđena naknada"),
    ("čl. 176", 1, "poslodvca:", "poslodavca:"),
    ("čl. 176", 1, "mjeru bezbijednosti, vaspitnu", "mjeru bezbjednosti, vaspitnu"),
    ("čl. 179", 1, "krivično delo na", "krivično djelo na"),
    ("čl. 179", 1, "a poslodava ne", "a poslodavac ne"),
    ("čl. 179", 1, "od 5 dana", "od pet dana"),
    ("čl. 179", 3, "privremene sprečenosti za", "privremene spriječenosti za"),
    ("čl. 179", 3, "krivičnog dela učinjenog", "krivičnog djela učinjenog"),
    ("čl. 180", 3, "uredno obavještenog radnika", "uredno obaviještenog radnika"),
    ("čl. 183", 1, "privremena sprečenost za", "privremena spriječenost za"),
    ("čl. 188", 1, "2), stav", "2) i stav"),
    ("čl. 190", 2, "zaključivanja uovora o", "zaključivanja ugovora o"),
    ("čl. 191", 2, "od 8 dana", "od osam dana"),
    ("čl. 191", 2, "je saglasn sa", "je saglasan sa"),
    ("čl. 191", 4, "predsjednik reprezetnativnog sindikata", "predsjednik reprezentativnog sindikata"),
    ("čl. 194", 4, "radniku obezbjedi neki", "radniku obezbijedi neki"),
    ("čl. 195", 2, "odbiti zahtev radnika", "odbiti zahtjev radnika"),
    ("čl. 195", 3, "iz stava 1", "iz st. 1"),
    ("čl. 196", 1, "koji naveden", "koji je naveden"),
    ("čl. 200", 1, "mu obezbjedi ostvarivanje", "mu obezbijedi ostvarivanje"),
    ("čl. 201", 3, "od 3 mjeseca", "od tri mjeseca"),
    ("čl. 206", 4, "da obezbjedi novčanu", "da obezbijedi novčanu"),
    ("čl. 206", 6, "iz stava 1", "iz st. 1"),
    ("čl. 214", 1, "sindikalnih aktivnsoti.", "sindikalnih aktivnosti."),
    ("čl. 215", 4, "Predstavnicima sindikta dozvoljeno", "Predstavnicima sindikata dozvoljeno"),
    ("čl. 218", 1, "217. stava 1", "217. stav 1"),
    ("čl. 224", 2, "poslodavaca oragnizovanih na", "poslodavaca organizovanih na"),
    ("čl. 228", 2, "na zahtev Odbora", "na zahtjev Odbora"),
    ("čl. 228", 3, "nisu podneti dokazi", "nisu podnijeti dokazi"),
    ("čl. 228", 5, "na sednici prisutno", "na sjednici prisutno"),
    ("čl. 228", 5, "najmanje dve trećine", "najmanje dvije trećine"),
    ("čl. 234", 5, "iz stav 1", "iz stava 1"),
    ("čl. 241", 1, "udruženja poslodvaca mogu", "udruženja poslodavaca mogu"),
    ("čl. 245", 2, "udruženja poslodvaca, učesnika", "udruženja poslodavaca, učesnika"),
    ("čl. 245", 3, "udruženja poslodvaca učesnika", "udruženja poslodavaca učesnika"),
    ("čl. 246", 3, "na zahtev jednog", "na zahtjev jednog"),
    ("čl. 246", 4, "Ukoliko Ekonkomsko-socijalni", "Ukoliko Ekonomsko-socijalni"),
    ("čl. 247", 1, "u djelu koji", "u dijelu koji"),
    ("čl. 247", 1, "ne primenjuje na", "ne primjenjuje na"),
    ("čl. 247", 2, "da primjene kolektivni", "da primijene kolektivni"),
    ("čl. 247", 3, "od primene kolektivnog", "od primjene kolektivnog"),
    ("čl. 248", 1, "od primene kolektivnog", "od primjene kolektivnog"),
    ("čl. 251", 1, "kod poslodavavca bez", "kod poslodavca, bez"),
    ("čl. 253", 1, "252. člana ovog", "252. ovog"),
    ("čl. 256", 2, "poslodavca utrđuje se", "poslodavca utvrđuje se"),
    ("čl. 264", 1, "smislu član 110", "smislu člana 110"),
    ("čl. 264", 1, "i član 111", "i člana 111"),
    ("čl. 264", 2, "iz st. 1", "iz stava 1"),
    # punctuation, not words: 66/18 čl. 4 replaces the full stop that ends t. 30) ("tačka se zamjenjuje tačkom sa zapetom")
    ("čl. 264", 1, "savjeta radnika (član 208. ovog zakona);", "savjeta radnika (član 208. ovog zakona)."),
    ("čl. 265", 1, "ne obezbjedi pravo", "ne obezbijedi pravo"),
    ("čl. 266", 2, "za za prekršaj", "za prekršaj"),
    ("čl. 268", 1, "iz člana 35", "iz čl. 35"),
    ("čl. 269", 2, "zaključivanja koleketivnih ugovora", "zaključivanja kolektivnih ugovora"),
]
NOTES_RS = [
    "Not an official consolidated text: none exists on an official site (the National Assembly's 'Zakon o radu - "
    "Prečišćen tekst', Službeni glasnik Republike Srpske 55/07, is the earlier law, which čl. 272 of this law repealed; "
    "the gazette's e-RP database is paid). The text is the law as published in Službeni glasnik Republike Srpske 1/16 "
    "(12 January 2016; in force on the eighth day after publication, čl. 273) with five amending laws and two decisions "
    "of the Constitutional Court of Republika Srpska applied by hand (MH-256), edit by edit in "
    "scripts/corpus/amendments/rs-zakon-o-radu.json, rebuilt by 'python3 scripts/corpus/labour.py --only rs'.",
    "Base text: the Assembly's adopted Latin text of 1/16 (DOCX in a ZIP, law page 'Zakon o radu'), compared word by "
    "word with the gazette page (Cyrillic, transliterated; copy of issue 1/16 posted by the Ministry of Labour and "
    "Veterans' and Disabled Persons' Protection, vladars.net, read from the Wayback Machine; the Tax Administration "
    "of RS posted the same issue). The adopted text differs from the gazette in 101 words (typing slips such as "
    "'poslodvca', ekavian forms such as 'delo', 'ovlašteno' where the gazette prints 'ovlašćeno', numbers in figures "
    "where the gazette spells them out); each is corrected to the gazette's wording (labour.py RS_GAZETTE_1_16). "
    "Punctuation is the adopted text's except in čl. 264 st. 1 t. 30), which the gazette ends with a full stop and the "
    "adopted text with a semicolon: 66/18 čl. 4 replaces that full stop, so the gazette's is put in first. "
    "Compared again with case and the punctuation marks . , ; : ( ) / "
    "(rs_education.py 'strict', "
    "strict_words; MH-361; quotation marks, hyphens and dashes are not compared): the adopted text "
    "differs in 193 more places, corrected to the gazette's wording by 184 edits (labour.py RS_STRICT_1_16): commas the gazette "
    "leaves out (106) or adds (30), list items the gazette ends with ';' where the adopted text has ',' (čl. 170, 264) "
    "or with ',' where it has ';' (čl. 132, 133, 161, 175), full stops after article numbers in references ('čl. 217, "
    "218, 220. i 221', čl. 226; 'člana 150. ovog zakona', čl. 152) and at paragraph ends, and capitals ('pravilnikom', "
    "'pravilnika' in čl. 3; 'Brčko Distrikt' in čl. 174; 'ovog zakona' in čl. 192, 194; 'Ukoliko' for 'U koliko' in "
    "čl. 196). Kept as printed, though likely misprints: čl. 121 st. 3 'Pod platom u, smislu stava 1, odnosno' (replaced "
    "by 66/18 and 119/21 in any case) and čl. 221 st. 1 'na nivou Republike, pod uslovom, da'. The start of čl. 121 "
    "st. 3 that the edit of 66/18 čl. 1 checks ('expect' in amendments/rs-zakon-o-radu.json) now reads as the gazette, "
    "and the 150 quotes of norms.jsonl the corrections touched were re-read against the corrected text.",
    "Kept as published (in the gazette too): čl. 172 numbers its third paragraph '(2)' again; the heading of čl. 267 "
    "is printed 'Члана 267.' ('Člana 267.' in the adopted text, which also prints 'Člana 177.'), read as article "
    "headings; the sections of Glava XIV are numbered '1.', '2.', '3. Otkaz ugovora o radu od strane radnika', then '2. "
    "Otkaz ugovora o radu od strane poslodavca' with sub-titles '2.1 Razlozi za otkaz ugovora o radu' (čl. 179) and "
    "'2.2. Postupak u slučaju otkaza ugovora o radu od strane poslodavca' (čl. 180-190), then '3. Otkaz ugovora o radu "
    "izabranom predstavniku radnika'. The adopted text ends two section titles, '6. Utvrđivanje reprezentativnosti "
    "sindikata i poslodavaca' (over čl. 222) and '4. Pregovaranje i zaključivanje kolektivnih ugovora' (over čl. 242), "
    "with a full stop the gazette does not print; it is left out so they are read as section titles. Section '4. Osnovna prava i obaveze' has sub-titles '1) Prava radnika' to '4) Obaveze "
    "poslodavca i radnika', recorded as '4. … / 1) …'. Chapter titles keep the DOCX's digraph spelling ('PRIMANjA').",
    "Amending laws, all read in the Assembly's adopted Latin text (law pages under /la/akti/usvojeni-zakoni/): "
    "Zakon o izmjenama i dopunama Zakona o radu 66/18 (17 July 2018, in force 1 August 2018), compared word by word "
    "with its gazette page (Ministry copy): they differ only in 'Ovaj zakon se objavljuje' / 'objavljuje se'; "
    "Zakon o izmjenama i dopunama Zakona o radu 119/21 (29 December 2021, in force 1 January 2022), compared word by "
    "word with its gazette page (Ministry copy): they differ only in 'br. 01/16' / '1/16' and 'se objavljuje' / "
    "'objavljuje se'. Both were compared again keeping case and the marks . , ; : ( ) / (rs_education option 'strict' "
    "for amending laws, MH-381); their own wording differs only in the gazette's house style, each written as the "
    "gazette prints it (labour.py, gazette_wording, gazette_wording_all): a comma before 'koji/koja glasi (glase)' "
    "after the number of a new paragraph, item or article (66/18 5 times, 119/21 5 times), commas around 'koji postaje "
    "stav 4' (119/21 čl. 6), no comma after the citation of the act (both čl. 1) and after 'rokovima' (119/21 čl. 16), "
    "and in 66/18 a full stop after the quotation mark that closes a quoted text (3 times), where the gazette twice "
    "prints a comma instead (after the new čl. 121 st. 4 and čl. 123 st. 3: 'doprinose.”,', 'na dohodak.”,'; kept as "
    "printed, as its text layer reads). Every inserted text was found in the gazette pages with its case too; no "
    "text of the act changed. Zakon o izmjeni Zakona o radu 112/23 (22 December 2023, in force 1 January 2024), its new čl. 112 "
    "found in the gazette page (Ministry copy, whose text layer runs some words together, so not compared word by "
    "word); Zakon o dopunama Zakona o radu 39/24 (in force the day after publication) and Zakon o izmjeni i dopunama "
    "Zakona o radu 59/26 (adopted 17 June 2026, in force the eighth day after publication; stored under "
    "/akti/javna_rasprava/), for which no gazette page was found on an official site, so their text is the adopted "
    "text's. 39/24 čl. 1 (čl. 126a st. 1) reads 'odluci nadležnog organ' in the adopted text; kept as written.",
    "Constitutional Court of Republika Srpska (decisions read on ustavnisud.org). U-66/20 of 29 September 2021: "
    "'Utvrđuje se da član 179. stav 3. tačka 5) Zakona o radu (… br. 1/16 i 66/18) nije u saglasnosti sa Ustavom "
    "Republike Srpske.' U-53/25 of 25 March 2026: čl. 152 st. 2 'u dijelu koji glasi: “od organa koji je pokrenuo "
    "krivični postupak, odnosno odredio pritvor“' and čl. 153 st. 1 t. 1) 'u dijelu koji glasi: “na teret organa koji je "
    "pokrenuo krivični postupak, odnosno odredio pritvor“' are not in conformity with the Constitution. Under čl. 120 "
    "st. 5 of the Constitution of Republika Srpska such a provision 'prestaje da važi danom objavljivanja odluke "
    "Ustavnog suda'; neither decision sets another date. The annulled words are removed from the text (edits named "
    "'91/21 (Ustavni sud RS U-66/20)' and '28/26 (Ustavni sud RS U-53/25)'): čl. 179 st. 3 keeps items 1)-4), 6) and 7) "
    "with their numbers; čl. 152 st. 2 ends 'uz pravo na regresni zahtjev.'; čl. 153 t. 1) ends 'ali ne zbog "
    "nenadležnosti;' (the comma before the annulled words goes with them). The gazette pages of 91/21 and 28/26 were "
    "not read. That 91/21 publishes U-66/20 and 28/26 publishes U-53/25 is inferred: 119/21 is the first amending law "
    "to cite '91/21 – Odluka Ustavnog suda' (U-66/20 cites the law as '1/16 i 66/18' and was decided on 29 September "
    "2021); U-53/25 cites the law up to "
    "39/24, and the Court's decision U-133/25 of 24 June 2026 and 59/26 čl. 1 cite it up to '28/26 – Odluka Ustavnog "
    "suda'. A search of the Court's decisions (MH-256) found no other decision finding a provision of this law "
    "unconstitutional in those periods.",
    "How the amendments were read. They are applied in order, so 66/18 čl. 1 (čl. 121 st. 3 and 4) is replaced by "
    "119/21 čl. 2 (the whole of čl. 121), and 66/18 čl. 3 (čl. 194 st. 2 'prosječne mjesečne plate nakon oporezivanja "
    "isplaćene radniku') is undone by 119/21 čl. 15. 66/18 čl. 4 inserts čl. 264 st. 1 t. 30), renumbers t. 30) as t. "
    "31), ends it with a semicolon and adds t. 32). 119/21 čl. 3 renames the section over čl. 122-126 '2. Osnovna "
    "plata'; čl. 4 deletes čl. 122 (kept as '(brisano)'). Where 119/21 adds words 'poslije riječi X' and X is followed "
    "by a comma, the words go after the comma, with their own punctuation as written: čl. 125 and čl. 129 'zakonom, "
    "kolektivnim ugovorom, opštim aktom'; čl. 130 st. 1 'Zakonom, kolektivnim ugovorom opštim aktom' and čl. 131 st. 3 "
    "'ovim zakonom, kolektivnim ugovorom opštim aktom' (the added words carry no comma); čl. 130 st. 2 'Zakonom, "
    "kolektivnim ugovorom, ili opštim aktom' ('dodaju se zapeta i riječi'). In čl. 131 st. 3 'zakonom' occurs twice; "
    "the words go after the first ('propisanih ovim zakonom'), the second being 'ako ovim ili drugim zakonom nije "
    "drugačije određeno'. 119/21 čl. 18 numbers its new articles '271v', '271g', '271d' (Latin letters for the "
    "Cyrillic в, г, д after 271a and 271b) and 59/26 čl. 2 adds '271đ' and '271e'; the ids keep them. 119/21 čl. 6 "
    "renumbers čl. 124 st. 3 as st. 4 and replaces its first word 'Opštim' with 'Kolektivnim ugovorom, opštim'.",
    "Other amendments: the National Assembly's list of adopted laws (full-text filter 'o radu', checked 2026-12-14) "
    "shows 1/16, 66/18, 119/21, 112/23, 39/24 and 59/26 and the earlier law 55/07, nothing later; 59/26 čl. 1 cites the "
    "act as '1/16, 66/18, 91/21 – Odluka Ustavnog suda Republike Srpske, 119/21, 112/23, 39/24 i 28/26 – Odluka "
    "Ustavnog suda Republike Srpske'. The gazette's act lists need a subscription and were not checked for acts after "
    "59/26.",
]
# (article, paragraph or title field, adopted text, gazette): where the strict comparison (case and punctuation) finds
# the adopted text of 1/16 worded otherwise than the gazette page (MH-361), mostly commas the gazette leaves out or adds,
# list items ended with ';' or ',' and capitals; the text follows the gazette. Kept as printed though likely misprints:
# čl. 121 st. 3 'Pod platom u, smislu', čl. 221 st. 1 'pod uslovom, da'.

RS_STRICT_1_16 = [
    ("čl. 1", 4, "radu, samo", "radu samo"),
    ("čl. 3", 1, "zakonom, uređuju", "zakonom uređuju"),
    ("čl. 3", 2, "odnosa, ako:", "odnosa ako:"),
    ("čl. 3", 2, "sindikat, u", "sindikat u"),
    ("čl. 3", 4, "ugovora, ne može Pravilnikom o", "ugovora ne može pravilnikom o"),
    ("čl. 3", 5, "teksta Pravilnika o", "teksta pravilnika o"),
    ("čl. 10", 2, "aktom, ništave", "aktom ništave"),
    ("čl. 13", 1, "predstavnika, ima", "predstavnika ima"),
    ("čl. 13", 2, "radnika, zbog", "radnika zbog"),
    ("čl. 13", 2, "odgovornost, niti", "odgovornost niti"),
    ("čl. 15", 1, "preuzete ugovorom o radu", "preuzete ugovorom o radu."),
    ("čl. 15", 2, "iskustva, u", "iskustva u"),
    ("čl. 15", 3, "dana, u", "dana u"),
    ("čl. 24", 3, "člana jeste", "člana, jeste"),
    ("čl. 27", 3, "zapošljavanje), snosi", "zapošljavanje) snosi"),
    ("čl. 33", 2, "4, smatra", "4. smatra"),
    ("čl. 34", 2, "člana smatra", "člana, smatra"),
    ("čl. 35", 4, "zakona, i", "zakona i"),
    ("čl. 35", 4, "uređena, u", "uređena u"),
    ("čl. 35", 5, "obaveze, koja", "obaveze koja"),
    ("čl. 37", 6, "rada sa", "rada, sa"),
    ("čl. 38", 2, "rada, prestaje", "rada prestaje"),
    ("čl. 41", 1, "vrijeme ali", "vrijeme, ali"),
    ("čl. 45", 1, "poslodavaca, radnik", "poslodavaca radnik"),
    ("čl. 46", 5, "plate, poslodavac", "plate poslodavac"),
    ("čl. 53", 2, "usavršavanja u", "usavršavanja, u"),
    ("čl. 58", 1, "zakona, podrazumijeva", "zakona podrazumijeva"),
    ("čl. 59", 1, "radu, postoji", "radu postoji"),
    ("čl. 59", 1, "radnika, skraćuje", "radnika skraćuje"),
    ("čl. 59", 3, "zakona u", "zakona, u"),
    ("čl. 62", 1, "neprekidno, ili", "neprekidno ili"),
    ("čl. 65", 1, "do. 62.", "do 62."),
    ("čl. 67", 6, "poslovima, odlukom", "poslovima odlukom"),
    ("čl. 67", 8, "radu, pravilnikom", "radu pravilnikom"),
    ("čl. 68", 3, "rada, puno", "rada puno"),
    ("čl. 70", 2, "godina, noćnim", "godina noćnim"),
    ("čl. 71", 1, "sedmice, poslodavac", "sedmice poslodavac"),
    ("čl. 74", 4, "neprekidno, samo", "neprekidno samo"),
    ("čl. 75", 1, "dnevno, ima", "dnevno ima"),
    ("čl. 77", 1, "poslovima, najmanje", "poslovima najmanje"),
    ("čl. 80", 3, "zakona, ima", "zakona ima"),
    ("čl. 82", 2, "odmora u", "odmora, u"),
    ("čl. 83", 3, "rad, nastavi", "rad nastavi"),
    ("čl. 84", 3, "naknadom, ima", "naknadom ima"),
    ("čl. 86", 1, "ustanovama, koriste", "ustanovama koriste"),
    ("čl. 88", 1, "poslodavca, za", "poslodavca za"),
    ("čl. 88", 2, "vrijeme, poslodavac", "vrijeme poslodavac"),
    ("čl. 90", 1, "rada, spriječen", "rada spriječen"),
    ("čl. 92", 2, "zahtjev odobriti", "zahtjev, odobriti"),
    ("čl. 93", 1, "vrijeme, prava", "vrijeme prava"),
    ("čl. 93", 3, "vrijeme, prava", "vrijeme prava"),
    ("čl. 95", 1, "zakona, dužan", "zakona dužan"),
    ("čl. 95", 3, "poslovanja, radnika", "poslovanja radnika"),
    ("čl. 99", 1, "zdravlje, ili", "zdravlje ili"),
    ("čl. 99", 2, "rada, o", "rada o"),
    ("čl. 103", 1, "rizikom, ili", "rizikom ili"),
    ("čl. 106", 4, "života, poslodavac", "života poslodavac"),
    ("čl. 107", 1, "djeteta, žena", "djeteta žena"),
    ("čl. 107", 1, "dijete, u", "dijete u"),
    ("čl. 108", 3, "dijete, ili", "dijete ili"),
    ("čl. 112", 1, "odsustva, žena", "odsustva žena"),
    ("čl. 115", 1, "bolesti, poslodavac", "bolesti poslodavac"),
    ("čl. 116", 6, "bolesti, poslodavac", "bolesti poslodavac"),
    ("čl. 118", 1, "rehabilitacije, poslodavac", "rehabilitacije poslodavac"),
    ("čl. 118", 2, "člana, ne", "člana ne"),
    ("čl. 121", 2, "radu, može", "radu može"),
    ("čl. 121", 3, "u smislu stava 1.,", "u, smislu stava 1,"),
    ("čl. 123", 4, "strane odluku", "strane, odluku"),
    ("čl. 131", 1, "periodu, ili", "periodu ili"),
    ("čl. 131", 3, "radu, isplaćuje", "radu isplaćuje"),
    ("čl. 132", 1, "inostranstvu;\n2)", "inostranstvu,\n2)"),
    ("čl. 132", 1, "poslodavca;\n3)", "poslodavca,\n3)"),
    ("čl. 132", 1, "terenu;\n4)", "terenu,\n4)"),
    ("čl. 132", 1, "radnika;\n5)", "radnika,\n5)"),
    ("čl. 132", 1, "penziju;\n6)", "penziju,\n6)"),
    ("čl. 132", 1, "poslodavca; i", "poslodavca i"),
    ("čl. 132", 1, "o radu", "o radu."),
    ("čl. 133", 1, "radnika;\n2) smrti člana porodice;\n3)", "radnika,\n2) smrti člana porodice,\n3)"),
    ("čl. 133", 1, "radnika;\n4)", "radnika,\n4)"),
    ("čl. 134", 1, "stav 2., visina", "stav 2, visina"),
    ("čl. 137", 1, "radu, i", "radu i"),
    ("čl. 141", 1, "upozorenja, ako", "upozorenja ako"),
    ("čl. 142", 1, "poslodavcu, dužan", "poslodavcu dužan"),
    ("čl. 144", 1, "licu, radnik", "licu radnik"),
    ("čl. 144", 2, "licu, ima", "licu ima"),
    ("čl. 148", 1, "zakonom, primjenjuju", "zakonom primjenjuju"),
    ("čl. 152", 1, "rada u", "rada, u"),
    ("čl. 152", 2, "150 ovog", "150. ovog"),
    ("čl. 158", 1, "poslodavca, obavijeste", "poslodavca obavijeste"),
    ("čl. 161", 1, "radnika;\n2)", "radnika,\n2)"),
    ("čl. 161", 1, "poslodavca;\n3)", "poslodavca,\n3)"),
    ("čl. 161", 1, "obavljaju;\n4)", "obavljaju,\n4)"),
    ("čl. 161", 1, "radnika;\n5)", "radnika,\n5)"),
    ("čl. 161", 1, "vrijeme ali", "vrijeme, ali"),
    ("čl. 161", 1, "zaposlenih;\n7)", "zaposlenih,\n7)"),
    ("čl. 165", 1, "Zavoda, i", "Zavoda i"),
    ("čl. 168", 2, "pronalaska, ili", "pronalaska ili"),
    ("čl. 170", 1, "rada,\n5)", "rada;\n5)"),
    ("čl. 172", 2, "rada, ako", "rada ako"),
    ("čl. 174", 3, "Brčko distrikt Bosne", "Brčko Distrikt Bosne"),
    ("čl. 175", 1, "suda\n6)", "suda,\n6)"),
    ("čl. 175", 1, "života;\n7)", "života,\n7)"),
    ("čl. 176", 1, "poslodavcu, od", "poslodavcu od"),
    ("čl. 178", 2, "radnog odnosa", "radnog odnosa."),
    ("čl. 179", "section", "2.1 Razlozi", "2.1. Razlozi"),
    ("čl. 179", 1, "radu, ako", "radu ako"),
    ("čl. 179", 1, "razlog i", "razlog, i"),
    ("čl. 179", 1, "zakona.\n5)", "zakona,\n5)"),
    ("čl. 180", 1, "radu u", "radu, u"),
    ("čl. 181", 1, "radu, ako", "radu ako"),
    ("čl. 182", 1, "član, u", "član u"),
    ("čl. 183", 2, "4). za", "4) za"),
    ("čl. 185", 3, "radu u", "radu, u"),
    ("čl. 185", 4, "rješenjem, nije", "rješenjem nije"),
    ("čl. 186", 3, "člana, poslodavac", "člana poslodavac"),
    ("čl. 191", 3, "radu to", "radu, to"),
    ("čl. 191", 3, "sindikata odnosno", "sindikata, odnosno"),
    ("čl. 192", 1, "ovog Zakona.", "ovog zakona."),
    ("čl. 194", 1, "5), i", "5) i"),
    ("čl. 194", 1, "ovog Zakona.", "ovog zakona."),
    ("čl. 194", 3, "2 ovog", "2. ovog"),
    ("čl. 196", 2, "(2) U koliko u", "(2) Ukoliko u"),
    ("čl. 200", 1, "odnosa, može", "odnosa može"),
    ("čl. 201", 1, "odnosa, može", "odnosa može"),
    ("čl. 201", 5, "člana, radnik", "člana radnik"),
    ("čl. 203", 1, "radnika, obratilo", "radnika obratilo"),
    ("čl. 204", 1, "radu, poslodavac", "radu poslodavac"),
    ("čl. 205", 1, "djelu, radi", "djelu radi"),
    ("čl. 206", 1, "ispita, kad", "ispita kad"),
    ("čl. 210", 1, "poslodavci, slobodno", "poslodavci slobodno"),
    ("čl. 213", 1, "radu i", "radu, i"),
    ("čl. 215", 3, "ovlasti, imaju", "ovlasti imaju"),
    ("čl. 216", 1, "sindikata, prilikom", "sindikata prilikom"),
    ("čl. 219", 2, "3), i 4), ovog", "3) i 4) ovog"),
    ("čl. 221", 1, "Republike pod uslovom da", "Republike, pod uslovom, da"),
    ("čl. 226", 1, "poslodavaca, podnosi", "poslodavaca podnosi"),
    ("čl. 226", 2, "217., 218., 220. i 221.,", "217, 218, 220. i 221,"),
    ("čl. 226", 2, "poslodavca, o", "poslodavca o"),
    ("čl. 230", 3, "poslodavaca, ne", "poslodavaca ne"),
    ("čl. 233", 1, "poslodavaca, mogu", "poslodavaca mogu"),
    ("čl. 233", 1, "reprezentativnosti, ukoliko", "reprezentativnosti ukoliko"),
    ("čl. 233", 3, "djelatnosti, može", "djelatnosti može"),
    ("čl. 234", 1, "poslodavca, podnosi", "poslodavca podnosi"),
    ("čl. 234", 5, "1 ovog člana, u", "1. ovog člana u"),
    ("čl. 235", 4, "Odbora odlučuje", "Odbora, odlučuje"),
    ("čl. 236", 1, "poslodavaca objavljuje", "poslodavaca, objavljuje"),
    ("čl. 241", 1, "poslodavaca, ne", "poslodavaca ne"),
    ("čl. 242", 1, "zakona obrazuje", "zakona, obrazuje"),
    ("čl. 242", 2, "sindikati odnosno", "sindikati, odnosno"),
    ("čl. 244", 1, "poslodavaca, koji", "poslodavaca koji"),
    ("čl. 246", 2, "zaposlenih što", "zaposlenih, što"),
    ("čl. 247", 1, "plate ne", "plate, ne"),
    ("čl. 247", 2, "poslodavaca, mogu", "poslodavaca mogu"),
    ("čl. 249", 1, "ugovora, ako", "ugovora ako"),
    ("čl. 249", 3, "246 i", "246. i"),
    ("čl. 252", 2, "važe, ako", "važe ako"),
    ("čl. 253", 2, "otkaza kolektivni", "otkaza, kolektivni"),
    ("čl. 253", 2, "otkaza s", "otkaza, s"),
    ("čl. 262", 1, "pečatom, i", "pečatom i"),
    ("čl. 262", 1, "knjižicu, uz", "knjižicu uz"),
    ("čl. 263", 2, "rada a", "rada, a"),
    ("čl. 264", 1, "zakona),\n2)", "zakona);\n2)"),
    ("čl. 264", 1, "zakona),\n3)", "zakona);\n3)"),
    ("čl. 264", 1, "zakona,\n4)", "zakona;\n4)"),
    ("čl. 264", 1, "zakona,\n5)", "zakona;\n5)"),
    ("čl. 264", 1, "36,\n6)", "36;\n6)"),
    ("čl. 264", 1, "zakona,\n7)", "zakona;\n7)"),
    ("čl. 264", 1, "zakona,\n8)", "zakona;\n8)"),
    ("čl. 264", 1, "zakona,\n9)", "zakona;\n9)"),
    ("čl. 264", 1, "zakona,\n10)", "zakona;\n10)"),
    ("čl. 264", 1, "zakona,\n11)", "zakona;\n11)"),
    ("čl. 264", 1, "zakona,\n12)", "zakona;\n12)"),
    ("čl. 264", 1, "zakona,\n13)", "zakona;\n13)"),
    ("čl. 264", 1, "zakona,\n14)", "zakona;\n14)"),
    ("čl. 264", 1, "zakona,\n15)", "zakona;\n15)"),
    ("čl. 264", 1, "zakona),\n16)", "zakona);\n16)"),
    ("čl. 264", 1, "radu, ili", "radu ili"),
    ("čl. 265", 1, "plate, ili", "plate ili"),
    ("čl. 265", 1, "270. stav 1. ovog zakona;", "270. stav 1. ovog zakona."),
    ("čl. 266", 1, "106., 107.,", "106, 107,"),
    ("čl. 269", 1, "će, u", "će u"),
    ("čl. 269", 1, "zakona, pristupiti", "zakona pristupiti"),
    ("čl. 270", 1, "zakona, donese", "zakona donese"),
    ("čl. 271", 1, "zakona, okončaće", "zakona okončaće"),
]

RS = {
    "slug": "zakon-o-radu",
    "title": "Zakon o radu",
    "gazette": "Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka Ustavnog suda RS), 119/21, 112/23, 39/24, "
               "28/26 (odluka Ustavnog suda RS), 59/26",
    "strict": True,   # compared with the gazette page with case and punctuation too (rs_education.strict_words, MH-361)
    "base": {"act": "1/16", "url": RS_ASSEMBLY + "usvojeni_zakoni/zakon_o_radu_la.zip", "file": "zakon_o_radu_la.zip"},
    # The adopted text misprints two article headings and ends two section titles with a full stop (the gazette
    # prints "Члан 177." and no full stop; it too prints "Члана 267.").
    "line_fixes": [("Člana 177.", "Član 177."), ("Člana 267.", "Član 267."),
                   ("6. Utvrđivanje reprezentativnosti sindikata i poslodavaca.",
                    "6. Utvrđivanje reprezentativnosti sindikata i poslodavaca"),
                   ("4. Pregovaranje i zaključivanje kolektivnih ugovora.",
                    "4. Pregovaranje i zaključivanje kolektivnih ugovora")],
    "numbered_subtitles": True,
    "gazette_pages": {
        "1/16": {"url": RS_MPB.format("20220308195831") + "Zakon-o-radu.pdf", "file": "Zakon-o-radu.pdf",
                 "start": "ЗАКОН\nО РАДУ\nГЛАВА I", "end": "Број: 02/1-021-1715/15", "drop": [MASTHEAD],
                 "misprints": [("\nЧлана 267.\n", "\nЧлан 267.\n")]},
        "66/18": {"url": RS_MPB.format("20220308195816") + "Zakon-o-radu-Izmjene1.pdf",
                  "file": "Zakon-o-radu-Izmjene1.pdf",
                  "start": "ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О РАДУ", "end": "Број: 02/1-021-727/18"},
        "119/21": {"url": RS_MPB.format("20220308195906") + "Zakon-o-radu-%20Izmjene%202.pdf",
                   "file": "Zakon-o-radu-Izmjene2.pdf",
                   "start": "ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О РАДУ\nЧлан 1.", "end": "Број: 02/1-021-1067/21"},
        "112/23": {"url": RS_MPB.format("20240413005100") + "Zakon%20o%20izmjeni%20Zakona%20o%20radu-112-23.pdf",
                   "file": "Zakon-o-izmjeni-Zakona-o-radu-112-23.pdf",
                   "start": "О ИЗМЈЕНИ ЗАКОНА О РАДУ\nЧлан 1.", "end": "Број: 02/1-021-1457/23"},
    },
    "amendments": [
        {"act": "66/18", "url": RS_ASSEMBLY + "usvojeni_zakoni/Zak%20izmj%20dop%20Zak%20radu_la.zip",
         "file": "Zak_izmj_dop_Zak_radu_la.zip", "end": "Broj: 02/1-021-727", "compare": True, "strict": True,
         "gazette_wording": [("Ovaj zakon se objavljuje", "Ovaj zakon objavljuje se"),
                             # the last three: the strict comparison (MH-381); the gazette closes the quoted new čl. 121
                             # st. 4 and čl. 123 st. 3 with a comma after the quotation mark (”,), kept as printed
                             ("1/16), u članu", "1/16) u članu"),
                             ("doprinose.“\nČlan 2.", "doprinose.“,\nČlan 2."),
                             ("porez na dohodak.“\nDosadašnji", "porez na dohodak.“,\nDosadašnji")],
         # the gazette's house style, found by the strict comparison (MH-381): a full stop after the quotation mark
         # that closes a quoted text, and "dodaje se novi stav 4, koji glasi:", "nova tačka 30), koja glasi:"
         "gazette_wording_all": [('.“\n', '.“.\n', 3), (". koji glas", ", koji glas", 3),
                                 (") koja glas", "), koja glas", 2)]},
        {"act": "119/21", "url": RS_ASSEMBLY + "usvojeni_zakoni/lat%20Zakon%20o%20izmj%20i%20dop%20Zakona%20o%20radu_la.zip",
         "file": "lat_Zakon_o_izmj_i_dop_Zakona_o_radu_la.zip", "end": "Broj: 02/1-021- 1067", "compare": True, "strict": True,
         "gazette_wording": [("br. 01/16,", "br. 1/16,"), ("Ovaj zakon se objavljuje", "Ovaj zakon objavljuje se"),
                             # the last three: the strict comparison (MH-381)
                             ("Srpske), u članu", "Srpske) u članu"), ("„rokovima“, dodaju", "„rokovima“ dodaju"),
                             ("stavu 3. koji postaje stav 4. riječ", "stavu 3, koji postaje stav 4, riječ")],
         # the gazette's house style, found by the strict comparison (MH-381): "dodaje se novi stav 3, koji glasi:"
         "gazette_wording_all": [(". koji glas", ", koji glas", 5)]},
        {"act": "112/23", "url": RS_ASSEMBLY + "usvojeni_zakoni/lat_zakon_o_izmj_zakona_o_radu_hp_la.zip",
         "file": "lat_zakon_o_izmj_zakona_o_radu_hp_la.zip", "end": "Broj: 02/1-021-1457/23"},
        {"act": "39/24", "url": RS_ASSEMBLY + "usvojeni_zakoni/lat_zakon_o_dopunama_zakona_o_radu_la.zip",
         "file": "lat_zakon_o_dopunama_zakona_o_radu_la.zip", "end": "Broj: 02/1-021- 447/24"},
        {"act": "59/26", "url": RS_ASSEMBLY + "javna_rasprava/Zak%20o%20izmj%20i%20dop%20Zak%20o%20radu.zip",
         "file": "Zak_o_izmj_i_dop_Zak_o_radu.zip", "end": "Broj: 02/1-021- 793/26"},
    ],
    "corrections": [{"op": "replace", "article": a, "paragraph": n, "old": old, "new": new}
                    for a, n, old, new in RS_GAZETTE_1_16] + rs_education.gazette_corrections(RS_STRICT_1_16),
    "notes": NOTES_RS,
    "recipe": "labour.py",
    "other_urls": [
        "https://www.ustavnisud.org/Odluke.aspx?cat=13&subcat=39&lang=bos&odluka=1395&odldet=4164",
        "https://www.ustavnisud.org/Odluke.aspx?cat=13&subcat=39&lang=bos&odluka=1823&odldet=5454",
        "https://www.ustavnisud.org/Odluke.aspx?cat=13&subcat=39&lang=bos&odluka=1837&odldet=5496",
        "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni?combine=o%20radu",
    ],
}

def join_continuations(lines: list[str]) -> tuple[list[str], list[str]]:
    out: list[str] = []
    joined = []
    for line in lines:
        if out and LOWER_CONTINUATION.match(line) and not LIST_ITEM.match(line):
            joined.append(f"'{out[-1][-30:]}' + '{line[:30]}'")
            out[-1] = out[-1] + " " + line
        else:
            out.append(line)
    return out, joined


def split_titles(lines: list[str]) -> tuple[list[str], list[str]]:
    """'Član 23' followed by '(Obaveza obavještavanja) Poslodavac je dužan …': the title goes on its own line."""
    out: list[str] = []
    split = []
    for line in lines:
        m = TITLE_AND_TEXT.match(line)
        if m and out and re.match(r"^Član \d+[a-z]?$", out[-1]):
            out += [m.group(1), m.group(2)]
            split.append(f"{out[-3]} {m.group(1)}")
        else:
            out.append(line)
    return out, split


def state_headings(lines: list[str]) -> tuple[list[str], list[str]]:
    """'Član 53.a' → 'Član 53a.'; text before or after a heading on its line goes on a line of its own."""
    out: list[str] = []
    fixed = []
    for line in lines:
        m = STATE_HEADING.match(line)
        if not m or (m.group("before") and not SUBTITLE.match(m.group("before"))):
            out.append(line)
            continue
        heading = f"Član {m.group('n')}{m.group('x')}."
        if m.group("x") or m.group("before") or m.group("after"):
            fixed.append(line[:60])
        if m.group("before"):
            out.append(m.group("before"))
        out.append(heading)
        if m.group("after"):
            out.append(m.group("after"))
    return out, fixed


def move_headings(lines: list[str]) -> tuple[list[str], list[str]]:
    """The PDF draws 'Član 71.' after the first two lines of its text (page 21: y 444.7 after 428.8 and 412.9);
    put it back above '1. Radni odnos prestaje:'."""
    moved = []
    for heading, above in STATE_MOVES:
        i, j = lines.index(heading), lines.index(above)
        if j < i:
            lines = lines[:j] + [heading] + lines[j:i] + lines[i + 1:]
            moved.append(f"'{heading}' above '{above}'")
    return lines, moved


def take_sections(lines: list[str]) -> tuple[list[str], list[tuple[str, str]]]:
    """Removes chapter titles, numbered section titles and lettered sub-titles; returns, for each article
    heading in order, its (part, section)."""
    out: list[str] = []
    structure: list[tuple[str, str]] = []
    part = section = sub = ""
    i = 0
    while i < len(lines):
        line = lines[i]
        nxt = lines[i + 1] if i + 1 < len(lines) else ""
        heading_next = nxt.startswith("Član ")
        if DIVISION.match(line):
            part, section, sub = line, "", ""
        elif re.match(r"^12\. Disciplinska odgovornost d\)\s*Povrede službene dužnosti$", line):
            # Printed on one line in the source (sub-title 'd)' under section '12.', as in the gazette).
            section, sub = "12. Disciplinska odgovornost", "d) Povrede službene dužnosti"
        elif SECTION.match(line) and (heading_next or SUBTITLE.match(nxt)):
            section, sub = line, ""
        elif SUBTITLE.match(line) and heading_next:
            sub = re.sub(r"^([a-z])\)\s*", r"\1) ", line)
        else:
            if line.startswith("Član "):
                structure.append((part, section + (" / " + sub if sub else "")))
            out.append(line)
        i += 1
    return out, structure


def build(key: str, offline: bool) -> None:
    act = ACTS[key]
    folder = ROOT / "corpus" / act["jurisdiction"] / act["slug"]
    raw_path = folder / "raw" / "zakon-o-radu.pdf"
    if offline:
        raw = raw_path.read_bytes()
    else:
        raw, _, _ = download(act["url"])
        raw_path.parent.mkdir(parents=True, exist_ok=True)
        raw_path.write_bytes(raw)
    with contextlib.redirect_stderr(io.StringIO()):   # the footnotes it drops are recorded in the notes
        lines = pdf_text.pdf_lines(raw, PROTECT)
    lines = [re.sub(r"\s+", " ", line).strip() for line in lines if line.strip()]
    lines = lines[lines.index(act["start"]):]
    if act.get("end"):
        lines = lines[:lines.index(act["end"])]
    # The amending laws' final articles quoted after the last article, from the first line of asterisks.
    stars = [i for i, line in enumerate(lines) if line and not line.strip("*")]
    if stars:
        lines = lines[:stars[0]]
    notes = list(act["notes"])
    for old, new in act.get("corrections", []):
        hits = [i for i, line in enumerate(lines) if old in line]
        if len(hits) != 1:
            raise SystemExit(f"{key}: correction {old!r} matches {len(hits)} lines")
        lines[hits[0]] = lines[hits[0]].replace(old, new)
        notes.append(f"Corrected: '{old}' → '{new}' (a hyphen at a line end that pdf_text.py took for a word break).")
    for before, after in act.get("line_breaks", []):
        hits = [i for i, line in enumerate(lines) if before + after in line]
        if len(hits) != 1:
            raise SystemExit(f"{key}: line break {before!r} + {after!r} matches {len(hits)} lines")
        head, _, tail = lines[hits[0]].partition(before + after)
        lines[hits[0]:hits[0] + 1] = [head + before, after + tail]
        notes.append(f"A paragraph run into the line above with no space, put on its own line: '{before[-30:]}' / "
                     f"'{after[:30]}'.")
    lines, joined = join_continuations(lines)
    if joined:
        notes.append("Lines joined (a paragraph broken in the PDF): " + "; ".join(joined) + ".")
    structure = None
    if key == "state":
        lines, fixed = state_headings(lines)
        lines, moved = move_headings(lines)
        notes.append("Lines put back in reading order (drawn out of order in the PDF): " + "; ".join(moved) + ".")
        notes.append("Headings read as čl. Na (printed 'Član N.a') or split from the text on their line: "
                     + "; ".join(fixed) + ".")
        lines, structure = take_sections(lines)
    elif key == "brcko":
        lines, split = split_titles(lines)
        if split:
            notes.append("Article titles printed on one line with the first sentence, put on their own line: "
                         + "; ".join(split) + ".")
    articles = split_articles(lines, numbered_paragraphs=act["numbered_paragraphs"],
                              title_above=act.get("title_above", False))
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{key}: irregular article sequence: {problems}")
    if structure is not None:
        if len(structure) != len(articles):
            raise SystemExit(f"{key}: {len(structure)} headings but {len(articles)} articles")
        for a, (part, section) in zip(articles, structure):
            rest = {k: a.pop(k) for k in list(a) if k not in ("article", "part", "section")}
            a.pop("part", None)
            a.pop("section", None)
            a.update({"part": part} if part else {})
            a.update({"section": section} if section else {})
            a.update(rest)
    if key == "state":
        # Footnote 2 of the PDF: the amending act gave the paragraph after čl. 16 st. 4 no number ('nedostaje broj 5.').
        a16 = next(a for a in articles if a["article"] == "čl. 16")
        head, sep, tail = a16["paragraphs"][3].partition("\nIzuzetno od odredbi stava 4.")
        if not sep:
            raise SystemExit("state: čl. 16 st. 4 no longer ends with the unnumbered paragraph")
        a16["paragraphs"][3:4] = [head, "Izuzetno od odredbi stava 4." + tail]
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
        "consolidated": act.get("consolidated", not act.get("edits")),
        "articles": count_articles(articles),
        "notes": notes,
    }
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the PDFs from the acts' raw/ folders")
    parser.add_argument("--only", choices=sorted([*ACTS, "rs"]))
    parser.add_argument("--compare", action="store_true",
                        help="rs: print every word difference between the adopted text and the gazette page")
    args = parser.parse_args()
    for key in ACTS:
        if args.only in (None, key):
            build(key, args.offline)
    if args.only in (None, "rs"):
        rs_education.build(RS, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
