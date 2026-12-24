"""Notes of the state law on citizenship and the rulebook on the guarantee of citizenship (state_citizenship.py, MH-1405)."""

PAGE = ("Source: the act page of sluzbenilist.ba (free HTML, Bosnian edition). Every line was looked up, whitespace, dashes and quotation "
        "marks removed, in the free PDF of the whole issue and found there. ")
CHECK = ("Amendments: the act lists of Službeni glasnik BiH {}–2026 (gazette_toc.py --gazette bih --match DRZAVLJANST, 2026-12-24) list no "
         "{}; issues whose page lists no act and whose PDF was not conclusive are not covered (corpus/sources/state--registers-and-travel.md, "
         "MH-1405).")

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
        PAGE + "The form of the guarantee (annex) is not on the act page and is left out; čl. 6 st. 1 lists its elements.",
        "It cites the law by the article numbers before the consolidated text 22/16: čl. 11a is now čl. 12 (stateless persons, refugees), čl. 12 "
        "čl. 13 (returned emigrants), čl. 12a čl. 14, čl. 13 čl. 15 (special benefit), čl. 9 tač. 6 čl. 9 st. 1 tač. f, čl. 10 tač. 2 čl. 10 tač. b.",
        "Kept as published: čl. 2 st. 3 speaks of the foreigner 'iz člana 2. stav 1. Pravilnika', while the foreigner is named in čl. 3 st. 1.",
        CHECK.format("2014", "act that amends or repeals this one"),
    ],
}
