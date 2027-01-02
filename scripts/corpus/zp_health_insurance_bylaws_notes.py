"""Notes written into the meta.json of the acts built by zp_health_insurance_bylaws.py (MH-3397)."""
from zp_health_insurance_bylaws_acts import ACTS

_SOURCE = (
    "Source: whole issues of Narodne novine Županije Posavske in the Government's Proton Drive share, read 2027-01-02 (names and SHA-256 in "
    "source_files). The issues of 2005 and 2007 are Word files, the later ones PDFs with a text layer. Word text and text layer only, no page images "
    "compared. The health insurance institute's site lists the same acts and changes; its copies were not compared."
)
_CHECK = (
    "Amendment check (2027-01-02): the text of every issue in the share from 2000 to 15/26, the last in it, was searched for the act's title, for the "
    "enacting clauses of the institute and for amendments and repeals. Nothing beyond the issues named here. Judgments published only in Službene "
    "novine FBiH were not searched."
)
_EDITS = "Applied by scripts/corpus/amendments/canton-posavski-<slug>.json; no consolidated text holds them."
_SPLIT = "Lines that start without an indent after a short last line are entered as paragraphs of their own"

OWN = {
    "odluka-o-sudjelovanju-osiguranih-osoba-u-troskovima-zdravstvene-zastite-na-prostoru-zupanije-posavske": [
        "3/19 of 3. 6. 2019 (pp. 98-100; Broj: 01-02-67/19, the Assembly, 22. 5. 2019), in force on the eighth day after publication. Čl. 19 ends the "
        "decision of 6/06. Changed by 14/20 of 9. 12. 2020 (p. 1006), 17/23 of 16. 11. 2023 (pp. 952-955) and 10/26 of 4. 9. 2026 (p. 628), each in "
        "force on the eighth day after publication. " + _EDITS,
        "'Cjenik' is the price list printed after the signature (PDF pp. 33-79), by čl. 4 st. 3 part of the decision: one paragraph per row, cells "
        "joined by ' | ', amounts in KM, a row of two cells is a group title. Names of several lines were put together by their position beside the "
        "code; the words of every page were compared with its rows.",
        "Price list as printed: words broken by a space ('SANITARN OG'), 215061 before 215060; the names of 216151 to 216158 run into each other (the "
        "titles of the next groups stand in the rows before them); row 209225 prints no points, entered as '–'.",
        "14/20 čl. 3 changes only the participation; its slightly different names ('PODPOMOGNUTE', 'BIOPOLARNA') are not taken over. Rows added by 17/23 "
        "čl. 4 stand in the order of their codes, which the act does not say.",
        "Čl. 12: 10/26 adds 'točka 7.' but prints its text without the number; the number is entered here (čl. 5 st. 4 cites it as točka 7).",
        _SPLIT + " (čl. 5 st. 2, čl. 14 st. 3 and 4, čl. 18 st. 2): 14/20 adds to čl. 5 a 'stavak 3.', and čl. 18 cites its third as 'stava 3.'.",
        "Čl. 10 item 1: the sentence 'Doktor medicine …' with a) to c) stands inside the item. As printed: 'inzulo ovisnog' (čl. 11), 'iz stavke 1.' "
        "(čl. 15), 'ureduju' (čl. 17).",
    ],
    "odluka-o-sudjelovanju-osiguranih-osoba-u-troskovima-zdravstvene-zastite-izvan-zupanije-posavske-i-inozemstvu": [
        "8/20 of 13. 7. 2020 (p. 532; Broj: 2.2.-05-786-5/20), as published. Made by the board of the canton's health insurance institute, in force on "
        "adoption, 17. 6. 2020. Čl. 5 ends the decision of 6/13.",
        _SPLIT + " (čl. 2 st. 2). As printed: 'članka 9. Odluka' (čl. 1), 'za odobravanje liječenje' (čl. 1, 2), 'zdravstvne' (čl. 2).",
    ],
    "odluka-o-refundaciji-troskova-lijecenja-izvan-zupanije-posavske-i-inozemstvu": [
        "13/21 of 17. 9. 2021 (p. 806; Broj: 2.2.-05-1117-4/21), as published; printed again in 14/21 of 5. 10. 2021 (p. 898). Made by the board of the "
        "canton's health insurance institute, in force on adoption, 9. 9. 2021. Čl. 6 ends a decision of 5. 3. 2008.",
        _SPLIT + " (čl. 4 st. 2). As printed: 'iz članak 2.' (čl. 3, 4).",
    ],
    "pravilnik-o-nacinu-i-uvjetima-upucivanja-osiguranih-osoba-na-lijecenje-izvan-zupanije-posavske": [
        "17/25 of 20. 12. 2025 (pp. 1194-1195; Broj: 2.2.-05-1827-11/25), as published. Made by the board of the canton's health insurance institute, in "
        "force on adoption, 17. 12. 2025, applied from 1. 1. 2026. Čl. 13 ends the decision of 2/06.",
        "Prilog 1 and 2, the forms of the two commissions' decisions (pp. 1196-1197), are not in the folder.",
        _SPLIT + " (čl. 7 st. 2, čl. 9 st. 2 and 3). As printed: čl. 6 cites the request 'iz članka 4.', which stands in čl. 5; 'je sastavi dio' (čl. 8), "
        "'predsjednika povjerenstava' (čl. 9).",
    ],
    "odluka-o-nadoknadi-place-za-vrijeme-privremene-sprijecenosti-za-rad": [
        "7/05 of 28. 11. 2005 (Broj: 246/05). Made by the board of the canton's health insurance institute, in force on adoption, 14. 11. 2005, applied "
        "from 1. 1. 2006. Changed by 6/13 of 8. 7. 2013 (in force on adoption, 30. 4. 2013), 14/19 of 19. 12. 2019 (6. 12. 2019) and 15/24 of "
        "28. 11. 2024 (19. 11. 2024). " + _EDITS,
        "The time limit of čl. 6 st. 3 was 15 days; 14/19 made it 6 months for incapacity from 1. 12. 2019, 15/24 made it 15 months for incapacity from "
        "1. 11. 2024. These rules of application stand in the amending acts only.",
        "As printed: 'pod uvjetom daje', 'i daje u prethodnih' (čl. 5), 'pri lažu' (čl. 6).",
    ],
    "odluka-o-listi-ortopedskih-i-drugih-pomagala-koja-se-financiraju-iz-sredstava-zavoda-zdravstvenog-osiguranja": [
        "8/22 of 9. 6. 2022 (pp. 733-736; Broj: 2.2.-05-824-5/22). Made by the board of the canton's health insurance institute, in force on adoption, "
        "3. 6. 2022. Čl. 9 ends the decision of 6/13 with its changes of 10/14, 3/17, 8/18, 7/19, 14/19 and 10/20. Changed by 19/22 of 23. 12. 2022 "
        "(in force 15. 12. 2022), 11/24 of 2. 9. 2024 (in force 26. 8. 2024) and 7/25 of 9. 6. 2025 (in force 22. 5. 2025). " + _EDITS,
        "The list of čl. 3 stands in its paragraph, one line per row, cells joined by ' | '. 11/24 and 7/25 call its groups 'stavak 6.', 'stavak 9.'.",
        "As printed: 'Biartiukularna' (7.2), 'Povjerenstava' (čl. 7), codes 9.7, 9.8 and 9.10 without a stop. Row 16.1 (1.500,00 KM) was not changed when "
        "19/22 added čl. 7 st. 6 (750,00 KM per jaw).",
    ],
    "odluka-o-uvjetima-i-nacinu-ostvarivanja-prava-na-sufinanciranje-lijecenja-medicinskom-rehabilitacijom": [
        "14/22 of 2. 9. 2022 (p. 1208; Broj: 2.2.-05-1195-3/22). Made by the board of the canton's health insurance institute, in force on adoption, "
        "25. 8. 2022. Čl. 9 ends the decision on treatment in spas of 7/05. Changed by 7/24 of 31. 5. 2024 (in force 9. 5. 2024) and 7/25 of 9. 6. 2025 "
        "(in force 22. 5. 2025). " + _EDITS,
        _SPLIT + " (čl. 6 st. 2). As printed: 'kade' (čl. 5 st. 2).",
    ],
    "pravilnik-o-sadrzaju-i-nacinu-vodjenja-registra-verificiranih-ljekarni": [
        "14/24 of 13. 11. 2024 (p. 903; Broj: 07-02-608-2/24), as published. Made by the Minister of health and social policy, in force on adoption, "
        "25. 10. 2024. Prilog 1, the register's form, is not in the folder.",
    ],
    "pravilnik-o-nacinu-ostvarivanja-prava-osiguranih-osoba-na-slobodan-izbor-doktora-medicine-i-stomatologije": [
        "5/07 of 6. 9. 2007 (Broj: 07-37-347/07, the Minister, 30. 8. 2007), as published. In force on the day after publication. No act that ends or "
        "changes it was found. The form 'Izjava' (čl. 5 st. 6) is not in the folder.",
        "As printed: 'nepokretne ('sobe' (čl. 4), 'ZA VRŠNE ODREDBE', no verb in 'ako joj zdravstvenu zaštitu doktor koji' (čl. 12); čl. 8 st. 2 cites "
        "the dashes of st. 1 as 'točke 1., 2., …'.",
    ],
    "pravilnik-o-troskovima-prijevoza-sanitetskim-vozilom": [
        "19/23 of 14. 12. 2023 (pp. 1022-1023; Broj: 07-33-583/23), as published. Made by the Minister of health and social policy, in force on adoption, "
        "8. 12. 2023: the 'poseban akt' which čl. 8 of the decision on co-payment (3/19, as changed by 17/23) announces. The order form printed after it "
        "is not in the folder.",
    ],
}

NOTES = {slug: [_SOURCE, *OWN[slug], _CHECK] for slug in ACTS}
