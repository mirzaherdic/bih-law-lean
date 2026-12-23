"""Notes for meta.json of the acts fbih_associations_disputes.py builds (MH-996)."""

LISTS = ("The act lists of Službene novine FBiH {since}-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, read 2026-12-23, "
         "MH-996) list no amending law{more}. Issues whose page lists no act and whose PDF was not conclusive are not covered: "
         "2012/072, 2018/090, 2019/059, 061, 2022/004, 005.")

NOTES = {
    "zakon-o-udruzenjima-i-fondacijama": [
        "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 45/02 (20. 9. 2002), in force on the eighth "
        "day after publication (čl. 57). It repealed the Zakon o udruženjima građana 6/95, the Zakon o fondacijama i zakladama 16/98 "
        "and, except for the articles čl. 56 names, the Zakon o humanitarnoj djelatnosti i humanitarnim organizacijama 35/98.",
        "Text: the Government of FBiH's old register of laws (fbihvlada.gov.ba/bosanski/zakoni/2002/zakoni/47_bos.htm, Bosnian), its "
        "copy of the act as published, not a gazette page. The copy the Federal Ministry of Culture and Sports posts "
        "(fmks.gov.ba/wp-content/uploads/2013/06/67.pdf) has the same words throughout; the Croatian page (47_hrv.htm) prints the "
        "same numbers in every one of the 57 articles.",
        LISTS.format(since="2002", more=", only the authentic interpretation of čl. 52 (85/07)"),
        "Authentic interpretation of čl. 52 by the Parliament, 85/07 (28. 11. 2007), read in the same register "
        "(2007/zakoni/21bos.htm), not part of the text here: the six months of čl. 52 are not a preclusive time limit ('nije "
        "prekluzivni rok'), the association's or foundation's work does not cease when they expire, and the Federal Ministry of "
        "Justice may decide on the acts submitted later; it applies from the day čl. 52 applies.",
        "Kept as published: 'satutom' (čl. 20 st. 3), 'vodit' (čl. 26 st. 2), 'registriranog organa' (čl. 27 st. 3), 'Primjerak "
        "rješenje' (čl. 29 st. 3), 'preuzete' (čl. 24 tač. 2), 'dodjeljenja' (čl. 38 tač. 3), 'maloljetna lica' without a "
        "semicolon (čl. 25 st. 3 tač. 1). 'Federacija' is defined twice (čl. 1, čl. 3 st. 2).",
        "References kept as published that seem to name the article before the one meant: čl. 44 st. 1 tač. 2 and 3 cite čl. 50 for the "
        "misdemeanour penalties, which are in čl. 51; čl. 48 cites čl. 46 for the supervision, which is in čl. 47.",
    ],
    "zakon-o-upravnim-sporovima": [
        "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 9/05 (16. 2. 2005), in force on the eighth day "
        "after publication and applied after 30 days from its entry into force (čl. 78). It repealed the Zakon o upravnim sporovima "
        "2/98 and 8/00 (čl. 77).",
        "Text: the Government of FBiH's old register of laws (fbihvlada.gov.ba/bosanski/zakoni/2005/zakoni/3bos.htm, Bosnian), its copy "
        "of the act as published, not a gazette page. The Croatian page (3hrv.htm) prints the same numbers in every one of the 78 "
        "articles. No gazette page was read: the copy search engines list on propisi.ks.gov.ba "
        "(zakon_o_upr.sporovima_9.05.pdf) returned 404.",
        LISTS.format(since="2005", more=""),
        "The register's pages, Bosnian and Croatian, print the items of the lists in čl. 11, 12, 25, 47, 50 and 73 with bullets ('•'), but "
        "the law cites them by number ('tač. 2) i 3) stava 1.' in čl. 11 st. 2, 'tač. 1) i 5).' in čl. 47 st. 2, 'tač. 2), 3) i 4)' in "
        "čl. 48 st. 2), so the gazette most likely numbers them 1), 2), … The bullets are kept as the source prints them; the numbers "
        "were not read.",
        "Kept as published: 'što ako' (čl. 12, second item), 'akoj e' (čl. 12, fourth item), 'da je akt … nije' (čl. 25, second item), "
        "'rješiti' (čl. 33), 'disiplinski' (čl. 36), 'prisutvuju' (čl. 28), 'nejavnog rje š avanja sjednice' (čl. 29), 'slobodnom "
        "primjenom' (čl. 61 st. 2), double full stop at the end of čl. 2.",
    ],
}
