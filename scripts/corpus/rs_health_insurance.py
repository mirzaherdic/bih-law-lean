#!/usr/bin/env python3
"""Ingests the RS Zakon o obaveznom zdravstvenom osiguranju (roadmap phase 4, health insurance sweep, stage 1; MH-341, the
RS law left over from MH-123).

  python3 scripts/corpus/rs_health_insurance.py [--offline] [--compare]

No official consolidated text exists (the gazette's e-RP database is paid), so the act is built as the RS banking and
education laws are, by rs_education.build: the National Assembly's adopted Latin text (narodnaskupstinars.net, DOCX or
legacy .doc in a ZIP) is split, compared word by word with the gazette page of the original act, then with case and
punctuation too ("strict", MH-362), and corrected to its wording, and the amending laws are applied by amend.py from
scripts/corpus/amendments/rs-zakon-o-obaveznom-zdravstvenom-osiguranju.json, every inserted text looked up in the amending
law's adopted text and gazette page.

The gazette pages are the PDFs the Health Insurance Fund of RS posts under 'Propisi → Zakoni' (zdravstvo-srpske.org):
93/22 and 132/22 in a font whose Cyrillic letters sit on shifted code points (shifted_cyrillic.py), 67/26 the whole issue
with a clean text layer.

  zakon-o-obaveznom-zdravstvenom-osiguranju   Zakon o obaveznom zdravstvenom osiguranju 93/22, 132/22, 67/26.

--offline uses the originals already in the act's raw/ folder. --compare prints every word difference between the
Assembly's text and the gazette page, including the extraction artefacts the check ignores.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rs_education  # noqa: E402

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
LIST = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni"
FUND = "http://zdravstvo-srpske.org/wp-content/uploads/"

# (article, adopted text, gazette text[, count]): the Assembly's adopted text of 93/22 differs from the gazette page in
# these words; the text follows the gazette.
RS_GAZETTE_93_22 = [
    ("čl. 71", "BMI većim od 35 kg/m2,", "BMI većim od 35 kg/m²,"),
]

# (article, adopted text, gazette text): the strict comparison with the gazette page of 93/22 (case and the marks
# . , ; : ( ) /, rs_education.strict_words; MH-362) found these differences, which the word comparison let through;
# the text follows the gazette.
RS_STRICT_93_22 = [
    ('čl. 41', 'zdravlja,\n2', 'zdravlja;\n2'),
    ('čl. 41', 'lijeka,\n3', 'lijeka;\n3'),
]

NOTES = [
    "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid). The text is "
    "the Zakon o obaveznom zdravstvenom osiguranju as published in Službeni glasnik Republike Srpske 93/22 (21 September "
    "2022; adopted by the National Assembly at its 35th special session on 14 September 2022, Vijeće naroda 21 September "
    "2022, ukaz 01-020-4301/22; in force on the eighth day after publication, čl. 118), with the Zakon o izmjenama i "
    "dopunama Zakona o obaveznom zdravstvenom osiguranju 132/22 (30 December 2022; adopted 27 December 2022, Broj: "
    "02/1-021-1296/22; 19 articles; in force on 1 January 2023, its čl. 19) and the Zakon o izmjenama i dopunama Zakona o "
    "obaveznom zdravstvenom osiguranju 67/26 (21 July 2026; adopted 9 July 2026 at the 39th special session, Vijeće naroda "
    "17 July 2026, ukaz 01-020-2452/26, Broj: 02/1-021-928/26; 42 articles; in force on the eighth day after publication, "
    "its čl. 42) applied by hand (MH-341), as recorded edit by edit in "
    "scripts/corpus/amendments/rs-zakon-o-obaveznom-zdravstvenom-osiguranju.json and rebuilt by "
    "scripts/corpus/rs_health_insurance.py. 93/22 čl. 117 repealed the earlier Zakon o zdravstvenom osiguranju (18/99, "
    "51/01, 70/01, 51/03, 57/03, 17/08, 01/09, 106/09, 110/16, 94/19, 44/20 i 37/22), which is not ingested.",
    "Decisions published with 132/22 (read on the National Assembly's site, list 'Odluke'): the Odluka o postojanju opšteg "
    "interesa za određivanje povratnog dejstva odredbe Zakona o izmjenama i dopunama Zakona o obaveznom zdravstvenom "
    "osiguranju (Broj: 02/1-021-1294/22, 27 December 2022: 'postoji opšti interes da povratno dejstvo ima član 114a. "
    "izmijenjenog zakona', the new čl. 114a on refunds of sick pay for absences up to 28 September 2022 under the repealed "
    "law) and the Odluka o prijevremenom stupanju na snagu Zakona o izmjenama i dopunama Zakona o obaveznom zdravstvenom "
    "osiguranju (Broj: 02/1-021-1295/22: 'postoje naročito opravdani razlozi da navedeni zakon ranije stupi na snagu', "
    "hence čl. 19 of 132/22 sets its entry into force on 1 January 2023, two days after publication). Both are "
    "decisions of the "
    "Assembly, not part of the law's text.",
    "Amendments: the act lists of Službeni glasnik Republike Srpske 2022–2026 (gazette_toc.py --match 'OBAVEZNOM "
    "ZDRAVSTVENOM' --match 'ZDRAVSTVENOM OSIGURANJU', read 2026-12-16, MH-341) list 93/22, 132/22 (with the two "
    "decisions) and 67/26 and no other act amending this law (unchecked issues, no act listed and PDF not conclusive: "
    "2022/116, 2024/074, 104); 67/26 čl. 1 cites the act as 'br. 93/22 i 132/22'. The National Assembly's list of adopted "
    "laws ('zdravstvenom osiguranju') shows the same three laws. No decision of the Constitutional Court of RS on this law "
    "was found in the act lists.",
    "Sources. The words are the National Assembly's adopted Latin text of each law (narodnaskupstinars.net: 93/22 and "
    "132/22 as DOCX, 67/26 as a legacy .doc, each in a ZIP). The adopted text of 67/26 leaves its number blank ('Broj: "
    "02/1-021- /26'); the gazette prints 02/1-021-928/26. The DOCX of 93/22 breaks 19 sentences and the title of section 2 "
    "of GLAVA II with hard line breaks (join_lines in rs_health_insurance.py); the gazette prints each as one paragraph.",
    "Checked against the gazette pages that the Health Insurance Fund of RS posts under 'Propisi → Zakoni' "
    "(zdravstvo-srpske.org): 93/22 ('Zakon-o-obaveznom-zdravst_siguranju-22.pdf', 22 pages, text layer with Cyrillic on "
    "shifted code points, decoded by shifted_cyrillic.py, whose table this page extended by Ћ), 132/22 "
    "('2022-132_dopune-ZOO.pdf', which the Fund lists as the amending law: three pages of the issue that hold it, in the same "
    "font, with other acts of the issue around it) and 67/26 (the whole issue, clean Cyrillic). After transliteration, "
    "ignoring whitespace, hyphens, case and punctuation, the adopted text of 93/22 differs from its gazette page in one "
    "place, corrected to the gazette's wording: 'kg/m2' for 'кг/м²' (čl. 71 t. 15). After it the texts are the same word "
    "for word, every paragraph and item number, title and division title included. Then compared again keeping case and "
    "the marks . , ; : ( ) / (rs_education option 'strict', MH-362): two more differences, corrected to the gazette's "
    "wording (rs_health_insurance.py RS_STRICT_93_22): čl. 41 st. 1 t. 1) and 2) end with ';', not ','. After them the "
    "texts are the same token for token. The adopted texts of the amending laws differ from their gazette pages in these places, each written as "
    "the gazette prints it: 132/22 '01/09' for '1/09' (new čl. 114a) and a comma after 'ugovorom o radu' (new čl. 83 st. "
    "5); 67/26 the paragraph numbers (1) and (2) of the new čl. 29a, which the .doc keeps as Word list numbering, "
    "'donošenje rješenje' for 'donošenje rješenja' (new čl. 69 st. 6) and 'počev' for 'počevši' (new čl. 74 st. 2). Every "
    "text the amending laws insert was found in both their adopted text and their gazette page, punctuation included. "
    "Compared again keeping case and the marks . , ; : ( ) / (rs_education option 'strict' for amending laws, MH-372), "
    "the amending laws' own wording differs in the gazette's house style, each written as the gazette prints it "
    "(gazette_wording, gazette_wording_all): a comma before 'koji/koja/koje glasi (glase)' after the number of a new "
    "paragraph, point or article (132/22 8 times, 67/26 8 times), commas around 'koja postaje tačka 7)', 'koja postaje "
    "tačka 17)' and 'koji postaje stav 3' (67/26, three places), and no comma after the citation of the act in 132/22 čl. 1 ('93/22) u članu "
    "15.'). The 132/22 page is decoded from shifted code points; these are punctuation marks in the instructions, the "
    "same as in the clean 67/26 page, not letters. Every inserted text was found in the gazette pages with its case "
    "too; no text of the act changed.",
    "How 132/22 was read: čl. 1 inserts t. 17) into čl. 15 and the old t. 17) becomes t. 18); čl. 7 says 'dodaju se novi st. "
    "4, 5. i 6.' after čl. 45 st. 3 but quotes four paragraphs, (4) to (7), all inserted (st. 6 says 'Pravilnikom iz stava 4.' "
    "of the pravilnik of st. 5; kept as printed); čl. 8 inserts t. 6) into čl. 50 and renumbers t. 6) and 7); čl. 9 adds the "
    "MKB codes before the comma that closes čl. 51 st. 2 t. 9) and st. 3 t. 2); čl. 14 adds its words to čl. 84 st. 7 before "
    "the full stop; čl. 13 and 15 replace čl. 83 and 85 whole; čl. 17 and 18 insert čl. 114a and 115a with their titles.",
    "How 67/26 was read: čl. 3 inserts t. 5) and 6) into čl. 15 and renumbers t. 5)–18) as 7)–20) (so the points 132/22 "
    "numbered 17) and 18) are now 19) and 20)); čl. 6 deletes čl. 18 t. 1), 4) and 5) and renumbers the rest 1)–3); čl. 9 "
    "deletes čl. 22 st. 4 to 7 (st. 5–7 inserted by 132/22); čl. 10 inserts čl. 29a 'Programi zdravstvene zaštite', which "
    "takes over the programmes čl. 31 st. 3–5, 37 st. 3–13, 38 st. 9–12 and 44 st. 4–6 provided for (all deleted); čl. 15 "
    "replaces čl. 38 st. 5 to 8; čl. 18 deletes in čl. 44 st. 2 the words 'sadržana u listi iz stava (11) ovog člana', which "
    "the text prints as 'stava 11.' (deleted), and renumbers st. 7–13 as 4–10 without changing the references inside them "
    "('iz stava 7.', 'stava 8.', 'st. 7. i 10.', 'stava 12.'; kept as printed); čl. 22 replaces the full stop after čl. 51 "
    "st. 3 t. 4) by a comma and adds t. 5) as quoted, without a closing full stop; čl. 24 replaces the title and text of "
    "čl. 54; čl. 23 makes čl. 53 one unnumbered paragraph whose t. 3) has sub-items '1.' and '2.'; čl. 28 replaces čl. 64 "
    "st. 2, inserts st. 3 and 4 and renumbers st. 3–6 as 5–8; čl. 36 replaces čl. 78 st. 1 and 2 (st. 1 cites 'člana 74. "
    "st. 3. i 4. ovog člana', kept as printed); čl. 37 replaces čl. 83 st. 4 as 132/22 had worded it; čl. 38 inserts čl. 85 "
    "st. 4 and renumbers st. 4 as 5; čl. 41 changes in čl. 115 st. 1 t. 1) the number '3' to '6' (read as '(član 28. stav "
    "6)', the only 3 in that point), deletes st. 3, changes '(član 53. stav 9)' to '(član 54. stav 8)' in the former st. 4 "
    "and renumbers st. 4 and 5 as 3 and 4 (st. 4 still says 'iz st. od 1. do 4.'; kept as printed). Inserted text keeps "
    "the amending laws' quotation marks inside quotations (‘Službenom glasniku Republike Srpske’). 67/26 cites 'člana 28. "
    "stav 6.' (new čl. 71 t. 14) and '(član 28. stav 6)' (čl. 115 st. 1 t. 1)), but čl. 28, which neither amending law "
    "changes, has three paragraphs and its pravilnik is in st. 3; kept as printed and recorded by scripts/lint (MH-341), "
    "as are čl. 44 st. 10 'iz stava 12.' and čl. 115 st. 2 t. 4) '(član 44. stav 11)' (93/22 already cited st. 11 for the "
    "pravilnik of st. 12).",
    "Language as published: ijekavian. Chapter titles 'GLAVA …' are recorded as 'part', the numbered section titles of GLAVA "
    "II and III as 'section' (with the sub-sections 2.1 and 2.2 of section 2 of GLAVA III: 'section' '2. … / 2.1. …'), and "
    "each article's title, printed above 'Član N.', as 'heading'. Articles whose paragraphs the source does not number "
    "(čl. 1, 4–13, 15, 17, 18, 27, 42, 50, 52, 53, 71, 80–82, 90, 101, 102, 106, 114a, 115a, 117, 118) have one "
    "paragraph each.",
]

ACTS = [
    {
        "slug": "zakon-o-obaveznom-zdravstvenom-osiguranju",
        "strict": True,   # compared with case and punctuation too (MH-362)
        "title": "Zakon o obaveznom zdravstvenom osiguranju",
        "gazette": "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26",
        "published": {"issue": "93/22", "date": "2022-09-21",
                      "source": "the masthead of Službeni glasnik Republike Srpske 93/22 on its gazette page ('Сриједа, "
                                "21. септембар 2022. године')"},
        "base": {"act": "93/22", "url": ASSEMBLY + "lat%20Zakon%20o%20obaveznom%20zdravstvenom%20osiguranju_la.zip",
                 "file": "lat_Zakon_o_obaveznom_zdravstvenom_osiguranju_la.zip"},
        "title_above": True,
        "numbered_subtitles": True,   # "2.1. Utvrđivanje …" under "2. Pravo na naknade …" (GLAVA III)
        # The DOCX breaks these sentences (and the title of section 2 of GLAVA II) with hard line breaks; the gazette
        # prints them as one paragraph each: the line ending so is joined to the next.
        "join_lines": ["matična evidencija i",                                       # section 2. of GLAVA II
                       "profesionalnu djelatnost kao",                               # čl. 15 t. 3
                       "samo po jednom", "da postojanje osnova osiguranja",          # čl. 16 st. 1, 2
                       "međunarodni ugovor ostvaruje prava iz obaveznog zdravstvenog osiguranja",  # čl. 21 st. 1
                       "promjena u svojstvu osiguranika",                            # čl. 22 st. 1
                       "koju čine podaci", "uplatiocima i uplatama doprinosa,",      # čl. 23 st. 1
                       "zdravstvene zaštite ostvaruje", "pedijatrijskog tima",       # čl. 29 st. 1
                       "ili u određenom procentu",                                   # čl. 49 st. 1
                       "dijete u trajanju",                                          # čl. 51 st. 3
                       "i 51. ovog zakona",                                          # čl. 52 st. 1
                       "i zahtjev osiguranog lica",                                  # čl. 63 st. 2
                       "poslije bolničkog liječenja",                                # čl. 67 st. 2
                       "prigovoru osiguranika Fonda na ocjenu",                      # čl. 74 st. 5
                       "nije zadovoljan ocjenom",                                    # čl. 78 st. 1
                       "privremeno spriječen",                                       # čl. 79 st. 1
                       "nije se pridržavao preporuka",                               # čl. 86 st. 2
                       "ovog zakona okončaće se",                                    # čl. 113 st. 2
                       "ako nisu u suprotnosti"],                                    # čl. 115 st. 5
        "gazette_pages": {
            "93/22": {"url": FUND + "2025/12/Zakon-o-obaveznom-zdravst_siguranju-22.pdf",
                      "file": "SG_93-22_Zakon_o_obaveznom_zdravstvenom_osiguranju.pdf", "decode": "shifted_cyrillic",
                      "start": "ЗАКОН\nО ОБАВЕЗНОМ ЗДРАВСТВЕНОМ ОСИГУРАЊУ", "end": "Број: 02/1-021-978/22"},
            "132/22": {"url": FUND + "2025/12/2022-132_dopune-ZOO.pdf",
                       "file": "SG_132-22_Zakon_o_izmjenama_i_dopunama.pdf", "decode": "shifted_cyrillic",
                       "start": "ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О ОБАВЕЗНОМ", "end": "Број: 02/1-021-1296/22",
                       # the running header of the issue's page 21, read inside the new čl. 22 st. 5
                       "remove": ["30.12.2022. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 132 21 "]},
            "67/26": {"url": FUND + "2026/07/Zakon-o-izmjenama-i-dopunama-Zakona-o-obaveznom-zdravstvenom-osiguranju-67-26.pdf",
                      "file": "SG_67-26.pdf",
                      "start": "ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О\nОБАВЕЗНОМ ЗДРАВСТВЕНОМ ОСИГУРАЊУ",
                      "end": "Број: 02/1-021-928/26"},
        },
        "amendments": [
            {"act": "132/22", "url": ASSEMBLY + "lat%20Zak%20o%20izmj%20i%20dop%20Zakona%20o%20obaveznom%20zdravstvenom%20"
                                                "osiguranju_la.zip",
             "file": "lat_Zak_o_izmj_i_dop_Zakona_o_obaveznom_zdravstvenom_osiguranju_la.zip",
             "end": "Broj: 02/1-021-1296/22", "compare": True, "strict": True,
             "gazette_wording": [("17/08, 01/09, 106/09", "17/08, 1/09, 106/09"),
                                 ("ugovorom o radu, može se propisati veći osnov", "ugovorom o radu može se propisati veći osnov"),
                                 ("93/22), u članu", "93/22) u članu")],   # strict comparison (MH-372)
             # the gazette's house style, found by the strict comparison (MH-372): "novi stav 7, koji glasi:"
             "gazette_wording_all": [(". koji glas", ", koji glas", 6), (") koja glasi", "), koja glasi", 2)]},
            {"act": "67/26", "url": ASSEMBLY + "la/Zak%20o%20izmj%20i%20dop%20Zak%20o%20obav%20zdravst%20osig.zip",
             "file": "Zak_o_izmj_i_dop_Zak_o_obav_zdravst_osig.zip", "end": "Broj: 02/1-021- /26", "compare": True, "strict": True,
             # the legacy .doc keeps the paragraph numbers (1) and (2) of the new čl. 29a as Word list numbering
             "gazette_wording": [("Član 29a.\nProgrami zdravstvene", "Član 29a.\n(1) Programi zdravstvene"),
                                 ("\nUpravni odbor Fonda, uz saglasnost ministra, do 31. jula",
                                  "\n(2) Upravni odbor Fonda, uz saglasnost ministra, do 31. jula"),
                                 ("predlaže donošenje rješenje po žalbi", "predlaže donošenje rješenja po žalbi"),
                                 ("duže od 30 dana, počev od 31. dana", "duže od 30 dana, počevši od 31. dana"),
                                 # the last three: the strict comparison (MH-372)
                                 ("tačka 5) koja postaje tačka 7) mijenja", "tačka 5), koja postaje tačka 7), mijenja"),
                                 ("tački 15) koja postaje tačka 17) poslije", "tački 15), koja postaje tačka 17), poslije"),
                                 ("stavu 4. koji postaje stav 3. u tački", "stavu 4, koji postaje stav 3, u tački")],
             # the gazette's house style, found by the strict comparison (MH-372): "novi stav 4, koji glasi:"
             "gazette_wording_all": [(". koji glas", ", koji glas", 6), (") koja glasi", "), koja glasi", 1),
                                     (") koje glase", "), koje glase", 1)]},
        ],
        "corrections": [{"op": "replace", "article": c[0], "old": c[1], "new": c[2], "count": (c[3:] or (1,))[0]}
                        for c in RS_GAZETTE_93_22 + RS_STRICT_93_22],
        "notes": NOTES,
        "recipe": "rs_health_insurance.py",
        "other_urls": [LIST + "?combine=zdravstvenom%20osiguranju", LIST + "/zakon-o-obaveznom-zdravstvenom-osiguranju",
                       LIST + "/zakon-o-izmjenama-i-dopunama-zakona-o-obaveznom-zdravstvenom-osiguranju",
                       LIST + "/zakon-o-izmjenama-i-dopunama-zakona-o-obaveznom-zdravstvenom-osiguranju-0",
                       "http://zdravstvo-srpske.org/propisi-i-dokumenti/propisi/zakoni/"],
    },
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--compare", action="store_true", help="print every word difference from the gazette page")
    args = parser.parse_args()
    for act in ACTS:
        rs_education.build(act, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
