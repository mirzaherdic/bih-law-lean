"""Notes of the meta.json of the BPK laws on social protection and on veterans' supplementary rights (MH-3049), kept apart from
the recipe for their length."""

SEARCH = (
    "Amendment check (2026-12-29): the text of every issue of Službene novine BPK Goražde in the Government's archive from 1/22 to "
    "15/26 (68 issues, all with a text layer) was searched, transliterated to Latin, for every amending law, correction, authentic "
    "interpretation, consolidated text or judgment on the law and for the gazette numbers later acts cite it with. ")

NOTES = {
    "zakon-o-socijalnoj-zastiti-zastiti-civilnih-zrtava-rata-i-zastiti-porodica-sa-djecom": [
        "**Not an official consolidated text.** The law as published in Službene novine Bosansko-podrinjskog kantona Goražde 8/22 "
        "(16. 9. 2022, item 710; adopted by the Assembly on 15. 9. 2022, Broj 01-02-469/22; in force on the day after publication, "
        "17. 9. 2022) with three amending laws applied, each read in its gazette issue: 2/24 (11. 3. 2024, item 181; adopted 6. 3. 2024, "
        "Broj 01-02-143/24; in force 12. 3. 2024, **applied from 1. 4. 2024**, čl. 14), 6/25 (4. 6. 2025, item 498; adopted 28. 5. 2025, "
        "Broj 01-02-304/25; in force 12. 6. 2025) and 7/26 (4. 6. 2026, item 632; adopted 2. 6. 2026, Broj 01-02-356/26; in force "
        "5. 6. 2026). The edit list scripts/corpus/amendments/canton-bosansko-podrinjski-zakon-o-socijalnoj-zastiti-zastiti-civilnih-"
        "zrtava-rata-i-zastiti-porodica-sa-djecom.json has 70 edits; every inserted text is found in the amending law's text.",
        SEARCH + "Found: 2/24, 6/25 and 7/26, applied here, and the judgment U-9/24 (4/25). Later acts cite the law as '8/22, 2/24 i "
        "6/25' in 2026. Not checked: issues after 15/26.",
        "Script: 8/22 is printed in Cyrillic (Serbian edition) only; 2/24 and 7/26 are Bosnian and 6/25 Croatian, in Latin. The words the "
        "amending laws wrote stay in Latin, so an article may mix the scripts (čl. 3, 4, 46, 57, 58, 59, 108, 111, 113, 114); čl. 58a, "
        "60a, 87–93b and 97–103 are Latin throughout. A search for a Cyrillic word misses them. The division over čl. 97–107 has its "
        "title from 2/24, in Latin.",
        "Constitutional review: the Constitutional Court of the FBiH, judgment U-9/24 of 4. 3. 2025 (Službene novine BPK Goražde 4/25, "
        "item 265), found čl. 105 st. (3), in the part that sets 60 days from the child's birth for the claim, in conformity with the "
        "Constitution of the FBiH. The text is unchanged by it.",
        "Transitional rules not in the articles: 2/24 čl. 13 (the first-instance body aligns existing decisions of its own motion within "
        "60 days of entry into force, for a more favourable right; procedures begun before end under the new provisions); 6/25 čl. 11 "
        "(the minister's acts within three months; existing regulations apply until then if not contrary).",
        "2/24 čl. 12 deleted čl. 136 st. (2), which ended the application of čl. 97–103 from the start of application of the FBiH law on "
        "material support to families with children (52/22); 2/24 čl. 7 rewrote čl. 97–103.",
        "2/24 čl. 10 closes its quotation after čl. 113 st. (2), though it announces 'stavovi (2) i (3) koji glase' and prints (3) next: "
        "(3) is read as inserted. 2/24 čl. 1 quotes item e) of čl. 4 st. (1) with no stop at its end; 7/26 čl. 1 replaces 'the full "
        "stop' with a comma: the comma and the added words are put after its last word.",
        "Divisions: 'part' joins the levels the gazette prints: ДИО / ПОГЛАВЉЕ / ОДЈЕЉАК / the titles in capitals inside ОДЈЕЉАК А "
        "(čl. 33–46). Words the gazette divides in a title are joined.",
        "Kept as printed: 'изсоцијалне' (čl. 27, title), 'овог овог' (čl. 53), a sentence with no number of its own after čl. 58 st. (1), "
        "'рјешавањустатусних' (čl. 85), 'дјецома' (čl. 136), 'psiho-fizickom' (čl. 98, from 2/24), 'odradbama' (čl. 90, from 6/25), a "
        "full stop inside the list of čl. 4 st. (1) after e) (from 7/26). Čl. 88 st. (2) (6/25) numbers the rights '1.' to '11.', but st. "
        "(3) and čl. 89–93b cite them as 'točka a)' to 'k)'.",
    ],
    "zakon-o-dopunskim-pravima-branilaca-i-clanova-njihovih-porodica-u-bosansko-podrinjskom-kantonu-gorazde": [
        "**Not an official consolidated text.** The law as published in Službene novine Bosansko-podrinjskog kantona Goražde 2/24 "
        "(11. 3. 2024, item 177; adopted by the Assembly on 6. 3. 2024, Broj 01-02-141/24; in force on the eighth day after publication, "
        "19. 3. 2024) with the correction 3/24 (2. 4. 2024, p. 1004–1005; Broj 01-02-141-2/24 of 29. 3. 2024; čl. 44, with effect from "
        "the day the law took effect) and the amending law 4/24 (30. 4. 2024, item 426; adopted 29. 4. 2024, Broj 01-02-247/24; in force "
        "8. 5. 2024) applied, each read in its gazette issue. The edit list scripts/corpus/amendments/canton-bosansko-podrinjski-zakon-o-"
        "dopunskim-pravima-branilaca-i-clanova-njihovih-porodica-u-bosansko-podrinjskom-kantonu-gorazde.json has 11 edits; every "
        "inserted text is found in the amending act's text.",
        SEARCH + "Found: 3/24 and 4/24, applied here. Later acts cite the law as '2/24, 3/24-Ispravka i 4/24' to 13/26; '2/24, 3/24 "
        "ispravka i 14' (11/26) is a misprint of 4/24. Not checked: issues after 15/26.",
        "Script: 2/24 and 3/24 are Bosnian, in Latin; 4/24 is printed in Cyrillic (Serbian) and its words (čl. 54 st. (1) and (2), 56 st. "
        "(3) and (4)) are transliterated letter by letter.",
        "The correction 3/24 was signed by the secretary of the Government, under čl. 62 of the Government's rules of procedure, for a law of "
        "the Assembly. It turns the items the issue printed without a letter, as '(1)' and as '(2)' into a), b), c) of čl. 44 st. (1); it "
        "changes no amount. Later laws and acts cite the law with it.",
        "4/24 čl. 1 deletes the number '(1)' 'before čl. 22', whose only paragraph carried it. 4/24 čl. 3 quotes the new st. (3) and (4) of "
        "čl. 56 without their numbers; they are added.",
        "Hyphens and spaces of the gazette's line breaks left inside a printed line were taken out (whitespace and hyphens only): "
        "'rješe-nja', 'Fede-racije', 'obrazo-vnim', '12- 18', '18- 30', 'Bosansko– podrinjskog', 'invalida/de mobiliziranog', 'braniocu/ "
        "mirnodopskom'.",
        "Kept as printed: 'raspoloži-im' (čl. 44), 'qumrlog' (čl. 2), 'postorče', 'tjelo'.",
    ],
}
