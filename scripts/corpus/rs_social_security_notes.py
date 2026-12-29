"""Notes for meta.json of the acts rs_social_security.py builds (MH-3041)."""
FUNDS = "zakon-o-dobrovoljnim-penzijskim-fondovima-i-penzijskim-planovima"
LISTS = ("Amendments: the act lists of Službeni glasnik Republike Srpske {} to 2026 (gazette_toc.py, read 2026-12-29) name no {}. "
         "Issues without a conclusive list: {}.")
LATE = "2018/055, 110, 2020/113, 2021/003, 2022/116, 2024/074, 104"
INSTITUTE = "the gazette pages the Institute for Social Protection of RS posts (zszrs.org), text layer"
LATIN = "Latin letters typed inside Cyrillic words are read as Cyrillic."

PUBLISHED = {
    "zakon-o-socijalnoj-karti": ("62/25", "2025-07-18"),
    FUNDS: ("13/09", "2009-02-24"),
    "pravilnik-o-hraniteljstvu": ("27/14", "2014-04-11"),
    "pravilnik-o-samostalnom-obavljanju-poslova-socijalne-zastite": ("90/17", "2017-10-02"),
}
NOTES = {
    "zakon-o-socijalnoj-karti": [
        "Law of the National Assembly of 3 July 2025 (Broj: 02/1-021-841/25), Službeni glasnik Republike Srpske 62/25 of 18 July 2025, in force on 1 January 2026 (čl. 27).",
        f"Text: one gazette issue, no amendment; {INSTITUTE}. The masthead of the issue, which stands between čl. 6 and čl. 7 on the page, is left out. {LATIN}",
        LISTS.format("2025", "amending act", "none"),
        "The rulebook of čl. 7 st. 6, 'Правилник о техничким условима за успостављање и вођење Социјалне карте', is in the act list of 115/26 (4 December 2026). Its text was not found on a free official site.",
        "čl. 3: 'je' in Latin letters is read as 'је', and 'социјалноекономског', broken at the hyphen on the page, as 'социјално-економског' (as in čl. 2 and 5); so is 'борачко-инвалидске'.",
        "Kept as printed: 'дугих субјеката заштите' (čl. 14 st. 1 tač. 6), 'из члана 7. става 1.' (čl. 18 st. 2), 'електронском евиденцијом' without a verb in čl. 19 st. 1 tač. 13.",
    ],
    FUNDS: [
        "Not an official consolidated text: none was found. The text is the Zakon o dobrovoljnim penzijskim fondovima i penzijskim planovima, 13/09 (24 February 2009; čl. 99: in force on the eighth day, applied six months later), with 107/19 "
        "(19 December 2019) and 100/25 (18 November 2025), each in force on the eighth day after publication, applied by hand-written edits (MH-3041).",
        "Sources: the files of the Insurance Agency of RS (azors.rs.ba). Those of 13/09 and 107/19 are the Agency's own copies with a text layer, not gazette pages, and were not compared with the gazette. 100/25 is a scan of gazette pages 25-29, "
        "transcribed from renderings.",
        "100/25 čl. 10 replaces in čl. 42 st. 1 tač. i) the words 'OECD-а, Европске уније и CEFT-е', which that item does not print in the Agency's copy ('хартије од вриједности земаља OECD-а,'). Read as replacing 'OECD-а,' by 'Европске уније, OECD и CEFTA,'. "
        "A finding on this item needs the gazette page of 13/09.",
        "100/25 čl. 23 is not part of this text: proceedings for licences and consents begun before 100/25 entered into force end under 13/09 and 107/19. 'Овог закона' in čl. 98a and 98b, which 100/25 added, counts from the entry into force of 100/25 in its "
        "context, though the words do not say so.",
        "čl. 93 was deleted by 107/19 čl. 4 without renumbering.",
        LISTS.format("2009", "other amending act (107/19 and 100/25 only)", "2010/045, 048, 051, 130, 2012/050, 080, 108, 2014/039, 105, 2016/075, 099, " + LATE) + " 100/25 čl. 1 itself cites 13/09 and 107/19.",
        "Bylaws of the Agency on voluntary pension funds (azors.rs.ba, 2009 to 2026) are not in corpus/.",
        LATIN,
    ],
    "pravilnik-o-hraniteljstvu": [
        "Bylaw of the Minister of Health and Social Protection of 24 March 2014 (Broj: 11/05-020-4/14) under čl. 46 st. 2 of the Zakon o socijalnoj zaštiti, Službeni glasnik Republike Srpske 27/14 of 11 April 2014, in force on the eighth day (čl. 25).",
        f"Text: one gazette issue; {INSTITUTE}. {LATIN} Prilog 1 (the training programme, čl. 9) is an entry; Prilog 2, the form of the certificate, is not ingested.",
        "Prilog 2 cites 'члана 13. став 2. Правилника о хранитељству' as the basis of the certificate; čl. 13 has no paragraph 2 and čl. 10 st. 2 is the provision on it. The form also limits the certificate to four years, which no article does.",
        LISTS.format("2014", "amending act", "2014/039, 105, 2016/075, 099, " + LATE),
    ],
    "pravilnik-o-samostalnom-obavljanju-poslova-socijalne-zastite": [
        "Bylaw of the Minister of Health and Social Protection of 27 July 2017 (Broj: 11/05-02-25/17) under čl. 125 st. 5 of the Zakon o socijalnoj zaštiti, Službeni glasnik Republike Srpske 90/17 of 2 October 2017, in force on the eighth day (čl. 10).",
        f"Text: one gazette issue; {INSTITUTE}, which drops spaces between words. The spaces are restored in scripts/corpus/transcribed/; the recipe checks that every letter, digit and mark is the PDF's. {LATIN} The forms (Prilog 1 to 3) are not ingested.",
        "Kept as printed: 'из става 1. овог правилника' (čl. 7 st. 2 and 4), 'о престанку одобрење за рад' (čl. 8 tač. 10).",
        LISTS.format("2017", "amending act", LATE),
        "The same page has the minister's decision on the costs of the procedure (300 KM), not ingested.",
    ],
}
