"""Notes of fbih_financial_services.py (MH-3149): what each text is, how it was checked, what was kept as published."""

TOC = "act list of Službene novine FBiH on sluzbenilist.ba (gazette_toc.py, MH-3149)"
LISTS = ("Act lists of Službene novine FBiH 2006–2026 (gazette_toc.py --gazette fbih, title searches for microcredit, leasing and users of financial services, "
         "read 2027-01-01, MH-3149; issues 2012/072, 2018/090, 2019/059, 2019/061, 2022/004 and 2022/005 list no act and were not conclusive): {}")
CONSOLIDATION = {
    "status": "unofficial",
    "by": "Federal Ministry of Finance",
    "by_bs": "Federalno ministarstvo finansija",
    "label": "prečišćena neslužbena verzija",
    "evidence": "the Federal Ministry of Finance's unofficial consolidation, headed '- prečišćena neslužbena verzija -'",
}

USERS = [
    "Law of the Parliament of FBiH, Službene novine Federacije BiH 31/14 (23. 4. 2014), in force on the eighth day after publication and applied after six "
    "months from its entry into force (čl. 51). Text: the PDF of the Agencija za bankarstvo FBiH (fba.ba, text layer), not the gazette page.",
    "Zakon o izmjenama i dopunama 59/26 (5. 8. 2026), in force on the eighth day after publication (its čl. 19): applied from the Government of FBiH's register "
    "of laws, whose text was read against the gazette pages 4 and 5 the Agency publishes (a PDF with its letters drawn as outlines). Consolidated here; no "
    "official consolidated text was found.",
    "Compared with the Federal Ministry of Finance's Word file of 31/14: the same words, but for 'sadržiti' there and 'sadržavati' here in čl. 18 st. 1, and "
    "'Član' with a capital inside sentences there.",
    "How 59/26 was read. Čl. 12 and 16 call the only paragraph of čl. 23 'stav (1)'; 31/14 prints it without a number, and so it stays, above the new '(2)'. "
    "Čl. 6 renumbers čl. 8 st. (5)–(8) as (6)–(9) and čl. 16 renumbers the items of čl. 46 st. 1; no reference to them elsewhere is adjusted.",
    "References 59/26 left behind, kept as published: čl. 46 st. 1 tač. 1) and 2) still cite čl. 8 st. (5) and (6), whose rules are now st. (6) and (7). Kept too: "
    "'člana 35. tačka (4)' for stav (4) in čl. 46 st. 1 tač. 20); in čl. 35 st. 1 the words 'i bankomata' stand after 'deviznog računa', where 59/26 čl. 13 puts "
    "them; 'član 17. stav (5) tačka 1)' in čl. 46 st. 1 tač. 14), where čl. 17 has four paragraphs (so in 31/14, tač. 13)); 'člana 48. Ovog zakona' (čl. 49); čl. 3 st. 1 tač. 11) ends in a semicolon.",
    LISTS.format("31/14 and 59/26, no other amending law."),
]

MICROCREDIT = [
    "Law of the Parliament of FBiH, Službene novine Federacije BiH 59/06 (4. 10. 2006), in force on the day after publication (čl. 55); it repealed the law of the "
    "same name 24/00. Zakon o izmjenama i dopunama 59/26 (5. 8. 2026), in force on the day after publication (its čl. 5).",
    "Text: the Federal Ministry of Finance's unofficial consolidation, headed '- prečišćena neslužbena verzija -' (fmf.gov.ba, Word), not an official consolidated text.",
    "Compared word by word with 59/06 and 59/26 in the Government of FBiH's register of laws: every difference from 59/06 is one 59/26 makes (čl. 4 new st. 3, čl. 24a, čl. 45 "
    "and 46), a typing error of the register's page ('oranizaciji', 'djelovi', 'odredma', 'u u roku') or an item number, which that page does not show. 59/26 was read "
    "against the gazette pages 8 and 9 the Agencija za bankarstvo FBiH publishes (letters drawn as outlines).",
    "Paragraphs are not numbered and are cited by position ('stava 1. ovog člana'). 59/26 numbers the paragraphs it writes '(1)', '(2)', …; the Ministry leaves these "
    "numbers out, and they are the positions.",
    "59/06 prints the title '1. Krivična djela' above čl. 47 and no title above čl. 48 (offences); the title is kept at čl. 47 only.",
    "Kept as published: čl. 24 st. 2, the gazette numbers of the repealed Zakon o privrednim društvima 23/99; čl. 49, the Agency's offences commission under the "
    "earlier law on misdemeanours 9/96 and 29/00; 'kaznit se zatvorom' (čl. 47 st. 2); 'mikrokredtne', 'mikrokredtnom' (čl. 39, 42); 'drugom mikrokreditnim društvu' (čl. 29 st. 2).",
    LISTS.format("59/06 and 59/26, no other amending law."),
]

LEASING = [
    "Law of the Parliament of FBiH, Službene novine Federacije BiH 85/08 (26. 12. 2008), as amended by 39/09 (16. 6. 2009), 65/13 (23. 8. 2013), 104/16 (30. 12. 2016) and 36/26 "
    "(15. 5. 2026, in force on the eighth day after publication, its čl. 32). 85/08, 39/09 and 65/13 call it 'Zakon o leasingu', 104/16, 36/26 and the law on users of "
    "financial services 'Zakon o lizingu', the title used here.",
    "Text: the Federal Ministry of Finance's unofficial consolidation, headed '- prečišćena neslužbena verzija -' (fmf.gov.ba, Word, 'Zakon o leasingu'), not an official consolidated text. It keeps 'leasing' in the "
    "text of 85/08 and 65/13 and 'lizing' in that of 104/16 and 36/26.",
    "Compared word by word with 85/08 and its four amending laws in the Government of FBiH's register of laws, 'leasing' and 'lizing' read as one word: every word that differs from 85/08 comes from an amending "
    "law, except the spelling 'djejstvo' (čl. 48; 85/08: 'dejstvo'). The Agencija za bankarstvo FBiH's unofficial consolidation of 2026 has the same rules with typing errors of its own "
    "(numbers and headings lost or doubled, čl. 16, 57, 58, 72) and was not used. The gazette pages were not read.",
    "Left out: after čl. 97 the Ministry prints the final articles of 39/09 and 65/13 (entry into force). Čl. 95a is the six-month time limit 36/26 sets for the Agency's rules; "
    "the 'zakon' it speaks of is 36/26.",
    "References the amendments left behind, kept as published: čl. 91 tač. e) cites čl. 30 st. (3), which čl. 30 never had (the Agency's consent is in čl. 30a; 104/16 čl. 20); "
    "čl. 28a st. 4 cites the conditions of st. (2), which stand in st. (3); čl. 30d st. (2), the former st. (4), still says 'u stavu (2) ovog člana' for the "
    "former st. (2), now st. (1) (36/26 čl. 21).",
    LISTS.format("85/08, 39/09, 65/13, 104/16 and 36/26, no other amending law."),
]
