"""Notes of tk_social_protection.py (MH-3047): what each text is, how it was read and how its version was found."""

SOCIAL = "zakon-o-socijalnoj-zastiti-zastiti-civilnih-zrtava-rata-i-zastiti-porodice-sa-djecom"
VETERANS = "zakon-o-dopunskim-pravima-branilaca-i-clanova-njihovih-porodica"

SOURCES = (
    "Source: whole issues on the Assembly's site (skupstinatk.gov.ba, 'Službene novine TK'), downloaded on 2026-12-29; "
    "their SHA-256 sums are in the recipe (FILES).")

NOTES = {
    SOCIAL: [
        "Službene novine Tuzlanskog kantona 18/23 (17. 11. 2023, Bosnian edition), item 988, p. 2627: the second "
        "consolidated text ('drugi prečišćeni tekst'), established by the Assembly's Legislative Commission on "
        "13. 11. 2023 (Broj: 02-02-550-2/23) on the ground of čl. 12 of the amending law 12/23. It covers (čl. 123) the "
        "first consolidated text 5/12 and the laws 7/14, 11/15, 13/16, 4/18, 12/20, 22/21, 5/22, 8/22, 10/22, 14/22, "
        "19/22 and 12/23. The law was first published in 12/00 (item 352).",
        "7/24 (item 442, p. 975, 9. 5. 2024, Serbian edition, Cyrillic; adopted 29. 4. 2024, Broj: 01-02-211-4/24) is "
        "applied by us: it changes čl. 1 and čl. 23 st. 1 and 2, the sub-title above čl. 71, and čl. 71, 72 and 73. No "
        "official text contains it. Its words are kept in Cyrillic inside the Latin text.",
        "Time: 7/24 came into force on the day after its publication (10. 5. 2024) but its čl. 7 has it applied from "
        "1. 1. 2024, so its provisions reach back over four months.",
        "The law numbers no paragraph and cites them by their position ('stav 2. ovog člana'): each printed paragraph is "
        "one entry, with its list items. The boundaries of čl. 6 to 38 were compared with the rendered pages.",
        "The list dash is a glyph that the text layer maps to U+0520; the rendered page shows an en dash, which is "
        "written. The running title drawn between čl. 6 st. 2 and 3 is left out.",
        "Kept as printed, citations that do not fit the numbering of this text: čl. 108 st. 1 cites 'član 104. stav 1.' "
        "for the children's week and st. 4 'članom 105.' (čl. 104 and 105 are on the budget; the week is in čl. 89); "
        "čl. 121 st. 3 cites 'člana 94. stavovi 4. i 5.' (čl. 94 has two paragraphs).",
        "Kept as printed, slips: čl. 38 'ispunjavanju', čl. 48 'otvarivanje', čl. 119 'dopunama socijalnoj zaštiti', "
        "čl. 120 'mjesci'; in the text of 7/24, čl. 73 'жтава'.",
    ],
    VETERANS: [
        "Službene novine Tuzlanskog kantona 8/26 (1. 6. 2026, Serbian edition, Cyrillic), item 537, p. 988: 'Закон о "
        "допунским правима бранилаца и чланова њихових породица (трећи пречишћени текст)'. The enacting clause: "
        "'Законодавно-правна комисија Скупштине Тузланског кантона, на сједници одржаној 15.5.2026. године, утврдила је "
        "трећи пречишћени текст' (Broj: 02-02-218-2/26), on the ground of čl. 6 of the amending law 3/26.",
        "It covers (čl. 67) the second consolidated text 10/20 and the laws 14/22 (item 677), 9/23 (595), 5/24 (336), "
        "13/24 (811) and 3/26 (259). These five were read: every wording they insert stands in 8/26, allowing for the "
        "three official languages. The law was first published in 3/07 (item 26) and replaced the law 7/02 (čl. 66).",
        "Time: the consolidated text is applied from its publication (čl. 68); the provisions apply as each of the laws "
        "it covers says. Each of the five amending laws came into force on the day after its publication.",
        "Kept as printed: čl. 6 st. (5) 'ставa' with a Latin letter a; čl. 3 st. (10) 'Федрације'; čl. 11 st. (1) "
        "'признанања'; čl. 20 'ЕЦТС'. Čl. 65 st. (2) names čl. 12 st. (4) for the Ministry's rulebook, which 3/26 made "
        "st. (5); čl. 25 cites 'члана 24. став (1)' though čl. 24 has no numbered paragraph.",
        "'ПОГЛАВЉЕ I', which the layout joins to the title, is put back on čl. 1 to 4, and each 'Одјељак' is kept under "
        "its chapter.",
    ],
}

_REGISTERS = (
    "Amendment check (2026-12-29, MH-3047): the Assembly's chronological registers of 1994 to 2025 and the text of every "
    "issue from 1/26 to 14/26 were searched for the title in Bosnian, Croatian and Serbian wording, Latin and Cyrillic. ")
_END = " The site's list ends at 14/26: later issues were not read."

CHECK = {
    SOCIAL: _REGISTERS + "After 18/23 only 7/24 amends the law; acts of 2026 (2/26, 6/26) cite it as '18/23 i 7/24'."
    + _END,
    VETERANS: _REGISTERS + "After 8/26 nothing amends the law; acts of 11/26 and 12/26 cite 'трећи пречишћени текст' "
    "8/26." + _END,
}
