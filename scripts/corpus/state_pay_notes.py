"""Notes of the state pay law's meta.json (MH-1859), kept apart from the recipe for their length."""

NOTES = [
    "**Not an official consolidated text.** Base: the consolidated text the Parliamentary Assembly publishes (parlament.ba, "
    "lawId=1230, July 2025, marked unofficial), which ends with 30/25. The project applied the later law 41/26 (16. 6. 2026) "
    "itself, from its act page on sluzbenilist.ba: čl. 7 st. 4 to 6, in force 24. 6. 2026, applied from 1. 1. 2026.",
    "History: 50/08 (23. 6. 2008, in force 1. 7. 2008), amended by 35/09, 75/09, 32/12, 42/12, 50/12, 32/13, 87/13 (two laws), 75/15, "
    "88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25 and 41/26. 80/10 is the Constitutional Court's decision that "
    "čl. 35 (maternity leave) is unconstitutional; the consolidation says it ceased to have effect on 29. 9. 2010.",
    "Compared before 41/26 was applied: every line and table row was looked up in the gazette texts of 50/08 and the amending laws "
    "(the Ministry of Finance and Treasury's copies in the Wayback Machine; act pages of sluzbenilist.ba). Lines found in none of them "
    "have words an amending law changed, or stand in table cells the copy of 50/08 reads in another order; they are counted per article in "
    "EDITED (scripts/corpus/state_pay.py) and were read by hand. Limit: 35/09 is not free on sluzbenilist.ba and no copy was found, "
    "so čl. 7a, which it inserted, rests on the consolidation alone.",
    "Tables (čl. 8 to 11, 13, 14, 17, 18, 21, 22, 24): the PDF's text layer prints them as runs of cells; each is one paragraph here, one "
    "line per row, cells joined by ' | '. 'Nulti' is the starting step inside a pay grade, 1 to 6 the steps after it.",
    "Deleted text, printed by the consolidation as 'Brisano' or 'Ukinut' with the act: čl. 3 item e) and čl. 26 st. 1 item c) (50/12), "
    "čl. 33 st. 4 (50/12), čl. 35 (80/10) and čl. 48 (16/16) stand here as '(brisano)'. Row A7 of čl. 21 (25/18) is left out.",
    "Corrected against the amending laws: 'Stabni narednik' to 'Štabni narednik' (čl. 14; 59/22, while 30/25 prints 'Stabni'); 'C1' "
    "for 'Cl' (čl. 24); the comma in 'bolovanja, porodiljskog' (čl. 38 st. 3); 'Član' put before '7b.' and the second opening "
    "parenthesis of the title of čl. 27 removed; hyphens lost at line ends ('vojno-diplomatskim', 'informatičko-aplikativne', "
    "'administativno-tehničku').",
    "Kept as printed: 'Hecegovine' (čl. 2 b), 'inistitucijama', 'Transparentost' (čl. 3), 'administativno-tehničku' (čl. 39 st. 2), "
    "'nutrašnje revizije' (čl. 22), 'konsulatacije' (čl. 27 st. 5); two items f) in čl. 26 st. 1 (two laws of 87/13 each inserted one).",
    "References later amendments left behind, kept as printed: čl. 26 st. 2 names item c) of st. 1, deleted by 50/12; čl. 30 st. 1 s) names "
    "an allowance whose article (čl. 48) 16/16 deleted; čl. 23 rests on čl. 37 of the Zakon o reviziji institucija BiH, which čl. 60 f) of "
    "this law ends; čl. 50 names an 'Aneks I' that neither 50/08 nor the consolidation has; čl. 23 and 61 cite 'član 3. stav (1)', "
    "though čl. 3 has no numbered paragraphs.",
    "Day of application of 20/25 (čl. 7c) and 30/25 (čl. 14, 18, 24): from the month after the adoption of the 2025 budget law, which was "
    "published in 70/25 on 21. 11. 2025; the consolidation leaves the day blank. 59/22 applies from 1. 10. 2022.",
    "Amendment check (2026-12-25): act lists of Službeni glasnik BiH 2008 to 2026 (gazette_toc.py --gazette bih, 'PLAĆAMA' and others): "
    "no amending act after 41/26. Issues whose list names no act and whose PDF was not conclusive: "
    "2013: 16; 2014: 91; 2015: 15, 47, 49, 64, 66; 2016: 27, 50, 73; 2017: 31, 61, 63, 65; 2018: 73; 2019: 18, 31, 47, 49, 51, 57, 58, 67, 71; "
    "2020: 3, 5, 9, 11, 19, 37, 42, 50; 2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88; 2023: 33, 67, 69, 73, 89; "
    "2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5.",
]
