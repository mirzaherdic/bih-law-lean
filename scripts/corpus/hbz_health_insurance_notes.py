"""Notes for the meta.json files that hbz_health_insurance.py writes (MH-3103)."""

CHECK = ("Amendment check (2026-12-30, MH-3103): the text layers of the free issues of the gazette archive (vladahbz.com, 'Narodne "
         "novine') from 2005 to 10/25 were searched for acts that name this one; {found} Not searched: 2/06, 3/10 and 8/10 (scans "
         "with no text layer) and the issues of 2026 (subscription). ")

NOTES = {
    "zakon-o-zdravstvenom-osiguranju": [
        "Narodne novine Hercegbosanske županije 12/05 (30 December 2005, item 255, from p. 436); adopted by the Assembly on 23. 11. "
        "2005, Broj 01-02-81.2/05; in force on the eighth day after publication (čl. 105).",
        CHECK.format(found="none amends, corrects or annuls it, and acts up to 2024 cite it as '12/05' alone. The work programmes for "
                           "2014 and 2018 planned an amending law; none was found.")
        + "The ministry's register lists the law without an amendment.",
        "The law numbers no paragraph: paragraphs are counted by position, and list items stay in the paragraph that opens the list. "
        "Text printed between the items of a list is kept in the list's paragraph (čl. 18, 77).",
        "Printed as in the gazette (not corrected): 'prijavile L roku', 'vojnog ;-oka' (čl. 16), 'jemorala', 'ost varila' (čl. 59), "
        "'zdravstven li zaštitu', 'premija \"i drugih' (čl. 71), 'olašteno' (čl. 87), '0dnosno' (čl. 96), 'koje se su', 'osobe koje "
        "su radnom odnosu', 'obvaznog', 'godpodarsku'. The items of čl. 101 are numbered 1, 2, 4.",
        "To be read with care: čl. 50 cites 'članka 16. točke 1. i 2.' for the pay compensation that čl. 36 regulates; čl. 48 speaks of a "
        "decision 'donesenog po žalbi' with no appeal mentioned before it; čl. 86 says the institute is managed ('upravlja') by the "
        "management board and čl. 88 by the director."],
    "pravilnik-o-blizim-kriterijima-za-osnivanje-ljekarne-kao-zdravstvene-ustanove": [
        "Narodne novine Hercegbosanske županije 11/17 (26 October 2017, item 416, from p. 807), issued by the minister on 11. 10. 2017, "
        "Broj 09-01-37-111/17; amended by 2/19 (4 March 2019, item 38, p. 66; 29. 1. 2019, Broj 09-01-37-111.2/17), which replaces "
        "čl. 5 st. 3 and is in force on the eighth day after publication. No official consolidated text: 2/19 is applied here.",
        CHECK.format(found="the only one is 2/19, and later acts cite the rulebook as '11/17 i 2/19'."),
        "Printed as in the gazette: the division before čl. 10 is numbered 'VI' after 'III'."],
    "pravilnik-o-pocetku-zavrsetku-i-rasporedu-radnog-vremena-u-ljekarnama": [
        "Narodne novine Hercegbosanske županije 8/17 (4 September 2017, item 283, pp. 566 and 567), issued by the minister on 13. 6. "
        "2017, Broj 09-01-37-59.4/17; in force on the eighth day after publication (čl. 10).",
        CHECK.format(found="none was found.")],
    "pravilnik-o-sadrzaju-i-nacinu-vodjenja-registra-verificiranih-ljekarni": [
        "Narodne novine Hercegbosanske županije 6/14 (19 May 2014, item 165, pp. 527 and 528), issued by the minister on 11. 4. 2014, "
        "Broj 09-01-37-53/14; in force on the eighth day after publication (čl. 6). The pharmacy rulebook 11/17 čl. 14 relies on it.",
        CHECK.format(found="none was found."),
        "The rulebook numbers no paragraph: paragraphs are counted by position. The list of čl. 2 prints two levels with the same bullet: "
        "the kinds of decision, and the data on the responsible person and on employees, are the second level."],
    "pravilnik-o-nacinu-ostvarivanja-prava-na-slobodan-izbor-doktora-medicine-i-doktora-stomatologije": [
        "Narodne novine Hercegovačko-neretvanske županije 10/18 (28 December 2018, item 683, pp. 92 to 94), Broj 06-02-39-2058/18 of 7. 11. "
        "2018; in force on the eighth day after publication (čl. 12). It repeals the rulebook 7/07 and 9/12 (čl. 11).",
        "The only copy found is the insurance institute's scan, which cuts off the left edge of p. 93 (čl. 2 to 6). Letters the scan lacks "
        "stand in square brackets where the word is certain; '[…]' marks what cannot be read, among it the labels of the four items of "
        "čl. 3. Typed from the page images and compared with them a second time.",
        "Amendment check (2026-12-30, MH-3103): the ministry's table of rulebooks and the institute's documents page list no amendment. "
        "The canton's gazette has no free archive, so its later issues were not searched.",
        "Printed as in the gazette: 'podrazumjeva' (čl. 1), 'izabranog doktoru' (čl. 6), 'nakon isteka godinu dana', 'promjeni' (čl. 8), "
        "'stavu' (čl. 9)."],
}
