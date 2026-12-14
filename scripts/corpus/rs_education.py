#!/usr/bin/env python3
"""Builds the RS education laws (roadmap phase 4, education sweep, stage 1): the National Assembly's adopted text of
each law, checked word by word against its gazette page, with its amending laws applied by amend.py.

  python3 scripts/corpus/rs_education.py [--offline] [--only SLUG] [--compare]

No official consolidated text of these laws exists (the gazette's own e-RP database is paid), so for each act this
recipe:
  1. splits the Assembly's adopted text (DOCX or legacy .doc in a ZIP, narodnaskupstinars.net) with fetch_act.py's
     splitter (word_numbering: the paragraph and item numbers of a DOCX are Word list numbering; title_above: article
     titles stand above "Član N."); a legacy .doc loses Word's list numbers, which "labels_from_gazette" restores
     from the gazette page (restore_labels);
  2. compares it word by word with the gazette page of the original act (Cyrillic, transliterated; whitespace,
     hyphens, case and punctuation ignored) and applies CORRECTIONS where the gazette's wording differs; any other
     difference stops the run;
  3. checks every text an amending law inserts against the Assembly's adopted text of the amending law and its
     gazette page (where one was found), then applies the edits in scripts/corpus/amendments/rs-<slug>.json with amend.py;
  4. writes corpus/rs/<slug>/{meta.json,articles.jsonl} ("consolidated": false).

--offline uses the originals already in the act's raw/ folder. --compare prints every word difference between the
Assembly's text and the gazette page, including the extraction artefacts the check ignores.

MH-240: Zakon o visokom obrazovanju (67/20, 107/24). MH-241: Zakon o osnovnom vaspitanju i obrazovanju (81/22, 59/26).
MH-242: Zakon o srednjem obrazovanju i vaspitanju, the original 41/18 only: its first amendment (the decree with force of
law 35/20) could not be read, and the later amending laws (92/20, 55/23, 59/26) build on it, so none is applied yet; an
act without "amendments" has no edit list.
"""
import argparse
import datetime as dt
import difflib
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
from fetch_act import ARTICLE, USER_AGENT, check_sequence, count_articles, lines_of, split_articles  # noqa: E402
from rs_zoup import latin  # noqa: E402

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"

NOTES_OSNOVNO = [
    "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid), so the "
    "text is the original act (Službeni glasnik Republike Srpske 81/22, 25 August 2022, in force on the eighth day "
    "after publication, čl. 207) with the Zakon o izmjenama i dopunama Zakona o osnovnom vaspitanju i obrazovanju "
    "(59/26, 26 June 2026, in force on the eighth day after publication, 7 articles) applied by hand (MH-241), as "
    "recorded edit by edit in scripts/corpus/amendments/rs-zakon-o-osnovnom-vaspitanju-i-obrazovanju.json and rebuilt "
    "by scripts/corpus/rs_education.py.",
    "Which act: the issue that asked for this text named the earlier law (44/17, amended 31/18 and 84/19). 81/22 čl. "
    "206 repealed that law ('Zakon o osnovnom obrazovanju i vaspitanju', 'br. 44/17, 31/18, 84/19, 35/20 i 63/20'), "
    "and 59/26, the amending law the National Assembly's list shows last, amends 81/22 (its čl. 1 cites 'broj 81/22'). "
    "So the law in force is 81/22 with 59/26, and 44/17 is not ingested.",
    "No other amendment: 59/26 čl. 1 cites the act as 'broj 81/22' alone, and so does a Government decision of 18 June "
    "2026 in the same gazette issue 59/26 (copy on pravosudje.ba). The National Assembly's list of adopted laws "
    "(full-text filters 'osnovnom vaspitanju', 'vaspitanju' and 'osnovno'; the newest laws, up to gazette 78/26 of 21 "
    "August 2026; checked 2026-12-13) shows no other law amending this act; '100/25', which a ministry document cites "
    "next to 59/26, is the new Zakon o predškolskom vaspitanju i obrazovanju. Before promulgation, the Council for the "
    "Protection of Vital Interest of the Constitutional Court of Republika Srpska found the Bosniak caucus's "
    "vital-interest request 'nije prihvatljiv' (decision UV-3/22, Službeni glasnik 80/22, as the promulgation decree "
    "in 81/22 says); no decision annulling a provision was found (the court's search form does not answer automated "
    "requests, so this rests on the citations above, which name none).",
    "Sources. The text is the Assembly's adopted Latin text of each law (narodnaskupstinars.net, law pages 'Zakon o "
    "osnovnom obrazovanju i vaspitanju', gazette 81/22, dated 30.08.2022, whose title swaps the words, and 'Zakon o "
    "izmjenama i dopunama Zakona o osnovnom vaspitanju i obrazovanju', gazette 59/26; the act's own title and the "
    "gazette read 'o osnovnom vaspitanju i obrazovanju'). The 59/26 file sits in the site's 'javna_rasprava' folder "
    "but is the adopted text (Broj: 02/1-021-797/26, 17 June 2026, signed by the Assembly's President). The 81/22 file "
    "is a legacy Word .doc: paragraph numbers typed into the text are kept, but Word's automatic list numbers (items "
    "'1)', sub-items '1.', and the paragraph numbers '(1)' of some articles, e.g. čl. 171, 183, 195) are not part of "
    "its text; they were taken from the gazette page, line by line (rs_education.restore_labels), and every number "
    "the .doc does carry agreed with the gazette.",
    "Checked against the 81/22 gazette page: the issue's pages (Cyrillic edition, text layer) as posted by JU OŠ "
    "'Branko Radičević' Banja Luka, read from the Wayback Machine's snapshot of 7 October 2025 (the school's link is "
    "dead now; the gazette's own site needs a login). After transliteration, ignoring whitespace, hyphens, case and "
    "punctuation, the texts are the same word for word, every paragraph and item number included; no correction "
    "was needed. Punctuation was not compared. 'python3 scripts/corpus/rs_education.py --compare' prints every word "
    "difference, including extraction artefacts.",
    "59/26 was checked against its adopted text only: no copy of its gazette page was found (pravosudje.ba posts only "
    "the issue's page 16, with another act; slglasnik.org needs a login). How 59/26 was read: čl. 3 replaces in čl. "
    "123 st. 11 'broj: „10“ … brojem: „5“, a broj: „5“ … brojem: „3“', read as the fees of the commission's chair "
    "(10% → 5%) and member (5% → 3%) and applied as two edits, the chair's first, so the new 5% is not changed again; "
    "čl. 123 st. 7 now reads '30% do 60% najniže neto plate'. The new čl. 198a, 201a and 205a (no titles, in GLAVA "
    "XIX) say 'ovog zakona' meaning the amending law 59/26 (its entry into force), kept as published.",
    "Language as published: ijekavian throughout. Articles have no titles; the chapter titles 'GLAVA …' are recorded "
    "as 'part' (GLAVA XI's title is printed over two lines, joined by a space). Articles whose paragraphs the source "
    "does not number (čl. 1, 3, 4, 5, 7, 13, 16, 37, 69, 83, 94, 102, 106–108, 110, 112, 117, 120, 143–145, 148, 151, "
    "159–161, 164, 168, 169, 172, 178, 184, 196, 198a, 199–201, 201a, 202–205, 205a, 206, 207) have one paragraph each.",
]

NOTES_SREDNJE = [
    "Not the law in force: this is the original act (Službeni glasnik Republike Srpske 41/18; adopted 22 February 2018, "
    "Broj: 02/1-021-137/18, in force on the eighth day after publication, čl. 179) with no amendment applied (MH-242). "
    "Four amending acts exist and are NOT applied: the Uredba sa zakonskom snagom o izmjeni i dopunama Zakona o srednjem "
    "obrazovanju i vaspitanju (35/20), the Zakon o izmjenama i dopunama Zakona o srednjem obrazovanju i vaspitanju "
    "92/20 (27 articles), the one of 55/23 (50 articles) and the one of 59/26 (7 articles). Do not extract norms from "
    "this text or quote it as current law before they are applied.",
    "Why none is applied: 35/20 is a decree with force of law adopted by the President of the Republic on 10 April 2020 "
    "during the state of emergency (broj: 01-020-1186/20; the President's site lists it among the five decrees of that "
    "day), confirmed by the National Assembly on 23 May 2020 (Odluka o potvrđivanju …, Službeni glasnik 53/20, on the "
    "Assembly's list of decisions). Its text was not found on any official site: not on the Assembly's site (its lists "
    "and the agenda of the 13th special session give titles only), not on the Ministry of Education and Culture's "
    "secondary education page (Wayback Machine snapshots 2020–2025; the ministry posted the companion decree for "
    "primary education, not this one), not on the President's or the Pedagogical Institute's site, and the gazette's "
    "own issue PDFs need a login. The later amending laws cite the act as '41/18 i 35/20' (92/20), '41/18, 35/20 i "
    "92/20' (55/23) and '41/18, 35/20, 92/20 i 55/23' (59/26), and amend provisions whose numbering presupposes "
    "35/20 (e.g. 55/23 amends čl. 4 t. 12 and t. 25, where 41/18 has 24 items; adds čl. 57 st. 7, where 41/18 has 5 "
    "paragraphs; renumbers čl. 66 st. 2 and 3, where 41/18 has one). Applying them without 35/20 would put text in "
    "the wrong places, so they wait for its text.",
    "No other amendment: the National Assembly's list of adopted laws (full-text filters 'srednjem obrazovanju', "
    "'srednjem vaspitanju', 'srednje'; checked 2026-12-14) shows 41/18, 92/20 (22.09.2020), 55/23 (26.06.2023) and 59/26 "
    "(26.06.2026; file in the 'javna_rasprava' folder, the adopted text, Broj: 02/1-021-798/26) for this act; its other "
    "entries (74/08, 106/09, 33/14) are the earlier law that čl. 178 repealed. Amendments made by other laws or "
    "Constitutional Court decisions would not show up there; none is cited by 59/26, and the Constitutional Court of "
    "Republika Srpska's search form does not answer automated requests, so none was looked up there.",
    "Sources. The text is the Assembly's adopted Latin text (narodnaskupstinars.net, law page 'Zakon o srednjem "
    "obrazovanju i vaspitanju', gazette 41/18, dated 25.05.2018), a legacy Word .doc whose paragraph numbers '(1)' and "
    "item numbers '1)' are typed into its text (none had to be restored). No copy of the 41/18 gazette page was found "
    "(the gazette needs a login, vladars.net is unreachable). The text was checked word by word against the Cyrillic "
    "text the Ministry of Education and Culture posted as 'Zakon o srednjem obrazovanju verzija za sl glasnik NS' (by "
    "its name the National Assembly's version for the gazette; 71 pages; vladars.net, Wayback Machine snapshot of 12 July 2018): after "
    "transliteration, ignoring whitespace, hyphens, case and punctuation, the texts are the same word for word, every "
    "paragraph and item number included (the only differences are 7 compounds such as 'obrazovno-vaspitnog' that the "
    "PDF breaks at a line end). That copy is not the gazette page itself. Punctuation was not compared. 'python3 "
    "scripts/corpus/rs_education.py --compare' prints every word difference.",
    "Language as published: ijekavian. Articles have no titles; the chapter titles 'GLAVA …' are recorded as 'part'. "
    "Articles whose paragraphs the source does not number (čl. 1, 3–6, 11, 14, 30, 36, 53, 66, 74, 92, 101, 134, 140, "
    "148, 160, 162, 169, 170, 173–179) have one paragraph each.",
]

ACTS = [
    {
        "slug": "zakon-o-visokom-obrazovanju",
        "title": "Zakon o visokom obrazovanju",
        "gazette": "Službeni glasnik Republike Srpske 67/20, 107/24",
        "base": {"act": "67/20", "url": ASSEMBLY + "Zakon%20o%20visokom%20obrazovanju%20...lat__la.zip",
                 "file": "Zakon_o_visokom_obrazovanju_lat_la.zip"},
        "title_above": True,
        # The gazette pages: the act's text runs from `start` to `end`; `drop` removes the issue's masthead, which
        # the PDF draws inside čl. 4.
        "gazette_pages": {
            "67/20": {"url": "https://www.pravni.ues.rs.ba/Download/1._Zakon_o_vis_obrazovanju_67_20.pdf",
                      "file": "1_Zakon_o_vis_obrazovanju_67_20.pdf",
                      "start": "ЗАКОН\nО ВИСОКОМ ОБРАЗОВАЊУ", "end": "Број: 02/1-021-600/20",
                      "drop": [("СЛУЖБЕНИ ГЛАСНИК\n", "\nЖиро рачуни:")]},
            "107/24": {"url": "https://unibl.org/uploads/files/strane/zakoni_i_interni_propisi/Sl.glasnik.107.24.pdf",
                       "file": "Sl.glasnik.107.24.pdf",
                       "start": "ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О ВИСОКОМ", "end": "Број: 02/1-021-1409/24"},
        },
        "amendments": [
            {"act": "107/24", "url": ASSEMBLY + "lat_zakon_o_izmj_i_dop_zak_o_visokom_obrazovanju_hp_la.zip",
             "file": "lat_zakon_o_izmj_i_dop_zak_o_visokom_obrazovanju_hp_la.zip", "end": "Broj: 02/1-021-1409/24"},
        ],
        # Where the Assembly's adopted text of 67/20 words a provision differently from the gazette page, the gazette
        # is followed (amend.py edits, applied before the amendments).
        "corrections": [
            {"op": "replace", "article": "čl. 6", "paragraph": 2, "old": "1) slobody istraživanja",
             "new": "1) slobodu istraživanja"},
            {"op": "replace", "article": "*", "word": True, "old": "ESTS", "new": "ECTS", "count": 29},
            {"op": "replace", "article": "čl. 15", "paragraph": 5, "old": "Vodičem za korištenje",
             "new": "Vodičem za korišćenje"},
            {"op": "replace", "article": "čl. 70", "paragraph": 2, "old": "Vodičem za korištenje",
             "new": "Vodičem za korišćenje"},
            {"op": "replace", "article": "čl. 32", "paragraph": 2, "old": "(2) U cilju komercijalizacije",
             "new": "(2) S ciljem komercijalizacije"},
            {"op": "replace", "article": "čl. 130", "paragraph": 1, "old": "donesenih u cilju izvršenja",
             "new": "donesenih s ciljem izvršenja"},
            {"op": "replace", "article": "čl. 34", "paragraph": 6, "old": "iskorištavanja djeteta",
             "new": "iskorišćavanja djeteta"},
            {"op": "replace", "article": "čl. 66", "paragraph": 1, "old": "iskorištavanja djeteta",
             "new": "iskorišćavanja djeteta"},
            {"op": "replace", "article": "čl. 86", "old": "od čl. 81. do čl. 85.", "new": "od člana 81. do člana 85."},
            {"op": "replace", "article": "čl. 130", "paragraph": 2, "old": "propisima ovlašten,",
             "new": "propisima ovlašćen,"},
        ],
        "notes": [
            "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid), so "
            "the text is the original act (Službeni glasnik Republike Srpske 67/20, 10 July 2020, in force on the eighth "
            "day after publication) with the Zakon o izmjenama i dopunama Zakona o visokom obrazovanju (107/24, 12 "
            "December 2024, in force on the eighth day after publication, 30 articles) applied by hand (MH-240), as "
            "recorded edit by edit in scripts/corpus/amendments/rs-zakon-o-visokom-obrazovanju.json and rebuilt by "
            "scripts/corpus/rs_education.py.",
            "No other amendment: the National Assembly's list of adopted laws (full-text filter 'visokom obrazovanju', "
            "checked 2026-12-13) shows 107/24 as the only amending law after 67/20 (the earlier entries amend the "
            "previous Zakon o visokom obrazovanju, 73/10 … 40/20, which 67/20 čl. 151 repealed); 107/24 čl. 1 cites the "
            "act as 'broj 67/20' alone, and a commercial consolidation (paragraf.ba, used only to look for amendments) "
            "lists '67/2020 i 107/2024'. No decision of the Constitutional Court of Republika Srpska or of BiH on this act "
            "was found (the RS court's search form did not answer automated requests; the BiH court's decision U-21/23, "
            "Službeni glasnik BiH 9/24, concerns the RS Zakon o obezbjeđenju kvaliteta u visokom obrazovanju, not this act).",
            "Sources. The text is the Assembly's adopted Latin text of each law (narodnaskupstinars.net, law pages "
            "'Zakon o visokom obrazovanju', gazette 67/20, and 'Zakon o izmjenama i dopunama Zakona o visokom "
            "obrazovanju', gazette 107/24). Its paragraph numbers '(1)', item numbers '1)' and sub-item numbers '1.' are "
            "Word list numbering in the DOCX, written into the text by fetch_act.py --word-numbering; they run without a "
            "gap in every article and match the provisions 107/24 cites (e.g. čl. 81 st. 1 t. 1 podt. 2). Both laws were "
            "checked word by word against their gazette pages (Cyrillic edition, text layer): 67/20 as posted by the "
            "Faculty of Law of the University of East Sarajevo (pravni.ues.rs.ba), 107/24 as posted by the University of "
            "Banja Luka (unibl.org); both are copies of the gazette issue's pages, the gazette's own site needs a login.",
            "Checked against the 67/20 gazette page: after transliteration, ignoring whitespace, hyphens, case and "
            "punctuation, the texts differ only in the words corrected here to the gazette's wording: 'slobody' → "
            "'slobodu' (čl. 6 st. 2 t. 1), 'korištenje' → 'korišćenje' (čl. 15 st. 5, 70 st. 2), 'U cilju' / 'u cilju' → "
            "'S ciljem' / 's ciljem' (čl. 32 st. 2, 130 st. 1), 'iskorištavanja' → 'iskorišćavanja' (čl. 34 st. 6, 66 "
            "st. 1), 'od čl. 81. do čl. 85.' → 'od člana 81. do člana 85.' (čl. 86), 'ovlašten' → 'ovlašćen' (čl. 130 st. "
            "2 t. 13) and 'ESTS' → 'ECTS' (29 times, čl. 15, 16, 22–25, 75, 81, 83–85). The gazette prints the abbreviation "
            "'ECTS' (defined in čl. 15 st. 1) in Latin letters in 14 places and in the other 29 with Cyrillic letters that "
            "look the same ('ЕСТS', 'EСТS', 'ЕCТS', 'ECТS': Cyrillic Е, С, Т mixed with Latin letters); the Assembly's "
            "Latin text transliterated those to 'ESTS'; read as 'ECTS'. Punctuation "
            "was not compared. Hyphenated compounds ('naučno-nastavna', 'umjetničko-nastavna') keep the Assembly's "
            "hyphen: the gazette breaks these words at its line ends, where a hyphen cannot be told from a line-end "
            "hyphen. 'python3 scripts/corpus/rs_education.py --compare' prints every word difference.",
            "Checked against the 107/24 gazette page: every paragraph, item and word that 107/24 inserts appears in both "
            "the Assembly's adopted text and the gazette page (in čl. 18, the new čl. 75, the gazette prints 'ECTS' twice "
            "with Cyrillic look-alike letters, read as 'ECTS'). The adopted text and the gazette page differ only in 'dodaje se zapeta' / "
            "'додају се запета' in the amending sentence of čl. 25.",
            "How 107/24 was read: čl. 7, 20 and 23 put the number '(1)' before the single paragraph of čl. 41, 81 and 100 "
            "and then add paragraphs. Where 107/24 renumbers paragraphs ('Dosadašnji st. 3, 4, 5. i 6. postaju st. 4, 5, "
            "6. i 7.'; čl. 40, 62, 64, 69, 74 and 103 of the act) the numbers '(N)' are changed. čl. 18 replaces the "
            "whole of čl. 75; its title 'Uslovi za upis naredne godine studija' stays. čl. 20 changes 'naučnim časopisima "
            "i zbornicima' in podtačka 2 of t. 1), 2) and 3) of čl. 81 st. 1 and deletes 'u nastavi' in podtačka 1 of "
            "t. 2) and 3); each edit finds its podtačka by the words around the change. čl. 11 (čl. 61 st. 2) and čl. 25 "
            "(čl. 104 st. 4) make two additions each; they are recorded as two edits.",
            "Cross-references to renumbered paragraphs are changed only where 107/24 says so (čl. 62 st. 6, 103 st. 6, 123 "
            "st. 1, 5 and 6). Two are left pointing at a paragraph that now says something else, kept as published: čl. 131 "
            "st. 1 t. 8) fines a failure to submit the estimate of funds 'u skladu sa članom 69. stav 5.', but that "
            "estimate is now čl. 69 st. 4 (st. 5 is the report on enrolled students), and čl. 135 cites 'standarda za "
            "akreditaciju … iz člana 40. stav 3.', but 107/24 deleted that paragraph and čl. 40 st. 3 is now 'Javne "
            "isprave mogu izdavati samo akreditovane visokoškolske ustanove.'",
            "Language as published: ijekavian throughout. Kept as published: the article titles stand above 'Član N.' "
            "and are recorded as 'heading'; seven are printed over two lines and are joined by a space (čl. 33, 41, 81, 82, "
            "83, 85, 125). Articles whose paragraphs the source does not number (čl. 1, 3, 4, 12, 22, 23, 43, 44, 82, 83, 85, 86, "
            "88, 89, 93, 117, 133, 135–137, 141–143, 146–148, 151, 152) have one paragraph each.",
        ],
    },
    {
        "slug": "zakon-o-osnovnom-vaspitanju-i-obrazovanju",
        "title": "Zakon o osnovnom vaspitanju i obrazovanju",
        "gazette": "Službeni glasnik Republike Srpske 81/22, 59/26",
        "base": {"act": "81/22", "url": ASSEMBLY + "lat%20Zakon%20o%20osnovnom%20vaspitanju%20i%20obrazovanju_la.zip",
                 "file": "lat_Zakon_o_osnovnom_vaspitanju_i_obrazovanju_la.zip"},
        # The adopted text is a legacy .doc: its Word list numbers ("1)", some "(2)") are not in the text and are
        # taken from the gazette page (restore_labels).
        "labels_from_gazette": True,
        "gazette_pages": {
            # Copy of the 81/22 issue's pages posted by JU OŠ "Branko Radičević" Banja Luka, read from the Wayback
            # Machine (the school's file is gone).
            "81/22": {"url": "https://web.archive.org/web/20251007150542id_/https://www.brankoradicevic.com/uploads/"
                             "5/9/1/8/5918968/zakon-o-osnovnom-obrazovanju-2022.pdf",
                      "file": "zakon-o-osnovnom-obrazovanju-2022.pdf",
                      "start": "ЗАКОН\nО ОСНОВНОМ ВАСПИТАЊУ И ОБРАЗОВАЊУ", "end": "Број: 02/1-021-673/22",
                      "drop": [("СЛУЖБЕНИ ГЛАСНИК\n", "\nЖиро рачуни:")]},
        },
        "amendments": [
            # No gazette page of 59/26 was found; the inserted text is checked against the adopted text only.
            {"act": "59/26", "url": "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/"
                                    "javna_rasprava/Zak%20o%20izmj%20i%20dop%20Zak%20o%20osnovnom%20vaspit_0.zip",
             "file": "Zak_o_izmj_i_dop_Zak_o_osnovnom_vaspit_0.zip", "end": "Broj: 02/1-021-797/26"},
        ],
        "corrections": [],
        "notes": NOTES_OSNOVNO,
    },
    {
        "slug": "zakon-o-srednjem-obrazovanju-i-vaspitanju",
        "title": "Zakon o srednjem obrazovanju i vaspitanju",
        "gazette": "Službeni glasnik Republike Srpske 41/18 (original; 35/20, 92/20, 55/23 and 59/26 not applied)",
        "base": {"act": "41/18", "url": ASSEMBLY + "Zakon%20o%20srednjem%20obrazovanju%20i%20vaspitanju_la.zip",
                 "file": "Zakon_o_srednjem_obrazovanju_i_vaspitanju_la.zip"},
        # No copy of the 41/18 gazette page was found. The check is against the Cyrillic text the Ministry of
        # Education and Culture posted as the version sent to the gazette ("verzija za Sl. glasnik"), read from
        # the Wayback Machine (vladars.net is unreachable).
        "gazette_pages": {
            "41/18": {"url": "https://web.archive.org/web/20180712193529id_/http://www.vladars.net:80/sr-SP-Cyrl/"
                             "Vlada/Ministarstva/mpk/Documents/Zakon%20o%20srednjem%20obrazovanju%20verzija%20za%20"
                             "sl%20glasnik%20NS.pdf",
                      "file": "Zakon_o_srednjem_obrazovanju_verzija_za_sl_glasnik_NS.pdf",
                      "start": "ЗАКОН\nО СРЕДЊЕМ ОБРАЗОВАЊУ И ВАСПИТАЊУ", "end": "Број: 02/1-021-137/18"},
        },
        # 35/20 (Uredba sa zakonskom snagom o izmjeni i dopunama Zakona o srednjem obrazovanju i vaspitanju) could
        # not be read; 92/20, 55/23 and 59/26 renumber what it inserted. None is applied until its text is found.
        "amendments": [],
        "corrections": [],
        "notes": NOTES_SREDNJE,
    },
]


def folder(act: dict) -> Path:
    return ROOT / "corpus" / "rs" / act["slug"]


def fetch(act: dict, source: dict, offline: bool) -> bytes:
    path = folder(act) / "raw" / source["file"]
    if offline:
        return path.read_bytes()
    request = urllib.request.Request(source["url"], headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=180) as response:
        raw = response.read()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def gazette_text(act: dict, key: str, offline: bool) -> str:
    """The act's text on its gazette page, Cyrillic, without the issue's masthead. Lines "Члан N." are protected
    from pdf_text.py's header detection, which drops some of them at the top of a column (81/22)."""
    from pdf_text import pdf_lines  # noqa: PLC0415
    page = act["gazette_pages"][key]
    text = "\n".join(pdf_lines(fetch(act, page, offline), ARTICLE))
    text = text[text.index(page["start"]):text.index(page["end"])]
    for start, end in page.get("drop", []):
        i = text.index(start)
        j = text.index("\n", text.index(end, i) + len(end))
        text = text[:i] + text[j:]
    return text


def as_latin(text: str) -> str:
    """Latin script; 'ECTS' typed with Cyrillic look-alike letters (the gazette mixes 'Е', 'С', 'Т' with Latin
    letters: 'ЕСТS', 'EСТS', …) is read as 'ECTS'."""
    return latin(re.sub(r"(?<!\w)[ЕE][СC][ТT][СSЅ](?!\w)", "ECTS", text))


def words(text: str) -> list[str]:
    return re.findall(r"\w+", as_latin(text).casefold())


def squeeze(text: str) -> str:
    """Latin, lower case, without whitespace, hyphens, dashes, quotation marks and the PDF's 'fi' ligature."""
    return re.sub(r"[\s\-–—­„“”\"']", "", as_latin(text).replace("ﬁ", "fi")).casefold()


def act_words(articles: list[dict], title: str) -> tuple[list[str], list[str]]:
    """The act's words in reading order (title, division titles, article titles, headings, text) and, for each
    word, the article it belongs to."""
    out, where, parts = words(title), [""] * len(words(title)), set()
    for a in articles:
        text = ""
        if a.get("part") and a["part"] not in parts:
            parts.add(a["part"])
            text = a["part"] + " "
        number = a["article"].removeprefix("čl. ")
        text += f"{a.get('heading', '')} Član {number}. " + " ".join(a["paragraphs"])
        w = words(text)
        out += w
        where += [a["article"]] * len(w)
    return out, where


def differences(articles: list[dict], title: str, gazette: str, everything: bool = False) -> list[str]:
    """Word differences between the articles and the gazette page; unless everything, those that vanish without
    whitespace and hyphens (words the PDF splits or joins at line ends) are left out."""
    ours, where = act_words(articles, title)
    theirs = words(gazette)
    out = []
    for op, i1, i2, j1, j2 in difflib.SequenceMatcher(None, ours, theirs, autojunk=False).get_opcodes():
        if op == "equal":
            continue
        a, b = " ".join(ours[i1:i2]), " ".join(theirs[j1:j2])
        if not everything and squeeze(a) == squeeze(b):
            continue
        out.append(f"{where[min(i1, len(where) - 1)]}: {a or '∅'} | gazette: {b or '∅'}")
    return out


LABEL = re.compile(r"^(\(\d+\)|\d+\)|\d+\.|[a-zа-шђјљњћџ]\))\s+")
HEADING = re.compile(r"^Član \d+[a-z]?\.$")


def restore_labels(lines: list[str], gazette: str) -> tuple[list[str], int]:
    """Puts the paragraph and item numbers ("(2)", "1)", "1.", "a)") that a legacy .doc keeps as Word list numbering,
    outside its text, back in front of the lines: each line of the act is matched, in order, with a numbered line of
    the gazette page that starts with the same words (Latin, whitespace and hyphens ignored; within the next 40
    numbered lines), and an unnumbered line takes that line's number. A number the line already has must be the
    gazette's. Returns the lines and the count of numbers put back; differences() then checks every word and number
    against the gazette page."""
    numbered = [(latin(m.group(1)), squeeze(line[m.end():]))
                for line in gazette.split("\n") for m in [LABEL.match(line)] if m]
    out, at, restored = [], 0, 0
    for line in lines:
        if not line.strip() or HEADING.match(line):
            out.append(line)
            continue
        own = LABEL.match(line)
        text = squeeze(line[own.end():] if own else line)
        hit = None
        for k in range(at, min(at + 40, len(numbered))):
            theirs = numbered[k][1]
            n = min(len(text), len(theirs), 80)
            if (n >= 15 and text[:n] == theirs[:n]) or (len(text) >= 3 and text == theirs):
                hit = k
                break
        if hit is None:
            out.append(line)
            continue
        at = hit + 1
        label = numbered[hit][0]
        if own and own.group(1) != label:
            raise SystemExit(f"number {own.group(1)!r} where the gazette has {label!r}: {line[:60]!r}")
        out.append(line if own else f"{label} {line}")
        restored += 0 if own else 1
    return out, restored


def added_text(edit: dict) -> list[str]:
    """The words an edit puts into the act, to be found in the amending law."""
    if edit["op"] in ("insert_paragraph", "replace_paragraph"):
        return [edit["text"]]
    if edit["op"] == "insert_article":
        new = edit["article"]
        return [t for t in [new.get("heading", "")] if t] + new["paragraphs"]
    if edit["op"] == "replace":
        old, new = edit["old"], edit["new"]
        i = 0
        while i < min(len(old), len(new)) and old[i] == new[i]:
            i += 1
        j = 0
        while j < min(len(old), len(new)) - i and old[-1 - j] == new[-1 - j]:
            j += 1
        # a punctuation mark the amending law states in words ("dodaje se zapeta i riječi: …") is not looked up
        return [new[i:len(new) - j].strip(" .,;")]
    return []


def check_insertions(edits: list[dict], sources: dict[str, list[str]]) -> list[str]:
    """Every inserted paragraph and every word added by a replacement must appear in each text of its amending law
    (sources: act -> [adopted text, gazette text]). Paragraph numbers '(N) ' and additions shorter than four
    letters (a renumbering, a deleted word) are not looked up."""
    problems = []
    squeezed = {act: [squeeze(t) for t in texts] for act, texts in sources.items()}
    for edit in edits:
        act = edit["by"].split()[0]
        for text in added_text(edit):
            bare = re.sub(r"^\(\d+\)\s*", "", text)
            if len(re.sub(r"\W", "", bare)) < 4:
                continue
            for name, source in zip(("adopted text", "gazette page"), squeezed[act]):
                if squeeze(bare) not in source:
                    problems.append(f"{edit['by']}: not in the {name} of {act}: {text[:70]!r}")
    return problems


def build(act: dict, offline: bool, compare: bool) -> None:
    base = folder(act)
    raw = fetch(act, act["base"], offline)
    gazette = gazette_text(act, act["base"]["act"], offline)
    lines = lines_of(raw, act["base"]["file"], "", word_numbering=True)
    restored = 0
    if act.get("labels_from_gazette"):
        lines, restored = restore_labels(lines, gazette)
    articles = split_articles(lines, title_above=act.get("title_above", False))

    if compare:
        print("\n".join(differences(articles, act["title"], gazette, everything=True)))
    corrections = [dict(e, by=f"{act['base']['act']} gazette") for e in act["corrections"]]
    amend.apply(articles, corrections)
    left = differences(articles, act["title"], gazette)
    if left:
        raise SystemExit(f"{act['slug']}: the adopted text differs from the gazette page:\n  " + "\n  ".join(left))

    edit_list = HERE / "amendments" / f"rs-{act['slug']}.json"
    edits = json.loads(edit_list.read_text(encoding="utf8")) if act["amendments"] else []
    sources = {}
    for amendment in act["amendments"]:
        adopted = "\n".join(lines_of(fetch(act, amendment, offline), amendment["file"], "", word_numbering=True))
        adopted = adopted[:adopted.index(amendment["end"])]
        sources[amendment["act"]] = [adopted]
        if amendment["act"] in act["gazette_pages"]:
            sources[amendment["act"]].append(gazette_text(act, amendment["act"], offline))
    problems = check_insertions(edits, sources)
    if problems:
        raise SystemExit(f"{act['slug']}: inserted text not found:\n  " + "\n  ".join(problems))
    try:
        log = amend.apply(articles, edits)
    except amend.EditError as e:
        raise SystemExit(f"{act['slug']}: {e}")
    sequence = check_sequence(articles)
    if sequence:
        raise SystemExit(f"{act['slug']}: irregular article sequence after the amendments: {sequence}")

    checked = ("in the amending law's adopted text and gazette page"
               if all(a["act"] in act["gazette_pages"] for a in act["amendments"])
               else "in the amending law's adopted text, and in its gazette page where one was found")
    meta = {
        "title": act["title"],
        "jurisdiction": "rs",
        "rank": "law",
        "gazette": act["gazette"],
        "source_urls": ([act["base"]["url"]] + [a["url"] for a in act["amendments"]]
                        + [p["url"] for p in act["gazette_pages"].values()]),
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": act["notes"] + [
            (f"{restored} paragraph and item numbers taken from the gazette page, " if restored else "")
            + (f"{len(corrections)} corrections to the gazette's wording and {len(log)} edits of the amending laws "
               f"applied by scripts/corpus/rs_education.py (amend.py); every inserted text was found {checked}."
               if act["amendments"] else
               f"{len(corrections)} corrections to the wording of the copy it was checked against, and no amending law, "
               "applied by scripts/corpus/rs_education.py.")],
    }
    base.mkdir(parents=True, exist_ok=True)
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with open(base / "articles.jsonl", "w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{base.relative_to(ROOT)}: {meta['articles']} articles after {restored} restored numbers, "
          f"{len(corrections)} corrections and {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS], help="build one act")
    parser.add_argument("--compare", action="store_true", help="print every word difference from the gazette page")
    args = parser.parse_args()
    for act in ACTS:
        if not args.only or act["slug"] == args.only:
            build(act, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
