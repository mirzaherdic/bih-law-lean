"""The notes of hbz_school_rules.py (MH-3195): what was read, what was left out and the slips of the printed texts."""


def checked(found: str) -> str:
    return ("Amendment check (MH-3195, 2027-01-01): the text of the free gazette issues of 2005 to 10/25 in the Government's archive was searched for the "
            f"act's title, and the ministry's page was read: {found}. Not searched: four files without a text layer (5/2005, 2/2006, "
            "3/2010, 8/2010), 7/09, 10/21 and 11/21 (not in the archive), the announcement supplements and the issues of 2026 (subscription).")


NONE = "no act amending, correcting or repealing this one was found"
RUN_IN = "Paragraphs are cited by their position, as the act prints no numbers; some of its own references count run-in sentences as paragraphs"
NOTES = {
    "pravilnik-o-nacinima-postupcima-i-elementima-vrednovanja-ucenika-u-osnovnoj-i-srednjoj-skoli": [
        "Original text: Narodne novine Hercegbosanske županije 6/11 of 14. 11. 2011 (pp. 260-265; Broj: 06-01-02-2359/11 of 8. 11. 2011); in force on adoption; "
        "repeals the rulebook of 5/05 (čl. 17). Amended by 9/21 of 27. 12. 2021 (pp. 632-633; adopted 26. 11. 2021, in force on adoption; the page of the ministry says 9/22, the running "
        "header 9/21), applied here. No official consolidated text.",
        "9/21 calls the numbered paragraphs 'točka' of 'stavak 1.'; čl. 2 replaces čl. 14 (8), printed in 6/11 as one numbered and two unnumbered paragraphs, all three replaced. It prints two articles numbered 4.",
        "Unnumbered paragraphs among numbered ones (čl. 5, 7, 8) are kept as entries of their own.",
        "Printed slips kept: 'kuriku1ume', 'inicija1ne', 'glasovno-govomoj', 'mrežnoj -stranici', 'te.', 'ocjenu.Ukoliko'.",
        checked("only 9/21 amends it")],
    "pravilnik-o-odgoju-i-obrazovanju-djece-s-poteskocama-u-razvoju": [
        "Original text: Narodne novine Hercegbosanske županije 8/17 of 4. 9. 2017 (pp. 569-580; Broj: 06-01-38-1938/17 of 24. 7. 2017); in force on adoption; repeals the rulebook of 6/15. "
        "Amended by 3/22 of 28. 2. 2022 (pp. 299-300; Broj: 06-01-34-13/21 of 10. 1. 2022: čl. 16, 17 and 18 st. 3 replaced, čl. 17a inserted), 1/24 of 23. 1. 2024 (p. 78: čl. 17 (2) g)) "
        "and 3/24 of 8. 3. 2024 (p. 222: čl. 17 (1) g), (2) h) and i)), each in force on adoption and applied here. No official consolidated text.",
        "Paragraphs are cited by their position: 8/17 numbers none, while 3/22 prints numbers in the articles it rewrote, which agree with the positions.",
        "The text layer of 3/22 loses glyphs, read on the page image: 'Sufinanciranje', 'Profili', 'sufinanciranje'. Items (h) and (i) of čl. 17 (2) carry the brackets 3/24 prints.",
        "Printed slips kept: 'VSS, VSS ili najmanje 180 ECTS' (čl. 17 (2) a), g)), '-.predmetne nastave', 'stručna spreme', 'članka. 16,', 'najednom oku', 'stoje utvrđeno', 'msnje', 'psihofizičkm', 'precipirati'. "
        "The item 'dodiplomanti i diplomanti …' of the original čl. 17, without a dash, is gone with 3/22.",
        "Privitak 1 (list of kinds and degrees of difficulty) and Privitak 2 (the assistant's diary, a form with empty tables) are included; rows of dots are shortened.",
        checked("only 3/22, 1/24 and 3/24 amend it")],
    "pravilnik-o-polaganju-mature-i-zavrsnog-ispita": [
        "Original text: Narodne novine Hercegbosanske županije 7/05 of 25. 8. 2005 (pp. 236-240; Broj: 06-01-02-497/05); in force on publication; repeals the rulebook of 13/99. Amended by 5/11 of 6. 7. 2011 "
        "(p. 158; adopted 20. 5. 2011: čl. 4 st. 1 a)), 10/17 of 13. 10. 2017 (pp. 778-779; adopted 25. 9. 2017: čl. 6 replaced, new čl. 29, čl. 29-32 renumbered 30-33) and 12/17 of 28. 12. 2017 (p. 853; adopted 19. 10. 2017: "
        "a sentence added to čl. 6), each in force on adoption and applied here. No official consolidated text.",
        "10/17 čl. 2 says 'članak 29. se mijenja i glasi' and then that the former čl. 29-32 become 30-33: read as inserting a new čl. 29, so nothing of 7/05 is lost.",
        "12/17 čl. 1 adds its sentence to 'stavku 5.' of čl. 6 and names only 7/05 and 5/11. Čl. 6 as replaced by 10/17 has two paragraphs; the fifth sentence of the article, the last of the second paragraph, is the limit of ten works, which the added "
        "sentence ('Ova ograničenja …') speaks of, so it is added there.",
        "The parts are numbered 1, III, IV, V; no part II is printed. " + RUN_IN + ". Printed slips kept: 'Narodni novine', 'Hercergbosanske', the full stop before the bracket in the last article but one.",
        checked("only 5/11, 10/17 and 12/17 amend it")],
    "pravilnik-o-nacinu-i-uvjetima-polaganja-popravnih-ispita-u-srednjim-skolama": [
        "Original text: Narodne novine Hercegbosanske županije 7/10 of 5. 8. 2010 (item 172, pp. 339-340; Broj: 06-01-02-2967/09 of 5. 7. 2010); in force on adoption. As published.",
        "Paragraphs are cited by their position, as the act prints no numbers.",
        checked(NONE)],
    "pravilnik-o-strucno-pedagoskom-nadzoru": [
        "Original text: Narodne novine Hercegbosanske županije 7/18 of 22. 10. 2018 (item 289, pp. 481-484; the board of the public institution Zavod za odgoj i obrazovanje, Broj: 27-1/18 of 28. 6. 2018). As published.",
        "The Zavod serves two cantons, Zapadnohercegovačka and Hercegbosanska. The rulebook enters into force after both ministries' consents, by posting on the Zavod's notice board; that date was not found.",
        "Printed slips kept: item l) of čl. 14 printed '1)', 'stručno-peđagoški'.",
        checked(NONE)],
    "pravilnik-o-ocjenjivanju-i-napredovanju-odgojitelja-i-strucnih-suradnika": [
        "Original text: Narodne novine Hercegbosanske županije 4/18 of 27. 4. 2018 (item 116, pp. 239-247; Broj: 06-01-38-672/18 of 19. 3. 2018); in force on adoption. As published.",
        "Čl. 27 repeals the earlier rulebook as published in '9/07'; the gazette printed that rulebook in 9/05 (item 198).",
        "Forms 1 to 6 the rulebook names are not printed on the ministry's gazette pages and are left out. Printed slip kept: 'daje' for 'da je'; the stray space of 'odgoj no-obrazovni' is closed.",
        checked(NONE)],
    "pravilnik-o-upisu-djece-u-osnovnu-skolu": [
        "Original text: Narodne novine Hercegbosanske županije 5/05 of 25. 6. 2005 (pp. 156-158; Broj: 06-01-02-63/05); in force on publication; repeals the rulebook of 13/99 (čl. 21). As published.",
        "The signature block is dated 27. 1. 2005, though čl. 20 cites an opinion of 26. 5. 2005.",
        "A scan without a text layer, transcribed by hand from the page images. Prilozi 1 to 6 (lists and forms) are cited but not printed on the ministry's gazette pages and are left out.",
        RUN_IN + " (čl. 8 cites čl. 3 'stavka 3.' for the list of st. 2, čl. 11 'stavka 3. točke 1.' for the list of st. 2).",
        "Printed slips kept: 'ureduje', 'odnosnu', 'od 1. travnja od 1. srpnja'; item 1 of čl. 7 is printed without its number.",
        "The age limit is now in the Odluka of 5/25 (odluka-o-dobnoj-granici-upisa-djece-u-osnovnu-skolu), which cites this rulebook as in force.",
        checked(NONE)],
    "odluka-o-dobnoj-granici-upisa-djece-u-osnovnu-skolu": [
        "Original text: Narodne novine Hercegbosanske županije 5/25 of 16. 4. 2025 (item 224, p. 718; Broj: 06-34-2-535/25 of 25. 3. 2025); in force on adoption. As published.",
        "Adopted under čl. 41 st. (4) of the Zakon o osnovnom školstvu (12/04, 12/08), as printed. The closing full stop of čl. 3 is not printed. Paragraphs are cited by their position.",
        checked(NONE)],
    "pravilnik-o-osnovnom-umjetnickom-skolovanju": [
        "Original text: Narodne novine Hercegbosanske županije 5/05 of 25. 6. 2005 (pp. 153-156; Broj: 06-01-02-313/05 of 20. 4. 2005); in force on publication; repeals the rulebook of 13/99. As published.",
        "A scan without a text layer, transcribed by hand from the page images.",
        RUN_IN + " (čl. 5 prints in one paragraph the two sentences the act cites as st. 1 and 2). In čl. 4 'članka l.' is read as 'članka 1.'.",
        checked(NONE)],
    "pravilnik-o-osnovnoskolskom-odgoju-i-obrazovanju-darovitih-ucenika": [
        "Original text: Narodne novine Hercegbosanske županije 7/05 of 25. 8. 2005 (item 146, pp. 234-236; Broj: 06-01-02-496/05); in force on publication; repeals the rulebook of 13/99 (čl. 13). As published.",
        RUN_IN + " (čl. 8 cites 'stavka 3., 4.').",
        checked(NONE)],
    "pravilnik-o-srednjoskolskom-obrazovanju-darovitih-ucenika": [
        "Original text: Narodne novine Hercegbosanske županije 7/05 of 25. 8. 2005 (item 148, pp. 240-243; Broj: 06-01-02-498/05); in force on publication; repeals the rulebook of 13/99 (čl. 23). As published.",
        RUN_IN + ".",
        checked(NONE)],
    "odluka-o-elementima-i-kriterijima-za-izbor-kandidata-za-upis-u-srednje-skole": [
        "Original text: Narodne novine Hercegbosanske županije 7/25 of 8. 8. 2025 (item 355, pp. 881-884; Broj: 06-01-34-2-942/25 of 9. 6. 2025); in force on adoption. As published. Čl. 8 ends the earlier decisions "
        "on the same matter (7/22 with its supplement 8/22, 6/23, 7/24), which are therefore not ingested.",
        "Čl. 7 gives weight to the subjects underlined in the list of čl. 6, and the plain text cannot show underlining. Read on the ministry's scan of the decision, the underlined subjects are, in order: "
        "opća gimnazija: hrvatski, strani jezik, matematika; jezična: hrvatski, prvi strani jezik; prirodoslovno-matematička: hrvatski, matematika; four-year schools: strojarstvo and elektrotehnika: matematika, fizika; "
        "ekonomija i trgovina: strani jezik, matematika; ugostiteljstvo i turizam: hrvatski, strani jezik; poljoprivreda: kemija, biologija; prehrana: matematika; obrada drva: kemija; šumarski tehničar and graditeljstvo: matematika, fizika; "
        "tekstil: matematika; zdravstvo: biologija, kemija; kemijski tehničar: kemija, matematika, fizika; three-year schools: strojarstvo: matematika, fizika; automehaničar: tehnička kultura; elektrotehnika: matematika, fizika; "
        "ekonomija i trgovina: hrvatski, strani jezik; poljoprivreda: kemija, biologija; prehrana: matematika, kemija; obrada drva: matematika; graditeljstvo: matematika, fizika; kemijska tehnologija: matematika, fizika, kemija; "
        "tekstil: matematika, kemija; zdravstvo: biologija, kemija; cestovni promet: matematika, tehnička kultura; ugostiteljstvo: hrvatski, strani jezik; autoelektričar: fizika, tehnička kultura; frizer: kemija, likovna kultura; "
        "kozmetičar: biologija, kemija. None in the last group (craft and other schools).",
        "Paragraphs are cited by their position. The yearly decisions on the number of pupils to enrol are quotas for one year and are not ingested.",
        checked("no act amending this one was found; it is the latest of the series")],
    "naputak-o-nacinu-i-obliku-provodjenja-odgojno-obrazovne-podrske-i-strucnog-tretmana": [
        "Original text: Narodne novine Hercegbosanske županije 7/21 of 21. 10. 2021 (item 327, pp. 486-494; Broj: 06-01-02-1980/21 of 20. 8. 2021; not 7/22, as some lists say); in force on adoption. As published.",
        "Čl. 1 speaks of primary schools. The form čl. 28 names is not printed and is left out. Paragraphs are cited by their position. Printed slip kept: an item l) printed '1)'.",
        checked(NONE)],
    "smjernice-za-prevenciju-prepoznavanje-i-zastitu-od-diskriminacije-u-osnovnim-i-srednjim-skolama": [
        "Original text: Narodne novine Hercegbosanske županije 7/24 of 13. 8. 2024 (item 412, pp. 737-744; Broj: 06-01-34-1465/24 of 17. 7. 2024); in force on the eighth day after publication. As published.",
        "The explanation printed after the act (p. 745) and its two short forms (Prilog 1, 2) are left out.",
        "Printed slips kept: čl. 11 goes from (9) to (11), čl. 2 prints item j) inside i), '(l)' for '(1)', 'Hrskupine', 'najednako', 'Hercegovineodredi', 'mjesci'.",
        checked(NONE)],
}
