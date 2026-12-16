#!/usr/bin/env python3
"""Ingests the RS Zakon o penzijskom i invalidskom osiguranju (roadmap phase 4, pensions sweep, stage 1; MH-393, the RS
law MH-129 left over).

  python3 scripts/corpus/rs_pension.py [--offline] [--compare]

No official consolidated text exists (the gazette's e-RP database is paid), so the act is built by rs_education.build:
the National Assembly's adopted Latin text of 134/11 (narodnaskupstinars.net, legacy .doc in a ZIP) is split, compared
word by word with a Cyrillic copy of the law, then with case and punctuation too, and the later changes are applied by
amend.py from scripts/corpus/amendments/rs-zakon-o-penzijskom-i-invalidskom-osiguranju.json, every inserted text looked
up in the amending law's adopted text and gazette page where they were found.

No gazette page of 134/11 was found: the copy it is compared with is the Word text of the law that the Pension and
Disability Insurance Fund of RS posted (fondpiors.org '268_zakon-o-pio.pdf', printed to PDF on 11 January 2012; read from
the Wayback Machine), which ends with the Assembly's signature block, not the gazette's. The Fund's uploads also hold the
gazette pages of 103/15 (text layer), 111/21 (text layer) and 15/22 (a scan, transcribed below).

  zakon-o-penzijskom-i-invalidskom-osiguranju   134/11, 82/13, 96/13 (Ustavni sud RS U-38/12), 103/15, 111/21, 15/22,
                                                132/22, 43/23 (Ustavni sud RS U-95/21), 105/24 (Ustavni sud RS U-76/23).

--offline uses the originals already in the act's raw/ folder. --compare prints every word difference between the
Assembly's text and the Fund's copy, including the extraction artefacts the check ignores.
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
    "'Zakon_o_PIO_6.zip', legacy .doc). No gazette page of 134/11 was found: the Pension and Disability Insurance Fund of "
    "RS (fondpiors.org, not reachable from the runner; its uploads read from the Wayback Machine) posted a Cyrillic copy of "
    "the law ('268_zakon-o-pio.pdf', 46 pages, a Word file 'zakon o PIO.doc' printed to PDF on 11 January 2012), which ends "
    "with the Assembly's signature block ('Број: 01-2078/11 … Датум: 23. децембар 2011. године … Мр Игор Радојичић'), not "
    "the gazette's; the vladars.net uploads in the Wayback Machine could not be searched (the archive timed out, "
    "2026-12-16). The adopted text was compared with that copy after transliteration, word by word and then keeping case "
    "and the marks . , ; : ( ) /: no difference, once the paragraph and item numbers, which the .doc keeps as Word list "
    "numbering, were taken from the copy. Whether the gazette prints the same numbers was not checked.",
    "Sources of the changes. 82/13: the Assembly's page of the law ('zakon-o-izmjenama-i-dopunama-…', the text in the page, "
    "no attachment); no gazette page found. 103/15: the Assembly's Cyrillic adopted text ('/ci/…-0', "
    "'Zakon_o_izmj_i_dop_zakona_o_PIO.zip', .doc; the Latin page answers 'Stranica nije pronađena') and the gazette page "
    "posted by the Fund ('121-zakon-o-izmjenama-i-dopunama-…-broj-10315.pdf', issue pages 1–2, text layer). 111/21: the "
    "gazette page posted by the Fund ('zakon-o-izmjeni-zakona-o-penzijskom-i-invalidskom-osiguranju.pdf', page 12 of the "
    "issue, text layer) only: the Assembly's page titled for this law (Latin and Cyrillic) attaches the Zakon o izmjenama i "
    "dopunama Zakona o Penzijskom rezervnom fondu RS instead. 15/22: the Assembly's adopted Latin text (DOCX) and the "
    "gazette page posted by the Fund ('zakon-o-izmjeni-zakona-o-pio.pdf', issue pages 9–10, a scan without a text layer, "
    "transcribed in rs_pension.py GAZETTE_15_22 and compared word by word only). 132/22: the Assembly's adopted Latin text "
    "(DOCX); no gazette page found.",
    "Where the adopted texts differ from the gazette pages, the edits follow the gazette. 103/15: 'kao i lice koje se nalazi "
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
    "to '5.') and st. 8 ('iz stava 6.' to '7.'). čl. 5 inserts čl. 84a; its st. 3 quotes the gazette as 'ʹSlužbenom "
    "glasniku Republike Srpskeʹ' (prime marks, as on the Assembly's page), and a run of spaces in st. 2 is one space. čl. 6 "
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
    "Language as published: ijekavian (the base text has 'korištenje', 132/22 'korišćenje'). The chapter titles ('I OSNOVNE "
    "ODREDBE' … 'XI PRELAZNE I ZAVRŠNE ODREDBE') are recorded as 'part' and the numbered section titles above some "
    "articles as 'section'; the articles have no titles of their own. Articles whose paragraphs the source does not number "
    "keep one entry per paragraph, cited by position ('stav 2. ovog člana').",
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
        "base_copy": "the Fund's Cyrillic copy",   # the legacy .doc keeps paragraph and item numbers as Word list numbering
        "gazette_pages": {
            "134/11": {"url": WAYBACK + "20260119020500id_/" + FUND + "268_zakon-o-pio.pdf", "file": "SG_134-11.pdf",
                       "start": "ЗАКОН\nО ПЕНЗИЈСКОМ И ИНВАЛИДСКОМ ОСИГУРАЊУ", "end": "Број: 01-2078/11"},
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
        },
        "amendments": [
            {"act": "82/13", "url": LIST + "zakon-o-izmjenama-i-dopunama-zakona-o-penzijskom-i-invalidskom-osiguranju",
             "file": "82-13.html", "start": "Član 1.\nU Zakonu o penzijskom", "end": "Broj: 01-1992/13"},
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
             "file": "lat_Zakon_o_dopuni_Zakona_o_PIO_la.zip", "end": "Broj: 02/1-021-1293/22"},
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
        "corrections": [],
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
