"""Notes of the acts that cantonal_weapons_order_2.py ingests (MH-1649); the recipe adds the notes on the text."""

EDIT_NOTE = ("Each edit is in scripts/corpus/amendments/ and was checked against the amending act: every inserted text was "
             "found word for word in it, except where a note here says otherwise.")
SBK_CHECK = ("Amendment check (2026-12-25): the canton's registers of acts for 2016 and 2020 to 2025, and the text of 104 "
             "issue files of 2013 to 2019 and of 2026 (to 13/26), were searched for the law's title.")
HBZ_CHECK = ("Amendment check (2026-12-25): the text of the free issues of 2017 to 10/25 was searched for the law's title, and a web "
             "search and the Assembly's archived papers of 2026 named no amendment. Not searched: the issues of 2026 "
             "(subscription).")

NOTES = {
    "sw": [
        "No consolidated text: the law as published in 12/14 (item 426, Broj: 01-02-326/14; in force on the eighth day "
        "after publication, applied from six months later, čl. 86) with the Zakon o izmjenama 9/15 (item 351, Broj: "
        "01-02-352/15) and the Zakon o izmjenama i dopunama 10/22 of 28. 10. 2022 (item 792, Broj: 01-02-989/22) applied. "
        + EDIT_NOTE + " The masthead of 12/14 gives 'oktobra 2014.' with no day, so `published` is left out.",
        "Source: 12/14 and 9/15 are whole issues, Bosnian edition, on the Government's site (sbk-ksb.gov.ba); 10/22 is the "
        "Ministry of Interior's file, read from the Wayback Machine because the Ministry's site (mupsbk-ksb.gov.ba) answers "
        "with a challenge page. The file of 10/14 on the Government's site also holds a text of this law, with no item "
        "number and other wording; the amending laws cite 12/14, so 10/14 was not used. " + SBK_CHECK + " No later "
        "amendment was found.",
        "10/22 has provisions of its own that are not part of this text: čl. 18 (amnesty: whoever holds an unregistered "
        "category B weapon hands it in and applies for registration, without proof of its origin), čl. 19 (pending "
        "proceedings end under the earlier text).",
        "References that 10/22 did not adjust: it replaced čl. 3 and 7 and deleted čl. 4, but čl. 8 st. (1), 27 st. (9) and "
        "(10), 69 and others still cite the earlier st. and tačke of čl. 7; it deleted čl. 5 st. (3) on the register of "
        "sniper sights, and čl. 73 st. (2) still names the 'snajper'. čl. 65: 10/22 adds st. (2); the first paragraph has "
        "no printed number.",
        "It ended the law 11/02, 8/05 (čl. 85).",
        "One letter corrected: in 10/22 čl. 12 the text layer has a Cyrillic 'о' in 'o onesposobljavanju vatrenog oružja' "
        "(here čl. 29 st. (11)).",
    ],
    "so": [
        "As the Ministry of Interior posted it (Croatian edition; Broj: 01-02-77/2010 of 9. 2. 2010, adopted at the sessions "
        "of 29. 1. and 3. 2. 2010; in force on the eighth day after publication, čl. 20). The file does not name the issue: "
        "the number 3/10 is the one a paper on the courts' site cites (portalfo2.pravosudje.ba, vijest/download/118813, "
        "'Službene novine KSB/SBK br. 3/10'). The issue itself was not read and its day is unknown, so `published` is left "
        "out.",
        "Source: the file was read from the Wayback Machine (capture of 9. 9. 2018), because the Ministry's site "
        "(mupsbk-ksb.gov.ba) answers with a challenge page. " + SBK_CHECK + " No amendment was found, and the Ministry's "
        "list of laws read on 2026-12-20 names none. Not searched: the issues of 2010 to 2012.",
        "It ended the law 7/00, 8/05 (čl. 19).",
        "As printed: the items of čl. 8 run c), ć), č), d), đ), dž), e); čl. 13 st. (1) has a full stop inside its list "
        "('ž). ovoga zakona'); 'se se' in čl. 15; several words with 'ć' for 'č'.",
    ],
    "ho": [
        "No consolidated text: the law as published in 6/23 (item 217, pp. 469–479; Broj: 01-02-39.2/22, adopted "
        "12. 6. 2023; in force on the eighth day after publication, čl. 49) with the correction 7/23 of 25. 8. 2023 (item "
        "301, pp. 672–674), which prints čl. 2, 31 and 40 anew: 6/23 had left out čl. 2 st. (1) c) to p) and had put čl. "
        "31 st. (3) into čl. 40.",
        "Source: the Ministry of Interior's files of the gazette pages, from the Wayback Machine (captures of 3. 4. 2025; the "
        "Ministry's and the gazette's sites answer with a challenge page): 6/23 as page images (SHA-256 "
        "dfeace13ca5e9239aa8204cbafac18864851ef5ff2c3833bba5f909497cc0f60), 7/23 as the issue with a text layer (SHA-256 "
        "5855713f3b9068656c531929ac5e3beabf9ab4c1aa391ac1b951baba2bd526c1). The text of both in scripts/corpus/transcribed/ is "
        "the text layer of the gazette's own files; it was read against the 11 page images of 6/23 and found line by line in "
        "7/23, with no difference. " + HBZ_CHECK + " Later issues cite the law as '6/23'.",
        "It ended the law 4/07 (čl. 48).",
        "As printed in the gazette, not corrected (the issue seems to have been set from a scanned draft): čl. 3 st. (1) d) "
        "'zabrana vršenja noziva HieHfnncti ili dužnosti' (read: poziva, djelatnosti ili dužnosti); čl. 6 st. (2) "
        "'iznosu od 6’ .00 do 1.200,00 KM' (the lower limit is misprinted, so not known); čl. 11 st. (2) '1.000,000 do 2.000,00 KM'; "
        "čl. 13 st. (2) 'od 1.000.000 do 2.000.00 KM'; čl. 33 st. (8) '(3) _ čianka'; čl. 42 st. (2) 'najmanje 3 Odana' "
        "(read: 30 dana, as čl. 44 'trideset dana'); čl. 44 st. (1) a run of words without spaces; čl. 35 has two "
        "paragraphs numbered (2).",
        "Paragraph numbers written '(l)' or '2)' in the text layer are read as '(1)' and '(2)', and a space is put after a "
        "paragraph's number or an item's letter where it is missing.",
    ],
    "no": [
        "As published in 9/09 of 31. 12. 2009 (item 460, pp. 27–33; Broj: 02-01-XXIII-272/09, adopted 18. 12. 2009; in "
        "force on the eighth day after publication, čl. 19). It ended the law 2/05 (čl. 18).",
        "Source: the cantonal Ministry of Interior (mup.hnzk.ba, list of laws) posts the gazette pages as a scan with no "
        "text layer, once for each edition of its site. Both files show the Bosnian text; the one under the Croatian "
        "title was transcribed. Amendment check (2026-12-25): the Ministry's list names 9/09 alone. The gazette's issues "
        "were not searched, since they are not free online.",
        "As printed: 'Malololjetniku' (čl. 2 st. (4)); 'na javnim mjesta' (čl. 5 st. (2) i)); the last paragraph of čl. 4 "
        "has no number; čl. 4 lists the ways of establishing a misdemeanour after a sentence on who imposes the "
        "sanctions; čl. 6 and 11 cite the items of čl. 5.",
    ],
}
