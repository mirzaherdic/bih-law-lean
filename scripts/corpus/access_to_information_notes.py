"""Notes for meta.json of the acts of access_to_information.py (MH-2331)."""
BIH_OPEN = ("2013: 16; 2014: 91; 2015: 15, 47, 49, 64, 66; 2016: 27, 50, 73; 2017: 31, 61, 63, 65; 2018: 73; 2019: 18, 31, 47, 49, 51, 57, "
            "58, 67, 71; 2020: 3, 5, 9, 11, 19, 37, 42, 50; 2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88; "
            "2023: 33, 67, 69, 73, 89; 2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5")
FBIH_OPEN = "Issues whose list was not conclusive: 2012: 72; 2018: 90; 2019: 59, 61; 2022: 4, 5."
RS_OPEN = ("2001: 2, 3, 7, 12, 13, 16, 18, 20, 22, 23, 27, 30 to 34, 36, 38 to 41, 43, 46, 49 to 53, 57 to 60, 65 to 67, 69, 70; 2002: 1, 21, "
           "29; 2003: 4, 25, 46, 72; 2004: 79; 2006: 48, 55, 80, 89, 96, 114; 2007: 21, 25, 33; 2008: 50, 58, 82, 109, 119; 2010: 45, 48, 51, "
           "130; 2012: 50, 80, 108; 2014: 39, 105; 2016: 75, 99; 2018: 55, 110; 2020: 113; 2021: 3; 2022: 116; 2024: 74, 104")
NOTES = {
    "state": [
        "Law of the Parliamentary Assembly of BiH. The text is the official consolidated text ('PREČIŠĆENI TEKST'), Službeni glasnik BiH "
        "32/10 (22. 4. 2010), established by the Constitutional and Legal Committees of both Houses on 19 and 25 March 2010 from the law "
        "(16/03) and the Zakon o izmjenama i dopunama (102/09, 29. 12. 2009). Read on the act page of 32/10 on sluzbenilist.ba; the page of the "
        "Bosnian version says the act was not entered in Bosnian and then prints this text. The PDF of the gazette needs a subscription.",
        "Amending acts looked for in the act lists of Službeni glasnik BiH 2009 to 2026 (gazette_toc.py --match 'RAVNOPRAVNOSTI S?POLOVA', "
        f"2026-12-26): 102/09 only, before the consolidation. Issues whose list was not conclusive: {BIH_OPEN}.",
        "72/12, named with this law in the Tier 1 register, is not an amendment: it is the Ministry for Human Rights and Refugees' 'Jedinstvena "
        "pravila za primanje i obrađivanje zahtjeva za ispitivanje povreda Zakona o ravnopravnosti spolova u BiH' (17. 9. 2012), a bylaw, not ingested.",
        "Kept as printed: čl. 24 st. 1 letters as an item e) the words that open the items f) to h), with a full stop inside the sentence; "
        "čl. 26 tač. j 'ravnopravnost polova'; čl. 27 st. 1 tač. e cites 'člana 26. stav (1) tačka i)' though čl. 26 has no numbered paragraph; "
        "čl. 32 and 33 are the transitional provisions of the original law and of the consolidation.",
        "Decisions of the Constitutional Court of BiH on this law were not searched.",
    ],
    "fbih": [
        "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 32/01 (24. 7. 2001), amended by 48/11 (1. 8. 2011). "
        "In force on the eighth day after publication, applied six months later (čl. 26).",
        "Not an official consolidated text: none was found. The text is 32/01 with 48/11 applied by hand (amend.py). 48/11 rewrote the refusal "
        "decision and brought in the objection (prigovor) to the head of the body and the administrative dispute (čl. 14 st. 3 to 5), named the "
        "Ombudsman of BiH (čl. 9, 21), made the Zakon o upravnom postupku apply to what the law does not settle (čl. 25 st. 1) and "
        "removed the guide's delivery to the ombudsman and the libraries (čl. 20 tač. 1).",
        "Both texts are the City of Sarajevo's copies (sarajevo.ba, documents 129 and 130). 32/01 was compared letter by letter, without "
        "diacritics, with the Government's register (fbihvlada.gov.ba, '11 bos.htm'): only typing slips and small variants differ, among them čl. "
        "7 'i upozorava' here and 'ili upozorava' there. 48/11 has the same words in the copies of the Ministry of Health of Kanton Sarajevo and, as "
        "adopted, of the Parliament (parlamentfbih.gov.ba). The gazette pages were not read.",
        "Amending acts looked for in the act lists of Službene novine FBiH 2001 to 2026 (gazette_toc.py --match 'PRISTUPA INFORMACIJAMA', "
        f"2026-12-26): 48/11 only. {FBIH_OPEN} The instruction in 57/01 is a bylaw, not ingested.",
        "Kept as printed: čl. 20 tač. 1 repeats 'za informiranje, bitne elemente postupka …'; čl. 25 st. 2 'na na'; čl. 17 st. 2 'ponosioca' and "
        "'člana 14. stav 3. alineja 2)' for tačka 2. After 48/11, čl. 9 st. 3 and čl. 12 st. 1 still speak of an appeal (žalba) "
        "where čl. 14 has the objection (prigovor), and čl. 20 tač. 2 still refers to the duties of delivery in tač. 1, which 48/11 deleted.",
        "Decisions of the Constitutional Court of FBiH on this law were not searched.",
    ],
    "rs": [
        "Law of the National Assembly of Republika Srpska, Broj 01-572/01 of 2 May 2001, Službeni glasnik Republike Srpske 20/01 (18 May 2001). In "
        "force eight days after publication, applied six months later (čl. 27). The number and date of the gazette are those of a note on the "
        "High Representative's English text (ohr.int/?p=24074); the act list of issue 20 of 2001 was not conclusive.",
        "The text is the City of Kozarska Dubica's Cyrillic copy. It was compared word by word with the Municipality of Ugljevik's Latin copy "
        "(Internet Archive): spelling slips and small variants only, among them in čl. 12 to 14 'složeno i dugotrajno' there for 'или'. The "
        "gazette page was not read; the National Assembly's site begins in December 2003.",
        "Amending acts looked for in the act lists of Službeni glasnik Republike Srpske 2001 to 2026 (gazette_toc.py --match 'PRISTUPA "
        f"INFORMACIJAMA', 2026-12-26): none. Issues whose page lists no act and whose PDF was not conclusive: {RS_OPEN}.",
        "Kept as printed: čl. 17 st. 2 cites 'члану 13 (3) (б)', which does not exist (čl. 14 st. 3 (б) fits); čl. 21 'чланом ИИ. 1.' for II 1; čl. "
        "13 st. 1 'и и'; čl. 12 and 24 number their paragraphs '1.', '2.' where the other articles have '(1)'.",
        "Line breaks before list items the copy prints in the line of the item before were restored ('line_fixes' in the recipe).",
        "Decisions of the Constitutional Court of RS on this law were not searched.",
    ],
    "brcko": [
        "Law of the Assembly of Brčko District, adopted on 15 October 2025 (Broj 01-02-1927/25), Službeni glasnik Brčko distrikta BiH 38/25; in "
        "force on the eighth day after publication (čl. 55). The text is the PDF of the Assembly's register (skupstinabd.ba); the "
        "gazette page was not read and the day of publication is not known.",
        "The register's folder holds this law only (read 2026-12-26). The District's gazette has no free act lists, so an amendment the "
        "register lacks cannot be excluded.",
        "The law gives the right of access and the re-use of documents (čl. 31 to 36), supervision by the administrative inspection "
        "(čl. 38 to 45) and fines (čl. 48 to 51).",
        "Kept as printed: čl. 27 st. 3 tač. d cites 'članu 3 stavu l tački b)' and tač. h 'člana 2 stava 1 tačke c)', though čl. 2 and 3 have no numbered "
        "paragraph; čl. 51 cites 'članom 45 stavom 1', which has none either; čl. 43 numbers one paragraph only.",
    ],
}
