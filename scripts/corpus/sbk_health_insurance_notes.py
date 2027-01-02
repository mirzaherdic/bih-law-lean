"""Titles, gazettes and notes (meta.json) of the acts scripts/corpus/sbk_health_insurance.py ingests (MH-3394)."""

LAW = "zakon-o-zdravstvenom-osiguranju"
SICK_PAY = "pravilnik-o-nacinu-i-postupku-ostvarivanja-prava-na-naknadu-place-za-vrijeme-privremene-sprijecenosti-za-rad"
DEVICES = "pravilnik-o-pravu-osiguranih-osoba-na-koristenje-ortopedskih-i-drugih-pomagala"
COPAYMENT = "odluka-o-premiji-ucescu-osiguranih-lica-u-troskovima-zdravstvene-zastite"
STATUTE = "statut-zavoda-za-zdravstveno-osiguranje-srednjobosanskog-kantona"
PAPER = "Službene novine Srednjobosanskog kantona "
HEADER = "the running header of the issue's pages"
META = {
    LAW: {
        "title": "Zakon o zdravstvenom osiguranju",
        "gazette": PAPER + "13/00, 13/02, 11/04, 5/05, 12/09, 10/12, 12/15, 11/21, 12/25",
        "notes": [
            "THE CURRENT TEXT IS NOT FULLY ESTABLISHED: the amending laws 13/02, 11/04, 5/05, 12/09 and 10/12 were not found, and what "
            "they changed is not known. Only two provisions are known to be current: čl. 101 (12/15 and 11/21) and čl. 85 st. 1 "
            "tač. 7a (12/25). Any other provision may have been changed by a missing law; check it against later acts before stating it as law in force.",
            "Signs of missing changes: 12/25 replaces čl. 85 st. 1 tač. 7a, which this text did not have (it is put after tač. 7 here), and "
            "cites tač. 13a and 13b of čl. 18, which are not in this text; the statute 16/12 names nine members of the management board (čl. 18) "
            "where čl. 99 has six. čl. 95 asks for the Government's consent to the statute, čl. 100 for the Assembly's: the statute had the Assembly's.",
            "Base text: the health insurance institute's copy (35 pages, text layer), not a gazette page. It prints no gazette number and applies "
            "neither 12/15 nor 11/21; taken for the text of 13/00 (the law's first gazette, as every later act cites it), at the latest a text before 12/15.",
            "12/15 (30. 11. 2015, item 501; Broj: 01-02-549/15 of 29. 10. 2015), 11/21 (23. 11. 2021, item 586; Broj: 01-02-1032/21 of "
            "16. 11. 2021) and 12/25 (26. 11. 2025, item 1221, p. 4842; Broj: 01-02-1219/25 of 12. 11. 2025) are applied here by this project; each entered into "
            "force on the eighth day after publication.",
            "Printed so in the copy and kept: 'Nakon isteku' (čl. 101), 'nakandu' (čl. 41), 'u skladu a zakonom' (čl. 63), čl. 88 and 89 cite čl. 79 st. 1 "
            "tač. 13 both for the budget (which is tač. 12) and for the insured person's share, and other slips. The copy numbers čl. 17 'Član 18.'; it "
            "is čl. 17 here. Where its lines run a list item or a paragraph on with the one before (čl. 34, 40, 100, 107, 108, 111), they are divided.",
            "The law numbers no paragraphs; its references count them by position.",
            "No later amendment in the issues posted to 15/26 (24. 12. 2026). 4/26 and 12/26 rest on the law as changed to 12/25.",
        ],
    },
    SICK_PAY: {
        "title": "Pravilnik o načinu i postupku ostvarivanja prava na naknadu plaće za vrijeme privremene spriječenosti za rad osiguranika "
                 "Zavoda za zdravstveno osiguranje Srednjobosanskog kantona",
        "gazette": PAPER + "2/16, 12/19, 3/22, 4/22, 5/23, 12/26",
        "published": {"issue": "2/16", "date": "2016-02-23", "source": HEADER},
        "notes": [
            "Bosnian edition: 2/16 (23. 2. 2016, item 80, pp. 765–767; Broj: 05-4-22/16 of 28. 1. 2016), applied from 1. 3. 2016. Its changes are "
            "applied by this project: 12/19 (item 718), 3/22 (31. 3. 2022, item 285), 4/22 (10. 5. 2022, item 431), 5/23 (5. 5. 2023, item 481, "
            "p. 2097) and 12/26 (9. 10. 2026, item 949, p. 3621); each in force on the eighth day after publication.",
            "čl. 3: 3/22 added a third paragraph (pay supplements are not in the base), 4/22 deleted it. The unindented sentence 'Osnovica … utvrđuje se "
            "kao satna.' is read as part of st. 2, because 5/23 speaks of the first sentence of st. 2; the paragraphs after it are counted so.",
            "čl. 10 is the text of 12/26; it writes 'plata' where the rest writes 'plaća'. 'izdanu d strane MIO / PIO' is printed so. čl. 11 (time limit of 90 days) was "
            "deleted by 12/19. čl. 12 cites čl. 8 and čl. 13 cites čl. 10 since 12/19.",
            "čl. 2 cites the federal rulebook on temporary incapacity by 'broj 3/17' since 12/19.",
            "No later amendment in the issues posted to 15/26 (24. 12. 2026).",
        ],
    },
    DEVICES: {
        "title": "Pravilnik o pravu osiguranih osoba na korištenje ortopedskih i drugih pomagala",
        "gazette": PAPER + "4/26",
        "published": {"issue": "4/26", "date": "2026-03-18", "source": HEADER},
        "notes": [
            "Bosnian edition: 4/26 (18. 3. 2026), item 374, pp. 1633–1639; Broj: 08-33-641/26 of 27. 1. 2026. Item 375 of the same issue "
            "(p. 1639), which changes the amounts of rows 103 and 104 of the list (250,00 to 268,00; 77,00 to 81,00), is applied.",
            "In force on the day of the Government's consent (čl. 12), 29. 1. 2026 according to the Ministry's letter on the insurance institute's site, not to the gazette.",
            "It replaced the rulebook 4/08 with its changes to 11/25 (čl. 11). čl. 10 cites '3/21' where čl. 11 has '13/21': printed so.",
            "Prilog: the list is a table of rows 1–124 in fifteen groups. A cell printed once for several rows (the documentation) is repeated in each row. Lines "
            "'1. …', '2. …' under a row are its age groups with term and amount. 'Indikacije' is a paragraph of its own after the rows it covers. "
            "The number 30 is printed twice (Abdukcione gaćice; Peroneus aparat).",
            "Printed so: 'ovom Pravilnikom' (čl. 7), 'Povjerenstva Zavoda, može' (čl. 7), row 70 '500' without decimals, 'Incikacije', 'Inidkacije', 'steonoza', 'rtopedije' and other slips of the list.",
            "No later amendment in the issues posted to 15/26 (24. 12. 2026).",
        ],
    },
    COPAYMENT: {
        "title": "Odluka o premiji – učešću osiguranih lica u troškovima zdravstvene zaštite na području Srednjobosanskog kantona",
        "gazette": PAPER + "11/08, 12/15",
        "published": {"issue": "11/08", "date": "2008-12-18", "source": HEADER},
        "notes": [
            "Bosnian edition: 11/08 (18. 12. 2008), item 560, pp. 1436–1444; Broj: 01-02-272/08 of 17. 11. 2008, applied from 1. 3. 2009. Typed by hand from the "
            "institute's scan of the gazette pages; the amounts of rows 1–115 of čl. 6 agree with the Croatian table, which the scan also has.",
            "12/15 (30. 11. 2015, item 504; Broj: 01-02-552/15 of 29. 10. 2015) replaced čl. 5 st. 2 and added čl. 7a (children and minors "
            "are exempt); applied from 1. 1. 2016.",
            "The yearly amount of the premium is set by separate decisions of the institute's board (čl. 3), which are not here.",
            "Printed so: čl. 6 refers to the time limits of čl. 3 and 4, though the time limit is in čl. 5; čl. 11 st. 4 refers to the decision of st. 2, though st. 3 provides "
            "for it; 'Intravaskularsnaurografija' (row 51; the Croatian table has 'IVU'), 'otropički' (row 61).",
            "No other amendment found: the gazette's registers for 2016 and 2020–2025 and the contents of 2026 to 15/26 list none, and the institute's "
            "financial decision for 2024 (1/24) cites the decision as '11/08 i 12/15'.",
        ],
    },
    STATUTE: {
        "title": "Statut Zavoda za zdravstveno osiguranje Srednjobosanskog kantona",
        "gazette": PAPER + "16/12, 5/17, 3/22, 1/24",
        "notes": [
            "Bosnian text from the institute's copy, **not a gazette page** (issues before 2013 are not online): Broj: 05-4-174/12 of 12. 8. 2012, with the Assembly's "
            "consent 01-02-536/12 of 2. 11. 2012; 16/12 as later acts cite it. Slips of the copy's conversion ('O l -02', 'J 16/01', 'Upravn odbor') are corrected by the "
            "Croatian copy, and broken lines and list items joined or divided.",
            "Applied by this project: 5/17 (14. 4. 2017, item 187; Broj: 05-37-16/17: one deputy director instead of two), 3/22 (31. 3. 2022, "
            "item 284: the limit to one more term in čl. 25 st. 6 deleted) and 1/24 (16. 1. 2024, item 18: short name, čl. 11 st. 2). 3/22 cites the statute by '6/12', a misprint for 16/12.",
            "The institute also posts a decision on changes of 29. 4. 2016. It is a draft: 5/17 was published without its changes to čl. 17, 26, 32 and 49. Not applied.",
            "The two language copies differ: čl. 2 cites čl. 16 in the Bosnian text and čl. 15 in the Croatian; čl. 38 lists the budget law to 45/10 in the Bosnian text, with 25/12 "
            "also in the Croatian. 5/17 quotes the Bosnian list.",
            "čl. 12 st. 2: the text of the seal is set out in four lines.",
            "No later amendment in the issues posted to 15/26 (24. 12. 2026); 12/26 cites it as '16/12, 5/17, 3/22 i 1/24'.",
        ],
    },
}
