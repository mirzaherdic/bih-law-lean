"""Sources, readings and notes of the two constitutions k10_zp_constitutions.py ingests (MH-2241)."""
HBZ = "https://www.vladahbz.com/sadrzaj/dokumenti/narodne-novine/"
OHR = ("https://web.archive.org/web/20160310015128id_/http://www.ohr.int/ohr-dept/legal/laws-of-bih/pdf/001%20-%20Constitutions/"
       "Cantonal%20Constitutions/C-10%20-%20Amendment%20I%20to%20Canton%2010%20Const%209-00.pdf")
U11 = ("Utvrđuje se da odredbe čl. 4, 8, 9. i 78. Ustava Hercegbosanske županije (\"Narodne novine Hercegbosanske županije\", broj 3/96), "
       "nisu u skladu sa Ustavom Federacije Bosne i Hercegovine.")


def gone(numbers, note: int, amendment: str, words: str) -> dict:
    return {f"čl. {n}": {"by": f"Amandman {amendment}, 18/21", "footnote": f"{note + i} {words} {amendment}"}
            for i, n in enumerate(numbers)}


ACTS = {
    "k10": {
        "slug": "ustav-hercegbosanske-zupanije", "jurisdiction": "canton-10", "title": "Ustav Hercegbosanske županije",
        "gazette": ("Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst; first published in 1/96), 9/00, 9/04, 10/05; "
                    "Službene novine Federacije BiH 24/98 (presuda Ustavnog suda FBiH U-11/97)"),
        "files": {
            "NN_03_1996.pdf": {"url": HBZ + "1996/NN_03_1996.pdf",
                               "sha256": "2258accb20e0f99d521d8b46102d43df1f34aa763cb04d16e4fe38e70daa1d3a"},
            "ohr-amendment-i-9-00.pdf": {"url": OHR, "pages": (1, 1), "first": "AMENDMENT I",
                                         "sha256": "2f7db4d87b9b15fc5841bd69b65b650318bda625785ca6449f956dede6fbfa78"},
            "NN_09_2004.pdf": {"url": HBZ + "2004/NN_09_2004.pdf", "pages": (2, 2), "first": "AMANDMANE II-IV", "end": "Ovi amandmani",
                               "sha256": "79d13be8f2ffbe6e281a67b46361e7145b5b53453308841e817e860e01ea4955"},
            "NN_10_2005.pdf": {"url": HBZ + "2005/NN_10_2005.pdf", "pages": (2, 3), "first": "AMANDMAN od V", "end": "Ovi Amandmani",
                               "hyphenated": ["kazneno-pravnoj"],
                               "sha256": "a1800e52ae831de07df5b72f5d32b37b575e39935ec7342e696b479ae95ac6b5"},
        },
        "source_urls": [HBZ + "1996/NN_03_1996.pdf", HBZ + "2004/NN_09_2004.pdf", HBZ + "2005/NN_10_2005.pdf", OHR,
                        "https://www.ustavnisudfbih.ba/bs/open_page_nw.php?l=bs&pid=158"],
        "base": "NN_03_1996.pdf", "text": "canton-10-ustav-hercegbosanske-zupanije-3-96.txt", "base_articles": 85,
        "edits": "canton-10-ustav-hercegbosanske-zupanije.json",
        "titles": {
            "I - USPOSTAVA ŽUPANIJE": "division", "II. LJUDSKA PRAVA I TEMELJNE SLOBODE": "division",
            "III - OVLASTI ŽUPANIJSKE VLASTI": "division", "IV - USTROJ ŽUPANIJSKE VLASTI": "division",
            "a) Zakonodavna vlast Županije": "power", "b) Izvršna vlast Županije": "power", "2) Vlada Županije": "section",
            "c) Sudbena vlast Županije": "power", "V - OPĆINSKE VLASTI": "division", "1. Opće odredbe": "section",
            "2. Općinsko vijeće": "section", "3. Općinski načelnik": "section", "4. Općinski sudovi": "section",
            "VI - AMANDMANI NA USTAV ŽUPANIJE": "division",
            "VII - USVAJANJE I STUPANJE NA SNAGU USTAVA ŽUPANIJE I PRIJELAZNA RJEŠENJA": "division"},
        "published": {"issue": "1/96", "date": "1996-03-26",
                      "source": "the Constitution's own date (adopted 26. 3. 1996, in force on adoption, čl. 77 st. 2); the issue 1/96 of "
                                "the gazette is dated 10. 4. 1996"},
        "repealed": {a: {"by": "Presuda Ustavnog suda FBiH U-11/97, Službene novine Federacije BiH 24/98 (17. 6. 1998)", "footnote": U11,
                         "kind": "act"} for a in ("čl. 4", "čl. 8", "čl. 9", "čl. 78")},
        "notes": [
            "**Not an official consolidated text as it stands.** The base is the consolidated text of 3/96 (23. 12. 1996, item 19, pp. 29-36), "
            "which the Assembly's working group for regulations established on 19. 12. 1996 (Broj: 01-K-1/96) from the Constitution and its "
            "first amendments, both in 1/96 (10. 4. 1996; adopted 26. 3. 1996). Applied here (scripts/corpus/amend.py): Amendment I, "
            "9/00 (Assembly, 14. 7. 2000); II-IV, 9/04 (25. 9. 2004; Assembly, 16. 9. 2004, Broj: 01-02-30.2/04); V-X, 10/05 (20. 11. 2005; "
            "Assembly, 11. 10. 2005, Broj: 01-02-26.3/05); and the judgment U-11/97.",
            "Source of the words: 3/96 is a scan on the Government's site; it was transcribed by eye from the page images "
            "(scripts/corpus/transcribed/canton-10-ustav-hercegbosanske-zupanije-3-96.txt) and compared word by word with the file's OCR layer. "
            "9/04 and 10/05 have a text layer. The English text of the Office of the High Representative was used to compare the result.",
            "**Amendment I was read only in English.** The issue 9/00 is not online (the gazette's yearly register has it: item 'Amandman na "
            "Ustav Hercegbosanske županije', no. 9, p. 155). The translation of the Office of the High Representative says that Article 19 "
            "'shall be amended to read: The Parliament shall consist of 25 representatives' and that it is in force 8 days after publication. "
            "Only the number in čl. 19 was changed (30 to 25); the gazette's own Croatian words may differ.",
            "**Constitutional Court of FBiH, U-11/97 of 19. 2. 1998** (Službene novine Federacije BiH 24/98, 17. 6. 1998): čl. 4, 8, 9 and 78 are "
            "not in conformity with the FBiH Constitution, čl. 11 is. No amendment changed the four since. By čl. IV.C.12 b) of the FBiH "
            "Constitution such a provision is not applied, so they are empty here and recorded under `repealed`; the gazette never deleted them. "
            "The words left out are in scripts/corpus/transcribed/: čl. 4 gave the official name 'HERCEGBOSANSKA ŽUPANIJA', čl. 8 the coat of "
            "arms, čl. 9 the flag, čl. 78 the continued application of the laws in force and of the regulations of 'HR H-B'. The Assembly "
            "resolved on 12. 10. 1999 (11/99) to appeal against U-11/97 and U-24/98 to the Constitutional Court of BiH; no outcome was found.",
            "**Judgments known only from later ones, not read:** U-24/98 of 10. 11. 1998 and U-29/98 of 11. 11. 1998 (both Službene novine "
            "Federacije BiH 3/99). U-48/17 cites U-24/98 for čl. 10 (the language named 'bošnjački'), which Amendment VI has replaced; the Court's "
            "opinion on Kanton 10 in 5/25 (U-4/25) and its judgment U-21/24 cite U-29/98 for the name 'županija'. The name stands in the text and "
            "is kept as published. The proceedings on čl. 2 and čl. 10 st. 1 and 2 were discontinued in U-48/17 (point 4 of the operative part, "
            "56/18), Amendments V and VI having changed them.",
            "Readings of the amendments, kept to the letter: čl. 2 'ovom Ustavom'; čl. 20 'biraju se rok od četiri godine'; čl. 65 "
            "'kunstitutivni'; čl. 25 'kazneno-pravnoj' (divided at a line end, as 'građansko-pravnoj' is written in the same sentence). "
            "The gazette prints the closing full stop after the quotation mark. Amendment III replaced čl. 65 on the election procedure by the rule on the national "
            "background of mayor and chair. Amendment IV replaced both paragraphs of čl. 67.",
            "Provisions no amendment touched, though later amendments or laws bear on them: čl. 62 c) (the council elects and dismisses the mayor, "
            "beside čl. 67), čl. 69 e), čl. 30-36 (the governor) and čl. 51-53, 73 (appointment of judges). Whether they still bind is not said here.",
            "Kept as printed: no item f) in čl. 15; 'mogu biti ostvarivanje' (čl. 16), no full stop at the end of čl. 34 st. 1, 'nacionaini' "
            "(čl. 37 st. 2), 'zaodređene' (čl. 47), 'održava' (čl. 51), 'odgovorni građanskom postupku' (čl. 54), the full stop after a) in čl. 56, 'donošenja' "
            "(čl. 62 a), 'može se konačno razmatrati … prije isteka roka' (čl. 75 st. 2, where the English text and the constitution of the "
            "Posavina canton have a negation), the heading '2) Vlada Županije' without a '1)', and 'V - 1.' to '4.'.",
            "Amendment check (2026-12-26, MH-2241): laws and decisions to 2025 cite the Constitution as '3/96, 9/00, 9/04 i 10/05'; the text of "
            "the gazette's issues of 1996 to 2025 on the Government's site shows no other amendment (6/08 only appoints a drafting "
            "commission). Not checked: most of 2000, 17 issues that are scans with almost no text (among them 13-15/99, 1-3/01, 10-13/01, 7/02, "
            "15/03, 5/05, 2/06, 3/10, 8/10), and 2026."],
    },
    "zp": {
        "slug": "ustav-zupanije-posavske", "jurisdiction": "canton-posavski", "title": "Ustav Županije Posavske",
        "gazette": "Narodne novine Županije Posavske 15/23 (pročišćeni tekst; 1/96, 3/96, 7/99, 3/00, 5/00, 7/04, 18/21)",
        "files": {
            "broj-15-23.pdf": {"path": "2023/Narodne novine ŽP br. 15_.pdf", "pages": (1, 16), "first": "USTAV ŽUPANIJE POSAVSKE",
                               "end": "VLADA ŽUPANIJE POSAVSKE",
                               "sha256": "3fac42877e54af441b73d933c4cd467f738ce5d778e5af779bc4e2c7de9028af"},
            "broj-1-96.doc": {"path": "1996-1999/1996/Broj 1-96.doc", "first": "U S T A V", "end": "Bosna i Hercegovina",
                              "sha256": "ff7b30ffa080736e4778dfb55abb7ab22484d3ae4ab071f73e51575faf39209b"},
            "broj-3-96.doc": {"path": "1996-1999/1996/Broj 3-96.doc", "first": "U Ustavu Županije Posavske", "end": "Bosna i Hercegovina",
                              "sha256": "a829a6e6ad3b3b32d54a04d6effe51609f8354d22f04ffecfdbacac51fc89dd5"},
            "broj-7-99.doc": {"path": "1996-1999/1999/Broj 7-99.doc", "first": "U Ustavu Županije Posavske", "end": "Bosna i Hercegovina",
                              "sha256": "c3005ccc3029cd222cf97f093ecfacc6c732e8217fa9e88288272831f1a6bcfe"},
            "broj-3-00.doc": {"path": "2000-2009/2000/Broj 3-00.doc", "first": "U Ustavu Županije Posavske", "end": "Bosna i Hercegovina",
                              "sha256": "ddcc77f957f7279f8ed3f2c07a45055958f0efa77cf01fd3ef42d3175ea46775"},
            "broj-5-00.doc": {"path": "2000-2009/2000/Broj 5-00.doc", "first": "U Ustavu Županije Posavske", "end": "Bosna i Hercegovina",
                              "sha256": "0bbc79eb098cd7560db85287ccd79cf204a21a99c7366f799486b9f2227fcd67"},
            "broj-7-04.doc": {"path": "2000-2009/2004/Broj 7-04.doc", "first": "AMANDMAN V", "end": "Bosna i Hercegovina",
                              "sha256": "5a20faf7205347cec8824e3e5e42e064030aca44b287427bda7b188ae8a537c7"},
            "broj-18-21.pdf": {"path": "2021/Narodne novine ŽP br. 18_ .pdf", "pages": (1, 4), "first": "Amandmane XIII-XXXIII",
                               "end": "Bosna i Hercegovina",
                               "sha256": "8f3386cf461949327d67e95a0a6289bbe03b48a5dc9c75edd1bcdf092d6a4156"},
        },
        "source_urls": ["https://www.zupanijaposavska.ba/", "https://drive.proton.me/urls/H1RAMJGET8#YPeRivbQPWqx",
                        "https://www.ustavnisudfbih.ba/bs/open_page_nw.php?l=bs&pid=545"],
        "base": "broj-1-96.doc", "base_articles": 86, "edits": "canton-posavski-ustav-zupanije-posavske-provjera-15-23.json",
        "layout": [
            (["Članak 58.", "Svaka općina ima", "Članak 29."], ["Članak 58.", "Svaka općina ima općinsko vijeće.", "Članak 59."]),
            (["a) poduzima sve potrebite mjere", "i djeluje sukladno"], None),
            (["Ustav Županije usvojit će", "5 odbornika", "u svakoj općinskoj"], None),
            (["VII. USVAJANJE", "USTAVA ŽUPANIJE", "I PRIJELAZNA"], None),
        ],
        "titles": {
            "I. USPOSTAVA ŽUPANIJE": "division", "II. LJUDSKA PRAVA I TEMELJNE SLOBODE": "division",
            "III. OVLASTI ŽUPANIJSKE VLASTI": "division", "IV. USTROJ ŽUPANIJSKE VLASTI": "division",
            "A. ZAKONODAVNA VLAST ŽUPANIJE": "power", "B. IZVRŠNA VLAST ŽUPANIJE": "power", "VLADA ŽUPANIJE": "section",
            "C. SUDBENA VLAST ŽUPANIJE": "power", "V. OPĆINSKE VLASTI": "division", "1. OPĆE ODREDBE": "section",
            "3. Općinski načelnik": "section", "4. Općinski sudovi": "section", "VI. AMANDMANI NA USTAV ŽUPANIJE": "division",
            "VII. USVAJANJE I STUPANJE NA SNAGU USTAVA ŽUPANIJE I PRIJELAZNA RJEŠENJA": "division"},
        "official": {
            "file": "broj-15-23.pdf", "first_note": 3, "last_note": 53,
            "footnotes": r"\d+ ?(?:Sadrži|Prvobitn|Stavak|Članak \d+\.[a-c]|Amandmanom|Navedeni)|5/00\), Amandman od",
            "layout": [(["Ustav Županije usvojit će", "1990. godine"], None)],
            "titles": {
                "I. USPOSTAVA ŽUPANIJE": "division", "II. LJUDSKA PRAVA I TEMELJNE SLOBODE": "division",
                "III. OVLASTI ŽUPANIJSKE VLASTI": "division", "IV. USTROJ ŽUPANIJSKE VLASTI": "division",
                "A. ZAKONODAVNA VLAST ŽUPANIJE": "power", "B. IZVRŠNA VLAST ŽUPANIJE": "power", "C. SUDBENA VLAST ŽUPANIJE": "power",
                "D. MEHANIZAM ZAŠTITE VITALNOG NACIONALNOG INTERESA": "power", "V. OPĆINSKE VLASTI": "division",
                "1. OPĆE ODREDBE": "section", "VI. AMANDMANI NA USTAV ŽUPANIJE": "division",
                "VII. USVAJANJE I STUPANJE NA SNAGU USTAVA ŽUPANIJE I PRIJELAZNA RJEŠENJA": "division"},
            "differ": ["čl. 1", "čl. 15", "čl. 27", "čl. 41", "čl. 45", "čl. 50", "čl. 52", "čl. 54b", "čl. 54c", "čl. 55", "čl. 56", "čl. 58", "čl. 63", "čl. 64", "čl. 69", "čl. 71", "čl. 72", "čl. 74", "čl. 76", "čl. 77", "čl. 84"],
            "consolidation": {
                "status": "official", "by": "the Assembly's Committee for the Constitution, Rules of Procedure and Legislation",
                "by_bs": "Odbor za Ustav, Poslovnik i zakonodavstvo Skupštine Županije Posavske", "label": "PROČIŠĆENI TEKST",
                "evidence": "established by the Assembly's Odbor za Ustav, Poslovnik i zakonodavstvo on 9. 10. 2023"},
        },
        "published": {"issue": "1/96", "date": "1996-04-10",
                      "source": "the masthead of 1/96 ('Orašje, 10. travnja 1996. godine'), the day the Constitution was adopted"},
        "repealed": (gone(range(30, 38), 15, "XXII", "Prvobitni članak brisan je Amandmanom")
                     | gone([53], 31, "XXVIII", "Prvobitni članak brisan je Amandmanom")
                     | gone(range(78, 84), 47, "XXXII", "Navedeni članak brisan je Amandmanom")),
        "notes": [
            "**Official consolidated text**, titled 'PROČIŠĆENI TEKST', in 15/23 of 27. 10. 2023 (from p. 781): established by the Assembly's Odbor za Ustav, Poslovnik i "
            "zakonodavstvo on 9. 10. 2023 (Broj: 01-02-56-3/23) and applied from its publication. It covers 1/96 (adopted and published 10. 4. 1996, Broj: "
            "01-I-9/96), Amendment I, 3/96 (23. 11. 1996), II, 7/99 (30. 11. 1999), III, 3/00 (12. 4. 2000), IV, 5/00 (17. 7. 2000), V-XII, 7/04 "
            "(19. 11. 2004; Assembly, 1. 10. 2004) and XIII-XXXIII, 18/21 (23. 12. 2021; Assembly, 16. 12. 2021). Acts of the canton since "
            "then cite the Constitution as '15/23 - pročišćeni tekst'.",
            "**Checked against the acts themselves (MH-2241):** the recipe applies all the amendments to the text of 1/96 "
            "(scripts/corpus/amendments/canton-posavski-ustav-zupanije-posavske-provjera-15-23.json) and compares the result with 15/23. 69 of the 90 articles "
            "agree letter for letter. Elsewhere 15/23 mostly corrects misprints or changes capitals and list commas. In these places its words "
            "are not those the Assembly adopted: čl. 41 a) 'izvršavanje zakona' (1/96: 'županijskih zakona'); čl. 52 st. 4 'sucu' "
            "(XXVII: 'sucima Županijskog/Kantonalnog suda'); čl. 54b st. 1 'vitalnih interesa' (XXIX: 'vitalnih nacionalnih interesa'); čl. 54c st. 3 "
            "'Ako sud odluči' (XXIX: 'Ako Ustavni sud odluči'); čl. 64 'službenom glasniku' (1/96: 'službenom glasilu'); čl. 71 st. 1 'na području' (1/96: "
            "'za područje'); čl. 74 st. 4 'sucima' (XXX: 'sucima općinskih sudova'). A finding that turns on one of these words must read the amendment.",
            "Layout of 15/23: the footnotes and their numbers are left out (those on deleted articles are kept under `repealed`); of a deleted point only the letter is "
            "printed (čl. 27 c), 62 c), 69 e)), which is left out; 'c) c)' in čl. 26 is read as 'c)'; the bullets of čl. 54a are written '- '. "
            "15/23 leaves out the titles 'Vlada Županije', '3. Općinski načelnik' and '4. Općinski sudovi' of 1/96, so `section` is '1. OPĆE ODREDBE' for all of "
            "division V. In 1/96 the heading of čl. 59 is misprinted 'Članak 29.'.",
            "**Constitutional Court of FBiH.** Every provision the Court found contrary to the FBiH Constitution has since been replaced or deleted, except the "
            "name of the canton; nothing is emptied here. U-12/97 of 20. 2. 1998 (Službene novine Federacije BiH 24/98; also 5/98 of the canton's gazette, as the "
            "translation of the Office of the High Representative says): čl. 8, 9, 10 and 30 not in conformity, čl. 11 in conformity; čl. 8 and 9 were replaced in 2000 "
            "(III), čl. 10 replaced and čl. 30 deleted in 2021 (XXXIII, XXII). U-25/98 of 10. 11. 1998 (5/99; Narodne novine Županije Posavske 1/99): čl. 78, and the "
            "names 'županija' and 'župan' throughout; čl. 78 and the governor's articles were deleted in 2021 (XXXII, XXII), while the name 'županija' stands in the "
            "text and is kept as published. U-48/17 of 16. 5. 2018 (56/18): čl. 2 and čl. 10 st. 1; replaced in 2021 (XIII, XXXIII). Until then the "
            "provisions were not to be applied (čl. IV.C.12 b) of the FBiH Constitution). Operative parts: amending_acts.jsonl.",
            "Provisions that still read as in 1996 though their subject has changed: čl. 21 on elections, čl. 54 (immunity of judges, beside čl. 52 st. 3 and 74 st. 3), "
            "čl. 58 and 60 st. 1. Kept as printed: 'svake strane' (čl. 21 st. 3), 'razboj' (čl. 15 m)), 'Ustava Federacija' (čl. 16), 'proglasit' (čl. 77), "
            "'općinskog načelnika i općinskog vijeća' (čl. 68), 'stava 1.' (čl. 54c st. 2). Čl. 86 speaks of 'Amandmani', as Amendment XII wrote it.",
            "Amendment check (2026-12-26, MH-2241): the gazette's registers of 2023, 2024 and 2025 list no amendment after 15/23, and the "
            "issues of 2026 (to 15/26) cite the Constitution as '15/23 - pročišćeni tekst'."],
    },
}
