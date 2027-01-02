"""The acts, files and meta.json notes of scripts/corpus/hnk_veterans_bylaws.py (MH-3292)."""

ASSETS = ("https://minio-t0cs4woco0wwgocowo0s8ggo.hnzk.ba/public-dev.storage.gov.cms/organizations/"
          "org_cmnfsxps500f2012sa8oavfbh/assets/")
FILES = {
    "1-24.pdf": ("2026-05-26/uredba-o-jedinstvenim-kriterijima-i-pravilima-za-zapo-ljavan-a92cc238.pdf",
                 "415081eac6fc26ad6571a90d4e86d74a398e2b4da94a22fa52ed9cf6ac9161c4"),
    "5-25.pdf": ("2026-05-26/uredba-o-izmjenama-i-dopunama-uredbe-o-jedinstvenim-kriterij-dd561f45.pdf",
                 "b2952519dd32632796823172b23873e633bb25cd7fe2858bb31c203d514422e4"),
    "6-26.pdf": ("2026-05-26/uredba-o-izmjeni-uredbe-o-jedinstvenim-kriterijima-i-pravili-e6132229.pdf",
                 "725ac52e4605c638b22369491d90ba84587c54b9784841f2e3ae7762723fc8bf"),
    "consolidated-2026-05-26.pdf": ("2026-05-26/uredba-o-jedinstvenim-kriterijima-i-pravilima-za-zapo-ljavan-116d962c.pdf",
                                    "204eea6fcc8b3e42bdffe1a3700fe492886e849c629a84da2ad0e1f8fd07d250"),
    "8-26.pdf": ("2026-05-26/instrukcija-o-bli-oj-primjeni-odredbi-i-kriterija-vrednovanj-19310542.pdf",
                 "4842f002caf7209c8acb389037db49ed632a1836947ff91b4456ca6de7db8c99"),
    "housing-12-25.pdf": ("2026-05-27/pravilnik-o-ostvarivanju-prava-na-stambeno-zbrinjavanje-b-59298dd1.pdf",
                          "aee334d2da4eac11576042ad7f5e7a8e7924fd3e8e0a6d979de6e0637936716b"),
    "self-employment-12-25.pdf": ("2026-05-27/pravilnik-o-postupku-ostvarivanja-prava-na-pomo-u-projektima-06c912cd.pdf",
                                  "ffc1b8275816e87f4198bc15eeff1bac414b20a75282b115e7ecab291d2d8f5d"),
    "14-25.pdf": ("2026-05-27/pravilnik-o-ostvarivanju-prava-na-olak-ice-kod-pla-anja-nakn-29f61373.pdf",
                  "ba022f6667c2a329121cbe7fe81cdb44187bfc0675cfc3ec32513260ced2e76a"),
    "10-24.pdf": ("2026-05-27/pravilnik-o-kriterijima-i-postupku-ostvarivanja-prava-na-med-c413eb45.pdf",
                  "04a440ad4801d2e982422c33e2dd8726bf56aaa1c37fec27f7c450f2a819f1f3"),
}
LAW = "Zakon o dopunskim pravima branilaca i članova njihovih porodica (Službene novine HNK 6/18, 4/21, 7/22, 11/23; in the corpus)"
CHECK = ("Amendment check (MH-3292, 2027-01-02): the Ministry's lists of laws and by-laws (https://mb.hnzk.ba, tables mbhnz-akti-4 and -5, rows dated "
         "26. and 27. 5. 2026) name no {}. No free act list of the canton's gazette was found, so an amendment the Ministry does not list would not show.")
NO_LATER, NONE = CHECK.format("later amendment"), CHECK.format("amendment")
SCAN = "Source: the scanned Bosnian gazette pages posted by the canton's Ministry for veterans ({}); no text layer, transcribed by hand from the page images (scripts/corpus/transcribed/)."
ACTS = {
    "uredba-o-jedinstvenim-kriterijima-i-pravilima-za-zaposljavanje-branilaca-i-clanova-njihovih-porodica": {
        "title": "Uredba o jedinstvenim kriterijima i pravilima za zapošljavanje branilaca i članova njihovih porodica u Hercegovačko-neretvanskom kantonu",
        "rank": "bylaw", "gazette": "1/24, 5/25, 6/26", "published": "2024-01-29", "articles": 9,
        "transcribed": "uredba-o-jedinstvenim-kriterijima-zaposljavanje-branilaca-1-24",
        "files": ["1-24.pdf", "5-25.pdf", "6-26.pdf", "consolidated-2026-05-26.pdf"], "compared": "consolidated-2026-05-26.pdf",
        "amended_by": {"5/25": "5-25.pdf", "6/26": "6-26.pdf"},
        "notes": [
            "Original text: Službene novine HNK 1/24 of 29. 1. 2024 (item 1, pp. 3–5; Government of the canton, 11th session, 23. 1. 2024, Broj: 01-1-02-192/24), under čl. 18 of the " + LAW
            + ". In force on the eighth day after its publication (čl. 9): 6. 2. 2024.",
            "Amended by 5/25 of 13. 3. 2025 (item 165; Broj: 01-1-02-436/25 of 3. 3. 2025), in force 21. 3. 2025: čl. 1, 3 and 4, the percentages and a new st. (2) of čl. 5, the "
            "supervision of čl. 6, čl. 8, and a new Prilog 1.",
            "Amended by 6/26 of 1. 4. 2026 (item 171; Broj: 01-1-02-548/26 of 31. 3. 2026), in force 9. 4. 2026: Prilog 1 replaced again.",
            SCAN.format("https://mb.hnzk.ba/hr/mbhnz-akti-4") + " 5/25 and 6/26 have a text layer. The amendments are applied edit by edit, every inserted text checked against the "
            "amending act. The result was compared letter by letter with the Ministry's unofficial consolidated text of 26. 5. 2026, which differs in two headings of divisions, the "
            "order of two cells and single letters ('a koja su se našla', 'o ispunjavanju', 'u zavisnosti o', 'člana 1. ove Uredbe').",
            "1/24 numbers two paragraphs of čl. 3 '(3)'. 5/25 čl. 2 replaces 'stav (4)', which 1/24 did not print; it is read as the second '(3)', which said the same, as the Ministry's "
            "consolidated text does.",
            "5/25 čl. 4 gives čl. 5 the title '(Vrednovanje)' for '(Vrednovanje prioriteta)'. Before it an invalid of group X had 15 % and a demobilised defender '10 % - 15,4 %', "
            "and row 10 was of the children of an 'umrlog demobilisanog branioca' (now 'demobilisanog branioca').",
            "Čl. 8 st. (3), added by 5/25 čl. 6, counts 15 days 'od dana stupanja na snagu ove Uredbe'; the text does not say whether that is the regulation of 2024 or the amending one. "
            "The Minister's first instruction was of 8. 4. 2025 (not published on the Ministry's lists); the one in force is 8/26, in the corpus.",
            "Printed so and kept: 'jedinica lokalne samouprave' (čl. 1 st. 2, the words 5/25 čl. 1 orders), 'a koje su se našla' (čl. 4 st. 2), 'obavezne su' and 'dokaz o ispunjavanja uslova' (čl. 4 st. 4), "
            "'kantonalnima' (čl. 6), 'da se ista ne nalaze' (Prilog 1). The table of čl. 5 is one line per row, cells joined by ' | '.",
            NO_LATER,
        ]},
    "instrukcija-o-blizoj-primjeni-odredbi-i-kriterija-vrednovanja-prema-uredbi-o-jedinstvenim-kriterijima": {
        "title": "Instrukcija o bližoj primjeni odredbi i kriterija vrednovanja prema Uredbi o jedinstvenim kriterijima i pravilima za zapošljavanje branilaca i članova njihovih "
                 "porodica u Hercegovačko-neretvanskom kantonu",
        "rank": "bylaw", "gazette": "8/26", "published": "2026-05-18", "articles": 10,
        "transcribed": "instrukcija-o-blizoj-primjeni-uredbe-za-zaposljavanje-branilaca-8-26", "files": ["8-26.pdf"],
        "layer": ("I - OSNOVNE ODREDBE", "", None),
        "notes": [
            "Službene novine HNK 8/26 of 18. 5. 2026 (item 356, pp. 190–199; Minister for veterans, Broj: 01-02-1804/26 of 20. 4. 2026), under čl. 8 st. (3) of the Uredba o jedinstvenim "
            "kriterijima i pravilima za zapošljavanje branilaca (1/24, 5/25, 6/26; in the corpus). In force on the eighth day after its publication (čl. 9): 26. 5. 2026. Its čl. 10 ends the "
            "instruction of 8. 4. 2025, broj: 01-02-890/25-10.",
            "Source: the Bosnian gazette pages posted by the canton's Ministry for veterans (https://mb.hnzk.ba/hr/mbhnz-akti-4), with a text layer. Tables are set one line per row, cells joined by "
            "' | ', from a rendering; the form of Prilog 1 (pp. 198–199) is printed turned. Every cell is in the layer and every letter and digit is accounted for.",
            "Čl. 7 st. (1) holds three parts printed '(1.1.)', '(1.2.)' and '(1.3.)'; they are lines of st. (1). Čl. 8 numbers only its second paragraph, '(2)'.",
            "Čl. 8 row 8 reckons a war invalid of group VIII at 15,6 %, where čl. 7 (1.2.) row 4 and the example of its row 8 give group VIII 16,1 %: kept as printed.",
            "Čl. 7 row 1 explains a child 'bez oba roditelja' as one 'čiji je jedan roditelj poginuo, umro, nestao': kept as printed.",
            NONE,
        ]},
    "pravilnik-o-ostvarivanju-prava-na-stambeno-zbrinjavanje": {
        "title": "Pravilnik o ostvarivanju prava na stambeno zbrinjavanje",
        "rank": "bylaw", "gazette": "12/25", "published": "2025-08-06", "articles": 41,
        "transcribed": "pravilnik-o-stambenom-zbrinjavanju-12-25", "files": ["housing-12-25.pdf"],
        "notes": [
            "Službene novine HNK 12/25 of 6. 8. 2025 (item 558, pp. 12–21; Minister for veterans, Broj: 01-02-2683/25 of 1. 7. 2025), under čl. 23 and čl. 42 st. (2) of the " + LAW + ".",
            "Čl. 41: in force 'davanjem saglasnosti Vlade', applied from the day after its publication: 7. 8. 2025. The day the Government gave its consent is not in the rulebook. Its čl. 40 ends the "
            "earlier rulebook of the same name (2/19, 7/21, 2/23).",
            SCAN.format("https://mb.hnzk.ba/hr/mbhnz-akti-5"),
            "Printed so and kept: 'odbrambeno - oslobodilački' with spaces, 'Hercegovačko–neretvanskog' with a dash, 'općih' beside 'opštih uslova', 'finansija' beside 'financija', 'sanaciji individualnog "
            "stambenog objekta' as the second indent of čl. 16 st. (2) b), 'koje rješenjem imenuje Ministar' (čl. 25), 'u članu 29. stava (1)' (čl. 30), 'obveznu' (čl. 34), 'starija tri (3) godine' (čl. 32), 'za ostvarivanja prava' (čl. 33).",
            NONE,
        ]},
    "pravilnik-o-postupku-ostvarivanja-prava-na-pomoc-u-projektima-samozaposljavanja": {
        "title": "Pravilnik o postupku ostvarivanja prava na pomoć u projektima samozapošljavanja, otvaranja radnih mjesta i drugih oblika radnog angažovanja",
        "rank": "bylaw", "gazette": "12/25", "published": "2025-08-06", "articles": 25,
        "transcribed": "pravilnik-o-pomoci-u-projektima-samozaposljavanja-12-25", "files": ["self-employment-12-25.pdf"],
        "notes": [
            "Službene novine HNK 12/25 of 6. 8. 2025 (item 559, pp. 21–25; Minister for veterans, Broj: 01-02-2717/25 of 3. 7. 2025), under čl. 20 and čl. 42 st. (2) of the " + LAW + ".",
            "Čl. 25: in force 'davanjem saglasnosti Vlade', applied from the day after its publication: 7. 8. 2025. The day the Government gave its consent is not in the rulebook. Its čl. 24 ends the "
            "earlier rulebook (7/23).",
            SCAN.format("https://mb.hnzk.ba/hr/mbhnz-akti-5"),
            "Čl. 22 cites 'članom 46. i 47. Zakona', but no article of the rulebook defines 'Zakon': it means the law named in its preamble. Printed so and kept: 'utvrditi će se', 'propisati će', 'ostvarivati će se', "
            "'slijedećih' and 'da je osnivača ili članova zadruge … najmanje 50%' (čl. 7).",
            NONE,
        ]},
    "pravilnik-o-ostvarivanju-prava-na-olaksice-kod-placanja-naknada-u-obrazovnim-ustanovama": {
        "title": "Pravilnik o ostvarivanju prava na olakšice kod plaćanja naknada u obrazovnim ustanovama",
        "rank": "bylaw", "gazette": "14/25", "published": "2025-09-29", "articles": 13,
        "transcribed": "pravilnik-o-olaksicama-kod-placanja-naknada-14-25", "files": ["14-25.pdf"],
        "layer": ("POGLAVLJE I – OPĆE ODREDBE", "", "Član 11."),
        "notes": [
            "Službene novine HNK 14/25 of 29. 9. 2025 (item 675, pp. 73–77; Minister for veterans, Broj: 01-02-3537/25 of 12. 9. 2025), under čl. 15 and čl. 42 st. (1) of the " + LAW
            + ". In force on the eighth day after its publication (čl. 13): 7. 10. 2025. Its čl. 12 ends the earlier rulebook (10/22).",
            "Source: the Bosnian gazette pages posted by the canton's Ministry for veterans (https://mb.hnzk.ba/hr/mbhnz-akti-5). The text layer of čl. 1–10 gives c and ć as 'č' and leaves the hook "
            "off š and ž ('Služ bene', 'plač anja'): put right word by word, and compared with the layer letter by letter with those letters read alike. Čl. 11–13 (p. 77) are an image, transcribed by hand.",
            "Printed so and kept: 'osiguravaju se Budžetu Kantona' (čl. 9 st. 1), '27. godina' (čl. 2).",
            NONE,
        ]},
    "pravilnik-o-kriterijima-i-postupku-ostvarivanja-prava-na-medicinsku-prevenciju-i-rehabilitaciju": {
        "title": "Pravilnik o kriterijima i postupku ostvarivanja prava na medicinsku prevenciju i rehabilitaciju",
        "rank": "bylaw", "gazette": "10/24", "published": "2024-06-06", "articles": 22,
        "transcribed": "pravilnik-o-medicinskoj-prevenciji-i-rehabilitaciji-10-24", "files": ["10-24.pdf"],
        "layer": ("I. OPĆE ODREDBE", "Bosna i Hercegovina Federacija", None),
        "notes": [
            "Službene novine HNK 10/24 of 6. 6. 2024 (item 446, pp. 26–30; Minister for veterans, Broj: 01-02-2090/24-4, dated '4.6.2004.godine' in print), under čl. 10 and čl. 42 st. (1) of the "
            + LAW + ". In force on the eighth day after its publication (čl. 22): 14. 6. 2024. Its čl. 21 ends the earlier rulebook (2/19, 6/22).",
            "Source: the Bosnian gazette pages posted by the canton's Ministry for veterans (https://mb.hnzk.ba/hr/mbhnz-akti-5), whose text layer runs many words together; word spaces and the "
            "lines of lists are set by hand, and every letter and digit is compared with the layer.",
            "Čl. 11 st. (1) d) and čl. 13 st. (3) e) cite 'lica iz člana 2. stav (3)', though the persons entitled to sports rehabilitation are those of čl. 2 st. (4) (so čl. 7): kept as printed. Čl. 17 "
            "says nothing of applications under čl. 2 st. (4).",
            "Čl. 19 cites 'članom 46. i 47. Zakona', but no article of the rulebook defines 'Zakon': it means the law named in its preamble. Printed so and kept: 'za ostvarivanja navedenog prava' (čl. 1), "
            "'(Podnošenja zahtjeva)' (čl. 12), 'da se radi u teškom oboljenju' (čl. 10), 'te nepostojanja' (čl. 14), 'ugovor /sporazum' (čl. 16).",
            NONE,
        ]},
}
