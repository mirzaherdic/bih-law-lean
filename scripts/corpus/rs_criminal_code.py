#!/usr/bin/env python3
"""Ingests the RS Krivični zakonik Republike Srpske (64/17 with every amendment to 78/26; MH-584 six chapters for candidate
BIH-0318, MH-2314 the whole code).

  python3 scripts/corpus/rs_criminal_code.py [--offline] [--compare]

No official consolidated text exists (the gazette's e-RP database is paid). The act is built by rs_education.build: the
National Assembly's adopted Latin text of 64/17 (narodnaskupstinars.net, a legacy .doc in a ZIP) is split, its paragraph
and item numbers (Word list numbering, lost in the .doc) are put back from the Prosecutor's Office of BiH's Cyrillic copy
of the code ('/Службени гласник Републике Српске број 64/17/', a typed copy, not the gazette's pages: no copy of the
gazette pages was found), and the text is compared with that copy word by word, then with case and punctuation too.
The amending acts are applied from scripts/corpus/amendments/rs-krivicni-zakonik-republike-srpske.json: eight laws, the High
Representative's decision 12/23 and the decisions of the Constitutional Courts of RS and of BiH (NOTES).

--offline uses the originals already in the act's raw/ folder. --compare prints every word difference between the
Assembly's text and the Prosecutor's Office copy, including the extraction artefacts the check ignores.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rs_education  # noqa: E402

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/"
LIST = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/"
TUZILASTVO = "https://tuzilastvobih.gov.ba/files/docs/"
COURT = "https://www.ustavnisud.org/"

OHR = "https://www.ohr.int/"
BIH_COURT = "https://www.ustavnisud.ba/"

NOTES = [
    "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid), so the text "
    "is the original act (Službeni glasnik Republike Srpske 64/17, 10 July 2017; adopted 15 June 2017, Broj: 02/1-021- "
    "641/17; in force on the eighth day after publication, čl. 416) with every amendment applied by hand (MH-584 for six "
    "chapters, MH-2314 for the whole code), as recorded edit by edit in "
    "scripts/corpus/amendments/rs-krivicni-zakonik-republike-srpske.json and rebuilt by scripts/corpus/rs_criminal_code.py.",
    "Amending acts, all read in full and applied: the laws 15/21 (23 February 2021), 89/21 (čl. 280a), 73/23 (18 August 2023), "
    "19/25 (čl. 278a), 31/25 (4 April 2025), 92/25 (Zakon o prestanku važenja zakona, 23 October 2025, whose čl. 1 repeals "
    "19/25), 25/26 (23 March 2026) and 78/26 (21 August 2026); the High Representative's decision 12/23 of 27 April 2023 "
    "(čl. 321a); and the constitutional courts' decisions below. The act lists of Službeni glasnik Republike Srpske "
    "(scripts/corpus/gazette_toc.py --gazette rs --match KRIVICN; 2017-2026 read 2026-12-18, 2025 and 2026 again on "
    "2026-12-26, to issue 124/2026) list no later law on the code; the Constitutional Court of BiH's communiqué on "
    "U-20/26 (176th plenary session, 20 November 2026) cites the same chain of acts.",
    "Decisions of the Constitutional Court of Republika Srpska (ustavnisud.org). U-69/17 (104/18): the words '... koja nije "
    "bila propisana tim zakonom.' of čl. 2 st. 2 and čl. 56 st. 2 tač. 2 were unconstitutional; 15/21 čl. 1 and 14 have since "
    "replaced both articles whole, so no edit is made. U-73/23 of 27 November 2024 (105/24): čl. 190 st. 6 in the part „lica "
    "koja su međusobno bila ili su još u emotivnoj ili intimnoj vezi, nezavisno od toga da li učinilac dijeli ili je dijelio "
    "domaćinstvo sa žrtvom“; exactly those words were removed, so the paragraph ends 'u istom porodičnom domaćinstvu, te.', "
    "the 'te' of 15/21 not being among the words quoted. U-77/24 of 24 September 2025 (85/25): čl. 46a st. 3 (a sentence of "
    "up to one year replaced by a fine at the convicted person's request) is not in conformity; it was deleted. 25/26 čl. 1 "
    "deleted st. 4, which only limited st. 3, and čl. 2 put čl. 46b in their place.",
    "Decisions of the Constitutional Court of BiH (ustavnisud.ba; the overview of rulings on acts of Republika Srpska, "
    "opci-akti-institucija-rs-bs, read 2026-12-26). U-21/23 of 18 January 2024 (Službeni glasnik BiH 9/24): čl. 280a, added by "
    "89/21, was repealed ('ukida se'); čl. 208a-208đ on defamation are in conformity. The article is kept without text "
    "(meta.json 'repealed'). U-7/25 of 29 May 2025 (Službeni glasnik BiH 36/25): the law 19/25 on čl. 278a was set aside "
    "and ceased to be in force from the day of its publication; 92/25 čl. 1 repealed it again; čl. 278a is kept without text. "
    "U-20/26 of 20 November 2026: čl. 359b, added by 78/26, is not in conformity with čl. I/2 and III/3.b) of the "
    "Constitution of BiH. Only the communiqué on the session was found, not the decision or its publication in Službeni "
    "glasnik BiH; it does not say whether or when the article ceases to be in force, so the text is kept: do not rely on čl. "
    "359b before reading the decision.",
    "čl. 321a (bribery in elections and in the service financed from public funds) was added by the law the High "
    "Representative enacted with decision 12/23 of 27 April 2023 (ohr.int, Bosnian text). The decision is in force at once; "
    "the law enters into force 'osmog dana od dana objavljivanja u „Službenom glasniku Republike Srpske“' (čl. 2). The act "
    "lists of that gazette for 2023 (114 issues, gazette_toc.py --match KRIVICNOG and VISOK… PREDSTAVNIK, read 2026-12-26) "
    "show no such publication, and the Assembly's later laws do not cite it; the Constitutional Court of BiH cites it as "
    "part of the code (U-21/23, U-20/26: 'www.ohr.int - Odluka visokog predstavnika broj 12/23'). The article is kept in "
    "the text on that authority, with this doubt about its entry into force. Its words differ from the code's ('mjera "
    "sigurnosti', 'kaznit će se', 'stava (1)'), and its st. 10 refers to 'članovima 113. i 114. ovog zakona', which in this "
    "code are about the punishment of legal persons, not legal consequences of a conviction (čl. 86-88).",
    "How the amendments were read. 15/21 čl. 6 replaces 'kazna dugotrajnog zatvora' with 'kazna doživotnog zatvora' 'kao i "
    "u cijelom tekstu Zakonika u odgovarajućem padežu': every other form was replaced too ('dan dugotrajnog zatvora' in čl. "
    "59, 'dugotrajni zatvor', 'dugotrajnim zatvorom'), as the code no longer has that punishment; an 'absent' check confirms "
    "that none is left. 15/21 čl. 9 renumbers the paragraphs of čl. 46 (5-8 to 3-6) but not their references, so its st. 4 "
    "and 6 still cite 'stav 5. ovog člana', now another paragraph, where st. 3 (house arrest) is meant. 15/21 čl. 10 prints st. 3 "
    "of the new čl. 46a after the closing quotation mark; it was read as part of the article. 15/21 čl. 34 quotes 'najmanje "
    "pet godina', where čl. 232 st. 4 prints 'najmanje pet godine'; the replacement was made on the printed words. 15/21 čl. "
    "36 and 37 insert words that do not agree with their sentence ('ili drugog oblika seksualnog iskorištavanja, "
    "prisiljavanja na prosjačenje, služenje,'; 'prisiljavanje na prosjačenje, služenje,'): inserted as written. 15/21 čl. "
    "43 quotes 'iz st. 1 i 2.' where čl. 225 st. 3 prints 'iz st. 1. i 2.'. 15/21 čl. 63 deletes čl. 367 with its title: "
    "'(brisano)', the title kept to say what the article was. 15/21 čl. 39 also renumbers čl. 173's last paragraph, printed "
    "'(5)' after '(3)' in 64/17, to '(4)'. 15/21 čl. 40 adds words 'poslije riječi: „domaćinstvu“' in čl. 190 st. 6, which "
    "prints 'domaćinstvu' twice: they were added after the second, at the end of the paragraph (after the first they would "
    "break the clause 'bez obzira na srodstvo'). 15/21 čl. 57 quotes the words of čl. 319 st. 3 as 'kazniće se zatvorom do "
    "tri godine', where 64/17 prints 'kazniće se kaznom zatvora do tri godine': made on the printed words. Titles printed "
    "over two lines (čl. 278a, 293, 330a, 359a, 359b) are joined by a space.",
    "Sources. The text is the National Assembly's adopted Latin text of each law (narodnaskupstinars.net; the 31/25 file, "
    "whose name ends '_la', holds the Cyrillic adopted text, and its edits are written here in Latin letters; the 78/26 file "
    "is under 'javna_rasprava' but is the adopted text, dated 9 July 2026 with its number left blank). The 64/17 file is a "
    "legacy Word .doc: paragraph and item numbers kept as Word list numbering are not in its text, and were taken from the "
    "copy below, line by line (rs_education.restore_labels); the .doc prints 'Član183.' without its space, and the last item "
    "of čl. 414 lost its number. The base text was compared with the Prosecutor's Office of BiH's copy of the code "
    "(tuzilastvobih.gov.ba, 'Krivicni_zakonik_Republike_Srpske_64_17_s.pdf', Cyrillic, text layer, headed '/Службени "
    "гласник Републике Српске број 64/17/'), a typed copy of the gazette text, not the gazette's pages (no copy of those was "
    "found; the gazette's PDF editions need a login). After transliteration it is the same word for word, ignoring "
    "whitespace, hyphens, case and punctuation, and again keeping case and the marks . , ; : ( ) / (rs_education 'strict'), "
    "every restored number included; no wording was corrected. The gazette prints the code in Cyrillic; this text keeps "
    "the Assembly's Latin script. No gazette page of an amending law was found: every inserted text was looked up in the "
    "amending law's adopted text only.",
    "Language as published: ijekavian. 'part' joins 'OPŠTI DIO' or 'POSEBNI DIO' with the chapter ('GLAVA XII - …'), the "
    ".doc's capitals kept as printed ('ZNAČENjE', 'ZLOSTAVLjANjA'). čl. 414-416 have no title. Until MH-2314 this act was "
    "an excerpt of six chapters (GLAVA XI, XII, XIV, XV, XVI, XXV).",
]

CORRECTIONS = rs_education.gazette_corrections([
])

ACTS = [
    {
        "slug": "krivicni-zakonik-republike-srpske",
        "title": "Krivični zakonik Republike Srpske",
        "gazette": "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 "
                   "(Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH "
                   "9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23",
        "recipe": "rs_criminal_code.py",
        "strict": True,
        "title_above": True,
        "labels_from_gazette": True,
        # the article heading the .doc prints without its space ("Član183."), and the last item of čl. 414, whose number
        # the .doc lost and restore_labels does not put back (with label_skip_titles, the line above "Član 415." is
        # taken for an article title)
        "line_fixes": [("Član183.", "Član 183."),
                       ("Pravilnik o vođenju kaznene evidencije iz člana 92. stav 1. ovog zakonika.",
                        "2) Pravilnik o vođenju kaznene evidencije iz člana 92. stav 1. ovog zakonika.")],
        "label_skip_titles": True,
        # sentences and one title (čl. 293) that the .doc breaks with a hard line break
        "join_lines": ["dan lišenja slobode, dan", "dođe do prenošenja zarazne bolesti,",
                       "teško narušavanje zdravlja jednog ili više lica,", "nastupila smrt jednog ili više lica,",
                       "korištenje i upravljanje imovinom,", "može otvoriti stečaj,", "učinjeno prema više lica,",
                       "novac ili imovina iz stava 1. ovog člana,", "proizvodnja ili prerađivanje zabranjeno,",
                       "sredstva u iznosu koji prelazi 10.000 KM,", "ili štednokreditnom djelatnošću,",
                       "na teritoriju Republike Srpske oružanih grupa,"],
        "text_fixes": [("čl. 391", "(1)Ko u namjeri", "(1) Ko u namjeri")],
        "base_copy": "the Prosecutor's Office of BiH's Cyrillic copy of 64/17",
        "base": {"act": "64/17", "url": ASSEMBLY + "usvojeni_zakoni/Krivicni%20zakonik%20Republike%20Srpske_la.zip",
                 "file": "Krivicni_zakonik_Republike_Srpske_la.zip"},
        "gazette_pages": {
            "64/17": {"url": TUZILASTVO + "Krivicni_zakonik_Republike_Srpske_64_17_s.pdf",
                      "file": "Krivicni_zakonik_Republike_Srpske_64_17_s.pdf",
                      "start": "КРИВИЧНИ ЗАКОНИК\nРЕПУБЛИКЕ СРПСКЕ", "end": "Број: 02/1-021- 641/17"},
        },
        "published": {"issue": "64/17", "date": "2017-07-10",
                      "source": "act list of Službeni glasnik Republike Srpske 64/2017 on online.slglasnik.org "
                                "(gazette_toc.py, MH-584: '064/2017 [10. јул 2017.]')"},
        "annulled": [
            {"article": "čl. 278a", "by": "92/25 čl. 1 (and Constitutional Court of BiH, U-7/25, Službeni glasnik BiH 36/25)", "kind": "act",
             "footnote": "Ovim zakonom prestaju da važe … Zakon o dopuni Krivičnog zakonika Republike Srpske („Službeni glasnik "
                         "Republike Srpske“, broj 19/25) …"},
            {"article": "čl. 280a", "by": "Constitutional Court of BiH, U-21/23 (Službeni glasnik BiH 9/24)",
             "footnote": "U skladu sa članom 61. stav (2) Pravila Ustavnog suda, ukida se član 280a. Krivičnog zakonika Republike "
                         "Srpske („Službeni glasnik Republike Srpske” br. 64/17, 104/18, 15/21, 89/21, www.ohr.int – Odluka "
                         "visokog predstavnika broj 12/23 i 73/23)."},
        ],
        "other_urls": [LIST + "krivicni-zakonik-republike-srpske",
                       ASSEMBLY + "usvojeni_zakoni/la/zakon_o_prestanku_vazenja_zakona.zip",
                       COURT + "database/pdf/U-69_17.pdf",
                       COURT + "Odluke.aspx?cat=13&subcat=39&lang=cir&odluka=1680&odldet=5023",
                       COURT + "Odluke.aspx?cat=13&subcat=39&lang=cir&odluka=1762&odldet=5269",
                       BIH_COURT + "uploads/odluke/_bs/U-21-23-1401076.pdf",
                       BIH_COURT + "uploads/documents/opci-akti-institucija-rs-bs_1793622859.pdf",
                       BIH_COURT + "bs/176-plenarna-sjednica"],
        "amendments": [
            # the National Assembly's adopted texts (Latin; 31/25 Cyrillic, though its file name ends '_la'), and the
            # High Representative's page for 12/23
            {"act": "15/21", "url": ASSEMBLY + "usvojeni_zakoni/Zakon%20o%20izmj%20i%20dop%20Krivicnog%20zakonika%20RS_la.zip",
             "file": "Zakon_o_izmj_i_dop_Krivicnog_zakonika_RS_la_15_21.zip", "end": "Broj: 02/1-021-119/21"},
            {"act": "89/21", "url": ASSEMBLY + "usvojeni_zakoni/Zakon.%20o%20dopuni%20Krivicnog%20zakonika_la.zip",
             "file": "Zakon_o_dopuni_Krivicnog_zakonika_la_89_21.zip", "end": "Broj: 02/1-021-586/21"},
            {"act": "12/23", "url": OHR + "odluka-kojom-se-donosi-zakon-o-dopuni-krivicnog-zakonika-republike-srpske/",
             "file": "OHR_odluka_12_23_bs.html", "end": "(Stupanje na snagu)"},
            {"act": "73/23",
             "url": ASSEMBLY + "usvojeni_zakoni/lat%20Zakon%20o%20izmj%20i%20dop%20Krivicnog%20zakonika%20RS_la.zip",
             "file": "lat_Zakon_o_izmj_i_dop_Krivicnog_zakonika_RS_la.zip", "end": "Broj: 02/1-021-812/23"},
            {"act": "19/25", "url": ASSEMBLY + "usvojeni_zakoni/lat_zakon_o_dop_krivicnog_zakonika_rs_hp_la.zip",
             "file": "lat_zakon_o_dop_krivicnog_zakonika_rs_hp_la_19_25.zip", "end": "Broj: 02/1-021-205/25"},
            {"act": "31/25", "url": ASSEMBLY + "usvojeni_zakoni/zakon_o_izmj_i_dop_krivicnog_zakonika_rs_la.zip",
             "file": "zakon_o_izmj_i_dop_krivicnog_zakonika_rs_la.zip", "end": "Број: 02/1-021-444/25"},
            {"act": "25/26", "url": ASSEMBLY + "usvojeni_zakoni/la/Zakon%20o%20izmj%20i%20dop%20Krivicnog%20zakonika%20RS.zip",
             "file": "Zakon_o_izmj_i_dop_Krivicnog_zakonika_RS_25_26.zip", "end": "Broj: 02/1-021-324/26"},
            {"act": "78/26", "url": ASSEMBLY + "javna_rasprava/Zak%20o%20dop%20Krivicnog%20zakonika%20RS.zip",
             "file": "Zak_o_dop_Krivicnog_zakonika_RS_78_26.zip", "end": "Broj: 02/1-021- /26"},
        ],
        "corrections": CORRECTIONS,
        "notes": NOTES,
    },
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--compare", action="store_true", help="print every word difference from the copy of 64/17")
    args = parser.parse_args()
    for act in ACTS:
        rs_education.build(act, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
