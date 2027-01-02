"""The `notes` of the acts fbih_health_workers.py ingests (MH-3091, MH-3329)."""
LISTS = ("the act lists of Službene novine FBiH 2010–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match PACIJEN --match LIJEČNI "
         "--match LJEKAR --match SESTRIN --match PRIMALJ --match PRISTAN; read 2026-12-29, MH-3091; issues whose page lists no act and whose "
         "PDF was not conclusive are not covered: 2012/072, 2018/090, 2019/059, 061, 2022/004, 005). The lists give titles only, so a change "
         "inside another act would not show.")
POSITION = ("Paragraphs are not numbered and are cited by position ('stava 1. ovog člana'); list items follow after line breaks, dashes are "
            "cited as 'alineja'. The titles printed between articles are in `section`; one stands until the next title or part.")
MINISTRY = ("Text: gazette pages with a Unicode text layer posted by the Federal Ministry of Health, as published "
            "(scripts/corpus/fbih_health_workers.py). The Bosnian text is taken; the script checks on every run that the Croatian and the "
            "Serbian text of the same pages have the same articles, paragraphs, list items and numbers, but for the differences it lists. "
            "The decree of promulgation and the signatures are left out.")
PATIENTS = [
    "Law of the Parliament of the Federation of BiH (House of Representatives 25. 5. 2010, House of Peoples 22. 6. 2010; promulgated by decree "
    "01-02-360/10 of 8. 7. 2010), Službene novine Federacije BiH 40/10 of 14. 7. 2010, in force on the eighth day after publication (čl. 83), "
    "22. 7. 2010. It ended the application of čl. 26, 28 st. 5 and 29–34 of the Zakon o zdravstvenoj zaštiti 29/97 (čl. 82).",
    "Text: the Bosnian version of the gazette issue 40/10 (uip-zzh.com, whole issue, text layer in the YU font), with the word spaces, which "
    "that text layer loses, of the retyped Bosnian copy of the Ministry of Health of Kanton Sarajevo (mz.ks.gov.ba, node 7698). The two agree "
    "letter for letter apart from the list dashes, which the copy drops; the script stops at any other difference "
    "(scripts/corpus/fbih_health_workers.py).",
    "Not used: the PDF of the Federal Ministry of Health (Zakon_o_pravima_obavezama_i_odg_pacijenata_40-10.pdf) is the Serbian version in Latin "
    "letters ('PRINCIPI', 'bezbjediti', 'sprovođenje', 'opština').",
    "Amendments: none found in " + LISTS,
    "Kept as printed: 'protivno volje' (čl. 17 st. 4; 'volji' in st. 5), 'invanzivnog', 'invanzivnim' (čl. 21, 22), no full stop at the end of "
    "čl. 52 st. 2, a full stop after item 17 of čl. 76 st. 1, 'kaznit će za prekršaj' without 'se' (čl. 77, 78), 'odredbi član 26, član 28.' (čl. 82).",
    POSITION,
]
DOCTORS = [
    "Law of the Parliament of the Federation of BiH (House of Representatives 28. 11. 2012, House of Peoples 16. 5. 2013; promulgated by decree "
    "01-02-652-02/13 of 9. 7. 2013), Službene novine Federacije BiH 56/13 of 19. 7. 2013, in force on the eighth day after publication (čl. 69), "
    "27. 7. 2013.",
    MINISTRY,
    "Amendments: none found in " + LISTS + " The chambers' rulebooks in 15/26 (common criteria for licences; additional work of doctors) are seen "
    "there, not read.",
    "Corrected: the hyphens of 'stranca-liječnika', 'stranaca-liječnika' (čl. 12, 13), printed at line ends, and the line break before the last "
    "paragraph of čl. 25, which the Croatian and the Serbian text print and čl. 25 st. 4 presupposes ('planom iz stava 3. ovog člana'). Kept as "
    "printed: 'iz tačke 1. stav 3. ovog člana' (čl. 5), 'ovom zakonu' (čl. 12 st. 1), 'u slučajevima iz stava 1. ovog člana' (čl. 14 st. 1), "
    "'bez odlaganje' (čl. 36), 'u okviru koje' (čl. 46), 'člana 62. tač. 2), 5), 7) i 11)' without the paragraph (čl. 63).",
    "The title before čl. 48 is two titles, one above the other: 'Obaveze liječnika iz posebnih oblasti' over čl. 48–56 (čl. 62 tač. 11 cites "
    "them so) and 'Planiranje porodice i regulacija ljudske plodnosti'; `section` joins them with ' / '.",
    POSITION,
]
NURSES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 43/13 of 5. 6. 2013, in force on the eighth day after "
    "publication (čl. 53), 13. 6. 2013.",
    MINISTRY,
    "Amendments: none found in " + LISTS,
    "Corrected: the hyphens and spaces of 'ginekološko-akušerskog/primaljskog' (čl. 4, 16) and 'dijagnostičko-terapeutskom' (čl. 11), printed at "
    "line ends. Kept as printed: 'medicinskih sestara primalja' (čl. 1), 'moralno etičkim', 'u obavljaju' (čl. 35), 'samostalne medicinske "
    "sestre' (čl. 51; čl. 11 st. 6 'samostalno').",
    "Čl. 30 st. 3 prints a dash inside its sentence ('odnosno inostranstvu - može joj biti'), no list item. Čl. 37 is headed by the title "
    "'Obaveze i odgovornosti medicinskih sestara i primalja' of čl. 35.",
    POSITION,
]
CONSENT = [
    "Rulebook of the federal minister of health, 01-37-6560/13 of 20. 11. 2013, Službene novine Federacije BiH 95/13 of 29. 11. 2013, in force on "
    "the eighth day after publication (čl. 9), 7. 12. 2013. Made under čl. 19 st. 5 and čl. 80 of the Zakon o pravima, obavezama i odgovornostima "
    "pacijenata (40/10).",
    "Text: gazette pp. 51–55 posted by the Ministry of Health of Kanton Sarajevo (mz.ks.gov.ba, node 7564), with a Unicode text layer for the "
    "articles; the Bosnian text only, so the script compares no other version (scripts/corpus/fbih_health_workers.py).",
    "Prilog 1 and Prilog 2 are pictures on pp. 52–55, read by eye and transcribed in scripts/corpus/transcribed/"
    "fbih-pravilnik-o-obrascu-saglasnosti-95-13-prilozi.txt: one paragraph per printed row, cells joined by ' | ', '___' for a blank to fill in. "
    "The script checks that the pictures are the ones transcribed. As printed: Prilog 2 has no row '3. ovlaštujem …' and no declaration for a "
    "patient who names another person, which Prilog 1 has.",
    "Amendments: none found in " + LISTS,
    "Kept as printed: 'mogućnošću' (čl. 6, second dash), 'pravima iz zdravstvenog osiguranja' (čl. 6, last dash). Čl. 5 st. 1 is joined over a "
    "column break.",
]
COUNCIL = [
    "Rulebook of the federal minister of health, 01-37-3695/13 of 4. 7. 2013, Službene novine Federacije BiH 55/13 of 17. 7. 2013, in force on the "
    "eighth day after publication (čl. 14), 25. 7. 2013. Made under čl. 20 st. 3 of the Zakon o pravima, obavezama i odgovornostima pacijenata "
    "(40/10). It ended the application of the rulebook of the same title 41/99 (čl. 13), which was not looked for.",
    "Text: gazette pp. 29–30 posted by the Ministry of Health of Kanton Sarajevo (mz.ks.gov.ba, node 7640), with a Unicode text layer "
    "(scripts/corpus/fbih_health_workers.py): the Bosnian text, whole. The pages hold the Serbian text from the end of čl. 7 on; the script "
    "checks that its čl. 8–14 have the same paragraphs, list items and numbers. The Croatian text (p. 28 or before) is not in the file.",
    "Amendments: none found in the act lists of Službene novine FBiH 2013–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih "
    "--match KONZILIJ --match LIJEČNI --match LJEKAR --match PACIJEN; read 2027-01-02, MH-3329; "
    "issues 2018/090, 2019/059, 061, 2022/004, 005 not conclusive). The lists give titles only, so a change inside another act would not show.",
    "The titles '1. Redovni postupak' and '2. Hitni postupak' are in `section`; dashes are cited as 'alineja'. Čl. 6 st. 2 is joined over a "
    "page break. Kept as printed: 'tim doktora … koji čine pored ordinirajućeg doktora, još najmanje tri doktora - specijalisti' (čl. 2; a dash inside "
    "the sentence, no list item), 'Šef odjela, odnosno glavni dežurni doktor odmah … pozivaju' (čl. 7 st. 2).",
]
