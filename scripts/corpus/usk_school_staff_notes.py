"""The notes of meta.json for the acts of usk_school_staff.py (MH-3209)."""

ARCHIVE = ("Source: the whole issue of Službeni glasnik Unsko-sanskog kantona (Izdanje na bosanskom jeziku) in the gazette "
           "archive www.sluzbeniglasnikusk.com, kept by the Government's Ured za zajedničke poslove. Files: ")
CHECK = ("Amendment check (2027-01-01, MH-3209): the full text of every later issue in the archive up to 29/26 (ids to 739; "
         "the last one issued when read) was searched for the act's title: {found}. Pages printed as images (plans, tables, "
         "forms) have no text and were not read. Decisions of the Constitutional Court "
         "of the Federation published only in Službene novine FBiH were not searched.")
NONE = "no act amends, corrects, repeals or annuls it"
ORIGINAL = "The text is the original act ({issue}; {adopted}); no official consolidated text exists, and none is needed. "
ROWS = ("The table of points is printed across both columns{pages}. It stands in its place as one line per row, the cells "
        "joined by ' | '. {more}Its words were compared with the page's words and are the same; the page prints no ' | '.")
FORMS = "The printed forms after the signature ({forms}) are not transcribed: {cited}."
OLD_LAW = ("It was adopted under the Zakon o srednjem obrazovanju 17/12, which the Zakon o srednjem obrazovanju 29/25 čl. 197 "
           "st. 1 repealed from 1. 1. 2026. The new law keeps only the pedagogical standards expressly (čl. 197 st. 2) and "
           "orders a new rulebook on this subject within twelve months (čl. 194 st. 1 {item}); none was found in the issues to "
           "29/26. "
           "Whether it applies until then is a question of interpretation, not settled here. ")

NOTES: dict[str, list[str]] = {
    "zakon-o-studentskom-standardu": [
        "Not an official consolidated text: none was found, so the text is the original act (8/18, 20 March 2018, item 210; "
        "adopted by the Assembly on 5. 3. 2018; in force on the eighth day after publication, čl. 80) with the Zakon o "
        "izmjenama i dopunama Zakona o studentskom standardu (19/25, 29 July 2025, item 927; adopted 15. 7. 2025; in force "
        "on the eighth day after publication) applied by hand, edit by edit, in scripts/corpus/amendments/"
        "canton-unsko-sanski-zakon-o-studentskom-standardu.json. Every text an edit inserts was checked to appear word for "
        "word in the amending act.",
        ARCHIVE + "8/18 5ab0cd89b423b_8.pdf (id 431), 19/25 6889ef77cf737_19.pdf (id 698). The Ministry's register "
        "(monksusk.ba) does not list this law. " + CHECK.format(found="the only act that amends it is 19/25"),
        "Applying 19/25: čl. 2 adds 'U ustanovi studentskog standarda' and a comma at the start of čl. 7 st. (1); the capital "
        "of 'Pravo' became small. čl. 7 st. (4) was replaced and st. (5) added.",
        "Printed so and kept: čl. 4 st. (4) closes a bracket that it does not open ('hroničnim bolestima)'); čl. 13 st. (4) "
        "speaks of 'prekršaja iz stava (2) ovog Zakona'; čl. 17 st. (4) 'protiv čovječnosti drugih dobara'; čl. 52 st. (1) "
        "and čl. 74 st. (1) number a single paragraph; čl. 77 b) cites čl. 17 for the founder's consent.",
    ],
    "pravilnik-o-radu-doma-ucenika": [
        ORIGINAL.format(issue="3/18, 22 January 2018, item 82", adopted="signed by the cantonal minister of education on "
                        "27. 12. 2017; in force on adoption")
        + "It ended the rulebook of 21/13 and an unpublished one of 14. 6. 2017. " + OLD_LAW.format(item="rr)"),
        ARCHIVE + "3/18 5a687b065154f_3.pdf (id 417). " + CHECK.format(found=NONE + "; yearly programmes on aid for pupils in "
                                                                     "homes (to 2022 and later) apply it"),
        "The closing part under 'IV - ZAVRŠNE ODREDBE' has no article number: it is the entry 'Završne odredbe', two "
        "paragraphs (entry into force; repeal). Printed so and kept: 'FINASIRANJA' (title III), 'zaštiticivilnih' (čl. 10), "
        "'tačke (1) ovog člana' for a paragraph (čl. 10 st. 2).",
    ],
    "pravilnik-za-prijem-u-radni-odnos-u-osnovnim-i-srednjim-skolama": [
        ORIGINAL.format(issue="29/21, 22 October 2021, item 1106", adopted="signed by the cantonal minister of education on "
                        "13. 9. 2021; in force on adoption")
        + "čl. 16 ended the criteria of 7/17, 19/17 and 2/20. " + OLD_LAW.format(item="jj)")
        + "For primary schools, the Zakon o osnovnom odgoju i obrazovanju 19/23 čl. 111 st. (10) also orders a rulebook on the "
        "competition.",
        ARCHIVE + "29/21 6173f45ca4879_29.pdf (id 556). " + CHECK.format(found=NONE),
        FORMS.format(forms="Obrazac broj I to IV: lists of candidates and points", cited="čl. 9, 10 and 11 cite them as part "
                     "of the rulebook"),
        "Printed so and kept: 'školamana području Unsko sanskog-kantona' (čl. 1), 'kanditata', 'administartivno-tehničke'. "
        "An unnumbered sentence in čl. 6 st. (4) and čl. 10 st. (4) starts a line of its own inside its paragraph.",
    ],
    "pravilnik-za-prijem-u-radni-odnos-u-predskolskim-ustanovama": [
        ORIGINAL.format(issue="22/20, 4 September 2020, item 837", adopted="signed by the cantonal minister of education on "
                        "23. 7. 2020; in force on adoption")
        + "čl. 11 ended the criteria of 7/17, 19/17 (printed '19717') and 2/20 for preschools. It was adopted in connection "
        "with the Zakon o predškolstvu 3/97, which the Zakon o predškolskom odgoju i obrazovanju 5/26 replaced; that law "
        "orders a new rulebook on the competition (čl. 43 st. 10). None was found in the issues to 29/26. Whether this one "
        "applies until then is a question of interpretation, not settled here.",
        ARCHIVE + "22/20 5f522a01cb1c2_22.pdf (id 517). " + CHECK.format(found=NONE),
        FORMS.format(forms="Obrazac broj 1 to 4: lists of candidates and points", cited="čl. 6, 7 and 8 cite them as part of "
                     "the rulebook"),
        "Printed so and kept: the last item of čl. 4 st. (2) is lettered '(f)', the others 'a)' to 'e)'; 'ustanovamana' "
        "(čl. 1); čl. 9 st. (1) cites 'člana (8)'.",
    ],
    "pravilnik-o-kriterijima-za-prestanak-potrebe-za-radom-uposlenika": [
        "Not an official consolidated text: none was found, so the text is the original act (13/19, 11 June 2019, item 435; "
        "signed by the cantonal minister of education on 23. 5. 2019; in force on adoption) with two amending rulebooks "
        "applied by hand, edit by edit, in scripts/corpus/amendments/canton-unsko-sanski-pravilnik-o-kriterijima-za-prestanak-"
        "potrebe-za-radom-uposlenika.json: 16/20 (29 June 2020, item 568; signed 3. 6. 2020) and 15/24 (3 June 2024, item "
        "676; signed 14. 5. 2024), both in force on adoption. Every text an edit inserts was checked to appear word for word "
        "in the amending act. čl. 34 ended the criteria of 9/14 and 12/14. " + OLD_LAW.format(item="ii)")
        + "The same law punishes acting against this rulebook, which it names by title without a gazette (29/25 čl. 184 t)).",
        ARCHIVE + "13/19 5cffeca1b4a67_13.pdf (id 472), 16/20 5efae161eaf98_16.pdf (id 510), 15/24 665e37a7780d9_15.pdf "
        "(id 653). " + CHECK.format(found="only 16/20 and 15/24 amend it"),
        "Applying 16/20: the new st. (3) of čl. 5 is quoted without its number, which the amending article gives; its quotation "
        "ends without a full stop, and so does the text here. čl. 21 had one paragraph, printed without a number; the "
        "amending act calls it 'stav (1)' and adds st. (2). The new čl. 34a st. (3) speaks of the data 'u stavu (3) ovog "
        "člana', itself, as printed.",
        "Applying 15/24: čl. 1 adds 'i asistenti u nastavi' after 'rukovodioci' in 'stav (1) tački I', the title of group I of "
        "the table; groups V's equal title was left. čl. 6 and 7 write '15.08.' where the original prints '01. 08.' with a "
        "space; the amending spelling was taken. The new čl. 24 carries a new title, '(Objava lista)'. The new čl. 25 st. "
        "(6) and čl. 26 st. (3) and (7) are quoted without a final full stop. čl. 29 st. (1) no longer speaks of a dismissal, "
        "while its title and st. (2) to (5) still do.",
        ROWS.format(pages=" (čl. 9, 10, 11, 12 and 13; pages 41 to 46)", more="They were read on the pages and transcribed, "
                    "because the text layer draws some of them inside the next article. ")
        + " The points are printed with a dash before them ('- 0,11', '-1bod'), which is no minus sign. In čl. 13 the letter of "
        "each item stands twice in the text layer ('a) a)'), kept so. čl. 10 numbers only its second paragraph.",
        FORMS.format(forms="Obrazac br. 1 and 2: data on surplus staff and on vacancies", cited="čl. 21 cites them as part of "
                     "the rulebook"),
    ],
    "pravilnik-o-ocjenjivanju-i-napredovanju-u-predskolskim-ustanovama-i-osnovnim-skolama": [
        ORIGINAL.format(issue="18/25, 11 July 2025, item 910", adopted="signed by the cantonal minister of education on "
                        "11. 6. 2025; in force on the day after publication")
        + "It was adopted under the Zakon o osnovnom odgoju i obrazovanju 19/23 čl. 119 and 121 (the enacting clause gives its "
        "amending law as '20/23'; it is 20/24). The Zakon o predškolskom odgoju i obrazovanju 5/26 čl. 51 refers to this "
        "rulebook by its gazette number.",
        ARCHIVE + "18/25 687112a19d43d_18.pdf (id 697). " + CHECK.format(found=NONE),
        ROWS.format(pages=" (čl. 7; pages 7 to 11)", more="Group titles, centred on the page, are lines without points; where a "
                    "row lists its points by hours or kind, each of these is a line of its own under the row. "),
        "Printed so and kept: the title 'III..POSTUPAK …'; in čl. 3 the unnumbered sentence on the standards of occupation "
        "after st. (2); in čl. 14 the duties follow each other inside the paragraph, each after a dash; 'višeg' in čl. 12 "
        "st. (5); 'komsije' and 'po skupni' in the table. Under 'od 21 do 30 sati' and 'više od 40 sati' the hours from 31 "
        "to 40 are not named.",
        FORMS.format(forms="Obrazac zahtjeva za napredovanje", cited="čl. 9 st. (3) makes it part of the rulebook"),
    ],
    "pravilnik-o-ocjenjivanju-i-napredovanju-u-srednjim-skolama": [
        ORIGINAL.format(issue="6/26, 17 March 2026, item 272", adopted="signed by the cantonal minister of education on "
                        "20. 2. 2026; in force on adoption")
        + "It was adopted under the Zakon o srednjem obrazovanju 29/25 čl. 134; čl. 17 ended the rulebook of 20/18 and 9/20. "
        "Item 271 of the same issue is an agreement with the unions on adopting it, not part of it.",
        ARCHIVE + "6/26 69b92c3c67e7c_06.pdf (id 716). " + CHECK.format(found=NONE + "; 11/26 (id 721) only sets a fee for "
                                                                      "the commission of čl. 8"),
        ROWS.format(pages=" (čl. 7; pages 41 to 45)", more="Group titles, centred on the page, are lines without points; where a "
                    "row lists its points by hours or kind, each of these is a line of its own under the row. Two rows that "
                    "go on over a page were joined. "),
        "Printed so and kept: čl. 4 has no title; čl. 5 st. (2) c) has 'stručni saradnik savjetnik', čl. 6 st. (3) 'stručni "
        "savjetnik saradnik'; in čl. 14 the duties follow each other inside the paragraph, each after a dash; čl. 18 'objavit "
        "će se „Službenom glasniku'. Under 'od 21 do 30 sati' and 'više od 40 sati' the hours from 31 to 40 are not named.",
    ],
    "pravilnik-o-polaganju-strucnog-ispita-nastavnika-i-strucnih-saradnika": [
        ORIGINAL.format(issue="30/12, 12 December 2012, item 992", adopted="signed by the cantonal minister of education on "
                        "20. 11. 2012; in force on the eighth day after publication")
        + "čl. 33 ended the rulebook of 7/05. čl. 32 st. (2) extends it to preschools and primary schools until they have their "
        "own rulebook; none was found. " + OLD_LAW.format(item="mm)") + "29/25 čl. 129 st. (3), 19/23 čl. 120 st. (4) and 5/26 čl. 50 st. (6) each "
        "order a rulebook on the exam.",
        ARCHIVE + "30/12 sl_glasnik_2012/sl_gl_br_30.pdf (id 112; the archive lists no other copy). Amendment check "
        "(2027-01-01, MH-3209): the contents of the issues from 31/12 to 24/17 (their first and last pages, ids 113 to 383; "
        "MH-3011) and the full text of those from 1/17 to 29/26 (ids 384 to 739) were searched for the act's title: " + NONE
        + ". An act whose title the contents do not print would be missed in the first group. Decisions of the "
        "Constitutional Court of the Federation published only in Službene novine FBiH were not searched.",
        "The issue sets this act in a separation colour that the reader's test for white glyphs takes for white, so the test was "
        "not used here. Compounds are printed with a spaced dash in many places ('odgojno – obrazovni'), kept so; a dash at "
        "the start of a line was joined to the line before (čl. 2, 12, 19, 26). Printed so and kept: 'Orgniziraju', "
        "'zakonodano-pravne', 'članu (1)' (čl. 26).",
        FORMS.format(forms="obrasci 1 to 3: application, record, certificate", cited="čl. 19, 27 and 28 cite them"),
    ],
}
