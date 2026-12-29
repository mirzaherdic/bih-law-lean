"""Sources and notes of the acts fbih_security_agencies.py ingests (MH-2920)."""
SLUG = "zakon-o-agencijama-i-unutrasnjim-sluzbama-za-zastitu-ljudi-i-imovine"
TITLE = "Zakon o agencijama i unutrašnjim službama za zaštitu ljudi i imovine"
GOVERNMENT = "https://www.fbihvlada.gov.ba/bosanski/zakoni/"
PAGE_78 = {"name": "33bos.htm", "url": GOVERNMENT + "2008/zakoni/33bos.htm"}
PAGE_67 = {"name": "29bos.html", "url": GOVERNMENT + "2013/zakoni/29bos.html"}
GAZETTE_78 = {"name": "78-08.pdf", "url": "https://web.archive.org/web/2022id_/https://propisi.ks.gov.ba/sites/propisi.ks.gov.ba/files/"
                                          "zakon_o_agencijama_za_zastitu_imovine_0.pdf"}
ADOPTED_67 = {"name": "67-13-usvojeni.pdf", "url": "https://parlamentfbih.gov.ba/dom_naroda/bos/parlament/propisi/usvojeni_p/"
                                                   "ZAKON%20O%20AGENCIJAMA%20O%20UNUTRASNJIM%20SLUZBAMA.pdf"}
PUBLISHED_78 = {"issue": "78/08", "date": "2008-12-10", "source": "act list of the issue on sluzbenilist.ba (gazette_toc.py, MH-2920), item 1275"}
BASE = ("Text of 78/08: the Government's page (Bosnian), compared word by word with the copy of the gazette pages that propisi.ks.gov.ba held (now "
        "in the Internet Archive). Six places of the page were corrected to the gazette ('odgovorno lice', 'o licima zaposlenim', 'unutrašnjih "
        "poslova', the number XI. of the chapter on penalties, 'ovog Zakona' twice); nothing else differs.")
POSITION = "Paragraphs are not numbered in the gazette: a paragraph's number is its position in the article, as the law's own references count them."
CHECK = ("Amendment check (2026-12-29): the act lists of Službene novine Federacije BiH from 2008 to the 100 issues of 2026 then listed "
         "(scripts/corpus/gazette_toc.py --gazette fbih) have 78/08 and 67/13 only. Issues without a conclusive list: 72/12, 90/18, 59/19, 61/19, 4/22, 5/22.")

LAW = {
    "slug": SLUG, "title": TITLE, "rank": "law", "gazette": "Službene novine Federacije BiH 78/08, 67/13", "published": PUBLISHED_78,
    "articles": 86, "by_position": True, "files": [PAGE_78, PAGE_67, GAZETTE_78, ADOPTED_67],
    # 67/13: where the Government's page (left) and the adopted text (right) still differ; the page is kept
    "left": ["dodaju se riječi : | , => ", "općim propisima o radu | . => ", "ministarstvo dalo posebnu saglasnost |  => ,",
             "25 . stav 1 |  => .", "zaštite ne nosi službenu | iskaznicu => iskaznici"],
    "notes": [
        "The law in the version applied since 7. 9. 2013 (67/13, published 30. 8. 2013, in force on the eighth day). NOT AN OFFICIAL "
        "CONSOLIDATED TEXT: 67/13 (53 articles) applied by the project. The version of 11. 12. 2008 to 6. 9. 2013 is the act with '-78-08' "
        "in its folder name.",
        BASE,
        "Text of 67/13: the Government's page (Bosnian), compared word by word with the text the Parliament adopted. Eight slips of the page "
        "were corrected to that text, among them two joined lines: čl. 29 'Zabranjeno je ispaljivati hice upozorenja.' is a paragraph of its "
        "own (st. 4), as in the adopted text and the Croatian page, and čl. 62 and 63 count it so. Five differences of punctuation or "
        "ending remain and the page is kept. The gazette page of 67/13 itself was not found: check a quotation of an amended article "
        "against the gazette before relying on its exact wording.",
        POSITION,
        "čl. 38 and 42 were deleted by 67/13 and are kept as '(brisano)'. 67/13 deleted the title of chapter VII and renamed chapter VI, so "
        "čl. 38–47 stand under chapter VI. Articles printed '26.a' have the id 'čl. 26a'.",
        "Placed by the project because the instruction does not fit the text: čl. 4 st. 2 (67/13 čl. 3 adds words after 'imovine', the "
        "paragraph ends 'na imovinu': added at the end).",
        "References 67/13 left wrong, kept as printed: čl. 13 st. 5 cites st. 1 for the changes of st. 4; čl. 13 st. 6 has 'pet, odnosno deset lica' "
        "where čl. 11 has five and nine; čl. 18 st. 5–7 cite 'stava 2.' and 'stava 4.' as numbered before the new st. 2; čl. 24 st. 3 cites "
        "'stava 6.' where the rulebook is in st. 5; čl. 23 cites 'stavu 2. člana 4.'; čl. 48 st. 1 t. 2 cites čl. 16 st. 4 for the ban of st. 5. "
        "čl. 1, 40, 41, 46, 50 and 52 keep the older term 'služba zaštite'.",
        "Slips kept as printed: 'dugog kantona' (čl. 10a), 'ugorženosti' (čl. 26c), 'odgovono' and 'primijeniti pratnje' (čl. 27), 'do roka do 30, "
        "odnosno do 60 dana određenog' (čl. 60 st. 1), 'uplatnoisplatna' and 'Federalno ministarsvo' (čl. 61).",
        "Bylaws met by title, with what was found of them: corpus/sources/fbih--security-agencies.md. The decree on technical protection 72/15 "
        "(čl. 30 st. 5) is in the corpus.",
        CHECK]}
OLD_LAW = {
    "slug": SLUG + "-78-08", "title": TITLE + " (78/08)", "rank": "law", "gazette": "Službene novine Federacije BiH 78/08",
    "published": PUBLISHED_78, "articles": 67, "by_position": True, "files": [PAGE_78, GAZETTE_78],
    "notes": [
        "EARLIER VERSION: the law as published on 10. 12. 2008, applied from 11. 12. 2008 (čl. 67) to 6. 9. 2013. 67/13 changed it from "
        "7. 9. 2013: the version since then is the act without '-78-08' in its folder name. The gazette number in the title was added by the "
        "project to tell the two apart. It repealed the Zakon o agencijama za zaštitu ljudi i imovine 50/02 (čl. 66), not in the corpus.",
        BASE, POSITION, CHECK]}
DECREE = {
    "slug": "uredba-o-poslovima-tehnicke-zastite", "rank": "bylaw", "gazette": "Službene novine Federacije BiH 72/15",
    "title": "Uredba o poslovima tehničke zaštite koji se odnose na korištenje alarmnih sustava, videonadzora ili drugih tehničkih sredstava i "
             "opreme te poslove intervencije u slučaju aktiviranja alarmnog sustava",
    "published": {"issue": "72/15", "date": "2015-09-18", "source": "act list of the issue on sluzbenilist.ba (gazette_toc.py, MH-2920), item 1294"},
    "articles": 54, "files": [{"name": "72-15.pdf", "url": "https://uip-zzh.com/files/zakoni/79/72-15.pdf"}],
    "notes": [
        "Decree of the Government of the Federation under čl. 30 st. 5 of the Zakon o agencijama i unutrašnjim službama za zaštitu ljudi i "
        "imovine (78/08, 67/13). Published 18. 9. 2015, in force on the eighth day (26. 9. 2015); existing systems to be brought into line "
        "within six months (čl. 53).",
        "Text: the Croatian edition of the gazette issue (text layer of the pages), complete. The Government's page has the Bosnian edition "
        "(bosanski/zakoni/2015/uredbe/23.html), but it is a scan read by machine with many errors; the numbers and periods agree. Title there: "
        "'Uredba o poslovima tehničke zaštite koji se odnose na upotrebu alarmnih sistema, videonadzora ili drugih tehničkih sredstava i opreme "
        "te poslove intervencije u slučaju aktiviranja alarmnog sistema'. The '.doc' of this title on fmup.gov.ba is the draft of July 2014, with "
        "other article numbers: not used.",
        "Kept as printed: 'prizvođača', 'dokumet', 'Pojekt', 'intevencije', 'rezevnih', 'obllika', 'postora', 'ministarstavu'. The heading of čl. 4 "
        "is printed 'Član 4.'. References that do not fit, in čl. 50 st. 1: g) cites čl. 13 st. (2) (the duty is in st. (3)), n) cites čl. 30 "
        "(intervention is čl. 31), p) cites čl. 32 (documents are čl. 34).",
        "Amendment check (2026-12-29): the act lists of Službene novine Federacije BiH to the 100 issues of 2026 then listed have no act "
        "changing 72/15. Issues without a conclusive list since 2015: 90/18, 59/19, 61/19, 4/22, 5/22."]}
