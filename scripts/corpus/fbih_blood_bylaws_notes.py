"""The notes in meta.json of the acts of fbih_blood_bylaws.py (MH-3342)."""

RULEBOOK = ("Rulebook of the Federal Minister of Health, no. {}, on the basis of {}; Službene novine Federacije BiH {}, in force on the eighth day "
            "after publication ({}), {}.")
TEXT = ("Text: gazette pages posted by the Ministry of Health of Kanton Sarajevo, with an old Yugoslav font decoded by scripts/corpus/yu_font.py "
        "(scripts/corpus/fbih_blood_bylaws.py). Only the Bosnian text is posted, so there is no second text to compare with. The preamble and the "
        "signature are left out.")
SEARCH = ("Amendments: {} Checked in two places. (1) The Federal Ministry of Health's list of regulations, updated 20. 7. 2023 "
          "(fmoh.gov.ba, 'LISTA PROPISA - za WEB'), names the gazettes of every rulebook under the law. (2) The act lists of Službene novine "
          "FBiH 2011–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih; read 2027-01-02, MH-3342). The act lists are not complete: that of "
          "78/11 leaves out the three rulebooks on blood printed in it, and 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 list no act. A change "
          "after July 2023 missing from the lists would not show.")
POSITION = ("Paragraphs are not numbered and are cited by position ('stava 1. ovog člana'); list items ('–', cited as 'alineja', '1.') follow after "
            "line breaks. Titles printed between articles are in `section`.")
ANNEX = ("The annexes are pictures in the gazette pages. They were transcribed by hand (MH-3342, scripts/corpus/transcribed/{}) from enlarged "
         "renderings, one paragraph per printed line or table row, cells joined by ' | ', `___` for a blank. {}")
FORMS = "They are forms; the drawn layout is not kept and empty cells to fill in are left out."

NOTES = {
    "quality": [
        RULEBOOK.format("01-37-8005-2/11", "čl. 18 st. 2 of Zakon o krvi i krvnim sastojcima (9/10)", "78/11 of 16. 11. 2011", "čl. 75", "24. 11. 2011"),
        TEXT,
        SEARCH.format("none found."),
        ANNEX.format("fbih-pravilnik-o-osiguranju-kvaliteta-krvi-78-11-prilozi.txt", FORMS),
        "Corrected: the title 'V. PROSTORI', printed spaced, and the line break before '– datum' in čl. 49. Kept as printed: 'zaposlene osobe krv i krvne "
        "sastojke' without a comma (čl. 21), 'u evidenciju i člana 60.' for 'iz člana 60.' (čl. 62), 'prema kritičnosti' (čl. 71), the same paragraph "
        "twice as st. 1 and st. 6 of čl. 35, and the form 'Zaprimanje i prerada reklamacija' of čl. 71, which Prilog 2 calls 'Zaprimanje i obrada "
        "reklamacija'.",
        POSITION,
    ],
    "technical": [
        RULEBOOK.format("01-37-8005-1/11", "čl. 24 st. 3 and čl. 25 st. 3 of Zakon o krvi i krvnim sastojcima (9/10)", "78/11 of 16. 11. 2011",
                        "čl. 23", "24. 11. 2011"),
        TEXT,
        "Not an official consolidated text. The amending rulebook 79/14 of 26. 9. 2014 (no. 01-37-6183/14, two articles, in force 4. 10. 2014, its čl. 2) is "
        "applied by scripts/corpus/amend.py: the least body weight of a donor in point 1.1 of Prilog 2 is 50 kg instead of 55 kg. It quotes the annex with "
        "'davatelja' where 78/11 prints 'davaoca', and the new row keeps its 'davatelje'.",
        SEARCH.format("79/14, applied; no other found."),
        ANNEX.format("fbih-pravilnik-o-posebnim-tehnickim-zahtjevima-za-krv-78-11-prilozi.txt",
                     "A cell that spans several rows, or is left empty under the cell it continues, is repeated in each row; powers of ten are written "
                     "'10⁹'. Prilog 2 and 3 are tables of rules, Prilog 1 a form."),
        "Čl. 19 holds two tables, whose cells the text layer runs together; they are written row by row and checked against the page's letters. The "
        "degree sign is a letter of the Symbol font, which the text layer gives as '/'.",
        "Kept as printed: 'plazma ćelije krioprecipitat' (čl. 2), 'Zahtjevi za kvalitet i sigurnosti' (title V), 'Temperatura > °C' without a number (Prilog 2, 2.2.1), "
        "'Osobe koje imaju li su imale' (2.4), 'mataboličke', and the rows 'Primatelji stranih transplantata' and 'Aktivna bakterijska infekcija', "
        "whose second cell is empty.",
        POSITION,
    ],
    "tracking": [
        RULEBOOK.format("01-37-8005-3/11", "čl. 43 of Zakon o krvi i krvnim sastojcima (9/10)", "78/11 of 16. 11. 2011", "čl. 18", "24. 11. 2011"),
        TEXT,
        SEARCH.format("none found."),
        ANNEX.format("fbih-pravilnik-o-sistemu-pracenja-krvi-78-11-prilozi.txt", FORMS),
        "Kept as printed: the letter 'O' for the level 0 in čl. 13 (the forms print '0'), 'Nivoi sumnje' there and 'Nivo sumnje' in the forms, 'kvi/krvnog' and "
        "'JMG' in Prilog 5, 'NA' in Prilog 6 for the level that čl. 13 calls 'NE'. Čl. 9 has two paragraphs and its second refers to 'stava 2. alineja "
        "treća', though the list is in the first.",
        POSITION,
    ],
    "education": [
        RULEBOOK.format("01-37-3256/11", "čl. 151 st. 4 of Zakon o zdravstvenoj zaštiti (46/10)", "29/11 of 25. 5. 2011", "čl. 16", "2. 6. 2011"),
        "NOT THE TEXT IN FORCE: the amending rulebook 99/21 of 8. 12. 2021 ('Pravilnik o izmjenama i dopuni Pravilnika o edukaciji u oblasti "
        "transfuzijske medicine …') is not applied, because its text was not found in free sources (corpus/sources/"
        "fbih--blood-transplantation-and-reproduction.md, MH-3092, MH-3342). Which articles it changed is not known. Read this text as the rulebook "
        "from 2. 6. 2011 until 99/21 entered into force.",
        TEXT,
        SEARCH.format("99/21, not applied; no other found."),
        ANNEX.format("fbih-pravilnik-o-edukaciji-transfuzijska-medicina-29-11-prilozi.txt",
                     "The hours of the plan (Prilog 1) add up to the 40 and 60 of čl. 4, which the recipe checks. Prilog 2 is a form."),
        "Kept as printed: 'Edukacije se obavlja' (čl. 5), '2 sat', '3 sat' in Prilog 1, and 'certifikat' in čl. 1 for what čl. 11 calls 'uvjerenje'.",
        POSITION,
    ],
}
