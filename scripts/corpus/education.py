#!/usr/bin/env python3
"""Ingests the education laws (roadmap phase 4, education sweep, stage 1; MH-142) with fetch_act.py and amend.py.

  python3 scripts/corpus/education.py [--offline] [--only SLUG]

Each act's source, layout options, corrections of the extracted text and notes are recorded here, so the ingest
can be repeated when an act is amended (roadmap phase 6). Where an amendment came after the newest consolidated or
original text, its edits are in scripts/corpus/amendments/<jurisdiction>-<slug>.json and are applied here with
amend.py, after checking that every inserted text appears word for word in the amending act. --offline re-splits
the originals already downloaded to corpus/<jurisdiction>/<slug>/raw/ instead of downloading them again.

Scope (MH-142): the main laws on primary, secondary and higher education at each level that has them. FBiH has
none: education is a cantonal competence (FBiH Constitution čl. III.4 b), so cantonal laws come in phase 5. The RS
laws have no official consolidated text and several amendments each; they are hand consolidations of their own
(filed as separate issues).

MH-418 added the laws on preschool and adult education that have a clean official source: the state framework law on
preschool education (a page of Službeni glasnik BiH 88/07), the RS Zakon o obrazovanju odraslih (111/21, the
Assembly's DOCX with Word's list numbers) and the Brčko Zakon o obrazovanju odraslih (50/18). The state has no adult
education law. The RS Zakon o predškolskom vaspitanju i obrazovanju (100/25, 59/26) and the Brčko Zakon o predškolskom
vaspitanju i obrazovanju (13/07 and ten amending acts) need work of their own (corpus/sources/, filed as issues).
MH-424 added the Brčko law: 13/07 with the ten amending acts applied by hand (amend.py), as no official consolidated
text exists.
"""
import argparse
import json
import re
import subprocess
import sys
import urllib.parse
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
from fetch_act import USER_AGENT, check_sequence, count_articles  # noqa: E402

APOSO = "https://aposo.gov.ba/sadrzaj/uploads/"
HEA = "https://www.hea.gov.ba/Content/Open/"
BD = "https://skupstinabd.ba/3-zakon/ba/"
RS_ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"

UNCHECKED = (" Issues whose page lists no act and whose PDF is not free stay unchecked (2007: 17, 25; from 2013 a few "
             "a year, listed by gazette_toc.py); they are probably issues without an official part.")
AGENCY_NOTE = ("Not checked against the gazette: the whole-issue PDFs of Službeni glasnik BiH of {year} need a "
               "subscription on sluzbenilist.ba, and its issue pages before 2009 list act titles only. The text is "
               "the copy published by {agency}, a state agency that applies this law; it is a retyped text, not a "
               "gazette page.")


PRESCHOOL = "Zakon o preds--kolskom odgoju i obrazovanju"
PRESCHOOL_NOTES = [
    "Text: Assembly of Brčko District (skupstinabd.ba, laws register, folder 'Zakon o preds--kolskom odgoju i "
    "obrazovanju'), the law as adopted on 28 February 2007 (Službeni glasnik Brčko distrikta BiH 13/07, file "
    "'01B13-07'), with the ten amending acts filed in the same folder applied by hand (MH-424): 19/07, 39/08, 21/10, "
    "48/16, 22/17, 24/20, 13/21, 13/22, 31/23 and 31/25. There is no official consolidated text. The folder's "
    "'Neslužbena prečišćena verzija' (to 13/21) is not used as the base: it is a re-edited text in the Serbian variant "
    "('vaspitač', 'opšti', 'časova', 'predlog') that none of the amending acts prescribes, with footnote numbers in the "
    "text; it was read only to compare how the Assembly's service read the amendments (čl. 10, 27, 36, 41). The "
    "register lists nothing after 31/25 (checked 2026-12-16). The Assembly's enacting clause before the title is left "
    "out. Publication days are not on record here (the gazette's site, bdcentral.net, does not answer from the "
    "runner), so meta.json has no 'published'.",
    "Title: 13/07 prints 'Zakon o predškolskom odgoju i obrazovanju u Brčko distriktu Bosne i Hercegovine'. No "
    "amending act renames it; 13/21, 31/23 and 31/25 (and the register's file names) cite it as 'Zakon o predškolskom "
    "vaspitanju i obrazovanju …', the other amending acts as '… odgoju …'. It is recorded under the 'vaspitanju' form "
    "the latest amending acts use; the text is the Bosnian edition and says 'odgoj'. The word for the educator varies "
    "as published: 'odgojitelj' (13/07), 'odgajatelj' (39/08 to 13/22), 'vaspitač' (31/25, čl. 27 st. 3 and 4).",
    "Edits: scripts/corpus/amendments/brcko-zakon-o-predskolskom-vaspitanju-i-obrazovanju-u-brcko-distriktu-bosne-i-"
    "hercegovine.json, one per change the amending act states; every inserted text was found word for word in the "
    "amending act (the 13/07 and 39/08 PDFs print 'đ' as 'ñ' and 'Đ' as 'ð', corrected in both before the comparison; "
    "an edit's 'words' names the words checked where the edit also adds a list label, a paragraph number or a case "
    "form).",
    "How the amendments were read (1): 19/07 čl. 2 replaces 'gradonačelnik' in čl. 26 'stavu 3'; čl. 26 has two "
    "paragraphs and only st. 2 names the gradonačelnik, so st. 2 was edited (13/22 čl. 5 later replaced it). 19/07 "
    "čl. 4 (čl. 53: 'gradonačelnik' replaced and 'na prijedlog Odjeljenja' deleted) was applied literally and is "
    "superseded by 39/08 čl. 23. 39/08 čl. 4 deletes čl. 10 st. 2 and renumbers st. 3 and 4 as 2 and 3, then replaces "
    "'Stav 4' with a text numbered '(4)': read as the former st. 4, now st. 3, numbered '(3)' (13/22 čl. 3 replaced it "
    "again). 39/08 čl. 5 replaces the word 'savjet' in čl. 12, which prints the genitive 'Pedagoškog savjeta': read as "
    "'Pedagoške institucije', the case form 39/08 itself uses (čl. 10, 22). 39/08 čl. 8, 9 and 12 quote the old words "
    "slightly differently from 13/07 ('sa umanjenim' for 's umanjenim', 'sa lakšim' for 's lakšim', 'aktom "
    "gradonačelnika' for 'aktima gradonačelnika'); the edits replace the words 13/07 prints. The full stop inside the "
    "quotation of 39/08 čl. 12 is the paragraph's own. 39/08 čl. 3 adds point h) to čl. 9 'stavu 1' (čl. 9 has one "
    "unnumbered paragraph); point g) keeps the 'i' it ends with. 39/08 čl. 6 ends the new čl. 13 st. 2 with a stray "
    "opening quotation mark, left out. 39/08 čl. 20 prints the new čl. 47 st. 3 without '(3)', added as in st. 1 and 2.",
    "How the amendments were read (2): 21/10 čl. 1 numbers the new paragraphs of čl. 24 '(2)' to '(6)'; its first "
    "paragraph, unnumbered in 13/07, stays unnumbered. 21/10 čl. 6 adds 'GLAVA Va – KAZNENE ODREDBE' after Glava V: it "
    "is the part of čl. 51a–51d; čl. 51b st. 1 t. d) ends with a colon, as printed. 48/16 čl. 1 replaces the full stop "
    "at the end of čl. 27a by a comma and words and gives no new full stop, so čl. 27a ends without one, as the "
    "amendment literally reads. 48/16 adds čl. 33b–33e without titles; 22/17 replaces čl. 33e with a title. 24/20 "
    "čl. 1 adds words 'iza riječi direktora' in čl. 38 st. 2, whose only such word is the capitalised 'Direktora' that "
    "opens it, and 'iza riječi direktor' in st. 4, which has that word once. 24/20 čl. 2 adds 'interpunkcijski znak , i "
    "riječi osnovnog i srednjeg obrazovanja' after 'odgoja' in čl. 39 t. a), where a comma already follows: read as "
    "'predškolskog odgoja, osnovnog i srednjeg obrazovanja, pedagogije' (one comma on each side). 13/21 čl. 1 quotes "
    "the new čl. 27 without a title, where 39/08 and 22/17 quote their new articles with one: the title '(Stručna "
    "sprema)' is dropped, as in the Assembly's unofficial version.",
    "How the amendments were read (3): 13/22 čl. 1 ('školska godina' in every case form → 'pedagoška godina') is "
    "applied as one edit per occurrence: čl. 15 st. 4, čl. 16, čl. 18 st. 3, čl. 31 st. 1 (twice) and čl. 44 st. 3, "
    "and an 'absent' check confirms that no 'školsk… godin…' is left. 13/22 čl. 2 adds 'i (4)' 'iza broja (3)' in "
    "čl. 7 st. 5, which prints 'stava 3' without brackets: inserted after it as printed ('Djeca iz stava 3 i (4) ovog "
    "člana', the children of st. 3 and 4, crèche and kindergarten). 13/22 čl. 4 prints the new point i) of čl. 14 "
    "st. 2 without its label; 'i)' is added, and point h) keeps its full stop. 13/22 čl. 6 ('iz riječi: vrijeme u "
    "trajanju od četiri godine zamjenjuju se riječima riječi: do povratka direktora') is applied to the quoted words: "
    "čl. 38 st. 5 now reads 'na određeno do povratka direktora' (if 'iz' is a misprint of 'iza riječi vrijeme', it "
    "would read 'na određeno vrijeme do povratka direktora'; the meaning is the same). 13/22 čl. 8's new words end in "
    "'obuhvata:' where čl. 50 st. 1 already has the colon; one colon is kept. 31/23 čl. 2 replaces čl. 8 st. 2 and "
    "deletes st. 3 and 4. 31/25 prints the new čl. 27 st. 3 and 4 without '(3)' and '(4)', added as in st. 1 and 2; "
    "its words ('vaspitno-obrazovnog', 'vaspitači') are kept as published.",
    "Kept as published: čl. 24 st. 1 and the one-paragraph articles have no number, čl. 37 numbers its only paragraph "
    "'(1)'; čl. 55 has no title; the section title 'C. Prestanak rada predškolske ustanove' lacks the word "
    "'Odjeljak'; spaces before punctuation ('programom rada .', '(Izvještaj o radu )', '( Pripravnici)'); 'praćene "
    "realizacije' (čl. 50 st. 1 t. b)); čl. 52 still names the 'Skupština Distrikta BiH' as founder of 'Naša djeca' "
    "though čl. 6 and 8 now give that role to the Distrikt and the Vlada.",
]


def bd(folder: str, name: str) -> str:
    return BD + urllib.parse.quote(f"{folder}/{name}")


ACTS = [
    {
        "url": APOSO + "Okvirni-zakon-o-osnovnom-i-srednjem-obrazovanju-u-Bosni-i-Hercegovini.pdf",
        "jurisdiction": "state",
        "slug": "okvirni-zakon-o-osnovnom-i-srednjem-obrazovanju-u-bosni-i-hercegovini",
        "title": "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
        "gazette": "Službeni glasnik BiH 18/03",
        "options": ["--line-paragraphs", "--translate", "]\\", "ĆĐ",
                    "--line-start", "š", "Š",
                    "--replace", "VI - ULOGA I OBAVEZE šKOLE", "VI - ULOGA I OBAVEZE ŠKOLE",
                    "--replace", "X - UPRAVLJANJE OBRAZOVNIM SISTEMOM U šKOLAMA",
                    "X - UPRAVLJANJE OBRAZOVNIM SISTEMOM U ŠKOLAMA",
                    "--replace", "XII - ZAšTITA PRAVA", "XII - ZAŠTITA PRAVA",
                    "--replace", "1. školski organi i tijela", "1. Školski organi i tijela"],
        "notes": [
            "Text: Agency for Preschool, Primary and Secondary Education (Agencija za predškolsko, osnovno i srednje "
            "obrazovanje, aposo.gov.ba, 'Zakoni i propisi'), the original act as adopted on 27 and 30 June 2003 "
            "(Službeni glasnik BiH 18/03). No amending law (čl. 46–48 were repealed by another law, below): none in the act lists of Službeni glasnik BiH "
            "2003–2026 (scripts/corpus/gazette_toc.py --match OBRAZOVANJ, checked 2026-12-13; the 2003 issue list "
            "names the act in 18/03 of 1. 7. 2003)." + UNCHECKED,
            AGENCY_NOTE.format(year=2003, agency="APOSO"),
            "Paragraphs (stavovi) are not numbered in the source: each line that is not a list item is one "
            "paragraph. čl. 1 lists the act's chapters and sections ('I - Općeodredbe', '1. svrha obrazovanja', …) "
            "inside its text; they are kept as paragraphs and list items of čl. 1, not read as titles.",
            "The PDF's font prints a capital 'Š' as 'š' in some places and two letters in an old YU font "
            "(']' for 'Ć', '\\' for 'Đ'); the corrections below restore the capitals (no word is changed).",
            "čl. 46–48 (the Agency for Standards and Assessment and the Agency for Curricula) are repealed since 28. 11. 2007 by the "
            "Zakon o Agenciji za predškolsko, osnovno i srednje obrazovanje (88/07) čl. 17 st. 1: kept without text (MH-3006).",
        ],
        "repealed": {
            "articles": ["čl. 46", "čl. 47", "čl. 48"],
            "by": "88/07 čl. 17 st. 1 (Zakon o Agenciji za predškolsko, osnovno i srednje obrazovanje, Službeni glasnik BiH 88/07 of "
                  "20. 11. 2007, in force on the eighth day after publication: 28. 11. 2007)",
            "footnote": "(1) Stupanjem na snagu ovoga Zakona prestaju važiti čl. 46, 47. i 48. Okvirnog zakona o osnovnom i srednjem "
                        "obrazovanju u Bosni i Hercegovini (\"Službeni glasnik BiH\", broj 18/03).",
        },
    },
    {
        "url": APOSO + "Okvirni-zakon-o-srednjem-stru%C4%8Dnom-obrazovanju.pdf",
        "jurisdiction": "state",
        "slug": "okvirni-zakon-o-srednjem-strucnom-obrazovanju-i-obuci-u-bosni-i-hercegovini",
        "title": "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
        "gazette": "Službeni glasnik BiH 63/08",
        "options": [],
        "notes": [
            "Text: Agency for Preschool, Primary and Secondary Education (aposo.gov.ba, 'Zakoni i propisi'), the "
            "original act as adopted on 4 June and 23 July 2008 (Službeni glasnik BiH 63/08). No amending law: none in "
            "the act lists of Službeni glasnik BiH 2003–2026 (scripts/corpus/gazette_toc.py --match OBRAZOVANJ, "
            "checked 2026-12-13; 63/08 of 5. 8. 2008)." + UNCHECKED,
            AGENCY_NOTE.format(year=2008, agency="APOSO"),
            "Quirk kept as published: 'obljavljivanja' (čl. 25). Articles 1–3, 12, 14, 22, 24 and 25 have one "
            "unnumbered paragraph; the others number their paragraphs '(1)'.",
        ],
    },
    {
        "url": HEA + "105",
        "jurisdiction": "state",
        "slug": "okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini",
        "title": "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
        "gazette": "Službeni glasnik BiH 59/07, 59/09",
        "options": ["--line-paragraphs",
                    "--join", "Statut visokoškolske ustanove predviđa organizacionu strukturu",
                    "--join", "U formuliranju pravila, javna visokoškolska ustanova osigurava poštivanje važećeg",
                    "--join", "Visokoškolske ustanove počinju s prilagođavanjem studija ovom zakonu",
                    "--join", "Zakoni Republike Srpske i kantonalni zakoni iz oblasti visokog obrazovanja uskladit"],
        # Section titles the splitter cannot tell from text (a colon in the title, sub-numbers "4.1."): they end up as
        # the last paragraph of the article before them and are moved back to the "section" of the articles after.
        "titles": {
            "2. Visoko obrazovanje: ciljevi i značaj": "2. Visoko obrazovanje: ciljevi i značaj",
            "3. Ciklusi u visokom obrazovanju i evropski sistem prijenosa bodova (u daljnjem tekstu međunarodna "
            "oznaka: ECTS)": "3. Ciklusi u visokom obrazovanju i evropski sistem prijenosa bodova (u daljnjem "
                             "tekstu međunarodna oznaka: ECTS)",
            "4.1. Akreditacija visokoškolskih ustanova": "4. Agencija za razvoj visokog obrazovanja i osiguranje kvaliteta / 4.1. Akreditacija visokoškolskih ustanova",
            "4.2. Forma i sadržaj diplome i dodatka diplomi": "4. Agencija za razvoj visokog obrazovanja i osiguranje kvaliteta / 4.2. Forma i sadržaj diplome i dodatka diplomi",
            "4. 3. Statut i tijela Agencije": "4. Agencija za razvoj visokog obrazovanja i osiguranje kvaliteta / 4. 3. Statut i tijela Agencije",
            "4. 4. Finansiranje Agencije": "4. Agencija za razvoj visokog obrazovanja i osiguranje kvaliteta / 4. 4. Finansiranje Agencije",
        },
        "amendments": [
            {"act": "59/09", "url": HEA + "51", "file": "59-09-zakon-o-izmjeni-i-dopuni.pdf"},
        ],
        "notes": [
            "Text: Agency for Development of Higher Education and Quality Assurance (Agencija za razvoj visokog "
            "obrazovanja i osiguranje kvaliteta, hea.gov.ba, 'Zakoni'), the original act of 2007 (Službeni glasnik "
            "BiH 59/07; the file name says '59/07 i 59/09' but the text is the 2007 one), with the amending law "
            "Službeni glasnik BiH 59/09 (from the same page) applied by hand: čl. 6 gets a new paragraph 5, in čl. 61 "
            "st. 2 'dvije godine' becomes 'četiri godine'. Edits in "
            "scripts/corpus/amendments/state-okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini.json. "
            "No other amending law in the act lists of Službeni glasnik BiH 2003–2026 (gazette_toc.py --match "
            "OBRAZOVANJ, checked 2026-12-13: 59/07 of 7. 8. 2007 and 59/09 of 28. 7. 2009 only)." + UNCHECKED,
            AGENCY_NOTE.format(year="2007 and 2009", agency="HEA") + " The 2009 issue page lists the amending "
            "law's title (issue 59/09) without its text.",
            "Paragraphs (stavovi) are not numbered in the source: each line that is not a list item is one paragraph "
            "(the amending law counts them so: 'u članu 6. iza stava 4.'). Kept as published: the English terms in "
            "square brackets ('[the degree of Bachelor]', čl. 5) and the Council of Europe references "
            "('[R(97)1]', čl. 2), and a Cyrillic 'е' at the start of 'еvropskog' in čl. 53.",
        ],
    },
    {
        "url": bd("Zakon o obrazovanju u osnovnim i srednjim s--kolama",
                  "10B21-24 Zakon o obrazovanju u osnovnim i srednjim s--kolama Brc--ko distrikta BiH - "
                  "prec--is--c-eni tekst.pdf"),
        "jurisdiction": "brcko",
        "slug": "zakon-o-obrazovanju-u-osnovnim-i-srednjim-skolama-brcko-distrikta-bosne-i-hercegovine",
        "title": "Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)",
        "options": [],
        "split": [("čl. 40", 1)],
        "amendments": [
            {"act": "27/26", "file": "27-26-zakon-o-izmjenama-i-dopunama.pdf",
             "url": bd("Zakon o obrazovanju u osnovnim i srednjim s--kolama",
                       "11B27-26  Zakon o izmjenama i dopunam Zakona o obrazovanju u osnovnim i srednjim "
                       "s--kolama.pdf")},
            {"act": "35/26", "file": "35-26-ispravka.pdf",
             "url": bd("Zakon o obrazovanju u osnovnim i srednjim s--kolama", "12B35-26 Ispravka.pdf")},
        ],
        "notes": [
            "Text: Assembly of Brčko District (skupstinabd.ba, laws register), the official consolidated text "
            "(prečišćeni tekst) established by the Assembly's Legislative Commission on 11 June 2024 and published in "
            "Službeni glasnik Brčko distrikta BiH 21/24; its čl. 150 lists the original law (in force 24 April 2008) "
            "and amendments in force up to 6 October 2023. The Commission's enacting note before the title is left "
            "out.",
            "Applied by hand: the amending law of 9 September 2026 (Službeni glasnik Brčko distrikta BiH 27/26, in "
            "force on adoption), from the same register folder: new čl. 55 st. 3 and čl. 56 st. 3 (the following "
            "paragraphs renumbered; 27/26 prints the text of the new čl. 56 st. 3 without its number '(3)', which is added "
            "as in st. 3 of čl. 55) and new čl. 148b. Edits in scripts/corpus/amendments/"
            "brcko-zakon-o-obrazovanju-u-osnovnim-i-srednjim-skolama-brcko-distrikta-bosne-i-hercegovine.json. "
            "The correction 35/26 (30 October 2026) replaces 'primjerno vladanje' by 'uzorno vladanje' in čl. 1 and 2 "
            "of 27/26 in the Croatian edition only; this is the Bosnian edition, which keeps 'primjerno vladanje'. "
            "The register lists nothing later (checked 2026-12-13).",
            "Kept as published: čl. 40 prints its first three paragraphs without numbers, followed by '(4)' to "
            "'(6)'; čl. 118 st. 1 starts with an opening quotation mark '„' left from an amending law; čl. 117a–117c "
            "and 141–143 have no title.",
            "Kept as published (checked MH-264): čl. 39 st. 2 reads 'najkasnije do' and, on the next line, 'a) "
            "oktobra za tekuću školsku godinu.' The 21/24 PDF draws the 'a)' as text at the paragraph's indent (not "
            "at the indent of the list items a)–c) of st. 3), so it is in the published text, not a splitting error. "
            "It is a numbering slip: the previous official consolidated text in the same register folder (Službeni "
            "glasnik Brčko distrikta BiH 20/20) prints 'najkasnije do 1. oktobra za tekuću školsku godinu', and none "
            "of the amending laws between 20/20 and 21/24 (24/20, 1/23, 31/23; 1/23 čl. 12 replaces čl. 39 st. 6 and "
            "adds st. 7 only) nor 27/26 and 35/26 change st. 2. Read the deadline as 1 October. No other article of "
            "the act has a list label where a day number belongs.",
        ],
    },
    {
        "url": bd("Zakon o visokom obrazovanju u Brc--ko distriktu",
                  "05B21-24 Zakon o visokom obrazovanju u Brc--ko distriktu BiH - prec--is--c-eni tekst.pdf"),
        "jurisdiction": "brcko",
        "slug": "zakon-o-visokom-obrazovanju-u-brcko-distriktu-bosne-i-hercegovine",
        "title": "Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 4/26",
        # čl. 14a and 70a are headed without the word "Član" (MH-578)
        "options": ["--replace", "14a (Nadležnosti Pododjeljenja za visoko obrazovanje i nauku)", "Član 14a (Nadležnosti Pododjeljenja za visoko obrazovanje i nauku)",
                    "--replace", "70a (Licenciranje studijskih programa)", "Član 70a (Licenciranje studijskih programa)"],
        "amendments": [
            {"act": "4/26", "file": "4-26-zakon-o-izmjeni-i-dopunama.pdf",
             "url": bd("Zakon o visokom obrazovanju u Brc--ko distriktu",
                       "06B04-26. Zakon o izmjeni i dopunama Zakona o visokom obrazovanju.pdf")},
        ],
        "notes": [
            "Text: Assembly of Brčko District (skupstinabd.ba, laws register), the official consolidated text "
            "(prečišćeni tekst) established by the Assembly's Legislative Commission on 11 June 2024 and published in "
            "Službeni glasnik Brčko distrikta BiH 21/24; its čl. 164 lists the original law (in force 24 October "
            "2009) and amendments in force on 17 July 2018, 8 May 2020 and 20 December 2022. The Commission's "
            "enacting note before the title is left out.",
            "Applied by hand: the amending law of 28 January 2026 (Službeni glasnik Brčko distrikta BiH 4/26, in "
            "force on the eighth day after publication), from the same register folder: čl. 12 st. 1 t. d) and "
            "čl. 13 st. 1 t. d) replaced, words added to čl. 14 st. 1 t. e) and čl. 35 st. 5, new čl. 35a. Edits in "
            "scripts/corpus/amendments/brcko-zakon-o-visokom-obrazovanju-u-brcko-distriktu-bosne-i-hercegovine.json. "
            "The register lists nothing later (checked 2026-12-13).",
            "How 4/26 was read: čl. 3 deletes the semicolon at the end of čl. 14 st. 1 t. e) and adds words, and "
            "čl. 4 replaces the full stop of čl. 35 st. 5 by a comma and adds words; neither gives a new final "
            "punctuation mark, so both provisions now end without one, as the amendment literally reads. The new "
            "t. d) of čl. 13 is printed as '… za Distrikt;.“'; the full stop after the semicolon is taken as the "
            "end of the amending sentence and left out. In čl. 35a st. 3 t. d) the amending law has a footnote on "
            "'višom silom': '1 Višom silom se smatraju svi slučajevi, odnosno neočekivani događaji, na koje "
            "učesnici u postupku ne mogu svojim činjenjem ili nečinjenjem imati nikakvog uticaja' (the splitter "
            "keeps no footnotes; it is recorded here verbatim).",
            "Kept as published: čl. 14 prints its only paragraph without a number. The consolidated text heads čl. 14a "
            "and 70a (70a inserted by 44/22 čl. 11) '14a (Nadležnosti Pododjeljenja za visoko obrazovanje i nauku)' "
            "and '70a (Licenciranje studijskih programa)', without the word 'Član' of every other heading; the word is "
            "added to those two lines only so that the splitter starts an article there (MH-578; the text is "
            "unchanged).",
            "Amending laws read on the Assembly's prints (MH-543, MH-557; same register folder): 30/09 adopted at the "
            "7th extraordinary session on 23 September 2009, in force on the eighth day after publication (24 "
            "October 2009 by čl. 164); 29/18 adopted on 4 July 2018 (Broj: 01-02-416/18; its čl. 18 inserted čl. "
            "160a, its čl. 19 replaced čl. 161, its čl. 14 added čl. 154 st. 7; in force 17 July 2018 by čl. 164); "
            "44/22 adopted at the 33rd regular session on 30 November 2022 (Broj: 01-02-5725/22; its čl. 11 inserted "
            "čl. 70a, čl. 16 replaced čl. 128 st. 2, čl. 17 inserted čl. 160b; in force 20 December 2022 by "
            "čl. 164).",
        ],
    },
    {
        "url": APOSO + "Okvirni-zakon-o-pred%C5%A1kolskom-odgoju-i-obrazovanju-u-Bosni-i-Hercegovini.pdf",
        "jurisdiction": "state",
        "slug": "okvirni-zakon-o-predskolskom-odgoju-i-obrazovanju-u-bosni-i-hercegovini",
        "title": "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
        "gazette": "Službeni glasnik BiH 88/07",
        "published": {"issue": "88/07", "date": "2007-11-20",
                      "source": "the gazette page's masthead: 'Godina XI Utorak, 20. novembra/studenoga 2007. godine'"},
        "options": ["--translate", "]\\", "ĆĐ",
                    "--replace", "(Sredstva za djecu iz hraniteljskih porodica) Smještaj djece u predškolske ustanove "
                    "za djecu iz hraniteljskih porodica finansira se pod istim uvjetima.",
                    "(Sredstva za djecu iz hraniteljskih porodica)\nSmještaj djece u predškolske ustanove za djecu iz "
                    "hraniteljskih porodica finansira se pod istim uvjetima."],
        "notes": [
            "Text: Agency for Preschool, Primary and Secondary Education (aposo.gov.ba, 'Zakoni i propisi'), a page of "
            "Službeni glasnik BiH 88/07 of 20 November 2007 (Bosnian edition) with the act as adopted by the House of "
            "Representatives on 11 and 30 October and the House of Peoples on 29 October 2007 (MH-418). No amending law: none in the act lists of Službeni glasnik BiH 2007–2026 "
            "(scripts/corpus/gazette_toc.py --match PREDSKOLSK, checked 2026-12-16)." + UNCHECKED,
            "The gazette page's title lines, masthead and signatures are left out. Its fonts map two letters of an old YU "
            "font to ']' (Ć) and '\\' (Đ), corrected below; they occur only in division titles ('DIO TREĆI', "
            "'RUKOVOĐENJE', 'UREĐIVANJE', 'PRAĆENJE', 'PROVOĐENJEM').",
            "Kept as published: there is no 'DIO DRUGI' (the parts run DIO PRVI, DIO TREĆI, …) and two parts are "
            "numbered 'DIO SEDMI' ('FINANSIRANJE' over čl. 40–47 and 'PRAĆENJE I NADZOR NAD PROVOĐENJEM ZAKONA' over "
            "čl. 48). Paragraphs are numbered '(1)' where an article has more than one.",
            "čl. 47's title '(Sredstva za djecu iz hraniteljskih porodica)' comes out of the text layer on the line of "
            "the article's sentence; it is put on its own line, as every other title (correction below).",
        ],
    },
    {
        "url": RS_ASSEMBLY + "Zakon.%20o%20obrazovanju%20odraslih_la.zip",
        "jurisdiction": "rs",
        "slug": "zakon-o-obrazovanju-odraslih",
        "title": "Zakon o obrazovanju odraslih",
        "gazette": "Službeni glasnik Republike Srpske 111/21",
        "published": {"issue": "111/21", "date": "2021-12-09",
                      "source": "the gazette page's running head '9.12.2021. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 111' "
                                "(page 11, posted by the RS Ministry of the Interior, read from the Wayback Machine)"},
        "options": ["--word-numbering"],
        "notes": [
            "Text: National Assembly of RS (narodnaskupstinars.net, law page 'Zakon o obrazovanju odraslih', "
            "Službeni glasnik 111/21, dated 14.12.2021), the adopted Latin text (DOCX in a ZIP) of 25 November 2021, "
            "with Word's automatic paragraph and item numbers ('(1)', '1)') written into the text by --word-numbering "
            "(without it, the first paragraph of čl. 16 and 26 has no number). čl. 54 repeals the earlier law (59/09, "
            "1/12). No amending law: the Assembly's list of adopted laws (filters 'obrazovanju odraslih', 'odraslih') "
            "shows only 59/09, its amendment 1/12 and 111/21, and the act lists of Službeni glasnik Republike Srpske "
            "2021–2026 (gazette_toc.py --match ODRASLIH) show nothing later (checked 2026-12-16).",
            "Checked against the gazette page: only page 11 of issue 111/21 (9 December 2021) could be read, from the "
            "Ministry of the Interior's copy of the issue's pages that carry the Zakon o dopunama Zakona o republičkoj "
            "upravi (mup.vladars.rs, file 'ZAKONA O DOPUNAMA ZAKONA O REPUBLICKOJ UPRAVI (Sluzbeni glasnik RS, broj "
            "111.21).pdf', snapshot web.archive.org/web/20240714110116); transliterated, its text from čl. 50 st. 2 to "
            "čl. 55 is word for word the Assembly's. The Ministry of Education and Culture's copy of the law "
            "(vladars.rs, PAO/Srednje_obrazovanje, 'Закон о образовању одраслих.pdf', snapshot 20260113134836) has no "
            "text layer and nothing a renderer of filled outlines draws, so the rest (čl. 1 to čl. 50 st. 1) is the "
            "Assembly's text, not checked against the gazette.",
            "Kept as in the Assembly's text: 'oa pola' (čl. 8, for 'oba pola'), 'Ciljevi obrazovanje odraslih su' "
            "(čl. 3). Articles have no titles; the chapter titles 'GLAVA …' are recorded as part.",
        ],
    },
    {
        "url": bd("Zakon o obrazovanju odraslih", "001 50-18 Zakon o obrazovanju odraslih B.pdf"),
        "jurisdiction": "brcko",
        "slug": "zakon-o-obrazovanju-odraslih-u-brcko-distriktu-bosne-i-hercegovine",
        "title": "Zakon o obrazovanju odraslih u Brčko distriktu Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 50/18",
        "options": ["--drop", "BOSNA I HERCEGOVINA", "f) „generički deskriptori"],
        "notes": [
            "Text: Assembly of Brčko District (skupstinabd.ba, laws register, folder 'Zakon o obrazovanju odraslih'), the "
            "law as adopted on 30 October 2018, filed as '001 50-18' (Službeni glasnik Brčko distrikta BiH 50/18); the "
            "folder holds no amending act (checked 2026-12-16). The Assembly's enacting clause before the title is left "
            "out. The publication day of 50/18 is not on record here (the gazette's site, bdcentral.net, does not "
            "answer from the runner), so meta.json has no 'published'.",
            "The Assembly's letterhead, printed at the top of the second page inside čl. 2, is left out (the lines "
            "from 'BOSNA I HERCEGOVINA' to the address line). Paragraphs are numbered '(1)' where an article has more "
            "than one.",
        ],
    },
    {
        "url": bd(PRESCHOOL, "01B13-07 Zakon o preds--kolskom obrazovanju Brc--ko Distrikta BiH.pdf"),
        "jurisdiction": "brcko",
        "slug": "zakon-o-predskolskom-vaspitanju-i-obrazovanju-u-brcko-distriktu-bosne-i-hercegovine",
        "title": "Zakon o predškolskom vaspitanju i obrazovanju u Brčko distriktu Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 13/07, 19/07, 39/08, 21/10, 48/16, 22/17, 24/20, 13/21, 13/22, "
                   "31/23, 31/25",
        "options": ["--translate", "ñð", "đĐ",
                    "--join", "(2) Inicijativu za pokretanje postupka za razrješenje direktora",
                    "--join", "(3) Stručnim aktivom rukovodi predsjednik aktiva",
                    "--replace", "(Prilagođeni programi) Prilagođenim programom predškolskog odgoja i "
                    "obrazovanja utvrđuju se ciljevi i zadaci sadržaja i oblici odgojno-obrazovnog rada za djecu s "
                    "lakšim poteškoćama u psihomotornom razvoju.",
                    "(Prilagođeni programi)\nPrilagođenim programom predškolskog odgoja i obrazovanja "
                    "utvrđuju se ciljevi i zadaci sadržaja i oblici odgojno-obrazovnog rada za djecu s lakšim "
                    "poteškoćama u psihomotornom razvoju.",
                    "--replace", "(Stupanje na snagu ) Ovaj zakon stupa na snagu 8. (osmog) dana od dana objavljivanja "
                    "u «Službenom glasniku Brčko distrikta Bosne i Hercegovine».",
                    "(Stupanje na snagu )\nOvaj zakon stupa na snagu 8. (osmog) dana od dana objavljivanja u "
                    "«Službenom glasniku Brčko distrikta Bosne i Hercegovine»."],
        "divisions": [("čl. 16", "C. Prestanak rada predškolske ustanove")],
        "amendment_translate": ("ñð", "đĐ"),
        "amendments": [
            {"act": "19/07", "file": "19-07-zakon-o-izmjeni.pdf",
             "url": bd(PRESCHOOL, "02B19-07 Zakon o izmjenama Zakona o preds--kolskom odgoju i obrazovanju.pdf")},
            {"act": "39/08", "file": "39-08-zakon-o-izmjenama-i-dopunama.pdf",
             "url": bd(PRESCHOOL, "03B39-08 Zakon o izmjenama i dopunama Zakona o preds--kolskom obrazovanju.pdf")},
            {"act": "21/10", "file": "21-10-zakon-o-izmjenama-i-dopunama.pdf",
             "url": bd(PRESCHOOL, "04B21-10 Zakon o izmjenama i dopunama Zakona preds--kolskom odgoju i "
                                  "obrazovanju.pdf")},
            {"act": "48/16", "file": "48-16-zakon-o-izmjenama-i-dopunama.pdf",
             "url": bd(PRESCHOOL, "05B48-16 Zakon o izmjenama i dopunama Zakona o preds--kolskom odgoju i "
                                  "obrazovanju u Brc--ko distriktu BiH B.pdf")},
            {"act": "22/17", "file": "22-17-zakon-o-izmjeni.pdf",
             "url": bd(PRESCHOOL, "06B22-17 Zakon o izmjeni Zakona o preds--kolskom odgoju i obrazovanju u Brc--ko "
                                  "distriktu BiH.pdf")},
            {"act": "24/20", "file": "24-20-zakon-o-dopunama.pdf",
             "url": bd(PRESCHOOL, "07B24-20 Zakon o dopunama Zakona o preds--kolskom odgoju i obrazovanju.pdf")},
            {"act": "13/21", "file": "13-21-zakon-o-izmjenama.pdf",
             "url": bd(PRESCHOOL, "08B13-21 Zakon o izmjenama Zakona o preds--kolskom vaspitanju i obrazovanju.pdf")},
            {"act": "13/22", "file": "13-22-zakon-o-izmjenama-i-dopunama.pdf",
             "url": bd(PRESCHOOL, "09B13-22  Zakon o izmjenama i dopunama Zakona o preds--kolskom odgoju i "
                                  "obrazovanju u Brc--ko distriktu BiH.pdf")},
            {"act": "31/23", "file": "31-23-zakon-o-izmjenama.pdf",
             "url": bd(PRESCHOOL, "10B31-23  Zakon o izmjenama Zakona o preds+kolskom vaspitanju i obrazovanju.pdf")},
            {"act": "31/25", "file": "31-25-zakon-o-izmjeni.pdf",
             "url": bd(PRESCHOOL, "11B31-25 Zakon o izmjeni Zakona o preds--kolskom vaspitanju i obrazovanju.pdf")},
        ],
        "notes": PRESCHOOL_NOTES,
    },
]


def folder(act: dict) -> Path:
    return ROOT / "corpus" / act["jurisdiction"] / act["slug"]


def raw_file(act: dict, offline: bool) -> Path | None:
    """The main original in raw/ for --offline (the one file not named after an amendment)."""
    if not offline:
        return None
    names = {a["file"] for a in act.get("amendments", [])}
    raws = [p for p in sorted((folder(act) / "raw").glob("*")) if p.name not in names]
    if len(raws) != 1:
        raise SystemExit(f"--offline: expected one original in raw/ for {act['slug']}, found {len(raws)}")
    return raws[0]


def command(act: dict, offline: bool) -> list[str]:
    cmd = [sys.executable, str(HERE / "fetch_act.py"), act["url"], "--jurisdiction", act["jurisdiction"],
           "--slug", act["slug"], "--title", act["title"], "--gazette", act["gazette"], "--force"]
    if act.get("consolidated"):
        cmd.append("--consolidated")
    raw = raw_file(act, offline)
    if raw:
        cmd += ["--file", str(raw)]
    cmd += act["options"]
    for note in act["notes"]:
        cmd += ["--note", note]
    return cmd


def fetch_amendment(act: dict, amendment: dict, offline: bool) -> str:
    """The amending act's text (pdf_text.py), downloaded to the act's raw/ folder."""
    from pdf_text import pdf_lines  # noqa: PLC0415
    path = folder(act) / "raw" / amendment["file"]
    if not offline:
        request = urllib.request.Request(amendment["url"], headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(request, timeout=120) as response:
            path.write_bytes(response.read())
    return "\n".join(pdf_lines(path.read_bytes()))


def squeeze(text: str) -> str:
    """For comparing inserted text with the amending act: no whitespace, quotation marks or case."""
    return "".join(c for c in text if not c.isspace() and c not in "„“”\"").casefold()


def inserted(edit: dict) -> list[str]:
    if "words" in edit:
        # the words the amending act prints, where the edit's text also carries what it does not print (a list label,
        # the paragraph's number, the case form of a replaced word): those words are checked instead
        return edit["words"]
    if edit["op"] in ("insert_paragraph", "replace_paragraph"):
        return [edit["text"]]
    if edit["op"] == "insert_article":
        return [edit["article"].get("heading", "")] + edit["article"]["paragraphs"]
    if edit["op"] == "replace_article":
        return edit["paragraphs"]
    if edit["op"] == "set_title" and edit["field"] == "heading":
        return [edit["text"]]
    if edit["op"] == "replace":
        # words added after the old text ("briše se tačka-zarez i dodaju se riječi: …"): check only the words added
        kept = edit["old"].rstrip(".;,")
        new = edit["new"]
        return [new[len(kept):].lstrip(" .;,")] if new.startswith(kept) else [new]
    return []


def apply_amendments(act: dict, offline: bool) -> None:
    base = folder(act)
    edits_path = HERE / "amendments" / f"{act['jurisdiction']}-{act['slug']}.json"
    edits = json.loads(edits_path.read_text(encoding="utf8"))
    texts = {a["act"]: fetch_amendment(act, a, offline) for a in act["amendments"]}
    if act.get("amendment_translate"):   # an amending act's PDF in the same old YU font as its base text
        table = str.maketrans(*act["amendment_translate"])
        texts = {k: v.translate(table) for k, v in texts.items()}
    texts = {k: squeeze(v) for k, v in texts.items()}
    problems = []
    for edit in edits:
        source = texts[edit["by"].split()[0]]
        for text in inserted(edit):
            # "(4) " for "(3) ": a renumbering the amending act states in words, not as text
            # a new paragraph's number "(3) " may be stated only in words ("dodaje se novi stav 3 koji glasi:")
            bare = re.sub(r"^\(\d+\)\s*", "", text)
            if text and not (edit["op"] == "replace" and len(text) < 8) and squeeze(bare) not in source:
                problems.append(f"{edit['by']}: not in the amending act: {text[:70]!r}")
    if problems:
        raise SystemExit("\n".join(problems))
    articles = [json.loads(line) for line in (base / "articles.jsonl").read_text(encoding="utf8").splitlines()]
    try:
        log = amend.apply(articles, edits)
    except amend.EditError as e:
        raise SystemExit(f"{act['slug']}: {e}")
    sequence = check_sequence(articles)
    if sequence:
        raise SystemExit(f"{act['slug']}: irregular article sequence after the amendments: {sequence}")
    write(act, articles, [a["url"] for a in act["amendments"]],
          [f"{len(log)} edits applied by scripts/corpus/education.py (amend.py); every inserted text was found in "
           "the amending act."])
    print(f"{base.relative_to(ROOT)}: {count_articles(articles)} articles after {len(log)} edits")


def set_published(act: dict) -> None:
    """The first issue's publication day (read from the gazette page, never guessed) for the deadline checks of
    scripts/lint (docs/method/mechanical-errors.md, "Mechanical errors")."""
    path = folder(act) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["published"] = act["published"]
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


def split_paragraphs(act: dict) -> None:
    """Paragraphs the source prints without numbers inside a numbered article are run together by the splitter;
    each of their lines becomes its own paragraph again."""
    articles = [json.loads(line) for line in (folder(act) / "articles.jsonl").read_text(encoding="utf8").splitlines()]
    notes = []
    for ident, paragraph in act["split"]:
        a = next(a for a in articles if a["article"] == ident)
        parts = a["paragraphs"][paragraph - 1].split("\n")
        a["paragraphs"][paragraph - 1:paragraph] = parts
        notes.append(f"{ident}: its unnumbered paragraph {paragraph} holds {len(parts)} lines, one paragraph each "
                     f"(split into {len(parts)} paragraphs, whitespace only).")
    write(act, articles, [], notes)


def move_divisions(act: dict) -> None:
    """A division title the splitter did not recognise ("C. Prestanak rada …" without the word "Odjeljak") is left as
    the last line of the article before it: it is removed there and becomes the last level of the "part" of the
    articles after it, up to the next division the splitter found."""
    articles = [json.loads(line) for line in (folder(act) / "articles.jsonl").read_text(encoding="utf8").splitlines()]
    notes = []
    for ident, title in act["divisions"]:
        i = next(n for n, a in enumerate(articles) if a["article"] == ident)
        lines = articles[i]["paragraphs"][-1].split("\n")
        if lines[-1] != title:
            raise SystemExit(f"{act['slug']}: {ident} does not end with the line {title!r}")
        articles[i]["paragraphs"][-1] = "\n".join(lines[:-1])
        part = articles[i]["part"]
        moved = []
        for a in articles[i + 1:]:
            if a.get("part") != part:
                break
            a["part"] = part.rsplit(" / ", 1)[0] + " / " + title
            moved.append(a["article"])
        notes.append(f"The division title {title!r}, printed without the word 'Odjeljak' that the other sections of "
                     f"its chapter carry, was left by the splitter as the last line of {ident}; it is the part of "
                     f"{', '.join(moved)} (the text is unchanged).")
    write(act, articles, [], notes)


def move_titles(act: dict) -> None:
    """Section titles left as the last paragraph of the article before them become the "section" of the articles
    that follow, up to the next title the splitter found."""
    articles = [json.loads(line) for line in (folder(act) / "articles.jsonl").read_text(encoding="utf8").splitlines()]
    titles = dict(act["titles"])
    previous, current, moved = None, None, []
    for a in articles:
        if a.get("section") != previous:   # a title the splitter found
            previous = current = a.get("section")
        if current:
            a["section"] = current
        if a["paragraphs"] and a["paragraphs"][-1] in titles:
            title = a["paragraphs"].pop()
            current = titles.pop(title)
            moved.append(f"'{title}' (after {a['article']})")
    if titles:
        raise SystemExit(f"{act['slug']}: titles not found at the end of an article: {list(titles)}")
    write(act, articles, [], ["Section titles with a colon or a sub-number, which the splitter left as the last "
                              "paragraph of the article before them, are section titles again: " + ", ".join(moved)
                              + "; sub-sections are written '4. … / 4.1. …'."])


def repeal_articles(act: dict) -> None:
    """Articles another law repealed: their text goes, their titles stay, meta.json 'repealed' names the law (MH-3006)."""
    spec, base = act["repealed"], folder(act)
    articles = [json.loads(line) for line in (base / "articles.jsonl").read_text(encoding="utf8").splitlines()]
    amend.repeal(articles, {"article": spec["articles"][0], "through": spec["articles"][-1]})
    write(act, articles, [], [])
    meta = json.loads((base / "meta.json").read_text(encoding="utf8"))
    meta["repealed"] = {a: {"by": spec["by"], "footnote": spec["footnote"], "kind": "act"} for a in spec["articles"]}
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


def write(act: dict, articles: list[dict], urls: list[str], notes: list[str]) -> None:
    base = folder(act)
    meta = json.loads((base / "meta.json").read_text(encoding="utf8"))
    meta["source_urls"] += [u for u in urls if u not in meta["source_urls"]]
    meta["articles"] = count_articles(articles)
    meta["notes"] = meta.get("notes", []) + notes
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with open(base / "articles.jsonl", "w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS], help="ingest one act")
    args = parser.parse_args()
    for act in ACTS:
        if args.only and act["slug"] != args.only:
            continue
        result = subprocess.run(command(act, args.offline), stderr=subprocess.PIPE, text=True)
        for line in result.stderr.splitlines():
            if not line.startswith("pdf: "):   # dropped running headers and footnotes; see pdf_text.py
                print(line, file=sys.stderr)
        if result.returncode:
            return result.returncode
        if act.get("published"):
            set_published(act)
        if act.get("split"):
            split_paragraphs(act)
        if act.get("titles"):
            move_titles(act)
        if act.get("divisions"):
            move_divisions(act)
        if act.get("repealed"):
            repeal_articles(act)
        if act.get("amendments"):
            apply_amendments(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
