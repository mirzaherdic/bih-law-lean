"""Sources, fixes of misread words and notes of attorney_appointments.py (MH-1066)."""

ZZH = "canton-zapadnohercegovacki"
PDF = "https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/"
FED = "https://pravobranilastvofbih.gov.ba/wp-content/uploads/2025/07/"


def deleted(by: str, in_force: str, footnote: str) -> dict:
    return {"by": f"{by} (in force {in_force})", "footnote": footnote, "kind": "act"}


EXECUTIVE = deleted("Amandman XXIX, 1/03", "2003", "U Glavi IV. b. podnaslov 1. Župan te članci 30. do 37. brišu se.")

ACTS = {
    "fbih-attorney": {
        "jurisdiction": "fbih", "rank": "law",
        "slug": "zakon-o-federalnom-pravobranilastvu-federalnom-pravobraniteljstvu",
        "title": "Zakon o Federalnom pravobranilaštvu - Federalnom pravobraniteljstvu",
        "gazette": "Službene novine Federacije BiH 2/95, 12/98, 18/00, 61/06",
        "sources": [
            {"url": FED + "2-95-pravobranilastvo.pdf", "file": "sn-fbih-2-1995.pdf", "yu": True,
             "sha256": "51208b2a3b37d7de59f0898b4b1f6f38bb9871784893827243963ce164109006"},
            {"url": FED + "12-98-pravobranilastvo.pdf", "file": "sn-fbih-12-1998.pdf", "yu": True,
             "sha256": "b270789b849a4c7940603388546e1d1d26254c0c341a4e0f9384db88af730280"},
            {"url": FED + "18-00-pravobranilastvo-3.pdf", "file": "sn-fbih-18-2000.pdf",
             "sha256": "8bea7c9cdad9b951da4a727bbc1c83f69e08ad7283ec5fe9b1bbcb02b37e62af"},
            {"url": FED + "61-06-pravobranilastvo.pdf", "file": "sn-fbih-61-2006.pdf", "yu": True,
             "sha256": "b855a67820668171a01d3a04b78da6f61d2ffacd0bd5f0ed123c78d31fcbed5a"},
        ],
        "first_line": "I - OSNOVNE ODREDBE", "end": "Predsjedavajući Ustavotvornom", "base_articles": 46,
        "fixes": [
            ("FEDERALNOG\nPRAVOBRANILAŠTVA\n1.", "FEDERALNOG PRAVOBRANILAŠTVA\n1."),
            ("RAD FEDERALNOG\nPRAVOBRANILAŠTVA\n", "RAD FEDERALNOG PRAVOBRANILAŠTVA\n"),
            ("ovlaš-ćeno", "ovlašćeno"),
            ("tekstu:\nVlada)", "tekstu: Vlada)"), ("iz čl.\n8. i 9.", "iz čl. 8. i 9."), ("pra-\nvosudnim", "pravosudnim"),
            ("Broj 2 - Strana 24 SLUŽBENE NOVINE FEDERACIJE BiH Subota, 11 veljače 1995. godine Član 15.", "Član 15."),
            ("Subota, 11 veljače 1995. godine SLUŽBENE NOVINE FEDERACIJE BiH Broj 2 - Strana 25 Rješenje", "Rješenje"),
            ("savjesno.\" Član 26.", "savjesno.\"\nČlan 26."), ("od\n1. marta 1995.godine.", "od 1. marta 1995.godine."),
        ],
        "amending_fixes": [("or gan", "organ"), ("sta tus", "status")],
        "published": {"issue": "2/95", "date": "1995-02-11",
                      "source": "the running header of the gazette pages ('Broj 2 - Strana 24 SLUŽBENE NOVINE FEDERACIJE BiH Subota, 11 veljače 1995. godine')"},
        "notes": [
            "Original text: 2/95 of 11. 2. 1995 (item 9; adopted 16. 1. 1995, ukaz Broj 01-288/95 of 3. 2. 1995); applied from 1. 3. 1995 (čl. 46). Amended by 12/98 of 8. 4. 1998 (ukaz Broj 01-011-185/98; in force the day after publication), 18/00 of 23. 5. 2000 (ukaz Broj 01-284/2000; in force on the eighth day) and 61/06 of 16. 10. 2006 (pp. 6466-6467, ukaz Broj 01-02-721/06; in force the day after publication). No official consolidated text was found: the amending laws are applied here (scripts/corpus/amend.py; every inserted word is in an amending law, Bosnian text).",
            "Source of the words: the files of the gazette pages on the site of the Federal Attorney's Office (the file of 18/00 is a retyped copy). 12/98 and 61/06 are also on the Federation Government's old register pages (fbihvlada.gov.ba) and agree.",
            "Title: 12/98 čl. 1. The law is often cited by its first title, Zakon o Federalnom pravobranilaštvu; 61/06 itself cites it so.",
            "The words 12/98 čl. 2 added to čl. 1 st. 1 (the exception for the property of the Federal Ministry of Defence and the Army) went when 61/06 čl. 1 replaced the paragraph; the edit list does not carry them.",
            "Readings of 61/06: čl. 13 replaces 'zamjenik' by 'zamjenicima' in čl. 30 st. 2, where the word stands in 'njegov zamjenik' and, as 'zamjeniku', in 'zamjeniku Premijera'. Only the second gives a sentence, so the text reads 'Premijeru i zamjenicima Premijera'. Čl. 6 quotes 'druga pravna lica' where čl. 10 st. 1 prints 'druge pravna lica', and leaves the words 'ovog zakona' behind. Čl. 9 leaves 'organima, tijelima pravnim osobama' in čl. 15 st. 1. The commas in the words quoted by čl. 14 differ from the 1995 text.",
            "61/06 left 'Premijer', 'zamjenik Premijera' and 'potvrda Parlamenta' in čl. 21, 25, 30, 33 and 43: offices of the Federation Constitution before the amendments of 2002. Čl. 48 (61/06) made čl. 19 depend on the end of the Federal Ministry of Defence.",
            "Transitional provisions of the amending laws, not in the articles: 12/98 čl. 4 (the rules on the military attorney's office cease to apply). 61/06 wrote its own as čl. 47 to 49 of the law.",
            "Kept as printed: 'dužni su ... preduzeća (društva) i druge pravna lica' and 'ovog članka' in čl. 3; 'nadležnne' in čl. 28; 'ravobranioca' in čl. 31 st. 3; 'meterijalno' in čl. 41; 'ne prelezi' in čl. 15 st. 3 (Bosnian text of 61/06; the Serbian one has 'ne prelazi').",
        ],
    },
    "appointments": {
        "jurisdiction": ZZH, "rank": "law",
        "slug": "zakon-o-ministarskim-vladinim-i-drugim-imenovanjima-u-zupaniji-zapadnohercegovackoj",
        "title": "Zakon o ministarskim, vladinim i drugim imenovanjima u Županiji Zapadnohercegovačkoj",
        "gazette": "Narodne novine Županije Zapadnohercegovačke 21/12, 17/20",
        "sources": [{"url": PDF + "13022023-zakon-006.pdf", "file": "nn-zzh-21-2012-17-2020.pdf",
                     "sha256": "c221c7f2625dfd49aa743c2de54b955fc06cbce36501944640bad770f5620c5c"}],
        "first_line": "Članak 1.", "end": "Bosna i Hercegovina", "base_articles": 19, "headings": True,
        "amending_from": "O IZMJENAMA ZAKONA O MINISTARSKIM,",
        "fixes": [
            ("Predmet Zakona Ovim", "Predmet Zakona\nOvim"), ("prim jenjuje", "primjenjuje"), ("znač^", "znači"), ("jesu Ii u", "jesu li u"),
            ("gradska\nili općinska", "gradska ili općinska"), ("16/08,7/09", "16/08, 7/09"),
            ("odredbama članka\n4. ovog", "odredbama članka 4. ovog"), ("Članak S.", "Članak 5."),
            ("kvalificiraju Bilo", "kvalificiraju\nBilo"), ("standarda iz\nstavka 2.)", "standarda iz stavka 2.)"),
            ("‘ ’Narodnim", "“Narodnim"),
            ("proces imenovanja.\nFunkcioniranje", "proces imenovanja. Funkcioniranje"),
            ("odbij enice", "odbijenice"), ("koji sit ušli", "koji su ušli"), ("Smatra se daje", "Smatra se da je"), ("jpodataka", "podataka"),
            ("Zakonu 0 Ombudsmenu", "Zakonu o Ombudsmenu"), ("(‘’Službeni glasnik Bosne", "(“Službeni glasnik Bosne"),
            ("dokumente 1 spise", "dokumente i spise"), ("odgovor na prigovor u\nroku", "odgovor na prigovor u roku"),
            ("iz članka\n3. ovog Zakona i postupcima", "iz članka 3. ovog Zakona i postupcima"),
            ("Stupanje na snagu Ovaj", "Stupanje na snagu\nOvaj"),
        ],
        "published": {"issue": "21/12", "date": "2012-12-31",
                      "source": "the masthead of the gazette page ('STRANICA 502 - BROJ 21 … PONEDJELJAK 31. PROSINCA 2012.')"},
        "notes": [
            "Original text: 21/12 of 31. 12. 2012 (item 404, pp. 502-506; adopted at the Assembly's 23rd session, 28. 12. 2012, Broj: 01-02-1-XXIII-1483/12); in force on the eighth day after publication (čl. 19: 8. 1. 2013). Amended by 17/20 of 30. 6. 2020 (item 274, p. 435; Broj: 01-02-1-XVII-593/20; in force 8. 7. 2020). No official consolidated text was found: 17/20 is applied here (scripts/corpus/amend.py).",
            "Source of the words: the text layer of the Ministry of Justice and Administration's file of the gazette pages, a recognised scan. The pages were rendered and read; misread words are corrected in the recipe (fixes), each unique.",
            "Čl. 18: from its entry into force the FBiH law of the same subject (12/03, 34/03) 'prestaje se primjenjivati' in the canton. That law still names the cantons in its scope (čl. 1 st. 2) and was amended by 65/13 after this law.",
            "17/20 čl. 1 cites 'alineja b)' of item 1.5: item b) of čl. 2 st. (1). It is deleted without relettering, so a) and c) remain; the definition now leaves the civil service to čl. 4.",
            "The titles of čl. 4 and 14 stand in brackets, as 17/20 writes them.",
            "Kept as printed: 'previđeno' (čl. 3), 'stavka 2.) ovog članka' (čl. 7), 'upražnjeni poziciju', 'upražnjenog pozicije' (čl. 8), 'osnivanju utemeljenju' (čl. 9), 'u koje će iznijeti' (čl. 11), 'Završene odredbe' (čl. 17), 'Ombdusmenu' and 'Omdusnema' (čl. 15 st. (2), 17/20).",
        ],
    },
    "constitution": {
        "jurisdiction": ZZH, "rank": "constitution", "web": True,
        "slug": "ustav-zupanije-zapadnohercegovacke",
        "title": "Ustav Županije Zapadnohercegovačke",
        "gazette": ("Narodne novine Županije Zapadnohercegovačke 1/96, 2/99, 14/00, 17/00, 1/03, 10/04, 17/11; "
                    "Službene novine Federacije BiH 56/18 (presuda Ustavnog suda FBiH U-48/17)"),
        "sources": [{"url": "https://www.mpiuzzh.gov.ba/detaljno.aspx?id=11624", "file": "ustav.html", "sha256": "9076d26e76af7303577ea48b089ed0e3464540941914f169336628a25473e202",
                     "from": "1. USPOSTAVA ŽUPANIJE", "to": "Ante Miše"}],
        "more_urls": ["https://www.skupstina-zzh.ba/Default.aspx?id=6"],
        "first_line": "1. USPOSTAVA ŽUPANIJE", "end": "Bosna i Hercegovina", "base_articles": 86,
        "amending_from": "Amandman I.",
        "fixes": [
            ("Članak14.", "Članak 14."), ("\n. Skupština dvotrećinskom", "\nSkupština dvotrećinskom"), ("s ombudsmanima .", "s ombudsmanima."),
            ("tekstu:Županija)", "tekstu: Županija)"), ("( u daljnjem tekstu: Županija)", "(u daljnjem tekstu: Županija)"),
            ("( u daljnjem tekstu: Skupština)", "(u daljnjem tekstu: Skupština)"),
        ],
        "amending_fixes": [],
        "repealed": {
            "čl. 8": deleted("Amandman XVI, 14/00", "2000", "Članci 8. i 9. brišu se."),
            "čl. 9": deleted("Amandman XVI, 14/00", "2000", "Članci 8. i 9. brišu se."),
            **{f"čl. {n}": EXECUTIVE for n in range(30, 37)},
            "čl. 37": deleted("Amandman II, 2/99", "1999", "Članak 37. briše se."),
            "čl. 52": deleted("Amandman XXXIII, 1/03", "2003", "Članak 52. briše se."),
            "čl. 60": deleted("Amandman XXI, 17/00", "2000", "Članak 60. briše se."),
            "čl. 75": deleted("Amandman XXXVIII, 1/03", "2003", "Članak 75. briše se."),
        },
        "published": {"issue": "1/96", "date": "1996-03-26",
                      "source": "the Constitution's own date (adopted and in force 26. 3. 1996, čl. 86; Broj:01-I-8/96); the page of the gazette was not seen"},
        "notes": [
            "Original text: 1/96 (adopted 26. 3. 1996, Broj:01-I-8/96; in force on adoption, čl. 78 and 86). Amendments I-XIV: 2/99 (15. 3. 1999); XV-XVI: 14/00 (29. 9. 2000); XVII-XXIII: 17/00 (9. 11. 2000); XXIV-XL: 1/03 (14. 1. 2003); XLI-XLVI: 10/04 (23. 7. 2004); XLVII-LII: 17/11 (21. 12. 2011, in force on publication). The issue numbers are those the canton's laws cite ('1/96, 2/99, 14/00, 17/00, 1/03, 10/04 i 17/11'); the dates are those of the signatures.",
            "Source of the words: the page of the canton's Ministry of Justice and Administration, which prints the text of 1996 and after it the 52 amendments. The Assembly's page has the same words under the heading 'Neslužbeni tekst'. Neither is a consolidated text: the amendments are applied here (scripts/corpus/amend.py; every inserted word is in an amendment), and no gazette page was seen. The English text of the Office of the High Representative (to 10/04) was used to compare the result.",
            "Readings of the amendments: Amendment XXXIV ('U članku 61. ... mijenja se i glasi') replaces the whole of čl. 61, so the paragraph on the city council (Amendment XI) goes. Amendment XXXV names 'stavak 3.' of čl. 67 for the words 'dvije godine', which stand in paragraph 4. Amendment XLII cites Amendment XIII for čl. 63, which is Amendment XI's. Amendment XXXVI deletes item g) of čl. 69 and XLV deletes it again and reletters h) and i). Amendment XXVI deletes b) and c) of čl. 26 without relettering; the new m) of XVIII moves the old one to n). Amendment LII leaves the comma before the deleted words of čl. 43 st. 2.",
            "Constitutional Court of FBiH, Presuda U-48/17 of 16 May 2018 (Službene novine Federacije BiH 56/18, "
            "18 July 2018; MH-1152): čl. 10 st. 1 ('Službeni jezici Županije su hrvatski i bošnjački jezik. "
            "Službeno pismo je latinica.') is not in conformity with the FBiH Constitution; until the canton "
            "amends it, Amendment XXIX st. 1 of that Constitution (čl. I.6: Bosnian, Croatian and Serbian; Latin "
            "and Cyrillic) applies directly. The Assembly did not amend it: the Court's ruling of 19 November "
            "2019 on the judgment's execution says the provisions 'ne primjenjuju od 18.07.2018. godine', and no "
            "amendment after LII is known. By čl. IV.C.12 b) of the FBiH Constitution the paragraph is not "
            "applied: it reads '(ne primjenjuje se)' here (amend.py, not_applied) and st. 2 keeps its number. "
            "Operative part and ruling: the Court's page in the Internet Archive's copy, read 2026-12-24 "
            "(ustavnisudfbih.ba, pid=545), in amending_acts.jsonl. Before that, U-7/98 of 7 July 1998 (pid=172, "
            "178) found čl. 8, 9, 10 and 30 of 1/96, and the name 'županija' in most articles, not in conformity, "
            "and čl. 11 in conformity; čl. 8, 9 and 30 were deleted (2000, 2003), while the name 'županija' "
            "stands in the text and is kept as published.",
            "Constitutional Court of FBiH, ruling U-27/11 of 2. 2. 2012 (Narodne novine ŽZH 6/12 of 23. 3. 2012, read "
            "2026-12-26, MH-1822): the request against čl. 22 and čl. 26 i) of 1/96 was rejected because they were no "
            "longer in force (Amendments XLIX and L, 17/11). It repeats that the name 'županija' in cantonal "
            "constitutions, this one among them, is not in conformity with the FBiH Constitution.",
            "Čl. 29a (Amendment XXVIII) stands after čl. 29, so in the chapter on the legislature, though it is about the Government. Articles deleted without renumbering (8, 9, 30-37, 52, 60, 75) are empty entries under 'repealed'. The first chapter is numbered '1.' and not 'I.'.",
            "Kept as printed: 'bili kojoj' in čl. 21 st. 2; 'zamjenik predsjednika' in čl. 63 st. 1 b); 'obavljanje drugi poslova' in čl. 69; 'Županije zapadnohercegovačke' in the amendments; the colon at the end of čl. 58 st. 3 and čl. 58a st. 3; 'žalbe', 'stavka 3. ovog članka' and other references as they stand.",
        ],
    },
    "incompatible": {
        "jurisdiction": ZZH, "rank": "bylaw",
        "slug": "pravilnik-o-sluzbama-odnosno-poslovima-koji-nisu-spojivi-sa-sluzbom-pravobranitelja-i-zamjenika-pravobranitelja",
        "title": "Pravilnik o službama odnosno poslovima koji nisu spojivi sa službom pravobranitelja i zamjenika pravobranitelja",
        "gazette": "Narodne novine Županije Zapadnohercegovačke 18/12",
        "sources": [{"url": PDF + "14022023-pravilnik013_18_12.pdf", "file": "nn-zzh-18-2012.pdf",
                     "sha256": "70ad2129c6e74b5f957d52ec6bd7fae0895e2ede2f105b6a54c96af711742500"}],
        "first_line": "Članak 1.", "end": "Bosna i Hercegovina", "base_articles": 8, "fixes": [],
        "published": {"issue": "18/12", "date": "2012-11-22",
                      "source": "the masthead of the gazette page ('STRANICA 432 - BROJ 18 … ČETVRTAK 22. STUDENOGA 2012.')"},
        "notes": [
            "Published in 18/12 of 22. 11. 2012 (item 370, p. 432; Broj: 03-1-II-390/12), made by the minister of justice and administration under čl. 36 st. 6 of the Zakon o pravobraniteljstvu (13/07); in force on the eighth day after publication (čl. 8: 30. 11. 2012). No amendment was found on the Ministry's list of rulebooks.",
            "Source of the words: the text layer of the Ministry's file of the gazette page, a recognised scan; the page was rendered and read whole and the text layer agrees.",
            "Čl. 2 to 7 name the cantonal and municipal attorneys and their deputies only; the law speaks of city attorneys too since 21/17.",
        ],
    },
    "legal-aid": {
        "jurisdiction": ZZH, "rank": "bylaw",
        "slug": "pravilnik-o-nacinu-i-uvjetima-pruzanja-pravne-pomoci",
        "title": "Pravilnik o načinu i uvjetima pružanja pravne pomoći",
        "gazette": "Narodne novine Županije Zapadnohercegovačke 14/08, 1/25",
        "sources": [{"url": PDF + "pravilnik-prav-pomoc14-08-1-25.pdf", "file": "nn-zzh-14-2008-1-2025.pdf",
                     "sha256": "2b2a81be1a260823310cc20d7a7f5a55c54af2f44d0eed701df2d980a85bac52"}],
        "first_line": "Županijski Zavod za pravnu pomoć (u daljnjem tekstu:", "end": "Bosna i Hercegovina", "base_articles": 9,
        "amending_from": "O IZMJENAMA I DOPUNI PRAVILNIKA",
        "missing": {"čl. 3": "čl. 2"},
        "fixes": [
            ("\nŽupanijski Zavod za pravnu pomoć (u daljnjem tekstu:\nZavod)", "\nČlanak 1.\nŽupanijski Zavod za pravnu pomoć (u daljnjem tekstu: Zavod)"),
            ("ostalih troškove\nzastupanja", "ostalih troškove zastupanja"),
            ("pružati\nusluge", "pružati usluge"),
        ],
        "amending_fixes": [("branitelj a,", "branitelja,")],
        "published": {"issue": "14/08", "date": "2008-09-26",
                      "source": "the masthead of the gazette page ('STRANICA 526 - BROJ 14 … PETAK, 26. RUJNA 2008.')"},
        "notes": [
            "Original text: 14/08 of 26. 9. 2008 (item 530, pp. 526-527; Broj: 03-1-II-361/08), made by the minister of justice and administration under čl. 8 st. 3 of the Zakon o Županijskom zavodu za pravnu pomoć (5/08); in force on the eighth day after publication (čl. 10: 4. 10. 2008). Amended by 1/25 of 15. 1. 2025 (item 31, pp. 20-21; Broj: 03-01-02-1101-2/24; in force 23. 1. 2025), which čl. 3 of the law's amendment 26/24 had asked for. No official consolidated text was found: 1/25 is applied here (scripts/corpus/amend.py).",
            "Source of the words: the text layer of the Ministry's file of the gazette pages, a recognised scan; the pages of the rulebook were rendered and read.",
            "The rulebook of 2008 has no čl. 3: the numbers go from 2 to 4, and the second paragraph of čl. 2 speaks of 'Osobe iz prethodnog članka'. Kept as printed; the lost heading probably stood there.",
            "1/25 čl. 2 changes 'općinske' in čl. 6 st. (1) to 'gradske odnosno općinske'.",
            "Kept as printed: 'ostalih troškove' in čl. 2; 'odgovora pod' and 'za prethodno postupak' in čl. 7; 'mu je pravna pomoć' in čl. 8.",
        ],
    },
}
