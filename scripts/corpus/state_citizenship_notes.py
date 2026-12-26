"""Notes of the state law on citizenship and the rulebooks issued under it (state_citizenship.py, MH-1405, MH-1415, MH-1428)."""

PAGE = ("Source: the act page of sluzbenilist.ba (free HTML, Bosnian edition). Every line was looked up, whitespace, dashes and quotation "
        "marks removed, in the free PDF of the whole issue and found there. ")
CHECK = ("Amendments: the act lists of Službeni glasnik BiH {}–2026 (gazette_toc.py --gazette bih --match DRZAVLJANST, 2026-12-24) list no "
         "{}; issues whose page lists no act and whose PDF was not conclusive are not covered (corpus/sources/state--registers-and-travel.md, "
         "MH-1405).")
CHECK_1415 = CHECK.replace("MH-1405", "MH-1415")

NOTES = {
    "zakon-o-drzavljanstvu-bosne-i-hercegovine": [
        "Text: official consolidated text ('Službeni prečišćeni tekst') established by the Parliamentary Assembly of BiH on 17 and 22 March "
        "2016 (Broj 01,02-02-1-22/15) under 87/13 čl. 24, published in Službeni glasnik BiH 22/16. čl. 50 lists the laws it comprises: 4/97 "
        "(imposed by the High Representative), 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09 and 87/13. (MH-1405)",
        PAGE + "Cyrillic letters in Latin words are written in Latin. The chapters are kept as 'part', the titles printed over one or more "
        "articles as 'section'. The enacting statement above the title is left out.",
        "The consolidated text renumbers the articles, and acts issued before it cite the earlier numbers. From 87/13, read next to the "
        "consolidated text: čl. 11a is now čl. 12, čl. 12 is čl. 13, čl. 12a is čl. 14, čl. 13 is čl. 15, čl. 14 is čl. 16, čl. 30 is čl. 31, čl. 31 "
        "is čl. 32, čl. 33 is čl. 34, čl. 33a to 33c are čl. 35 to 37, čl. 35 is čl. 39, čl. 38 is čl. 42, čl. 43a and 43b are čl. 48 and 49; "
        "points '1.', '2.' … became 'a)', 'b)' …",
        "čl. 9 st. 1 tač. f and čl. 10 tač. b name the 'bilateralni sporazum iz člana 14.'; in the consolidated text the agreement is in čl. 16, "
        "and čl. 14 is on acquiring citizenship again. The number was not changed with the renumbering. Kept as printed; the linter does not "
        "report it, as čl. 14 exists.",
        "Kept as published: čl. 13 st. 1 ends its lead-in with a full stop and its tač. b cites 'stavu (1)' for tač. a; čl. 22 st. 2 cites 'tač. a), "
        "b) i c) ovog člana' without the paragraph; čl. 32 st. 2 'nadležni moraju uputiti'; čl. 46 to 49 speak of the entry into force of "
        "the laws consolidated, not of 22/16, which has no provision on its own entry into force.",
        CHECK.format("1997", "act that amends or repeals the law after 87/13 other than this consolidated text"),
    ],
    "pravilnik-o-izdavanju-garancije-u-postupku-sticanja-drzavljanstva-bosne-i-hercegovine": [
        "Issued by the Ministry of Civil Affairs of BiH under čl. 43b, in connection with čl. 4 and 14, of the Zakon o državljanstvu Bosne i "
        "Hercegovine (corpus/state/zakon-o-drzavljanstvu-bosne-i-hercegovine); 22. 1. 2014 (Broj 06-1-30-2-197/14); in force on the first day "
        "after publication (čl. 7), 29. 1. 2014. (MH-1405)",
        PAGE.rstrip(),
        "The form of the guarantee is the entry 'Prilog'. It is not on the act page, and the PDF of the issue prints it as pictures without "
        "a text layer (pages 14 and 15, Bosnian edition): transcribed by reading, one paragraph per printed line or paragraph, '___' for a "
        "blank. Kept as printed: '/14' in the date, the rulebook called 'o izdavanju garancije i o ispunjavanju uvjeta za naturalizaciju', "
        "two full stops after 'odredbama'. The letter-spaced words 'izdaje' and 'GARANCIJU' are written together. No line of the form is for "
        "the number and date of the consent (čl. 6 st. 1 tač. c): "
        "the Ministry writes it on the guarantee itself (čl. 6 st. 2). (MH-2175)",
        "It cites the law by the article numbers before the consolidated text 22/16: čl. 11a is now čl. 12 (stateless persons, refugees), čl. 12 "
        "čl. 13 (returned emigrants), čl. 12a čl. 14, čl. 13 čl. 15 (special benefit), čl. 9 tač. 6 čl. 9 st. 1 tač. f, čl. 10 tač. 2 čl. 10 tač. b.",
        "Kept as published: čl. 2 st. 3 speaks of the foreigner 'iz člana 2. stav 1. Pravilnika', while the foreigner is named in čl. 3 st. 1.",
        CHECK.format("2014", "act that amends or repeals this one"),
    ],
    "pravilnik-o-preciziranju-dokaza-o-ispunjavanju-uvjeta-za-sticanje-drzavljanstva-bosne-i-hercegovine": [
        "Issued by the Ministry of Civil Affairs of BiH under čl. 43b (now čl. 49) of the Zakon o državljanstvu Bosne i Hercegovine "
        "(corpus/state/zakon-o-drzavljanstvu-bosne-i-hercegovine); 22. 1. 2014 (Broj 06-1-30-2-198/14); in force on the first day after "
        "publication (čl. 8), 29. 1. 2014. The directory name is shortened. (MH-1415)",
        PAGE + "One mark is corrected from it: čl. 3 tač. c ends with a semicolon, where the page prints a full stop.",
        "It cites the law by the article numbers before the consolidated text 22/16: čl. 9 st. 1 tač. 5 and 7 are now tač. e and g, čl. 11a is "
        "čl. 12 (stateless persons, refugees).",
        "Kept as published: čl. 3 prints the exemption of citizens of Srbija, Hrvatska and Crna Gora as item d) of the list of evidence, and it "
        "cites 'stava 1. ovog člana' in an article that numbers no paragraph.",
        CHECK_1415.format("2014", "act that amends or repeals this one"),
    ],
    "pravilnik-o-vodjenju-evidencija-o-sticanju-i-prestanku-drzavljanstva-bosne-i-hercegovine": [
        "Issued by the Minister of Civil Affairs of BiH under čl. 33c and 43b, in connection with čl. 33a and 33b (now čl. 37, 49, 35, 36), of the "
        "Zakon o državljanstvu Bosne i Hercegovine (corpus/state/zakon-o-drzavljanstvu-bosne-i-hercegovine); 22. 1. 2014 (Broj "
        "06-1-30-2-4773/13); in force on the first day after publication (čl. 11), 29. 1. 2014. (MH-1415)",
        PAGE,
        "It cites the law by the article numbers before the consolidated text 22/16: čl. 13 is now čl. 15 (special benefit), čl. 33a and 33b are "
        "čl. 35 and 36; čl. 23 keeps its number. LINT-00188 and LINT-00189 record that čl. 1 cites čl. 33a and 33b, which the text in force no longer "
        "has: the references were right in 2014 and were left behind by the renumbering.",
        "Kept as published: the bracket opened in čl. 10 before 'nakon donošenja Uputstva' is not closed.",
        CHECK_1415.format("2014", "act that amends or repeals this one"),
    ],
    "pravilnik-o-postupku-prijema-u-drzavljanstvo-bosne-i-hercegovine-lica-od-narocite-koristi": [
        "Issued by the Council of Ministers of BiH at its 94th session, 16. 7. 2009 (VM broj 174/09), under čl. 17 of the law on the Council of "
        "Ministers, in connection with čl. 13 (now čl. 15) of the Zakon o državljanstvu Bosne i Hercegovine; in force on the day after "
        "publication (čl. 8), 26. 8. 2009. It replaced the rulebook of the same title in 38/06 (čl. 7). The directory name is shortened. (MH-1415)",
        "Source: the copy posted by the Ministry of Internal Affairs of Kanton Sarajevo among the acts it applies (Bosnian, PDF with a text layer, "
        "headed 'Službeni glasnik BiH, broj 67/09'). It is a retyped copy, NOT compared with the gazette page: sluzbenilist.ba lists only the "
        "title for 2009 and the issue's PDF needs a subscription.",
        "The PDF prints paragraphs and list items one after another with no line break; state_citizenship.py puts the breaks back before the "
        "labels '(1)', 'a)', '1)', changing no word.",
        "A Croatian text of the rulebook with its explanatory memorandum, on a law firm's site (read as a check only, not used), agrees in "
        "substance. It adds a remark in brackets at the end of čl. 4 (evidence of no conviction and no pending criminal proceedings in the country "
        "of origin is submitted too, 'nekada je to jedan akt, ovisno od države'), worded like an editor's comment; this copy does not have it. "
        "Compare čl. 4 with the gazette page before a finding relies on that evidence not being asked for.",
        "Kept as published: 'odluka Vijeće ministara' (čl. 3 st. 4). The chapters have numbers but no titles.",
        CHECK_1415.format("2009", "act that amends or repeals this one"),
    ],
    "uputstvo-o-vodjenju-centralne-evidencije-lica-koja-su-stekla-drzavljanstvo-bih-putem-naturalizacije": [
        "Issued by the Ministry of Civil Affairs and Communications of BiH (now the Ministry of Civil Affairs) under čl. 43 of the Zakon o "
        "državljanstvu BiH (13/99); 3. 10. 2000 (Broj 01/1-764/00); in force on the day of publication (čl. 8), 27. 10. 2000. (MH-1428)",
        "Source: the copy posted by the Ministry of Internal Affairs of Kanton Sarajevo among the acts it applies (Bosnian, PDF with a text layer, "
        "headed 'Godina IV - Broj 27, Petak, 27. oktobra 2000. godine'). It is a retyped copy, NOT compared with the gazette page: "
        "sluzbenilist.ba lists only the title for 2000.",
        "The act numbers no paragraph and cites them by position ('člana 3. stav 2.').",
        "čl. 4 st. 2 names the data 'iz člana 3. stav 2. Uputstva'. čl. 3 is one sentence with a list of twelve dashes and has no second "
        "paragraph; the list is meant. Kept as printed; check it in the gazette before a finding relies on it.",
        "Kept as printed: 'koriste su u svrhe' (čl. 2 st. 2).",
        "Amendments: the act lists of Službeni glasnik BiH 2000–2026 (gazette_toc.py --gazette bih --match DRZAVLJA --match NATURALIZ --match "
        "'CENTRALN.*EVIDENC', 2026-12-24) list no act that amends or repeals this one by its title; issues whose page lists no act and whose PDF "
        "was not conclusive are not covered (corpus/sources/state--registers-and-travel.md, MH-1428). The records rulebook of 2014 "
        "(corpus/state/pravilnik-o-vodjenju-evidencija-o-sticanju-i-prestanku-drzavljanstva-bosne-i-hercegovine) sets the content of the "
        "Ministry's citizenship records and says nothing of this act.",
    ],
}
