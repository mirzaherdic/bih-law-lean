"""Notes written into the meta.json of the acts built by zp_education_other.py (MH-3197)."""

_SOURCE = (
    "Source: whole issues of Narodne novine Županije Posavske in the Government's Proton Drive share, read 2027-01-01 (names and "
    "SHA-256 in source_files). 5/01 is a Word file, the others PDFs with a text layer. Text layer and Word text only, no page images compared."
)
_CHECK = (
    "Amendment check (2027-01-01): the yearly registers in the share (1998 to 2010, 2015, 2018 to 2025) and the text of issues 18/25, 19/25 and "
    "1/26 to 15/26, the last in the share, were searched for the act's title; for the years without a register (2011 to 2014, 2016, 2017) the "
    "search of every issue made in MH-3011 (2026-12-29) is relied on. Nothing beyond the issues named here. Judgments published only in "
    "Službene novine FBiH were not searched."
)

NOTES = {
    "zakon-o-prosvjetnoj-inspekciji": [
        _SOURCE,
        "5/01 of 6. 6. 2001 (from p. 133; Broj: 01-02-27/2001, adopted 28. 5. 2001; in force 14. 6. 2001, čl. 39), as published. The decision "
        "proclaiming the law stands before it in the issue and is left out.",
        _CHECK,
        "The law numbers no paragraph and cites them by position ('stavak 2. ovoga članka'); '(1)', '(2)', … are its points ('točka 6.') and the "
        "dashes its indents ('alineja 6.'), joined to their paragraph. In čl. 8 the four dashes belong to point (18).",
        "As printed: čl. 8 (17) 'u skladu sa zakon i drugim propisom'; čl. 33 (1) closes a parenthesis it does not open; čl. 32 ends its list with a comma.",
    ],
    "zakon-o-priznavanju-inozemnih-obrazovnih-kvalifikacija": [
        _SOURCE,
        "8/17 of 4. 10. 2017 (from p. 697; Broj: 01-02-68/17; in force 12. 10. 2017, čl. 40), as published. Čl. 35 ends the law on nostrification "
        "7/98, 2/08.",
        _CHECK,
        "Čl. 2: the definition of cross-border education is printed as 'a.' between items g) and h); it is kept so, as a line of its own.",
        "As printed: čl. 38 names čl. 13 st. (2) as the basis of a rulebook, while čl. 13 st. (3) is the one that orders it.",
    ],
    "zakon-o-udzbenicima-i-drugim-nastavnim-sredstvima-za-osnovne-i-srednje-skole-u-zupaniji-posavskoj": [
        _SOURCE,
        "Base 1/10 of 18. 2. 2010 (from p. 29; Broj: 01-02-108/2009; in force 26. 2. 2010, čl. 33). Amending law 7/24 of 31. 5. 2024 (pp. 348-349; "
        "Broj: 01-02-55/24; in force 1. 6. 2024) applied by scripts/corpus/amendments/canton-posavski-zakon-o-udzbenicima-….json. No consolidated text.",
        _CHECK,
        "7/24 čl. 3 calls the only, unnumbered paragraph of čl. 6 'stavak (1)' and adds '(2)' after it; the first stays unnumbered, as printed.",
        "As printed: čl. 15 numbers two paragraphs (2). Čl. 14 st. (7) refers to 'stavka 2. ovoga članka' for kinship, which st. (6) defines.",
        "7/24 čl. 2 repeats the short form 'Ministarstvo' in čl. 3 st. (4); čl. 4 of it removes the earlier one from čl. 7 st. (3).",
    ],
    "zakon-o-znanstvenoistrazivackoj-djelatnosti": [
        _SOURCE,
        "17/25 of 20. 12. 2025 (from p. 1045; Broj: 01-02-92/25, adopted 17. 12. 2025; in force 28. 12. 2025, čl. 40), as published.",
        _CHECK,
        "Čl. 25: the unnumbered sentence printed under st. (13) is kept as a further line of st. (13). The heading of čl. 11 is printed 'Članka 11.'.",
        "As printed: čl. 35 st. (2) begins 'oduzimanju', without 'O'; čl. 39 st. (1) 'vršit se', st. (2) 'dvije godinu dana'.",
    ],
    "udzbenicki-standard": [
        _SOURCE,
        "Base 9/24 of 10. 7. 2024 (from p. 472; the Ministry, Broj: 06-02-801-2/24 of 28. 6. 2024; in force 11. 7. 2024, čl. 16), made under čl. 8 "
        "st. (5) of the textbook law. Amendments 7/25 of 9. 6. 2025 (Broj: 06-02-658/25; in force on adoption, 30. 5. 2025) and 3/26 of 6. 3. 2026 "
        "(p. 155; Broj: 06-02-112/26; in force on adoption, 4. 2. 2026), both on čl. 11 st. (1), applied by "
        "scripts/corpus/amendments/canton-posavski-udzbenicki-standard.json. No consolidated text.",
        _CHECK,
        "The act has no kind in its title; čl. 1 calls it a 'provedbeni propis'. Čl. 15 st. (1): the legend 'm – …' of the formula is a line of the paragraph.",
    ],
}
