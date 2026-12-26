"""Notes and known differences for fbih_health_records.py (MH-2168)."""

KNOWN: dict[tuple[str, str], str] = {
    ("sr", "čl. 38"): "the Serbian text prints st. 1 and 2 as one paragraph",
}

NOTES = [
    "Law of the Parliament of the Federation of BiH (House of Representatives 28. 12. 2011, House of Peoples 7. 3. 2012; promulgated by decree "
    "01-02-369/12 of 13. 4. 2012), Službene novine Federacije BiH 37/12 of 3. 5. 2012 (act 734), in force on the eighth day after publication "
    "(čl. 77), 11. 5. 2012. It ended the application of the law of the same name taken over from the Republic (Službeni list RBiH 2/92 and "
    "13/94; čl. 76), but for the implementing rules kept by čl. 72 st. 3.",
    "Text: gazette pages with a Unicode text layer posted by the Federal Ministry of Health, as published "
    "(scripts/corpus/fbih_health_records.py). The Bosnian text is taken; the script checks on every run that the Croatian and the Serbian text "
    "of the same pages have the same articles, paragraphs, list items and numbers (the Serbian prints čl. 38 st. 1 and 2 as one paragraph). "
    "The decree of promulgation and the signatures are left out.",
    "Amendments: none found in the act lists of Službene novine FBiH 2012–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match "
    "EVIDENCIJ --match 'OBLASTI ZDRAVSTVA'; read 2026-12-26, MH-2168; issues whose page lists no act and whose PDF was not conclusive are not "
    "covered: 2012/072, 2018/090, 2019/059, 061, 2022/004, 005). The lists give titles only, so a change inside another act would not show.",
    "Implementing rulebooks seen in the act lists: on the individual report forms and other auxiliary forms (čl. 55 st. 1; 61/18, 72/"
    "22), in the corpus since MH-2176; on the form and content of the basic medical documentation (čl. 42 st. 2; 61/18, 72/22), in the corpus since MH-2180.",
    "Corrected: the hyphens of 'socijalno-zdravstvene', 'specijalističko-konsultativnu' and 'zdravstveno-inspekcijskog', printed at line ends. "
    "Kept as printed: 'struktuirane' (čl. 2), 'Abgar scor' (čl. 19), 'neinvanzivna, invanzivna' (čl. 26), 'privemene' (čl. 34), 'sabraćaju' "
    "(čl. 54), 'uskladu' (čl. 56), 'odgovorajućih' (čl. 61), 'pakse' (čl. 67), the item h) after d) in čl. 23, the missing 'koja' in čl. 34 "
    "st. 1, the missing full stop of čl. 64 st. 2.",
    "Paragraphs are not numbered and are cited by position ('stava 1. ovog člana'); list items ('a)', '1.', '1)', '-') follow after line breaks.",
]
