#!/usr/bin/env python3
"""Ingests the RS Zakon o penzijskom i invalidskom osiguranju (roadmap phase 4, pensions sweep, stage 1; MH-393, the RS
law MH-129 left over).

  python3 scripts/corpus/rs_pension.py [--offline] [--compare]

No official consolidated text exists (the gazette's e-RP database is paid), so the act is built by rs_education.build:
the National Assembly's adopted Latin text of 134/11 (narodnaskupstinars.net, legacy .doc in a ZIP) is split, compared
word by word with the gazette page, then with case and punctuation too, corrected to the gazette's wording, and the later
changes are applied by amend.py from scripts/corpus/amendments/rs-zakon-o-penzijskom-i-invalidskom-osiguranju.json, every
inserted text looked up in the amending law's adopted text and gazette page.

The gazette pages (MH-405 found those of 134/11, 82/13 and 132/22; MH-393 read the others): 134/11 and 82/13 as posted by
the RS Ministry of Labour and Veterans' and Disabled Persons' Protection (vladars.net, read from the Wayback Machine;
the text layer of 134/11 spaces its words at every hyphenation point, pdf_text.py 'syllable_spaces'), 103/15, 111/21
and 15/22 (a scan, transcribed below) as posted by the Pension and Disability Insurance Fund of RS (fondpiors.org, read
from the Wayback Machine), and 132/22 on a page the Health Insurance Fund of RS posts with another law of the issue
(zdravstvo-srpske.org, rs_health_insurance.py). Until MH-405 the base text was compared with the Fund's Word copy of
134/11 ('268_zakon-o-pio.pdf'), which follows the adopted text, not the gazette.

  zakon-o-penzijskom-i-invalidskom-osiguranju   134/11, 82/13, 96/13 (Ustavni sud RS U-38/12), 103/15, 111/21, 15/22,
                                                132/22, 43/23 (Ustavni sud RS U-95/21), 105/24 (Ustavni sud RS U-76/23).

--offline uses the originals already in the act's raw/ folder. --compare prints every word difference between the
Assembly's text and the gazette page, including the extraction artefacts the check ignores.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rs_education  # noqa: E402

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
LIST = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/"
WAYBACK = "https://web.archive.org/web/"
FUND = "http://www.fondpiors.org/wp-content/uploads/2025/08/"
MINISTRY = "https://www.vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mpb/PAO/Documents/"
HEALTH_FUND = "http://zdravstvo-srpske.org/wp-content/uploads/"
COURT = "https://www.ustavnisud.org/Odluke.aspx?cat=13&subcat=39&lang=bos&"

# The gazette page of 15/22 (Službeni glasnik Republike Srpske 15/22, pp. 9–10) is a scan without a text layer; its text,
# transcribed from the scan (MH-393), from the law's title to its number:
GAZETTE_15_22 = """ЗАКОН
О ИЗМЈЕНИ ЗАКОНА О ПЕНЗИЈСКОМ И
ИНВАЛИДСКОМ ОСИГУРАЊУ
Члан 1.
У Закону о пензијском и инвалидском осигурању (“Службени гласник Републике Српске”, бр. 134/11, 82/13, 96/13
– Одлука Уставног суда Републике Српске, 103/15 и 111/21) члан 39. мијења се и гласи:
“(1) Лицу коме је у складу са чланом 37. овог закона утврђен посебан стаж у двоструком трајању Фонд ће на лични захтјев укинути рјешење којим је тај стаж утврђен.
(2) Лице коме је у складу са ставом 1. овог члана укинуто рјешење Фонда о утврђивању посебног стажа у двоструком трајању не може поново поднијети захтјев за утврђивање посебног стажа у двоструком трајању.
(3) Захтјев за укидање рјешења Фонда у смислу става 1. овог члана не може да поднесе корисник пензије”.
Члан 2.
Овај закон ступа на снагу наредног дана од дана објављивања у “Службеном гласнику Републике Српске”.
Број: 02/1-021-124/22
"""

NOTES = [
    "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid). The text is "
    "the Zakon o penzijskom i invalidskom osiguranju as published in Službeni glasnik Republike Srpske 134/11 (31 December "
    "2011, act list; adopted by the National Assembly, Broj: 01-2078/11 of 23 December 2011; in force on the day after "
    "publication, čl. 185; it repealed the Zakon o penzijskom i invalidskom osiguranju 32/00 … 118/09, čl. 184), with these "
    "changes applied by hand (MH-393) as recorded edit by edit in "
    "scripts/corpus/amendments/rs-zakon-o-penzijskom-i-invalidskom-osiguranju.json and rebuilt by "
    "scripts/corpus/rs_pension.py: the Zakon o izmjenama i dopunama 82/13 (24 September 2013; adopted 19 September 2013, "
    "Broj: 01-1992/13; 11 articles; in force on the day after publication, its čl. 11); the decision of the Constitutional "
    "Court of RS U-38/12 (96/13); the Zakon o izmjenama i dopunama 103/15 (16 December 2015; adopted 4 December 2015, Broj: "
    "02/1-021-1522/15; 22 articles; in force on 1 January 2016, its čl. 22); the Zakon o izmjeni 111/21 (9 December 2021; "
    "adopted 25 November 2021, Broj: 02/1-021-929/21; in force on the eighth day after publication, its čl. 2); the Zakon o "
    "izmjeni 15/22 (23 February 2022; adopted 10 February 2022, Broj: 02/1-021-124/22; in force on the day after "
    "publication, its čl. 2, under the Assembly's Odluka o prijevremenom stupanju na snagu, Broj: 02/1-021-123/22, printed "
    "on the same gazette page); the Zakon o dopuni 132/22 (30 December 2022; adopted 27 December 2022, Broj: "
    "02/1-021-1293/22; in force on 1 January 2023, its čl. 2; the act list also shows an Odluka o prijevremenom stupanju "
    "na snagu, not read); and the decisions of the Constitutional Court U-95/21 (43/23) and U-76/23 (105/24). Each "
    "amending law cites the ones before it (132/22: '134/11, 82/13, 96/13 – Odluka Ustavnog suda Republike Srpske, 103/15, "
    "111/21 i 15/22').",
    "Amendments: the act lists of Službeni glasnik Republike Srpske 2011–2026 (gazette_toc.py --match PENZIJ, read "
    "2026-12-16, MH-129 and MH-393) show the law and the five amending laws above and no other law amending it (unchecked "
    "issues, no act listed and PDF not conclusive: 2012/050, 080, 108; 2014/039, 105; 2016/075, 099; 2018/055, 110; "
    "2020/113; 2021/003; 2022/116; 2024/074, 104). Decisions of the Constitutional Court are listed by number only "
    "('Одлука број: У-38/12'), so they were searched on ustavnisud.org (categories 'Penzijsko invalidsko osiguranje' and "
    "'Penzije', and the keyword 'penzijskom i invalidskom', all years, 2026-12-16): three decisions find provisions of this "
    "law unconstitutional, the rest decline or dismiss. The Court's own citation of the law in its ruling U-126/25 of 25 "
    "November 2026 confirms the list: '134/11, 82/13, 96/13 - Odluka Ustavnog suda Republike Srpske, 103/15, 111/21, 15/22, "
    "132/22, 43/23 - Odluka Ustavnog suda Republike Srpske i 105/24 - Odluka Ustavnog suda Republike Srpske'.",
    "Decisions of the Constitutional Court of Republika Srpska (texts read on ustavnisud.org; their gazette pages were not "
    "read; the issues are the act lists' 'Одлука број: У-…'). U-38/12 of 30 October 2013 (96/13, 12 November 2013): 'Utvrđuje "
    "se da član 141. stav 1. Zakona o penzijskom i invalidskom osiguranju (\"Službeni glasnik Republike Srpske\" broj "
    "134/11), nije u saglasnosti sa Ustavom Republike Srpske.' U-95/21 of 26 April 2023 (43/23, 12 May 2023): čl. 95 as a "
    "whole. U-76/23 of 27 November 2024 (105/24, 6 December 2024; the Court's list files it as 'U-76_24', the decision "
    "itself says 'Broj: U-76/23'): čl. 164 st. 4 and čl. 166 as a whole. Under čl. 120 st. 5 of the Constitution of "
    "Republika Srpska such a provision 'prestaje da važi danom objavljivanja odluke Ustavnog suda'; none of the decisions "
    "sets another date. The annulled text is removed (edits named '96/13 (Ustavni sud RS U-38/12)', '43/23 (Ustavni sud RS "
    "U-95/21)', '105/24 (Ustavni sud RS U-76/23)'), as scripts/corpus/labour.py does for the RS Zakon o radu: čl. 141 st. "
    "1 (the whole article was later replaced by 103/15 čl. 14) and čl. 164 st. 4 (st. 1–3 keep their numbers). čl. 95 and "
    "čl. 166 stay in the text without paragraphs, and meta.json 'repealed' records each with the decision and its operative "
    "sentence, verbatim, so scripts/lint reads them as deleted.",
    "Sources. The base text is the National Assembly's adopted Latin text of 134/11 (narodnaskupstinars.net, "
    "'Zakon_o_PIO_6.zip', legacy .doc), checked against the gazette page: the Ministry of Labour and Veterans' and Disabled "
    "Persons' Protection of RS posted pages 1–17 of Službeni glasnik Republike Srpske 134/11 (vladars.net, "
    "'mpb/PAO/Documents/Zakon-PIO.pdf', from the issue's masthead and the promulgation decree, Ukaz 01-020-3587/11, to the "
    "law's end, Broj: 01-2078/11; the live site is not reachable from the runner, read from the Wayback Machine, capture of "
    "13 April 2024; found MH-405). Its text layer puts a space at every hyphenation point ('Про гла ша вам'), dropped by "
    "pdf_text.py 'syllable_spaces'. MH-393 had compared the adopted text with the Word copy of the law that the Pension and "
    "Disability Insurance Fund of RS posted ('268_zakon-o-pio.pdf', which ends with the Assembly's signature block) and "
    "found no difference; the gazette page differs from both in wording and punctuation (see the next notes). The "
    "adopted text was compared with the gazette page after transliteration, word by word and then keeping case and the "
    "marks . , ; : ( ) /, and corrected to the gazette's wording; the paragraph and item numbers, which the .doc keeps as "
    "Word list numbering, are the gazette's (matched ignoring punctuation, rs_education 'label_loose').",
    "Where the adopted text of 134/11 differs from the gazette page, the text follows the gazette (MH-405): the gazette "
    "prints 'korišćenje' and 'ovlašćen' for the Assembly's 'korištenje' and 'ovlašten' throughout (16 and 6 places, "
    "rs_pension.py TEXT_FIXES_ALL_134_11); 'sprovođenje', 'sprovedene' for 'provođenje', 'provedene' (čl. 55, 98, 165); "
    "'počevši' for 'počev' (čl. 83, 172); 'stavom 2.' (čl. 37), 'godišnji lični koeficijenti' (čl. 110 st. 1 t. b) 4)), "
    "'osnov' (čl. 132), 'obustavlja se' (čl. 141), 'prijavilo' (čl. 161 st. 1 t. b)), 'mjesečnog' (čl. 163), 'vrše' "
    "(čl. 169), '1/09' for '01/09' (čl. 172, 184), 'primjenjivani' (čl. 175), '61 godinu i osam mjeseci', '62 godine i "
    "četiri mjeseca' (čl. 177), 'lista' (čl. 181 t. a) and v)), '31. decembar 1991.' (čl. 183), 'poslodavac' for the "
    "adopted text's 'poslodavc' (čl. 34), and in čl. 16 'koju je podnio uplatilaca doprinosa' (kept as printed); čl. 132 is "
    "two numbered paragraphs where the adopted text runs them together with a comma (rs_pension.py TEXT_FIXES_134_11, "
    "applied before the numbers are restored). Keeping case and punctuation, 76 more places (rs_pension.py STRICT_134_11): "
    "the gazette sets a comma before 'odnosno' and drops or adds others, ends the list items of čl. 110 st. 1 t. a)–g) with "
    "a semicolon, writes 'Komisiji' (čl. 34 st. 6), 'Upravni odbor' (čl. 100) and 'SRBiH' (čl. 47). In čl. 78 st. 2 the "
    "hyphen of 'uzročno-posljedično' falls at a line end of the gazette page and is read as such (its 'misprints').",
    "Sources of the changes. 82/13: the Assembly's page of the law ('zakon-o-izmjenama-i-dopunama-…', the text in the page, "
    "no attachment) and the gazette page posted by the same Ministry ('mpb/PAO/Documents/Zakon-PIO-Izmjene1.pdf', issue "
    "pages 1–2, text layer, Wayback Machine capture of 24 April 2024; MH-405). 103/15: the Assembly's Cyrillic adopted "
    "text ('/ci/…-0', "
    "'Zakon_o_izmj_i_dop_zakona_o_PIO.zip', .doc; the Latin page answers 'Stranica nije pronađena') and the gazette page "
    "posted by the Fund ('121-zakon-o-izmjenama-i-dopunama-…-broj-10315.pdf', issue pages 1–2, text layer). 111/21: the "
    "gazette page posted by the Fund ('zakon-o-izmjeni-zakona-o-penzijskom-i-invalidskom-osiguranju.pdf', page 12 of the "
    "issue, text layer) only: the Assembly's page titled for this law (Latin and Cyrillic) attaches the Zakon o izmjenama i "
    "dopunama Zakona o Penzijskom rezervnom fondu RS instead. 15/22: the Assembly's adopted Latin text (DOCX) and the "
    "gazette page posted by the Fund ('zakon-o-izmjeni-zakona-o-pio.pdf', issue pages 9–10, a scan without a text layer, "
    "transcribed in rs_pension.py GAZETTE_15_22 and compared word by word only). 132/22: the Assembly's adopted Latin text "
    "(DOCX) and issue page 20, one of the three pages the Health Insurance Fund of RS posts as the Zakon o izmjenama i "
    "dopunama Zakona o obaveznom zdravstvenom osiguranju (zdravstvo-srpske.org '2022-132_dopune-ZOO.pdf', Cyrillic on "
    "shifted code points, shifted_cyrillic.py; MH-405). The same Ministry's folder also holds pages of the issues 103/15, "
    "111/21 and 15/22 ('Zakon-PIO-Izmjene2' to '4', not used: the Fund's copies were read in MH-393) and none of 132/22.",
    "Where the adopted texts of the amending laws differ from their gazette pages, the edits follow the gazette. 82/13: "
    "'…ovog zakona Vlada određuje' and 'vanrednog usklađivanja, kao i' (new čl. 85a st. 1), 'iz stava 1. ovog člana Fond "
    "utvrđuje' (new čl. 162 st. 2), grave accents around the gazette's name in the new čl. 84a st. 3; in the "
    "instructions, no comma after '134/11)', 'broj: „4.“ zamjenjuje se brojem: „5.“', 'novi stav 2, koji glasi' and a full "
    "stop after every quotation. 132/22: no comma after '15/22)', 'novi stav 2, koji glasi'. "
    "103/15: 'kao i lice koje se nalazi "
    "na redovnom školovanju, ne može' (new čl. 20; the adopted text has no comma), no comma before 'kada navrši' (čl. 42 st. "
    "3) or before 'lični koeficijent' (čl. 46 st. 3), and 'obustavlja se', 'određuje se' (new čl. 141) for 'se obustavlja', "
    "'se određuje'; in the instructions, 'Ovaj zakon objavljuje se', 'Poslije člana 153. naziv' and '156. naziv', the "
    "gazette's 'novi stav 3, koji glasi' and its full stop after a quotation ('… života.”.'). 15/22: no comma after "
    "'111/21)' in čl. 1. The gazette pages of 111/21 and 15/22 close the quoted text with '”.' (… penzije”.); the adopted "
    "text of 15/22 has the full stop inside ('penzije.“'), so the new čl. 39 st. 3 and the new čl. 69 (111/21) end with a "
    "full stop.",
    "Script. The base text and 82/13, 15/22 and 132/22 are Latin; 103/15 and 111/21 were found only in Cyrillic. Their "
    "inserted text is the gazette page's, transliterated letter by letter (rs_zoup.latin), so the act stays in one script; "
    "the check that every inserted text is in the amending law compares in Latin either way.",
    "How 82/13 was read: čl. 1 inserts 'komercijalnog' after 'nosilac' in čl. 14 and adds st. '(2)'; čl. 14, like čl. 82 "
    "and 83 (82/13 čl. 3 and 4), čl. 162 (čl. 9) and čl. 87 (103/15 čl. 9), prints its first paragraph without a number, "
    "and the amending law adds a numbered '(2)': kept so. čl. 2 changes the cross-references in čl. 34 st. 6 ('iz stava 4.' "
    "to '5.') and st. 8 ('iz stava 6.' to '7.'). čl. 5 inserts čl. 84a; its st. 3 quotes the gazette as '`Službenom "
    "glasniku Republike Srpske`' (grave accents, as the gazette prints it; prime marks on the Assembly's page), and a run "
    "of spaces in st. 2 is one space. čl. 6 "
    "replaces 'u visini' in čl. 85 st. 3 t. a)–v) by 'ne može biti niža' ('… ne može biti niža od 60%') and in t. g) by 'ne "
    "može biti niža od', and replaces st. 4. čl. 9 inserts 'po službenoj dužnosti' after 'Fond' and deletes 'za' after "
    "'način' in čl. 162 ('rokove i način vraćanja').",
    "How 103/15 was read: čl. 1 deletes 'sa prebivalištem u Brčko Distriktu' from čl. 11 t. v) (the comma after it stays). "
    "čl. 5 deletes čl. 45 st. 3 and renumbers st. 4 and 5 as 3 and 4, and čl. 7 deletes čl. 47 st. 2 and renumbers st. 3–7 "
    "as 2–6, without changing the references to them: čl. 45 st. 4 still says 'u skladu sa stavom 4. ovog člana' and čl. 46 "
    "st. 2 'u skladu sa članom 45. stav 4.' for the paragraph now numbered 3 (kept as printed). čl. 10 deletes čl. 93 and čl. "
    "19 deletes čl. 157–159, kept as '(brisano)'. čl. 11 replaces čl. 102 st. 1 t. g), deletes t. đ) and e) and makes t. ž) "
    "t. đ); the 'i' that ended t. e) goes with it. čl. 16, 18 and 19 delete the three section titles of GLAVA VIII "
    "('1. Tekuće finansiranje', '2. Doprinosi', '3. Sredstva iz budžeta Republike'; amend.py 'delete_title'), so čl. 152–159 "
    "have no section. čl. 20 deletes 'ovom' after 'imao pravo po' in čl. 161 'kao i u ostatku teksta ovog člana': all three "
    "'po ovom zakonu' become 'po zakonu'. čl. 21 inserts čl. 179a (its 'ovog zakona' means 103/15; kept as printed). 111/21 "
    "replaces čl. 69, 15/22 čl. 39 (three paragraphs). 132/22 puts '(1)' before čl. 15 st. 1 ('dodaje se broj jedan u "
    "obostranoj zagradi') and adds st. 2.",
    "Language as published: ijekavian (the gazette prints 'korišćenje' in the base text and in 132/22). The chapter titles ('I OSNOVNE "
    "ODREDBE' … 'XI PRELAZNE I ZAVRŠNE ODREDBE') are recorded as 'part' and the numbered section titles above some "
    "articles as 'section'; the articles have no titles of their own. Articles whose paragraphs the source does not number "
    "keep one entry per paragraph, cited by position ('stav 2. ovog člana').",
]

# Where the Assembly's adopted text of 134/11 words its text otherwise than the gazette page (MH-405): (article, adopted
# words, gazette words), each in one line of the article, applied before the paragraph and item numbers are restored
# (rs_education 'text_fixes'), so that the lines match the gazette's. The gazette's editors put the Assembly's
# 'korištenje' and 'ovlašten' into the forms 'korišćenje' and 'ovlašćen' throughout (TEXT_FIXES_ALL_134_11) and changed
# these words; the text follows the gazette, its misprints included ('koju je podnio uplatilaca doprinosa', čl. 16).
TEXT_FIXES_134_11 = [
    ("čl. 16", "koju je podnio uplatioca doprinosa", "koju je podnio uplatilaca doprinosa"),
    ("čl. 34", "može da podnese poslodavc,", "može da podnese poslodavac,"),
    ("čl. 37", "tačka b) i stava 2. ovog člana", "tačka b) i stavom 2. ovog člana"),
    ("čl. 55", "bez obzira na provođenje", "bez obzira na sprovođenje"),
    ("čl. 83", "svake godine, počev od 2013.", "svake godine, počevši od 2013."),
    ("čl. 98", "obezbjeđuje provođenje međunarodnih", "obezbjeđuje sprovođenje međunarodnih"),
    ("čl. 98", "u vezi sa provođenjem", "u vezi sa sprovođenjem"),
    ("čl. 110", "godišnje lične koeficijente osiguranika,", "godišnji lični koeficijenti osiguranika,"),
    # the adopted text runs st. 1 into st. 2 with a comma; the gazette prints two numbered paragraphs
    ("čl. 132", "od dana nastanka invalidnosti,", "od dana nastanka invalidnosti."),
    ("čl. 132", "kao osnova za invalidsku", "kao osnov za invalidsku"),
    ("čl. 141", "isplata penzije se obustavlja za", "isplata penzije obustavlja se za"),
    ("čl. 161", "nije prijavio promjene", "nije prijavilo promjene"),
    ("čl. 163", "do trećine mesečnog iznosa", "do trećine mjesečnog iznosa"),
    ("čl. 165", "nisu bile provedene mjere", "nisu bile sprovedene mjere"),
    ("čl. 169", "nad radom Fonda vrši Ministarstvo", "nad radom Fonda vrše Ministarstvo"),
    ("čl. 172", "članom 83. ovog zakona, počev od", "članom 83. ovog zakona, počevši od"),
    ("čl. 172", "33/08, 01/09,", "33/08, 1/09,"),
    ("čl. 175", "koji su primijenjivani na dan", "koji su primjenjivani na dan"),
    ("čl. 177", "61 godina i osam mjeseca života", "61 godinu i osam mjeseci života"),
    ("čl. 177", "62 godine i četiri mjeseci života", "62 godine i četiri mjeseca života"),
    ("čl. 181", "a) listu tjelesnih", "a) lista tjelesnih"),
    ("čl. 181", "v) listu profesionalnih", "v) lista profesionalnih"),
    ("čl. 183", "na dan 31. decembra 1991.", "na dan 31. decembar 1991."),
    ("čl. 184", "33/08, 01/09,", "33/08, 1/09,"),
]
TEXT_FIXES_ALL_134_11 = [("korišten", "korišćen", 15), ("Korišten", "Korišćen", 1), ("KORIŠTEN", "KORIŠĆEN", 1), ("ovlašten", "ovlašćen", 6)]

# (article, paragraph, adopted text, gazette): where the strict comparison (case and the marks . , ; : ( ) /) finds the
# adopted text of 134/11 worded otherwise than the gazette page (MH-405): commas added or left out (the gazette sets a
# comma before every 'odnosno'), semicolons at the ends of the list items of čl. 110, capitals ('Komisiji', 'Upravni
# odbor') and 'SRBiH' for 'SR BiH'; the text follows the gazette.
STRICT_134_11 = [
    ("čl. 2", 1, 'osiguranika odnosno', 'osiguranika, odnosno'),
    ("čl. 12", 1, 'organizacije, koji', 'organizacije koji'),
    ("čl. 12", 1, 'nadzora, koji', 'nadzora koji'),
    ("čl. 18", 1, 'zakona, uplatilac', 'zakona uplatilac'),
    ("čl. 21", 3, 'uzastopno i', 'uzastopno, i'),
    ("čl. 30", 1, 'štetnom radnom mjestu odnosno poslu,', 'štetnom radnom mjestu, odnosno poslu,'),
    ("čl. 30", 1, 'na radnom mjestu odnosno poslu na', 'na radnom mjestu, odnosno poslu na'),
    ("čl. 31", 1, 'mjesto odnosno', 'mjesto, odnosno'),
    ("čl. 31", 2, 'djelatnost, može', 'djelatnost može'),
    ("čl. 31", 2, 'mjesto odnosno', 'mjesto, odnosno'),
    ("čl. 34", 1, 'osnovu, rješenjem', 'osnovu rješenjem'),
    ("čl. 34", 4, 'trajanjem, Komisija', 'trajanjem Komisija'),
    ("čl. 34", 6, 'u komisiji imaju', 'u Komisiji imaju'),
    ("čl. 34", 8, 'člana, ministar', 'člana ministar'),
    ("čl. 35", 2, 'člana, poslodavac', 'člana poslodavac'),
    ("čl. 45", 2, 'osiguranika, penzijski', 'osiguranika penzijski'),
    ("čl. 45", 3, '. odnosno', '., odnosno'),
    ("čl. 47", 1, 'u SR BiH,', 'u SRBiH,'),
    ("čl. 47", 4, 'u SR BiH odnosno', 'u SRBiH, odnosno'),
    ("čl. 49", 1, 'mjestu odnosno', 'mjestu, odnosno'),
    ("čl. 49", 2, 'na radnom mjestu odnosno poslu iz', 'na radnom mjestu, odnosno poslu iz'),
    ("čl. 49", 2, 'drugom radnom mjestu odnosno poslu koji', 'drugom radnom mjestu, odnosno poslu koji'),
    ("čl. 49", 2, 'spremi odnosno', 'spremi, odnosno'),
    ("čl. 49", 3, 'mjestu odnosno', 'mjestu, odnosno'),
    ("čl. 49", 3, 'mjesto odnosno', 'mjesto, odnosno'),
    ("čl. 49", 3, 'odgovara njegovoj stručnoj spremi odnosno radnoj sposobnosti stečenoj', 'odgovara njegovoj stručnoj spremi, odnosno radnoj sposobnosti stečenoj'),
    ("čl. 49", 3, 'odgovaraju njegovoj stručnoj spremi odnosno radnoj sposobnosti stečenoj', 'odgovaraju njegovoj stručnoj spremi, odnosno radnoj sposobnosti stečenoj'),
    ("čl. 49", 5, 'djelatnosti odnosno', 'djelatnosti, odnosno'),
    ("čl. 50", 1, 'osiguranika, prouzrokovana', 'osiguranika prouzrokovana'),
    ("čl. 53", 1, 'mjestima odnosno', 'mjestima, odnosno'),
    ("čl. 53", 2, 'profesionalnim, utvrđuje', 'profesionalnim utvrđuje'),
    ("čl. 53", 2, 'ministar uz', 'ministar, uz'),
    ("čl. 55", 3, 'osiguranika, može', 'osiguranika može'),
    ("čl. 65", 1, 'bolešću a', 'bolešću, a'),
    ("čl. 67", 1, 'mjesec, lični', 'mjesec lični'),
    ("čl. 70", 1, 'udovica odnosno', 'udovica, odnosno'),
    ("čl. 72", 8, 'života, ako', 'života ako'),
    ("čl. 74", 2, 'života, dijete', 'života dijete'),
    ("čl. 74", 5, 'života a', 'života, a'),
    ("čl. 74", 5, 'osiguranika odnosno', 'osiguranika, odnosno'),
    ("čl. 74", 5, 'osiguranik odnosno', 'osiguranik, odnosno'),
    ("čl. 75", 1, 'osiguranik odnosno', 'osiguranik, odnosno'),
    ("čl. 76", 1, 'osiguranika odnosno', 'osiguranika, odnosno'),
    ("čl. 96", 1, 'zakonu ali', 'zakonu, ali'),
    ("čl. 99", 1, 'poslova, Fond', 'poslova Fond'),
    ("čl. 100", 1, 'su upravni odbor', 'su Upravni odbor'),
    ("čl. 101", 2, 'članova koje', 'članova, koje'),
    ("čl. 110", 1, '),\nb', ');\nb'),
    ("čl. 110", 1, 'platama odnosno', 'platama, odnosno'),
    ("čl. 110", 1, 'plata odnosno', 'plata, odnosno'),
    ("čl. 110", 1, 'prava,\nv', 'prava;\nv'),
    ("čl. 110", 1, 'radom,\ng', 'radom;\ng'),
    ("čl. 110", 1, '),\nd', ');\nd'),
    ("čl. 111", 1, 'šifara koji', 'šifara, koji'),
    ("čl. 115", 2, 'evidenciju a', 'evidenciju, a'),
    ("čl. 126", 3, 'staža, u', 'staža u'),
    ("čl. 139", 1, 'Republici odnosno', 'Republici, odnosno'),
    ("čl. 140", 1, 'korišćenje odnosno', 'korišćenje, odnosno'),
    ("čl. 142", 2, 'plate odnosno', 'plate, odnosno'),
    ("čl. 144", 1, 'zakona, novi', 'zakona novi'),
    ("čl. 146", 1, 'osiguranja, prestaju', 'osiguranja prestaju'),
    ("čl. 149", 1, 'osiguranika odnosno', 'osiguranika, odnosno'),
    ("čl. 150", 2, 'člana, koja', 'člana koja'),
    ("čl. 150", 2, 'penziju, ima', 'penziju ima'),
    ("čl. 151", 1, 'života, koji', 'života koji'),
    ("čl. 151", 2, 'člana, koji', 'člana koji'),
    ("čl. 151", 2, 'penziju, ima', 'penziju ima'),
    ("čl. 161", 1, 'neistiniti odnosno', 'neistiniti, odnosno'),
    ("čl. 162", 1, 'primanja u', 'primanja, u'),
    ("čl. 169", 4, 'inspektor, za', 'inspektor za'),
    ("čl. 171", 2, 'člana, novčanom', 'člana novčanom'),
    ("čl. 172", 1, 'osiguranja, koji', 'osiguranja koji'),
    ("čl. 172", 1, 'zakona, ta', 'zakona ta'),
    ("čl. 172", 2, 'snagu, usklađuje', 'snagu usklađuje'),
    ("čl. 176", 1, 'osiguranja, novi', 'osiguranja novi'),
    ("čl. 183", 1, 'Republike kojom', 'Republike, kojom'),
]

ACTS = [
    {
        "slug": "zakon-o-penzijskom-i-invalidskom-osiguranju",
        "strict": True,
        "title": "Zakon o penzijskom i invalidskom osiguranju",
        "gazette": "Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, "
                   "15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)",
        "published": {"issue": "134/11", "date": "2011-12-31",
                      "source": "the act list of Službeni glasnik Republike Srpske 134/11 (gazette_toc.py, MH-129)"},
        "base": {"act": "134/11", "url": ASSEMBLY + "Zakon_o_PIO_6.zip", "file": "Zakon_o_PIO_6.zip"},
        "title_above": True,
        "labels_from_gazette": True,
        "label_loose": True,   # the gazette's commas differ from the adopted text's (MH-405)
        "gazette_pages": {
            # the Ministry of Labour and Veterans' and Disabled Persons' Protection's copy of the issue's pages 1–17 (vladars.net
            # 'PAO/Documents/Zakon-PIO.pdf', read from the Wayback Machine, MH-405): spaces at every hyphenation point
            "134/11": {"url": WAYBACK + "20240413001446id_/" + MINISTRY + "Zakon-PIO.pdf", "file": "SG_134-11.pdf",
                       "syllable_spaces": True,
                       "start": "ЗАКОН\nО ПЕНЗИЈСКОМ И ИНВАЛИДСКОМ ОСИГУРАЊУ", "end": "Број: 01-2078/11",
                       # the masthead of the issue's first page, read inside čl. 9
                       "drop": [("ЈУ Службени гласник Републике Српске, Бања Лука", "српског народа")],
                       # čl. 78 st. 2: the hyphen of 'узрочно-посљедично' falls at a line end, and the line join drops it
                       "misprints": [("узрочнопосљедично", "узрочно-посљедично")]},
            # the same Ministry's copy of the issue's pages 1–2 (MH-405); the masthead of page 1 falls after čl. 8
            "82/13": {"url": WAYBACK + "20240424193511id_/" + MINISTRY + "Zakon-PIO-Izmjene1.pdf", "file": "SG_82-13.pdf",
                      "start": "Члан 1.\nУ Закону о пензијском", "end": "Број: 01-1992/13",
                      "drop": [("СЛУЖБЕНИ ГЛАСНИК\nРЕПУБЛИКЕ СРПСКЕ Језик", "Број 82 24.09.2013.")]},
            "103/15": {"url": WAYBACK + "20260119030659id_/" + FUND + "121-zakon-o-izm%D1%98enama-i-dopunama-zakona-o-"
                              "penzi%D1%98skom-i-invalidskom-osiguranju-sluzbeni-glasnik-republike-srpske-bro%D1%98-10315.pdf",
                       "file": "SG_103-15.pdf",
                       "start": "ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О ПЕНЗИЈСКОМ", "end": "Број: 02/1-021-1522/15",
                       # the masthead of the issue's first page and the running header of page 2, read inside čl. 3
                       "drop": [("СЛУЖБЕНИ ГЛАСНИК\nРЕПУБЛИКЕ СРПСКЕ Језик", "Број 103 16.12.2015.")]},
            "111/21": {"url": WAYBACK + "20260119032534id_/" + FUND + "zakon-o-izmjeni-zakona-o-penzijskom-i-invalidskom-"
                              "osiguranju.pdf",
                       "file": "SG_111-21.pdf",
                       "start": "ЗАКОН\nО ИЗМЈЕНИ ЗАКОНА О ПЕНЗИЈСКОМ И\nИНВАЛИДСКОМ ОСИГУРАЊУ", "end": "Број: 02/1-021-929/21"},
            "15/22": {"url": WAYBACK + "20260119020221id_/" + FUND + "zakon-o-izm%D1%98eni-zakona-o-pio.pdf",
                      "file": "SG_15-22.pdf", "transcription": GAZETTE_15_22,
                      "start": "ЗАКОН\nО ИЗМЈЕНИ ЗАКОНА О ПЕНЗИЈСКОМ", "end": "Број: 02/1-021-124/22"},
            # three pages of the issue that the Health Insurance Fund of RS posts as the Zakon o izmjenama i dopunama Zakona o
            # obaveznom zdravstvenom osiguranju (zdravstvo-srpske.org '2022-132_dopune-ZOO.pdf', rs_health_insurance.py); this
            # law stands before it, on the issue's page 20 (MH-405)
            "132/22": {"url": HEALTH_FUND + "2025/12/2022-132_dopune-ZOO.pdf", "file": "SG_132-22.pdf",
                       "decode": "shifted_cyrillic",
                       "start": "ЗАКОН\nО ДОПУНИ ЗАКОНА О ПЕНЗИЈСКОМ", "end": "Број: 02/1-021-1293/22"},
        },
        "amendments": [
            {"act": "82/13", "url": LIST + "zakon-o-izmjenama-i-dopunama-zakona-o-penzijskom-i-invalidskom-osiguranju",
             "file": "82-13.html", "start": "Član 1.\nU Zakonu o penzijskom", "end": "Broj: 01-1992/13",
             "compare": True, "strict": True,
             # the new čl. 84a st. 3 quotes the gazette's name between grave accents (U+0060) in the gazette, between
             # prime marks (U+02B9) on the Assembly's page
             "gazette_wording": [("ʹSlužbenom glasniku Republike Srpskeʹ", "`Službenom glasniku Republike Srpske`"),
                                 # the last six: the strict comparison (MH-405)
                                 ("broj 134/11), u članu 14.", "broj 134/11) u članu 14."),
                                 ("u stavu 6. broj „4.“ zamjenjuje se brojem „5.“, a u stavu 8. broj „6.“ zamjenjuje se brojem "
                                  "„7.“", "u stavu 6. broj: „4.“ zamjenjuje se brojem: „5.“, a u stavu 8. broj: „6.“ zamjenjuje "
                                  "se brojem: „7.“"),
                                 ("st. 2. i 3. ovog zakona, Vlada određuje", "st. 2. i 3. ovog zakona Vlada određuje"),
                                 ("vanrednog usklađivanja kao i iznosa", "vanrednog usklađivanja, kao i iznosa"),
                                 ("iz stava 1. ovog člana, Fond utvrđuje", "iz stava 1. ovog člana Fond utvrđuje")],
             # the gazette's house style, as for 103/15: "dodaje se novi stav 2, koji glasi:" and a full stop after every
             # quotation ("… osiguranja.”.")
             "gazette_wording_all": [(". koji glasi", ", koji glasi", 7), (".“\n", ".“.\n", 8)]},
            {"act": "103/15", "url": ASSEMBLY + "Zakon_o_izmj_i_dop_zakona_o_PIO.zip", "file": "Zakon_o_izmj_i_dop_zakona_o_PIO.zip",
             "end": "Број: 02/1-021-1522/15", "compare": True, "strict": True,
             "gazette_wording": [("том кориснику се обуставља", "том кориснику обуставља се"),
                                 ("преосталим корисницима се одређује", "преосталим корисницима одређује се"),
                                 ("Овај закон се објављује", "Овај закон објављује се"),
                                 # the last four: the strict comparison (case and punctuation, MH-372)
                                 ("редовном школовању не може", "редовном школовању, не може"),
                                 ("у Републици Српској, када наврши", "у Републици Српској када наврши"),
                                 ("послије тог датума, лични", "послије тог датума лични"),
                                 ("Послије члана 153, назив", "Послије члана 153. назив"),
                                 ("Послије члана 156, назив", "Послије члана 156. назив")],
             # the gazette's house style: "додаје се нови став 3, који гласи:" and a full stop after a quotation that
             # ends with one ("… живота.”.")
             "gazette_wording_all": [(". који гласи", ", који гласи", 5), (".“\n", ".“.\n", 9)]},
            {"act": "111/21", "gazette_only": True},
            {"act": "15/22", "url": ASSEMBLY + "Zakon%20o%20izmj%20Zakona%20o%20PIO_la.zip", "file": "Zakon_o_izmj_Zakona_o_PIO_la.zip",
             # word by word only: its gazette text is a transcription of a scan (as procurement.py does for 111/21, MH-381)
             "end": "Broj: 02/1-021-124/22", "compare": True,
             "gazette_wording": [("111/21), član 39.", "111/21) član 39.")]},
            {"act": "132/22", "url": ASSEMBLY + "lat%20Zakon%20o%20dopuni%20Zakona%20o%20PIO_la.zip",
             "file": "lat_Zakon_o_dopuni_Zakona_o_PIO_la.zip", "end": "Broj: 02/1-021-1293/22",
             "compare": True, "strict": True,
             # the strict comparison with the gazette page (MH-405); the gazette closes the new st. 2 with '”.' (…
             # doprinos”.), the adopted text with '.“': the paragraph ends with a full stop, as for 111/21 and 15/22
             "gazette_wording": [("i 15/22), u članu 15.", "i 15/22) u članu 15."),
                                 ("dodaje se novi stav 2. koji glasi", "dodaje se novi stav 2, koji glasi")]},
        ],
        # articles a decision of the Constitutional Court of RS found unconstitutional as a whole: the operative sentence,
        # verbatim from the decision on ustavnisud.org, recorded in meta.json 'repealed'
        "annulled": [
            {"article": "čl. 95", "by": "43/23 (Ustavni sud RS U-95/21)",
             "footnote": "Utvrđuje se da član 95. Zakona o penzijskom i invalidskom osiguranju (\"Službeni glasnik Republike "
                         "Srpske\" br. 134/11, 82/13, 103/15, 111/21, 15/22 i 132/22) nije u saglasnosti sa Ustavom Republike "
                         "Srpske."},
            {"article": "čl. 166", "by": "105/24 (Ustavni sud RS U-76/23)",
             "footnote": "Utvrđuje se da član 164. stav 4. i član 166. Zakona o penzijskom i invalidskom osiguranju („Službeni "
                         "glasnik Republike Srpske“ br. 134/11, 82/13, 96/13 - Odluka Ustavnog suda RS, 103/15, 111/21, 15/22, "
                         "132/22 i 43/23 - Odluka Ustavnog suda RS) nisu u saglasnosti sa Ustavom Republike Srpske."},
        ],
        "text_fixes": TEXT_FIXES_134_11,
        "text_fixes_all": TEXT_FIXES_ALL_134_11,
        "corrections": rs_education.gazette_corrections(STRICT_134_11),
        "notes": NOTES,
        "recipe": "rs_pension.py",
        "other_urls": [
            LIST + "zakon-o-penzijskom-i-invalidskom-osiguranju",
            "https://www.narodnaskupstinars.net/ci/akti/usvojeni-zakoni/zakon-o-izmjenama-i-dopunama-zakona-o-penzijskom-i-"
            "invalidskom-osiguranju-0",
            LIST + "zakon-o-izmjeni-zakona-o-penzijskom-i-invalidskom-osiguranju",
            LIST + "zakon-o-izmjeni-zakona-o-penzijskom-i-invalidskom-osiguranju-0",
            LIST + "zakon-o-dopuni-zakona-o-penzijskom-i-invalidskom-osiguranju",
            COURT + "odluka=614&odldet=1798", COURT + "odluka=1540&odldet=4599", COURT + "odluka=1679&odldet=5022",
            COURT + "odluka=1877&odldet=5616",
        ],
    },
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--compare", action="store_true", help="print every word difference from the Cyrillic copy")
    args = parser.parse_args()
    for act in ACTS:
        rs_education.build(act, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
