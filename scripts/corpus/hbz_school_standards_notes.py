"""Notes for the meta.json files that hbz_school_standards.py writes (MH-3194)."""

CHECK = ("Amendment check (2027-01-01, MH-3194): the text layers of the free issues of the gazette archive (vladahbz.com, 'Narodne "
         "novine') from 2002 to 2025 were searched for acts that name this one; {found} Not searched: 7/02, 15/03, 5/05, 2/06, 3/10 and "
         "8/10 (scans with no text layer), 7/09 (the archive's file holds 8/09), 10/21 and 11/21 (not on the archive's page), pages printed as "
         "images inside other issues (their contents lists were read) and the issues of 2026 (subscription).")
POSITION = "The act numbers no paragraph: paragraphs are counted by position, and a list or a table stays in the paragraph that opens it."
TABLES = (" A table is given row by row, cells divided by ' | '; each titled table opens a paragraph, its title as the first line.")

NOTES = {
    "odluka-o-pedagoskim-standardima-osnovnog-skolstva": [
        "Narodne novine Hercegbosanske županije 9/02 (22 October 2002, item 117, pp. 267 to 273), adopted by the Government on 30. 8. "
        "2002, Broj 01-02-98/02, under the primary school law 4/98; in force on the eighth day after publication and applied from the "
        "school year 2003/2004 (čl. 34). The later primary school law (12/04 čl. 8) also leaves the standard to a Government decision.",
        CHECK.format(found="none amends or repeals it."),
        "The gazette prints no 'Članak 13.': čl. 14 follows čl. 12. Nothing was left out here.",
        POSITION + " Text set in under an item (čl. 8, the second caretaker) stays with the item. 'm2' is printed with a raised 2.",
        "Printed as in the gazette (not corrected), among others: 'praračunu', 'Privatnaj', 'djetatnosti' (čl. 1), 'školsto' (čl. 2), "
        "'njmanje' (čl. 3), 'siručnih' (čl. 7), 'suglasnoat' (čl. 8), 'oduhvaća' (čl. 11), 'zemijišta' (čl. 12), 'sredsiva' (čl. 14), "
        "'Sredstua' (title 5.1.1), 'organira' (čl. 21), 'četvtog' (čl. 28), 'Ministarslvo' (čl. 33). The first item of the list in "
        "čl. 11 has no dash, and a dash in čl. 19 opens '2 razreda razredne nastave 5%', which seems to continue the item before it.",
        "To be read with care: class sizes (čl. 4) are regulated again by the rulebook 5/21 (14 to 28 pupils), which does not mention "
        "this decision; the eight-year school of čl. 3 and 30 is older than the nine-year school of the law in force."],
    "pravilnik-o-normi-neposrednog-odgojno-obrazovnog-rada-u-osnovnoj-skoli": [
        "Narodne novine Hercegbosanske županije 7/06 (2 August 2006, item 173, pp. 202 to 208), issued by the minister on 12. 7. 2006, "
        "Broj 06-01-02-721/06, under the primary school law 12/04 čl. 70; in force on the day of adoption (čl. 17). Amended by 1/24 "
        "(23 January 2024, item 83, pp. 76 and 77; 22. 11. 2023, Broj 06-01-34-2561/23; in force on the day of adoption), which "
        "replaces čl. 4. No official consolidated text: 1/24 is applied here.",
        "1/24 names the rulebook it amends as published in '12/04', the number of the school law. There is no such rulebook in 12/04; the "
        "title fits 7/06 and the older 12/03. It is applied to 7/06, the later one. čl. 5 and 7 still refer to the norms of čl. 4.",
        "The rulebook of the same title in 12/03 is a separate act (pravilnik-o-normi-neposrednog-odgojno-obrazovnog-rada-u-osnovnoj-"
        "skoli-12-03): čl. 16 repeals only 13/99, which 12/03 had already repealed, and does not mention 12/03.",
        CHECK.format(found="the only one is 1/24."),
        "Paragraphs are counted by position except in čl. 4, where 1/24 numbers them; a list stays in the paragraph that opens it." + TABLES,
        "Printed as in the gazette (not corrected), among others: divisions in the order '1.', 'II.', 'IV.', 'V.', 'VI.', 'III.'; two tables "
        "numbered '3.' in čl. 11; 'namjenjena', 'ekološe' (čl. 2), 'nasmetanog' (čl. 7), 'Profesionalna organizacija' (čl. 10; 'orijentacija' "
        "in the secondary rulebook), 'realizacijezaključka I odluka', 'invensticija' (čl. 12), 'ažurirana i čuvana' (čl. 13), 'predemta' "
        "(čl. 4, from 1/24).",
        "Three tables print a total of 40 hours that their rows do not give (read on the page): the pedagogue's (čl. 10) 39, the speech "
        "therapist's (čl. 11) 45, the secretary's (čl. 13) 37."],
    "pravilnik-o-normi-neposrednog-odgojno-obrazovnog-rada-u-osnovnoj-skoli-12-03": [
        "Narodne novine Hercegbosanske županije 12/03 (6 November 2003, item 122, pp. 246 to 249), issued by the minister on 12. 8. 2003, "
        "Broj 06-38-286/03, under the primary school law 4/98; in force on the eighth day after publication (čl. 18).",
        "Whether it still applies is open. The rulebook of the same title in 7/06 repeals only 13/99 (čl. 16), which this one had already "
        "repealed (čl. 19), and does not mention this one. čl. 1 to 10 return in 7/06 nearly word for word; the staffing by number of "
        "pupils (čl. 13 and 14) and the staff for pupils with difficulties (čl. 15) do not. The law it rests on, 4/98, was replaced by 12/04.",
        CHECK.format(found="none names 12/03. 1/24 amends a rulebook of this title but cites '12/04'; it is applied to 7/06."),
        POSITION + TABLES + " The dotted leaders before the hours in čl. 4, 5 and 6 are left out.",
        "Printed as in the gazette (not corrected): 'posječnu' (čl. 4), 'odgojnoobrazovnog' (čl. 12), 'ovog Pravilnik' (čl. 17)."],
    "pravilnik-o-normi-rada-nastavnika-i-drugih-djelatnika-u-srednjoskolskoj-ustanovi": [
        "Narodne novine Hercegbosanske županije 7/06 (2 August 2006, item 174, pp. 208 to 213), issued by the minister on 12. 7. 2006, "
        "Broj 06-01-02-722/06, under the secondary school law 12/04 čl. 104; in force on the day of adoption (čl. 20). It repeals nothing.",
        CHECK.format(found="none amends or repeals it; the collective agreements for secondary schools (9/17, 7/20, 9/24) "
                           "rely on it and lower the norm of staff with 30 or more years of service."),
        POSITION + TABLES,
        "Printed as in the gazette (not corrected), among others: 'završnom. ispitu', '2 sat' (čl. 8), 'preventivno ga' (čl. 12), "
        "'nastavnicima! odgaj atelj ima' (čl. 14), 'odgoj no-obrazovnoga', 'pedagogom-sihologom' (čl. 16), 'učeručkim', 'rijevozom', "
        "'o nalogu' (čl. 17); čl. 14 repeats 'programskih zadataka škole sa stanovišta/stajališta'; division 'VI.' is followed by 'III.'."],
    "pravilnik-o-broju-ucenika-u-razrednom-odjelu-u-srednjim-skolama": [
        "Narodne novine Hercegbosanske županije 5/21 (26 July 2021, item 209, pp. 322 and 323), issued by the minister on 9. 6. 2021, Broj "
        "06-01-34-3-1315/21, under the secondary school law 12/04 čl. 39 st. 2 and 3; in force on the day of adoption (čl. 13). It repeals the "
        "rulebook of the same title in 7/06 (čl. 12), which is not in the corpus.",
        "The issue is 5/21: the title page prints 'BROJ 5' and '26. srpanj 2021.'. Its running headers say 'Broj 4', and the site keeps the "
        "file in a folder of May 2022, so it is also found as '4/21' or '5/22'.",
        CHECK.format(found="none amends or repeals it."),
        "The table of čl. 4 is an inserted object. Under it the file also carries text of the draft which the page does not show; it is "
        "left out.",
        "Printed as in the gazette: 'odijelu' and '7/06.),.' (čl. 12), '1 učenika u odjelu' (čl. 4). čl. 4 allows up to three pupils with "
        "difficulties in a class, but the table gives a maximum only for one and for two."],
    "pravilnik-o-broju-ucenika-u-razrednom-odjelu-u-osnovnoj-skoli": [
        "Narodne novine Hercegbosanske županije 5/21 (26 July 2021, item 210, pp. 323 and 324), issued by the minister on 9. 6. 2021, Broj "
        "06-01-34-2-1314/21, under the primary school law 12/04 čl. 17 st. 2; in force on the day of adoption (čl. 10). It repeals the "
        "rulebook of the same title in 7/06 (čl. 9), which is not in the corpus.",
        "The issue is 5/21: the title page prints 'BROJ 5' and '26. srpanj 2021.'. Its running headers say 'Broj 4', and the site keeps the "
        "file in a folder of May 2022, so it is also found as '4/21' or '5/22'.",
        CHECK.format(found="none amends or repeals it."),
        "The table of čl. 6 is an inserted object. Under it the file also carries text of the draft which the page does not show; it is "
        "left out.",
        "Printed as in the gazette: 'petero razrednim', 'učenikaod' (čl. 4), '14učenika' (čl. 5)."],
}
