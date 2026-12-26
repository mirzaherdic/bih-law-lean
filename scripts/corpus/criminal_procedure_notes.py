"""The acts of criminal_procedure_laws.py (MH-92): sources, layout, corrections and the notes of their meta.json."""
import urllib.parse

PARLIAMENT = "https://www.parlament.ba/law/"
PROSECUTOR = "https://tuzilastvobih.gov.ba/files/docs/"
GAZETTE = "https://www.sluzbenilist.ba/page/akt/"
BRCKO = "https://skupstinabd.ba/3-zakon/ba/"
ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"

BRCKO_ZKP = BRCKO + urllib.parse.quote("Zakon o krivic--nom postupku Brc--ko Distrikta BiH/")
BRCKO_ZIKS = BRCKO + urllib.parse.quote(
    "Zakon o izvrs--enju krivic--nih sankcija, pritvora i drugih mjera u Brc--ko distriktu BiH/")

BY_93_09 = {"by": "93/09 čl. 5", "footnote": "Čl. 407., 408., 409., 410., 412. i 413. brišu se.", "kind": "act"}
BY_93_09_6 = {"by": "93/09 čl. 6", "footnote": "Čl. od 414. do 431. brišu se.", "kind": "act"}

BRCKO_DELETED = ("Član {} brisan Zakonom o izmjenama i dopunama Zakona o krivičnom postupku Brčko distrikta Bosne i "
                 "Hercegovine (Službeni glasnik Brčko distrikta BiH, broj 9/13).")

BY_15_21 = ("Glava „XXV – Posebne odredbe o izricanju sudske opomene“, nazivi članova i čl. 377. do 381. brišu se.")

ACTS: dict[str, dict] = {
    "state-zkp": {
        "jurisdiction": "state",
        "slug": "zakon-o-krivicnom-postupku-bosne-i-hercegovine",
        "title": "Zakon o krivičnom postupku Bosne i Hercegovine",
        "gazette": "Službeni glasnik BiH 3/03, 32/03 (ispr.), 36/03, 26/04, 63/04, 13/05, 48/05, 46/06, 76/06, 29/07, 32/07, "
                   "53/07, 76/07, 15/08, 58/08, 12/09, 16/09, 93/09, 72/13, 65/18",
        "url": PARLIAMENT + "DownloadDocument?lawDocumentId=fa3bb346-6741-4125-9f72-934360658e00&langTag=bs",
        "file": "source.pdf",
        "also": [PARLIAMENT + "LawDetails?lawId=1198",
                 PROSECUTOR + "Zakon_o_krivicnom_postupku_BiH_preciscena_nezvanicna_verzija_65_18_S.pdf",
                 PROSECUTOR + "Zakon_o_krivicnom_postupku_-_36_03_-_bos.pdf"],
        "struck": True,
        "consolidated": True,
        "start": "DIO PRVI",
        "end": "***",
        "drop": [("Neslužbeni prečišćeni tekst sadrži:", "Tužitelj) i drugi")],   # the footnote on the title, inside čl. 1
        "layout": {"title_below": True},
        "levels": [r"DIO ", r"GLAVA ", r"Odjeljak "],
        "plain": ["Ponavljanje postupka"],
        "corrected": [
            ("(u daljem tekstu:\nTužitelj) i drugi", "(u daljem tekstu: Tužitelj) i drugi"),
            # letters after the full stop, and titles in the line of the heading or of the text
            ("Član 72.a Naredba operateru telekomunikacija", "Član 72a.\nNaredba operateru telekomunikacija"),
            ("Član 123. Vrste mjera", "Član 123.\nVrste mjera"),
            *[(f"\nČlan 126.{c}\n", f"\nČlan 126{c}.\n") for c in "abcdefg"],
            ("Pretpretresno ročište U toku priprema", "Pretpretresno ročište\nU toku priprema"),
            ("Centralizacija podataka O krivičnim", "Centralizacija podataka\nO krivičnim"),
            ("Obilazak pritvorenika Predsjednik", "Obilazak pritvorenika\nPredsjednik"),
            # line breaks inside a sentence
            ("isključivo\ninstitucija", "isključivo institucija"),
            ("(član 24. stav 7.)\nu roku", "(član 24. stav 7.) u roku"),
            ("podnosi se\ntužiocu", "podnosi se tužiocu"),
            ("ili zakona\npropisano", "ili zakona propisano"),
            ("izvrši ili\nproduži", "izvrši ili produži"),
            ("može se saopćiti\nSudu", "može se saopćiti Sudu"),
            ("u skladu sa st.\n(4) i (5)", "u skladu sa st. (4) i (5)"),
            ("još najviše tri\n(3) mjeseca", "još najviše tri (3) mjeseca"),
            # punctuation and a list letter the source leaves beside words struck through (čl. 47, 86, 125, 165, 270, 283, 293)
            ("(4) , Sudija", "(4) Sudija"), ("maloljetnika. , Saslušanje", "maloljetnika. Saslušanje"),
            ("izostanak ne opravda, .", "izostanak ne opravda."), ("Sud nadležan, , kao", "Sud nadležan, kao"),
            ("na pretresu .", "na pretresu."), ("nije nadležan,\nb)\nb) ako", "nije nadležan,\nb) ako"),
            ("krivičnim djelom .", "krivičnim djelom."),
            # words of 36/03 the unofficial text leaves out in čl. 262 (see the notes)
            ("ispitivanja svjedoka i pitanja u korist", "ispitivanja svjedoka od stranke koja je pozvala svjedoka i pitanja "
             "u korist"),
        ],
        "deleted": [("Član 146.", ["čl. 145"]), ("Član 432.", [f"čl. {n}" for n in range(408, 432)])],
        "repealed": {
            "čl. 145": {"by": "13/05 čl. 2", "footnote": "Član 145. briše se.", "kind": "act"},
            **{f"čl. {n}": BY_93_09 for n in (408, 409, 410, 412, 413)},
            "čl. 411": {"by": "93/09 čl. 5", "footnote": "Dosadašnji član 411. postaje član 407.", "kind": "act"},
            **{f"čl. {n}": BY_93_09_6 for n in range(414, 432)},
        },
        "published": {"issue": "3/03", "date": "2003-02-10",
                      "source": "act list of Službeni glasnik BiH 3/03 on sluzbenilist.ba (gazette_toc.py, MH-92)"},
        "consolidation": {"status": "unofficial",
                          "by": "Parliamentary Assembly of BiH",
                          "by_bs": "Parlamentarna skupština BiH",
                          "label": "Neslužbeni prečišćeni tekst (mart 2023.)",
                          "evidence": "služi za internu upotrebu i na isti se ne može pozivati prilikom službene upotrebe"},
        "notes": [
            "The Parliamentary Assembly's 'Neslužbeni prečišćeni tekst (mart 2023.)', whose footnote says 'Ovaj "
            "neslužbeni prečišćeni tekst služi za internu upotrebu i na isti se ne može pozivati prilikom "
            "službene upotrebe.' It holds 3/03 (enacted by the High Representative) and its changes to 65/18 (21."
            " 9. 2018); no official consolidated text was found.",
            "The PDF prints deleted words struck through; they are left out (struck_text.py). The result was "
            "compared word by word with the Prosecutor's Office of BiH's unofficial consolidated text to 65/18; "
            "where the two differ, the amending laws in its register of laws were read, and the Assembly's text "
            "is right, except in the next note.",
            "čl. 262 st. 1: the Assembly's text leaves out 'od stranke koja je pozvala svjedoka' in the third "
            "sentence; 36/03 has the words and 58/08 čl. 76 quotes them, so they are put back.",
            "čl. 112: the prosecutor's copy ends the sentence with 'za ovu vrstu vještačenja', the Assembly's "
            "does not. 48/05, which changed the article, does not settle it; kept as the Assembly prints it.",
            "Deleted articles, kept without text: čl. 145 (13/05 čl. 2), 408 to 410, 412 and 413 (93/09 čl. 5; "
            "its old čl. 411 became čl. 407), 414 to 431 (93/09 čl. 6). 93/09 čl. 7 deleted the titles of "
            "chapters XXX and XXXI and renumbered XXXII to XXXIV as XXX to XXXII.",
            "Kept as printed: čl. 82, whose first paragraph has no number; čl. 65, 73, 277 and 332, whose last "
            "sentence lost its full stop with the deleted words.",
            "Not in the articles: the amending laws' own final provisions, which the source prints after the law."
            " Some decide which cases the changes apply to (e.g. 46/06 čl. 4, 58/08 čl. 125, 65/18 čl. 7).",
            "Punctuation the deleted words left behind is removed (čl. 47, 86, 125, 165, 270, 283, 293). "
            "Titles printed in the line of the article number (čl. 72a, 123) or of the text (čl. 146, 233a, 407) "
            "and lines broken inside a sentence are set as the others; a Cyrillic letter 'ј' inside Latin words "
            "is read as Latin.",
            "Amendment check: the act lists of Službeni glasnik BiH 2003 to 2026 (gazette_toc.py, read "
            "2026-12-25, MH-92) show no amending act after 65/18. 90/24, sometimes cited with the law, is a "
            "decision of the Council of Ministers on the costs of criminal procedure. Not conclusive (no act "
            "listed, the PDF unclear): 2007: 17, 25; 2012: 72; 2013: 16; 2014: 91; 2015: 15, 47, 49, 64, 66; "
            "2016: 27, 50, 73; 2017: 31, 61, 63, 65; 2018: 73; 2019: 18, 31, 47, 49, 51, 57, 58, 67, 71; 2020: 3,"
            " 5, 9, 11, 19, 37, 42, 50; 2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88; "
            "2023: 33, 67, 69, 73, 89; 2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5. Decisions of "
            "the Constitutional Court of BiH on the law were not searched.",
        ],
    },
    "state-ziks": {
        "jurisdiction": "state",
        "slug": "zakon-bosne-i-hercegovine-o-izvrsenju-krivicnih-sankcija-pritvora-i-drugih-mjera",
        "title": "Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera",
        "gazette": "Službeni glasnik BiH 22/16 (prečišćeni tekst: 12/10, 100/13)",
        "url": GAZETTE + "nxzL3ohz4nh78h77xsoaU=",
        "file": "source.html",
        "also": [PROSECUTOR + "Zakon_BiH_o_izvrsenju_krivicnih_sankcija,_pritvora_i_drugih_mjera_sl_prec_tekst_bos_22_16.pdf"],
        "consolidated": True,
        "start": "I - OSNOVNE ODREDBE",
        "end": "Predsjedavajući",
        "layout": {},
        "levels": [r"[IVX]+ - "],
        "sections": [r"\d+\. [A-ZČĆŽŠĐ]", r"[a-e][.)] [A-ZČĆŽŠĐ]"],
        "published": {"issue": "13/05", "date": "2005-03-09",
                      "source": "act list of Službeni glasnik BiH 13/05 on sluzbenilist.ba (gazette_toc.py, MH-92)"},
        "consolidation": {"status": "official",
                          "by": "Parliamentary Assembly of Bosnia and Herzegovina",
                          "by_bs": "Parlamentarna skupština Bosne i Hercegovine",
                          "label": "Službeni prečišćeni tekst",
                          "evidence": "official consolidated text ('Službeni prečišćeni tekst')"},
        "notes": [
            "The gazette's page of the official consolidated text ('Službeni prečišćeni tekst') of 22/16 (29. 3. "
            "2016): 13/05, 53/07 (enacted by the High Representative), 97/07, 37/09, 12/10 (an earlier "
            "consolidated text) and 100/13. Its čl. 260 names the laws it covers. Compared with the copy of the "
            "gazette pages at the Prosecutor's Office of BiH: no difference in words.",
            "Amendment check: the act lists of Službeni glasnik BiH 2003 to 2026 (gazette_toc.py, read "
            "2026-12-25, MH-92) show no amending act after 22/16. Not conclusive (no act listed, the PDF "
            "unclear): 2007: 17, 25; 2012: 72; 2013: 16; 2014: 91; 2015: 15, 47, 49, 64, 66; 2016: 27, 50, 73; "
            "2017: 31, 61, 63, 65; 2018: 73; 2019: 18, 31, 47, 49, 51, 57, 58, 67, 71; 2020: 3, 5, 9, 11, 19, 37,"
            " 42, 50; 2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88; 2023: 33, 67, 69, "
            "73, 89; 2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5.",
        ],
    },
    "brcko-zkp": {
        "jurisdiction": "brcko",
        "slug": "zakon-o-krivicnom-postupku-brcko-distrikta-bosne-i-hercegovine",
        "title": "Zakon o krivičnom postupku Brčko distrikta Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 33/13 (prečišćeni tekst), 27/14, 3/19, 16/20",
        "url": BRCKO_ZKP + urllib.parse.quote("01B34-13 Zakon o krivic--nom postupku, prec--is--c-eni tekst.pdf"),
        "file": "source.pdf",
        "also": [PROSECUTOR + "Zakon_o_krivicnom_postupku_BDBiH_precisceni_tekst_33_13_bos.pdf"],
        "start": "I – OPĆE ODREDBE",
        "layout": {"title_below": True},
        "levels": [r"I{1,3} [–-] ", r"(?i:glava) [IVX]+\b", r"Odjeljak "],
        "plain": ["Ponavljanje postupka"],
        "emptied": {f"čl. {n}": BRCKO_DELETED.format(n) for n in range(340, 375)},
        "repealed": {f"čl. {n}": {"by": "9/13 (Zakon o izmjenama i dopunama Zakona o krivičnom postupku Brčko distrikta BiH)",
                                  "footnote": BRCKO_DELETED.format(n), "kind": "act"} for n in range(340, 375)},
        "amendments": [
            {"act": "27/14", "file": "27-14.pdf", "url": BRCKO_ZKP + urllib.parse.quote(
                "02B27-14 Zakon o izmjenama i dopunama Zakona o KRIVIC--NOM POSTUPKU BRC--KO DISTRIKTA BIH.pdf")},
            {"act": "3/19", "file": "3-19.pdf", "url": BRCKO_ZKP + urllib.parse.quote(
                "03B03-19 Zakon o izmjenama i dopunama Zakona o krivicnom postupku B.pdf")},
            {"act": "16/20", "file": "16-20.pdf", "url": BRCKO_ZKP + urllib.parse.quote(
                "04B16-20 Zakon o dopuni Zakona o krivic--nom postupku Brc--ko distrikta BiH.pdf")},
        ],
        "notes": [
            "Base: the official consolidated text the Legislative Commission of the Assembly established on 9. "
            "10. 2013 (No. 01.3.-05-1123/13; 10/03 with 48/04, 6/05, 14/07, 19/07, 21/07, 2/08, 17/09 and 9/13), "
            "from the Assembly's register of laws, with 27/14, 3/19 and 16/20 applied here. The Assembly's file "
            "name says 34/13; the amending laws and the prosecutor's copy cite 33/13, used here.",
            "The Assembly's files of the base and of the three amending laws were compared word by word with the "
            "copies at the Prosecutor's Office of BiH: no difference but the letterhead. The days of publication "
            "are not on the files.",
            "27/14 čl. 1 replaces st. 1 of čl. 34 ('Stav 1 mijenja se'), which applied the rules on the "
            "disqualification of judges to prosecutors and others, by a text on who decides on the "
            "disqualification of prosecutors, which was the subject of st. 2. Applied as written; it looks like a"
            " mistaken paragraph number.",
            "čl. 340 to 374 were deleted by 9/13; the consolidated text prints for each the sentence that says "
            "so, recorded in `repealed`.",
            "Kept as printed: čl. 126b, whose paragraphs start at (3); čl. 72 st. 3, which repeats a sentence. "
            "Lines the amending laws' files break inside a sentence are joined.",
            "Amendment check: the Assembly's register of laws lists 27/14, 3/19 and 16/20 and no later amendment "
            "(read 2026-12-25). The gazette's own site was not reachable.",
        ],
    },
    "brcko-ziks": {
        "jurisdiction": "brcko",
        "slug": "zakon-o-izvrsenju-krivicnih-sankcija-pritvora-i-drugih-mjera-u-brcko-distriktu-bosne-i-hercegovine",
        "title": "Zakon o izvršenju krivičnih sankcija, pritvora i drugih mjera u Brčko distriktu Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 31/11",
        "url": BRCKO_ZIKS + urllib.parse.quote("000 31-11 Zakon o izvrs--enju krivic--nih sankcija, pritvora i drugih mjera "
                                               "u Brc--ko distriktu Bosne i Hercegovine.pdf"),
        "file": "source.pdf",
        "also": [],
        "start": "I - OSNOVNE ODREDBE",
        "end": "Broj: 01-02",
        "layout": {},
        "levels": [r"[IVX]+ - "],
        "sections": [r"\d+\. [A-ZČĆŽŠĐ]", r"[a-e][.)] [A-ZČĆŽŠĐ]"],
        "corrected": [("(2 Sud obavještava", "(2) Sud obavještava")],
        "notes": [
            "The Assembly's file of the law adopted on 12. 10. 2011 (No. 01-02-463/11), from its register of "
            "laws; no second copy was found to compare. It repeals the law of 8/00, 1/01, 19/07 and 36/07 (čl. "
            "80). The day of publication is not on the file.",
            "čl. 63 prints '(2 Sud obavještava'; set as '(2) Sud obavještava'.",
            "Amendment check: the Assembly's register of laws lists no amendment (read 2026-12-25). The gazette's"
            " own site was not reachable.",
        ],
    },
    "rs-zkp": {
        "jurisdiction": "rs",
        "slug": "zakon-o-krivicnom-postupku-republike-srpske",
        "title": "Закон о кривичном поступку Републике Српске",
        "gazette": "Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21",
        "url": ASSEMBLY + "Zakon_o_krivicnom_postupku_RS_4.zip",
        "file": "53-12.zip",
        "also": [PROSECUTOR + "Zakon_o_krivicnom_postupku_RS_53_12.pdf", PROSECUTOR + "ZKP_RS_izmjene_i_dopune_b.pdf"],
        "cyrillic": True,
        "start": "ДИО ПРВИ",
        "end": "Број: 01-724",
        "copy": {"file": "53-12-copy.pdf", "url": PROSECUTOR + "Zakon_o_krivicnom_postupku_RS_53_12.pdf",
                 "start": "ДИО ПРВИ", "end": "Број: 01-724"},
        "corrected_after": [("треба одузети по\nКривичном", "треба одузети по Кривичном"),
                            ("Босне и\nХерцеговине", "Босне и Херцеговине"),
                            ("другим важним околностима\n", "другим важним околностима.\n"),
                            ("није другачије прописано\n", "није другачије прописано.\n"),
                            # article titles wrapped after a comma
                            ("у случају обуставе поступка,\n", "у случају обуставе поступка, "),
                            ("неурачунљивости осумњиченог,\n", "неурачунљивости осумњиченог, "),
                            ("Одлуке о кривичној санкцији, трошковима поступка,\n",
                             "Одлуке о кривичној санкцији, трошковима поступка, ")],
        "no_full_stop": {"čl. 240": "другим важним околностима", "čl. 424": "није другачије прописано"},
        "layout": {"title_above": True},
        "levels": [r"ДИО ", r"[IVXL]+[а-ш]? [А-ШЂЈЉЊЋЏ]{2}"],
        "sections": [r"\d+\. [А-ШЂЈЉЊЋЏ]"],
        "amendments": [
            {"act": "91/17", "file": "91-17.zip", "url": ASSEMBLY + "Zakon%20o%20izmjenama%20i%20dopunama%20Zakona%20o%20"
             "krivicnom%20postupku%20Republike%20Srpske_la.zip"},
            {"act": "66/18", "file": "66-18.zip", "url": ASSEMBLY + "Zak%20izmj%20Zak%20krivicni%20postupak_la.zip"},
            {"act": "15/21", "file": "15-21.zip", "url": ASSEMBLY + "zakon%20o%20izmj%20i%20dop%20Zakona%20o%20krivicnom%20"
             "postupku%20RS_la.zip"},
        ],
        "repealed": {f"čl. {n}": {"by": "15/21 čl. 45", "footnote": BY_15_21, "kind": "act"} for n in range(377, 382)},
        "published": {"issue": "53/12", "date": "2012-06-11",
                      "source": "act list of Službeni glasnik Republike Srpske 053/2012 on slglasnik.org (gazette_toc.py, MH-92)"},
        "notes": [
            "Text: the National Assembly's file of the adopted law (Cyrillic, 53/12 of 11. 6. 2012) with 91/17 "
            "(4. 10. 2017), 66/18 (17. 7. 2018) and 15/21 (23. 2. 2021) applied here from the Assembly's files of"
            " the adopted laws, which are in Latin script and are written here in Cyrillic, the script of the "
            "code. No official consolidated text was found.",
            "The Word file of 53/12 lost its automatic paragraph and item numbers; they were put back from the "
            "Prosecutor's Office of BiH's copy of the gazette text, which has the same words. 15/21 was compared "
            "with that office's copy of the gazette page in the Bosnian language: the same provisions and "
            "numbers, only the language variety differs. Its copies of 91/17 and 66/18 are scans and were not "
            "compared.",
            "91/17 čl. 1 changes 'тужилац' to 'јавни тужилац (у даљем тексту: тужилац)' in čl. 1 'and in the "
            "whole text': with the short form so defined, the other articles keep 'тужилац'. 91/17 čl. 2 changes "
            "'Кривични закон' to 'Кривични законик'; the general 'кривични закон' with a small letter (čl. 224 "
            "st. 2, 299) stays.",
            "15/21 čl. 10 changes 'казна дуготрајног затвора' to 'казна доживотног затвора' in the whole text; "
            "čl. 41 then adds 'казну доживотног затвора' after 'дуготрајног затвора' in čl. 333 st. 1 a), so that"
            " point keeps both.",
            "15/21 čl. 45 deletes chapter XXV with čl. 377 to 381: the articles stay without text, with their "
            "titles. 15/21 deletes st. 4 of čl. 200, while the new čl. 423 st. 6 keeps the final decisions made "
            "under it in force.",
            "Kept as printed: 'уврђеног' (čl. 310); čl. 240 and 424 without a final full stop.",
            "Amendment check: the act lists of Službeni glasnik Republike Srpske 2012 to 2026 (gazette_toc.py, "
            "read 2026-12-25 and 26, MH-92) show the three amending laws and no other. Not conclusive (no act "
            "listed, the PDF unclear): 2012: 50, 80, 108; 2014: 39, 105; 2016: 75, 99; 2018: 55, 110; 2020: 113; "
            "2021: 3; 2022: 116; 2024: 74, 104. Decisions of the RS Constitutional Court on the law were not "
            "searched.",
        ],
    },
    "rs-ziks": {
        "jurisdiction": "rs",
        "slug": "zakon-o-izvrsenju-krivicnih-i-prekrsajnih-sankcija-republike-srpske",
        "title": "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske",
        "gazette": "Službeni glasnik Republike Srpske 63/18, 55/23, 29/26",
        "url": ASSEMBLY + "Zakon%20o%20izvrsenju%20krivicnih%20sankcija_la.zip",
        "file": "63-18.zip",
        "also": ["https://www.ohr.int/ohr-dept/legal/laws-of-bih/pdf/New2021/RS_63-18.pdf"],
        "start": "OSNOVNE ODREDBE",
        "end": "Broj: 02/1-021-676/18",
        "layout": {},
        "levels": [r"GLAVA [IVX]+$"],
        "sections": [r"\d+[a-z]?\. [A-ZČĆŽŠĐ]"],
        "corrected": [("OSNOVNE ODREDBE\nČlan 1.", "GLAVA I\nOSNOVNE ODREDBE\nČlan 1."),   # the start line
                      ("od najmanje\nšest mjeseci", "od najmanje šest mjeseci"), ("mjere na bilo\nkojem", "mjere na bilo kojem"),
                      # čl. 44: Word's own numbering of the items runs 6), 8), 7), 8), 9)
                      ("\n8) ako odbije raspoređivanje", "\n7) ako odbije raspoređivanje"),
                      ("\n7) ako je prilikom zasnivanja", "\n8) ako je prilikom zasnivanja"),
                      ("\n8) ako ne postoji mogućnost", "\n9) ako ne postoji mogućnost"),
                      ("\n9) kada dva puta uzastopno", "\n10) kada dva puta uzastopno")],
        "amendments": [
            {"act": "55/23", "file": "55-23.zip", "url": ASSEMBLY + "Zakon%20o%20izmj%20i%20dop%20Zak%20o%20izvrsenju%20"
             "krivicnih%20i%20prekrsajnih%20sankci_la.zip"},
            {"act": "29/26", "file": "29-26.zip", "url": ASSEMBLY + "la/lat%20Zakon%20o%20izmj%20i%20dop%20Zakona%20o%20"
             "izvrsenju%20kriv%20i%20prekrs%20sankcija.zip"},
        ],
        "published": {"issue": "63/18", "date": "2018-07-11",
                      "source": "act list of Službeni glasnik Republike Srpske 063/2018 on slglasnik.org (gazette_toc.py, MH-92)"},
        "notes": [
            "Text: the National Assembly's file of the adopted law (63/18 of 11. 7. 2018, Latin script) with "
            "55/23 (22. 6. 2023) and 29/26 (7. 4. 2026) applied here from the Assembly's files of the adopted "
            "laws. No consolidated text and no copy of the gazette pages was found; the paragraph and item "
            "numbers and the section titles were compared with OHR's English translation of 63/18.",
            "The numbers are Word's automatic numbers. In čl. 44 st. 1 they run 6), 8), 7), 8), 9); set as 7) to "
            "10), as in OHR's translation. čl. 43 st. 1 has four items here and three in the translation, which "
            "leaves out item 2) (resignation).",
            "55/23 čl. 1 changes 'dugotrajnog' to 'doživotnog' in the whole text; the title of chapter IX is "
            "changed with it.",
            "Articles added without a section title of their own stand in the section before them; čl. 227a, on "
            "the psychosocial treatment 29/26 added, so stands under the title on treatment of addiction.",
            "Kept as printed: čl. 65 st. 2 'načelnik Odjeljenja za nadzor'; čl. 153 st. 3 after 55/23 čl. 16, "
            "whose words do not fit the sentence well. čl. 196 refers to čl. 72 to 196, itself included.",
            "Amendment check: the act lists of Službeni glasnik Republike Srpske 2012 to 2026 (gazette_toc.py, "
            "read 2026-12-25 and 26, MH-92) show 55/23 and 29/26 and no other change of 63/18. Not conclusive (no"
            " act listed, the PDF unclear): 2012: 50, 80, 108; 2014: 39, 105; 2016: 75, 99; 2018: 55, 110; 2020: "
            "113; 2021: 3; 2022: 116; 2024: 74, 104. Decisions of the RS Constitutional Court on the law were not"
            " searched.",
        ],
    },
}
