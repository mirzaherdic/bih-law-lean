"""The acts of state_prison_bylaws.py and the notes of their meta.json (MH-2905)."""

HOUSE = "pravilnik-o-kucnom-redu-zavoda-za-izvrsenje-krivicnih-sankcija-pritvora-i-drugih-mjera"
DISCIPLINE = "pravilnik-o-disciplinskom-postupku-uslovima-i-nacinu-izdrzavanja-disciplinske-kazne-upucivanja-u-samicu-i-mjere-usamljenja"
CLASSES = "pravilnik-o-klasifikaciji-i-reklasifikaciji-zatvorenika"
FORCE = "pravilnik-o-nacinu-vrsenja-sluzbe-osiguranja-naoruzanju-i-opremi-i-upotrebi-vatrenog-oruzja-i-drugih-sredstava-prinude"

LAW = "Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera"
ZAVOD = "Zavodu za izvršenje krivičnih sankcija, pritvora i drugih mjera Bosne i Hercegovine"
SOURCE = ("Text: the act page{} of sluzbenilist.ba, every line found in the free PDF of the issue (dashes, quotation marks and spaces apart). The "
          "page says 'Ovaj akt nije unešen na bosanskom jeziku' and still carries the Bosnian text.")
CHECKED = ("Amendments: the act lists of Službeni glasnik BiH {} to 89/26 (gazette_toc.py --gazette bih, read 2026-12-29) show {}. Issues whose page lists "
           "no act are named in corpus/sources/state--criminal-law.md (MH-2905).")

ACTS = {
    HOUSE: {
        "title": "Pravilnik o kućnom redu Zavoda za izvršenje krivičnih sankcija, pritvora i drugih mjera Bosne i Hercegovine",
        "akt": "Ld2mkuHDeMg=", "issue": "15/20", "date": "2020-02-28", "numbers": list(range(1, 128)),
        "amending": {"65/20": "yhAk7SGFm78=", "19/21": "LbVgztz5k76kjn45h9gztz5k76kjn45hmohz4nh78h77ohz4nh78h77x4=",
                     "50/25": "gztz5k76kjn45hMBnMiXagp0="},
        "notes": [
            f"Bylaw of the Minister of Justice of BiH under čl. 120 of the {LAW} (22/16), signed 11. 2. 2020, Broj 01-02-1233/20; in force on the eighth day "
            "after publication (čl. 127), 7. 3. 2020. It covers convicted persons (čl. 3 to 82) and detainees (čl. 83 to 124).",
            "Amended by 65/20 (16. 10. 2020; in force on the eighth day, 24. 10. 2020), 19/21 (26. 3. 2021; in force on the eighth day, 3. 4. 2021) and 50/25 "
            "(in force on its adoption, 16. 7. 2025, čl. 2, though published on 22. 8. 2025). 65/20 čl. 8 and 19/21 čl. 44 let the Minister make a consolidated text; none was found.",
            SOURCE.format("s"),
            "NOT APPLIED: 19/21 čl. 19 st. 1 deletes in čl. 53 st. 3 the word 'mjesečno' after the words 'jedanput u kalendarskom mjesecu', which that paragraph does not have "
            "(it reads 'jedanput mjesečno'); the Croatian and Serbian editions say the same. St. 3 is left as in 15/20; the meaning, one parcel in a month, is the same either way.",
            "Readings: 19/21 čl. 21 names the words 'detaljno pregledana i' where čl. 57 has 'detaljno pregledano i', and its words are added there; the full stop that closes the words "
            "added to čl. 93 st. 1 by 65/20 čl. 4 is left out; 'U pravilu, Osuđenik' in čl. 38 st. 4 keeps the capital letter; čl. 38 st. 6 begins with a small letter after the words deleted before it.",
            "19/21 čl. 16 replaces čl. 46 st. 2, the rule on Sundays and holidays, by a rule on persons over 65 and of poor health, and leaves the third paragraph, printed '(9)', on the old and infirm.",
            "19/21 čl. 27 moves the paragraphs of čl. 79; the reference of its last paragraph to 'stava (4) ovog člana' was not changed (the suspended sanction is now in st. 6).",
            "The form for telephone numbers (čl. 40a st. 3 and 5) is part of the rulebook, but neither the act page nor the PDF of 65/20 prints it.",
            "The page and the PDF of 15/20 write 'lj' in many words with a Cyrillic letter 'ј'; it is given as the Latin j. In 19/21 the page has \"kutiju' lijeka\" where the PDF prints 'kutiju lijeka', "
            "and omits nothing else.",
            "Kept as printed: no DIO ČETVRTI and no DIO ŠESTI; the third paragraph of čl. 46 numbered '(9)'; in čl. 79 'dnosno', 'obezbijeđem', 'Pntvoremka' (for 'pritvorenika'); in čl. 79b 'bjekstvo ih nedolazak', "
            "and the item after k) printed '1)' for 'l)'; 'zdravstevnom' (čl. 13), 'naružbe', 'narudže' (čl. 37).",
            CHECKED.format("2020", "65/20, 19/21 and 50/25 and no other act that amends or repeals it"),
        ]},
    DISCIPLINE: {
        "title": "Pravilnik o disciplinskom postupku, uslovima i načinu izdržavanja disciplinske kazne upućivanja u samicu i mjere usamljenja pritvorenika i zatvorenika u " + ZAVOD,
        "akt": "o8Evb3r6Rjo=", "issue": "22/23", "date": "2023-03-31", "numbers": [*range(1, 11), *range(12, 49)], "amending": {"50/23": "TnP2sgztz5k76kjn45hfbUUY="},
        "notes": [
            f"Bylaw of the Minister of Justice of BiH under čl. 112 to 119 of the {LAW} (22/16), signed 16. 3. 2023, Broj 07-02-2-2028/23; in force on its adoption (čl. 48), before its publication on 31. 3. 2023. "
            "It ended chapters IV and V of the rulebook 20/05, 56/21 (čl. 47), whose other chapters, on clothing and food, are not in corpus/.",
            "Amended by 50/23 (signed 31. 3. 2023, in force on its adoption, published 18. 7. 2023): čl. 10 st. 15 replaced, čl. 11 added.",
            "22/23 has no čl. 11: the numbers go from čl. 10 to čl. 12. 50/23 filled the gap.",
            SOURCE.format("s"),
            "In čl. 10 st. 17 the page has a full stop where the PDF prints a comma ('mišljenju ljekara, dalji boravak'); the PDF is followed.",
            "Kept as printed: 'disciplisnke', 'kijumčarenje', 'seketara', 'pritovrenika', 'upraviku' and the like; čl. 3 cites its own items as 'ovog stava'; čl. 44 st. 2 'stava (l)'; "
            "čl. 44 st. 4 'st. (4), (5), (6) i (7). člana 41.'.",
            CHECKED.format("2023", "50/23 and no other act that amends or repeals it"),
        ]},
    CLASSES: {
        "title": "Pravilnik o klasifikaciji i reklasifikaciji zatvorenika u " + ZAVOD,
        "akt": "ohz4nh78h77vr85vvBPohz4nh78h77I=", "issue": "28/21", "date": "2021-05-07", "numbers": list(range(1, 25)), "forms": 9,
        "notes": [
            f"Bylaw of the Minister of Justice of BiH under čl. 152 with čl. 131, 170 and 189 of the {LAW} (22/16), signed 16. 4. 2021, Broj 07-02-1870/21; in force on its adoption (čl. 24), "
            "before its publication on 7. 5. 2021.",
            SOURCE.format(""),
            "The nine forms are eleven images on the act page, transcribed by hand as the entries 'Obrazac broj 1' to 'Obrazac broj 9'. They are part of the rulebook (čl. 8 st. 3, 9 st. 3, 10 st. 2, 14 st. 2, 15 st. 6) "
            "and hold rules of their own (form 7: signs of radicalisation; form 9: how often the educator talks with the prisoner).",
            "Kept as printed: the groups 'Al' and 'BI' (čl. 6; A1 and B1 elsewhere); čl. 7 st. 4 'st. (1) - (4)'; the items of čl. 8 st. 5 lettered h) to j), after g) of st. 4; čl. 13 item 1, which repeats item 2; 'krugu' (čl. 21 st. 2).",
            CHECKED.format("2021", "no act that amends or repeals it"),
        ]},
    FORCE: {
        "title": "Pravilnik o načinu vršenja službe osiguranja, naoružanju i opremi i upotrebi vatrenog oružja i drugih sredstava prinude u zavodima za izvršenje krivičnih sankcija, pritvora i drugih mjera "
                 "Bosne i Hercegovine",
        "akt": "auE2UUD9geY=", "issue": "28/21", "date": "2021-05-07", "numbers": list(range(1, 85)), "amending": {"85/26": "4wLGvx6XCsw="},
        "notes": [
            f"Bylaw of the Minister of Justice of BiH under čl. 37 st. 2 with čl. 34 of the {LAW} (22/16), signed 27. 4. 2021, Broj 07-02-3303/21; in force on its adoption (čl. 84), before its publication on 7. 5. 2021. "
            "It replaced the rulebook 34/05, 10/14 (čl. 83).",
            "Amended by 85/26 (signed 17. 11. 2026, in force on its adoption, published 27. 11. 2026): čl. 6 replaced (working time of the security officers).",
            SOURCE.format("s"),
            "The pages were typed differently from the gazette in four places, given here as the PDFs print them: 'konsultacije' (čl. 28 st. 2), 'obavijestiti' (čl. 74 st. 2), a comma and a full stop in čl. 6 st. 3 and 6 (85/26).",
            "Kept as printed: the division titles above čl. 44, printed twice, are given once; čl. 67 st. 2 cites čl. 65 for the use of a spray; the final provisions stand as title IX of DIO ČETVRTI; '30 –m3' (čl. 67); "
            "many slips ('bti', 'ekspolozivnih', 'ztvoreniku', 'pertresa').",
            CHECKED.format("2021", "85/26 and no other act that amends or repeals it"),
        ]},
}
