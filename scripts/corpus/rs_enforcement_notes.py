"""The notes of corpus/rs/zakon-o-izvrsnom-postupku/meta.json (rs_enforcement.py, MH-2617)."""

NOTES = [
    "Law of the National Assembly of Republika Srpska, adopted on 28 May 2003 (Broj 01-450/03), Službeni glasnik RS 59/03 of 18 July 2003, "
    "in force since 1 August 2003 (čl. 233). It ended the Zakon o izvršnom postupku of the SFRY as amended in RS (čl. 232).",
    "Not an official consolidated text: none was found on a free official site. The text is 59/03 with nine amending laws applied by "
    "hand-written edits (scripts/corpus/amendments/rs-zakon-o-izvrsnom-postupku.json, scripts/corpus/rs_enforcement.py): 85/03 (23 October "
    "2003), 64/05 (7 July 2005), 118/07 (29 December 2007), 29/10 (9 April 2010), 57/12 (20 June 2012), 67/13 (8 August 2013), 98/14 "
    "(6 November 2014), 66/18 (17 July 2018) and 119/26 (11 December 2026).",
    "Source of 59/03 to 66/18: the gazette pages in one PDF of the Republic Administration for Geodetic and Property Affairs (rgurs.org, "
    "Internet Archive, 14 March 2023; 39 pages). 59/03 is Cyrillic in a YU font (scripts/corpus/yu_font.py). The masthead of the first page, "
    "which the text layer puts inside čl. 6, is left out. Titles the text layer joins to the paragraph above were put back above their "
    "articles (chapters XII and XXII, section 7 before čl. 108, the titles of čl. 174 and 197).",
    "57/12, 67/13 and 66/18 were also compared, letter by letter, with the National Assembly's adopted texts; the gazette's wording is used. "
    "It numbers the paragraphs of čl. 29a, 29b and 29v, which the adopted text of 57/12 does not. The page of 57/12 splits words into "
    "syllables; the word breaks are those of the adopted text. 67/13 and 66/18 type some Cyrillic words with Latin look-alike letters, read as Cyrillic.",
    "119/26 was read only in the National Assembly's adopted Latin text (2 December 2026, Broj 02/1-021-1384/26), written here in Cyrillic; "
    "its gazette page was not found. It is in force from the day after publication (its čl. 2). The act list of 119/26 also names a decision "
    "on its early entry into force and one on the general interest in its retroactive effect; neither text was read.",
    "Constitutional Court of RS, U-65/15 of 28 December 2016 (5/17): čl. 166 st. 8 and 9, added by 98/14, are not in line with the "
    "Constitution of RS. Constitutional Court of BiH: U-2/17 of 1 June 2017 (Službeni glasnik BiH 43/17) on čl. 93 st. 4, with the ruling of "
    "31 May 2018 (47/18) that the provision ceases to be in force, and U-7/17 of 30 November 2017 (90/17) on čl. 109 st. 6. 66/18 then deleted "
    "all four paragraphs, so no edit is made for the decisions. The st. 8 of čl. 166 in the text is a new one (119/26).",
    "Numbers as published. 67/13 čl. 2 adds a new st. 6 to čl. 50 and says nothing of the old one, so čl. 50 has two paragraphs '(6)'. The "
    "gaps left by deleted paragraphs stay (čl. 11 st. 2, čl. 89 st. 5, čl. 109 st. 6). 118/07 čl. 3 renumbers 'st. 3, 4. i 5.' of čl. 203 as "
    "4 to 6 after adding a new st. 4: read as st. 4 and 5 becoming 5 and 6. The paragraphs added by 64/05 to čl. 7, and čl. 229a and 231a, "
    "have no numbers; čl. 66 has an unnumbered first paragraph beside '(2)'.",
    "'Ovog zakona' in inserted text sometimes means the amending law: čl. 31 st. 4 ('iz člana 1. ovog zakona') and čl. 203 st. 4 ('čl. 1. i "
    "2. ovog zakona') mean 118/07; čl. 229a st. 1 ('čl. 1. i 2. ovog zakona') means 64/05; čl. 166 st. 8 ('stupanja na snagu ovog zakona') "
    "means 119/26; čl. 29b st. 4 (60 days for the rulebook) means 57/12.",
    "Slips of the gazette kept: čl. 43 st. 6 'ст. 32. до 54. овог члана' (the FBiH law has st. 3 to 5); the title of čl. 113 'главе Џ' for "
    "chapter X; čl. 39 st. 3 ends with a comma and čl. 118 st. 3 without a full stop; 'Новчна', 'физичим' (čl. 17), 'овавезно' (čl. 30), "
    "'извшилац' (čl. 43), 'овезбјеђења', 'постпука' (čl. 53), 'земљишнокњишког' (čl. 70), 'непокретонсти' (čl. 112), 'дугачије' (čl. 159).",
]
TOC = (
    "Amendment check: the act lists of Službeni glasnik RS from 2003 to 124/26 (gazette_toc.py --gazette rs --match IZVRSNOM, 27 December "
    "2026) name the law and the nine amending laws and no other law on it. Not conclusive, as the page lists no act: 2003/004, 025, 046, "
    "072; 2004/079; 2006/048, 055, 080, 089, 096, 114; 2007/021, 025, 033; 2008/050, 058, 082, 109, 119; 2010/045, 048, 051, 130; "
    "2012/050, 080, 108; 2014/039, 105; 2016/075, 099; 2018/055, 110; 2020/113; 2021/003; 2022/116; 2024/074, 104. 119/26 čl. 1 cites the same chain. The lists name court decisions by number only; "
    "issue 58/18, which may reprint the ruling of 47/18, was not read.")
NOTES.insert(6, TOC)
