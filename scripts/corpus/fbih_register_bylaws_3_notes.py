"""Data of fbih_register_bylaws_3.py (MH-1055): sources, repairs of the extracted text, and the notes of meta.json."""

FMUP = "https://www.fmup.gov.ba/files/"
DATED = "the act list of Službene novine FBiH (sluzbenelist.ba)"
LISTS = ("Later amendments: none in the act lists of Službene novine FBiH 2012–2026 (gazette_toc.py --gazette fbih, 2026-12-23); issues "
         "2012/072, 2018/090, 2019/059, 061, 2022/004, 005 list no act and are not covered.")
LAW = "Zakon o matičnim knjigama (corpus/fbih/zakon-o-maticnim-knjigama)"
POSITION = "The paragraphs are unnumbered and cited by position (st. N). "

ACTS = {
    "exam": {
        "slug": "pravilnik-o-posebnom-strucnom-ispitu-za-maticara",
        "title": "PRAVILNIK O POSTUPKU POLAGANJA I SADRŽAJU POSEBNOG STRUČNOG ISPITA ZA MATIČARA",
        "name": "Pravilnik o postupku polaganja i sadržaju posebnog stručnog ispita za matičara",
        "gazette": "Službene novine Federacije BiH 83/14, 101/14, 32/17",
        "published": {"issue": "83/14", "date": "2014-10-10", "source": DATED},
        "articles": 25,
        "titles": [
            ("part", "I - OSNOVNE ODREDBE"), ("part", "II - PROGRAM POSEBNOG ISPITA ZA MATIČARE"),
            ("part", "III - SASTAV KOMISIJE ZA POLAGANJE POSEBNOG ISPITA"),
            ("part", "IV - POSTUPAK PRIJAVLJIVANJA I POLAGANJA POSEBNOG ISPITA"), ("section", "1. Postupak prijavljivanja polaganja ispita"),
            ("section", "2. Postupak polaganja posebnog ispita"), ("section", "3. Zapisnik o polaganju posebnog ispita"),
            ("part", "V - TROŠKOVI POLAGANJA POSEBNOG ISPITA"), ("part", "VI - EVIDENCIJE O POLAGANJU POSEBNOG ISPITA"),
            ("part", "VII - PRELAZNE I ZAVRŠNE ODREDBE"),
        ],
        "fixes": [
            ("\nBroj 01-03-02-2-202/14\n2. oktobra 2014. godine Sarajevo\nMinistar\nPredrag Kurteš, s. r.\nPrilog broj 1\nPROGRAM\n"
             "POSEBNOG STRUČNOG ISPITA ZA MATIČARA\n", "\n@annex Prilog 1 | PROGRAM POSEBNOG STRUČNOG ISPITA ZA MATIČARA\n"),
            ("administrativnotehničkih", "administrativno-tehničkih"), ("250- gramskog", "250-gramskog"),
            ("br.\n86/12, 25/13, 36/13 i 45/13", "br. 86/12, 25/13, 36/13 i 45/13"),
            ("od 24. februara\n2010. godine", "od 24. februara 2010. godine"),
        ],
        "files": [
            {"issue": "83/14", "name": "83-14.pdf", "start": "Na osnovu člana 10. stav 4.", "title": "PRAVILNIKOPOSTUPKU",
             "end": "\n2216\n", "url": FMUP + "83 14Pravilnik o postupku polaganja i sadržaju posebnog stručnog ispita za matičara.pdf"},
            {"issue": "101/14", "name": "101-14.pdf", "start": "Na osnovu člana 10. stav 4.", "title": "PRAVILNIKOIZMJENIIDOPUNI",
             "end": "Broj 01-03-02-2-277/14",
             "url": FMUP + "101 14Rješenje o imanovanju Komisije za polaganje posebnog stručnog ispita za matičare.pdf"},
            {"issue": "32/17", "name": "32-17.pdf", "start": "Na osnovu člana 10. stav 4.", "title": "PRAVILNIKOIZMJENAMA",
             "end": "Broj 01-03-34-10-429",
             "url": FMUP + "32 17Pravilnik o izmjenama Pravilnika o postupku polaganja i sadržaju posebnog stručnog ispita za matičare.pdf"},
        ],
        "notes": [
            f"Issued by the Federal Minister of the Interior under čl. 10 st. 4 of the {LAW}. It replaces the rulebook of 68/12, 101/13 and "
            "34/14 (čl. 24). (MH-1055)",
            "Source: the Federal Ministry of the Interior's PDFs of the gazette pages (fmup.gov.ba/files), Bosnian text (the gazette prints "
            "three). The file named after the decision appointing the exam commission holds pages 78 and 79 of 101/14, with the amendment as act "
            "2719. Published 83/14 (10. 10. 2014), in force on the eighth day; 101/14 (12. 12. 2014) and 32/17 (28. 4. 2017), each in force on the next day.",
            LISTS,
            POSITION + "101/14 čl. 2 changes čl. 5, which 32/17 čl. 2 then replaces as a whole. The final provisions of the amending acts are not "
            "applied.",
            "The programme of the exam ('Prilog broj 1') is the entry Prilog 1. Not ingested: the forms (Obrasci 1–3).",
            "Printed as they are: čl. 8 st. 5 'Polaganje posebnog ispita je javan', Prilog 1 'broj 68/12 i ___/14'.",
        ],
    },
    "training": {
        "slug": "pravilnik-o-strucnoj-obuci-maticara",
        "title": "PRAVILNIK O SADRŽAJU STRUČNE OBUKE I OSPOSOBLJAVANJA MATIČARA ZA VOĐENJE MATIČNIH KNJIGA",
        "name": "Pravilnik o sadržaju stručne obuke i osposobljavanja matičara za vođenje matičnih knjiga",
        "gazette": "Službene novine Federacije BiH 68/12, 59/13",
        "published": {"issue": "68/12", "date": "2012-08-15", "source": DATED},
        "articles": 11,
        "titles": [
            ("part", "I - OSNOVNE ODREDBE"), ("part", "II - SADRŽAJ PITANJA KOJA SE ODNOSE NA STRUČNU OBUKU MATIČARA"),
            ("part", "III - NAČIN ORGANIZIRANJA I PROVOĐENJA STRUČNE OBUKE MATIČARA"), ("part", "IV - ZAVRŠNA ODREDBA"),
        ],
        "fixes": [],
        "files": [
            {"issue": "68/12", "name": "68-12.doc", "start": "Na osnovu člana 11. stav 3.", "title": "PRAVILNIKOSADRŽAJU",
             "end": "Broj 01-03-02-2-73",
             "url": FMUP + "file/Pravilnik o sadrzaju strucne obuke i osposobljavanju maticara za vodjenje maticnih knjiga.doc"},
            {"issue": "59/13", "name": "59-13.pdf", "start": "Na osnovu člana 11. stav 3.", "title": "PRAVILNIKOIZMJENAMA",
             "end": "Broj 01-03-02-1-167",
             "url": FMUP + "59 13Pravilnik o izmjenama i dopunama Pravilnika o sadržaju stručne obuke i osposobljavanja matičara za vođenje "
                           "matičnih knjiga.pdf"},
        ],
        "notes": [
            f"Issued by the Federal Minister of the Interior under čl. 11 st. 3 of the {LAW}. (MH-1055)",
            "Source: the Federal Ministry of the Interior's Word copy of the gazette pages of 68/12 and its PDF of the page of 59/13 "
            "(fmup.gov.ba/files), Bosnian text (the gazette prints three). Published 68/12 (15. 8. 2012), in force on the eighth day; 59/13 (31. 7. 2013), in force "
            "on the next day after publication.",
            LISTS,
            POSITION + "The items of čl. 3 are numbered 1) to 10) and 12): no 11) is printed. The final provisions of 59/13 are not applied.",
            "Not ingested: the forms (Obrazac 1; Obrazac 2, replaced by 59/13 čl. 4; Obrazac 3).",
        ],
    },
    "protection": {
        "slug": "pravilnik-o-tehnickoj-zastiti-maticnih-knjiga",
        "title": "PRAVILNIK O TEHNIČKOJ ZAŠTITI OBJEKATA I PROSTORA ZA SMJEŠTAJ I ČUVANJE MATIČNIH KNJIGA, SPISA I MATIČNOG REGISTRA",
        "name": "Pravilnik o tehničkoj zaštiti objekata i prostora za smještaj i čuvanje matičnih knjiga, spisa i matičnog registra",
        "gazette": "Službene novine Federacije BiH 68/12, 59/13",
        "published": {"issue": "68/12", "date": "2012-08-15", "source": DATED},
        "articles": 14,
        "titles": [
            ("part", "I - OPĆE ODREDBE"), ("part", "II - OPĆE MJERE ZAŠTITE"), ("part", "III -ČUVANJE MATIČNIH KNJIGA I SPISA"),
            ("part", "IV - RAČUNARSKI SISTEMI I ČUVANJE ELEKTRONSKIH EVIDENCIJA"), ("section", "1. Fizička sigurnost računarskog sistema"),
            ("section", "2. Prostor za smještaj servera na kojima se nalazi drugi primjerak izvornika matičnih knjiga i prvi primjerak "
                        "matičnog registra"),
            ("section", "3. ČUVANJE DRUGOG PRIMJERKA MATIČNIH KNJIGA I KOPIJE MATIČNOG REGISTRA"),
            ("section", "4. REALIZACIJA MJERA ZAŠTITE UTVRĐENIH OVIM PRAVILNIKOM"), ("part", "V - ZAVRŠNA ODREBA"),
        ],
        "fixes": [
            ("Zakona o matičnim knjigama. Poželjno je", "Zakona o matičnim knjigama.\nPoželjno je"),
            ("(UPS). Prostor u kome", "(UPS).\nProstor u kome"),
        ],
        "files": [
            {"issue": "68/12", "name": "68-12.doc", "start": "Na osnovu člana 79. stav 1. tačka 4)", "title": "TEHNIČKOJZAŠTITI",
             "end": "Broj 01-03-02-2-76",
             "url": FMUP + "file/Pravilnik o tehnickoj zastiti objekata i prostora za smjestaj i pohranu maticnih knjiga, spisa i maticnog "
                           "registra.doc"},
            {"issue": "59/13", "name": "59-13.pdf", "start": "Na osnovu člana 79. stav 1. tačka 4)", "title": "OIZMJENAMAIDOPUNAMA",
             "end": "Broj 01-03-02-1-168",
             "url": "https://mup.ks.gov.ba/sites/default/files/2023-05/pravilnik_o_the._zast._objekata_59-13.pdf"},
        ],
        "notes": [
            f"Issued by the Federal Minister of the Interior under čl. 79 st. 1 tač. 4) of the {LAW}. (MH-1055)",
            "Source: the Federal Ministry of the Interior's Word copy of the gazette pages of 68/12 (fmup.gov.ba/files), Bosnian text (the gazette "
            "prints three); 59/13 from the Bosnian text on the site of the Kanton Sarajevo ministry of the interior (mup.ks.gov.ba/propisi_svi), a "
            "retyped copy, not a gazette page. Published 68/12 (15. 8. 2012), in force on the eighth day; 59/13 (31. 7. 2013), in force on the next day "
            "after publication. The file that site lists as 68/12 is a draft of January 2012, not the act; it was not used.",
            LISTS,
            POSITION + "In čl. 4 and čl. 10 two paragraphs the copy runs together are separated: čl. 11 st. 4 cites čl. 10 st. 4 to 7, so čl. 10 has "
            "seven. The final provision of 59/13 is not applied.",
            "Printed as they are: čl. 1 'u danjem tekstu', čl. 3 'ministarsvo', čl. 7 'osigiran', čl. 8 item 4) 'iz tačke 2) stav 1.', čl. 12 "
            "'rekstriktivan', the title 'ZAVRŠNA ODREBA'.",
        ],
    },
    "forms": {
        "slug": "pravilnik-o-obrascima-maticnih-knjiga",
        "title": "PRAVILNIK O OBRASCIMA MATIČNIH KNJIGA I DRUGIM AKTIMA IZ MATIČNIH KNJIGA",
        "name": "Pravilnik o obrascima matičnih knjiga i drugim aktima iz matičnih knjiga",
        "gazette": "Službene novine Federacije BiH 86/12, 25/13, 36/13, 45/13, 66/13, 8/15",
        "published": {"issue": "86/12", "date": "2012-10-10", "source": DATED},
        "articles": 26,
        "titles": [
            ("part", "I - OPĆE ODREDBE"), ("part", "II - OBRASCI MATIČNIH KNJIGA I ELEMENTI NJIHOVE ZAŠTITE"),
            ("section", "1. Obrasci matičnih knjiga"), ("section", "2. Elementi zaštite matičnih knjiga"), ("part", "III - INDEKS MATIČNIH KNJIGA"),
            ("part", "IV - OBRASCI IZVODA I UVJERENJA IZ MATIČNIH KNJIGA"), ("section", "1. Vrste izvoda iz matičnih knjiga"),
            ("section", "2. Vjenčani list"), ("section", "3. Elementi zaštite izvoda iz matičnih knjiga"),
            ("section", "4. Uvjerenja iz matičnih knjiga"), ("part", "V - PRIJAVA ZA UPIS PODATAKA U MATIČNE KNJIGE"),
            ("part", "VI - EVIDENCIJA O IZDATIM IZVODIMA I UVJERENJIMA"),
            ("part", "VII - ŠTAMPANJE I DISTRIBUCIJA MATIČNIH KNJIGA I IZVODA IZ MATIČNIH KNJIGA"), ("part", "VIII - PRELAZNE I ZAVRŠNE ODREDBE"),
        ],
        "fixes": [
            # The Word copy prints the middle of čl. 24 after the act's number.
            ("s Obrascem\nstatistiku za 2011.", "s Obrascem broj 2A za Brčko Distrikt Bosne i Hercegovine.\nUkupan broj obrazaca izvoda, uvjerenja o "
             "državljanstvu i vjenčanih listova iz stava 1. ovog člana za svaku općinu i grad utvrdit će federalni ministar posebnim rješenjem na "
             "osnovu podataka iz Službenog izvještaja Federalnog zavoda za\nstatistiku za 2011."),
            ("formata A3.\nDimenzije", "formata A3. Dimenzije"), ("stav 2.\nZakona izrađuju", "stav 2. Zakona izrađuju"),
            ("sljedeći tekst:\n", "sljedeći tekst: "),
            ("štampaju dvostrano. Jedna", "štampaju dvostrano.\nJedna"),
            ("izbjeljivača. Zaštitni elementi", "izbjeljivača.\nZaštitni elementi"), ("Obrazac broj 8. Obrasci izvoda", "Obrazac broj 8.\nObrasci izvoda"),
            ("izbjeljivača. Zaštitne elemente", "izbjeljivača.\nZaštitne elemente"),
            ("br.: 9., 10. i\n11. i čine", "br.: 9., 10. i 11. i čine"), ("Obrazac broj\n12.", "Obrazac broj 12."),
            ("iz člana 11. stav\n1. tačka 2.", "iz člana 11. stav 1. tačka 2."),
        ],
        "files": [
            {"issue": "86/12", "name": "86-12.doc", "start": "Na osnovu člana 79. stav 1. tačka 2)", "title": "MATIČNIHKNJIGA",
             "end": "Broj 01-03-02-2-80/12", "url": FMUP + "file/Pravilnik o obrascima maticnih knjiga dr_aktima iz maticnih knjiga.doc"},
            {"issue": "25/13", "name": "25-13.pdf", "start": "Na temelju članka 79. stavak 1. točka 2)", "title": "PRAVILNIKOIZMJENAMA",
             "end": "Broj 01-03-02-2-46", "url": FMUP + "Pravilnik 25 kroz 13(1).pdf"},
            {"issue": "36/13", "name": "36-13.pdf", "start": "Na osnovu člana 79. stav 1. tačka 2)", "title": "PRAVILNIKOIZMJENAMA",
             "end": "Broj 01-03-02-2-90", "url": FMUP + "Pravilnik 36 kroz 13.pdf"},
            {"issue": "45/13", "name": "45-13.pdf", "start": "Na osnovu člana 79. stav 1. tačka 2)", "title": "PRAVILNIKOIZMJENAMA",
             "end": "Broj 01-03-02-2-90", "url": FMUP + "Pravilnik 45 kroz 13.pdf"},
            {"issue": "66/13", "name": "66-13.pdf", "start": "Na osnovu člana 79. stav 1. tačka 2)", "title": "PRAVILNIKOIZMJENAMA",
             "end": "Broj 01-03-02-1-176", "url": FMUP + "Pravilnik 66 kroz 13.pdf"},
            {"issue": "8/15", "name": "8-15.pdf", "start": "Na osnovu člana 79. stav 1. tačka 2)", "title": "PRAVILNIKOIZMJENAMA",
             "end": "Broj 01-03-02-2-248/14", "url": FMUP + "pravilnik 8 kroz 15.pdf"},
        ],
        "notes": [
            f"Issued by the Federal Minister of the Interior under čl. 79 st. 1 tač. 2) of the {LAW}. (MH-1055)",
            "Source: the Federal Ministry of the Interior's Word copy of the gazette pages of 86/12 and its PDFs of the pages of the amendments "
            "(fmup.gov.ba/files), Bosnian text. OF 25/13 ONLY THE CROATIAN TEXT WAS FOUND (the Ministry's file and the Kanton Sarajevo ministry's "
            "copy hold the same pages): its words stand in Croatian in čl. 9, 11, 17, 21 and 24a. Published 86/12 (10. 10. 2012), 25/13 (29. 3. 2013), 36/13 "
            "(10. 5. 2013), 45/13 (12. 6. 2013), 66/13 (28. 8. 2013) and 8/15 (2. 2. 2015), each in force on the next day; the act applies from 1. 6. 2013 "
            "(čl. 26 as amended by 25/13), the change of 45/13 from 15. 6. 2013.",
            LISTS,
            "The Word copy prints part of čl. 24 after the act's number; the ingest script puts it back, in the order of the Croatian gazette page "
            "of 86/12 (mup.ks.gov.ba), with which the division into paragraphs was compared.",
            POSITION + "Čl. 6 has the seven paragraphs 36/13 čl. 1 counts, so 'Dimenzije obrazaca …' belongs to st. 1 and the last two sentences are "
            "one paragraph; 'Tim ugovorom …' (a line of its own on the Croatian page, as are both "
            "sentences of čl. 6) belongs to čl. 21 st. 2, since 25/13 adds the new paragraph as st. 3 without renumbering.",
            "45/13 čl. 1 replaces čl. 4 'stav 3.' and is applied as printed: the paragraph on numbering and certifying the pages is gone, and st. 4, on "
            "the title page, stays beside the new st. 3 on the same page. It may have meant st. 4.",
            "Not ingested: the forms. 25/13 čl. 6, 36/13 čl. 3, 66/13 čl. 1 and 2 and 8/15 čl. 2 replace or add forms; the words of čl. 24a stay as "
            "25/13 and 8/15 wrote them, although 36/13 čl. 3 and 66/13 čl. 2 replaced some of the same forms again. The final provisions of the "
            "amending acts are not applied.",
        ],
    },
    "reports": {
        "slug": "pravilnik-o-obrascima-prijave-rodjenja-djeteta-i-potvrde-o-smrti",
        "title": "PRAVILNIK O OBRASCIMA PRIJAVE ROĐENJA DJETETA I POTVRDE O SMRTI",
        "name": "Pravilnik o obrascima prijave rođenja djeteta i potvrde o smrti",
        "gazette": "Službene novine Federacije BiH 68/12, 83/14",
        "published": {"issue": "68/12", "date": "2012-08-15", "source": DATED},
        "articles": 14,
        "titles": [
            ("part", "I - OPĆE ODREDBE"), ("part", "II - PRIJAVA ROĐENJA DJETETA"), ("part", "III - POTVRDA O SMRTI"),
            ("part", "IV - PRELAZNE I ZAVRŠNE ODREDBE"),
        ],
        "fixes": [],
        "files": [
            {"issue": "68/12", "name": "68-12.doc", "start": "Na osnovu člana 79. stav 2.", "title": "PRAVILNIKOOBRASCIMA",
             "end": "Broj 01-03-02-2-20/12", "url": FMUP + "file/Pravilnik o obrascima prijave rodjenja djeteta i potvrde o smrti.doc"},
            {"issue": "83/14", "name": "83-14.pdf", "start": "Na osnovu člana 79. stav 2.", "title": "PRAVILNIKOIZMJENAMA",
             "end": "Broj 01-03-02-2-293/14",
             "url": FMUP + "83 14Pravilnik o postupku polaganja i sadržaju posebnog stručnog ispita za matičara.pdf"},
        ],
        "notes": [
            f"Issued by the Federal Minister of the Interior with the Federal Minister of Health under čl. 79 st. 2 of the {LAW}. (MH-1055)",
            "Source: the Federal Ministry of the Interior's Word copy of the gazette pages of 68/12 and its PDF of the pages of 83/14 "
            "(fmup.gov.ba/files; the file is named after the exam rulebook on the same pages), Bosnian text; 68/12 agrees word for word with the "
            "PDF on the site of the Kanton Sarajevo ministry of the interior. Published 68/12 (15. 8. 2012), in force on the next day; 83/14 "
            "(10. 10. 2014), in force on the eighth day.",
            LISTS,
            POSITION + "83/14 čl. 4 changes the words 'stav 1.' in čl. 7 'st. 3', which is st. 4 after the insertion it makes first. The final provision of "
            "83/14 is not applied.",
            "Not ingested: the forms (Obrazac 1, replaced by 83/14 čl. 6, and Obrazac 2).",
        ],
    },
    "prices": {
        "slug": "odluka-o-cijeni-maticnih-knjiga-i-izvoda",
        "title": "ODLUKU O UTVRĐIVANJU CIJENE MATIČNIH KNJIGA, IZVODA IZ MATIČNIH KNJIGA, UVJERENJA O DRŽAVLJANSTVU I VJENČANOG LISTA",
        "name": "Odluka o utvrđivanju cijene matičnih knjiga, izvoda iz matičnih knjiga, uvjerenja o državljanstvu i vjenčanog lista",
        "gazette": "Službene novine Federacije BiH 48/25",
        "published": {"issue": "48/25", "date": "2025-06-27", "source": DATED},
        "articles": 6, "titles": [],
        "fixes": [],
        "files": [
            {"issue": "48/25", "name": "48-25.html", "start": "Na osnovu člana 19. stav (2) Zakona o Vladi", "title": "ODLUKUOUTVRĐIVANJU",
             "end": "V. broj 1063/2025",
             "url": "https://fbihvlada.gov.ba/bs/533-odluka-o-utvrdivanju-cijene-maticnih-knjiga-izvoda-iz-maticnih-knjiga-uvjerenja-o-"
                    "drzavljanstvu-i-vjencanog-lista"},
        ],
        "notes": [
            "Issued by the Government of the Federation on 25. 6. 2025 (V. broj 1063/2025). It replaces the decision of 82/24 (point V). The latest of "
            "the yearly decisions. (MH-1055)",
            "Source: the Government's page of the decision (fbihvlada.gov.ba/bs/533-…), which does not name the gazette issue; the act list of "
            "Službene novine FBiH has the decision in 48/25 (27. 6. 2025), two days after the session, and no other in 2025. No gazette page was read. "
            "In force on the next day after publication.",
            LISTS,
            "The act is divided into points: 'tačka I' is stored and cited as čl. I, the unnumbered paragraphs by position.",
            "Printed as they are: point II 'iz tačke l.' (a small L for I), the preamble's '2106 i 8/06' for 2/06.",
        ],
    },
}
