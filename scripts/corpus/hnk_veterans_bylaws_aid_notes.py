"""The acts, files and meta.json notes of scripts/corpus/hnk_veterans_bylaws.py for the rulebooks on aid, geriatric centres, retraining,
orthopaedic aids, health insurance, funerals and gravestones (MH-3293)."""

FILES = {
    "7-24.pdf": ("2026-05-27/pravilnik-o-kriterijima-i-postupku-ostvarivanja-prava-na-jed-9fc23bed.pdf",
                 "ca1c16b83413f6441395ed1b584c5ab451000a2844741e45d5c42321e5c984d1"),
    "7-23.pdf": ("2026-05-27/pravilnik-o-uslovima-i-na-inu-ostvarivanja-prava-na-sufinans-92a12a51.pdf",
                 "5562732d2578f72d7e16344d966996d6c361d135b34c1eb1bd10caf40d78e124"),
    "2-19.pdf": ("2026-05-27/pravilnik-o-utvr-ivanju-uslova-kriterija-i-postupka-ostvariv-e6ca540b.pdf",
                 "588f0eeac52ade0c66e886a4a1775b8952984fa109e4f7a5372068cc8b9a29b7"),
    "1-19.pdf": ("2026-05-27/pravilnik-o-kriterijima-i-postupku-ostvarivanja-prava-na-ort-9326f5ae.pdf",
                 "5d6ed3040f7d1ce1c2730b82ccbde9669e6241d7fa9b699d5e9dd999d17eb3c7"),
    "6-21.pdf": ("2026-05-27/pravilnik-o-dopuni-pravilnika-ortopedska-i-druga-pomagala-b-921a3f7a.pdf",
                 "d3b2cc19e80a16857e0d609c65418837115ee609ddacc5dffdccb906c4da7908"),
    "health-8-18.pdf": ("2026-05-27/pravilnik-o-kriterijima-i-postupku-ostvarivanja-prava-na-zdr-538dacb3.pdf",
                        "434b268cd781ffbf367d82c55d7300f301b564ab4bc966d5021c903ee35dbd56"),
    "9-18.pdf": ("2026-05-27/pravilnik-o-kriterijima-i-postupku-ostvarivanja-prava-na-nov-aad157d9.pdf",
                 "645a4b2e7cd2fb1c114c4613ae5fdb4a91312ace87a42328bc1620538c0acb2c"),
    "funeral-8-18.pdf": ("2026-05-26/pravilnik-o-kriterijima-i-postupku-ostvarivanja-prava-na-jed-646649ba.pdf",
                         "569eabcd9a66f9e232129e8893fe0caf617f3ae5183590a8062cd016bf6629ec"),
    "12-22.pdf": ("2026-05-27/pravilnik-o-izmjenama-i-dopunama-tro-kovi-sahrane-d-enaze-c5121b4d.pdf",
                  "ddab04be745386bc6b127174f9e327dca16437a18ff78a16b4b84a5b28e56b33"),
}
LAW = "Zakon o dopunskim pravima branilaca i članova njihovih porodica (Službene novine HNK 6/18, 4/21, 7/22, 11/23; in the corpus)"
LIST = "https://mb.hnzk.ba/hr/mbhnz-akti-5"
CHECK = ("Amendment check (MH-3293, 2027-01-02): the Ministry's list of by-laws (" + LIST + ", rows dated 26. and 27. 5. 2026) still carries this rulebook and names no {} and no "
         "rulebook replacing it. No free act list of the canton's gazette was found, so an act the Ministry does not list would not show.")
NO_LATER, NONE = CHECK.format("later amendment"), CHECK.format("amendment")
SCAN = ("Source: the scanned Bosnian gazette pages posted by the canton's Ministry for veterans (" + LIST + "); no text layer, transcribed by hand from the page images "
        "(scripts/corpus/transcribed/).")
REGISTER = "cites 'članom 46. i 47. Zakona', but no article of the rulebook defines 'Zakon': it means the law named in its preamble."
FORMS = ("{} makes the application form{} part of the rulebook, but the gazette pages posted end with the signature. The Ministry's current forms (https://mb.hnzk.ba, table "
         "mbhnz-akti-16, 14. 9. 2026) are not the gazette's print and are not ingested.")
ACTS = {
    "pravilnik-o-kriterijima-i-postupku-ostvarivanja-prava-na-jednokratnu-novcanu-pomoc-pri-lijecenju-i-za-stanje-socijalne-potrebe": {
        "title": "Pravilnik o kriterijima i postupku ostvarivanja prava na jednokratnu novčanu pomoć pri liječenju i jednokratnu novčanu pomoć za stanje socijalne potrebe",
        "rank": "bylaw", "gazette": "7/24", "published": "2024-05-06", "articles": 20,
        "transcribed": "pravilnik-o-jednokratnoj-novcanoj-pomoci-pri-lijecenju-i-socijalnoj-potrebi-7-24", "files": ["7-24.pdf"],
        "layer": ("I. OPĆE ODREDBE", "Bosna i Hercegovina Federacija", None),
        "notes": [
            "Službene novine HNK 7/24 of 6. 5. 2024 (item 316, pp. 140–144; Minister for veterans, Broj: 01-02-1655/24-4 of 29. 4. 2024), under čl. 8, 35 and 42 st. (1) of the " + LAW
            + ". In force on the eighth day after its publication (čl. 20): 14. 5. 2024. Its čl. 19 ends the earlier rulebook (9/18, 10/22).",
            "Source: the Bosnian gazette pages posted by the canton's Ministry for veterans (" + LIST + "), with a text layer; the text is compared with it letter by letter on every run.",
            "Čl. 15 st. (5) cites 'Odluku iz stava (3) ovog Pravilnika', though the decision is that of st. (2) of the same article: kept as printed. Čl. 11 b) speaks of the aid 'pri liječenju' in the list "
            "for the aid for social need. Čl. 17 " + REGISTER + " Printed so and kept: 'plaće' beside 'plate' (čl. 2), 'organizacione' beside 'organizacijske jedinice', 'za ostvarivanja navedenog prava' (čl. 1).",
            NONE,
        ]},
    "pravilnik-o-uslovima-i-nacinu-ostvarivanja-prava-na-sufinansiranje-troskova-smjestaja-u-gerijatrijske-centre": {
        "title": "Pravilnik o uslovima i načinu ostvarivanja prava na sufinansiranje troškova smještaja u gerijatrijske centre",
        "rank": "bylaw", "gazette": "7/23", "published": "2023-07-07", "articles": 11,
        "transcribed": "pravilnik-o-sufinansiranju-smjestaja-u-gerijatrijske-centre-7-23", "files": ["7-23.pdf"],
        "notes": [
            "Službene novine HNK 7/23 of 7. 7. 2023 (item 489, pp. 147–148; Minister for veterans, Broj: 01-02-2211/23-4 of 16. 6. 2023), under čl. 37 st. (3) of the " + LAW
            + ". In force on the eighth day after its publication (čl. 11): 15. 7. 2023.",
            SCAN + " The page leaves out many spaces between words ('Licačiji', 'nalazine mogu', 'pravaiz'): put in.",
            "Čl. 5 letters its last item 'e)' after 'h)', so the article has two items e). Čl. 3 c) cites 'ustanove iz člana 2. stav (1)', though the institutions are those of st. (2). Kept as printed.",
            "Čl. 9 cites '46. i 47. Zakona', but no article of the rulebook defines 'Zakon': it means the law named in its preamble. Printed so and kept: 'iz član 1.' and 'Licima čiji' (čl. 4 st. 1), "
            "'iz stav (1)' and 'nije objavljena službeni prosjek' (čl. 4 st. 5), 'prava člana 1.' (čl. 8), 'svih činjenica koja su' (čl. 6).",
            NONE,
        ]},
    "pravilnik-o-utvrdjivanju-uslova-kriterija-i-postupka-ostvarivanja-prava-na-doskolovanje-strucno-osposobljavanje-i-prekvalifikaciju": {
        "title": "Pravilnik o utvrđivanju uslova, kriterija i postupka ostvarivanja prava na doškolovanje, stručno osposobljavanje i prekvalifikaciju",
        "rank": "bylaw", "gazette": "2/19", "published": "2019-04-11", "articles": 14,
        "transcribed": "pravilnik-o-doskolovanju-osposobljavanju-i-prekvalifikaciji-2-19", "files": ["2-19.pdf"],
        "notes": [
            "Službene novine HNK 2/19 of 11. 4. 2019 (item 140, pp. 80–82; Minister for veterans, Broj: 12-01-02-698/19-4 of 4. 3. 2019), under čl. 16 and čl. 42 st. (1) of the " + LAW
            + ". In force on the eighth day after its publication (čl. 14): 19. 4. 2019. 4/21 čl. 6 later replaced čl. 16 of the law, whose st. (2) now gives the right to the children of defenders too; čl. 2 of the rulebook does not name them.",
            SCAN,
            "Čl. 12 " + REGISTER + " Printed so and kept: 'uvjeti' beside 'uslova', 'biti će' (čl. 8), 'Komisiju … koje obavlja' (čl. 9), 'kompatibilni' (čl. 5 d).",
            NONE,
        ]},
    "pravilnik-o-kriterijima-i-postupku-ostvarivanja-prava-na-ortopedska-i-druga-pomagala": {
        "title": "Pravilnik o kriterijima i postupku ostvarivanja prava na ortopedska i druga pomagala",
        "rank": "bylaw", "gazette": "1/19, 6/21", "published": "2019-02-22", "articles": 19,
        "transcribed": "pravilnik-o-ortopedskim-i-drugim-pomagalima-1-19", "files": ["1-19.pdf", "6-21.pdf"],
        "amended_by": {"6/21": "pravilnik-o-dopuni-pravilnika-o-ortopedskim-i-drugim-pomagalima-6-21.txt"},
        "notes": [
            "Original text: Službene novine HNK 1/19 of 22. 2. 2019 (item 80, pp. 172–174; Minister for veterans, Broj: 12-01-02-4750/18-5 of 7. 2. 2019), under čl. 9 and čl. 42 st. (1) of the " + LAW
            + ". In force on the eighth day after its publication (čl. 19): 2. 3. 2019. Its čl. 18 ends the earlier rulebook (08/12, 6/15, 6/17).",
            "Amended by 6/21 of 23. 8. 2021 (item 412, p. 83; Broj: 12-01-02-4750/18-19 of 26. 7. 2021), in force 31. 8. 2021: 'dvostrukog' put in čl. 5.",
            "NOT APPLIED, text not found: 6/21 cites the rulebook as '1/19 i 4/19' in both language editions, so Službene novine HNK 4/19 published an amendment or a correction of it. The Ministry's list names only "
            "1/19 and 6/21, and no copy was found (MH-3293). Before a finding rests on a provision of this rulebook, say that 4/19 was not read.",
            "6/21 changes čl. 5 only: čl. 8 st. (1) still limits the refund to 'do novčanog iznosa koji je odobren' by the health insurance institute, where čl. 5 now has 'do dvostrukog novčanog iznosa'.",
            SCAN,
            "Čl. 15 numbers its paragraphs '(1)', '(1)' and '(2)'. Čl. 16 " + REGISTER + " Printed so and kept: 'po ovom Pravilniku podrazumijevaju se' with a small letter (čl. 4), '(Podnošenja zahtjeva)' (čl. 10), "
            "'izvršiti će se' (čl. 13).",
            FORMS.format("Čl. 10 st. (2)", "s (Obrazac br. 1 and 2)"),
            NO_LATER,
        ]},
    "pravilnik-o-kriterijima-i-postupku-ostvarivanja-prava-na-zdravstveno-osiguranje": {
        "title": "Pravilnik o kriterijima i postupku ostvarivanja prava na zdravstveno osiguranje",
        "rank": "bylaw", "gazette": "8/18", "published": "2018-10-30", "articles": 15,
        "transcribed": "pravilnik-o-zdravstvenom-osiguranju-branilaca-8-18", "files": ["health-8-18.pdf"],
        "layer": ("I. OPĆE ODREDBE", "", None),
        "notes": [
            "Službene novine HNK 8/18 of 30. 10. 2018 (item 594, pp. 237–242; Minister for veterans, Broj: 12-01-02-3490/18-4 of 10. 10. 2018), under čl. 7 and čl. 42 st. (1) of the " + LAW
            + ". In force on the eighth day after its publication (čl. 15): 7. 11. 2018. Its čl. 14 ends the earlier rulebook (7/08).",
            "Source: the Bosnian gazette pages posted by the canton's Ministry for veterans (" + LIST + "), with a text layer; word spaces are set by hand, every cell is in the layer and every letter and digit is "
            "accounted for. Obrazac 1 and 2 (pp. 240–242) are entries after the articles, their blanks '___'.",
            "Čl. 12 " + REGISTER + " Printed so and kept: 'ovlaštenog licae' (čl. 6 st. 3), 'Sredstava za realizaciju … osiguravaju se' (čl. 11), 'nad Provođenjem' (čl. 10), '(Podnošenja zahtjeva)' (čl. 4), "
            "'Obvezna dokumentacija' (čl. 5), 'člana njihove porodice' (Obrazac 1); 'Član. 15.' is read as 'Član 15.'.",
            NONE,
        ]},
    "pravilnik-o-kriterijima-i-postupku-ostvarivanja-prava-na-jednokratnu-novcanu-pomoc-za-pokrivanje-troskova-sahrane-dzenaze": {
        "title": "Pravilnik o kriterijima i postupku ostvarivanja prava na jednokratnu novčanu pomoć za pokrivanje troškova sahrane/dženaze",
        "rank": "bylaw", "gazette": "8/18, 12/22", "published": "2018-10-30", "articles": 12,
        "transcribed": "pravilnik-o-pomoci-za-troskove-sahrane-dzenaze-8-18", "files": ["funeral-8-18.pdf", "12-22.pdf"],
        "amended_by": {"12/22": "pravilnik-o-izmjenama-pravilnika-o-pomoci-za-troskove-sahrane-dzenaze-12-22.txt"},
        "notes": [
            "Original text: Službene novine HNK 8/18 of 30. 10. 2018 (item 593, pp. 234–235; Minister for veterans, Broj: 12-01-02-3490/18-5 of 10. 10. 2018), under čl. 30 and čl. 42 st. (1) of the " + LAW
            + ". In force on the eighth day after its publication (čl. 12): 7. 11. 2018. Its čl. 11 ends the earlier rulebook (08/07).",
            "Amended by 12/22 of 22. 12. 2022 (item 838, pp. 245–246; Broj: 12-01-02-5903/22-2 of 21. 12. 2022), in force 30. 12. 2022: recipients of the family disability allowance and children of up to 40 of a "
            "killed defender (čl. 1, 2, 6, 7, 8), fiscal receipts (čl. 3), a time limit of one year (čl. 5 st. 4), eight days to appeal for five (čl. 7).",
            "12/22 čl. 1 adds its words, in the Bosnian edition, 'u članu 2. stav (1) iza riječi „branilaca“', a word that paragraph does not have; the Croatian edition says 'u članku 1. iza riječi „umrlog člana uže "
            "obitelji poginulog, umrlog, nestalog branitelja“'. They are put in čl. 1, as the Croatian edition orders. The Croatian pages read: pravilnik-o-izmjenama-i-dopunama-pravilnika-pokrivanje-tro-k-4f6679ff.pdf "
            "(SHA-256 ee275830e9181a13c723042a3ef01a809ae8f4f60f8e003153a93e0c7e7eecca).",
            "12/22 čl. 4 calls the new paragraph 'stav 4)'; it is numbered '(4)' as the others.",
            SCAN + " The ends of some lines of p. 234 are blurred at the binding; they were read with the Croatian edition beside them (pravilnik-o-kriterijima-i-postupku-ostvarivanja-prava-na-jed-f1a98d2c.pdf, SHA-256 "
            "7a2655a75466d3a60100b60d7958c52cebefa57ef2e85eba1a1f85c2404fbf94).",
            "Čl. 9 " + REGISTER + " Printed so and kept: 'odobriti će se' (čl. 4), 'do visine sredstva' (čl. 8), '(Podnošenja zahtjeva)' (čl. 5), 'za kojeg' (čl. 5 st. 3), 'branioc' (čl. 2).",
            FORMS.format("Čl. 5 st. (2)", " (Obrazac br. 1)"),
            NO_LATER,
        ]},
    "pravilnik-o-kriterijima-i-postupku-ostvarivanja-prava-na-novcanu-pomoc-za-podizanje-nadgrobnog-spomenika-nisana-ili-spomen-obiljezja": {
        "title": "Pravilnik o kriterijima i postupku ostvarivanja prava na novčanu pomoć za pokrivanje troškova podizanja nadgrobnog spomenika/nišana ili spomen obilježja",
        "rank": "bylaw", "gazette": "9/18", "published": "2018-12-04", "articles": 13,
        "transcribed": "pravilnik-o-pomoci-za-nadgrobni-spomenik-nisan-ili-spomen-obiljezje-9-18", "files": ["9-18.pdf"],
        "notes": [
            "Službene novine HNK 9/18 of 4. 12. 2018 (item 653, pp. 113–115; Minister for veterans, Broj: 12-01-02-3823/18- of 14. 11. 2018, the number printed unfinished), under čl. 32 and čl. 42 st. (1) of the "
            + LAW + ". In force on the eighth day after its publication (čl. 13): 12. 12. 2018. Its čl. 12 ends the earlier rulebook (08/07).",
            SCAN,
            "Čl. 10 " + REGISTER + " Printed so and kept: 's idejnim rješenju' (čl. 1), 'nestalog branilaca' and 'branilac' (čl. 2), 'spomenik/nišana' and 'dolikovanja' (čl. 4), 'definsati' and 'odobriti će se' "
            "(čl. 5), 'boračku-invalidsku', 'podnosici' and 'nestale branilaca' (čl. 7), 'iz član 2.' (čl. 8), 'do visine sredstva' (čl. 9).",
            FORMS.format("Čl. 6 st. (2)", "s (Obrazac br. 1 and 2)"),
            NONE,
        ]},
}
