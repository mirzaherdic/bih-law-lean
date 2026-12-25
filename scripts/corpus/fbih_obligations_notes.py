"""Notes of the FBiH law on obligations (fbih_obligations.py, MH-1994, MH-2009)."""

EXCERPT_NOTE = ("The whole law without the articles whose text in force in the Federation no official copy found gives: "
                "SRJ 31/93 or the RBiH acts reworded them, or the copies disagree. A missing article here is a gap of the sources, never of the law.")

NOTES = [
    "Zakon o obligacionim odnosima, Službeni list SFRJ 29/78 (26. 5. 1978), 39/85, 45/89 (decision of the Constitutional Court of Yugoslavia: čl. "
    "24), 57/89; taken over as a law of RBiH by Službeni list RBiH 2/92, 13/93, 13/94; amended in the Federation by 29/03 (30. 6. 2003) and "
    "42/11 (13. 7. 2011).",
    "Text: not a gazette page and not a text of a BiH body, none was found. The base is the PDF of the Serbian Government's Anti-Corruption Council, "
    "the SFRJ law in its ekavian edition ('hartija od vrednosti', 'poverilac'), as amended to 57/89 and by SRJ 31/93, which never applied in BiH. "
    "The texts used in BiH are ijekavian: quote this text as it is and say so; a finding that turns on one word needs the gazette.",
    "Left out (meta.json 'excerpt'): the articles 31/93 or the RBiH acts reworded. They were found by comparing the text word by word with an "
    "unofficial consolidated text of the FBiH law (pravnapomoc.upfbih.ba, to 42/11) and with the notes of a lawyer's annotated edition, which name "
    "the articles changed by the RBiH acts and by the RS law 17/93 (which made the same changes as 31/93). Both were used for comparison only; no "
    "wording was taken from them. Do not record a defect ('no rule on …') or a broken reference from a missing article.",
    "What the comparison texts say of the left-out articles (leads, not a source): RBiH 2/92 changed čl. 1, 2, 10, 25, 49, 51, 55, 75, 84, 98, 103, 104, "
    "144, 155, 170, 184 and others and suspended čl. 3-9, 13 st. 2, 14, 23 and 118-120; 13/93 put those back from 7. 6. 1993. The general limitation "
    "period of čl. 371 is five years in the Federation; the Serbian copy has the ten years of 31/93. The "
    "texts of the decrees RBiH 2/92 and 13/93 on this law were not found.",
    "RBiH 13/94 (9. 6. 1994) was read as a scan (MH-2009): it holds the Zakon o potvrđivanju uredbi sa zakonskom snagom, whose čl. 1 confirms the decrees "
    "2/92 (tač. 16) and 13/93 (tač. 277) on this law and whose čl. 2 only turns 'Uredba sa zakonskom snagom' into 'Zakon' and deletes the words on the "
    "state of war. It changes no article of this law.",
    "Čl. 25 is kept although 2/92 changed it: the two comparison texts, which include that change, have the same words as this text.",
    "Čl. 233 is left out for another reason: the Serbian copy has a clause (an undertaking with no time limit ends a year after the notice) that "
    "both comparison texts lack, and nothing found shows which is the SFRJ text. Čl. 80, 142, 277 and 289 are left out because one word or phrase differs "
    "or was changed by the RS law 17/93.",
    "Differences left in ingested articles are of dialect, spelling or typing in one of the copies, or synonyms (čl. 32, 45, 67, 188 'docnije' / "
    "'kasnije'; čl. 43 'zadocnelo' / 'zakašnjelo'; čl. 263 'zakasnio' / 'zadocnio'; čl. 310 'priznati' / 'primiti'; čl. 297 'osporavati' / "
    "'osporiti'). In čl. 410 st. 2 the comparison text says 'ne odgovara' where this text has 'odgovara', which the sentence requires. "
    "Čl. 234-261 (hartije od vrednosti) differ only in spelling and typing. fbih_obligations.py --compare prints the list.",
    "Title of the first part: this copy prints 'OPŠTI DEO', the comparison texts 'OSNOVI OBLIGACIONIH ODNOSA (OPŠTI DIO)'; 'part' keeps 'Deo prvi' alone. "
    "The PDF's fonts map č, đ and ž wrongly ('ĉ', 'Ċ', 'ţ'); corrected.",
    "42/11 deletes 'društvenih' in čl. 374 st. 1 ('društvenih pravnih lica'); 31/93 had deleted the same word in this copy, so there is nothing left to "
    "change (checked). 29/03 replaced čl. 437 st. 2 and 3 (its words are ijekavian).",
    "Second part (čl. 454-1109, MH-2009). Left out because 31/93 reworded them (the notes of the annotated edition name the same changes by RS 17/93): čl. 454, "
    "455, 540, 542, 551, 552, 557, 713, 897, 967, 1088; because the RBiH acts did (31/93 too in čl. 724, 728): čl. 690, 724, 728, 1107, and čl. 1099-1105 "
    "(Deo treći, conflict of the republics' laws), which the comparison texts give as deleted by RBiH 13/93; because one word differs and nothing found "
    "shows which is right: čl. 864 ('uslovima' / 'uslugama prevoza'), 983 ('povoljna' / 'dovoljna' cena). Čl. 539 and 966 are kept: only the title before "
    "čl. 540 differs, and čl. 966 has the same words in all copies. The title of Glava VII Odeljak 7 Odsek 5 (čl. 541) was reworded too; 'part' keeps its number alone.",
    "In the second part the two comparison texts share their typing errors, so they count as one witness. Where they differ from this text in a word that "
    "matters, this text was kept if the comparison text makes no sense there (čl. 623, 711 st. 3 'smrti ili redovne likvidacije', 812, 1007), or if the Croatian law on obligations of 2005 (Narodne "
    "novine 35/05, which carried over many provisions of the SFRJ law; read for comparison only) has the same reading: čl. 585, 588, 620, 634 st. 6, 639 "
    "st. 1, 647 st. 3, 650, 752 st. 2, 782 st. 4 (missing in the comparison texts), 784, 816, 903, 939, 957, 958, 1057, 1064, 1066. "
    "The other differences are dialect, spelling, synonyms or typing.",
    "Slips of this copy, kept as printed: čl. 570 st. 4 'O upotrebi opravke' (the comparison texts: 'O potrebi opravke', which the sentence requires), "
    "čl. 752 st. 2 'naknado', čl. 896 'ugostitetelju', čl. 1079 st. 1 'dokumentari', the title of Glava VII Odeljak 4 Odsek 1 'Isplata cena'. "
    "The final articles of 39/85 and 31/93 printed after čl. 1109 are not part of the text.",
]
