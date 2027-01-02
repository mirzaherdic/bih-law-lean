"""Notes for meta.json of the acts of usk_health_insurance.py (MH-3402)."""


def source(*files: str) -> str:
    return ("Source: the whole issue of Službeni glasnik Unsko-sanskog kantona (Izdanje na bosanskom jeziku) in the gazette "
            "archive www.sluzbeniglasnikusk.com, which downloads without a login through "
            "'do.php?form=download&id=N' and redirects to the file (read 2027-01-02): " + "; ".join(files) + ".")


CHECK = ("Amendment check (2027-01-02, MH-3402): the contents pages of the archive's issues up to 28/26 (id 738) and the text of 29/26 (id 739, 23 December 2026) were searched "
         "for the act's title and for changes and corrections to it: {}. The whole texts of the other issues were not searched, so an act that "
         "changes it under another title could be missed.")
NONE = CHECK.format("none")
COMMISSION = ("The consolidated text was established on 16. 5. 2022 by the Assembly's Komisija za Ustavna, "
              "zakonodavno-pravna i pitanja evropskih integracija (30th session, under čl. 156 of the Assembly's rules of "
              "procedure), item {} of Službeni glasnik USK 17/22 (2 June 2022)")
BOARD = "the management board (Upravni odbor) of the Zavod zdravstvenog osiguranja Unsko-sanskog kantona"
POSITION = "The act numbers no paragraph and cites them by position ('stava 1. ovog člana'), so each line that is not a list item is a paragraph."

NOTES = {
    "odluka-o-neposrednom-ucescu-osiguranih-lica-u-troskovima-koristenja-zdravstvene-zastite": [
        COMMISSION.format("760") + "; it takes in the decision 17/05 and its changes up to 4/22, which its čl. 20 lists. "
        "Consolidated here by hand with the two later changes, both of čl. 4 st. (2): 2/24 (17 January 2024, item 10; "
        "adopted by the Assembly on 26. 12. 2023; in force on the day after publication), which has the premium paid in full "
        "by the last day of April, and 26/24 (18 September 2024, item 1247; adopted and in force on 9. 9. 2024), which puts "
        "October for April.",
        "The premium itself is set each year by a decision of the Assembly under čl. 3; for 2025 it is 5,00 KM (2/25, item 7, "
        "not ingested). That decision does not change this act.",
        "Printed as in the gazette: 'učestvuju', item 92 of čl. 6 without its full stop, 'labaratorijske', 'citoskopija', "
        "'inicizije', 'od 81 do120 km'. Čl. 10a is headed '10a.' without the word 'Član', which was added. Čl. 17 (premium "
        "for 2006) and čl. 18 are rules of the first decision of 2005 that the consolidated text keeps. Čl. 9 st. (1) has "
        "lettered items only, though čl. 10 g) cites 'člana 9. tačka 4. Zakona o dopunskim pravima branilaca', another act.",
        source("17/22: id 581, 6298ab5392cb0_17.pdf", "2/24: id 640, 65a845f17994e_02.pdf", "26/24: id 664, 66eaba347ada9_26.pdf"),
        CHECK.format("2/24 and 26/24 alone"),
    ],
    "odluka-o-obimu-prava-na-koristenje-ortopedskih-i-drugih-pomagala": [
        COMMISSION.format("761") + ". It takes in the decision 8/10 and its changes 19/11 and 11/21 (čl. 15). Official "
        "consolidated text, the current version; no later change.",
        "The decision the device list rests on: the list itself is a decision of the Government (čl. 3 st. (2)), ingested as "
        "odluka-o-jedinstvenoj-listi-ortopedskih-pomagala. The first text, 8/10, cannot be read: its file answers 404 in the "
        "archive. Čl. 14 of the consolidated text has the decision in force on the day after publication ('narednog dana'), "
        "while the change 11/21 (čl. 10) came into force on the eighth day; kept as printed.",
        "Printed as in the gazette: 'enoproteza' (čl. 2), 'pomagala sa Liste sa potrebama' (čl. 3 st. (4)), 'illi' (čl. 8).",
        source("17/22: id 581, 6298ab5392cb0_17.pdf"),
        NONE,
    ],
    "odluka-o-jedinstvenoj-listi-ortopedskih-pomagala": [
        "Consolidated by hand: Službeni glasnik USK 22/21 (27 July 2021, item 752; adopted by the Government on 13. 7. 2021; "
        "in force on the day after publication) with 16/26 (19 June 2026, item 737; adopted by the Government on 21. 5. 2026 "
        "and in force on that day), which replaces čl. 2, the whole list. The changes 31/21 (19 November 2021) and 22/24 (9 "
        "August 2024, with a correction, item 1002) changed the list that 16/26 replaced, so they are not applied. 16/26 "
        "čl. 2-4 are its own transitional and final rules (čl. 3: a new instruction within 15 days) and are not part of this "
        "text.",
        "The list is one paragraph of čl. 2, one row per line, the cells joined by ' | ' (an empty cell stays empty; empty "
        "cells at the end of a row are left out). An amount printed in a cell over several rows is given once, in the row "
        "the cell begins in, and holds for the rows below it that have none: 1.1.1 to 1.1.3, for example, 800,00 KM each. Two "
        "places differ: the amount of 2.3.1 to 2.3.3 (1.800,00) is printed after a page end, so it stands in the row of "
        "2.3.2; and the '150,00 150,00' in the row of 4.4.1 are the amounts of 4.4.1 and 4.4.2. The column head has the "
        "amounts without VAT ('bez PDV-a'); the list of 2021 had them with VAT.",
        "Row numbers are kept as printed, though they are not one series: after 28 come 20.1 to 20.5, 21 and 22, and 22, 23, "
        "24.2, 24.3, 25, 30 and 33 to 36 stand twice. The code (Šifra pomagala) tells the rows apart. Also as printed: "
        "'ppreko', 'kohelarnog', 'vistrectomie', 'neurohirug'.",
        source("22/21: id 549, 610029381eb0b_22.pdf", "16/26: id 726, 6a353de0e62d9_16.pdf"),
        CHECK.format("31/21, 22/24 and 16/26. 1/26 and 5/26, which the survey of MH-3105 names, hold no change of the list (1/26 "
                     "has only budget lines for devices)"),
    ],
    "odluka-o-koristenju-zdravstvene-zastite-van-podrucja-kantona-i-u-inostranstvu": [
        "Original text, the current version: Službeni glasnik USK 27/19 (29 October 2019, item 949; adopted by " + BOARD +
        " on 26. 9. 2019); in force on adoption (čl. 30). It ended the decisions 01-37-1444/04 and 01-37-2728/14. The "
        "statement of reasons (Obrazloženje) printed after the signature is left out.",
        POSITION + " The bullets of čl. 6 and 9 are the Symbol font's private-use U+F0B7, read as '•'.",
        "Printed as in the gazette: 'Federacije Bosne i („Službene novine' (čl. 1, a word missing), 'predhohodno', 'zdravstvenim "
        "ustanova' and, in čl. 21, 'u u najbližu'. Čl. 4 and 5 speak of the hospital's Stručni tim, čl. 7 and 9 also of a "
        "Stručni konzilij.",
        source("27/19: id 487, 5db8ad61af29c_27.pdf"),
        NONE,
    ],
    "odluka-o-naknadi-troskova-prijevoza-osiguranim-licima": [
        "Original text, the current version: Službeni glasnik USK 27/19 (29 October 2019, item 950; adopted by " + BOARD +
        " on 26. 9. 2019); in force on adoption, applied from 1. 10. 2019 (čl. 13). Its čl. 12 ended the earlier decisions "
        "on travel costs of 2013 and 2014 (among them those in 15/13, 19/13 and 4/14), so it alone applies.",
        POSITION + " The forms PN, Mišljenje and SP-1, which čl. 5, 9 and 11 call parts of the decision, are not printed in the "
        "issue: the statement of reasons (Obrazloženje, left out) is followed by item 951. The table of distances and amounts "
        "(čl. 3) is set each year by the director and was not found in the gazette.",
        "Čl. 12 cites a decision 'broj: 01-37-983/19 od 19.02.2014. godine', as printed: the number and the date do not agree.",
        source("27/19: id 487, 5db8ad61af29c_27.pdf"),
        NONE,
    ],
    "pravilnik-o-povratu-sredstava-osiguranim-licima": [
        "Consolidated by hand: Službeni glasnik USK 4/15 (20 May 2015, number 01-37-2360/15; adopted by " + BOARD +
        " on 6. 4. 2015; in force on adoption, čl. 10) with 27/19 (29 October 2019, item 951; adopted on 26. 9. 2019; in force "
        "on the eighth day after publication), which deletes čl. 7 st. 1 tač. e) and replaces čl. 8.",
        POSITION,
        "The item's number ('179.') is drawn inside čl. 4 and was left out. Printed as in the gazette: 'relavantne', "
        "'rješevanju', 'predhodnog', the quotation mark not closed in '(“Službeni glasnik USK-a, broj:20/13' and the '--' "
        "before the items of čl. 4 c). Čl. 4 cites the device decision as 8/10; its consolidated text is 17/22.",
        source("4/15: id 24, sl_glasnik_2015/4-15.pdf", "27/19: id 487, 5db8ad61af29c_27.pdf"),
        CHECK.format("27/19 alone"),
    ],
    "odluka-o-postupku-i-rokovima-za-utvrdjivanje-privremene-sprijecenosti-za-rad": [
        "Consolidated by hand: Službeni glasnik USK 12/07 (20 June 2007, items 208 and 209; adopted by " + BOARD +
        " on 27. 3. 2007; in force on adoption) with 16/07 (10 September 2007, item 346; adopted on 30. 8. 2007; in force on "
        "publication). Čl. 24 applies it until the FBiH Government adopts its own rulebook on temporary incapacity for work; "
        "none is in corpus/fbih, and none was found in the survey of MH-3105.",
        POSITION + " 16/07 čl. 1 adds two paragraphs to čl. 6 and renumbers 'stavovi (2), (3) i (4)', though čl. 6 had three "
        "paragraphs, not four; after the change it has five. Čl. 20 still cites 'člana 16, 17, 18, 19. i 20.', which 16/07 did "
        "not change, and čl. 12 is deleted without renumbering. 16/07 čl. 3 puts OB-4 for OB-5 in čl. 9 and leaves 'od kojih "
        "se po jedan uručuje osiguraniku, a drugi se odlaže'; its new words at the end of the second item close without a mark.",
        "Prilog 1 is item 209, the table of the longest time limits by diagnosis, which čl. 2 calls Prilog 1: one row per "
        "paragraph, the cells joined by ' | ' (number, ICD-10 code, disease, time limit); group headings have empty first cells. "
        "Kept as printed: the number 233 twice, rows without a number (A20, A24, A25), 'do 7 dan' (335), '(N30-N39' (486), "
        "'O00-008' (511), 'Mela noma', 'Bla stomikoza', 'OREMEĆAJIMA' and names of diseases cut short ('kod bolesti'). In row "
        "505 the last letter of 'mensruacijskim' is drawn over the line of the table and was put back.",
        "Also printed so: 'Izabrani doktor medi obavezan je' (čl. 9), 'transplatacije' (čl. 8). The instruction on the forms "
        "OB-1 to OB-5 (12/07 item 210, changed by 16/07 item 347) holds only forms and is not ingested.",
        source("12/07: id 210, sl_glasnik_2007/12_2007.pdf", "16/07: id 214, sl_glasnik_2007/16_2007.pdf"),
        CHECK.format("16/07 alone"),
    ],
    "pravilnik-o-naknadi-place-za-vrijeme-privremene-sprijecenosti-za-rad": [
        "Original text, the current version: Službeni glasnik USK 2/10 (25 February 2010, item 13; adopted by " + BOARD +
        " on 28. 1. 2010); in force on publication (čl. 19). Its čl. 18 ended the temporary decision 6/09, which had "
        "ended the decision 15/06 with its change 15/07; those earlier acts are not ingested. The highest amount is set by "
        "a decision of its own, odluka-o-najvisem-iznosu-naknade-place (29/12).",
        POSITION,
        "Printed as in the gazette: 'spriječnosti', 'posljedenjeg', 'nakandu', 'osiguranicama' for 'osiguranicima' (čl. 6), "
        "'članom 6. stav 1. tačke 10. Zakona o doprinosima' (čl. 5).",
        source("2/10: id 139, sl_glasnik_2010/sl_br_2_2010.pdf"),
        NONE,
    ],
    "odluka-o-najvisem-iznosu-naknade-place": [
        "Original text, the current version: Službeni glasnik USK 29/12 (5 December 2012, item 969; adopted by " + BOARD +
        " on 30. 11. 2012, under čl. 47 st. 3 and čl. 57 st. 3 of the FBiH health insurance law); in force on adoption (point III).",
        "The act has points I to III, no articles; they are given as čl. I, čl. II and čl. III. The title has 'plate', the text "
        "'plaće', as printed.",
        source("29/12: id 111, sl_glasnik_2012/sl_gl_br_29.pdf"),
        NONE,
    ],
    "pravilnik-o-kriterijima-za-banjsko-lijecenje-i-medicinsku-rehabilitaciju": [
        "Original text, the current version: Službeni glasnik USK 3/20 (6 February 2020, item 96; adopted by " + BOARD +
        " on 30. 10. 2019); in force on adoption (čl. 22).",
        POSITION,
        "Printed as in the gazette: 'primjenju je se' (čl. 22), 'rehabiltiaciju' (čl. 10), 'cerabralnom', 'nalazu operater' "
        "(čl. 9), 'starija od tri mjeseci' (čl. 9).",
        source("3/20: id 496, 5e3cad47bb1d9_03.pdf"),
        NONE,
    ],
    "pravilnik-o-slobodnom-izboru-doktora-primarne-zdravstvene-zastite": [
        "Consolidated by hand: Službeni glasnik USK 17/16 (item 907; the cantonal minister of health; in force on the day after "
        "publication) with 34/18 (17 December 2018, item 980; in force on the day after publication), which adds čl. 11 "
        "st. (6). It ended the rulebook 4/09 (čl. 14).",
        "The issue's masthead has 1 November 2016, but the rulebook is signed on 2. 11. 2016; the day of publication is the "
        "masthead's. The form 'Izjava o izboru/promjeni izabranog doktora', which čl. 7 st. (2) calls a part of the rulebook, "
        "is not printed with it.",
        "Printed as in the gazette: '(2) slučaju potrebe' for 'U slučaju potrebe' (čl. 2), 'podrazumjeva', 'navednih', "
        "'registriranih' beside 'registrovane' (34/18).",
        source("17/16: id 375, 58734c3e25a10_17.pdf", "34/18: id 457, 5c1833483067a_34.pdf"),
        CHECK.format("34/18 alone"),
    ],
    "pravilnik-o-registru-verificiranih-apoteka": [
        "Original text, the current version: Službeni glasnik USK 31/24 (31 October 2024, item 1529; the cantonal minister of "
        "health, under čl. 23 st. 1 and 2 of the FBiH Zakon o apotekarskoj djelatnosti, signed on 11. 10. 2024); in force on the "
        "eighth day after publication (čl. 6).",
        POSITION + " Prilog 1 is the form printed after the signature: its fields, one per line.",
        source("31/24: id 673, 672499a41390d_31.pdf"),
        NONE,
    ],
    "odluka-o-organizaciji-i-radu-mrtvozornicke-sluzbe": [
        "Original text, the current version: Službeni glasnik USK 25/26 (9 October 2026, item 1319; the Ministry of Health, "
        "under čl. 205 of the FBiH Zakon o zdravstvenoj zaštiti); in force on adoption, 22. 9. 2026 (čl. 13). Its čl. 12 ended "
        "the decision 10/23 with its changes up to 23/26, which are not ingested.",
        "Čl. 3 appoints doctors by name, as the gazette publishes them for this public office.",
        "Printed as in the gazette: 'Obrascu l. Pravilnika' (a letter for the figure 1, čl. 11), 'Arnautović dL Hamad' for 'dr.' "
        "(čl. 3), and the same title over čl. 6 and čl. 7. The heading of čl. 1, printed 'Član l.', is given as čl. 1.",
        source("25/26: id 735, 6ac93dc543a9c_25.pdf"),
        NONE,
    ],
}
