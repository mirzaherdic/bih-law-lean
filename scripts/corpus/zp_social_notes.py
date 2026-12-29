"""Notes written into the meta.json of the acts built by zp_social.py (MH-3046)."""

_SOURCE = (
    "Source: whole issues of Narodne novine Županije Posavske in the Government's Proton Drive share, read 2026-12-29 (names and SHA-256 in "
    "source_files). 5/04 and 7/09 are Word files, the others PDFs with a text layer. Text layer and Word text only, no page images compared."
)
_CHECK = (
    "Amendment check (2026-12-29): the text of every issue in the share, 1/96 to 15/26, was searched for the law's title, amending laws, "
    "corrections, consolidated texts and citations; nothing beyond the issues named here. Issues after 15/26 were not in the share. "
    "No constitutional court judgment on the law was seen in these issues."
)

NOTES = {
    "zakon-o-socijalnoj-zastiti": [
        _SOURCE,
        "Base 5/04 of 21. 7. 2004 (from p. 155; Broj: 01-02-122/04; in force 29. 7. 2004, applied from 1. 9. 2004, čl. 173). Amending laws "
        "applied by scripts/corpus/amendments/canton-posavski-zakon-o-socijalnoj-zastiti.json: 7/09 of 22. 9. 2009 (p. 640; in force 30. 9. 2009), "
        "13/19 of 4. 12. 2019 (from p. 702; in force 12. 12. 2019), 18/25 of 30. 12. 2025 (pp. 1273-1274; in force 7. 1. 2026).",
        _CHECK,
        "Articles: 173 of the base, with 6a, 61a, 67a, 67b and 103a added. Čl. 20 is deleted (7/09) and kept as '(brisano)'; čl. 171 still cites it.",
        "Paragraph numbers in čl. 18 st. (3), 19 st. (3) and 36 st. (3) and (4) are ours: the amending laws print none.",
        "Čl. 67a: the parts numbered 1. to 4. are separate paragraphs; 18/25 calls the last one 'točka 4'. Čl. 69: '(1)' to '(3)' are list items.",
        "13/19 replaces čl. 105 whole, so its old st. 3 is gone. The addition of 7/09 to čl. 19 st. (3) was superseded by 13/19.",
        "As printed: two chapters numbered IX; čl. 10 without a comma after its new item 3; čl. 12 'i druge pomoći' stays after the inserted words.",
    ],
    "zakon-o-zastiti-obitelji-s-djecom": [
        _SOURCE,
        "9/26 of 15. 7. 2026 (from p. 408; Broj: 01-02-69/26; in force 23. 7. 2026), as published.",
        _CHECK,
        "Čl. 51 ends the laws on maternity pay of employed mothers (7/16, 9/23) and on child allowance (3/17, 11/22) and two decisions; "
        "they are not in the corpus.",
        "As printed: 'za pro mjesec' (čl. 29 st. (4)), 'kaznite će se' (čl. 47 st. (1)).",
    ],
    "zakon-o-dopunskim-pravima-branitelja-u-zupaniji-posavskoj": [
        _SOURCE,
        "Base 7/09 of 22. 9. 2009 (p. 634; Broj: 01-02-75/09; in force 30. 9. 2009). Amending laws applied by "
        "scripts/corpus/amendments/canton-posavski-zakon-o-dopunskim-pravima-branitelja-u-zupaniji-posavskoj.json: 8/14 of 12. 10. 2014 (p. 563; "
        "Broj: 01-02-12/14-5; in force 20. 10. 2014), 13/20 of 30. 10. 2020 (from p. 869; Broj: 01-02-75-3/20; in force 7. 11. 2020), "
        "11/22 of 13. 7. 2022 (p. 875; Broj: 01-02-74/22; in force on publication, applied from 1. 9. 2022), 14/23 of 12. 10. 2023 (p. 774; "
        "Broj: 01-02-83/23; in force on publication).",
        _CHECK,
        "Numbering: 13/20 deletes the old čl. 20 and 21 and renumbers 22 to 36 as 20 to 34; edits of later laws use the new numbers. The "
        "references inside the text were not renumbered by the amending law and stand as printed: čl. 34 st. 1 cites the deleted čl. 20 and 21.",
        "Reading: 13/20 čl. 7 st. (4) gives six letters, i) to n), to five section titles that were l) to p); read as j) to n), which matches "
        "the items its čl. 7 adds.",
        "Reading: the items of čl. 5 st. 1 are a) to e): the Word file restarts its automatic letters after the typed first one, but st. 3 cites "
        "'točka e.' and 8/14 adds f). Three items of čl. 4 typed in one paragraph stand on their own lines.",
        "Reading: 13/20 čl. 8 quotes 'u Županiji Posavskoj' where the base has 'u Županiji'; applied to that place. The number of čl. 25 st. 4 is ours.",
        "As printed: '1)' and '(1)' for paragraphs side by side; 'ministarstvakorisnicima' in čl. 19f st. (5).",
    ],
}
