"""Sources and notes of the acts ks_constitution_government.py ingests (MH-2054)."""
JURISDICTION = "canton-sarajevo"
MUP = "https://mup.ks.gov.ba/sites/default/files/2023-05/"
MPU = "https://mpu.ks.gov.ba/sites/mpu.ks.gov.ba/files/2023-10/"
SKUPSTINA = "https://skupstina.ks.gov.ba/sites/default/files/2024-08/"
UNCHECKED = ("Issues whose list shows no act and whose PDF was not conclusive: 6/00, 25/01, 9/03, 21/03, 12/05, 15/06, 9/07, 18/08, 14/09, "
             "15/09, 17/09, 31/10, 14/13, 26/14 to 53/14, 5/15, 27/15, 36/15 to 43/15, 45/15, 46/15, 49/15, 28/16, 29/16, 20/17, "
             "28/17, 40/17, 28/18, 43/18, 8/19, 3/21.")
REPEAL = {"by": "Amandman XXVIII, 28/04", "footnote": "Članovi 24., 25. i 26. brišu se.", "kind": "act"}

ACTS = {
    "constitution": {
        "slug": "ustav-kantona-sarajevo", "rank": "constitution", "title": "Ustav Kantona Sarajevo",
        "gazette": "Službene novine Kantona Sarajevo 1/96, 2/96 (ispravka), 3/96 (ispravka), 16/97, 14/00, 4/01, 28/04, 6/13, 31/17",
        "files": [
            ("base", "Ustavkantona_0.pdf", SKUPSTINA + "Ustavkantona_0.pdf",
             "7835cf249e7f40c71ed2c180dfe6a919c3cc4b719b14ea2b20bb3f2ab9231ed5"),
            ("1997", "amandmani_na_ustav_ks_16_1997.pdf", MUP + "amandmani_na_ustav_ks_16_1997.pdf",
             "2e347ee02fe06a69ef2d31fadd82c7a5f8e600e979e2e4c854fcd7ca7115e869"),
            ("2013", "mpu-ustav-sa-amandmanima.pdf", MPU + "Ustav%2520Kantona%2520Sarajevo%2520za%2520amandmanima.pdf",
             "ba2b4f5fbec524b2a3736a1d6957790db7df31a82c2626ab568a9e87605e3144"),
            ("2017", "amandmani_l-lvii_za_web.pdf", MUP + "amandmani_l-lvii_za_web.pdf",
             "4fd4a8f87527fc094267dbff3c64e1ca230b9f526384f493aefaa4528ec35779"),
        ],
        "base_articles": 51,
        "fixes": [("Opća odredbaZakonodavnu", "Opća odredba\nZakonodavnu"), ("je nadlean za", "je nadležan za")],
        "inflected": ["Premijera Kantona"],             # Amendment XL: 'u odgovarajućem padežu'
        "meta": {"consolidated": False},
        "published": {"issue": "1/96", "date": "1996-03-11",
                      "source": "the act list of the issue on sluzbenilist.ba (scripts/corpus/gazette_toc.py --gazette ks)"},
        "repealed": {"čl. 24": REPEAL, "čl. 25": REPEAL, "čl. 26": REPEAL,
                     "čl. 31": {"by": "Amandman XXXIII, 28/04", "footnote": "Član 31. briše se.", "kind": "act"}},
        "notes": [
            "Adopted by the Assembly on 11. 3. 1996 and published in 1/96 of the same date; in force on publication (čl. 43). Corrections: 2/96 "
            "(20. 5. 1996: čl. 24 st. 3 and 4 left out by mistake), 3/96 (14. 6. 1996: čl. 27 st. 5). Amendments I-XIII: 4. 9. 1997, 16/97 (8. 9. 1997); "
            "XIV-XV: 29. 6. 2000, 14/00 (10. 7. 2000); XVI-XVIII: 8. 2. 2001, 4/01 (15. 2. 2001); XIX-XLII: 28/04 (18. 11. 2004; the decision "
            "proclaiming them is in 31/04, 22. 12. 2004); XLIII-XLIX: 30. 1. 2013, 6/13 (14. 2. 2013; the decision proclaiming them is listed "
            "in 5/13 and again in 6/13); L-LVII: 31. 7. 2017, 31/17 (10. 8. 2017).",
            "No official consolidated text was found on the sites of the Assembly and of the ministries of the interior and of justice: they post the text of "
            "1996 with the amendments printed after it. The amendments are applied here (scripts/corpus/amend.py; every inserted word is in an amendment).",
            "Source of the words. The text of 1996 and Amendments XIV to XLII: the Assembly's file, a retyped copy and not the gazette page (the ministries post the same "
            "words). Read on gazette pages: the two corrections, Amendments I to XIII (the same words as the retyped copy), XLIII to XLIX (second half "
            "of the Ministry of Justice's file) and L to LVII. The gazette pages of 1/96, 14/00, 4/01 and 28/04 were not seen (the Ministry of the "
            "Interior's files 14-00 and 4-01 are retyped too).",
            "Not carried by the edit list, because later amendments replaced or deleted them: the corrections 2/96 and 3/96 (čl. 24, 27), Amendment II "
            "(čl. 4b, replaced by LI), čl. 18a of IV (XXII), V (čl. 23; XXVII), VI (čl. 26; XXVIII), VIII (čl. 29a; deleted by XVII), IX and XVIII (čl. 31; XXXIII), "
            "X (čl. 32; XXXIV), XI and XV (čl. 37; XXXVII), XIII (čl. 42 st. 4; ceased by XLII), XVI (čl. 27; XXIX).",
            "Readings of the amendments. XIV replaces only the figure '45' in čl. 17 st. 1, so the bracket still says 'četrdesetpet': '35 (četrdesetpet)'. XXI deletes "
            "c), f) and g) of čl. 18 without relettering; XXXI deletes e) of čl. 28 and XLIII g) of čl. 13 likewise. XXXIX names the second sentence of čl. 39 'stav 2', but the "
            "sentence on the President and the Government is in the third paragraph of the retyped text: applied there. XLI deletes 'Predsjednik' in čl. 42 st. 2; the "
            "comma after it goes too. XLVIII adds 'i kluba Ostalih' after 'konstitutivnih naroda' in čl. 21b st. 1 (two places) and st. 2, but st. 2 "
            "does not have these words ('konstitutivnog naroda' stands there): not applied to st. 2. XLIX numbers the new article 30b, though there is no 30a.",
            "After XLV čl. 18a st. 4 reads 'Ako jedan konstitutivni narod i Ostali nije zastupljen'. The titles of articles an amendment replaced as a whole stay, as the amendments do not "
            "touch them; čl. 18b, 4a to 4e, 5a, 11a, 27a, 37a have none. The subtitle of XXVI stands over čl. 21a and 21b ('section').",
            "Čl. 45, 46 and 49 (transitional) still name the President of the canton, whose office ended with Amendment XXVIII. "
            "Čl. 44 st. 2 refers to čl. 3 for the municipalities, which are listed in čl. 4.",
            "Corrected in the retyped copy: 'ž' drawn as an apostrophe ('nadle‘nosti', 15 places), 'nadlean' (čl. 29), a missing line break in čl. 16, "
            "missing spaces after a stop or comma. Kept as they stand there: 'jednodomo' and 'trje' (the latter replaced by XX), 'podpredsjednika', "
            "'predpostavljene', 'zaniranje' (čl. 12 f), 'odnosn' (čl. 22), 'minsitarstava' (čl. 34), 'amadmani' (čl. 42), 'organizirane općina' (čl. 44), 'pordučja' (čl. 48). "
            "Kept as the gazette prints them: 'zakononom', 'oganizacija' (čl. 4c), 'učestvovanju' and the comma at the end of čl. 4d, 'infrastruture' (čl. 4e).",
            "Amendment check (2026-12-25, MH-2054): the act lists of Službene novine KS 1996 to 2026 (sluzbenilist.ba, free; 51 issues of 2026) name no "
            "change after 31/17. " + UNCHECKED + " Judgments of the Constitutional Court of FBiH read in MH-1152 and MH-1480: none on this "
            "Constitution in the tables documentation/maintenance/mh-1152-judgments.tsv and mh-1480-judgments.tsv.",
            "Paragraphs are not numbered and are cited by position ('stav 2. ovog člana'). The enacting formula is left out.",
        ],
    },
    "government": {
        "slug": "zakon-o-vladi-kantona-sarajevo", "rank": "law", "title": "Zakon o Vladi Kantona Sarajevo",
        "gazette": ("Službene novine Kantona Sarajevo 36/14 – novi prečišćeni tekst, 37/14 (ispravka) "
                    "(7/96, 10/96, 20/98, 4/01, 16/03, 24/03 – prečišćeni tekst, 38/13)"),
        "files": [("base", "zakon_o_vladi_kantona_sarajevo.pdf", MUP + "zakon_o_vladi_kantona_sarajevo.pdf",
                   "9dad8f357169a650e334d424a6a4ea9a8fa8458acd6f1f4a21196d1c142a873e")],
        "base_articles": 38,
        "hyphens": [("zamjeni", "cima"), ("funkcioni", "sanje,")],
        "fixes": [("I-OPĆEODREDBE", "I - OPĆE ODREDBE"),
                  ("ODGOVORNOST PREMIJERA I\nČLANOVA", "ODGOVORNOST PREMIJERA I ČLANOVA")],
        "meta": {"consolidated": True, "consolidation": {
            "status": "official",
            "by": "Assembly of Kanton Sarajevo (its Legislative Commission, Zakonodavno-pravna komisija)",
            "by_bs": "Zakonodavno-pravna komisija Skupštine Kantona Sarajevo",
            "label": "(Novi prečišćeni tekst)",
            "evidence": "Zakonodavno-pravna komisija Skupštine Kantona Sarajevo, na sjednici 22.08.2014. godine, utvrdila je Novi "
                        "prečišćeni tekst Zakona o Vladi Kantona Sarajevo"}},
        "published": {"issue": "7/96", "date": "1996-11-13",
                      "source": "the act list of the issue on sluzbenilist.ba (scripts/corpus/gazette_toc.py --gazette ks)"},
        "notes": [
            "Official consolidated text '(Novi prečišćeni tekst)', Broj 01-05-22971-1/14 of 22. 8. 2014, 36/14 of 11. 9. 2014, pp. 1-3: 'Zakonodavno-pravna komisija Skupštine Kantona "
            "Sarajevo, na sjednici 22.08.2014. godine, utvrdila je Novi prečišćeni tekst Zakona o Vladi Kantona Sarajevo' under čl. 8 of the "
            "amending law 38/13. It covers the consolidated text 24/03 and the amending law 38/13, which it names.",
            "The correction 37/14 of 18. 9. 2014 (the Assembly's secretary, 12. 9. 2014, Broj 01-05-22971-1-1/14) is applied (scripts/corpus/amend.py, 2 edits): "
            "in čl. 13 st. 1 'članom 10.' for 'članom 8b.' and in st. 4 'člana 9.' for 'člana 8a.'; the words after them ('stav 2.', 'stav 3.') stand.",
            "History by the act lists: 7/96 (13. 11. 1996), 10/96, 20/98, 4/01, 16/03 with its correction 18/03, 24/03 (consolidated text, named by 36/14), 38/13 (3. 10. 2013). "
            "None of them was read; their transitional articles are in čl. 34 to 38 of this text.",
            "Source: gazette pages posted by the Ministry of the Interior (https://mup.ks.gov.ba/propisi_svi; 4 pages, the last with the correction). Latin YU font, "
            "word gaps from 0.08 em (scripts/corpus/ks_internal_affairs.py). Joined at a line end: 'zamjenicima' (čl. 8), 'funkcionisanje' (čl. 35).",
            "Kept as printed: 'iz stava l. ovog člana' with the letter l for the figure 1 (čl. 19 st. 2, čl. 27 st. 2); 'člana 9. stav 3. Zakona' without 'ovog' (čl. 13 st. 4); "
            "'i organe uprave' (čl. 31); čl. 33 and 34 set two time limits for the rules of procedure, the second for the changes of 38/13.",
            "Amendment check (2026-12-25, MH-2054): the act lists of Službene novine KS to 2026 (sluzbenilist.ba, free) name no later amendment. " + UNCHECKED +
            " So 36/14 and 37/14 themselves are not in the lists, and an amending law in one of these issues would not show.",
            "Paragraphs are not numbered and are cited by position ('st. 2. i 3. ovog člana'). The Commission's introduction is left out.",
        ],
    },
}
