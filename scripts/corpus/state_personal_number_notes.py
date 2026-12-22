"""The notes of the state Zakon o jedinstvenom matičnom broju (state_personal_number.py, MH-890)."""

NOTES = [
    "Law of the Parliamentary Assembly of BiH, Službeni glasnik BiH 32/01 (28. 12. 2001), in force 90 days after publication (čl. "
    "57), as amended by 63/08 (5. 8. 2008), 103/11 (27. 12. 2011), 87/13 (11. 11. 2013) and 84/15 (2. 11. 2015).",
    "Text: the Parliamentary Assembly's consolidated text (parlament.ba, lawDocumentId 2c35d62c-7a60-407a-9dc5-9dd364e05978), which "
    "calls itself 'Neslužbeni prečišćeni tekst' and says it is an unofficial text for internal use. Its footnote lists 32/01, "
    "63/08, 103/11 and 87/13. It prints the words that 63/08 deleted struck through; they are left out here "
    "(state_personal_number.py --struck prints them) and were compared with 63/08.",
    "The Zakon o dopuni 84/15 is not in the consolidated text and is not on the list of laws of the Agency for Identification "
    "Documents (IDDEEA) either; it was read in the electronic edition of Službeni glasnik BiH (sluzbenilist.ba) and applied: "
    "'Stanari' after 'Petrovo' under register number 12 (čl. 5).",
    "Two places where the consolidated text departs from 103/11 are put right by the edit list "
    "(scripts/corpus/amendments/state-zakon-o-jedinstvenom-maticnom-broju.json): čl. 23 has 'Agencija' alone, and the paragraph "
    "on the Agency's bylaw, printed at the end of čl. 54, is čl. 55 st. 3. Item 3 of čl. 15 is restored from 32/01.",
    "The numbers in each article were compared with 32/01 (IDDEEA's Croatian copy, posted under the name of the Bosnian one): "
    "they differ only where an amending act changes the article, or where the copies write out a number in words.",
    "Čl. 5 is the text of 87/13. An earlier decision of the Constitutional Court of BiH, U-3/11 (Službeni glasnik BiH 63/11), "
    "concerned čl. 5 as it stood before; it was not read for this act and is not in the corpus. The Council of Ministers' "
    "temporary decision on registration areas (47/13) preceded 87/13.",
    "The act lists of Službeni glasnik BiH 1997–2026 on sluzbenilist.ba (gazette_toc.py --gazette bih, read 2026-12-22, MH-890) "
    "list the acts above and no later amendment. "
    "Issues whose page lists no act and whose PDF was not conclusive are not covered: 2000/025; 2007/017, 025; 2013/016; "
    "2014/091; 2015/015, 047, 049, 064, 066; 2016/027, 050, 073; 2017/031, 061, 063, 065; 2018/073; 2019/018, 031, 047, "
    "049, 051, 057, 058, 067, 071; 2020/003, 005, 009, 011, 019, 037, 042, 050; 2021/037, 055, 072; 2022/002, 007, 009, "
    "020, 032, 034, 036, 048, 052, 058, 061, 063, 088; 2023/033, 067, 069, 073, 089; 2024/001, 030, 045, 076; 2025/019, "
    "027, 055, 061, 080; 2026/001, 005. "
    "The bylaws (39/02 with 2/09, 86/13, 91/13) are not in the corpus.",
    "Kept as the consolidated text prints it: a stray quotation mark in čl. 1 st. 2, 'principima iz Zakonom' (čl. 25 st. 2), "
    "'prema uputstvu Ministarstvo' (čl. 7), 'dojelu' (čl. 32), 'putem kanala' (čl. 47 st. 2), 'identifikaciona dokumenta' where "
    "103/11 has 'identifikacione dokumente', and the ministry's name written out where 63/08 has the abbreviation.",
    "The paragraphs are printed without numbers and are cited by position, as the law itself does.",
]
