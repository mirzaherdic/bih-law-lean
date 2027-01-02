"""Notes for the meta.json files that hbz_school_standards.py writes (MH-3194)."""

CHECK = ("Amendment check (2027-01-01, MH-3194): the text layers of the free issues of the gazette archive (vladahbz.com, 'Narodne "
         "novine') from 2002 to 2025 were searched for acts that name this one; {found} Not searched: 7/02, 15/03, 5/05, 2/06, 3/10 and "
         "8/10 (scans with no text layer), 7/09 (the archive's file holds 8/09), 10/21 and 11/21 (not on the archive's page), pages printed as "
         "images inside other issues (their contents lists were read) and the issues of 2026 (subscription).")
POSITION = "The act numbers no paragraph: paragraphs are counted by position, and a list or a table stays in the paragraph that opens it."
TABLES = (" A table is given row by row, cells divided by ' | '; each titled table opens a paragraph, its title as the first line.")
STAFF_LISTS = (" Points ('1.') and dashes are joined to their paragraph by line breaks; the amending acts count the dashes as 'alineja'.")
STAFF_CHECK = ("Amendment check (2027-01-02, MH-3510): the text of the 140 files of the gazette archive (vladahbz.com) for 1/12 to 10/25 was searched "
               "for the rulebook's title and its number 1/12; no amendment beyond those applied and no repeal was found. Not searched: 10/21 and "
               "11/21 (not on the archive's page), the announcement supplements, pages printed as images inside other issues (their contents "
               "lists have text and were searched) and the issues of 2026 (subscription).")
CARE_CHECK = ("Amendment check (2027-01-02, MH-3511): the text layers of all 72 files of the gazette archive (vladahbz.com) posted for 5/22 to 10/25, the "
              "announcement supplements included, were searched for 'radno vrijeme' of primary schools and 'produženi boravak': {found} Not searched: the "
              "issues of 2026 (for subscribers) and of 2025 after 10/25, which the archive does not list.")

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
    "pravilnik-o-strucnoj-i-pedagoskoj-spremi-ucitelja-i-strucnih-suradnika-u-osnovnom-skolstvu": [
        "Narodne novine Hercegbosanske županije 1/12 (7 March 2012, item 2, pp. 18 to 24), issued by the minister on 27. 2. 2012, Broj "
        "06-01-02-227/12, under the primary school law 12/04, 12/08 čl. 66; in force on the eighth day after publication (čl. 12). It repeals "
        "the rulebook of the same title in 7/05 (čl. 11), which is not in the corpus.",
        "Not an official consolidated text. Applied: 3/12 (14 June 2012, item 23, pp. 170 and 171; in force on the eighth day after "
        "publication), 1/14 (13 January 2014, item 26, pp. 131 to 135; adopted 29. 11. 2013), 6/19 (2 September 2019, item 151, pp. 454 and "
        "455; adopted 21. 6. 2019) and 2/20 (15 April 2020, item 34, p. 132; adopted 31. 1. 2020). The last three are in force from the day of "
        "their adoption, before their publication. 1/14 rewrote čl. 4, so the čl. 4 of 3/12 is no longer in the text.",
        STAFF_CHECK,
        "1/14 čl. 6 gives čl. 3 a new text without an opening sentence: it begins with point 1. The sentence of 1/12 ('Učitelji i stručni "
        "suradnici u posebnim odjelima … moraju imati sljedeću vrstu stručne spreme:') fell away with the old text.",
        "1/14 čl. 2 deletes the fourth and fifth indent of point 11 (Kemija), the master and the engineer of food and textile technology; 2/20 "
        "brings the engineer back as the sixth indent, as an exception under earlier rules.",
        POSITION + STAFF_LISTS,
        "Čl. 7 st. 3 cites 'točkom 18. članka 2.' for teachers of religion, who are in point 19; point 18 is computing.",
        "Printed as in the gazette (not corrected), among others: 'hrvatskosrpskog!srpskohrvatskog' (čl. 2 point 3), 'pedagoškopsihološkom', "
        "items printed in one line without a dash between them (čl. 2 points 14 and 15), in čl. 3 'ologofreniolog', 'surdoaudilog', "
        "'surdioaudiolog', in čl. 4 'prof,' for 'prof.', 'daje završio' for 'da je završio', 'harmnikaš', '- Tambure:' where point 19 should "
        "stand, in čl. 6 'Karaktemi', 'ogruljaš'. A space inside one word was closed: 'knj iževnosti' (čl. 2)."],
    "pravilnik-o-strucnoj-spremi-i-pedagosko-psiholoskom-obrazovanju-nastavnika-u-srednjem-skolstvu": [
        "Narodne novine Hercegbosanske županije 1/12 (7 March 2012, item 3, pp. 24 to 42), issued by the minister on 27. 2. 2012, Broj "
        "06-01-02-228/12; its preamble names čl. 38 st. 1 of the secondary school law 12/04, 12/08. In force on the eighth day after publication "
        "(čl. 19). It repeals the rulebook of the same title in 14/99 (čl. 18), which is not in the corpus.",
        "Not an official consolidated text. Applied: 1/14 (13 January 2014, item 25, pp. 130 and 131; adopted 29. 11. 2013), 6/19 (2 September "
        "2019, item 150, p. 454; adopted 21. 6. 2019) and 5/20 (10 August 2020, item 5, p. 350; adopted 17. 6. 2020), each in force from the day "
        "of its adoption, before its publication.",
        STAFF_CHECK,
        "5/20 čl. 1 adds a degree to čl. 3 without saying where: 'u članku 3. kojim je propisano da izvođenje nastave … dodaje se i sljedeća "
        "stručna sprema'. It is placed before point 1, as it is named for the whole field and for no subject. 5/20 cites the primary school law "
        "as its basis and the rulebook without 6/19.",
        POSITION + STAFF_LISTS,
        "Čl. 2 st. 2 cites 'stavka 1. i 2. ovoga članka' though only one paragraph stands before it: the two rules on earlier and on Bologna "
        "degrees are one sentence here. Čl. 5 numbers its subjects 1 to 27 and goes on with 26 to 36, so points 26 and 27 occur twice.",
        "Printed as in the gazette (not corrected), among others: 'članka I.' (čl. 2), 'planom 1 programom' (čl. 3, 10), 'odgovarajućeg mjera' "
        "(čl. 4), 'kibemetika', 'specijalisa' (čl. 6), 'primaIje', 'ginekološkoopstretičkog', 'Fizikaina', 'Instrumentaine' (čl. 7), "
        "'modul ima' (čl. 8, 10), 'Konstrukcijajakne', 'informatikate' (čl. 9), 'zahtjeva' (čl. 14), and items printed in one line without a dash "
        "between them. A space inside one word was closed: 'diplom irani' (čl. 3), 'automatizacij a' (čl. 4), 'j ezika' (1/14)."],
    "kriteriji-za-radno-vrijeme-u-osnovnoj-skoli": [
        "Narodne novine Hercegbosanske županije 9/22 (8 September 2022, item 370, pp. 854 and 855), issued by the Ministry of education on 29. 6. "
        "2022, Broj 06-01-34-3153/21, under čl. 33 of the primary school law 12/04, 12/08; in force on the day of adoption (čl. 9), before its "
        "publication.",
        "Not an official consolidated text. Applied: 10/24 (27 December 2024, item 588, pp. 1305 and 1306; Broj 06-01-34-3153/24 of 22. 10. 2024; in "
        "force on the day of adoption, čl. 4), which replaces čl. 3, čl. 5 st. 2 and čl. 6. Compared with the scan of these pages that the Ministry posts.",
        CARE_CHECK.format(found="only 10/24 amends the criteria. '3/25', which an earlier source table gave as a second amendment, has nothing on them: "
                                "no such amendment was found in any issue of 2025 to 10/25."),
        "10/24 čl. 1 gives čl. 3 without a paragraph number (9/22 printed a lone '(2)') and drops the pupils who had priority; čl. 2 gives the new čl. 5 st. 2 "
        "without its number: '(2)' is kept from 9/22, as the amending act names the paragraph.",
        "Despite the title, the criteria say nothing on working time beyond čl. 2, which refers back to čl. 33 of the law; the rest is on extended stay "
        "(produženi boravak). The programme čl. 4 and 8 refer to is printed after them: canton-10/program-rada-produzenog-boravka-u-osnovnoj-skoli.",
        "Printed as in the gazette (not corrected), among others: 'bez obzir' (čl. 1), 'uređenje' for 'uređena', 'Programa iz stavka' (čl. 4), in čl. 6 st. 4 "
        "'u odnosnu', 'Zakona 0 osnovnom školstvu' (a zero) and the law's gazette without numbers, čl. 7 with its dashes lost but one."],
    "program-rada-produzenog-boravka-u-osnovnoj-skoli": [
        "Narodne novine Hercegbosanske županije 9/22 (8 September 2022, pp. 855 to 860, after the criteria, item 370; the contents list does not name it), "
        "issued by the Ministry of education on 29. 6. 2022, Broj 06-01-34-3153/21 (the number of the criteria), under čl. 25, 51 and 54 of the "
        "administration law 4/98; in force on the day of adoption (XIII). It is the programme of čl. 4 of the criteria for working time.",
        CARE_CHECK.format(found="nothing amends the programme; 10/24 amends only the criteria."),
        "The act has chapters I to XIII and no articles: each is an entry (čl. I …), the introduction is 'Uvod'. " + POSITION + " In chapters III, IV and "
        "VIII each titled list opens a paragraph. The table of activities in VIII is given row by row, cells divided by ' | '.",
        "Left out: the three footnotes, which name the Croatian text the programme draws on (azoo.hr, 'Rad u produženom boravku').",
        "X has the extended stay take place directly after regular classes and no later than 17:00, while čl. 3 of the criteria and the introduction let it "
        "take place before or after them.",
        "Printed as in the gazette (not corrected), among others: two points 5 in II, no point 4 in the list of V, 'specifirano', 'rekretivno' (III), 'crtani "
        "fdmovi', 'pogodi staje ovo' (IV), 'evalucija' (VII), 'vremene' (X), 'vježbenici staž' (XII). Spaces lost or added inside words were mended: "
        "'produženogboravka', 'slobodnihaktivnosti', 'kulturno-umj etnički'."],
    "naputak-o-obvezi-provodjenja-postupaka-zaposljavanja-u-osnovnim-i-srednjim-skolama": [
        "Instruction of the minister of education of 2. 12. 2026, Broj 06-01-30-2725/26, under čl. 10, 13, 15 and 24 of the FBiH law on the organisation of "
        "administrative bodies 35/05, čl. 94 of the primary and čl. 111 of the secondary school law and čl. 4 and 14 of the education inspection law "
        "9/14, 10/26; in force on the day of adoption and published on the Ministry's website (V), not in the gazette.",
        "It answers the Assembly's Conclusion 01-02-63/26 of 30. 11. 2026 (canton-10/zakljucak-skupstine-o-suglasnosti-za-popunu-radnih-mjesta), which orders "
        "public bodies to annul running competitions and to ask the Assembly's consent for every post; the instruction forbids schools to do so.",
        "The act has points I to V: each is an entry (čl. I …). The explanation printed after them is the entry 'Obrazloženje'; it is not normative. " + POSITION,
        "It cites the secondary school law by its numbers of 12/04; since 12/08 čl. 16 to 119 are 15 to 118, so its čl. 62, 63, 66 and 67 are čl. 61, 62, "
        "65 and 66 of the text in corpus/ (dissolving the board; competition on the head's proposal; the head's duties; dismissing the head).",
        "Amendment check (2027-01-02, MH-3511): the Ministry's page of regulations and the Assembly's news to 30. 12. 2026 name no later act on it. The general "
        "decree on hiring in the public sector (MH-974) does not apply to schools (its čl. 1 st. 2).",
        "Printed as published: 'kako je je predmetni' and 'članku 7. I 8.' (Obrazloženje)."],
    "zakljucak-skupstine-o-suglasnosti-za-popunu-radnih-mjesta": [
        "Conclusion of the canton's Assembly, Broj 01-02-63/26, adopted at its first extraordinary session on 30. 11. 2026 under čl. 98 and 101 of its rules of "
        "procedure; in force on the day of adoption (V). The act is titled only 'Zaključak': the title here is ours. Ingested with the instruction of the "
        "minister of education that answers it (MH-3511).",
        "I and IV apply until the new Government is confirmed, II and III name no end. It was to be published in the gazette; the issue was not found (the "
        "issues of 2026 are for subscribers), so the scan was not compared with a gazette text.",
        "On 30. 12. 2026 the Assembly adopted a decision on this Conclusion. Only its draft was found (last page of 'Odluka-o-davanju-suglasnosti.pdf', agenda of "
        "the second session, skupstinahbz.com): consents for posts in four bodies, none a school, and the legislative committee to interpret the "
        "Conclusion. The draft does not repeal or change it.",
        "The act has points I to V: each is an entry (čl. I …). " + POSITION + " III and IV cite point I as 'točka 1.'."],
}
