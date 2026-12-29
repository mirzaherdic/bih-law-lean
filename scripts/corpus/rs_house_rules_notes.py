"""Notes for the meta.json of the acts of rs_house_rules.py (MH-2910)."""

CHECK = ("Amendment check on 29 December 2026: MH-2829 read the act lists of Službeni glasnik Republike Srpske to issue 124/2026 and found no later act of this title. "
         "MH-2910 opened again the issues whose lists were empty ({issues}): their pages still list no act, so an amendment in one of them cannot be excluded. "
         "124/2026 is the latest issue published.")

NOTES = {
    "prison": [
        "Rulebook of the RS Minister of Justice of 5 June 2020 (08.030/020-3846/19) under čl. 17 st. 2 of the Zakon o izvršenju krivičnih i prekršajnih sankcija (63/18) and čl. 76 st. 2 of the law on "
        "the republic administration (115/18), as its preamble says; the preamble is not kept. In force on the eighth day after publication (čl. 63). It repealed the house rules 36/11 (čl. 62).",
        "Text: the page 'Осуђена лица' of the prison in Banja Luka (last changed 13 August 2020), the gazette's text pasted into the page. The gazette page was not read (login), and no second copy was found.",
        CHECK.format(issues="113/20, 3/21, 116/22, 74/24, 104/24"),
        "Labels lost by the page: čl. 13 has a paragraph 'По одобрењу директора установе, …' run on to st. (3) without a number, čl. 58 a paragraph 'Погодности које се користе …' run on to st. (2), "
        "čl. 47 st. (2) an item 'друга категорија' run on to item 1). They are kept without a label on a line of their own. The labels after them (čl. 13 (4), (5); čl. 58 (3), (4); čl. 47 '2) трећа категорија') "
        "are as the page prints them, and in the gazette are probably one higher: čl. 48 calls the third category 3). Cite these provisions by their words, not only by number.",
        "As printed: čl. 42 st. 8 cites st. 3 and 5 for the length of annual leave, which stands in st. 4 and 5; čl. 40 st. 3 cites the law on safety at work without its later amendments.",
    ],
    "juveniles": [
        "Rulebook of the RS Minister of Justice on the house rules for committal to the correctional home, under the Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku (the page leaves out the preamble). "
        "In force on the eighth day after publication (čl. 118). It repealed the house rules 63/07 (čl. 117).",
        "Text: the page 'Малољетна лица' of the prison in Banja Luka (last changed 19 February 2015), the gazette's text pasted into the page. The gazette page was not read (login), and no second copy was found.",
        CHECK.format(issues="50/12, 80/12, 108/12, 39/14, 105/14, 75/16, 99/16, 55/18, 110/18, 113/20, 3/21, 116/22, 74/24, 104/24"),
        "The page shows the numbered paragraphs as bullets without numbers. They are kept without numbers, one entry each, and cited by position ('st. 2' is the second entry); the text's own references "
        "(čl. 7 st. 3, 32 st. 2 and 4, 55 st. 2, 58 st. 3, 83 st. 3) fit this count.",
        "The numbers IV and V of two chapters and the heading 'Члан 108.' (the page has only 'Члан', at the end of čl. 107) are restored from the sequence. The sub-titles of the chapters stand in `section`.",
    ],
}
