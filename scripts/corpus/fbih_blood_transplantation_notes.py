"""The notes in meta.json of the acts of fbih_blood_transplantation.py (MH-3092)."""

SEARCH = ("Amendments: act lists of Službene novine FBiH {} on sluzbenilist.ba (gazette_toc.py --gazette fbih; read 2026-12-29, MH-3092): {} "
          "Issues whose page lists no act and whose PDF was not conclusive are not covered (2012/072, 2018/090, 2019/059, 061, 2022/004, 005). "
          "The lists give titles only, so a change inside another act would not show.")
POSITION = ("Paragraphs are not numbered and are cited by position ('stava 1. ovog člana'); list items ('•', cited as 'alineja', '1.') follow "
            "after line breaks. The titles printed between articles are in `section`.")

NOTES = {
    "zakon-o-krvi-i-krvnim-sastojcima": [
        "Law of the Parliament of the Federation of BiH, promulgated by decree 01-02-87/10, Službene novine Federacije BiH 9/10 of 26. 2. 2010, "
        "in force on the eighth day after publication (čl. 66), 6. 3. 2010.",
        "Text: the Bosnian text posted by the Federal Ministry of Health, typed, not a gazette page. scripts/corpus/fbih_blood_transplantation.py "
        "compares it on every run, word for word, with the copy posted by the Ministry of Health of Kanton Sarajevo: they differ in five words, "
        "four of them typing errors of the other copy ('solidar' nosti', 'antitjela' twice, 'sadžavati') and 'PRELAZNE' against 'PRIJELAZNE' in "
        "the title of part XIV. No gazette page was found. The decree and the signatures are left out.",
        SEARCH.format("2010–2026", "none found."),
        "Corrected: the hyphen of 'transfuziju-infektivno', lost at a line end. Everything else is kept as printed, such as 'davaoc' beside "
        "'davalac'.",
        POSITION,
    ],
    "pravilnik-o-blizim-uslovima-prostora-medicinsko-tehnicke-opreme-i-strucnog-kadra-koje-moraju-ispunjavati-transfuzijski-centar-i-odsjek"
    "-za-transfuziju": [
        "Rulebook of the Federal Minister of Health, no. 01-37-3255/11, on the basis of čl. 11 of Zakon o krvi i krvnim sastojcima (9/10); "
        "Službene novine Federacije BiH 29/11 of 25. 5. 2011, in force on the eighth day after publication (čl. 36), 2. 6. 2011.",
        "Text: gazette pages posted by the Ministry of Health of Kanton Sarajevo, with an old Yugoslav font decoded by scripts/corpus/yu_font.py "
        "(scripts/corpus/fbih_blood_transplantation.py). The Bosnian text is taken. Of the Croatian text the copy has only the first three "
        "articles and of the Serbian none, so there is no second text to compare with.",
        SEARCH.format("2011–2026", "none found of this rulebook."),
        "Corrected: 'daljnjem' (the font gives 'daljNJem'), and the line-end breaks of 'sanitarno-higijenskih', 'ovlaštene' (čl. 32) and "
        "'serološkom' (čl. 34). Kept as printed: 'laminar flonj' (čl. 28), 'hladnjak na +4°CL' (čl. 30), '+4st C'.",
        "The list of čl. 34 goes a), b), c), e): the gazette has no d). Čl. 35, on the department for transfusion, stands under the title "
        "'1. Posebni uslovi kadra za transfuzijske centre'; no title '2.' is printed.",
        "Paragraphs are not numbered and are cited by position ('stava 1. ovog člana'); list items follow after line breaks. The titles "
        "printed between articles are in `section`.",
    ],
    "zakon-o-transplantaciji-organa-i-tkiva-u-svrhu-lijecenja": [
        "Law of the Parliament of the Federation of BiH, promulgated by decree 01-02-492/09, Službene novine Federacije BiH 75/09 of 2. 12. 2009, "
        "in force 10. 12. 2009 (čl. 62), with the amendments 95/17 of 8. 12. 2017 (decree 01-02-568-01/17, in force 16. 12. 2017) and 53/24 of "
        "11. 7. 2024 (decree 01-02-1-322-01/24, in force 12. 7. 2024).",
        "No official consolidated text was found. The amendments are applied edit by edit from "
        "scripts/corpus/amendments/fbih-zakon-o-transplantaciji-organa-i-tkiva-u-svrhu-lijecenja.json by "
        "scripts/corpus/fbih_blood_transplantation.py, which checks that each inserted text is in the Bosnian text of the amending law. The entry "
        "into force of the amending laws (95/17 čl. 19, 53/24 čl. 3) is in amending_acts.jsonl.",
        "Text of 75/09: the Bosnian text posted by the Federal Ministry of Health, compared on every run, word for word, with the gazette pages "
        "posted by the Ministry of Health of Kanton Sarajevo; they differ in two words, where the gazette has the misprints 'skpadu' and "
        "'uskpaditi'. The amending laws are gazette pages posted by the Federal Ministry of Health.",
        SEARCH.format("2009–2026", "95/17 and 53/24, no other."),
        "95/17 čl. 13 replaces 'koje su' by 'koje nisu' in čl. 45 st. 1 tač. 4, where the law prints 'koja su'; applied as 'koja nisu'. 95/17 "
        "čl. 5 quotes 'kao što su koža' where čl. 29 prints 'kao što su: koža'; the words are deleted with the colon. 95/17 čl. 18 deletes čl. 59.",
        "Kept as printed: 'Hercevine' (čl. 41), 'st. 1.1 2.' (čl. 50), 'razm'o tkiva' (čl. 52), 'alijena' (čl. 58), 'postupak. dostavljanja' "
        "(čl. 31, from 95/17), 'procjena historije bolesti darivanja' (čl. 20 st. 6, from 53/24; the Croatian and Serbian texts have the donor's "
        "history). 'darovalac' of 75/09 stands beside 'darivalac' of the amendments.",
        "The law of 2009 does not number its paragraphs and cites them by position; the paragraphs written by the amending laws are numbered "
        "'(1)', and their positions agree with the numbers. The dashes of new list items ('-') stand beside the bullets ('•') of the first text. "
        "The three unnumbered sentences after the list of čl. 20 st. 6 speak of 'ovog stava' and are part of that paragraph.",
    ],
    "zakon-o-lijecenju-neplodnosti-biomedicinski-potpomognutom-oplodnjom": [
        "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 59/18 of 27. 7. 2018, in force 4. 8. 2018 (čl. 74), with "
        "the amendment 44/22 of 8. 6. 2022 (decree 01-02-1-264-01/22), in force 9. 6. 2022 and applied from 1. 1. 2023 (its čl. 5).",
        "No official consolidated text was found. The amendment is applied edit by edit from "
        "scripts/corpus/amendments/fbih-zakon-o-lijecenju-neplodnosti-biomedicinski-potpomognutom-oplodnjom.json by "
        "scripts/corpus/fbih_blood_transplantation.py, which checks that each inserted text is in the Bosnian text of the amending law. Its "
        "transitional provision and its entry into force (44/22 čl. 4, 5) are in amending_acts.jsonl.",
        "Text: gazette pages posted by the Federal Ministry of Health; the Bosnian text is taken. The script compares it on every run with the "
        "Croatian and the Serbian text of the same pages: the same 74 articles and the same numbers, except that čl. 63, 64 and 65 print "
        "'tri do 10 godina' where the other two write 'deset'.",
        SEARCH.format("2018–2026", "44/22, no other."),
        "44/22 čl. 2 replaces čl. 29 st. 1, and moves the cost from compulsory health insurance to the budget of the Federation, but leaves the "
        "article's title '… na teret sredstava obaveznog zdravstvenog osiguranja' as it was.",
        "Kept as printed: 'emriona' (čl. 25), 'transparetnog', 'stava (1) član 16.' (čl. 70). Čl. 19 has two unnumbered paragraphs among the "
        "numbered ones, after (3) and after (5), in the source.",
    ],
}
