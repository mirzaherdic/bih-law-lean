"""Sources, readings and notes of the two constitutions usk_tk_constitutions.py ingests (MH-2311)."""
TK = "https://skupstinatk.gov.ba/Dokumenti/sl_novine/"
USK = "https://www.sluzbeniglasnikusk.com/files/"


def tk(path: str, sha256: str, pages: int, first: str, end: str, layout: list = (), bold: tuple = ()) -> dict:
    return {"gazette": "tk", "url": TK + path, "sha256": sha256, "pages": pages, "first": first, "end": end, "layout": layout, "bold": bold}


def gone(amendment: str, words: str, *numbers: int) -> dict:
    return {f"čl. {n}": {"by": f"Amandman {amendment}", "footnote": words} for n in numbers}


V_A, V_C = ("V - STRUKTURA KANTONALNE VLASTI / " + power for power in ("A. ZAKONODAVNA VLAST KANTONA", "C - SUDSKA VLAST KANTONA"))
IV_A, IV_B = ("IV STRUKTURA KANTONALNE VLASTI / " + power for power in ("A. ZAKONODAVNA VLAST KANTONA", "B. IZVRŠNA VLAST KANTONA"))

ACTS = {
    "usk": {
        "slug": "ustav-unsko-sanskog-kantona", "jurisdiction": "canton-unsko-sanski", "title": "Ustav Unsko-sanskog kantona",
        "gazette": ("Službeni glasnik Unsko-sanskog kantona 1/04 (prečišćeni tekst; Sl. list 1/95, 2/97, Sl. glasnik 9/99, 5/00, 3/03, 11/03), "
                    "11/04"),
        "chapters": True, "base_entries": 102,
        "files": {
            "usk-1-04.pdf": {
                "gazette": "usk", "url": USK + "sl_glasnik_2004/sl_gl_1.pdf", "pages": 10, "bold": ("MSTT31c7ff",),
                "sha256": "92e6adb29bd3810c7f0096e742ab29a627258b38050e57dd242f3bcebc36a09b",
                "first": "Vodeći računa", "end": "Komisija za Ustavna pitanja",
                "layout": [
                    ("Mehanizam zaštite vitalnog\n# nacionalnog interesa",
                     "Mehanizam zaštite vitalnog nacionalnog interesa"),
                    ("# Premijer Kantona odgovoran je za:\n# Član 7.\n", "# Član 7.\nPremijer Kantona odgovoran je za:\n"),
                    ("# Svaki ministar odgovoran je za:\n# Član 8.\n", "# Član 8.\nSvaki ministar odgovoran je za:\n"),
                    ("u skladu sa članom IX 11a.\nUstava Federacije.\n# VI", "u skladu sa članom IX 11a. Ustava Federacije.\n# VI"),
                    ("u skladu sa članom IX 11a.\nUstava Federacije.\n# Član 17.", "u skladu sa članom IX 11a. Ustava Federacije.\n# Član 17."),
                    ("članom 3. (4), poglavlja IX.\nUstava Federacije.", "članom 3. (4), poglavlja IX. Ustava Federacije."),
                    ("organima Federacije,\nKantona i općine oko zbrinjavanja prognanih\ngrađana i stvaranje uvjeta za njihov povratak u\nprebivališta",
                     "organima Federacije, Kantona i općine oko zbrinjavanja prognanih građana i stvaranje uvjeta za njihov povratak u prebivališta"),
                ]},
            "usk-11-04.pdf": {
                "gazette": "usk", "url": USK + "sl_glasnik_2004/sl_gl_11.pdf", "pages": 2, "bold": ("MSTT31c867",),
                "sha256": "c53dc3010ded86a4eda9757f0d87b5b05fe97fcc5a2c610845677c697cca6f18",
                "first": "AMANDMANE I-VIII", "end": "Broj:"},
        },
        "titles": {
            "USTAV UNSKO-SANSKOG KANTONA (prečišćeni tekst) I - USPOSTAVLJANJE KANTONA": ("I - USPOSTAVLJANJE KANTONA", ""),
            "II - LJUDSKA PRAVA I OSNOVNE SLOBODE": ("II - LJUDSKA PRAVA I OSNOVNE SLOBODE", ""),
            "III - SARADNJA SA OMBUDSMENIMA": ("III - SARADNJA SA OMBUDSMENIMA", ""),
            "IV - DJELOKRUG KANTONA": ("IV - DJELOKRUG KANTONA", ""),
            "V - STRUKTURA KANTONALNE VLASTI A. ZAKONODAVNA VLAST KANTONA 1. Opće odredbe": (V_A, "1. Opće odredbe"),
            "2. Djelokrug Skupštine Kantona": (V_A, "2. Djelokrug Skupštine Kantona"),
            "3. Odlučivanje u Skupštini Kantona": (V_A, "3. Odlučivanje u Skupštini Kantona"),
            "4. Mehanizam zaštite vitalnog nacionalnog interesa": (V_A, "4. Mehanizam zaštite vitalnog nacionalnog interesa"),
            "B. IZVRŠNA VLAST KANTONA 1. Vlada Kantona": ("V - STRUKTURA KANTONALNE VLASTI / B. IZVRŠNA VLAST KANTONA", "1. Vlada Kantona"),
            "C - SUDSKA VLAST KANTONA 1. Opće odredbe o sudovima u Kantonu.": (V_C, "1. Opće odredbe o sudovima u Kantonu."),
            "2. Sudovi Kantona": (V_C, "2. Sudovi Kantona"),
            "VI - OPĆINSKE VLASTI 1. Opće odredbe": ("VI - OPĆINSKE VLASTI", "1. Opće odredbe"),
            "2. Općinsko vijeće": ("VI - OPĆINSKE VLASTI", "2. Općinsko vijeće"),
            "3. Općinski načelnik": ("VI - OPĆINSKE VLASTI", "3. Općinski načelnik"),
            "4. Općinski sudovi": ("VI - OPĆINSKE VLASTI", "4. Općinski sudovi"),
            "VII - ZAKLJUČIVANJE MEĐUNARODNIH SPORAZUMA": ("VII - ZAKLJUČIVANJE MEĐUNARODNIH SPORAZUMA", ""),
            "VIII - AMANDMANI NA USTAV": ("VIII - AMANDMANI NA USTAV", ""),
            "IX - USTAVNOST I ZAKONITOST": ("IX - USTAVNOST I ZAKONITOST", ""),
            "X - DONOŠENJE I STUPANJE NA SNAGU USTAVA I PRIJELAZNA RJEŠENJA": ("X - DONOŠENJE I STUPANJE NA SNAGU USTAVA I PRIJELAZNA RJEŠENJA", ""),
        },
        "published": {"issue": "1/95", "date": "1995-05-27",
                      "source": "the day the Constitution came into force (čl. X.14 of the consolidated text); Službeni list 1/95 is not on the "
                                "gazette's site and its date was not read"},
        "repealed": {"čl. V.C.7": {"by": "11/04 Amandman II", "footnote": "Član V C 1.7. briše se."}},
        "notes": [
            "**Text used**: the official consolidated text ('prečišćeni tekst') in Službeni glasnik 1/04 of 15. 1. 2004, item 1, established on "
            "10. 12. 2003 by the Assembly's Komisija za Ustavna pitanja (Broj: 01-1-164/04) on the ground of a conclusion of the Assembly of 14. and "
            "28. 10. 2003. It covers the Constitution and its decision of proclamation (1/95), Amendments I-X (2/97), XI (9/99), XII and XIII (5/00), "
            "XIV-LI (3/03) and LII-LIII (11/03).",
            "**Amendments applied by this project** (scripts/corpus/amendments/): I-VIII of 11/04 (20. 8. 2004), numbered anew after the consolidated text, "
            "adopted 29. 7. 2004 and in force at midnight of that day. They change čl. V.A.11, V.C.10, VI.5, VI.6, VI.11, VI.12 and VI.14 and delete "
            "čl. V.C.7; the letters of čl. V.A.11 and VI.6 are moved as they say. 11/04 cites articles with their subtitle ('V A 2. 11.', 'VI 1.5.'); the "
            "text numbers them within the chapter and power, so the ids are `čl. V.A.11`, `čl. VI.5`.",
            "Numbering: articles start again at 1 in each chapter (I to X) and, in chapter V, in each power (A, B, C). Paragraphs print '(1)'; an article or a "
            "paragraph that prints no number is cited on the article, with a condition. The list of čl. IV.3 prints '(a)' to '(h)'.",
            "Layout: the lead-ins 'Premijer Kantona odgovoran je za:' and 'Svaki ministar odgovoran je za:', printed above the headings 'Član 7.' and "
            "'Član 8.' of V.B, are placed under them; 'Član l.' of chapter IV is read as 1. Čl. VI.6 has no lead-in: its list follows the subtitle "
            "'2. Općinsko vijeće'. The preamble stands before the title.",
            "Compared with the amendments of 3/03 and 11/03 (read, not applied): the consolidated text says what they say, except small words: "
            "Amendment XLII has 'većinom glasova prisutnih koji glasaju' where čl. V.B.5 prints 'većinom prisutnih koji glasaju'. The texts of 1/95, 2/97, "
            "9/99 and 5/00 were not compared.",
            "**Čl. V.A.16 st. (5)**, as in Amendment XXXVII of 3/03, says that the act 'se smatra usvojenim' if the Court decides 'da se radi o vitalnom interesu', "
            "the same case in which st. (4) has it fail; the parallel rule of the Constitution of Tuzlanski kanton (čl. 26c) says 'da se ne radi'. Kept as printed.",
            "Kept as printed: 'Bosne Hercegovine' (I.2), 'održava' for 'odražava' (V.A.2), 'presjedavajućeg' (V.A.6), 'potvdi' (V.A.7), 'Fedracije' (V.A.14), "
            "'zakodavne' (V.C.1), 'utvđivanje' (IV.2), 'Na vršenje' for 'Navršenje' (V.C.14, VI.17), 'j)' where f) belongs (VI.13), 'stapanja' (X.12), "
            "'saradnju o ovlaštenim organima' (X.6). The items of čl. V.A.7 speak of 'delegati', čl. V.A.15 of 'zastupljeni'. Chapter X still speaks of the "
            "president of the canton, whose office the amendments of 2003 abolished.",
            "No judgment of the Constitutional Court of FBiH on this Constitution was found in the project's lists of its judgments (MH-1152, MH-1480).",
            "Amendment check (2026-12-26, MH-2311): the canton's acts of 2026 (to 29/26, the last issue on the site) cite the Constitution as "
            "'1/04 - prečišćeni tekst i 11/04'; no later amendment. Some acts cite '5/04 i 11/04': 5/04 is the Assembly's rules of procedure."],
    },
    "tk": {
        "slug": "ustav-tuzlanskog-kantona", "jurisdiction": "canton-tuzlanski", "title": "Ustav Tuzlanskog kantona",
        "gazette": ("Službene novine Tuzlansko-podrinjskog kantona 7/97, 3/99; Službene novine Tuzlanskog kantona 13/99, 10/00, 14/02, "
                    "6/04, 10/04"),
        "chapters": False, "base_entries": 93,
        "files": {
            "tk-7-97.pdf": tk("1997/sl_novine_7-1997.pdf", "302788f05944b48fca05f402646d2d73cdfbd96bdd67195c0a27a73b1cb2027b", 9,
                              "U uvjerenju", "Bosna i Hercegovina Predsjedavajući",
                              [(word, word.replace("-", "")) for word in ("izvr-šavanje", "dr-žavama", "izvrš-avanje", "pro-pisima", "službe-nika")]),
            "tk-3-99.pdf": tk("1999/sl_novine_3-1999.pdf", "4a20dce7367af07681e3331cb8604e5044133c951d96f99581e2a63aca7d9cbe", 2,
                              "AMANDMAN I.", "Na temelju članka 25."),
            "tk-13-99.pdf": tk("1999/sl_novine_13-1999.pdf", "56e96ab7ed59db60611de7fc400359163fcd37a420897fe7de7235c2887cb1da", 2,
                               "AMANDMAN II.", "AMANDMAN VI."),
            "tk-10-00.pdf": tk("2000/sl_novine_10-2000.pdf", "7b86a30af49d4a593fa62f43062268123135c437aa8148bcb8811a012f75420b", 2,
                               "AMANDMAN VII.", "220"),
            "tk-14-02.pdf": tk("2002/sl_novine_14-2002.pdf", "8f2b512b295c9d70b9aa50c2c9726c4ea19e8cca43c44bb1b3befdc52b4f161a", 3,
                               "AMANDMAN XIII", "219"),
            "tk-6-04.pdf": tk("2004/sl_novine_6-04.pdf", "7021ce87c22911d653f33464d99984d623d7a25c4cc387c02a7242fea2ca49fa", 4,
                              "AMANDMAN XLII", "AMANDMAN LXXIII"),
            "tk-10-04.pdf": tk("2004/sl_novine_10-04.pdf", "66d126182c81a604a687cb299358550735ae183d7f166902b3e6177af9d2b2df", 2,
                               "AMANDMAN LXXIV", "Bosna i Hercegovina"),
            "ustav.html": {"url": "https://skupstinatk.gov.ba/ustav"},
        },
        "titles": {
            "USTAV TUZLANSKO-PODRINJSKOG KANTONA I OSNOVNE ODREDBE": ("I OSNOVNE ODREDBE", ""),
            "II LJUDSKA PRAVA I OSNOVNE SLOBODE": ("II LJUDSKA PRAVA I OSNOVNE SLOBODE", ""),
            "III NADLEŽNOSTI KANTONALNE VLASTI": ("III NADLEŽNOSTI KANTONALNE VLASTI", ""),
            "IV STRUKTURA KANTONALNE VLASTI A. ZAKONODAVNA VLAST KANTONA 1. Opće odredbe": (IV_A, "1. Opće odredbe"),
            "2. Nadležnost Skupštine Kantona": (IV_A, "2. Nadležnost Skupštine Kantona"),
            "3. Odlučivanje u Skupštini Kantona": (IV_A, "3. Odlučivanje u Skupštini Kantona"),
            "B. IZVRŠNA VLAST KANTONA 1. Predsjednik Kantona": (IV_B, "1. Predsjednik Kantona"),
            "2. Vlada Kantona": (IV_B, "2. Vlada Kantona"),
            "C. SUDSKA VLAST KANTONA": ("IV STRUKTURA KANTONALNE VLASTI / C. SUDSKA VLAST KANTONA", ""),
            "D. SAVJETI KANTONA": ("IV STRUKTURA KANTONALNE VLASTI / D. SAVJETI KANTONA", ""),
            "V DAVANJE SVEČANE IZJAVE": ("V DAVANJE SVEČANE IZJAVE", ""),
            "VI OPĆINSKA I GRADSKA VLAST 1. Opće odredbe": ("VI OPĆINSKA I GRADSKA VLAST", "1. Opće odredbe"),
            "2. Općinsko i gradsko vijeće": ("VI OPĆINSKA I GRADSKA VLAST", "2. Općinsko i gradsko vijeće"),
            "3. Općinski načelnik i gradonačelnik": ("VI OPĆINSKA I GRADSKA VLAST", "3. Općinski načelnik i gradonačelnik"),
            "VII AMANDMANI NA USTAV KANTONA": ("VII AMANDMANI NA USTAV KANTONA", ""),
            "VIII ODREDBE O POSTUPKU ZA DONOŠENJE ZAKONA": ("VIII ODREDBE O POSTUPKU ZA DONOŠENJE ZAKONA", ""),
            "IX USVAJANJE USTAVA KANTONA": ("IX USVAJANJE USTAVA KANTONA", ""),
            "X PRIJELAZNE ODREDBE": ("X PRIJELAZNE ODREDBE", ""),
        }, "differ": ["čl. 1", "čl. 3", "čl. 14", "čl. 19a", "čl. 20", "čl. 40", "čl. 41", "čl. 56", "čl. 62", "čl. 71", "čl. 82", "čl. 83",
                                      "čl. 90"],
        "published": {"issue": "7/97", "date": "1997-06-19",
                      "source": "the day the Constitution was adopted and came into force (čl. 88 st. 1); the issue 7/97 is dated 25. 6. 1997"},
        "repealed": (gone("LIV, 6/04", "Članovi od 28. do 32. brišu se.", *range(28, 33)) | gone("LXIV, 6/04", "Član 42. briše se.", 42)
                     | gone("XI, 10/00", "Član 43. Ustava Tuzlanskog kantona, briše se.", 43) | gone("XXV, 14/02", "Član 52. briše se.", 52)
                     | gone("XXVI, 14/02", "Član 53. briše se.", 53) | gone("XXVII, 14/02", "Član 54. briše se.", 54)
                     | gone("XXX, 14/02", "Član 57. briše se.", 57) | gone("XXXIII, 14/02", "Član 60. briše se.", 60)
                     | gone("XXXIV, 14/02", "Član 61. briše se.", 61)),
        "notes": [
            "**Text used**: the Bosnian edition of 7/97 (25. 6. 1997, item 376; Broj: 01-011-240-14/97, adopted 19. 6. 1997), with Amendments I to LXXXII applied by "
            "this project (scripts/corpus/amendments/): I, 3/99 (adopted 26. 2. 1999); II-VI, 13/99 (22. 9. 1999); VII-XII, 10/00 (21. 6. 2000); XIII-XLI, 14/02 "
            "(11. 9. 2002); XLII-LXXIII, 6/04 (22. 4. 2004); LXXIV-LXXXII, 10/04 (21. 9. 2004). Each came into force at midnight of the day it was adopted; "
            "Amendment VII (35 members of the Assembly) applied after the elections of 2000. No official consolidated text exists.",
            "Amendment II renamed the act 'Ustav Tuzlanskog kantona'. Amendments VI and LXXIII change only the Croatian edition ('županija' and 'Sabor' "
            "throughout), so they do not touch this text.",
            "**Compared with the 'neslužbeni prećišćeni tekst' on the Assembly's site** (skupstinatk.gov.ba/ustav), article by article: they agree in every word "
            "outside thirteen articles. There this text keeps the gazette's words: čl. 1 'BiH', 'FBiH' (XIII) for "
            "the full names; čl. 3 'Kantonalnom i općinskim sudovima' (XLIII) for 'kantonalnim'; čl. 19a 'koje', 'mjesto' (XLVI); čl. 20 'kojeg' (XVII); čl. 41 h) "
            "'osigurava da … odražava' (LXXIV) for 'osiguranje da … održava'; čl. 56 'Plaća' (XXIX); čl. 83 d) 'provedbi' (1997) for 'provođenju'; čl. 14, 40, 62, "
            "71 and 90 in spelling only. Čl. 82: Amendment XXXVIII deletes g) and does not move the letters after it; the unofficial text prints h) and i) as g) and h).",
            "Readings: the last part of the preamble, which Amendment III replaces by 'ovim donose', is read with the verb 'usvaja' that followed the words it quotes (so "
            "too the unofficial text). In čl. 44 g) 'premijer' (LXV) is written in the case the sentence needs. The new items of čl. 24 g), 82 a) and 83 a) keep the "
            "amendment's capital letter and full stop; the lists of 2004 end in commas.",
            "Čl. 56: Amendment XXIX speaks of 'rezervnih sudija', named nowhere else in the text. Čl. 71 prints 'Opšina', čl. 1 'konstutivni', čl. 26a 'se odnosi': kept. "
            "Hyphens the gazette's typesetting left inside words are taken out.",
            "Left standing by the amendments: čl. 77 st. 2 b), by which the city council elects and dismisses the mayor of a city, beside čl. 80 st. 5 (LXXXI), by which "
            "law and statute settle that election. The city council's statute rule of čl. 75 st. 2 and 76 st. 2 is Amendment LXXVIII's and LXXIX's.",
            "**Constitutional Court of FBiH**: U-14/98 of 7. 7. 1998 found čl. 4 st. 1 (the name 'Tuzlansko-podrinjski kanton') not in conformity with the FBiH "
            "Constitution; Amendment I replaced it in 1999. U-23/13 of 4. 2. 2014 (4/14) found čl. 39 st. 1 in conformity. Operative parts: amending_acts.jsonl.",
            "Amendment check (2026-12-26, MH-2311): the gazette's registers of 1994 to 2025 list no amendment after 10/04, and acts of 2026 (issues to 14/26) cite the "
            "Constitution as '7/97 i 3/99, 13/99, 10/00, 14/02, 6/04 i 10/04'."],
    },
}
