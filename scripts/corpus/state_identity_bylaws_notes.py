"""Notes of the state bylaws on the personal number, subsequent entry and special travel documents (state_identity_bylaws.py, MH-1024)."""

TRAVEL = "the Zakon o putnim ispravama Bosne i Hercegovine (corpus/state/zakon-o-putnim-ispravama-bosne-i-hercegovine)"
JMB = "the Zakon o jedinstvenom matičnom broju (corpus/state/zakon-o-jedinstvenom-maticnom-broju)"
ALIENS = "the Zakon o strancima (corpus/state/zakon-o-strancima)"
ASYLUM = "the Zakon o azilu (corpus/state/zakon-o-azilu)"
PAGE = ("Source: the act page of sluzbenilist.ba (free HTML). Every line was looked up, whitespace, dashes and quotation marks removed, in "
        "the free PDF of the whole issue, and the whole act was found there as one passage: identical{}. ")
FORMS = "The forms printed after the act are left out. "
IDDEEA = ("Source: IDDEEA's copy (iddeea.gov.ba, 'Podzakonski akti'), the Croatian text; its text layer is clean. The gazette's pages of "
          "39/02 and 2/09 are not free, so the copy was not compared with them. ")
CHECK = ("Amendments: the act lists of Službeni glasnik BiH {}–2026 (gazette_toc.py --gazette bih, 2026-12-23) list no {}act that amends or "
         "repeals this one; issues whose page lists no act and whose PDF was not conclusive are not covered "
         "(corpus/sources/state.md, MH-1024).")
NAMES = ("'Ministarstvo civilnih poslova i komunikacija Bosne i Hercegovine - MCPK' reads 'Ministarstvo civilnih poslova BiH - MCP' in the "
         "case the sentence needs (2/09 {}). ")
SHARED = "The three acts of 65/16 carry the same number (Broj 06-2-30-4-74/16). "

NOTES = {
    "pravilnik-o-obrascima-nacinu-odredjivanja-izdavanja-ponistavanja-i-zamjene-jedinstvenog-maticnog-broja": [
        "Issued by the Ministry of Civil Affairs and Communications of BiH under čl. 55 st. 2 of " + JMB + "; 2. 12. 2002 (Broj "
        "01/1-1296/02); in force on the day of publication (čl. 25), 24. 12. 2002. Amended in 2/09 (Broj 15-02-2-5957-SM/08, in force on "
        "the eighth day after publication): not an official consolidated text, the amendment is applied by "
        "scripts/corpus/state_identity_bylaws.py from scripts/corpus/amendments/. (MH-1024)",
        IDDEEA + FORMS.strip(),
        NAMES.format("čl. 10") + "The amendment quotes some words otherwise than IDDEEA's copy of 39/02 prints them (e.g. 'središnjoj' "
        "for 'centralnoj' in čl. 13); the replacement is applied to the corresponding words and its own wording kept.",
        CHECK.format("2002", "later "),
    ],
    "pravilnik-o-nacinu-odredjivanja-jedinstvenog-maticnog-broja-stranim-drzavljanima": [
        "Issued by the Ministry of Civil Affairs and Communications of BiH under čl. 55 st. 2 of " + JMB + "; 2. 12. 2002 (Broj "
        "01/1-1296/02); in force on the day of publication (čl. 8), 24. 12. 2002. Amended in 2/09 (Broj 15-02-2-5030-SM/08, in force on "
        "the eighth day after publication): not an official consolidated text, the amendment is applied by "
        "scripts/corpus/state_identity_bylaws.py from scripts/corpus/amendments/. (MH-1024)",
        IDDEEA.strip(),
        NAMES.format("čl. 3") + "čl. 2 names the 'Zakon o kretanju i boravku stranaca i azilu' (2/09 čl. 1), since replaced by " + ALIENS +
        " and " + ASYLUM + ". 2/09 čl. 2 quotes the act named in čl. 6 as 'o središnjoj evidenciji i razmjeni podataka', where IDDEEA's copy of "
        "39/02 prints 'o centralnoj evidenciji i zaštiti podataka'; the replacement is applied there.",
        CHECK.format("2002", "later "),
    ],
    "pravilnik-o-vrsenju-nadzora-nad-provedbom-zakona-o-jedinstvenom-maticnom-broju": [
        "Issued by the Ministry of Civil Affairs and Communications of BiH under čl. 55 of " + JMB + "; 2. 12. 2002 (Broj 01/1-1296/02); "
        "in force on the day of publication (čl. 7), 24. 12. 2002. The two amending acts of 2/09 do not touch it: it keeps the "
        "ministry's earlier name. The gazette's act list titles it '… nad provođenjem Zakona …'. (MH-1024)",
        IDDEEA.strip(),
        CHECK.format("2002", ""),
    ],
    "uputstvo-o-nacinu-podnosenja-zahtjeva-za-izdavanje-uvjerenja-iz-evidencije-o-jedinstvenom-maticnom-broju-elektronskim-putem": [
        "Issued by the director of the Agency for Identification Documents, Registers and Data Exchange of BiH under čl. 55 st. 3 and čl. "
        "26a of " + JMB + "; 23. 10. 2013 (Broj 15-04/02-2-1212/13). In force on the eighth day after publication (čl. 7), 13. 11. 2013. "
        "(MH-1024)",
        PAGE.format(" but for one word the page misprints ('putempreko'), put right from the PDF").strip(),
        CHECK.format("2009", ""),
    ],
    "uputstvo-o-rasporedu-i-nacinu-definiranja-raspona-cifara-v-grupe-jedinstvenog-maticnog-broja": [
        "Issued by the Ministry of Civil Affairs of BiH under čl. 55 st. 2 tač. b of " + JMB + "; 14. 11. 2013 (Broj 06-1-30-2-2369/13); "
        "published 22. 11. 2013. (MH-1024)",
        PAGE.format("").strip(),
        CHECK.format("2009", ""),
    ],
    "uputstvo-o-naknadnom-upisu-cinjenice-rodjenja-i-cinjenice-drzavljanstva-u-maticne-knjige": [
        "Issued by the Minister of Civil Affairs of BiH under čl. 37 and 43 of the Zakon o državljanstvu Bosne i Hercegovine (4/97 … "
        "87/13); 5. 4. 2016 (Broj 06-1-30-2-759/16). In force on the eighth day after publication (čl. 9), 4. 5. 2016. It replaces the "
        "instruction of 27/00 and 57/09 (čl. 8). (MH-1024)",
        PAGE.format(" but for the misprint 'Uptustva' and a missing full stop (čl. 8) of the page, put right from the PDF").strip(),
        CHECK.format("2009", ""),
    ],
    "pravilnik-o-izdavanju-diplomatskih-pasosa": [
        "Issued by the Minister of Foreign Affairs of BiH under čl. 13 st. 2 and čl. 32 st. 1 of " + TRAVEL + "; 1. 12. 2014 (Broj "
        "08/2-02-1-38886/14). In force on the eighth day after publication (čl. 11 st. 3), 17. 12. 2014. Amended in 28/18 (Broj "
        "08-1-02-2-4431/18) and 36/20 (Broj 08/2-02-2-132/20): not an official consolidated text, the amendments are applied by "
        "scripts/corpus/state_identity_bylaws.py from scripts/corpus/amendments/. (MH-1024)",
        PAGE.format(" but for three punctuation marks of the page of 95/14, put right from the PDF")
        + "Cyrillic letters that stand in Latin words of 28/18 and 36/20 are written in Latin.",
        "The lists of office holders 'A' and 'B' printed after the act are the entries 'Lista A' and 'Lista B' after the articles.",
        CHECK.format("2009", "later "),
    ],
    "pravilnik-o-izdavanju-sluzbenih-pasosa-i-viza": [
        "Issued by the Minister of Civil Affairs of BiH under čl. 13 of " + TRAVEL + "; 23. 12. 2021 (Broj 06-02-2-7055/21). In force on "
        "the eighth day after publication (čl. 17), 5. 1. 2022. It replaces the rulebook of 42/16 and 16/19. (MH-1024)",
        PAGE.format("") + "čl. 15 begins with '(2)' in the gazette too: no paragraph is missing from this text.",
        CHECK.format("2009", ""),
    ],
    "pravilnik-o-putnoj-ispravi-za-izbjeglice": [
        "Issued by the Ministry of Civil Affairs of BiH under čl. 81 st. 2 of " + ASYLUM + " after consulting the Ministry of Security; "
        "15. 8. 2016. In force on the eighth day after publication (čl. 17), 10. 9. 2016. It replaces 80/09. " + SHARED + "(MH-1024)",
        PAGE.format("") + "Cyrillic letters in Latin words are written in Latin. The annex on the protection elements is classified and "
        "not published (čl. 4 st. 3).",
        CHECK.format("2009", ""),
    ],
    "pravilnik-o-putnoj-ispravi-za-lice-bez-drzavljanstva": [
        "Issued by the Ministry of Civil Affairs of BiH under čl. 46 st. 2 of " + ALIENS + "; 15. 8. 2016. In force on the eighth day "
        "after publication (čl. 17), 10. 9. 2016. It replaces 80/09. " + SHARED + "(MH-1024)",
        PAGE.format("") + "Cyrillic letters in Latin words are written in Latin. The annex on the protection elements is classified and "
        "not published (čl. 4 st. 3).",
        "Printed slips kept: čl. 4 st. 4 has no verb, čl. 5 st. 1 no subject; čl. 13 st. 7 breaks its sentence with a stray 'a.' and "
        "cites st. (8), while the delivery is in st. (6).",
        CHECK.format("2009", ""),
    ],
    "pravilnik-o-putnom-listu-za-stranca": [
        "Issued by the Ministry of Civil Affairs of BiH under čl. 46 st. 2 of " + ALIENS + "; 23. 8. 2016. In force on the eighth day "
        "after publication (čl. 12), 10. 9. 2016. It replaces 80/09 and 9/15. " + SHARED + "(MH-1024)",
        PAGE.format("") + "Cyrillic letters in Latin words are written in Latin. " + FORMS.strip(),
        CHECK.format("2009", ""),
    ],
    "pravilnik-o-izgledu-i-sadrzaju-zahtjeva-za-izdavanje-putne-isprave-za-lica-bez-drzavljanstva-i-putnog-lista-za-strance": [
        "Issued by the Ministry of Security of BiH under čl. 46 st. 1 and čl. 142 st. 2 tač. a of " + ALIENS + "; 25. 5. 2016 (Broj "
        "06-02-1-266/16-9). In force on the eighth day after publication (čl. 9), 11. 6. 2016. It replaces 78/09 except its part on the "
        "refugees' request, which 64/16 replaces. (MH-1024)",
        PAGE.format("") + FORMS.strip(),
        CHECK.format("2009", ""),
    ],
    "pravilnik-o-izgledu-i-sadrzaju-zahtjeva-za-izdavanje-putne-isprave-za-izbjeglice": [
        "Issued by the Ministry of Security of BiH under čl. 81 st. 3 of " + ASYLUM + " and čl. 16 st. 2 of " + TRAVEL + "; 17. 8. 2016 "
        "(Broj 07-02-2-2554-4/16). In force on the eighth day after publication (čl. 8), 7. 9. 2016. It replaces the remaining part of "
        "78/09. (MH-1024)",
        PAGE.format("") + FORMS.strip(),
        CHECK.format("2009", ""),
    ],
}
