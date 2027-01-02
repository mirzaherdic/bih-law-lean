"""Notes written into the meta.json of the acts built by zp_social_bylaws.py (MH-3277)."""
from zp_social_bylaws_acts import ACTS

_SOURCE = (
    "Source: whole issues of Narodne novine Županije Posavske in the Government's Proton Drive share, read 2027-01-02 (names and SHA-256 in "
    "source_files). The issues up to 2009 are Word files, the later ones PDFs with a text layer. Text layer and Word text only, no page images compared."
)
_CHECK = (
    "Amendment check (2027-01-02): the text of every issue from 1/03 to 15/26, the last in the share, and the yearly registers were searched for the "
    "act's title, for acts under the same law and for amendments and repeals. Nothing beyond the issues named here. Judgments published only in "
    "Službene novine FBiH were not searched."
)
_EDITS = "Applied by scripts/corpus/amendments/canton-posavski-<slug>.json; no consolidated text holds them."
_FORMS = "The forms printed after the articles are not in the folder."

OWN = {
    "pravilnik-o-postupku-ostvarivanja-prava-iz-zakona-o-zastiti-obitelji-s-djecom": [
        "12/26 of 30. 10. 2026 (pp. 848-849; Broj: 07-02-520-2/26), as published. In force on adoption, 12. 10. 2026. Made under the law on families "
        "with children of 9/26. Čl. 5 ends the rulebook on child allowance of 5/17 and 14/22.",
        "As printed: 'a) a)' (čl. 4 st. (4)).",
    ],
    "odluka-o-utvrdjivanju-visine-novcane-potpore-za-opremu-novorodjenog-djeteta": [
        "12/26 of 30. 10. 2026 (p. 829; Broj: 01-02-649/26), as published. In force on adoption, 15. 10. 2026. Made by the Government under čl. 40 "
        "st. (1) of the law on families with children. It names no earlier decision as ended.",
    ],
    "odluka-o-utvrdjivanju-iznosa-doplatka-za-djecu": [
        "10/26 of 4. 9. 2026 (pp. 648-649; Broj: 01-02-542/26), as published. In force on adoption, 21. 8. 2026, applied from 1. 8. 2026. Čl. 2 ends "
        "the decision of 1/25.",
    ],
    "pravilnik-o-nacinu-naknade-place-za-rad-s-polovinom-punog-radnog-vremena-nakon-isteka-porodiljnog-dopusta": [
        "10/26 of 4. 9. 2026 (pp. 743-744; Broj: 2.2.-05-701-3/26), as published. Made by the canton's health insurance institute, in force on "
        "adoption, 27. 8. 2026. Čl. 10 ends the rulebook of 21/23.",
        "As printed: 'provodi Zavoda' (čl. 2), 'prmjenjuju' (čl. 9), no stop at the end of čl. 10.",
    ],
    "pravilnik-o-nacinu-naknade-place-zaposlenim-majkama-za-vrijeme-trajanja-porodiljnog-dopusta": [
        "10/26 of 4. 9. 2026 (pp. 744-746; Broj: 2.2.-05-701-2/26), as published. Made by the canton's health insurance institute, in force on "
        "adoption, 27. 8. 2026. Čl. 10 ends the rulebook of 3/17, 13/23 and 15/24.",
        "Čl. 5 st. (2) lists the documents with dashes, its last sentence cites them as 'točkom b), c), d), e), f), g)': as printed. So are 'provodi "
        "Zavoda' (čl. 2), 'porodiljina' beside 'porodiljna' and 'izviješće' (čl. 5).",
    ],
    "odluka-o-odredjivanju-novcanog-iznosa-egzistencijalne-novcane-naknade": [
        "Base: 18/23 of 1. 12. 2023 (p. 957; Broj: 01-02-702/23), in force on adoption, 16. 11. 2023, made by the Government under čl. 19a st. (5) of "
        "the law on supplementary rights of veterans. Applied: 8/26 (p. 385; Broj: 01-02-451/26, 25. 6. 2026): 6,00 KM instead of 5,00 KM from "
        "1. 7. 2026. " + _EDITS,
        "The decision is divided into points printed 'I.' to 'III.', entered as articles ('čl. I').",
    ],
    "pravilnik-o-nacinu-i-uvjetima-za-ostvarivanje-prava-na-zdravstveno-osiguranje-branitelja": [
        "Base: 14/20 of 9. 12. 2020 (pp. 1030-1032; Broj: 10-37-297/20), in force on adoption, 7. 12. 2020; čl. 17 ends the rulebook of 1/13 and "
        "13/19. Applied: 6/26 (p. 323; Broj: 10-37-117/26), in force on adoption, 27. 4. 2026: čl. 11 st. 4. " + _EDITS,
        "The folder's name adds 'branitelja' to tell it from the rulebook on health insurance under the law on social protection (11/20).",
        "As printed: the new paragraph of čl. 11 is numbered '4)' and cites a statement under 'članka 1.', which that article does not have (čl. 11 "
        "st. (1) does); čl. 7 st. (1) to (3) each cite the paragraph they stand in; 'psotoji' (čl. 14).",
    ],
    "pravilnik-o-ortopedskim-i-drugim-pomagalima-lijekovima-i-lijecenju": [
        "Base: 14/20 of 9. 12. 2020 (pp. 1021-1024; Broj: 10-37-285-/20), in force on adoption, 20. 11. 2020; čl. 17 ends the rulebook "
        "10-41-48/10 of 4. 1. 2010, which is not in the gazette's share. Applied: 15/23 (p. 818; Broj: 10-37-247/23), in force on adoption, "
        "23. 10. 2023: čl. 5 st. (2) to (4), čl. 8 st. (3), čl. 14 st. (4). " + _EDITS,
        "15/23 replaces the table of aids, shares and periods of čl. 5 st. (2); čl. 5 st. (4) still speaks of the period foreseen for an aid. The "
        "table has no other place in the act.",
        _FORMS,
        "As printed: 'iz članaka 1. Zakona' (čl. 1), 'sufinaciranje', 'sufinasirati', 'stečeoj', 'predhodnom', 'Hercgovine', 'propračuna'.",
    ],
    "pravilnik-o-visini-pomoci-i-postupku-za-odobravanje-pomoci-u-slucaju-smrti": [
        "14/20 of 9. 12. 2020 (pp. 1027-1028; Broj: 10-37-286-/20), as published. In force on adoption, 4. 11. 2020. Čl. 13 ends the rulebook of "
        "9/09 and 6/20 (the amendment of 6/20 is printed again in 7/20).",
        _FORMS,
        "As printed: 'Članka 13.' as the title of čl. 13; 'ostvaruje i člana obitelji' (čl. 2 st. (4)), 'za prethodu godinu' (čl. 3 st. (1)).",
    ],
    "pravilnik-o-kriterijima-visini-i-postupku-za-odobravanje-jednokratne-novcane-pomoci": [
        "9/09 of 12. 11. 2009 (Broj: 10-41-150/09), as published. In force on adoption, 3. 11. 2009. It follows the rulebook of 7/08, made under the "
        "law of 8/06.",
        "Still applied: 14/20 replaced the two other veterans' rulebooks of 9/09 by name and left this one; the law still asks for it (čl. 23), and the "
        "Government's programme for veterans of 1/26 cites it as the rule in use. It "
        "cites the numbers the law of 7/09 had: 'čl. 25 st. 2' and 'čl. 30 st. 2' are today's čl. 23 and 28.",
        _FORMS,
    ],
    "pravilnik-o-sadrzaju-upisnika-ustanova-socijalne-zastite": [
        "11/26 of 3. 10. 2026 (pp. 794-795; Broj: 07-02-468-2/26), as published. In force on adoption, 11. 9. 2026. Čl. 8 ends the rulebook of 7/04.",
        "Prilog 1, the form of the register, is not in the folder: its twelve columns are the twelve items of čl. 2 st. (1).",
    ],
    "pravilnik-o-uvjetima-i-nacinu-ostvarivanja-prava-na-kucnu-njegu-i-pomoc-u-kuci": [
        "6/26 of 16. 5. 2026 (pp. 321-322; Broj: 07-02-259-2/26), as published. In force on adoption, 15. 5. 2026.",
        "As printed: '(4) pravu odlučuje Centar rješenjem.' (čl. 8; 'O pravu' meant), 'Centar zaključuju' (čl. 9), '65. godina' (čl. 3).",
    ],
    "odluka-o-osnovici-za-utvrdjivanje-visine-pomoci-za-uzdrzavanje": [
        "1/25 of 31. 1. 2025 (p. 1; Broj: 01-02-7/25), as published. Made by the Government under čl. 16 st. (1) of the law on social protection, in "
        "force on adoption, 16. 1. 2025, applied from 1. 1. 2025. Čl. 2 ends the decision of 8/06, 1/22 and 1/23.",
    ],
    "pravilnik-o-vodjenju-evidencije-i-dokumentacije-u-domu-za-stare-i-nemocne-osobe": [
        "14/24 of 13. 11. 2024 (p. 899; Broj: 07-02-609-2/24), as published. In force on adoption, 25. 10. 2024.",
        _FORMS,
        "As printed: 'Član 4 .' as the title of čl. 4.",
    ],
    "pravilnik-o-sadrzaju-i-obliku-iskaznice-strucnih-djelatnika-centra-za-socijalni-rad": [
        "5/24 of 19. 4. 2024 (pp. 295-296; Broj: 07-02-260-2/24), as published. In force on adoption, 19. 4. 2024.",
        _FORMS,
    ],
    "pravilnik-o-sudjelovanju-i-nacinu-placanja-korisnika-u-troskovima-smjestaja-izvan-vlastite-obitelji": [
        "Base: 13/21 of 17. 9. 2021 (pp. 804-805; Broj: 07-31-292-3/21, 6. 9. 2021), in force on the eighth day after publication. Applied: 16/21 "
        "(pp. 1077-1078; Broj: 07-31-292-5/21), in force on adoption, 25. 10. 2021: čl. 13, and čl. 14a, which ends the rulebook of 7/04 and 2/12; "
        "5/25 (p. 278; Broj: 07-02-180-1/25), in force on adoption, 31. 3. 2025: čl. 4, 8 and 13. " + _EDITS,
        "5/25 prints the renumbering clause of čl. 4 as its own paragraph '(5) Dosadašnji stavak (3) postaje stavak (5).'. It prints no title with the "
        "new čl. 13, whose old title is kept; its 60 days run from 5/25.",
        "As printed: 'sukladnoovomPravilniku' (čl. 4), 'u skladus člankom 19.' (čl. 7), 'obavit reviziju' (čl. 13); čl. 13 and 14 have one title.",
    ],
    "pravilnik-o-uvjetima-sadrzaju-i-nacinu-provodjenja-pripravnickog-staza-i-polaganju-strucnog-ispita-u-djelatnosti-socijalne-zastite": [
        "Base: 6/21 of 30. 4. 2021 (pp. 199-201; Broj: 07-31-106-2/21, 19. 3. 2021). Applied: 8/21 (p. 319; Broj: 07-31-253-2/21, 1. 6. 2021): čl. 10 "
        "st. (3), čl. 12. Each in force on the eighth day after publication. " + _EDITS,
        "The annexes printed after the articles (1: programme of the internship; 2: booklet; 3: exam subjects by profession; 4 to 6: forms) are not in "
        "the folder.",
        "8/21 prints the two new paragraphs without their numbers ('dodaje se stavak (3) koji glasi: „ Kandidat'); the numbers are added.",
        "As printed: 'službenk', 'povjernstvo' (čl. 12), 'Stručni djelatnik iz članka (1)' (čl. 19 st. (1)).",
    ],
    "pravilnik-o-postupku-i-nacinu-ostvarivanja-prava-na-zdravstveno-osiguranje": [
        "Base: 11/20 of 18. 9. 2020 (pp. 743-744; Broj: 07-33-118-2/20, 9. 9. 2020), in force the day after publication. Applied: 2/26 (p. 122; "
        "Broj: 07-02-72-2/26), in force on adoption, 9. 2. 2026: '18/25' in čl. 1. " + _EDITS,
        _FORMS,
        "The last dash of čl. 2 st. (3) runs three documents together ('osnovi,dokaz o srodstvu, … vjenčanih),dokaz o zajedničkom kućanstvu'): as "
        "printed.",
    ],
    "pravilnik-o-visini-naknade-za-udomitelja-i-naknade-za-izdrzavanje-udomljenika": [
        "11/20 of 18. 9. 2020 (pp. 748-749; Broj: 07-31-127-2/20, 9. 9. 2020), as published. In force the day after publication. Čl. 5 ends the "
        "decision of 4/05 and 2/09.",
    ],
    "pravilnik-o-uvjetima-za-obavljanje-skrbi-izvan-vlastite-obitelji-do-deset-korisnika": [
        "1/19 of 27. 2. 2019 (pp. 26-28; Broj: 07-35-395-3/18, 21. 1. 2019), as published. In force on the eighth day after publication.",
        "As printed: 'iz članka 56. 57.58. 59.' (čl. 2), 'm/2' (čl. 6).",
    ],
    "pravilnik-o-uvjetima-za-osnivanje-i-obavljanje-djelatnosti-domova-za-stare-i-nemocne-osobe": [
        "Base: 10/14 of 15. 12. 2014 (pp. 860-864; Broj: 07-35-351-2/14, 26. 11. 2014), in force on the eighth day after publication. Applied: 3/25 "
        "(pp. 172-173; Broj: 07-02-168-2/25), in force on adoption, 20. 3. 2025: čl. 1, 2, 12, 15, 16 and 19 changed, čl. 21 and 22 deleted. " + _EDITS,
        "Transitional rule of 3/25, not in the text: existing homes bring their work into line within 30 days of its entry into force (čl. 9).",
        "3/25 deletes čl. 22, the clause on the entry into force of the rulebook.",
        "As printed: čl. 16 st. 5) speaks of the decision 'iz stavka 1.' where st. 4) has the decision; čl. 21, now deleted, cited čl. 83 st. 5 of "
        "the law; '500-700 m.²' (čl. 12); a dash before 'kuhanje hrane' in čl. 5, whose item it continues, is dropped.",
    ],
    "odluka-o-uvjetima-postupku-i-nacinu-ostvarivanja-prava-na-jednokratnu-novcanu-pomoc": [
        "2/05 of 7. 3. 2005 (Broj: 07-35-1058/05), as published. In force on adoption, 24. 12. 2004, applied from 1. 1. 2005.",
        "No later act under čl. 36 st. (4) of the law on social protection was found, and none ends this decision.",
    ],
    "pravilnik-o-uvjetima-i-nacinu-ostvarivanja-prava-na-druge-pomoci-iz-socijalne-zastite": [
        "2/05 of 7. 3. 2005 (Broj: 07-35-1057/05), as published. In force on adoption, 24. 12. 2004, applied from 1. 1. 2005. No act that ends it was "
        "found.",
    ],
    "pravilnik-o-uvjetima-i-nacinu-ostvarivanja-prava-na-osposobljavanje-za-samostalan-zivot-i-rad": [
        "7/04 of 19. 11. 2004 (Broj: 07-37-894/04), as published. In force on adoption, 22. 10. 2004. No act that ends it was found.",
        "As printed: 'od osnovice i članka 16.' (čl. 4 st. (3)), 'propada mu u visina' (čl. 7 st. (4)). The entry into force stands in the division on "
        "training for independent life.",
    ],
    "pravilnik-o-uvjetima-glede-prostora-opreme-i-potrebnih-strucnih-i-drugih-djelatnika-centra-za-socijalni-rad": [
        "7/04 of 19. 11. 2004 (Broj: 07-37-897/04, 22. 10. 2004), as published. In force on the eighth day after publication. No act that ends it was "
        "found.",
        "Čl. 7 cites a 'Pravilnik o vrsti domova za djecu i domova za odrasle osobe i njihovim zadaćama …', which was not found in the gazette.",
    ],
    "odluka-o-odredjivanju-centra-za-socijalni-rad-orasje-kao-nadleznog-tijela": [
        "7/04 of 19. 11. 2004 (Broj: 07-35-804/04), as published. Made by the Minister under čl. 73 of the law on social protection, in force on "
        "adoption, 14. 5. 2004. No act that ends it was found.",
        "A rule on competence for the whole canton, not an act of one institution. Its points printed 'I.' to 'IV.' are entered as articles ('čl. I').",
        "As printed: 'u sljedećem poslovima', 'iz toke I.'.",
    ],
}

NOTES = {slug: [_SOURCE, *OWN[slug], _CHECK] for slug in ACTS}
