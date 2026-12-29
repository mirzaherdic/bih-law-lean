"""Repairs of the sources' text and the meta.json notes of the acts fbih_detention_juvenile_bylaws.py ingests (MH-2908)."""

LISTS = ("Amendment check: the act lists of Službene novine FBiH 2003-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, read "
         "2026-12-29, up to 101 issues of 2026): {} Issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 list no act and were not conclusive.")
REGISTER = ("Text: the Government of FBiH's old register of decrees, Bosnian page, its machine-read copy of the decree as published, not a "
            "gazette page. ")
PRISON = ("Text: the PDF on the site of the prison in Sarajevo (kpzptsa.gov.ba), a retyped copy, not a gazette page. ")
POSITION = "Paragraphs are not numbered and are cited by position ('stava 1. ovog člana')."

# (as the source has it, as put into the corpus, number of places): only slips of the machine reading or of the copy's line ends.
FIXES = {
    "recommendations": [
        ("Član l.", "Član 1.", 1), ("stav l.", "stav 1.", 3), ("stava l.", "stava 1.", 2), ("stavom l.", "stavom 1.", 5),
        ("st. l. i 2.", "st. 1. i 2.", 2), ("st. l.i 2.", "st. 1. i 2.", 1), ("st. l, i 2.", "st. 1. i 2.", 1),
        ("srazmjemosti", "srazmjernosti", 1), ("srazmjemo ", "srazmjerno ", 1), ("jedne ili vise ", "jedne ili više ", 1),
        ("(u daljem tekstu; sudija)", "(u daljem tekstu: sudija)", 1), ("nakon stoje vijeće", "nakon što je vijeće", 1),
        ("starateIjstva", "starateljstva", 1), ("staratejjstva", "starateljstva", 1), ("statateljstva", "starateljstva", 1),
        ("iz stava 3.ovog", "iz stava 3. ovog", 1), ("a na ,osnovu", "a na osnovu", 1), ("Izrećena", "Izrečena", 1),
        ("miađeg maloljetnica", "mlađeg maloljetnika", 1), ("strana u spora o", "strana u sporu o", 1), ("odgojni preporuke", "odgojne preporuke", 1),
        ("dali je spreman", "da li je spreman", 1), ("sve stoje rekao", "sve što je rekao", 1), ("iznijeti na, zajedničkom", "iznijeti na zajedničkom", 1),
        ("Odjeljak B, ", "Odjeljak B. ", 1), ("ovog elana", "ovog člana", 1), ("osnovne .informacije", "osnovne informacije", 1),
        ("kako jte lično", "kako je lično", 1), ("mćgućnosti", "mogućnosti", 1), ("odnosno daje spreman", "odnosno da je spreman", 1),
        ("taška c)", "tačka c)", 1), ("mogućnosti i opravdanosti primjene, odgojne", "mogućnosti i opravdanosti primjene odgojne", 1),
        ("i ukoliko nade da", "i ukoliko nađe da", 1), ("tacka e)", "tačka e)", 1), ("ovog člana. (3) U skladu", "ovog člana.\n(3) U skladu", 1),
        ("sviješću daje potrebna", "sviješću da je potrebna", 1), ("vodiče se računa", "vodiće se računa", 1), ("intergriteta", "integriteta", 1),
        ("predstavnik organa starateljstva,\n", "predstavnik organa starateljstva.\n", 1), ("Odiuka", "Odluka", 1),
        ("stavom 1.ovog", "stavom 1. ovog", 1),
    ],
    "orasje": [("Član l.", "Član 1.", 1), ("'održanoj", "održanoj", 1), ("ORASJU", "ORAŠJU", 1), ("Orasju", "Orašju", 2),
               ("malolj etnički", "maloljetnički", 1)],
    "compensation": [("Član l.", "Član 1.", 1), ("iz stava l. ovog", "iz stava 1. ovog", 1),
                     ("objavljivanja u\n\"Službenim", "objavljivanja u \"Službenim", 1)],
    "house_rules": [("pritvore- nicima", "pritvorenicima", 1), ("iznemog- lim", "iznemoglim", 1), ("sklonosti- ma", "sklonostima", 1),
                    ("propisi- ma", "propisima", 1), ("pritvo- renika", "pritvorenika", 1)],
    "monitoring": [],
}
FIXES["orasje"].append(("objavljivanja u\n\"Službenim", "objavljivanja u \"Službenim", 1))

NOTES = {
    "recommendations": [
        "Bylaw of the Government of FBiH under čl. 125 and čl. 200 st. 2 of the Zakon o zaštiti i postupanju sa djecom i maloljetnicima u "
        "krivičnom postupku (7/14), of 4. 2. 2015, Službene novine Federacije BiH 11/15 (11. 2. 2015). It replaces the decree of the same subject, "
        "6/09 (čl. 52). Čl. 53: in force on the eighth day after publication, but applied from 7. 2. 2015, before it was published.",
        REGISTER + "The Croatian page (4h.html) was compared article by article: the same articles, and the same numbers and citations but for "
        "what is said below. Scanning slips undone where the other page or the sentence leaves no doubt (list: FIXES in "
        "fbih_detention_juvenile_bylaws_notes.py), e.g. 'stav l.' for 'stav 1.', 'nakon stoje vijeće' for 'nakon što je vijeće', "
        "'odnosno daje spreman' for 'odnosno da je spreman'. The gazette page was not read.",
        "Čl. 22: the Bosnian page prints two paragraphs without numbers; the Croatian page prints five, (1) to (5), with the same sentences "
        "((2) opens 'Malodobniku se prije postizanja', (4) 'U zapisnik se unosi', (5) 'Zajednički razgovor može biti prekinut').",
        "Kept as printed: 'POGAVLJE I' (so on both pages), 'Uvjeti' beside 'uslovi', 'suca' beside 'sudije' (title of čl. 6), 'i promjena' for 'i primjena' (title of čl. 53; the Croatian page has 'primjena'), čl. 6 st. 3 'članom 105 stav 2.', "
        "čl. 30 'kojim se izriče odgojna preporuku'.",
        "Čl. 32 leaves the general criteria for organisations to the Federal Minister of Labour and Social Policy: rulebook 17/18 (7. 3. 2018), "
        "no official text found (MH-2829).",
        LISTS.format("the repealed decree 6/09, 11/15, and no act amending or repealing it."),
    ],
    "orasje": [
        "Bylaw of the Government of FBiH, of 8. 2. 2018, Službene novine Federacije BiH 11/18 (14. 2. 2018), in force the day after publication (čl. 6). "
        "Its preamble names only the Law on the Government.",
        "**Limited in time**: čl. 4 keeps it in force until a new Zakon o izvršenju krivičnih sankcija u FBiH is adopted. None was found in the act "
        "lists: 39/24 (29. 5. 2024) is a law amending and supplementing the old one. So it is taken as in force.",
        REGISTER + "The Croatian page (3h.html) has the same articles, numbers and citations. Scanning slips undone: 'Orasju' (title, čl. 1, 3) and "
        "'malolj etnički' (čl. 5). The gazette page was not read.",
        "The rulebook on criteria for assignment to prisons that čl. 3 relies on (29/21) has no official text that was found (MH-2829).",
        LISTS.format("11/18 and no act amending or repealing it."),
    ],
    "compensation": [
        "**Not the text in force.** Bylaw of the Government of FBiH under čl. 436 st. 2 of the Zakon o krivičnom postupku FBiH, of 16. 1. 2013, Službene "
        "novine Federacije BiH 6/13 (23. 1. 2013), in force the day after publication, with 70/13 (11. 9. 2013, čl. 4). Two later amendments have no "
        "text that could be found: 7/21 (27. 1. 2021, a supplement, 'Uredba o dopuni') and 85/26 (3. 11. 2026, 'Uredba o izmjeni').",
        "What the press says of them, as a lead only: 7/21 adds a paragraph setting 20 KM a day for unfounded house detention with electronic "
        "monitoring (paragraf.ba news of 25. 1. 2021, quoting the Government's site); 85/26 raises the 60 KM a day of čl. 2 to 80 KM (several portals, "
        "November 2026). **No defect may be claimed in čl. 2, or from a silence on house detention, on this text**; which other articles they touch is not known.",
        REGISTER + "It has no Croatian page. Scanning slips undone: 'Član l.', 'stava l.'. The gazette pages were not read.",
        "Kept as printed: čl. 1 'odnosne' (twice) for 'odnosno'. 70/13 cites the decree's title without 'neosnovanog pritvora, odnosno'.",
        LISTS.format("6/13, 70/13, 7/21, 85/26, and no act repealing it. The Government's registers of 2021 and 2026 name 7/21 and 85/26 without a link."),
        POSITION,
    ],
    "house_rules": [
        "Bylaw of the Federal Minister of Justice under čl. 161 of the Zakon o krivičnom postupku FBiH (35/03), of 3. 11. 2003, Službene novine Federacije "
        "BiH 57/03 (21. 11. 2003), in force on the eighth day after publication (čl. 93), amended by 104/24 (31. 12. 2024), in force on the eighth day "
        "after publication: a new čl. 2, by which detention may also be served in units elsewhere in BiH under an agreement. It replaced the rulebook "
        "20/89 of SR BiH and an instruction on free visits (čl. 92).",
        PRISON + "It has 57/03 without 104/24. Word breaks left inside lines were undone ('pritvore- nicima', 5 places).",
        "104/24: gazette page 40 in three languages, posted by the Federal Ministry of Agriculture with its own rulebook from the same page "
        "(fmpvs.gov.ba, '… 104-24 - Dopuna pravilnika o proizvodnjama.pdf'); Bosnian version. Its articles are numbered 1 and 3, with no čl. 2, in the "
        "Bosnian and Croatian versions. The new čl. 2 numbers its paragraphs '(1)', '(2)' where the rest of the act numbers none, and no longer says that detention units are of the closed type.",
        "Kept as printed: 'dragocijenosti' (čl. 13, 90), 'vrijedost' (čl. 40), 'na može' (čl. 42), 'liječnju' (čl. 49), 'staražar' (čl. 63); energy "
        "values in 'J.' (čl. 38, 41, 42), by their size kilojoules; čl. 32 names 'osoba iz stava 1. člana 31.', the doctor.",
        LISTS.format("57/03, 104/24, and no other act amending or repealing it. The matches included KUĆNO, PRITVOR."),
        POSITION,
    ],
    "monitoring": [
        "Bylaw of the Federal Minister of Justice under čl. 91b of the Zakon o izvršenju krivičnih sankcija u FBiH, of 29. 12. 2011, Službene novine "
        "Federacije BiH 11/12 (8. 2. 2012), in force on the eighth day after publication (čl. 18): house imprisonment, leave outside the prison and "
        "conditional release. House detention during criminal procedure has its own rulebook, 92/21 with 24/25, with no text found (MH-2829).",
        PRISON + "It leaves out the preamble and the signature. The Croatian version on the gazette's pages 5-6 (pravosudje.ba, file 126372) "
        "was compared article by article: the same articles, paragraphs, numbers and citations.",
        "Kept as printed: 'podatake' (čl. 6). Čl. 5 st. 3 names 'lica iz stava 1. ovog člana', but st. 1 names no person (the Croatian version is the "
        "same); the authorised expert is in čl. 4 st. 1.",
        LISTS.format("11/12 and no act amending or repealing it."),
        POSITION,
    ],
}
