"""The meta.json records and notes of the HNK primary school law (hnk_primary_school.py, MH-778)."""

META = {"gazette": "Narodne novine Hercegovačko-neretvanske županije 5/00, 4/04, 5/04, 1/14, 7/16, 7/22"}

BY_4_18 = ("4/18 čl. 60 (Zakon o obrazovanju odraslih Hercegovačko-neretvanskog kantona, Službene novine HNK 4/18, in force "
           "on the eighth day after publication)")
FOOTNOTE = ("Danom stupanja na snagu ovoga Zakona prestaju važiti odredbe Poglavlja VI. Zakona o osnovnom odgoju i "
            "obrazovanju („Službene novine HNK“, broj: 5/00, 4/04, 5/04, 1/14 i 7/16)")
REPEALED = {f"čl. {n}": {"by": BY_4_18, "footnote": FOOTNOTE, "kind": "act"} for n in (93, 94)}

NOTES = [
    "UNOFFICIAL TEXT, no gazette page read. The base is the 'PROČIŠĆENI NESLUŽBENI TEKST („Narodne novine HNŽ/K“, broj: "
    "5/00, 4/04, 5/04, 1/14 i 7/16)' of the Zavod za školstvo Mostar (Croatian, typed, 34 pages, made 16. 2. 2022), kept "
    "only by the Wayback Machine. The canton's gazette has no free archive and none of 5/00, 4/04, 5/04, 1/14, 7/16 and "
    "7/22 was found on an official site. Compare a provision with its gazette page before certifying a finding on it.",
    "7/22 (Zakon o izmjenama Zakona o osnovnom odgoju i obrazovanju; item 418, p. 93 of its issue, the next act starting on the "
    "same page; adopted 2. 8. 2022): the text is taken from the Assembly's minutes, not from the gazette. The 'Izvod iz "
    "zapisnika' of the XIX regular session (Broj: 02-02-218/22, both language versions) records the Government's "
    "amendment, 'i on je postao sastavni dio Zakona': 'u članku 97, stavak 4, mijenja se i glasi: direktor škole imenuje se "
    "na razdoblje od 4 godine. Po isteku mandata direktora, škola je dužna osobi osigurat radno mjesto u skladu sa stručnom "
    "spremom i radnom sposobnosti. Članak 2, ovaj zakon stupa na snagu 8.-og dana od dana objave u Narodnim novinama HNŽ-a.' "
    "The Assembly then adopted the law with it. The minutes write down what was read aloud (they misprint 5/00 as '8/04' and "
    "'osigurati' as 'osigurat'; the consolidation says 'ravnatelj', the minutes 'direktor'), so the printed wording may "
    "differ in such words; the Bosnian minutes have 'na period od 4 godine'. The substance is confirmed by the Assembly's news "
    "of 2. 8. 2022 ('kojim se ukida ograničenje mandata ravnatelja osnovnih škola'). The replaced paragraph read: "
    "'Ravnatelja škole imenuje se na razdoblje od 4 (četiri) godine i po isteku prvog mandata ista osoba može u istoj javnoj "
    "školskoj ustanovi biti ponovno imenovana na samo još jedan mandat. Po isteku mandata ravnatelja, škola je dužna osobi "
    "osigurati radno mjesto sukladno stručnoj spremi i radnoj sposobnosti.' The number 7/22 is that of later citations "
    "(schools' notices); the Assembly's 2022 list lacks the issue's heading. The day of publication was not found, so "
    "the day of entry into force is not known.",
    "Chapter VI (čl. 93 and 94, 'Osnovno školovanje odraslih') was repealed by čl. 60 of the Zakon o obrazovanju odraslih HNK (4/18; "
    "gazette pages posted by the Ministry): the headings are kept with no paragraphs and the record is in 'repealed'. "
    "References to adults elsewhere (čl. 1, 2, 32, 118) stand as printed.",
    "A second consolidation differs in substance. OŠ fra Didaka Buntića Čitluk and OŠ Stolac post the same Bosnian text "
    "(made 5. 3. 2021, no gazette numbers; the same 125 articles and lettered ones, the same limit in čl. 97, and a 'Član 126' "
    "on entry into force on the day after publication). Compared paragraph by paragraph (hnk_primary_school.py --compare, "
    "then read). Provisions where it is not only another wording: čl. 14 items 3 and 4 (it adds equipping libraries, school "
    "equipment and expert literature); čl. 22 (no paragraph on the decision on the network; the founder's duty only 'gdje je "
    "to moguće', textbooks 'na jednom od jezika'); čl. 22a (four more paragraphs: exemption from the enrolment area by the "
    "Ministry, its instruction, help to returnees, free movement); čl. 30 st. 2 ('ne otkloni'); čl. 37 st. 3 ('na jednom od tri "
    "službena jezika') and no st. 5 (discrimination of teachers); čl. 37a (instead of the parents' choice under a rulebook, a "
    "list a–e by the share of pupils: 3–5, 6–11, 12–20 and over 20%) and čl. 37b st. 2, which refers to that list; čl. 52 (two more "
    "paragraphs: the school notifies the municipality by 30 June of children enrolled and not enrolled, and of pupils who "
    "stop attending); čl. 65 st. 5 (eighth, not ninth grade); čl. 90 (proposal of the Pedagoški zavod); čl. 92 (see below); čl. 95 "
    "('Pravila ustanove' for 'statut'); čl. 101 st. 2 ('predložiti' for 'naložiti'). The Zavod's text is used because it is "
    "the public institute's and names the issues up to 7/16 it includes. A likely reading, not verified, is that the "
    "schools' copy keeps the 4/04 wording on languages and enrolment areas that 5/04 replaced (the High Representative's order "
    "of 4. 6. 2004 on the Framework Law, item 416 of 5/04, stands between the two); in čl. 52 and 92 the Zavod's text may "
    "simply have lost paragraphs. A finding that rests on one of these provisions, or on something missing from them, needs "
    "the gazette.",
    "Slips of the source, kept as printed: čl. 1 'uređuju se djelatnost', 'kao djela', 'obvezno osnovnog obrazovanje'; čl. 4 'Osiguranju "
    "jednakih'; čl. 12, which defines 'Županija' inside the gazette's name; čl. 18 'izrada statusa' and čl. 96, 104 and 104a 'statusom', "
    "'Statusu' (for 'statut'); čl. 23 'ne podliježe ocijeni'; čl. 30 st. 2 'u određenom roku otkloni' (the sense needs 'ne otkloni'); "
    "čl. 37 st. 3 'sukladno članku 16.stavak 4' (čl. 16 has two paragraphs on municipal needs); čl. 51 'pet i pol (5,5) života'; čl. 58 'uzorno'; "
    "čl. 59 '2, 50'; čl. 65 'nedovoljan (I.)'; čl. 83 'do osmog (VIII.) razreda' beside nine grades; čl. 87 st. 2 'trideset pet (35) neposrednog' "
    "(no 'sati'); čl. 98 st. 2 'propusti iz stavka 1.' (no 'rok'); čl. 104a st. 3 'člankom 25. točka d.' (čl. 25 has no items); čl. 104b st. 2 'ovim "
    "ovlasti' (for 'osim ovlasti'). čl. 92 st. 1 is broken: after 'o oslobađanju djelatnika' the words the schools' copy prints ('od neposrednog "
    "odgojno-obrazovnog rada', a full stop and 'Osnovna škola je dužna radnika') are missing, so two paragraphs run into one.",
    "Text as extracted (scripts/corpus/hnk_primary_school.py): the source's heading lines are left out; headings printed 'Članak "
    "37.a.', '37.b', 'Članak 57.a.', '85.a.', '104.b.' are čl. 37a, 37b, 57a, 85a, 104b. Lines the reader joined or broke were set back to the "
    "source's paragraphs (FIXES). In čl. 12, 18 and 23 the source runs a new paragraph on without a full stop before it; "
    "they are split where the source starts a new line. In čl. 99 item 4 the item '4.a' is printed on a line of its own.",
    "The law numbers no paragraph and cites them by position ('stavka 1. ovog članka'): paragraphs_by_position.",
    "čl. 122a and the schools' copy's čl. 126 are final provisions of amending acts written into the text; 'ovog Zakona' in čl. 122a is "
    "the amending act, whose number the source does not give.",
]

AMENDED = (
    "Amendment check (2026-12-22, MH-778, with MH-202's of 2026-12-20): the Assembly's yearly lists 1998–2024 give 4/04 (item 383), "
    "5/04 (item 424), 1/14 (item 1, Zakon o izmjenama i dopunama), 7/16 (item 396, Zakon o izmjenama; adopted 28. 7. 2016) and "
    "item 418 of 2022, nothing later; the Assembly's posts of 2025–2026 report no act on primary schools, and a school's "
    "notice of 24. 1. 2026 cites the law as '5/00, 4/04, 5/04, 1/14, 7/16 i 7/22'. The gazette's issues of 2025–2026 could not be read.")

COURT = (
    "Constitutional Court of FBiH (MH-1152; the Court's pages in the Internet Archive's copies, read 2026-12-24): "
    "U-2/12 of 22. 5. 2012 (pid=241) found that čl. 13 in part, čl. 15 and čl. 53 breach local self-government, "
    "and U-60/14 of 21. 10. 2015 (17/16; cited in U-20/24) the same of čl. 1, 3 and 4 of 1/14, which had "
    "rewritten them. 7/16 čl. 1-3 replaced those articles again, and U-20/24 of 4. 2. 2025 (pid=948) found that "
    "7/16 čl. 1-3 do not breach it. The text here is that of 7/16, so nothing is removed.")
