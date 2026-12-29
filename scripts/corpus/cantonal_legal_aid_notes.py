"""Sources, fixes and notes of cantonal_legal_aid.py (MH-2886)."""

# Letters the fonts of the ZDK issues and of KS 19/23 map to other code points.
FONT = str.maketrans({"ĉ": "č", "Ĉ": "Č", "ţ": "ž", "Ţ": "Ž", "Ċ": "đ", "Ď": "đ"})
ZDK = "https://zdk.ba/component/advlisting/?view=download&format=raw&fileId="
LAW = {"slug": "zakon-o-pruzanju-besplatne-pravne-pomoci", "title": "Zakon o pružanju besplatne pravne pomoći", "rank": "law"}
ACTS = {
    "ks": LAW | {
        "jurisdiction": "canton-sarajevo",
        "gazette": "Službene novine Kantona Sarajevo 1/12, 26/14, 40/17, 19/23",
        "url": "https://mpu.ks.gov.ba/sites/mpu.ks.gov.ba/files/2023-10/zakon_o_pruzanju_besplatne_pravne_pomoci.pdf",
        "file": "sn-ks-1-12-26-14-40-17-19-23.pdf",
        "sha256": "5f4ca65b651af430ba632e487609eb917743f444e7eabed20a49d020cba11fde",
        "pages": (1, 6), "yu": True, "amending_pages": [(7, True), (8, True), (9, False)],
        "title_line": "O PRUŽANJU BESPLATNE PRAVNE", "first_line": "POGLAVLJE I. OP", "end": "Broj 01-02-342/12",
        "articles": 49, "layout": [("rada iz st.\n(2) i (3)", "rada iz st. (2) i (3)")],
        "fixes": [("or - gan", "organ", 1), ("or gan", "organ", 15), ("Sta tus", "Status", 2), ("sta tus", "status", 1),
                  ("in valid", "invalid", 1), ("min i mum", "minimum", 1), ("stu pa", "stupa", 1)],
        "published": {"issue": "1/12", "date": "2012-01-09", "source": "the running head of the gazette pages ('Broj 1 – Strana 6 KANTONA SARAJEVO Ponedjeljak, 9. januara 2012.'; the odd pages misprint the year as 2011)"}, "notes": [
            "Original text: 1/12 of 9. 1. 2012 (pp. 5-10; Broj 01-02-342/12, the Assembly's session of 9. 1. 2012); in force on the eighth day after publication (čl. 49: 17. 1. 2012, counted from the date on the gazette's pages; the act list of sluzbenilist.ba dates the issue 17. 2. 2012). Amended by 26/14 of 3. 7. 2014 (Broj 01-02-20133/14; in force 11. 7. 2014: čl. 11 st. (1) h)), 40/17 of 12. 10. 2017 (Broj 01-02-27373/17; in force 20. 10. 2017: čl. 11 st. (1) i), čl. 26 st. (1)) and 19/23 of 27. 4. 2023 (Broj 01-02-12822/23; in force 5. 5. 2023: čl. 26 st. (4)). No official consolidated text was found: the amending laws are applied here (scripts/corpus/amend.py; every inserted word is in an amending law).",
            "Source of the words: the text layer of the Ministry of Justice and Administration's file of the gazette pages. Words its font splits ('or gan', 'Sta tus', 'min i mum') are joined in the recipe (fixes); every other letter is that of the pages.",
            "No later amendment was found to the end of 2026 (corpus/sources/several--legal-aid.md).",
            "Transitional provision of an amending law, not in the articles: 19/23 čl. 2 (30 days for the director of the institute to align the pay rulebook).",
            "The rulebook of čl. 8 and 48 (forms and records, 47/12) was not found: corpus/sources/several--legal-aid.md.",
            "Kept as printed: 'fondacija registrovane' (čl. 3 h), čl. 24 st. (2)); čl. 11 st. (1) keeps the 'i' after item f) and has 'Hercegovim' in item i); čl. 28 st. (2) cites 'stava (2) ovog člana', that is itself (meant: st. (1)); 'osim ako korisnik nije imenovao drugog zastupnika' (čl. 30 st. (2)), where the sense asks for the opposite; plural verbs with 'Nadležni organ' (čl. 36 st. (2), 37 st. (2)); 'stava (1) ovog zakona' (čl. 46 st. (2), twice); 'punoljenih' (čl. 48); no full stop at the end of čl. 20 st. (2).",
        ]},
    "zdk": LAW | {
        "jurisdiction": "canton-zenicko-dobojski", "gazette": "Službene novine Zeničko-dobojskog kantona 1/14",
        "url": ZDK + "7341", "file": "1-14.pdf",
        "sha256": "2fa6eb29329882255d82c9aee0c3f2b263b511fbe94c454c86f9eb2a082b7811",
        "pages": (71, 79), "title_line": "O PRUŽANJU BESPLATNE PRAVNE", "first_line": "DIO PRVI", "end": "Broj: 01-02-27579/13",
        "articles": 52, "layout": [],
        "fixes": [("Zeničkodobojskom", "Zeničko-dobojskom", 2), ("Zeničkodobojskog", "Zeničko-dobojskog", 1)],
        "published": {"issue": "1/14", "date": "2014-01-30", "source": "the masthead of the issue ('Godina XIX - Broj 1 ZENICA, četvrtak, 30.01.2014.')"}, "notes": [
            "Original text: 1/14 of 30. 1. 2014 (item 3, pp. 71-79; Broj 01-02-27579/13, the Assembly's 51st session, 30. 12. 2013); in force on the eighth day after publication (čl. 52: 7. 2. 2014). As published; no amendment was found to 29/26 (text of the issues and yearly registers; the register of 2014 is a scan without text: corpus/sources/several--legal-aid.md).",
            "Source of the words: the text layer of the whole issue (Bosnian edition) on the canton's site. The font's code points for č, ž and đ are mapped in the recipe; three 'Zeničkodobojsk-' joined at a line end have their hyphen back.",
            "Carried out by two rulebooks of 2/14, both in the corpus: forms and records (čl. 9 st. (2), 16 st. (1), 51) and office days (čl. 27 st. (2), 51).",
            "References that miss as printed: čl. 14 cites 'člana 13. stav (1)', but čl. 13 numbers no paragraph.",
            "Kept as printed: čl. 13 has 'i' after h) and two more items; čl. 23 st. (1) ends with a comma after d), and st. (2) prints 'Službene novine Federacije Bosni Hercegovine br.35/03' without the closing quotation mark; čl. 21 st. (3) annuls a 'rješenje o pružanju pravne pomoći', although čl. 18 does not name the form of the decision; čl. 4 e) 'Porodičnim zakonom'; 'brane' for one counsel (čl. 39 st. (1)); 'punoljenih' (čl. 51).",
        ]},
    "zdk-forms": {
        "slug": "pravilnik-o-obrascima-nacinu-vodjenja-i-sadrzaju-evidencija-o-pruzenoj-besplatnoj-pravnoj-pomoci",
        "title": "Pravilnik o obrascima, načinu vođenja i sadržaju evidencija o pruženoj besplatnoj pravnoj pomoći", "rank": "bylaw",
        "jurisdiction": "canton-zenicko-dobojski", "gazette": "Službene novine Zeničko-dobojskog kantona 2/14",
        "url": ZDK + "7343", "file": "2-14.pdf",
        "sha256": "4e0a9f6e58e4688da7328308c477c68a44ceff537866c4bdd30f04c19ab9437d", "pages": (110, 113), "title_line": "PRAVNOJ POMOĆI", "first_line": "DIO PRVI", "end": "Broj: 06-06-4338/14",
        "articles": 30, "layout": [("i to:\nObrazac 3", "i to: Obrazac 3")],
        "fixes": [("administra-tivno tehničke", "administrativno tehničke", 1)],
        "forms": "canton-zenicko-dobojski-obrasci-besplatna-pravna-pomoc-2-14.txt", "form_pages": (114, 127),
        "published": {"issue": "2/14", "date": "2014-05-12", "source": "the masthead of the issue ('Godina XIX - Broj 2 ZENICA, ponedjeljak, 12.05.2014.')"}, "notes": [
            "Original text: 2/14 of 12. 5. 2014 (item 237, pp. 310-327; Broj 06-06-4338/14, 4. 3. 2014; the Minister of Justice and Administration, on the ground of čl. 9 and 51 of the law 1/14); in force on the eighth day after publication (čl. 30: 20. 5. 2014). As published; no amendment was found to 29/26 (corpus/sources/several--legal-aid.md).",
            "The forms are part of the rulebook and stand after čl. 30 as entries of their own ('Obrazac 1' to 'Obrazac 8a'), transcribed by hand and compared letter by letter with the text layer; blanks are '___', cells of a table are joined with ' | '.",
            "Source of the words: the text layer of the whole issue (Bosnian edition) on the canton's site, with the font's code points for č, ž and đ mapped. 'administra-tivno' (čl. 15 st. (4)), divided at a line end, is joined.",
            "The forms and the law do not agree in two places: Obrazac 2 gives 'Rok za rješavanje urednog predmeta: 8 dana', čl. 18 of the law 15 days; Obrazac 3 and 4 measure income by the average pay in the Federation, čl. 15 st. (2) of the law by that in the canton.",
            "Kept as printed: 'oragana' (čl. 15 st. (3)), 'elekronsku' (čl. 15 st. (4)), 'pogrešan upis precrtava' (čl. 17 st. (3)), 'koji prilaže' (čl. 21 st. (1)), the comma at the end of čl. 27 st. (1).",
        ]},
    "zdk-days": {
        "slug": "pravilnik-o-obavljanju-uredovnih-dana-kantonalnog-zavoda-za-pravnu-pomoc",
        "title": "Pravilnik o obavljanju uredovnih dana Kantonalnog zavoda za pravnu pomoć", "rank": "bylaw",
        "jurisdiction": "canton-zenicko-dobojski", "gazette": "Službene novine Zeničko-dobojskog kantona 2/14",
        "url": ZDK + "7343", "file": "2-14.pdf",
        "sha256": "4e0a9f6e58e4688da7328308c477c68a44ceff537866c4bdd30f04c19ab9437d", "pages": (128, 128), "title_line": "o obavljanju uredovnih dana", "first_line": "DIO PRVI",
        "end": "Broj:06/02",
        "articles": 7, "layout": [], "fixes": [],
        "published": {"issue": "2/14", "date": "2014-05-12", "source": "the masthead of the issue ('Godina XIX - Broj 2 ZENICA, ponedjeljak, 12.05.2014.')"}, "notes": [
            "Original text: 2/14 of 12. 5. 2014 (item 238, p. 328; Broj 06/02-34-5173/14, 14. 3. 2014; the Minister of Justice and Administration, on the ground of čl. 51 of the law 1/14); in force on the eighth day after publication (čl. 7: 20. 5. 2014). As published; no amendment was found to 29/26 (corpus/sources/several--legal-aid.md).",
            "Source of the words: the text layer of the whole issue (Bosnian edition) on the canton's site, with the font's code points for č, ž and đ mapped. The rulebook is written in Croatian forms ('Suradnja', 'uvjetima', 'osmoga').",
            "Kept as printed: 'člana (3). stav 2.' (čl. 5); 'rukovoditelj' for the director (čl. 3 st. (2)); the law's title shortened to 'Zakonom o besplatnoj pravnoj pomoći' (čl. 3 st. (3)); no closing quotation mark in čl. 7.",
        ]},
    "tk": LAW | {
        "jurisdiction": "canton-tuzlanski", "gazette": "Službene novine Tuzlanskog kantona 17/23",
        "url": "https://skupstinatk.gov.ba/Dokumenti/sl_novine/2023/Slu%C5%BEbenenovineTK%20BR.17-20223.pdf", "file": "17-23.pdf",
        "sha256": "3829b2da58699bf88e1b6c7e9a157cb4c5a159658735024d17960c8ddae54f5b",
        "pages": (346, 352), "title_line": "O PRUŽANJU BESPLATNE PRAVNE", "first_line": "I. OPĆE ODREDBE", "end": "BOSNA I HERCEGOVINA",
        "articles": 56, "layout": [], "fixes": [],
        "published": {"issue": "17/23", "date": "2023-11-03", "source": "the masthead of the issue ('GODINA 30 • TUZLA, PETAK, 03. NOVEMBAR 2023. GODINE • IZDANJE NA BOSANSKOM JEZIKU • BROJ 17')"}, "notes": [
            "Original text: 17/23 of 3. 11. 2023 (item 978, pp. 2610-2616; Broj 01-02-425-9/22, the Assembly's session of 30. 10. 2023); in force on the eighth day after publication (čl. 56: 11. 11. 2023). It ended the Zakon o pružanju pravne pomoći 10/08, 11/17, 22/21 (čl. 55), under which procedures and requests begun before go on (čl. 54). As published; no amendment was found to 14/26 (registers 2023-2025, issues 1/26 to 14/26: corpus/sources/several--legal-aid.md).",
            "Source of the words: the text layer of the whole issue (Bosnian edition) on the Assembly's site.",
            "The two rulebooks the minister was to issue within six months (čl. 53: records, čl. 9 st. (1); 'Pravni dani', čl. 28 st. (5)) were not found: corpus/sources/several--legal-aid.md.",
            "Kept as printed: the only paragraph of čl. 10 carries the number (1); 'osim ako stranka nije imenovala drugog zastupnika' (čl. 43 st. (2)), where the sense asks for the opposite; 'predhodno' (čl. 30), 'unutrašnoj' (čl. 35 st. (2)); čl. 29 is headed 'Članak' in the gazette.",
        ]},
}
