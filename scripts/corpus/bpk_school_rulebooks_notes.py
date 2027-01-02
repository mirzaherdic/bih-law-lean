"""The notes of the acts of bpk_school_rulebooks.py (MH-3207)."""
G = "Službene novine Bosansko-podrinjskog kantona Goražde "
MIN = "Issued by the cantonal ministry of education on {date}, Broj {no}; "
DAY = "in force on the day it was adopted, before publication ({art})"
EIGHTH = "in force on the eighth day after publication ({art})"
CHECK = ("Amendment check (2027-01-01, MH-3207): the text layers of the gazette's issues on the Government's page, 2016 to 16/26, were "
         "searched in both scripts for amending acts and corrections of this one; {found} 4/16 and 7/16 are scans and were not read.")
NONE = "none amends, corrects or ends it."
FORMS = "The forms printed after the signature ({forms}) are pictures without a text layer and are not ingested."
POSITION = "A paragraph without a printed number is counted by position."
PRINTED = "Printed as in the gazette (not corrected): "
PRIMARY, SECONDARY = "Zakon o osnovnom odgoju i obrazovanju 5/16", "Zakon o srednjem obrazovanju i odgoju 10/11, 5/16"

NOTES = {
    "zakon-o-priznavanju-inozemnih-visokoskolskih-obrazovnih-kvalifikacija": [
        G + "4/21 (19 April 2021, item 280, from p. 721), adopted by the Assembly on 15. 4. 2021, Broj 01-02-287/21; in force eight days "
        "after publication (čl. 25). It ends čl. 154 of the Zakon o visokom obrazovanju 2/10, 12/14, 10/17 (čl. 23).",
        CHECK.format(found=NONE), "Croatian text.",
        PRINTED + "'dužnaje' (čl. 24), čl. 21 st. (1) without its first word 'O'. Words broken at a line end "
        "without a hyphen are joined: 'UNESCO' (čl. 2), 'SFRJ' (čl. 4), 'FBiH' (čl. 14)."],
    "pravilnik-o-pracenju-ocjenjivanju-rada-i-sticanju-strucnih-zvanja-nastavnika-strucnih-saradnika-i-saradnika": [
        G + "2/17 (17 January 2017, item 106, PDF p. 23). " + MIN.format(date="29. 12. 2016", no="10-38-3902/16")
        + EIGHTH.format(art="čl. 25") + f". Made under čl. 79 of the {PRIMARY}, čl. 124 of the {SECONDARY} and čl. 49 of the preschool "
        "law. It repeals the earlier rulebook 15/11, 4/15 (čl. 24).",
        "Amended by 10/23 (29 August 2023, item 847; adopted and in force 28. 8. 2023) and 6/25 (4 June 2025, item 610; 8. 5. 2025; in "
        "force the day after publication), both applied.",
        CHECK.format(found="10/23 and 6/25 are the only ones."),
        FORMS.format(forms="PZ 5 to PZ 12 with their variants, 2/17, 10/23 and 6/25"),
        "The gazette prints no number for čl. 2: its text stands between čl. 1 and čl. 3 and is given that number.",
        PRINTED + "'ocijenjivanja', 'sl. Koji', 'Ovog' inside a sentence. 10/23 čl. 2 prints 'ra-zovanja' inside a line: read "
        "'obrazovanja'. 6/25 is Croatian: čl. 4 st. (2) keeps its words."],
    "pravilnik-o-opcem-strucnom-nadzoru-u-predskolskim-ustanovama-osnovnim-i-srednjim-skolama": [
        G + "2/17 (17 January 2017, item 109, PDF p. 370). " + MIN.format(date="29. 12. 2016", no="10-38-3901/16")
        + DAY.format(art="čl. 10") + ". It repeals the earlier rulebook 9/11 (čl. 10).",
        CHECK.format(found=NONE), FORMS.format(forms="the record of supervision")],
    "pravilnik-o-pedagosko-strucnom-nadzoru-u-predskolskim-ustanovama-osnovnim-i-srednjim-skolama": [
        G + "2/17 (17 January 2017, item 110, PDF p. 380). " + MIN.format(date="29. 12. 2016", no="10-38-3903/16")
        + DAY.format(art="čl. 11") + ". It repeals the earlier rulebook 14/13 (čl. 11).",
        "Amended by 3/24 (2 April 2024, item 391; adopted and in force 21. 2. 2024), applied: in čl. 1, 3, 4 and 6 to 10 'stručni savjetnik za "
        "oblast obrazovanja' becomes 'predstavnik Pedagoškog zavoda' in every case form (the act orders this 'u svim odgovarajućim "
        "gramatičkim oblicima'). In čl. 3 st. (2) this leaves 'predstavnici Pedagoškog zavoda Pedagoškog zavoda'.",
        CHECK.format(found="3/24 is the only one."), FORMS.format(forms="PZ 5a, PZ 5b, PZ 5c"),
        PRINTED + "čl. 9 st. (1) without its first word 'O'."],
    "pravilnik-o-polaganju-strucnog-ispita-odgajatelja-nastavnika-i-strucnih-saradnika": [
        G + "10/16 (3 August 2016, item 658, PDF p. 248). " + MIN.format(date="2. 8. 2016", no="10-38-2397/16")
        + EIGHTH.format(art="čl. 18") + ", applied from the school year 2016/17. It repeals the earlier rulebook 8/13, 2/14 (čl. 17).",
        CHECK.format(found=NONE), POSITION,
        PRINTED + "čl. 7 refers to the conditions 'iz člana 7. ovog Pravilnika', that is, to itself."],
    "pravilnik-o-disciplinskoj-odgovornosti-radnika-u-srednjim-skolama": [
        G + "8/24 (11 September 2024, PDF p. 545). " + MIN.format(date="11. 9. 2024", no="10-34-3057/24") + DAY.format(art="čl. 29")
        + f". Made under the {SECONDARY}, 9/20, 4/24.",
        CHECK.format(found=NONE),
        "Unnumbered text inside a numbered article stands as further lines of the numbered paragraph before it (čl. 12 st. (13) and (15), "
        "čl. 13 st. (2) and (3))."],
    "pravilnik-o-nacinu-pracenja-i-ocjenjivanja-ucenika-u-devetogodisnjoj-osnovnoj-skoli-i-osnovnoj-muzickoj-skoli": [
        G + "10/16 (3 August 2016, item 652, PDF p. 222). " + MIN.format(date="2. 8. 2016", no="10-38-2393/16")
        + DAY.format(art="čl. 45") + ". It repeals the earlier rulebook 10/11, 9/14 (čl. 44).",
        CHECK.format(found=NONE), PRINTED + "'psnovnoj' (čl. 44)."],
    "pravilnik-o-pracenju-provjeravanju-i-ocjenjivanju-ucenika-srednjih-skola": [
        G + "5/21 (item 404, PDF p. 123; the issue's first page dates it 16. 5. 2021, its running heads 7. 5. 2021). "
        + MIN.format(date="26. 4. 2021", no="10-34-1282/21") + EIGHTH.format(art="čl. 48") + ", applied from the school year 2021/22 "
        f"(čl. 49). Made under čl. 87 st. 7 of the {SECONDARY}, 9/20. It repeals the two rulebooks 15/12 (čl. 47). Serbian text, in Cyrillic.",
        "Amended by 2/25 (17 February 2025, item 184; 4. 2. 2025; in force the day after publication), applied. 2/25 is Bosnian, in Latin: "
        "its words stand in Latin in the Cyrillic text.",
        "2/25 čl. 1 renumbers čl. 13 st. (2) to (11) as (3) to (12) and leaves the references inside the article as they were: 'ставом (9)' "
        "in the present st. (8) and 'става (9)' in the present st. (12) mean the present st. (10).",
        CHECK.format(found="2/25 is the only one.")],
    "pravilnik-o-polaganju-mature-i-zavrsnog-ispita-u-srednjoj-skoli": [
        G + "5/21 (item 406, PDF p. 186; the issue's first page dates it 16. 5. 2021, its running heads 7. 5. 2021). "
        + MIN.format(date="26. 4. 2021", no="10-34-1283/21") + EIGHTH.format(art="čl. 58") + ", applied from the school year 2021/22 "
        "(čl. 59). It repeals the rulebook 9/12 (čl. 57). Serbian text, in Cyrillic.",
        "Corrected in 12/21 (31 December 2021, p. 2712; 24. 12. 2021, Broj 10-34-3908/21), applied: čl. 26 st. (7) b) 'kod poslovnog "
        "subjekta'; čl. 25; čl. 54 now cites čl. 25 st. (2), not st. (4).",
        "Amended by 7/25 (14 July 2025, item 748; adopted and in force 18. 6. 2025), applied: čl. 45 replaced.",
        CHECK.format(found="the correction in 12/21 and 7/25 are the only ones."),
        "čl. 25: 5/21 started a st. (3) in the middle of a word ('за по-' / '(3) лагање завршног испита'). The correction deletes that "
        "number and makes st. (4) to (7) st. (3) to (6). It is Bosnian, in Latin: its words in čl. 26 stand in Latin.",
        PRINTED + "'књиженовсти', 'ополагању' (čl. 43)."],
    "kriterijumi-za-prijem-ucenika-u-prvi-razred-srednjih-skola": [
        G + "6/25 (4 June 2025, item 613, PDF p. 186). " + MIN.format(date="2. 6. 2025", no="10-34-1513-9/25")
        + DAY.format(art="čl. 21") + ". They end the criteria of 3. 6. 2024, Broj 10-34-1491-9/24 (čl. 20).",
        CHECK.format(found=NONE + " No criteria for the school year 2026/27 were found in the issues to 16/26."),
        "The act numbers no paragraph: paragraphs are counted by position. Croatian text. Its only division title is 'OPĆE ODREDBE'.",
        "The two tables (čl. 11, entrance examination; čl. 15, subjects of each school) are given one row to a line, cells divided by "
        "' | '; they were read on the page and their letters compared with the text layer. In čl. 15 the row 'Administrativna' prints "
        "'Strani' without 'jezik'.",
        PRINTED + "'suklano' (čl. 2), 'se utvrđuje se' and an unclosed bracket (čl. 10)."],
    "pravilnik-o-obrazovanju-vanrednih-ucenika-polaznika": [
        G + "10/23 (29 August 2023, item 845, PDF p. 183). " + MIN.format(date="15. 8. 2023", no="10-34-2562/23") + "it states no day of "
        f"entry into force. Made under čl. 84 st. (8) of the {SECONDARY}, 9/20. It ends the provisions of the rulebook 16/11 on part-time "
        "pupils (čl. 46).",
        "Amended by 10/25 (28 October 2025, item 1106; adopted and in force 16. 10. 2025), applied: four items at the end of čl. 14 st. (2). "
        "10/25 is Serbian, in Cyrillic: its items stand in Cyrillic.",
        CHECK.format(found="10/25 is the only one."), POSITION,
        PRINTED + "čl. 14 has 'Ostale službe:' before st. (1); čl. 39 prints no item d): 'Izazivanja rasne i nacionalne netrpeljivosti u "
        "školi' follows c) on a line of its own; čl. 43 st. (1) lacks its first word 'O'; 'Bosanskopo-drinjskog', 'kaandidat'."],
    "pravilnik-o-vodjenju-pedagoske-dokumentacije-i-evidencije-u-osnovnoj-skoli": [
        G + "8/24 (11 September 2024, item 986, PDF p. 329). " + MIN.format(date="30. 8. 2024", no="10-34-2944/24")
        + DAY.format(art="čl. 63") + ". It ends the rulebook 2/17, 3/18, 13/20, with exceptions for pupils already enrolled (čl. 62).",
        "Amended by 12/24 (27 December 2024, item 1414; 18. 12. 2024), 8/25 (31 July 2025, item 857; 2. 6. 2025) and 8/26 (6 July 2026, "
        "item 780; 1. 7. 2026), all in force on the day they were adopted, all applied.",
        CHECK.format(found="12/24, 8/25 and 8/26 are the only ones."),
        FORMS.format(forms="OŠ and OMŠ, 8/24, 12/24, 8/25 and 8/26"),
        "12/24 and 8/26 are Croatian ('stavak', 'članak'): the paragraphs they write keep their words.",
        PRINTED + "čl. 57 starts st. (2) in the middle of a sentence ('… godišnjeg programa rada' / '(2) na osnovu Metodologije'), so st. "
        "(1) and (2) are one sentence; čl. 61 st. (2) lacks its first word 'O'; čl. 9 has an item 'o) m)'; 'individulane' (čl. 9)."],
    "pravilnik-o-vodjenju-pedagoske-dokumentacije-i-evidencije-u-srednjoj-skoli": [
        G + "8/24 (11 September 2024, item 985, PDF p. 117). " + MIN.format(date="30. 8. 2024", no="10-34-2945/24")
        + DAY.format(art="čl. 58") + ". It ends the rulebook 15/11, 6/13, 3/18, 5/20, 3/21, with exceptions for pupils already "
        "enrolled (čl. 57).",
        "Amended by 12/24 (27 December 2024, item 1415; 18. 12. 2024), 4/25 (14 April 2025, item 402; 19. 3. 2025), 7/25 (14 July 2025, item 749; "
        "27. 6. 2025) and 11/25 (17 November 2025, item 1188; 31. 10. 2025), all in force on the day they were adopted, all applied. "
        "čl. 52 st. (7) and čl. 57 were each replaced twice.",
        "4/25 and 7/25 are Serbian, in Cyrillic: the item and the paragraphs they write stand in Cyrillic (čl. 39 item л), čl. 47 st. (3), "
        "čl. 52 st. (7), čl. 57). The items after л) in čl. 39 are relettered m) to s) as 4/25 čl. 1 orders, in the Latin letters of the base.",
        "11/25 čl. 1 replaces 'stav (3)' of čl. 31 but numbers the new text '(7)'. čl. 31 has three paragraphs; the new text is given as st. (3).",
        CHECK.format(found="12/24, 4/25, 7/25 and 11/25 are the only ones."),
        FORMS.format(forms="SŠ, 8/24, 12/24, 4/25, 7/25 and 11/25"),
        "The heading of čl. 40 is printed '40.', without the word 'Član'.",
        PRINTED + "'(12 Za rokove' without the closing bracket (čl. 11 st. 12); 'разредну' (čl. 52 st. (7))."],
}
