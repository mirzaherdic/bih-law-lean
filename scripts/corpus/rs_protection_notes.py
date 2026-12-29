"""The `notes` of meta.json for the five acts rs_protection_weapons_hunting.py builds (MH-2834)."""

_LISTS = ("Issues whose page lists no act and whose PDF was not conclusive: 2014/039, 105; 2016/075, 099; 2018/055, 110; 2020/113; "
          "2021/003; 2022/116; 2024/074, 104")
_ONE = ("Amendments: one gazette issue, no amendment in the act lists to 124/26 (gazette_toc.py --gazette rs, read 2026-12-29). "
        + _LISTS + " (those after the act's own issue matter).")

NOTES = {
    "zakon-o-zastiti-od-nasilja-u-porodici": [
        "Law of the National Assembly of Republika Srpska, adopted on 18 October 2012 (Broj: 01-1481/12), Službeni glasnik Republike Srpske 102/12 of 5 November 2012, in force on the eighth day after publication (čl. 48). It repealed the law of the same name, 118/05 and 17/08 (čl. 47).",
        "Not an official consolidated text: the text is 102/12 with three amending laws applied by hand-written edits (scripts/corpus/amendments/rs-zakon-o-zastiti-od-nasilja-u-porodici.json, scripts/corpus/rs_protection_weapons_hunting.py): 108/13 (10 December 2013), 82/15 (6 October 2015) and 84/19 (10 October 2019, in force on 1 May 2020). Each amending law names the ones before it, so none is missing between them.",
        "Source: the gazette pages the RS Ministry of the Interior posts (mup.vladars.net, read in the Internet Archive). In 108/13 the letters have glyph names of the font, which are decoded; in 82/15 they are drawn, so the page was transcribed from a rendering (scripts/corpus/transcribed/). Six word gaps the text layer of 102/12 has wrong were set right.",
        "Amendments: the act lists of Službeni glasnik Republike Srpske 2013 to 124/26 (gazette_toc.py --gazette rs, read 2026-12-29) name no other amending law. " + _LISTS + ". The lists of 2012 did not answer; 108/13 cites only 102/12.",
        "čl. 23b, added by 108/13, was deleted by 84/19 and is kept as '(брисано)'. Since 84/19 čl. 42 fines failures to report and to act, no longer the violence itself, and čl. 43 sends a breach of an urgent or protective measure to the law that sets criminal offences.",
        "Kept as printed: 82/15 čl. 1 writes 'из става 4. овог закона' in čl. 12 st. 5 where the paragraph of the same article is meant; čl. 14 still names the misdemeanour department of the court; čl. 43a cites 'члан 20. став 4. Закона'.",
    ],
    "zakon-o-kulturnim-dobrima": [
        "Law of the National Assembly of Republika Srpska, adopted on 14 April 2022 (Broj: 02/1-021-407/22), Službeni glasnik Republike Srpske 38/22 of 29 April 2022, in force on the eighth day after publication (čl. 106). It ended the law of the same name, 11/95 and 103/08 (čl. 105).",
        "Text: the gazette pages, in a PDF of the Republic Institute for the Protection of Cultural, Historical and Natural Heritage of RS (nasljedje.org), Cyrillic text layer. Latin look-alike letters inside Cyrillic words are read as Cyrillic; the chapter numbers X, XI and XII, typed with a Cyrillic letter, as Latin.",
        _ONE,
        "The law has no criminal provision. It says what a protected cultural good is and which works need consent or a permit, which čl. 244 of the RS Criminal Code presupposes ('неовлаштено'; the Code says 'spomenik kulture', this law 'културно добро').",
    ],
    "zakon-o-zastiti-prirode": [
        "Law of the National Assembly of Republika Srpska, adopted on 23 May 2024 (Broj: 02/1-021-577/24), Službeni glasnik Republike Srpske 49/24 of 11 June 2024, in force on the eighth day after publication (čl. 116). It repealed the law of the same name, 20/14 (čl. 115).",
        "Text: the gazette pages, in a PDF of the Republic Institute for the Protection of Cultural, Historical and Natural Heritage of RS (nasljedje.org), Cyrillic text layer. Compared word by word with the copy in FAOLEX (bih234730): only quotation marks, hyphens, titles and layout differ.",
        _ONE,
        "The law has no criminal provision. It says which species and areas are protected and which acts are forbidden or need a permit, which čl. 244, 375 and 379 of the RS Criminal Code presuppose.",
    ],
    "zakon-o-oruzju-i-municiji": [
        "Law of the National Assembly of Republika Srpska, adopted on 17 March 2016 (Broj: 02/1-021-314/16), Službeni glasnik Republike Srpske 26/16 of 4 April 2016, in force on the eighth day after publication (čl. 82). It repealed the law of the same name, 70/07, 24/09, 118/09 and 40/11 (čl. 81).",
        "Not an official consolidated text: the text is 26/16 with five amending laws applied by hand-written edits (scripts/corpus/amendments/rs-zakon-o-oruzju-i-municiji.json, scripts/corpus/rs_protection_weapons_hunting.py): 18/17 (23 February 2017), 31/18 (16 April 2018), 58/19 (9 July 2019), 62/25 (18 July 2025) and 67/26 (21 July 2026). Each amending law names the ones before it, so none is missing between them.",
        "Constitutional Court of RS, U-80/23 of 25 September 2024 (86/24): čl. 21 st. 1 and 3 and čl. 54 st. 6 as then worded were not in line with the Constitution of RS. 67/26 has since written čl. 21 anew and changed čl. 54.",
        "Source: the gazette pages the RS Ministry of the Interior posts (mup.vladars.net, read in the Internet Archive) for 26/16 to 58/19. The letters of 26/16 are drawn as outlines and read glyph by glyph (scripts/corpus/outline_glyphs/rs-zakon-o-oruzju-i-municiji-26-16.json); 18/17 and 31/18 were transcribed from renderings (scripts/corpus/transcribed/). 67/26: the gazette pages on the site of the RS hunters' association (lovcirs.com), not an official host.",
        "62/25 was read only in the National Assembly's adopted text (3 July 2025, Broj: 02/1-021-833/25); its gazette page was not found. It changed one date (čl. 77 st. 1), which 67/26 has replaced again (30 June 2027).",
        "Amendments: the act lists of Službeni glasnik Republike Srpske 2016 to 124/26 (gazette_toc.py --gazette rs, read 2026-12-29) name no other amending law. " + _LISTS + ".",
        "čl. 73: 67/26 čl. 31 replaces t. 6 and 7 of st. 1, though repair without permission stood in t. 16 and 17. As written, the old t. 6 (category C) and t. 7 (seller's failure to notify) are gone and t. 6 and 7 now repeat t. 16 and 17. st. 2 still counts t. 1, 4 and 13 to 19.",
        "čl. 54: st. 6 is deleted by an edit named after U-80/23. 67/26 replaces st. 5 (now on the reasons of the decision) and renumbers st. 7 to 9 as 6 to 8, without a word on the old st. 6, which it so treats as gone. The references were not adapted: st. 6 'ст. 5. и 6.', st. 7 'става 7.', čl. 56 st. 1 'члана 54. ст. 5. и 6.'.",
        "References left behind by the new čl. 11 (67/26): čl. 19 st. 1, čl. 61 st. 2 and čl. 76 cite its points or paragraphs by the old order. čl. 70: the title says 1.200 to 1.500 KM, the text since 31/18 300 to 500 KM.",
        "Kept as printed: 'ГАВА VI' for the sixth chapter, 'електрошкова' (čl. 43, 70), 'овог закона' for the article in čl. 48 st. 3, 'став 3)' in čl. 11 st. 5, 'сврстава' in čl. 7; čl. 6 st. 1 t. 46 ends without a mark.",
        "The law has no criminal provision. It says who may hold, carry, trade in and repair weapons and which are forbidden, which čl. 361 of the RS Criminal Code presupposes ('neovlašteno'); čl. 11 names the criminal offences that bar a permit; čl. 78 st. 2 frees from liability for unlawful possession the person who hands weapons in.",
    ],
    "zakon-o-lovstvu": [
        "Law of the National Assembly of Republika Srpska, adopted on 4 July 2024 (Broj: 02/1-021-775/24), Službeni glasnik Republike Srpske 63/24 of 16 July 2024, in force on the eighth day after publication (čl. 90). It repealed the law of the same name, 60/09 and 50/13 (čl. 89).",
        "Text: the gazette pages, in a PDF on the site of the RS hunters' association (lovcirs.com), not an official host. Compared word by word with the copy in FAOLEX (bih234729): only quotation marks, hyphens, titles and layout differ.",
        _ONE,
        "čl. 82: who acts against čl. 7 st. 7 to 9 is punished under the RS Criminal Code (its čl. 392); čl. 79 st. 2 has the user of the hunting ground report the offence.",
        "Kept as printed: 'Galiinago', 'europeaus' (čl. 5), 'полуатоматским' (čl. 53). The hyphen of 'спортско-рекреациони', lost at two line ends, is restored; Cyrillic letters typed in 'aureus' and 'CIC' are read as Latin.",
    ],
}
