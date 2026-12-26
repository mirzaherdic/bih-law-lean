"""The notes civil_procedure.py writes into meta.json (MH-85)."""
BIH_UNCHECKED = ("Some issues of 2007 and 2013 to 2026 list no act and were not conclusive; they are named in corpus/sources/state--courts-and-officials.md, "
                 "'Civil procedure and enforcement laws (MH-85)'.")
REGISTER_BRCKO = ("The Assembly's register (skupstinabd.ba) lists {}, nothing later (checked 26. 12. 2026). The pages of Službeni glasnik Brčko distrikta BiH "
                  "were not read (bdcentral.net does not answer).")

NOTES: dict[str, list[str]] = {
    "state-civil": [
        "Law of the Parliamentary Assembly of BiH, Službeni glasnik BiH 36/04 (3. 8. 2004), in force on the eighth day after publication (čl. 369: 11. 8. 2004).",
        "Not an official consolidated text: 36/04 with 84/07 (6. 11. 2007, in force 14. 11. 2007), 58/13 (23. 7. 2013, in force 31. 7. 2013), 94/16 (23. 12. 2016, in force 31. 12. 2016) and 34/21 (4. 6. 2021, in force 12. 6. 2021), applied by scripts/corpus/civil_procedure.py (amend.py).",
        "58/13 čl. 90 (not part of the law's own text): cases in which a first-instance judgment was given before it entered into force go on under the earlier rules. So the text before 58/13 still governs old cases.",
        "Čl. 369a (94/16 čl. 3): čl. 20a, 20b, 20c and čl. 34 st. 1 tač. 9 (peaceful settlement before a claim) apply only from the entry into force of the Pravilnik o kriterijima i postupku they announce. Not adopted as far as could be found (MH-86, 2026-12-26: the state audit office's report of October 2024 says it was not adopted, and no act list of Službeni glasnik BiH 94/16 to 2026 names it), so read these provisions as not yet applied; issues not conclusive: corpus/sources/state--courts-and-officials.md.",
        "The act lists of Službeni glasnik BiH 2003–2026 on sluzbenilist.ba (gazette_toc.py --match PARNI --match IZVRSNOM --match OVRSN, read 26. 12. 2026) list 36/04, 84/07, 58/13, 94/16 and 34/21 and no other act on this law. " + BIH_UNCHECKED,
        "Text: 36/04 from the Ministry of Justice's library of laws (mpr.gov.ba, the Internet Archive's copy of 14. 5. 2014), the amending laws from the Prosecutor's Office of BiH (tuzilastvobih.gov.ba): retyped copies, Bosnian edition, not the gazette pages.",
        "58/13 often adds a paragraph '(2)' to an article whose only paragraph has no number (čl. 40, 81, 91, 131, 176, 191, 192, 208, 211, 270) without numbering the first: the first paragraph stands without '(1)' and is stav 1. In čl. 15 it adds a new first paragraph and calls the old text stav (2), so the number is added.",
        "84/07 čl. 13 replaces the names of the first-instance panel by 'sudija u prvostepenom postupku' only in the provisions it lists. Verb forms are left as they were (čl. 161 st. 3: 'nije … odlučilo'), and articles it does not list keep 'vijeće' (čl. 137, 269). 'Vijeću prvog stepena' in čl. 230 is read as covered; čl. 158 st. 2 follows 84/07 čl. 5.",
        "Choices where an amending instruction does not fit the text exactly: commas are put between added words and the numbers or words that follow (čl. 21, 158, 214, 294, 299, 312, 313); 84/07 čl. 10 prints 'sudija' and not the genitive in čl. 312: kept. Words 58/13 quotes a little differently from the text were matched by sense: čl. 41 ('morao' for 'mora'), čl. 51 ('nadležnost'), čl. 69 ('radi' for 'zbog'), čl. 72 (the title), čl. 87 ('opunomoćenika').",
        "58/13 mixes two vocabularies ('opunomoćenik' and 'punomoćnik', 'lice' and 'osoba'): kept as printed; the pairs name one thing.",
        "Kept as printed: čl. 319a st. 2 'trajanja trajanje'; čl. 366c cites čl. 20 st. (5), though čl. 20 has no such paragraph; čl. 369 has no full stop.",
        "Titles: 58/13 čl. 71 deletes the title of section 2 'Dostava putem pošte' with čl. 284; the titles around it keep their numbers and letters.",
    ],
    "state-enforcement": [
        "Law of the Parliamentary Assembly of BiH, Službeni glasnik BiH 18/03 (1. 7. 2003), in force on the eighth day after publication (čl. 257: 9. 7. 2003). As published: no amending law was found.",
        "The act lists of Službeni glasnik BiH 2003–2026 on sluzbenilist.ba (gazette_toc.py --match PARNI --match IZVRSNOM --match OVRSN, read 26. 12. 2026) list 18/03 and no act amending this law. " + BIH_UNCHECKED,
        "Text: the Prosecutor's Office of BiH (tuzilastvobih.gov.ba), a retyped copy of the Bosnian edition, not the gazette pages. Compared word by word with the copy in the Ministry of Justice's library (mpr.gov.ba, Internet Archive): apart from the masthead and the signature, three punctuation marks and one '(c)' differ.",
        "The law numbers no paragraph and cites them by position ('stav 2. ovog člana'); each line of the source that is not a list item is one paragraph.",
        "The section title '(4) Zajedničke odredbe' before čl. 249 is written '(4.)' like the sections beside it; two section titles printed on one line with the title of the article below them (čl. 110, 138) are put on their own line.",
    ],
    "fbih-enforcement": [
        "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 32/03 (18. 7. 2003), in force the next day (čl. 230: 19. 7. 2003), applied after 60 days from its entry into force.",
        "Not an official consolidated text: 32/03 with 33/06 (28. 6. 2006), 39/09 (16. 6. 2009), 35/12 (25. 4. 2012) and 46/16 (15. 6. 2016), each in force the day after publication, and 19/25 (14. 3. 2025, in force 22. 3. 2025), applied by scripts/corpus/civil_procedure.py (amend.py).",
        "Rules outside the law's own text: 33/06 čl. 2 says that the limit of enforcement to the sums planned in the budget (st. 3 and 4 it added to čl. 138, now st. (5) and (6)) does not bind final judgments on acts of terrorism, murder and serious bodily injury; 19/25 čl. 19 leaves cases with an enforcement decision given before it entered into force under the earlier rules. So the text before 19/25 still governs old cases.",
        "Not found as texts: the corrections in 52/03 (cited in other acts, not in the act lists) and 39/06 (26. 7. 2006, corrects 33/06). They are not applied.",
        "The act lists of Službene novine FBiH 2003–2026 on sluzbenilist.ba (gazette_toc.py --match PARNI --match IZVRSNOM --match OVRSN, read 26. 12. 2026) list the acts above and no other act on this law. Issues 2012/072, 2018/090, 2019/059, 2019/061, 2022/004 and 2022/005 list no act and were not conclusive.",
        "Text: the Government of FBiH's registers of laws, Bosnian edition, not the gazette pages. 19/25 is the Government's page, which leaves out the numbers of paragraphs in several articles (among them čl. 69, 79, 87, 89); those are taken from the Parliament's PDF of the adopted law. Both have the same words except 'lzuzeta' in the PDF ('Izuzeta').",
        "The duty of every level of government to plan a least sum in its budget for enforcement of judgments (čl. 138, now st. (8)): added by 33/06 as st. (6) (5% of the budget), deleted by 35/12, added again by 46/16 (0,3% of planned revenue); 19/25 writes the whole article anew (0,5%).",
        "Kept as printed: čl. 225 numbers its paragraphs (1) and (3); čl. 50 st. (9) cites 'stava 7.' after 19/25 changed the paragraphs, and the references of čl. 8 and 63 to paragraph numbers are not changed by it either; 39/09 writes '79 a.' for čl. 79a.",
    ],
    "brcko-civil": [
        "Law of the Assembly of Brčko District, adopted on 20. 6. 2018, Službeni glasnik Brčko distrikta BiH 28/18, in force on the eighth day after publication (čl. 463). It replaced the law of 8/09, 52/10 and 27/14, which still governs cases begun before that day (čl. 458, 462), unless the first-instance decision is set aside afterwards (čl. 459).",
        "Not an official consolidated text: 28/18 with 6/21 (adopted on 28. 4. 2021), which adds chapter XXXIIa (čl. 457a to 457h, protected and endangered witnesses), applied by scripts/corpus/civil_procedure.py (amend.py).",
        REGISTER_BRCKO.format("28/18 and 6/21 with the laws they replaced"),
        "The dates of publication of 28/18 and 6/21 were not found, so the days of entry into force are not reckoned.",
    ],
    "brcko-enforcement": [
        "Text: official consolidated text ('prečišćeni tekst') established by the Legislative Commission of the Assembly of Brčko District on 8. 9. 2026 (broj 01.3-02-1059/26) under the Assembly's authorisation (Službeni glasnik Brčko distrikta BiH 35/17), from the Zakon o izvršnom postupku (39/13) and its amendments 47/17, 2/21 and 19/26; published as Službeni glasnik Brčko distrikta BiH 29/26. The Commission's enacting statement above the title is left out.",
        "Čl. 288 states the entry into force of the law (5. 12. 2013, applied from 14. 12. 2013) and of its amendments (13. 12. 2017, 6. 3. 2021, 6. 6. 2026).",
        "Čl. 75 has no text: the Constitutional Court of BiH ended it (U-24/25, Službeni glasnik BiH 39/26); it ceased to be in force on 6. 6. 2026, as the consolidated text says.",
        "Čl. 118 st. 3 is printed '( brisano)' and kept so.",
        REGISTER_BRCKO.format("the original, the three amending acts, the Court's decision and the consolidated text"),
        "Layout repaired: list items printed on one line put on their own lines (čl. 2: items 13 and 20), '(2 )' in čl. 7, 'XVI I' for chapter XVII.",
    ],
}
