#!/usr/bin/env python3
"""Ingests the public procurement laws (roadmap phase 4, public procurement sweep, stage 1; MH-110).

  python3 scripts/corpus/procurement.py [--offline] [--only KEY]

  state-procurement  Zakon o javnim nabavkama (state): the 39/14 act page of Službeni glasnik BiH on sluzbenilist.ba
                     with 59/22 and 50/24 (their act pages) applied by amend.py.
  state-concessions  Zakon o koncesijama Bosne i Hercegovine (32/02): the Concessions Commission of BiH's copy on its
                     2007 site (koncesijebih.ba, Wayback Machine), with 56/04 (the Commission's PDF) applied (MH-305).
  fbih-concessions   Zakon o koncesijama (FBiH, 40/02): the Government of FBiH's old register (fbih_register.py), with
                     the Zakon o dopunama 61/06 (same register) applied (MH-305).
  brcko-concessions  Zakon o koncesijama u Brčko distriktu Bosne i Hercegovine (39/25): the Assembly's PDF from its
                     register; it repealed the law of 2006 (41/06, 19/07, 02/08) (MH-306).
  rs-concessions     Zakon o koncesijama (RS, 59/13): built by rs_education.build (RS_ACTS), as the RS registration law
                     is in company.py: the National Assembly's adopted text checked word by word against the 59/13
                     gazette page (vladars.rs, Wayback Machine), with 16/18, 70/20 and 111/21 applied by amend.py
                     (MH-306), each checked against its gazette page (70/20 and 111/21: the RS Ministry of Energy and
                     Mining's copies, vladars.net, Wayback Machine; 111/21 a scan, transcribed; MH-310). --compare
                     prints every word difference from the gazette.

Why not the Parliamentary Assembly's unofficial consolidated text (parlament.ba, 'Neslužbeni prečišćeni tekst (juli
2024.)', lawId=1216): its PDF marks the text of each amending act by its type face, and its text layer still holds
text that 59/22 deleted (čl. 32 st. 6, čl. 39 st. 3, čl. 41 st. 3, čl. 55, čl. 56 st. 5, čl. 98 st. 3, čl. 107 and the
words 'Dio B' in čl. 8, 18, 98, 101, 111), presumably printed struck through, which a text layer cannot show. So the
law is rebuilt from the gazette text, and the consolidation was used only as a cross-check (MH-110: after the rebuild
every remaining difference was one of those deletions, a reading noted in meta.json, or a slip of the consolidation).

The amending acts' edits are in scripts/corpus/amendments/<jurisdiction>-<slug>.json; every inserted text is checked
against the amending act's page (labour_bylaws.apply_amendments). The annexes are not ingested (see the notes).
--offline re-splits the originals already downloaded to corpus/<jurisdiction>/<slug>/raw/.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fetch_act import ROOT, check_sequence, count_articles, split_articles  # noqa: E402
from tax import brcko_page, brcko_url  # noqa: E402
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import rs_education  # noqa: E402

SL = "https://www.sluzbenilist.ba/page/akt/"
PARLAMENT = "https://www.parlament.ba/law/"
KKBIH = "https://koncesijebih.ba/"
KKBIH_2007 = "https://web.archive.org/web/{}id_/http://www.koncesijebih.ba:80/home/index.php?option=com_content&task=view&id={}&Itemid=30"
FBIH_REGISTER = fbih_register.BASE

STATE_CONCESSIONS_NOTES = [
    "Law of the Parliamentary Assembly of BiH (House of Representatives 16 September 2002, House of Peoples 30 September "
    "2002; PS BiH broj 86/02), Službeni glasnik BiH 32/02 (7 November 2002); in force on the eighth day after "
    "publication, and to be published in the gazettes of the entities and of Brčko District too (čl. 36). It ended the "
    "application of the Zakon o koncesijama, Službeni list SR BiH 27/91 (čl. 32 st. 4). It governs concessions in "
    "sectors of state competence and those whose concession good extends over both entities (čl. 1 st. 2); the "
    "entities' own concession laws govern the rest (FBiH: fbih/zakon-o-koncesijama).",
    "Text: Službeni glasnik BiH 32/02 has no free act text or issue PDF on sluzbenilist.ba (2002). The text taken is "
    "the copy the Komisija za koncesije Bosne i Hercegovine (the state body this law establishes, čl. 5) posted on its "
    "own site in 2007, read from the Wayback Machine (www.koncesijebih.ba/home/, snapshot 4 September 2007): retyped "
    "HTML, Bosnian version, headed by the gazette's page header 'Četvrtak, 7.novembra 2002. SLUŽBENI GLASNIK BiH Broj "
    "32 - Strana 1221'. It was compared word by word with the PDF the Commission posts today (koncesijebih.ba, 'Pravni "
    "okvir', retyped in Word in December 2024): they differ only in that the PDF drops 'Član' before '36.' and prints "
    "'86/'02' for '86/02'. Neither is a gazette page.",
    "Not an official consolidated text: 32/02 with the Zakon o izmjeni Zakona o koncesijama Bosne i Hercegovine 56/04 "
    "(Parliamentary Assembly, 4 and 23 November 2004, PSBiH broj 117/04; Službeni glasnik BiH 56/04 of 15 December "
    "2004; in force on the eighth day after publication) applied by scripts/corpus/procurement.py (amend.py, 1 edit). "
    "56/04 is taken from the Commission's PDF (Bosnian version: 'Vijeće ministara'); the Commission's 2007 page of it "
    "prints the Serbian version ('Savjet ministara', 'objaviće'), otherwise the same.",
    "Reading of 56/04: čl. 1 replaces čl. 31 st. 2 ('mijenja se i glasi'); the new paragraph is taken as quoted, "
    "'\"2. Predsjedavajućeg … u skladu sa članom 8. stav 1. Zakona\".', so it ends without a full stop (the stop after "
    "the closing quotation mark ends the amending sentence).",
    "Amendments: the act lists of Službeni glasnik BiH 2002–2026 (gazette_toc.py --match KONCESIJ, read 2026-12-15, "
    "MH-305) list no law amending this act other than 56/04; the other hits are appointments to the Commission, its "
    "rules (Poslovnik 75/06, Pravilnik o registru ugovora o koncesijama 55/12), the Dokument o politici dodjele "
    "koncesija (82/06) and decisions of the Council of Ministers. The Commission's legal page (2007, 2022 and today) "
    "and its report for 2024 also list 32/02 and 56/04 only. A bill to amend the law (Prijedlog zakona o izmjenama i "
    "dopunama Zakona o koncesijama BiH, filed 8 June 2006, parlament.ba lawId=1060) was not adopted (House of Peoples, "
    "30 July 2007). Issues whose page lists no act and whose PDF was not conclusive are not covered (gazette_toc.py "
    "prints them; 0 to 13 a year).",
    "Kept as published: čl. 4 st. 3 'između Bosne i Hercegovine i/ili Republike Srpske' (the Federation is not "
    "named); čl. 11 st. 2 'čine sredstava'; čl. 19 st. 1 tač. d) 'način rješavanja' and tač. e) 'u unutrašnjoj "
    "organizaciji'; čl. 26 st. 1 tač. i) ends with a full stop inside the list; čl. 24 st. 4 has no full stop.",
]
FBIH_CONCESSIONS_NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 40/02; in force on the eighth day "
    "after publication (čl. 41). It governs concessions in matters of the Federation's exclusive competence (čl. 1); "
    "cantons were to pass their own concession laws within six months (čl. 40), and the state Zakon o koncesijama "
    "Bosne i Hercegovine (state/zakon-o-koncesijama-bosne-i-hercegovine) governs concessions of state competence.",
    "Text: Službene novine FBiH of 2002 and 2006 have no free act text on sluzbenilist.ba. The text taken is the "
    "Government of FBiH's old register of laws (fbihvlada.gov.ba/bosanski/zakoni/2002/zakoni/37_bos.htm, Bosnian; "
    "scripts/corpus/fbih_register.py), its copy of the law as published, not a gazette page. The register also has a "
    "Croatian version (37_hrv.htm), not used. The act prints no paragraph numbers; the amending act and the law's own "
    "references ('stav 3. ovog člana', 'st. 4., 5. i 7') count paragraphs by position, as here.",
    "Not an official consolidated text: 40/02 with the Zakon o dopunama Zakona o koncesijama, Službene novine "
    "Federacije BiH 61/06 (register 2006/zakoni/41bos.htm; in force on the day after publication, its čl. 6), applied "
    "by scripts/corpus/procurement.py (amend.py, 6 edits). It adds the procedure for a concession whose good lies "
    "wholly or mainly in one municipality (čl. 5 st. 4: the Government decides with the prior consent of the "
    "municipal council; čl. 9: the Commission then sits with nine members, two of them from the council's list).",
    "Readings of 61/06: čl. 2 says it adds 'novi st. 3., 4. i 5.' to čl. 9, but its quoted text (Bosnian and "
    "Croatian versions of the register alike) prints two paragraphs ('Kada se pokreće … predmet koncesije.' and "
    "'Lista općinskog vijeća …'); they are kept as two (st. 3, 4), as printed; whether the gazette breaks the first "
    "after '… broji devet članova.' could not be checked. Inserted text is taken as quoted, without the full stop that "
    "follows the closing quotation mark ('»'.): čl. 5 st. 4, čl. 9 st. 4 ('… st. 4., 5. i 7'), čl. 12 st. 4 end "
    "without one. čl. 4 deletes the full stop at the end of čl. 15 st. 1 and adds 'i budžetima općina iz kojih su "
    "imenovani promjenljivi članovi', so that paragraph ends without one too. čl. 5 inserts the indent '-utvrđuje "
    "način donošenja odluka komisije …' after the second indent of čl. 21 st. 1 (written '- utvrđuje', a space after "
    "the dash; it ends with a full stop and is a verb phrase in a list of the matters the rules cover: as printed).",
    "Amendments: the Government's register lists no other law amending this act in 2002–2018 (fbih_register.py list, "
    "MH-305). The act lists of Službene novine FBiH on sluzbenilist.ba, 2002–2026 (gazette_toc.py --match KONCESIJ, read "
    "2026-12-15, MH-305) list 40/02 (21 August 2002) and 61/06 (16 October 2006) and no other law amending it; the "
    "other hits are concession decisions, appointments to the Commission, and working groups on a new or amended law "
    "(3/08, 10/09, 68/15, and 46/26 of 19 June 2026 for a new Zakon o koncesijama Federacije BiH). Issues 2012/072, "
    "2018/090, 2019/059, 2019/061, 2022/004 and 2022/005 list no act and their PDFs were not conclusive (not covered).",
    "Kept as published: 'uvjetia' (čl. 2), 'turitički' (čl. 3), 'usaglašavaju uvjeti' (čl. 5 st. 2), 'Predsjednik "
    "zamjenik predsjednika' (čl. 10 st. 3), 'Parlamenu' (čl. 15 st. 4), 'djelatnosi' (čl. 34 st. 2), 'pema' and "
    "'dodjeljena' (čl. 29 st. 3), 'bogatstvo,dobro' (čl. 38); čl. 8 st. 2 ends without a full stop. Paragraph numbers "
    "in the 61/06 text and the law's references are by position (see above).",
]
BRCKO_CONCESSIONS_NOTES = [
    "Law of the Assembly of Brčko District, adopted on 29 October 2025 (19th regular session; Broj: 01-02-2022/25), "
    "published in Službeni glasnik Brčko distrikta BiH 39/25 (register file '01B39-25'; the issue's date was not read: "
    "the gazette is not on a free official site); in force on the eighth day after publication (čl. 66 st. 1). It "
    "repeals the Zakon o koncesijama Brčko distrikta Bosne i Hercegovine 41/06, 19/07 and 02/08 (čl. 66 st. 2), which "
    "MH-306 named as the act to ingest; the earlier law and its amendments are not ingested, as they no longer apply "
    "(procedures begun under it are finished under it, čl. 64 st. 1). The grantor is the Government of Brčko District "
    "(čl. 2 tač. a, čl. 4).",
    "Text: the Assembly's PDF of the law as adopted (skupstinabd.ba, laws register, folder 'Zakon o koncesijama'), with "
    "a text layer. The Assembly's letterhead and the enacting clause above the title, and the signature, are left out. "
    "No other copy was found to check it against. Not consolidated: it has no amending act.",
    "Kept as published: 'ureduju' / 'ureduje' for 'uređuju' / 'uređuje' (čl. 31 st. 1, čl. 55, čl. 57); čl. "
    "6 st. 1 'Ovaj zakon se ne primjenjuje;' and čl. 62 st. 1 '… pravno lice, ako;' (a semicolon for the colon that "
    "opens a list); čl. 62 st. 1 tač. a) ends with ':'; čl. 47 st. 4 ends with a comma.",
    "The Assembly's register (folder 'Zakon o koncesijama', checked 2026-12-15) holds this law only and no amending act; "
    "the Brčko gazette's act lists are not on a free official site, so that is the only check.",
]

ACTS = {
    "state-procurement": {
        "jurisdiction": "state",
        "slug": "zakon-o-javnim-nabavkama",
        "title": "Zakon o javnim nabavkama",
        "gazette": "Službeni glasnik BiH 39/14, 59/22, 50/24",
        "url": SL + "J6bozIhqbMs=",
        "start": "O JAVNIM NABAVKAMA",
        "end": "Broj 01,02-02-1-59/13",
        "amendments": [
            {"act": "59/22", "file": "59-22.html", "url": SL + "WSYn8ifsOUI="},
            {"act": "50/24", "file": "50-24.html", "url": SL + "AdO1PKmvmUk="},
        ],
        "also": [PARLAMENT + "LawDetails?lawId=1216"],
        "notes": [
            "Law of the Parliamentary Assembly of BiH, Službeni glasnik BiH 39/14 (adopted by the House of Representatives "
            "on 13 March 2014 and the House of Peoples on 29 April 2014); in force on the eighth day after publication, "
            "applied six months later (čl. 125). It repealed the Zakon o javnim nabavkama Bosne i Hercegovine 49/04 … "
            "87/13 (čl. 124). Under čl. 125 st. 2 it is also published in the gazettes of the entities and of Brčko "
            "District: it binds the contracting authorities of every level (čl. 4, 5), so FBiH, RS and Brčko have no "
            "public procurement law of their own.",
            "Text: the act pages of Službeni glasnik BiH on sluzbenilist.ba (free HTML) of 39/14 and of the two amending "
            "laws, the Zakon o izmjenama i dopunama Zakona o javnim nabavkama 59/22 (Parliamentary Assembly, 27 July and "
            "29 August 2022) and 50/24 (19 July 2024). sluzbenilist.ba says each of the three acts 'was not entered in "
            "Bosnian' ('Ovaj akt nije unešen na bosanskom jeziku'); the Latin text the page shows is the one taken (its "
            "wording is Bosnian: 'definirati', 'općeg', 'sistem').",
            "Not an official consolidated text: 39/14 with 59/22 and 50/24 applied by scripts/corpus/procurement.py "
            "(amend.py, 168 edits). The Parliamentary Assembly's unofficial consolidated text ('Zakon o javnim nabavkama - "
            "Neslužbeni prečišćeni tekst (juli 2024.)', lawId=1216, which lists 39/14, 59/22 and 50/24) was not taken: "
            "its text layer still holds text 59/22 deleted (čl. 32 st. 6, čl. 39 st. 3, čl. 41 st. 3, čl. 55, čl. 56 st. "
            "5, čl. 98 st. 3, čl. 107; 'Dio B' in čl. 8, 18, 98, 101, 111; 'ustupi ili' in čl. 26; 'u svakoj od "
            "kategorija iz Aneksa II. Dio A' in čl. 37), presumably printed struck through. It was compared with the "
            "rebuilt text article by article: apart from those deletions they differ only where noted below, and in "
            "line breaks and quotation marks of the consolidation's PDF.",
            "Readings of the amending acts: 59/22 čl. 2 replaces 'al. 1) i 2)' of čl. 2 st. 1 tačka a); the two indents "
            "('- ugovor o javnoj nabavci, čiji su predmet …') that 39/14 prints under alineja 2) are taken as part of it "
            "and replaced too, as in the consolidation. 59/22 čl. 2 adds alineje 4) to 6) 'iza alineje 3)', after the "
            "sentence 'Pojam \"radovi\" …' that continues alineja 3). 59/22 čl. 11 replaces the last sentence of čl. 15 "
            "st. 2 tačka a) with text ending in ';' (kept; the consolidation prints '.'). 59/22 čl. 14 and 44 delete 'Dio "
            "B' in čl. 18 st. 2 and čl. 101 st. 4 ('iz Aneksa II., …'); 59/22 čl. 4 and 52 in čl. 8 st. 1 and čl. 111 st. "
            "2 too. 59/22 čl. 41 deletes 'Dio B' and the semicolon of čl. 98 st. 2 tačka a) and adds its words after "
            "'izabrana', so the point ends without punctuation (as in the consolidation). 59/22 čl. 54 replaces "
            "'prekršajnu prijavu kod nadležnog suda za prekršaje' in čl. 116 st. 1, where 39/14 has the words twice (URŽ "
            "and Agencija); like the consolidation, only the first (the URŽ sentence) is replaced, as the instruction "
            "says neither 'na oba mjesta' nor 'u cijelom tekstu'; the Agencija sentence keeps 'prekršajnu prijavu'. "
            "59/22 čl. 30 and 48 delete čl. 55 and čl. 107: kept as entries '(brisano)'. 59/22 čl. 33 inserts st. (3) to "
            "(13) in čl. 75; 59/22 čl. 59 b) applies the new čl. 75 st. (5) to (13) from the day 59/22 entered into "
            "force, its other changes three months later, and čl. 4a and 4b from BiH's accession to the European Union.",
            "Readings of 50/24: čl. 105 has one paragraph without a number ('Žalba sadrži: a) … j)'); 50/24 čl. 3 adds "
            "'novi stav (2)' after it, so the article reads 'Žalba sadrži: …' and '(2) Dokaz …' (the consolidation's "
            "footnote 2 notes the same). Likewise čl. 50, 51 and 110: a new '(2)' after an unnumbered first paragraph "
            "(59/22 čl. 26, 27, 51). 50/24 čl. 1 inserts 'uredna' after 'dopuštena' in čl. 100 st. 1, 4 and 6 and "
            "'neuredna' after 'nedopuštena' in st. 2, which gives 'dopuštena, uredna izjavljena' and 'dopuštena uredna "
            "i' (no comma, as printed by the consolidation too). čl. 100 st. 5 still cites 'stava (3)' after 50/24 made "
            "the former st. 3 st. 4 (50/24 does not change it).",
            "Kept as published: 'kandidatom/ ponuđačem' in čl. 45 st. 5 (59/22); 'lј' written with the Cyrillic 'ј' in "
            "words 59/22 inserts (čl. 28 st. 4 'objavlјuje', čl. 75 st. 5 'slјedeći', 'pažlјiv', 'cilј', čl. 90 "
            "'najbolјu', 'obavlјaju', 'dozvolјeno', 'zaklјučenim'); 'rang- listi' in čl. 72 (39/14); 'а)' with a "
            "Cyrillic 'а' in čl. 8 st. 4 (39/14).",
            "Annexes not ingested: Aneks I (list of works the law applies to, a table by group and class) and Aneks II "
            "(services; 39/14 printed parts A, B and C, 59/22 čl. 57 replaces it with one list 'Društvene i druge "
            "posebne usluge' by CPV code, JRJN), which the act pages print as tables whose cells the text breaks apart. "
            "Provisions citing them (čl. 2, 8, 10a, 101, 111) cite text not in this corpus.",
            "Amendments: the act lists of Službeni glasnik BiH 2014–2026 (gazette_toc.py --match 'JAVNIM NABAVKAMA', read "
            "2026-12-15, MH-110) list no law amending this act other than 59/22 and 50/24. The 'Zakon o dopuni Zakona o javnim "
            "nabavkama Bosne i Hercegovine' of 47/14 (17 June 2014) amends the repealed law of 2004 (49/04 … 87/13, čl. 49a), "
            "not this one (read on its act page). Issues whose page lists no act and whose PDF was not conclusive are not "
            "covered (gazette_toc.py prints them; 1 to 13 a year). Implementing bylaws are MH-111.",
        ],
    },
    "state-concessions": {
        "jurisdiction": "state",
        "slug": "zakon-o-koncesijama-bosne-i-hercegovine",
        "title": "Zakon o koncesijama Bosne i Hercegovine",
        "gazette": "Službeni glasnik BiH 32/02, 56/04",
        "url": KKBIH_2007.format("20070904154235", 17),
        "start": "ZAKON O KONCESIJAMA BOSNE I HERCEGOVINE",
        "end": "PS BiH broj 86/02",
        "layout": {"numbered_paragraphs": True, "title_below": True},
        "published": {"issue": "32/02", "date": "2002-11-07",
                      "source": "act list of Službeni glasnik BiH 32/02 on sluzbenilist.ba (gazette_toc.py, MH-305); the "
                                "Commission's copy prints the gazette's page header 'Četvrtak, 7.novembra 2002. "
                                "SLUŽBENI GLASNIK BiH Broj 32 - Strana 1221'"},
        "amendments": [
            {"act": "56/04", "file": "56-04.pdf",
             "url": KKBIH + "wp-content/uploads/2024/12/ZAKON-o-izmjeni-zakona-o-koncesijama-BIH.pdf"},
        ],
        "also": [KKBIH + "wp-content/uploads/2024/12/ZAKON-o-koncesijama-BIH.pdf", KKBIH + "pravni-okvir-bs/",
                 KKBIH_2007.format("20070904105330", 19)],
        "notes": STATE_CONCESSIONS_NOTES,
    },
    "fbih-concessions": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-koncesijama",
        "title": "Zakon o koncesijama",
        "gazette": "Službene novine Federacije BiH 40/02, 61/06",
        "url": FBIH_REGISTER + "2002/zakoni/37_bos.htm",
        "reader": "fbih_register",
        "published": {"issue": "40/02", "date": "2002-08-21",
                      "source": "act list of Službene novine FBiH 40/02 on sluzbenilist.ba (gazette_toc.py, MH-305)"},
        "start": "ZAKON O KONCESIJAMA",
        "end_line": "Predsjedavajući",
        "dash_space": True,
        "layout": {"line_paragraphs": True, "title_above": True},
        "title_fixes": {"čl. 9": "Sastav Komisije"},
        "items_in_parentheses": True,
        "amendments": [
            {"act": "61/06", "file": "61-06.html", "url": FBIH_REGISTER + "2006/zakoni/41bos.htm"},
        ],
        "also": [FBIH_REGISTER + "2002/zakoni/37_hrv.htm", FBIH_REGISTER + "2006/zakoni/41hrv.htm"],
        "notes": FBIH_CONCESSIONS_NOTES,
    },
    "brcko-concessions": {
        "jurisdiction": "brcko",
        "slug": "zakon-o-koncesijama-u-brcko-distriktu-bosne-i-hercegovine",
        "title": "Zakon o koncesijama u Brčko distriktu Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 39/25",
        "url": brcko_url("Zakon o koncesijama", "01B39-25  Zakon o koncesijama u Brc--ko distriktu Bosne i "
                                                "Hercegovine.pdf"),
        "start": "O KONCESIJAMA U BRČKO DISTRIKTU BOSNE I HERCEGOVINE",
        "end": "Broj: 01-02-2022/25",
        "layout": {"title_below": True},
        "amendments": [],
        "also": [brcko_page("Zakon o koncesijama")],
        "notes": BRCKO_CONCESSIONS_NOTES,
    },
}

RS_ASSEMBLY = rs_education.ASSEMBLY
# The RS Ministry of Finance posts gazette pages of laws it administers on vladars.rs; the site did not answer from the
# runner (connection timed out, 2026-12-15), so they are read from the Wayback Machine (timestamp, path).
VLADARS = "https://web.archive.org/web/{}id_/https://vladars.rs/sr-SP-Cyrl/Vlada/Ministarstva/mf/"
RS_DIVISIONS = [("I", "OSNOVNE ODREDBE"), ("II", "PREDMET KONCESIJE"), ("III", "POLITIKA DODJELE KONCESIJA"),
                ("IV", "NAČIN I POSTUPAK DODJELE KONCESIJE"),
                ("V", "VRIJEME TRAJANjA KONCESIJE I KONCESIONA NAKNADA"), ("VI", "UGOVOR O KONCESIJI"),
                ("VII", "PRAVA I OBAVEZE KONCESIONARA"), ("VIII", "PRESTANAK UGOVORA O KONCESIJI"),
                ("IX", "KOMISIJA ZA KONCESIJE"), ("XI", "KAZNENE ODREDBE"), ("XII", "PRELAZNE I ZAVRŠNE ODREDBE")]
# Where the Assembly's adopted text of 16/18 words or punctuates its text differently from the gazette page: (adopted
# wording, gazette wording), each found exactly once; the edits follow the gazette. Two are in its instructions, the
# others in the text it inserts.
GAZETTE_WORDING_16_18 = [
    ("Poslije člana 30. dodaje se:", "Poslije člana 30. dodaju se"),
    ("0.3 Koncesione naknade", "1.3 Koncesione naknade"),   # the DOCX's list numbering, printed '1.3' in the gazette
    ("za prethodnu poslovnu godinu i to:", "za prethodnu poslovnu godinu, i to:"),
    ("u kojima se proizvodi električna energija, javna preduzeća", "u kojima se proizvodi električna energija javna preduzeća"),
    ("u termoelektrani, ne obračunava", "u termoelektrani ne obračunava"),
    ("Koeficijent korekcije iz stav 1.", "Koeficijent korekcije iz stava 1."),
    ("naknada iz stav 3.", "naknada iz stava 3."),
    ("propisom kojim se uređuje način", "propisom kojim se uređuju način"),
    ("lokalne smouprave", "lokalne samouprave"),
    ("koncesiona djelatnost, u razmjeri 5 : 95", "koncesiona djelatnost u razmjeri 5 : 95"),
    ("naknade za korišćenje, u budžet Republike", "naknade za korišćenje u budžet Republike"),
    ("srazmajeri", "srazmjeri"),
    ("privrednog razvoja i zapošljavanja, u procentu", "privrednog razvoja i zapošljavanja u procentu"),
]
# The same for 70/20 (gazette page: the RS Ministry of Energy and Mining's copy, vladars.net; MH-310). One is in its
# instructions (čl. 4 'dodaju se zapeta i riječi'), the others in the text it inserts: the gazette writes 'koncedent'
# where the adopted text (and the law of 2013 throughout) has 'koncendent', three compounds without the hyphen, and
# no comma in čl. 26 st. 2.
GAZETTE_WORDING_70_20 = [
    ("dodaje se zapeta i riječi", "dodaju se zapeta i riječi"),
    ("sa foto-naponskim ćelijama na objektima", "sa fotonaponskim ćelijama na objektima"),
    ("prostorno-planske", "prostornoplanske"),
    ("(u daljem tekstu: koncendent)", "(u daljem tekstu: koncedent)"),
    ("aneks ugovora o koncesiji,\nu slučaju", "aneks ugovora o koncesiji\nu slučaju"),   # a line break in the DOCX
    ("dati koncesija, koncendent licu", "dati koncesija, koncedent licu"),
    ("i drugo), koncendent će", "i drugo), koncedent će"),
    ("imovinsko-pravne odnose", "imovinskopravne odnose"),
]
# The same for 111/21: the gazette closes the quotation of čl. 30nj and of čl. 67 st. 5 before the full stop
# ('djelatnosti”.'), so the inserted paragraphs end without one, as čl. 32 st. 6 does after 70/20 čl. 10.
GAZETTE_WORDING_111_21 = [
    ("koncesione djelatnosti.“", "koncesione djelatnosti“."),
    ("tih postupaka.“", "tih postupaka“."),
]
# The gazette page of 111/21 (page 13 of issue 111 of 9.12.2021, the RS Ministry of Energy and Mining's copy) is a
# scan without a text layer (JBIG2 image). Transcribed letter by letter from a rendering of the page (MH-310), quotation
# marks as printed; the spaced-out letters of the subsection title read as words.
GAZETTE_111_21 = """ЗАКОН
О ИЗМЈЕНИ И ДОПУНАМА ЗАКОНА О
КОНЦЕСИЈАМА
Члан 1.
У Закону о концесијама (“Службени гласник Републике Српске”, бр. 59/13, 16/18 и 70/20) послије члана 30м. додају се нови пододјељак 1.6 и нови члан 30њ, који гласе:
“1.6 Концесионе накнаде у области спорта
Члан 30њ.
(1) Концесиона накнада за уступљено право у области спорта утврђује се процентуално од вриједности планиране инвестиције концесионара у распону од 0,5% до 5%.
(2) Концесиона накнада за коришћење концесије у области спорта утврђује се у распону од 2% до 5% од годишњег прихода оствареног обављањем концесионе дјелатности”.
Члан 2.
У члану 30н. број: “1.5” замјењује се бројем: “1.6”.
Члан 3.
У члану 67. послије става 4. додаје се нови став 5, који гласи:
“(5) Поступци у вези са изградњом енергетских објеката, инсталиране снаге до 250 kW, започети прије прописивања обавезе да се за изградњу ових објеката закључи уговор о концесији у складу са овим законом, окончаће се по прописима који су важили у вријеме започињања тих поступака”.
Члан 4.
Овај закон ступа на снагу осмог дана од дана објављивања у “Службеном гласнику Републике Српске”.
Број: 02/1-021-925/21
"""
VLADARS_MPER = "https://web.archive.org/web/{}id_/https://www.vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mper/PAO/Documents/"

RS_ACTS = {
    "rs-concessions": {
        "slug": "zakon-o-koncesijama",
        "title": "Zakon o koncesijama",
        "gazette": "Službeni glasnik Republike Srpske 59/13, 16/18, 70/20, 111/21",
        "strict": True,   # compared with the gazette page with case and punctuation too (rs_education.strict_words, MH-361)
        "published": {"issue": "59/13", "date": "2013-07-15",
                      "source": "the page header of Službeni glasnik Republike Srpske 59/13 on its gazette page ('15.07.2013. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 59')"},
        "base": {"act": "59/13", "url": RS_ASSEMBLY + "Zakon_o_koncesijama_0.zip", "file": "Zakon_o_koncesijama_0.zip"},
        "labels_from_gazette": True,
        # division titles: the gazette prints 'I - ОСНОВНЕ ОДРЕДБЕ', the adopted text 'I OSNOVNE ODREDBE'; title X is
        # wrapped over two lines in the adopted text
        "line_fixes": [(f"{n} {t}", f"{n} - {t}") for n, t in RS_DIVISIONS]
                      + [("X NADZOR, PRAĆENjE IZVRŠENjA UGOVORA O KONCESIJI I",
                          "X - NADZOR, PRAĆENjE IZVRŠENjA UGOVORA O KONCESIJI I RJEŠAVANjE SPOROVA"),
                         ("RJEŠAVANjE SPOROVA", None),
                         # čl. 13 st. 3 is printed '(З)', a Cyrillic Ze for the digit 3, in both texts (70/20 čl. 4
                         # replaces it as 'Stav 3.')
                         ("(Z) Za izradu studije iz stava 1. tačka a) ovog člana nadležni organ može angažovati "
                          "referentna, domaća ili strana, privredna društva ili druga pravna lica.",
                          "(3) Za izradu studije iz stava 1. tačka a) ovog člana nadležni organ može angažovati "
                          "referentna, domaća ili strana, privredna društva ili druga pravna lica.")],
        # Where the adopted text words or punctuates a provision differently from the gazette page, the gazette's
        # wording (made on the lines before the labels are restored; each must hit one line of the article).
        "text_fixes": [
            # čl. 6 st. 1: the gazette ends the points with ';', the adopted text with ','
            *[("čl. 6", old + ",", old + ";") for old in [
                "3) aerodroma", "od instalirane snage", "skladištenje, transport i distribuciju nafte i gasa",
                "eksploatacija mineralnih sirovina", "djelatnosti i ribolov", "igre na sreću",
                "i međunarodnih komunikacija", "teretni željeznički saobraćaj", "u drumskom saobraćaju",
                "-istorijskog nasljeđa", "modernizacija komunalnih objekata", "obezbijeđen komunalnom djelatnošću",
                "i njihovo korišćenje", "infrastrukture i suprastrukture", "u oblasti ugostiteljstva"]],
            ("čl. 6", "kamena) prema Programu uređenja vodotoka", "kamena) prema programu uređenja vodotoka"),
            ("čl. 15", "za javno nadmetanje, Komisija za", "za javno nadmetanje Komisija za"),
            ("čl. 20", "koncesije vodi zapisnik koji potpisuju", "koncesije vodi zapisnik, koji potpisuju"),
            ("čl. 20", "završetka javnog otvaranja, Komisija za", "završetka javnog otvaranja Komisija za"),
            ("čl. 20", "za javno nadmetanje, i sačinjava", "za javno nadmetanje i sačinjava"),
            ("čl. 21", "dužna je da, u roku", "dužna je da u roku"),
            ("čl. 21", "dana otvaranja ponuda, dostavi koncendentu", "dana otvaranja ponuda dostavi koncendentu"),
            ("čl. 25", "koncesije se pisanim putem poziva da", "koncesije poziva se pisanim putem da"),
            ("čl. 25", ". ovog člana, prilikom vrednovanja", ". ovog člana prilikom vrednovanja"),
            ("čl. 25", "finansijski aspekt) koji iznosi", "finansijski aspekt), koji iznosi"),
            ("čl. 27", "i drugih uslova, koji su", "i drugih uslova koji su"),
            ("čl. 27", "ovog člana se donosi u roku", "ovog člana donosi se u roku"),
            ("čl. 31", ". ovog člana propisuje se i", ". ovog člana propisuju se i"),
            ("čl. 32", ") Koncesiona naknada, za ustupljeno", ") Koncesiona naknada za ustupljeno"),
            ("čl. 32", "stav 3. tačke a) ovog zakona, prihod je", "stav 3. tačka a) ovog zakona prihod je"),
            ("čl. 32", ") Koncesiona naknada, za korišćenje", ") Koncesiona naknada za korišćenje"),
            ("čl. 32", "tačke b) ovog zakona, za koncesije", "tačke b) ovog zakona za koncesije"),
            ("čl. 32", "koncesione naknade koja, direktno ili", "koncesione naknade koja direktno ili"),
            ("čl. 32", ". ovog člana, predstavljaju prihod", ". ovog člana predstavljaju prihod"),
            ("čl. 35", "ugovora o koncesijama koji vodi", "ugovora o koncesijama, koji vodi"),
            ("čl. 35", "pravilnik kojim se uređuje sadržaj i", "pravilnik kojim se uređuju sadržaj i"),
            ("čl. 42", "pravilnik kojim se uređuje postupak ustupanja", "pravilnik kojim se uređuju postupak ustupanja"),
            ("čl. 45", ". ovog člana, koncesionar može, u roku", ". ovog člana koncesionar može u roku"),
            ("čl. 47", "koncesije ima pečat koji sadrži", "koncesije ima pečat, koji sadrži"),
            ("čl. 48", "ima pet članova koji se", "ima pet članova, koji se"),
            ("čl. 68", ". ovog člana, primjenjuju se", ". ovog člana primjenjuju se"),
        ],
        "gazette_pages": {
            "59/13": {"url": VLADARS.format("20251123181943") + "Documents/%D0%97%D0%B0%D0%BA%D0%BE%D0%BD%20%D0%BE%20"
                             "%D0%BA%D0%BE%D0%BD%D1%86%D0%B5%D1%81%D0%B8%D1%98%D0%B0%D0%BC%D0%B0%20%D0%A0%D0%A1%2C%20"
                             "%D0%A1%D0%93%2059-13.pdf",
                      "file": "SG-59-13.pdf",
                      "start": "ЗАКОН\nО КОНЦЕСИЈАМА\nI - ОСНОВНЕ", "end": "Број: 01-1516/13",
                      "misprints": [("(З) За израду студије", "(3) За израду студије")]},
            "16/18": {"url": VLADARS.format("20251107101946") + "PAO/PublishingImages/Pages/default/%D0%97%D0%B0%D0%BA"
                             "%D0%BE%D0%BD%20%D0%BE%20%D0%BA%D0%BE%D0%BD%D1%86%D0%B5%D1%81%D0%B8%D1%98%D0%B0%D0%BC%D0%B0"
                             "%20%D0%A1%D0%93%20%D0%A0%D0%A1%2016_18.pdf",
                      "file": "SG-16-18.pdf",
                      "start": "ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О\nКОНЦЕСИЈАМА", "end": "Број: 02/1-021-95/18",
                      "drop": [("СЛУЖБЕНИ ГЛАСНИК\nРЕПУБЛИКЕ СРПСКЕ", "2 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 16 23.2.2018."),
                               ("23.2.2018. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 16 3", "Број 16 3")]},
            # pages 3–5 of issue 70 of 16.7.2020
            "70/20": {"url": VLADARS_MPER.format("20220125013215") + "ZakonIzmjeneDopuneZakonKoncesijama7020.pdf",
                      "file": "SG-70-20.pdf",
                      "start": "ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О\nКОНЦЕСИЈАМА", "end": "Број: 02/1-021-620/20",
                      "drop": [("4 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 70", "16.7.2020.")]},
            "111/21": {"url": VLADARS_MPER.format("20230314105503") + "Izmene%20Zakon%20o%20koncesijama%2011121.pdf",
                       "file": "SG-111-21.pdf", "transcription": GAZETTE_111_21,
                       "start": "ЗАКОН\nО ИЗМЈЕНИ И ДОПУНАМА", "end": "Број: 02/1-021-925/21"},
        },
        "amendments": [
            {"act": "16/18", "url": RS_ASSEMBLY + "Zakon%20o%20izmj%20i%20dop%20Zakona%20o%20koncesijama_la.zip",
             "file": "Zakon_o_izmj_i_dop_Zakona_o_koncesijama_la.zip", "end": "Broj: 02/1-021-95/18", "compare": True,
             "strict": True,
             "gazette_wording": GAZETTE_WORDING_16_18 + [
                 # the strict comparison (MH-381)
                 ("1.1 koji glasi", "1.1, koji glasi"), ("1.2 koji glasi", "1.2, koji glasi"),
                 ("1.4 koji glasi", "1.4, koji glasi"), ("1.5 koji glasi", "1.5, koji glasi"),
                 ("Dosadašnji stav. 4. koji postaje stav. 6 mijenja", "Dosadašnji stav 4, koji postaje stav 6, mijenja"),
                 ("stava 4. koji postaje stav 6. dodaje", "stava 4, koji postaje stav 6, dodaje"),
                 ("stavu 5. koji postaje stav 8. broj", "stavu 5, koji postaje stav 8, broj")],
             # the gazette's house style, found by the strict comparison (MH-381): a full stop after the quotation mark
             # that closes a quoted text, and "dodaje se naslov novog odjeljka 1, koji glasi:", "nova tačka p), koja glasi:"
             "gazette_wording_all": [('.“\n', '.“.\n', 5), (". koji glas", ", koji glas", 5),
                                     (") koja glas", "), koja glas", 1)]},
            {"act": "70/20", "url": RS_ASSEMBLY + "Zak%20izmj%20i%20dop%20Zak%20koncesijama%20RS...lat__la.zip",
             "file": "Zak_izmj_i_dop_Zak_koncesijama_RS_lat_la.zip", "end": "Broj: 02/1-021-620/20", "compare": True,
             "strict": True,
             "gazette_wording": GAZETTE_WORDING_70_20 + [
                 ("stavu 7. koji postaje stav 6. riječi", "stavu 7, koji postaje stav 6, riječi")],   # strict (MH-381)
             # the gazette's house style, found by the strict comparison (MH-381), as in 16/18
             "gazette_wording_all": [('.“\n', '.“.\n', 8), (". koji glas", ", koji glas", 2)]},
            {"act": "111/21", "url": RS_ASSEMBLY + "Zakon.%20o%20izmjeni%20i%20dopunama%20Zakona%20o%20koncesijama_la.zip",
             "file": "Zakon_o_izmjeni_i_dopunama_Zakona_o_koncesijama_la.zip", "end": "Broj: 02/1-021-925/21",
             "compare": True, "gazette_wording": GAZETTE_WORDING_111_21},
            # No "strict" for 111/21 (MH-381): its gazette text is the transcription of a scan (GAZETTE_111_21), so a
            # strict comparison would check the adopted text against our own reading of the page, not against a text
            # layer; tried once, it found no difference from the transcription.,
        ],
        "corrections": [],
        "notes": [
            "Law of the National Assembly of Republika Srpska (adopted 27 June 2013; the Council of Peoples found on 8 July "
            "2013 that it does not threaten the vital national interest of a constituent people; promulgated 9 July 2013), "
            "Službeni glasnik Republike Srpske 59/13 of 15 July 2013; in force on the eighth day after publication (čl. 70). "
            "It repealed the Zakon o koncesijama 25/02, 91/06 and 92/09 (čl. 69). It governs concessions in Republika Srpska "
            "granted by the Government or by a local self-government unit's assembly (čl. 5 tač. a, čl. 8); the state Zakon "
            "o koncesijama Bosne i Hercegovine (state/zakon-o-koncesijama-bosne-i-hercegovine) governs concessions of state "
            "competence. No official consolidated text exists on a free official site.",
            "Text: the National Assembly's adopted text of 59/13 (legacy .doc in a ZIP, narodnaskupstinars.net, law page "
            "'Zakon o koncesijama', gazette 59/13), checked word by word, punctuation included, against the 59/13 gazette "
            "page: the copy of pages 5–10 of the issue the RS Ministry of Finance posts (vladars.rs, Cyrillic, text layer; "
            "read from the Wayback Machine, 23 November 2025, as vladars.rs did not answer). The .doc keeps most paragraph "
            "numbers and point labels in its text; 10 it lost to Word's list numbering (e.g. '(1)' of čl. 13, 14, 19, 20, 33, "
            "61, 68) are taken from the gazette page, and so is the ' - ' of the division titles ('II - PREDMET KONCESIJE'; "
            "title X, wrapped over two lines in the .doc, is joined). Where the gazette words or punctuates a provision "
            "differently, the gazette is followed (the 41 'text_fixes' in scripts/corpus/procurement.py): the points of čl. "
            "6 st. 1 end with ';' in the gazette, ',' in the .doc (15); grammatical number (čl. 31 st. 2 'propisuju se', čl. "
            "35 st. 5 and čl. 42 'uređuju se', čl. 32 st. 1 'tačka a)'); word order (čl. 25 st. 7 'poziva se pisanim putem', "
            "čl. 27 st. 3 'donosi se'); čl. 6 st. 1 tač. b podtač. 4 'programu' for 'Programu'; and commas (čl. 15, 20, 21, "
            "25, 27, 32, 35, 45, 47, 48, 68). Quotation marks are kept as in the adopted text („…“; the gazette prints "
            "“…”). "
            "Compared again with case and the punctuation marks . , ; : ( ) / "
            "(rs_education.py 'strict', "
            "strict_words; MH-361; quotation marks, hyphens and dashes are not compared): after "
            "these corrections the texts are the same; no further correction was needed.",
            "Kept as published: čl. 13 st. 3 is printed '(З)', a Cyrillic Ze for the digit 3, in the gazette and the .doc "
            "alike; it is read as '(3)' (70/20 čl. 4 replaces it as 'Stav 3.'). The term 'koncendent' (čl. 5 tač. a and "
            "throughout the law of 2013), and 'koncedent' where 70/20 prints it in the text it inserts (čl. 12 st. 8, "
            "which now introduces the term, and čl. 37 st. 1 and 2).",
            "Not an official consolidated text: the Zakon o izmjenama i dopunama Zakona o koncesijama 16/18 (adopted 8 "
            "February 2018, published 23 February 2018), the Zakon o izmjenama i dopunama Zakona o koncesijama 70/20 "
            "(adopted 2 July 2020) and the Zakon o izmjeni i dopunama Zakona o koncesijama 111/21 (adopted 25 November "
            "2021), each in force on the eighth day after publication, are applied by amend.py from the Assembly's adopted "
            "texts (DOCX); their articles on entry into force are not part of the law's text. 16/18 is compared word by word "
            "with its gazette page (the RS Ministry of Finance's copy, vladars.rs, Wayback Machine 7 November 2025), and "
            "every text it inserts is looked up in both; where they differ (13 places: GAZETTE_WORDING_16_18 in "
            "procurement.py: 'stav' for 'stava' twice, 'uređuje' for 'uređuju', 'smouprave', 'srazmajeri', the subsection "
            "number '0.3' the DOCX's list numbering gives for '1.3', commas, and the grammar of an instruction) the gazette "
            "is followed. 70/20 and 111/21 are checked the same way against their gazette pages, the copies the RS Ministry "
            "of Energy and Mining posts (vladars.net, read from the Wayback Machine, captures of 25 January 2022 and 14 "
            "March 2023; MH-310): 70/20 is pages 3–5 of Službeni glasnik Republike Srpske 70 of 16.7.2020 (text layer), "
            "111/21 page 13 of issue 111 of 9.12.2021, a scan without a text layer, transcribed letter by letter from a "
            "rendering of the page (GAZETTE_111_21 in procurement.py). Where they differ, the gazette is followed "
            "(GAZETTE_WORDING_70_20 and GAZETTE_WORDING_111_21): the 70/20 gazette prints 'koncedent' where the adopted "
            "text has 'koncendent' (čl. 12 st. 8, čl. 37 st. 1 and 2; the law of 2013 keeps 'koncendent' elsewhere), "
            "'fotonaponskim' (the first of two in čl. 6 st. 1 tač. v; the second keeps the hyphen in both), "
            "'prostornoplanske' (čl. 12 st. 3) and 'imovinskopravne' (čl. 37 st. 3) without the hyphen, no comma before "
            "'u slučaju' in čl. 26 st. 2, and 'dodaju se' in an instruction (čl. 4); the 111/21 gazette closes the "
            "quotation of čl. 30nj st. 2 and of čl. 67 st. 5 before the full stop ('djelatnosti”.', 'postupaka”.'), "
            "where the adopted text puts the full stop inside, so both paragraphs end without one. Compared again keeping "
            "case and the marks . , ; : ( ) / (rs_education option 'strict' for amending laws, MH-381), 16/18 and 70/20 "
            "differ from their gazette pages only in the gazette's house style in their own wording, each written as the "
            "gazette prints it (gazette_wording, gazette_wording_all in procurement.py): a full stop after the quotation "
            "mark that closes a quoted text ('.”.', 16/18 5 times, 70/20 8 times), a comma before 'koji/koja glasi (glase)' "
            "after the number of a new section, subsection, paragraph or item (16/18 10 times, 70/20 twice) and commas "
            "around 'koji postaje stav …' (16/18 čl. 6, 70/20 čl. 5); every inserted text was found in the gazette pages "
            "with its case too, and no text of the act changed. 111/21 is not checked this way: its gazette text is our "
            "transcription of a scan, so a strict comparison would test the adopted text against that reading rather "
            "than against a printed text layer (tried once, it found no difference from the transcription). Both laws had earlier been compared "
            "by hand with the retyped Cyrillic copies the Komisija za koncesije Republike Srpske posts (koncesije-rs.org, "
            "'Zakoni i pravilnici'; not gazette pages), whose copy of 70/20 also prints 'концедент'.",
            "How the amendments were read: 16/18 čl. 2, 4 and 5 add section titles to division V: '1. Koncesione naknade i "
            "garancije' after čl. 28, subsection titles 1.1 to 1.5 above the new čl. 30a, 30đ, 30e, 30ž and 30l, and '2. "
            "Raspodjela koncesione naknade' after čl. 31; 111/21 čl. 1 adds subsection 1.6 and čl. 30nj 'poslije člana "
            "30m.', i.e. before čl. 30n, as written (amend.py set_title and insert_article). A title stands over the "
            "articles that follow it up to the next title, as printed, so čl. 30n and čl. 31, whose content is general, "
            "stand under the title of subsection 1.6 (1.5 before 111/21). 16/18 čl. 6 renumbers čl. 32 st. 3–5 as st. 5, 6 "
            "and 8 and replaces former st. 4; the new st. 6 tač. 2) is quoted without a full stop ('… kreditiranje“.'), so "
            "70/20 čl. 10 ('Na kraju tačke 2) briše se tačka i dodaje riječ: „i“') finds no full stop to delete and only "
            "adds 'i'; the new tač. 3) it adds is also quoted without one, so čl. 32 st. 6 ends without a full stop. 16/18 "
            "čl. 1 replaces čl. 6 st. 1 tač. l), puts ';' for the 'i' of tač. nj) and for the full stop of tač. o), and adds "
            "tač. p), which ends the list with a full stop. 70/20 čl. 5 replaces čl. 25 st. 4, deletes st. 6 and renumbers "
            "st. 7–9 as 6–8; 70/20 čl. 7 deletes čl. 27 st. 3 and renumbers st. 4–5. 70/20 čl. 3 replaces čl. 12 as a whole "
            "(st. 8 quotes the gazette's name in ’…’, kept). 70/20 čl. 11 replaces čl. 37, which had one unnumbered "
            "paragraph, with three numbered ones. 111/21 čl. 2 changes '1.5' to '1.6' in čl. 30n.",
            "The Assembly's list of adopted laws (searched for 'koncesij', 2026-12-15) shows 59/13, 16/18, 70/20 and 111/21 "
            "and no other law amending this one; 70/20 čl. 1 cites the law as '59/13 i 16/18' and 111/21 čl. 1 as '59/13, "
            "16/18 i 70/20'. The Concessions Commission's page of laws lists the same three amending laws (and the amending "
            "laws 91/06 and 92/09 of the repealed law of 2002). No search for Constitutional Court decisions on this law was "
            "made.",
        ],
        "recipe": "procurement.py",
        "other_urls": ["https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni?combine=koncesij",
                       "https://koncesije-rs.org/zakoni-i-pravilnici/",
                       "https://koncesije-rs.org/wp-content/uploads/2020/07/Zakon-o-izmjenama-i-dopunama-Zakona-o-koncesijama-70-20.pdf",
                       "https://koncesije-rs.org/wp-content/uploads/2022/01/ZOK-111-21-izmjene.pdf"],
    },
}


def folder(act: dict) -> Path:
    return ROOT / "corpus" / act["jurisdiction"] / act["slug"]


def reader(act: dict):
    """Turns a downloaded page of this act or of its amending acts into lines."""
    if callable(act.get("reader")):   # the act's own reader (labour_rs_brcko.py, MH-2325)
        return act["reader"]
    if act.get("dash_hyphens") or act.get("compounds"):
        read = reader({k: v for k, v in act.items() if k not in ("dash_hyphens", "compounds")})

        def fixed(line: str) -> str:
            if act.get("dash_hyphens"):   # gazette PDFs that break words with an en dash and a space: "dokume– nata"
                line = re.sub(r"(?<=[a-zčćžšđ])– (?=[a-zčćžšđ])", "", line)
            for joined, hyphenated in act.get("compounds", []):   # a compound's hyphen at a line end, read as a
                line = line.replace(joined, hyphenated)         # word break: "urbanističko-" / "tehničkim" (MH-501)
            return line
        return lambda raw: [fixed(line) for line in read(raw)]
    if callable(act.get("reader")):   # a recipe's own reader for the act and its amending acts (rs_juveniles.py)
        return act["reader"]
    if act.get("reader") == "fbih_register":   # the Government of FBiH's old register: windows-1250 HTML
        # an amending act taken from the Parliament's PDF of the law as adopted is read as a PDF (MH-129)
        return lambda raw: labour_bylaws.text_lines(act, raw) if raw[:4] == b"%PDF" else fbih_register.text_lines(raw)
    if act.get("reader") == "win2pdf":   # Brčko PDFs printed with Win2PDF, letters drawn as outlines (MH-392)
        return lambda raw: win2pdf_lines(raw) if b"Win2PDF" in raw else labour_bylaws.text_lines(act, raw)
    return lambda raw: labour_bylaws.text_lines(act, raw)


def win2pdf_lines(raw: bytes) -> list[str]:
    import win2pdf
    lines = win2pdf.pdf_lines(raw, labour_bylaws.PROTECT)
    return [re.sub(r"\s+", " ", line).strip() for line in lines if line.strip()]


def prepare(act: dict, lines: list[str]) -> tuple[list[str], list[str]]:
    """Cuts the act's text out of its page and undoes what the page did to it; returns the lines and notes on it."""
    notes = []
    lines = labour_bylaws.cut(act, lines)
    if act.get("end_line"):   # the signature line, matched exactly ("Predsjedavajući" also starts a paragraph)
        lines = lines[:lines.index(act["end_line"])]
    if act.get("reader") == "fbih_register":
        lines, joins = fbih_register.unwrap(lines, numbers=False, keep=act.get("keep", ()))
        if joins:
            notes.append(f"Lines the register's page breaks inside a sentence joined ({len(joins)}×): "
                         + "; ".join(joins) + ".")
    if act.get("dash_space"):   # "-da je …": an indent printed without a space after its dash
        spaced = [line for line in lines if re.match(r"-[^\s-]", line)]
        lines = [re.sub(r"^-(?=[^\s-])", "- ", line) for line in lines]
        if spaced:
            notes.append(f"A space put after the dash of indents printed without one ({len(spaced)}×): "
                         + "; ".join(repr(line[:20]) for line in spaced) + ".")
    return lines, notes


def fix_articles(act: dict, articles: list[dict]) -> list[str]:
    """Repairs of the split the page's layout needs; returns notes on them."""
    notes = []
    for ident, title in act.get("title_fixes", {}).items():   # a last sentence with no full stop read as a title
        i = next(k for k, a in enumerate(articles) if a["article"] == ident)
        heading = articles[i].get("heading", "")
        if not heading.endswith(" " + title):
            raise SystemExit(f"{act['slug']}: {ident} heading {heading!r} does not end with {title!r}")
        sentence = heading[:-len(title)].strip()
        articles[i]["heading"] = title
        articles[i - 1]["paragraphs"].append(sentence)
        notes.append(f"The last paragraph of {articles[i - 1]['article']} ({sentence[:40]!r} …) has no full stop and "
                     f"stands right above the title of {ident}; it is kept as that paragraph, not as part of the title.")
    for ident in act.get("heading_from_paragraph", []):   # a title printed without its opening parenthesis (MH-117)
        a = next(a for a in articles if a["article"] == ident)
        if a.get("heading") or not a["paragraphs"][0].endswith(")") or a["paragraphs"][0].startswith("("):
            raise SystemExit(f"{act['slug']}: {ident} has no unparenthesised title line: {a['paragraphs'][0][:60]!r}")
        a["heading"] = a["paragraphs"].pop(0)
        notes.append(f"{ident}: its title is printed without the opening parenthesis ({a['heading']!r}); kept as "
                     f"printed, as the article's heading, not as a paragraph.")
    if act.get("items_in_parentheses"):   # list items "(1) …" in an act whose paragraphs are not numbered
        joined = []
        for a in articles:
            out = []
            for text in a["paragraphs"]:
                if out and re.match(r"\(\d{1,2}\) ", text):
                    out[-1] += "\n" + text
                    if a["article"] not in joined:
                        joined.append(a["article"])
                else:
                    out.append(text)
            a["paragraphs"] = out
        if joined:
            notes.append("Paragraphs are not numbered; lines '(1) …' are list items of the paragraph above them (as "
                         "'1. …' and '- …' are), not paragraphs: " + ", ".join(joined) + ".")
    return notes


def build(key: str, offline: bool) -> None:
    build_act(ACTS[key], offline)


def build_act(act: dict, offline: bool) -> None:
    """Splits the act's page, applies its amending acts and writes articles.jsonl and meta.json (also banking.py)."""
    key = act["slug"]
    if act.get("read"):   # an act in several files (banking.py: the Central Bank law's chapter PDFs, MH-319)
        lines, notes = act["read"](act, offline)
        lines, more = prepare(act, lines)
        notes += more
    else:
        lines, notes = prepare(act, reader(act)(labour_bylaws.source(act, offline)))
    articles = split_articles(lines, **act.get("layout", {}))
    twice = {f"{i} follows {i}" for i in act.get("numbered_twice", [])}   # two articles printed with one number (MH-324)
    twice |= set(act.get("numbering_gaps", []))   # "čl. 45 follows čl. 43": the gazette prints no čl. 44 (MH-1571)
    problems = [p for p in check_sequence(articles) if p not in twice]
    if problems:
        raise SystemExit(f"{key}: irregular article sequence: {problems}")
    notes = list(act["notes"]) + notes + fix_articles(act, articles)
    if act.get("fix"):   # repairs only this act's source needs; returns notes on them
        notes += act["fix"](act, articles)
    if act["amendments"] or act.get("court_edits"):   # court_edits: only a judgment removed text (MH-238)
        log = labour_bylaws.apply_amendments(act, articles, offline, reader(act))
        notes.append(f"Amendments applied (amend.py, edits in scripts/corpus/amendments/{act['jurisdiction']}-"
                     f"{act['slug']}.json; every inserted text was found in the amending act's page): " + "; ".join(log) + ".")
    meta = {
        "title": act["title"],
        "jurisdiction": act["jurisdiction"],
        "rank": act.get("rank", "law"),   # banking_bylaws.py: "bylaw" (MH-118)
        "gazette": act["gazette"],
        "source_urls": act.get("urls", [act["url"]]) + [a["url"] for a in act["amendments"]] + act.get("also", []),
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": act.get("consolidated", False),
        "articles": count_articles(articles),
        "notes": notes,
    }
    base = folder(act)
    if (base / "meta.json").exists():   # keep what later stages added (MH-63, MH-259)
        old = json.loads((base / "meta.json").read_text(encoding="utf8"))
        for k in ("norms_partial", "published", "validity"):
            if old.get(k):
                meta[k] = old[k]
    if act.get("consolidation"):   # what an act not amended here is (corpus/README.md, "consolidation")
        meta["consolidation"] = act["consolidation"]
    if act.get("published"):
        meta["published"] = act["published"]
    if act.get("excerpt"):   # only some chapters kept (corpus/README.md "Excerpts"), set by the act's "fix" (MH-2236)
        meta["excerpt"] = act["excerpt"]
    if act.get("repealed"):   # articles another act repealed, emptied by an amend.py "repeal" edit (MH-392)
        empty = {a["article"] for a in articles if not a["paragraphs"]}
        if set(act["repealed"]) != empty:
            raise SystemExit(f"{key}: 'repealed' names {sorted(set(act['repealed']) ^ empty)} wrongly")
        meta["repealed"] = act["repealed"]
    with (base / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{base.relative_to(ROOT)}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS) + sorted(RS_ACTS))
    parser.add_argument("--compare", action="store_true", help="RS: print every word difference from the gazette page")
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
