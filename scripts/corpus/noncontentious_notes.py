"""Notes for meta.json of the acts built by noncontentious.py (MH-2324)."""

NOTES = {
    "fbih": [
        "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 2/98 (20. 1. 1998), in force on the eighth day after "
        "publication (čl. 233).",
        "Not an official consolidated text: 2/98 with 39/04 (24. 7. 2004, in force the next day), 73/05 (28. 12. 2005, in force the next day) and "
        "11/21 (10. 2. 2021, in force the next day), applied by scripts/corpus/noncontentious.py (amend.py).",
        "39/04 deletes čl. 16 st. 2 (a panel in housing and expropriation matters), so the old st. 3 is st. 2. 73/05 adds st. 3 and 4 on the "
        "judicial associate. 11/21 adds čl. 73a to 73m on the time and place of birth.",
        "Čl. 91 to 145 (the hearing of the estate) ceased to be valid when the inheritance law 80/14 began to apply (its čl. 276): kept without "
        "text. They still govern the cases its čl. 269 leaves to the earlier rules. 80/14 is in corpus/fbih.",
        "The Porodični zakon Federacije BiH has its own procedural rules for family matters and applies this law only where it does not provide "
        "otherwise (its čl. 268 and 312): read it before using čl. 74 to 90 here (permission to marry, parental right).",
        "Languages: 2/98 is the Croatian edition, the only one whose gazette pages were found; 73/05 is applied in Croatian, čl. 73a to 73m in "
        "Bosnian, because the Croatian part of the 11/21 page breaks off after čl. 73c.",
        "Text of 2/98: gazette pages posted by the Ministry of Economy of Kanton Sarajevo. Their text layer lacks the letter ž and some spaces; "
        "both were put back from the Government register's Croatian page (without diacritics). Apart from that the two have the same letters in "
        "all 233 articles, except one letter in čl. 191 and one in the title before čl. 230.",
        "39/04 and 73/05: the Government register's pages, compared with the gazette pages. 11/21: the gazette page, compared with the text the "
        "Parliament adopted: only the style of quotation marks differs.",
        "Misprints of the gazette are kept, among them 'pranični' (parnični, čl. 1), 'posijedice', 'odrebe' (odredbe, čl. 28), 'čevrtim' "
        "(čl. 46), 'janaura' (čl. 73h), 'depodent' (čl. 215).",
        "The act lists of Službene novine FBiH 1998 to 2026 no. 100 on sluzbenilist.ba (gazette_toc.py --match VANPARNI, read 26. 12. 2026) list "
        "2/98, 39/04, 73/05 and 11/21 and no other act on this law. Issues 2012/072, 2018/090, 2019/059, 2019/061, 2022/004 and 2022/005 list no "
        "act and were not conclusive.",
        "Pending change: a Government bill of 18. 3. 2026 (03-02-899/2023) would replace deprivation by restriction of legal capacity from "
        "1. 1. 2027. The act lists above show no such law adopted.",
        "Not searched: decisions of the Constitutional Courts on this law.",
    ],
    "brcko": [
        "Law of the Assembly of the Brčko District of BiH of 30. 4. 2001 (0-02-022-228/01), Službeni glasnik Brčko distrikta BiH 5/01, in force "
        "on the eighth day after publication (čl. 220). The day of publication is not known: the gazette pages were not found.",
        "Not an official consolidated text: 5/01 with 36/17 (law of 27. 9. 2017, 01-02-228/17), applied by scripts/corpus/noncontentious.py "
        "(amend.py). 36/17 čl. 1 changes one word: in čl. 28 st. 1 tač. 2 'predlagača' is now 'tužioca' (the prosecutor).",
        "Čl. 88 to 141 (the hearing of the estate) ceased to be valid when the District's inheritance law, also in 36/17, began to apply (its "
        "čl. 279): kept without text. They still govern the cases its čl. 273 leaves to the earlier rules. That law is in corpus/brcko.",
        "Text: the Assembly's register, whose folder for this law holds 5/01 and 36/17 only.",
        "Numbers and references are kept as printed: čl. 58 numbers its paragraphs (1) and (3); čl. 45 cites čl. 43 where čl. 44 governs the "
        "notice of an admission without consent; čl. 203 st. 2 cites čl. 202 for the decision under čl. 203 st. 1; čl. 219 has 'istog zakona' "
        "and 'iz stava 1. ovog stava'.",
        "Later amendments could be checked only in the Assembly's register: the District's gazette has no free act lists.",
        "Not searched: decisions of the Constitutional Court of BiH on this law.",
    ],
}
