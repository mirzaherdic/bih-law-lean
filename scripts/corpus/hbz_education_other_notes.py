"""Notes for meta.json of the five Kanton 10 acts of MH-827 (scripts/corpus/hbz_education_other.py): what each act is,
the printing slips kept, what was left out, and the amendment check they share."""

PRE = "zakon-o-predskolskom-odgoju-i-obrazovanju"
ODR = "zakon-o-obrazovanju-odraslih"
NOS = "zakon-o-nostrifikaciji-i-ekvivalenciji-obrazovnih-isprava"
INS = "zakon-o-prosvjetnoj-inspekciji"
ZNA = "zakon-o-znanstvenoistrazivackoj-djelatnosti"

NOTES = {
    PRE: [
        "As published in 8/09 (Narodne novine Hercegbosanske županije of 23. 10. 2009, item 167, pp. 287–299; Assembly "
        "session of 13. 10. 2009, Broj: 01-02-36.2/09, Tomislavgrad, 14. 10. 2009); in force on the eighth day after "
        "publication. Čl. 81 ends the canton's earlier law of 5/99.",
        "Printing slips kept: 'manjima', 'izraduju', 'odgojnoobrazovne', 'rasporeduje', 'utvrduje', 'četri', 'propIsom', "
        "'osnovnioj', 'stručnopedagoških', 'dana-.stupanja' and 'odgojitelj i koji' (čl. 77), 'članka 30,', 'osigurava;' "
        "(čl. 66), 'Upravni odbor' for the Upravno vijeće (čl. 47, 50, 56). Paragraph numbers are printed only in čl. 49 "
        "and 56 and before the second paragraph of čl. 61. Čl. 78 cites čl. 12 for the Standards, which čl. 7 provides "
        "for.",
        "Later issues cite this law wrongly as '6/09' (6/15, 8/17, 3/22, 1/24, 3/24) and '9/09' (4/18); 5/10 and 5/22 "
        "cite 8/09. The archive's file named 7/09 holds issue 8/09.",
    ],
    ODR: [
        "As published in 1/17 (Narodne novine Hercegbosanske županije of 31. 1. 2017, item 1, pp. 2–11; Broj: "
        "01-02-60.2/16 of 5. 12. 2016).",
        "The text layer keeps slips the page shows, kept here: 'điferenckanim', 'zanimanje^adi', 'obavijanje', "
        "'instimcionalnim', 'peneloške', 'prostome', 'odraslihdonosi', 'donosiorganizator', 'osnivačŽupanija', "
        "'obrazovanjaodraslih', 'Organizatoriobrarovanjaodraslih', 'plaće ih bez', 'plaćekoju', 'predmetimai', "
        "'ispunjavaja', 'uskladu', 'izviješće', '(IH.)', '(TV.)', 'EVDIENCIJE', 'FINACIRANJE', a stray '~' (čl. 3 b)). "
        "Čl. 2 prints item l) as '1)'. The paragraph label printed '(l)' in čl. 22 and 42 is read as (1). The second "
        "paragraph of čl. 21 has no number.",
        "Čl. 41 ends čl. 75 and 76 of the Zakon o osnovnom školstvu and čl. 46–49 of the Zakon o srednjem školstvu "
        "(12/04, 12/08). 12/08 had renumbered čl. 16–119 of the secondary law as 15–118, so its adult education section "
        "is čl. 45–48 and čl. 49 is the school's statute: read literally the repeal leaves čl. 45 and takes the statute "
        "article. The two school laws in corpus/canton-10/ apply it as printed (MH-882).",
    ],
    NOS: [
        "No consolidated text: the base is 11/06 (Narodne novine Hercegbosanske županije of 16. 10. 2006, item 239, "
        "pp. 334–338; Assembly session of 29. 9. 2006, Broj: 01-02-39.4/06 of 10. 10. 2006); the Zakon o izmjenama i "
        "dopunama 5/09 (29. 6. 2009, item 86, pp. 154–155, Broj: 01-02-16.2/09 of 16. 6. 2009; in force on publication) "
        "was applied by scripts/corpus/amend.py from scripts/corpus/amendments/canton-10-" + NOS + ".json, the inserted "
        "text checked against the amending law's text layer. Its own final article, printed 'Članak 11.', is not applied.",
        "Printing slips kept: 'uređaju', 'članka I.' (čl. 7), 'stečen obrazovne', 'kojime', 'ođređenih', 'Dunske', "
        "'nostrifakacije', 'nostrifiksciju', 'nostrifikaciju ekvivalenciju' (čl. 27, from 5/09). Čl. 24 st. 2 cites "
        "its own article.",
    ],
    INS: [
        "No consolidated text: the base is 9/14 (Narodne novine Hercegbosanske županije of 27. 6. 2014, item 203, "
        "pp. 671–681, Broj: 01-02-37.2/14 of 13. 6. 2014); the Zakon o izmjenama i dopunama 10/26 (18. 8. 2026, "
        "pp. 1056–1057, Broj: 01-02-40.2/26 of 7. 8. 2026; in force 26. 8. 2026) was applied by scripts/corpus/amend.py "
        "from scripts/corpus/amendments/canton-10-" + INS + ".json. The Ministry posts 10/26 as page images: its text was "
        "transcribed by hand (scripts/corpus/transcribed/canton-10-zakon-o-izmjenama-i-dopunama-zakona-o-prosvjetnoj-"
        "inspekciji-10-26.txt). Its čl. 7 is its own final article.",
        "Čl. 10: the former st. (11) of 9/14 ran on, with no full stop, into sentences on starting proceedings; the "
        "replacement by 10/26 (as st. (10)) is read as replacing the whole paragraph, those sentences included. The new "
        "st. (11) has a second paragraph without a number. Paragraph numbers 10/26 implies but does not print in its "
        "quoted texts were added.",
        "Printing slips kept: 'neostvaruju', 'daje učinjeno', 'daje zasnovao', 'iako se ne primjenjuju', "
        "'odgojno-obrazovanog'; from 10/26 'se može se izjaviti', 'rada!', no full stop at the end of čl. 24 st. 1. The "
        "list of čl. 17 st. 2 starts at b). Čl. 15 prints no number before its first paragraph and '(2)' inside item b).",
    ],
    ZNA: [
        "As published in 5/99 (Narodne novine Hercegbosanske županije of 10. 5. 1999, item 42, pp. 156–162, Broj: "
        "01-02-22-3/99 of 4. 5. 1999; promulgated by the decision in item 41, Broj: 02-81/99 of 5. 5. 1999).",
        "Printing slips kept: 'ZNANSTVENOISTRAČKE' (title of division II), 'Zanstvenoistraživačku', 'Uvjeli', "
        "'nanjmanje', 'ocijenu', 'monografje', 'odgovrajuće', 'namjenjana', 'pribavljano'. Hyphens left inside lines by "
        "an earlier typesetting were removed (listed in the recipe's 'inline'). Čl. 46 cites čl. 13 st. 3 and čl. 36 "
        "st. 2, which do not exist.",
        "No later issue of the archive cites this law, and no act repealing it was found.",
    ],
}

AMENDMENT_CHECK = (
    "Amendment check (MH-827, 2026-12-22): the 346 files of the Government's gazette archive for 1996–2025 "
    "(vladahbz.com/narodne-novine) were searched in their text for acts amending, correcting or repealing the five laws "
    "of MH-827: only 5/09 (recognition) and 10/26 (education inspection, posted by the Ministry) were found. Seventeen "
    "issues have no text layer: for sixteen (13–15/99, 1–3/2001, 10–13/2001, 7/2002, 15/2003, 5/2005, 2/2006, 3/2010, "
    "8/2010) the first page of the list of contents was read as an image and lists no such act; some lists continue on "
    "a second page, not read; 1/99 was not read (it predates all five). Issue 7/09 was not seen (the archive's file of "
    "that name holds 8/09). The issues of 2026 need a subscription: apart from 10/26 they were not searched.")
