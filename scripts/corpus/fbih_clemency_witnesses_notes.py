"""The meta.json notes of the acts fbih_clemency_witnesses.py ingests (MH-2824)."""

REGISTER = ("Text: the Government of FBiH's old register of laws, Bosnian page, its copy of the law as published, not a gazette page. The "
            "Croatian page was compared article by article: the same articles and the same numbers and citations; it differs only in "
            "line breaks.")
POSITION = "Paragraphs are not numbered and are cited by position ('stava 1. člana …')."


def checked(match: str, found: str) -> str:
    return (f"Amendment check: the act lists of Službene novine FBiH 1994-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match "
            f"{match}, read 2026-12-29): {found} Issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 were not conclusive. Judgments of "
            "the Constitutional Court of FBiH were not searched.")


NOTES = {
    "witnesses": [
        "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 36/03 (29. 7. 2003), in force on 1. 8. 2003 (čl. 29). "
        "It repealed the Zakon o posebnoj zaštiti identiteta svjedoka u krivičnom postupku u Federaciji BiH, 33/99, 9/01 and 17/01 (čl. 28), "
        "which is not ingested.",
        REGISTER, checked("SVJEDOK", "36/03, the three issues of the repealed law, and no amending or repealing act."), POSITION,
        "Bylaw: the Supreme Court of FBiH's Uputstvo o načinu trošenja finansijskih sredstava za provedbu mjera zaštite svjedoka, 54/24 "
        "(12. 7. 2024), is not ingested. The rules of procedure čl. 26 calls for were not found in the act lists.",
    ],
    "pardon": [
        "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 22/09 (6. 4. 2009), in force the day after publication "
        "(čl. 24), amended by 91/15 (27. 11. 2015), in force the day after publication: the duty to consult the vice-presidents (čl. 2, second "
        "sentence) and the bar on a second pardon (end of čl. 3) were deleted. A report of the President of the Federation cites the amending "
        "law as '9/15'; the act list and the Government's register have it in 91/15.",
        "It repealed the Zakon o pomilovanju, 9/96, 47/01, 28/04, 69/04 and 18/05, and the instruction 14/96 (čl. 22), which are not ingested.",
        REGISTER, checked("POMILOVANJ", "22/09, 91/15, the repealed law's issues, decisions on single pardons, and no other amending or "
                          "repealing act."), POSITION,
    ],
    "register": [
        "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 13/24 (16. 2. 2024), in force on the eighth day after "
        "publication (čl. 17).",
        "Text: the Government of FBiH's register of laws, Bosnian page, its copy of the law as published, not a gazette page. The decree "
        "of proclamation printed before the law is left out. The Croatian page was compared article by article: the same articles, "
        "numbers and citations.",
        checked("'POSEBNOM REGISTRU'", "13/24, the rulebook 73/24, and no amending or repealing act."),
        "Kept as printed: čl. 4 st. 3 sends the cantonal ministries to the data 'iz člana 3. stav (2)', but the data are listed in čl. 3 "
        "st. 1 (the rulebook 73/24 čl. 4 st. 4 cites st. 1 of its own list).",
    ],
    "rulebook": [
        "Bylaw of the Federal Minister of Justice under čl. 4 st. 9 of the Zakon o posebnom Registru (13/24), of 9. 9. 2024, Službene novine "
        "Federacije BiH 73/24 (18. 9. 2024), pp. 60-77, in force on the eighth day after publication (čl. 10).",
        "Text: the gazette pages, posted by the Ministry of Internal Affairs of Kanton Sarajevo (text layer), Bosnian version (pp. 72-73). The "
        "gazette prints it in Croatian, Serbian and Bosnian. In the PDF the title of each article runs into its text, and čl. 4 st. 1 "
        "and 2 break inside the paragraph; both were undone by the recipe (the Serbian version prints st. 2 as one paragraph).",
        "Obrazac broj 1, 2 and 3 (pp. 74-77) are pictures in the PDF and were transcribed by hand from them (MH-2824): one paragraph per printed line, "
        "blanks as '___', the frame not kept. The headings are the forms' own titles, 'IZVOD PODATAKA' and 'U V J E R E NJ E'.",
        "Kept as printed: the preamble cites čl. 19 of the Zakon o posebnom Registru, which has 17 articles; čl. 4 st. 5 'iz člana 3. stav (1) "
        "ovog zakona'; čl. 6 without its full stop; Obrazac 2 'maloljetinicima'; Obrazac 1 cites čl. 4 st. 1 of the rulebook (the delivery "
        "of data is in st. 3, 4, 5, 7 and 10), Obrazac 2 and 3 its čl. 10 (certificates are in čl. 9); Obrazac 1 has no line for employment or for "
        "the kind and length of the penalty (čl. 3 st. 1 h and j).",
        checked("'POSEBNOG REGISTRA'", "73/24 and no amending or repealing act."),
    ],
    "amnesty": [
        "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 48/99 (3. 12. 1999), in force on the eighth day after "
        "publication (čl. 7): amnesty for all offences committed from 1. 1. 1991 to 22. 12. 1995 but those čl. 1 excludes. It does not repeal the "
        "earlier Zakon o amnestiji, 9/96 and 19/96 (certain offences committed up to 22. 12. 1995, with no first day), which adds only "
        "offences from before 1991; that law is not ingested.",
        "Text: the Government of FBiH's old register of laws, Bosnian page, its copy of the law as published, not a gazette page. The page "
        "prints no letter with a diacritic ('Clan', 'krivicnog', 'osudene'). They were restored by hand (MH-2824); the recipe checks that "
        "without diacritics the text is the page letter for letter. 'tužitelj,okrivljeni' (čl. 4) is printed so. The Croatian page has the same "
        "articles, numbers and citations.",
        checked("AMNESTIJ", "2/95, 9/96 (its page is in the register), 19/96, 48/99, the amnesties for weapons and draft evasion, and no act "
                "amending or repealing 48/99."), POSITION,
    ],
    "draft": [
        "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 42/06 (2. 8. 2006), in force the day after publication "
        "(čl. 8): amnesty for refusing arms and for draft evasion committed from 1. 1. 1991 to 1. 1. 2006. No provision ends it: a person not "
        "amnestied within five days may still ask for it (čl. 5 st. 3).",
        REGISTER, checked("AMNESTIJ", "42/06 and no act amending or repealing it."), POSITION,
    ],
    "weapons": [
        "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 5/14 (22. 1. 2014), in force the day after publication "
        "(čl. 11). **The period for handing over or reporting weapons is over**: two years from entry into force by čl. 1, while čl. 9 st. 2 "
        "says that the amnesty lasts one year. It is ingested because its bar on prosecution (čl. 7) goes on for those who handed them over "
        "in time, and limitation for the greater quantities of čl. 371 st. 2 of the criminal code (up to ten years' imprisonment) has not run "
        "out for that period (čl. 15 st. 1 c: fifteen years).",
        "Text: the Government of FBiH's old register of laws, Bosnian page, its copy of the law as published, not a gazette page. The Croatian page "
        "has the same articles, numbers and citations and other line breaks: it prints the appeal's effect (čl. 8) as a paragraph of its own.",
        "The page's title writes 'MINSKOEKSPLOZIVNIH'; the act list and the articles 'minsko-eksplozivnih'.",
        checked("AMNESTIJ", "13/00, 51/02, 55/06 and 5/14 on weapons, and no act amending or repealing 5/14."), POSITION,
    ],
}
