"""The `notes` and `repealed` of meta.json for the four acts rs_elections.py builds (MH-2870)."""

_UNREAD = ("Issues whose act list was not conclusive: 2002/001, 021, 029; 2003/004, 025, 046, 072; 2004/079; 2006/048, 055, 080, 089, 096, 114; "
           "2007/021, 025, 033; 2008/050, 058, 082, 109, 119; 2010/045, 048, 051, 130; 2012/050, 080, 108; 2014/039, 105; 2016/075, 099; "
           "2018/055, 110; 2020/113; 2021/003; 2022/116; 2024/074, 104 (those after the act's own issue matter).")
_ADOPTED = ("Text: the National Assembly's adopted text (narodnaskupstinars.net, Cyrillic, read in the Internet Archive because the site refused "
            "connections on 2026-12-29), not the gazette page, which was not found. Its Latin copy was read too. Quotation marks are "
            "written as straight ones; Latin look-alike letters inside Cyrillic words are read as Cyrillic.")
_REGISTER = "the Constitutional Court of BiH's register of RS general acts (opci-akti-institucija-rs-bs_1793622859.pdf, ustavnisud.ba)"

_REFERENDUM = {"by": "Ustavni sud BiH, U-13/24, 27. 3. 2025",
               "footnote": "U skladu sa članom 61. stav (1) Pravila Ustavnog suda Bosne i Hercegovine i čl. I/2. i III/3.b) Ustava Bosne i "
                           "Hercegovine, odredbe člana 22. stav (5), člana 24. stav (4), člana 26. i člana 30. Zakona o referendumu i građanskoj "
                           "inicijativi Republike Srpske („Službeni glasnik RS“ broj 61/24) stavljaju se van snage i prestaju važiti od dana "
                           "objavljivanja u „Službenom glasniku Republike Srpske“ („Službeni glasnik RS“ broj 61/24)."}
_IMMUNITY = {"by": "Ustavni sud BiH, U-14/24, 14. 11. 2024",
             "footnote": "U skladu sa članom 61. stav (3) Pravila Ustavnog suda, član 3. stav 2. Zakona o imunitetu Republike Srpske („Službeni glasnik "
                         "Republike Srpske“ broj 39/24) u odnosu na riječ „krivično“ i čl. 6. i 7. Zakona o imunitetu Republike Srpske („Službeni "
                         "glasnik Republike Srpske“ broj 39/24) prestaju važiti narednog dana od dana objavljivanja odluke Ustavnog suda Bosne i "
                         "Hercegovine u „Službenom glasniku Bosne i Hercegovine“."}
_COUNCILS = {"by": "101/04 čl. 168", "kind": "act",
             "footnote": "Даном ступања на снагу овог закона престаје да важи Закон о локалној самоуправи („Службени гласник Републике Српске“, број 35/99, "
                         "20/01 и 51/01), и прописи донесени на основу овог закона и одредбе чланова 54. до 62. Изборног закона Републике Српске "
                         "(„Службени гласник Републике Српске“, број 34/02 и 35/03)."}
REPEALED = {
    "izborni-zakon-republike-srpske": {f"čl. {n}": _COUNCILS for n in range(54, 63)},
    "zakon-o-referendumu-i-gradjanskoj-inicijativi": {"čl. 26": _REFERENDUM, "čl. 30": _REFERENDUM},
    "zakon-o-imunitetu-republike-srpske": {"čl. 6": _IMMUNITY, "čl. 7": _IMMUNITY},
}
NOTES = {
    "izborni-zakon-republike-srpske": [
        "Law of the National Assembly of Republika Srpska, adopted on 30 May 2002 (Broj: 01-439/02), Službeni glasnik Republike Srpske 34/02 of 18 June 2002, in force on the eighth day after publication (čl. 68).",
        "Not an official consolidated text: 34/02 with seven amending laws applied by hand-written edits (scripts/corpus/amendments/rs-izborni-zakon-republike-srpske.json, scripts/corpus/rs_elections.py): 35/03 (17 May 2003), 24/04 (12 March 2004), 19/05 (4 March 2005, in force on the day of publication), 24/12 (19 March 2012), 109/12 (27 November 2012), 45/18 (24 May 2018) and 18/20 (4 March 2020). 45/18 and 18/20 name every law before them, so none is missing between them.",
        "Source of 34/02 to 109/12: a scan of the gazette pages that the Central Election Commission of BiH posts (izbori.ba), without a text layer, transcribed by eye (scripts/corpus/transcribed/). 45/18 and 18/20: the National Assembly's adopted texts (read in the Internet Archive); their gazette pages were not found.",
        "Validity: 61/24 čl. 244 said that this law ends when that law enters into force (published 9 July 2024). The Constitutional Court of BiH, U-12/24 of 19 September 2024 (read), put 61/24 out of force as a whole, ending 'od dana objavljivanja' in Službeni glasnik RS 61/24, so before its eighth day. The Court says nothing of this law. Reading (not a holding): čl. 244 ended with the rest of 61/24 before it could take effect, so this law did not cease and stands as it read on 8 July 2024.",
        "Constitutional Court of BiH, U-4/12 of 26 May 2012 (RS 94/12): čl. 4 st. 1 t. 1 and čl. 6 st. 1 and 3 of 24/12 (čl. 13 t. 1, čl. 18 t. 2 and 10 of this law) were contrary to the Constitution of BiH. 109/12 deleted all three, which are kept as '(брисано)', and added čl. 18 t. 9а.",
        "čl. 54 to 62 (council of the local community) were repealed by čl. 168 of the law on local self-government 101/04, applied from 1 January 2005 (its čl. 171; adopted text of 11 November 2004 read). 24/12 added a new chapter VII with čl. 53a to 53g; 24/12 does not mention the earlier repeal and lists only 34/02, 35/03, 24/04 and 19/05. 101/04 itself was repealed by 97/16.",
        "Compared word by word with the consolidation the municipality of Vlasenica posts (to 18/20): it agrees except for its typing errors, its footnotes and titles; it too notes that čl. 54 to 62 ceased.",
        "45/18 replaces points 1, 5, 6, 7 and 9 of čl. 39 st. 1 by the list of municipalities alone. The sentence with the number of deputies of each unit ('Ова изборна јединица бира …') is read as standing unchanged after it.",
        "24/12 čl. 2 replaces 'Изборна комисија Босне и Херцеговине' in the whole law in the right case (17 places). čl. 16 t. 3 prints 'Изборне комисије БиХ', other words, and is left; so are 'Изборном закону БиХ' and the like.",
        "34/02 prints under čl. 11, 13, 33, 37, 38 and 49 footnotes that quote the then Election Law of BiH (čl. 1.6, 1.7, 2.2, 2.12, 2.21, 9.6, 9.7, 9.11, 12.5, 12.10, 14.10). They and their asterisks are left out: they are not provisions of this law and the state law has changed since.",
        "Paragraphs are not numbered; each is one entry with its points. In čl. 39 all nine units are st. 1, as 45/18 cites them. 34/02 is in ekavian, the amending laws in ijekavian.",
        "References and wording left behind: čl. 1 'Већа народа' and 'савета месне заједнице'; čl. 28 st. 5 t. 3 'потписа бирача уписаних у Централни бирачки списак регистрованих бирача' (24/12 adds without deleting) and t. 4 still 'регистрованих бирача'; čl. 53 applies čl. 50 (delegation of councillors) to the election of the president of the city assembly; čl. 52 still governs recall of the mayor by the city assembly beside čl. 48 and 51; čl. 35 st. 3 'из става 2' without a point.",
        "Kept as printed: 'гасачких' (čl. 18 t. 9), 'једници' (čl. 32), 'одобрника' (čl. 35), 'најмање једна укупном броју' (čl. 32), 'изборим' (čl. 38), 'Расподјела' (čl. 36), 'захтјеву' (čl. 63).",
        "Amendments: the act lists of Službeni glasnik Republike Srpske 2002 to 124/26 (gazette_toc.py --gazette rs, read 2026-12-29) name no other amending law. " + _UNREAD,
    ],
    "zakon-o-referendumu-i-gradjanskoj-inicijativi": [
        "Law of the National Assembly of Republika Srpska, adopted on 19 April 2024 (Broj: 02/1-021-448/24), Službeni glasnik Republike Srpske 61/24 of 9 July 2024, in force on the eighth day after publication (čl. 78). It ended the law of the same name, 42/10 with the correction 46/10 (čl. 77), which is not ingested (its adopted text is at the National Assembly).",
        _ADOPTED,
        "Constitutional Court of BiH, U-13/24 of 27 March 2025: čl. 22 st. 5, čl. 24 st. 4, čl. 26 and čl. 30 are contrary to čl. I/2 and III/3.b) of the Constitution of BiH, put out of force and ended 'od dana objavljivanja' of the law in Službeni glasnik RS 61/24, so from the start. They are taken out by edits (scripts/corpus/amendments/). The operative part was read in " + _REGISTER + "; the reasons were not found.",
        "The rest of the law still rests on what was struck: čl. 75 st. 1 t. 4 and 7 order by-laws under čl. 22 st. 5 and čl. 30, t. 5 and 6 a rulebook on matters of čl. 24 st. 2 and 3, which the struck st. 4 had ordered.",
        "Amendments: the act lists of Službeni glasnik Republike Srpske 61/24 to 124/26 (gazette_toc.py --gazette rs, read 2026-12-29) name no amending law. " + _UNREAD,
        "Kept as in the source: 'изјашњава' (čl. 31), 'сровођења' (čl. 6), 'кривичнишх' (čl. 6), 'општинска комисија изборна комисија' (čl. 43 st. 4), 'потисати' (čl. 44), spaces inside brackets in čl. 73. čl. 73 st. 2 t. 2 has no mark at its end. čl. 4 st. 1 and 2 'Уставом' and 'уставом'.",
    ],
    "zakon-o-imunitetu-republike-srpske": [
        "Law of the National Assembly of Republika Srpska, adopted on 19 April 2024 (Broj: 02/1-021-449/24), Službeni glasnik Republike Srpske 39/24 of 30 April 2024, in force on the eighth day after publication (čl. 9). It ended the immunity law 69/02 (čl. 8), a decision of the High Representative.",
        _ADOPTED + " The Constitutional Court quotes čl. 3 to 7 in U-14/24; the wording is the same.",
        "Constitutional Court of BiH, U-14/24 of 14 November 2024 (read): čl. 3 st. 2 as to the word 'krivično' and čl. 6 and 7 are contrary to čl. I/2 and III/3.b) of the Constitution of BiH and end on the day after the decision is published in Službeni glasnik BiH (that issue was not established). čl. 4 is in conformity. The edit takes out 'кривично или': with the one word gone, the conjunction has nothing to join. čl. 3 st. 1 (deputies and delegates) keeps criminal immunity.",
        "Since čl. 6 and 7 ended, no provision says who decides a plea of immunity under čl. 5. Before the decision čl. 6 and 7 gave it to the Constitutional Court of Republika Srpska as a preliminary question.",
        "Amendments: the act lists of Službeni glasnik Republike Srpske 39/24 to 124/26 (gazette_toc.py --gazette rs, read 2026-12-29) name no amending law. " + _UNREAD,
    ],
    "zakon-o-finansiranju-politickih-stranaka-iz-budzeta-republike-grada-i-opstine": [
        "Law of the National Assembly of Republika Srpska, adopted on 4 July 2008 (Broj: 01-1140/08), Službeni glasnik Republike Srpske 65/08 of 15 July 2008, in force on the eighth day after publication (čl. 14). It ended the law 17/00 and 62/04 (čl. 13).",
        _ADOPTED,
        "Validity: the law on financing of political organisations 45/25 (30 May 2025), čl. 16, said that this law ends when 45/25 enters into force. The Constitutional Court of BiH suspended 45/25 by an interim measure of 9 December 2025 (U-35/25, read) and on 26 March 2026 put it out of force as a whole, ending 'od dana objavljivanja' in Službeni glasnik RS 45/25 (operative part read in " + _REGISTER + "; the reasons were not found). The Court's operative part says nothing of this law. Reading (not a holding): čl. 16 of 45/25 ended with the rest before it could take effect, so this law did not cease.",
        "Amendments: one gazette issue, no amendment in the act lists to 124/26 (gazette_toc.py --gazette rs, 2008 to 2026, read 2026-12-29). " + _UNREAD,
        "čl. 5, 7 and 9 number their paragraphs; the other articles do not. Kept as in the source: 'обезбјеђију' (čl. 4), 'локлане' (čl. 9), 'шаље' (čl. 8), 'до 10-ог у мјесецу' (čl. 7), 'број 17/00 и 62/04' (čl. 13).",
    ],
}
