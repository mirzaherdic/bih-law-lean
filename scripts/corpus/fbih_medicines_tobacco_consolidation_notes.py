"""The meta.json notes of the ten acts built by fbih_medicines_tobacco_consolidation.py (MH-3093)."""

LISTS = ("Act lists of Službene novine FBiH 2003 to 101/26 on sluzbenilist.ba (gazette_toc.py --gazette fbih, read 2026-12-29): {} The lists give "
         "titles only, so a change inside another act would not show. Not conclusive (no act listed): 2012/072, 2018/090, 2019/059, 061, 2022/004, 005.")
MINISTRY = "the Federal Ministry of Health's copy of the gazette pages (fmoh.gov.ba, PDF with a text layer)"
FORM = "Not ingested: the form (Prilog 1)"

NOTES = {
    "medicines": [
        "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 109/12 (19. 12. 2012), in force on the eighth day after publication, 27. 12. 2012 (čl. 20). "
        "It repealed the Zakon o lijekovima 51/01 and 29/05 (čl. 17). 'Državni zakon' is the state law on medicines and medical devices, Službeni glasnik BiH 58/08. MH-3093.",
        "Text: " + MINISTRY + ", which print the law in Bosnian, Croatian and Serbian; the Bosnian text is taken. On every run the script compares it word for word with the Government's old "
        "register (the same words, without the numbers 'I.' and '1.' of two titles; the register lists the law under 110/12 by mistake) and the other two versions by articles, list items and numbers.",
        LISTS.format("no act amends or repeals this law."),
        "Paragraphs are not numbered and are cited by position ('stava 1. ovog člana'). The title '1. Liste lijekova' (no 2. follows) is in `section`.",
        "Kept as printed: 'orginatora' (čl. 9 st. 3); 'br.' before a single gazette number (čl. 1, 6).",
        "Čl. 17 st. 2 keeps older federal rulebooks in application until new ones are made; which of them still apply was not checked.",
    ],
    "accreditation": [
        "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 59/05 (12. 10. 2005), in force on the eighth day after publication, 20. 10. 2005 (čl. 56). MH-3093.",
        "Not an official consolidated text: 59/05 with 52/11 (12. 8. 2011, in force on the next day, 13. 8. 2011) and 6/17 (27. 1. 2017, in force on 4. 2. 2017) applied by "
        "scripts/corpus/fbih_medicines_tobacco_consolidation.py (amend.py, 11 edits). Every inserted text is checked against the gazette page of the amending act.",
        "Text of 59/05: the Federal Ministry of Health's retyped copy (PDF; its fonts give wrong code points for č, ž and đ, which are set right), corrected from the gazette pages 5001–5007 that the "
        "Ministry of Health of Canton Sarajevo posts (mz.ks.gov.ba, letters drawn as outlines, read from a rendering of p. 5002–5007): 'farmaceutsko-inspekcijskog' in čl. 20 st. 1, and in čl. 33 the "
        "sentence 'Nakon toga Agencija će se samofinansirati.', which the gazette prints at the end of st. 4 and the copy as a paragraph of its own.",
        "52/11 and 6/17: the Ministry's copies of the gazette pages. 52/11 is printed in Serbian (Latin letters), Bosnian and Croatian; the Bosnian text is used.",
        "Reading of 52/11: čl. 1 deletes 'alineja 10' 'u članu 4. u stavu 2. u tački b)'. Čl. 4 has one paragraph; counted from the indent after point b) of the definition 'Standard', the tenth is "
        "'Savjetodavno vijeće', the body 52/11 abolishes. Čl. 8 deletes st. 4 of čl. 33, and with it both sentences on the first three years and on self-financing.",
        "Čl. 24 and 25 (the Advisory Council) are deleted without renumbering: kept as entries '(brisano)' under their title. The abbreviations 'Ministarstvo' and 'kantonalno ministarstvo', which the deleted indent of "
        "čl. 4 introduced, are still used. 6/17 changes only the word 'pet' in čl. 26 st. 2, which gives 'tri članova'.",
        "Transitional provisions not in the text. 52/11 čl. 10: the minister's rules on the criteria for the board within 30 days, the board and the director appointed within 90 days, the statute aligned "
        "within 120 days of the appointment. 6/17 čl. 2: the rules aligned within 30 days, the board appointed within 60 days, the statute aligned within 60 days of the appointment.",
        LISTS.format("no other act amends or repeals this law. Not ingested: the start of the Agency's work 68/05; its statute 94/07, 96/14, 31/16; rulebooks on its board 57/11 and 79/13, 19/17, 28/18."),
        "Paragraphs are not numbered and are cited by position; the indents print '–', written '-'. The titles between articles are in `section`. Čl. 34 st. 2 cites the health care law 29/97, since replaced; "
        "čl. 46 st. 1 cites 'čl. 40. i 45.' for the procedure of renewal, as printed. Čl. 45 st. 2 prints two documents in its first indent.",
    ],
    "tobacco": [
        "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 38/22 (20. 5. 2022), in force on the eighth day after publication, 28. 5. 2022, and applied a year later (čl. 45). Fines are "
        "collected only after a further 12 months (čl. 41 st. 5), and parts of it apply only when Republika Srpska and Brčko District apply a like rule (čl. 41 st. 3). It repealed the law 6/98, 35/98, 11/99, 50/11 (čl. 44). MH-3093.",
        "Text: " + MINISTRY + ", Bosnian text. On every run the script compares it word for word with the Government's register of laws of 2022: the same words. The hyphens of 'ugljen-monoksida', "
        "'vaspitno-obrazovnih' and 'audio-vizuelnim', lost at line ends, are taken from the register.",
        LISTS.format("no act amends or repeals this law; two rulebooks, both 41/24, are in the corpus. The minister's act on the labelling of packages (čl. 14 st. 3, čl. 42) was not found in the lists: until it is made the rulebook 57/11 applies (čl. 42 st. 2), not ingested."),
        "Sentences the page sets on a new line without a number belong to the paragraph above them (čl. 6 st. 6, čl. 7 st. 4, čl. 16 st. 3, čl. 41 st. 3); the register prints them without a break.",
        "Kept as printed: 'u daljnjem tekstu zakona:' (čl. 6 st. 1), 'cigarate' (čl. 3 st. 2), 'ovoj točki' and 'te člana 20.' (čl. 41 st. 3), 'razmijenjivati' (čl. 24 st. 3). References that may be slips: čl. 24 st. 6 'članom 6.' for the ban on "
        "aromas (aromas are in čl. 8), čl. 42 st. 1 b) 'iz člana 15.' for the act on labelling (čl. 14 st. 3), čl. 33 st. 1 d) 'u skladu sa članom 18.' for reports (čl. 10, 11, 17).",
    ],
    "smoking-rooms": [
        "Rulebook of the Federal Minister of Health under čl. 7 st. 7 and čl. 42 st. 1 a) of the tobacco law 38/22, Službene novine Federacije BiH 41/24 (5. 6. 2024), no. 01-02-2959/24, in force on the eighth day after publication, 13. 6. 2024 (čl. 24). MH-3093.",
        "Text: " + MINISTRY + ", which print the rulebook in Serbian, Bosnian and Croatian; the Bosnian text is taken. On every run the script compares the three: the same articles, paragraphs, list items and numbers.",
        LISTS.format("no act amends or repeals this rulebook."),
        "Prilog 1 and 2 describe the signs in words and are entries here, each one paragraph; the drawn signs are not in the file.",
        "Kept as printed: 'iz stava (1.)', 'slijedeće' (čl. 11), 'zatvorenoga javnog prostora' (čl. 10 j), 'Oznaka se štampaju' (Prilog 1, 2), and in čl. 6 i) and čl. 10 j) 'iz prostorije za pušenje', where the points speak of a 'prostor'. "
        "Čl. 22, on sending the decision, cites čl. 9, 11 and 12 and not čl. 10, unlike čl. 14 and 21.",
    ],
    "signs": [
        "Rulebook of the Federal Minister of Health under čl. 25 st. 7 of the tobacco law 38/22, Službene novine Federacije BiH 41/24 (5. 6. 2024), no. 01-02-2960/24, in force on the eighth day after publication, 13. 6. 2024 (čl. 4). MH-3093.",
        "Text: " + MINISTRY + ", which print the rulebook in Serbian, Bosnian and Croatian; the Bosnian text is taken. On every run the script compares the three: the same articles, paragraphs and numbers.",
        LISTS.format("no act amends or repeals this rulebook."),
        "Not ingested: Prilog 1 and 2, the drawn signs. A Cyrillic 'ј' typed in 'objavljivanja' (čl. 4) is written with the Latin letter. Kept as printed: 'iz stava (1.)' (čl. 3 st. 2).",
    ],
    "consolidation": [
        "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 34/22 (6. 5. 2022), in force on the eighth day after publication, 14. 5. 2022 (čl. 33). MH-3093.",
        "Not an official consolidated text: 34/22 with the correction (ispravka) 77/22 of 28. 9. 2022 applied by scripts/corpus/fbih_medicines_tobacco_consolidation.py (amend.py, 1 edit): in čl. 31 st. 2, first indent, 'član 12.' became 'član 15.', "
        "in all three languages. The correction was read as the Parliament posts it, not on the gazette page.",
        "Text: " + MINISTRY + ", Bosnian text; its fonts give wrong code points for č, ž and đ, which are set right. On every run the script compares it word for word with the Government's register of laws of 2022: the same words; the hyphen of 'univerzitetsko-kliničkih' "
        "(čl. 20, title), lost at a line end, is taken from the register.",
        LISTS.format("no act amends or repeals this law; its four rulebooks 52/22 and 101/22 are in the corpus. Decisions on single hospitals and on the commission (87/22, 88/22, 90/22, 99/22, 30/23, 16/26) are not ingested. No act on the end of the procedure "
                     "(čl. 27 st. 4) or on taking over tax debt (čl. 15 st. 4) was found in the lists."),
        "The paragraphs of čl. 15 are printed '1)' to '4)', though the article cites them as 'st. (1) i (2)'. The sub-parts 'DIO A' to 'DIO D' of part III are in `section`.",
        "Kept as printed: 'zvršno tijelo vlasti' (čl. 19 st. 4), 'u iznosu 500 KM' (čl. 29 st. 2), 'proglašenju' (čl. 25 st. 3), 'upravni odbor … dužno je' (čl. 30 st. 1), quotation marks and spaces in hospital names (čl. 21 st. 4). The amounts of čl. 20 st. 3 (119 million KM) and čl. 21 st. 4 (106 million KM) add up.",
    ],
    "application": [
        "Rulebook of the Federal Minister of Health under čl. 5 st. 4 of the law on financial consolidation 34/22, Službene novine Federacije BiH 52/22 (1. 7. 2022), no. 06-02-3926/22, in force on the eighth day after publication, 9. 7. 2022 (čl. 7). MH-3093.",
        "Text: " + MINISTRY + ". The file holds only the Croatian text, which is taken ('Članak' in the source); the Bosnian and Serbian ones were not found, so no second text was compared.",
        LISTS.format("no act amends or repeals this rulebook."),
        "Kept as printed: 'restruktuiranja' beside 'restrukturiranje', the title of the law with 'i/ili', a closing bracket without an opening one (čl. 1), 'ministrastvu' (čl. 3 st. 1). Three articles have the same title '(Sadržaj dokumentacije)'.",
    ],
    "programme": [
        "Rulebook of the Federal Minister of Health under čl. 19 st. 6 of the law on financial consolidation 34/22, Službene novine Federacije BiH 52/22 (1. 7. 2022), no. 06-02-3927/22, in force on the eighth day after publication, 9. 7. 2022 (čl. 16). MH-3093.",
        "Text: " + MINISTRY + ". The file holds only the Bosnian text, so no second text was compared.",
        LISTS.format("no act amends or repeals this rulebook."),
        FORM + ", a workbook of tables T-MP, T-IU and others that the Ministry posts as a DOCX file.",
        "Corrected: 'restruktu-riranja' (čl. 5 st. 2), a hyphen of the page's line end. Kept as printed: 'odredbama ovog zakona' and 'ovog Zakona' for the law (čl. 2 st. 2 i, čl. 12 st. 2), 'plate' beside 'plaće' (čl. 8).",
    ],
    "commission": [
        "Rulebook of the Federal Minister of Health under čl. 22 st. 8 of the law on financial consolidation 34/22, Službene novine Federacije BiH 101/22 (21. 12. 2022), no. 06-02-6617-3/22, in force on the eighth day after publication, 29. 12. 2022 (čl. 10). MH-3093.",
        "Text: " + MINISTRY + ", which print the rulebook in Croatian, Serbian and Bosnian; the Bosnian text is taken. On every run the script compares the three: the same articles, paragraphs, list items and numbers.",
        LISTS.format("no act amends or repeals this rulebook."),
        "Kept as printed: 'restruktuiranja' beside 'restrukturiranja', 'proporuke' (čl. 2 d, čl. 3 st. 2 d).",
    ],
    "reports": [
        "Rulebook of the Federal Minister of Health under čl. 22 st. 7 of the law on financial consolidation 34/22, Službene novine Federacije BiH 101/22 (21. 12. 2022), no. 06-02-6617-4/22, in force on the eighth day after publication, 29. 12. 2022 (čl. 16). MH-3093.",
        "Text: the Federal Ministry of Health's scan of the gazette pages 44–46 (fmoh.gov.ba), without a text layer, transcribed from the page images (scripts/corpus/transcribed/). The scan holds the whole Croatian text, which is taken ('Članak' in the source), and the Serbian one to "
        "čl. 4. The Bosnian text was not found; its title in the act list is 'Pravilnik o sadržaju i formi kvartalnih izvještaja o realizaciji Programa finansijske konsolidacije i/ili restrukturiranja'. A transcription by eye: compare the page before a finding rests on a single word.",
        LISTS.format("no act amends or repeals this rulebook."),
        FORM + ".",
        "Kept as printed: 'Odjeljak B. Kvartalno izvješće o tekućem poslovanju' in čl. 10 st. 2 as the name of the form's part, while the rulebook's own part of that name is Odjeljak D; 'najdalje', 'na koji se' beside 'na koje se' (čl. 13).",
    ],
}
