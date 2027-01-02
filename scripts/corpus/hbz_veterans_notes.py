"""The meta.json notes of scripts/corpus/hbz_veterans.py (MH-3303), read on the gazette's pages and the Uprava's scans."""

CHECK = (
    "Amendment check (MH-3303, 2027-01-02): the text layers of the free issues of 2002 to 10/25 in the Government's gazette archive and "
    "the page of the Uprava za pitanja branitelja (read on the same day) were searched for acts amending, correcting or repealing this "
    "one: {found}. Issues of these years without a text layer were not searched (7/2002; 15/2003; 5/2005; 2/2006; 3 and 8/2010), nor the "
    "scanned pages inside 10/24, 1/25 and 2/25, nor the issues of 2026 (subscription). Decisions of the Constitutional Court of the "
    "Federation were not searched.")

SCAN = (
    "The text is the signed and stamped scan the Uprava posts as the act in force; {cover}the gazette issue that printed it was not "
    "found (the issues of 2026 need a subscription), so the scan was not compared with a gazette text. ")

NOTES = {
    "zakon-o-dopunskim-pravima-branitelja": [
        "Original text: Narodne novine Hercegbosanske županije 11/06 of 16. 10. 2006 (item 240, pp. 338-348; Assembly session of 29. 9. "
        "2006, 'Broj: 01-02-59.2/06' of 10. 10. 2006); in force on 1. 1. 2007 (čl. 62). It ends the application of the earlier rules on "
        "additional rights of veterans, except those the Government or the Assembly adopted (čl. 61).",
        "Later acts cite it also as 'Zakon o dopunskim pravima branitelja i članova njihovih obitelji' and once as '14/06' (4/18).",
        "Cross-references that do not fit, printed so: čl. 10 st. 1 cites 'prava iz članka 8.' (the rights are in čl. 9); čl. 20 cites "
        "'članka 18. stavka 2.' for the Ministry's certificate (čl. 19 st. 2); čl. 39 cites 'pravo iz članka 41.' for the flat (čl. 38; "
        "čl. 41 is on gravestones); čl. 60 cites 'pravo iz članka 32.' for the adapted entrance (čl. 33); čl. 30 st. 3 cites čl. 27, 28 "
        "and 29, of which čl. 27 is on employment. Čl. 59 st. 2 to 4 repeat čl. 12.",
        "Printed as published: 'rješenje mjerodavnoga' and 'angažirala mjerodavno tijelo' (čl. 2), 'braniteljska invalidske' (čl. 1), "
        "'Oružanim snaga' (čl. 8), 'koju je donije' (čl. 14), 'roditelju' (čl. 17), 'mišljene' (čl. 23), 'živjeti' (čl. 40), 'soba' for "
        "'osoba' (čl. 12), 'sa neko' (čl. 59), 'stava' (čl. 55). One word the layer splits by a space is joined ('topličko', čl. 17).",
        "Federal law of the same subject: Zakon o pravima branitelja i članova njihovih obitelji (Službene novine FBiH 33/04 and "
        "amendments); čl. 10 and 40 cite it. The two were not compared here.",
        CHECK.format(found="none found"),
    ],
    "uredba-o-novcanoj-egzistencijalnoj-naknadi-razvojacenim-braniteljima-domovinskog-rata": [
        "Original text: Narodne novine Hercegbosanske županije 5/21 of 26. 7. 2021 (item 131, pp. 270-272; Government session of 23. 6. "
        "2021, 'Broj: 01-02-155-1/21'); in force on the day after publication (čl. 12). The issue's title page and the amending decrees "
        "give number 5; its running headers misprint 'Broj 4'.",
        "Amended by 6/23 of 25. 7. 2023 (item 233, pp. 492-493; session of 24. 5. 2023, 'Broj: 01-02-152-1/23'), which replaces čl. 3, and by "
        "9/24 of 24. 10. 2024 (item 467, p. 924; session of 19. 9. 2024, 'Broj: 01-02-316-1/24'), which replaces čl. 4 st. 1; each in "
        "force on the day after publication. No official consolidated text: both are applied here (edit list "
        "scripts/corpus/amendments/canton-10-<slug>.json). 9/24 prints the article's number and title before the new st. 1.",
        "Issued on čl. 20 of the Zakon o pravima razvojačenih branitelja i članova njihovih obitelji (Službene novine FBiH 54/19); čl. 3 "
        "takes the armed forces from čl. 2 of the canton's law of 11/06.",
        "Left standing by 6/23: čl. 1 and 2 still give the allowance only to demobilised veterans, while čl. 3 st. 2 adds the spouse of a "
        "deceased veteran. Printed as published: 'egzistencijalne' for 'egzistencijalna' (čl. 4 st. 2). One word the layer splits "
        "by spaces is joined ('prvostupanjskom', čl. 7).",
        CHECK.format(found="only 6/23 and 9/24 amend it (3/23 printed a conclusion asking for the first change)"),
    ],
    "pravilnik-o-stambenom-zbrinjavanju-branitelja-i-stradalnika-domovinskog-rata-i-clanova-njihovih-obitelji": [
        "Original text: rulebook of the Uprava za pitanja branitelja i stradalnika Domovinskog rata HVO-a, 'Broj: 10-01-37-100.6/24' of "
        "18. 11. 2024, in force on the day of the Government's consent (čl. 71): decision 01-02-374-1/24 of 28. 11. 2024. Narodne novine "
        "Hercegbosanske županije 10/24 of 27. 12. 2024 lists and prints the consent (item 569, pp. 1286-1287); its list of contents has no item "
        "for the rulebook itself, which later acts cite as '10/24'. The text is the Uprava's signed scan (pp. 1-18; the explanation on pp. "
        "19-20 is not part of the act). It repeals the rulebook of 7/18 (čl. 70).",
        "Amended by the rulebook 'Broj: 10-01-02-7.6/26' of 2. 4. 2026, in force on the day of the Government's consent (its čl. 23): "
        "decision 01-02-177-1/26 of 8. 4. 2026 (number and date handwritten). Its scan is signed and stamped though the cover says "
        "'Prijedlog'; its gazette issue was not found (the issues of 2026 need a subscription). No official consolidated text: it is applied here "
        "(edit list scripts/corpus/amendments/canton-10-<slug>.json, from the transcription canton-10-pravilnik-o-stambenom-zbrinjavanju-"
        "izmjene-2026.txt).",
        "How it was applied. Its čl. 1 replaces 'članka 24. do 49.' in čl. 13 st. 2 by 'članka 24. do 50.', which the scan of 2024 already "
        "prints: no edit. Its čl. 7 quotes 'po osnovi', the text has 'po osnovu': only the words that change were replaced. Its čl. 8 st. 3 "
        "inserts words that end by repeating 'koji iz istog razloga nisu ostvarili status RVI' and do not delete those already there: "
        "applied as written, so čl. 32 b) has them twice. Words deleted from a sentence go with their comma or 'i' (čl. 32 d), 38, "
        "45). 'Na početku članka' (čl. 42, 44, 45): the added word takes the capital. Its čl. 12 has no st. 3.",
        "To read with care: čl. 32 d) gives points 'kao u točki c) članka 32.'. Points b) to e) were relettered by the same article, so 'c)' is the "
        "scale by time in captivity after it and was the point on wounds under 20% before it. Čl. 52 still refers to 'iznos utvrđen u "
        "članku 21. stavak (2)', whose content was replaced. Čl. 37 b) still says 'sa posebnim potrebama'. Čl. 25 st. 1 now calls for 'pomoć u stambenom "
        "zbrinjavanju' only. Čl. 49: the first paragraph has no number, the two added ones are (2) and (3).",
        "Printed as published: 'zbrinjavanu' in the title, 'punoljetnim osoba' (čl. 36), 'uzdržavanog članu' (čl. 37), 'izjavljeni' "
        "(čl. 47), 'dodijeli' (čl. 49). Its forms were left to the Uprava (čl. 67) and were not found.",
        CHECK.format(found="only the rulebook of 2. 4. 2026 amends it"),
    ],
    "pravilnik-o-kriterijima-i-postupku-ostvarivanja-prava-za-pomoc-u-slucaju-smrti-ratnog-vojnog-invalida-i-dobitnika-ratnog-odlicja": [
        "Original text: rulebook of the Uprava za pitanja branitelja i stradalnika Domovinskog rata HVO-a, 'Broj: 10-01-02-6.6/26' of 2. 4. "
        "2026, in force on the day of the Government's consent (čl. 12): decision 01-02-178-1/26 of 8. 4. 2026 (handwritten; '178' is not "
        "quite clear). It repeals the rulebook on the same right of 5/07 (čl. 11).",
        SCAN.format(cover="its cover says 'Prijedlog'; ") + "Based on čl. 40 of the law of 11/06.",
        "'Obrazac 1' (čl. 5 st. 2) is an entry after the articles. It asks for more than čl. 3: certified statements, and one that the "
        "applicant lived with the deceased. It takes consent under čl. 5 of the data protection law of 49/06.",
        "Printed as published: 'NOSTELJA' (form). Čl. 4 st. 1 gives 'osobama iz članka 2.' three average wages, st. 2 gives those of čl. 2 st. "
        "2 up to three.",
        CHECK.format(found="none found"),
    ],
    "pravilnik-o-kriterijima-i-postupku-ostvarivanja-prava-na-jednokratnu-novcanu-pomoc-pri-lijecenju-i-za-tesku-materijalnu-situaciju": [
        "Original text: rulebook of the Uprava za pitanja branitelja i stradalnika Domovinskog rata HVO-a, 'Broj: 10-01-02-3.5/26' of 3. 2. "
        "2026, in force on the day of the Government's consent (čl. 25): decision 01-02-58-1/26 of 5. 2. 2026 (handwritten; '58' is not "
        "quite clear). It repeals the rulebook on one-off aid of 5/07 (čl. 24).",
        SCAN.format(cover="") + "Based on čl. 42 of the law of 11/06. The explanation (p. 9) is not part of the act.",
        "'Obrazac 1' to 'Obrazac 4' (čl. 12 st. 2), one for each group of applicants, are entries after the articles; they differ only in the "
        "title. They join the documents of čl. 13 and 14 in one list and take consent under čl. 5 of the data protection law of 49/06.",
        "Printed as published: 'Jednokratna novčana pomoći' (čl. 18), 'ovlaštena zdravstvene ustanova' (čl. 13), 'invalidnini' (forms). The folder's "
        "name is shortened.",
        CHECK.format(found="none found"),
    ],
}
