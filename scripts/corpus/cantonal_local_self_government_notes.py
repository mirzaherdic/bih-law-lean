"""Data of the six acts of cantonal_local_self_government.py (MH-1360, MH-1379, MH-1685): sources, notes, and the corrections of the text layers."""
import zp_education as zp

FRAMEWORK = (
    "Framework law: the FBiH Zakon o principima lokalne samouprave u Federaciji BiH 49/06 "
    "(corpus/fbih/zakon-o-principima-lokalne-samouprave-u-federaciji-bosne-i-hercegovine), whose čl. 58 st. 2 told the cantons "
    "to bring their laws into line within six months and whose st. 4 ended the provisions of cantonal laws on local "
    "self-government contrary to it")

ZDK_SITE = "https://zdk.ba/component/advlisting/?view=download&format=raw&fileId="

HBZ_COURT = "https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/"

ACTS = {
    "usk": {
        "slug": "zakon-o-lokalnoj-samoupravi-unsko-sanskog-kantona",
        "jurisdiction": "canton-unsko-sanski",
        "title": "Zakon o lokalnoj samoupravi Unsko-sanskog kantona",
        "gazette": "Službeni glasnik Unsko-sanskog kantona 8/11",
        "url": "https://www.sluzbeniglasnikusk.com/files/sl_glasnik_2011/sl_gl_br_8.pdf",
        "source_urls": ["https://www.sluzbeniglasnikusk.com/files/sl_glasnik_2011/sl_gl_br_8.pdf"],
        "file": "sl_gl_br_8.pdf",
        "sha256": "86334f5198ff25e08329a4014beeb30c3075b2356f7cff70d1d8cba2ae1f2fc7",
        "base_articles": 101,
        "published": {"issue": "8/11", "date": "2011-05-20", "source": "the issue's masthead ('Godina XV - Broj 8', '20. maja 2011.')"},
        "usk": {
            "title": "Zakon o lokalnoj samoupravi Unsko-sanskog kantona",
            "issue": {"number": "8/11"},
            "number": "174.",
            "start": "o lokalnoj samoupravi Unsko-sanskog kantona",
            "end": "Broj 01-02-1-89/11",
            "drop": ["Godina XV - Broj 8", "20. maja 2011.", "BIHAĆ", "Izdanje na bosanskom jeziku"],
        },
        "notes": [
            "As published: Službeni glasnik USK 8/11 of 20. 5. 2011, item 174, from p. 317; adopted by the Assembly at its 7th "
            "session on 29. 4. 2011, Broj 01-02-1-89/11; in force on the eighth day after publication (čl. 101), 28. 5. 2011. Čl. 100 "
            "ended the Zakon o lokalnoj samoupravi 5/97, 1/98, 2/00 and 13/04 (not ingested). " + FRAMEWORK + ".",
            "Source: the whole issue in the gazette archive www.sluzbeniglasnikusk.com (download link 'do.php?form=download&id=122', "
            "redirecting to files/sl_glasnik_2011/sl_gl_br_8.pdf), text layer.",
            "Amendment check (2026-12-24, MH-1360): the text of the issues in the archive that MH-150 could read (697 files, 1997 to "
            "28/26) was searched for the law: no amending law, correction, consolidated text or repeal was found after 8/11, and later "
            "acts cite it as '8/11' alone (to 28/23). The Assembly's work programmes of 2013 to 2022 plan an amendment 'po donošenju "
            "federalnog zakona', which was not found published. Not searched: about 60 files of the archive without a text layer (most of them ids 311 to 374).",
            "Read as the page means it: the first paragraphs of čl. 8, 12, 20, 55, 61, 65, 67, 75, 79 and 80 are printed '(l)' (a letter l) and are "
            "given as '(1)'; item l) of čl. 12 st. (3) and of čl. 21 st. (1) is printed '1)' and is given as 'l)'. Items č), ć), dž), đ), "
            "lj), nj) and š), which the layout step runs into the item before, stand on lines of their own, as on the page.",
            "Kept as published: 'loklane samouprave' (čl. 12 st. (3)), 'obrazovana' for 'obrazovanja' (čl. 12 st. (3) tač. j)), 'vjeća' "
            "(čl. 23), 'odlukom vijeće' (čl. 39 st. (1)), 'fmansijske' (čl. 62 st. (1)), 'objavljivljuju' (čl. 74 st. (4)), 'smouprave' (title of čl. 92), "
            "'smjerice' (title of čl. 93), 'SUDJELOVANJe' and 'ZAŠTiTA' (titles of parts VII and XII). Čl. 80 st. (2) has a second, unnumbered "
            "sentence on a line of its own.",
            "The masthead lines the PDF draws inside the text of the first page were dropped, as were the running headers. The enacting clause and the signature are left out.",
        ],
    },
    "zp": {
        "slug": "zakon-o-lokalnoj-samoupravi-zupanije-posavske",
        "jurisdiction": zp.JURISDICTION,
        "title": "Zakon o lokalnoj samoupravi Županije Posavske",
        "gazette": f"{zp.GAZETTE_NAME} 15/19",
        "source_urls": [zp.SHARE, zp.SITE],
        "share_path": ["2010-2019", "2019", "Narodne novine ŽP broj 15_.pdf"],
        "file": "nn-zp-2019-15.pdf",
        "sha256": "3d80747173d16604bd4da4d30f8167c5297eeb78a38212f8360ec34c5d2e81f3",
        "pages": 10,
        "first": "POGLAVLJE I. - TEMELJNE ODREDBE",
        "last": "Bosna i Hercegovina",
        "titles": True,
        "base_articles": 65,
        "published": {"issue": "15/19", "date": "2019-12-23",
                      "source": "the issue's masthead ('Godina 24 Broj 15 Orašje, 23. prosinac 2019. godine')"},
        "fixes": [],
        "notes": [
            "As published: Narodne novine Županije Posavske 15/19 of 23. 12. 2019, from p. 847; adopted by the Assembly on 23. 12. 2019, Broj "
            "01-02-112/19; in force on the eighth day after publication (čl. 65), 31. 12. 2019. Čl. 64 ended the Zakon o lokalnoj samoupravi "
            "Županije Posavske 7/00 (not ingested). " + FRAMEWORK + ".",
            "Source: the whole issue from the Government's Proton Drive share (folder 2010-2019/2019, 'Narodne novine ŽP broj 15_.pdf', SHA-256 "
            "3d80747173d1…), read as in zp_education.py: letters the issue's fonts draw wrong ('ĉ', 'ţ', 'Ċ') are mapped back to 'č', 'ž', 'đ'.",
            "Amendment check (2026-12-24, MH-1360): the text of the issues in the share to 15/26 was searched for the law: no amending law, "
            "correction, consolidated text or repeal after 15/19; an act of 2024 still cites it as '15/19'. Not checked: issues after 15/26.",
            "Kept as published: 'samostalno upravljaju' with a singular subject (čl. 5 st. (2)), '30. 000' and '10. 000' (čl. 7 st. (2)), 'predhodnog' (čl. 11 "
            "st. (2)), 'smatra neustavna' (title of čl. 27), 'po jedincu lokalne samouprave' (čl. 28 st. (1)), 'stvaranju uvjete' (čl. 34 tač. e)), 'Članaka 35.', 'drugih pitanja iz tijela "
            "jedinica' (čl. 51), 'smjernice koje dobiju' (čl. 60 st. (1)), '( Mjesna samouprava)'. The enacting clause and the signature are left out.",
        ],
    },
    "zzh": {
        "slug": "zakon-o-lokalnoj-samoupravi-zupanije-zapadnohercegovacke",
        "jurisdiction": "canton-zapadnohercegovacki",
        "title": "Zakon o lokalnoj samoupravi Županije Zapadnohercegovačke",
        "gazette": "Narodne novine Županije Zapadnohercegovačke 3/09, 18/11, 11/17",
        "url": "https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon-011.pdf",
        "source_urls": ["https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon-011.pdf"],
        "file": "13022023-zakon-011.pdf",
        "sha256": "e7e182db54fb5b6d841029ccf73c7b24d734f74343be04ccedb708107501235d",
        "first": "I. TEMELJNE ODREDBE",
        "last": "Bosna i Hercegovina",
        "titles": False,
        "base_articles": 74,
        "published": {"issue": "3/09", "date": "2009-03-03",
                      "source": "the masthead of the gazette page ('STRANICA 70 - BROJ 3 … UTORAK, 3. OŽUJKA 2009.')"},
        "fixes": [
            ("sam ouprav", "samouprav", 10), ("podrazum ijeva", "podrazumijeva"), ("tijelajedinice", "tijela jedinice", 2),
            ("Tijelajedinice", "Tijela jedinice", 2), ("' Članak", "Članak", 2),
            ("koja je. na", "koja je, na"), ("(I) Jedinica", "(1) Jedinica"), ("\n0 utvrđivanje", "\nf) utvrđivanje"),
            ("obrazovanja.\nunaprjeđenje", "obrazovanja, unaprjeđenje"), ("osnivanje,'upravljanje", "osnivanje, upravljanje"),
            ("\n1) ocjenjivanje", "\nl) ocjenjivanje"), ("\nIj) ", "\nlj) ", 2), ("mira. sigurnosti", "mira, sigurnosti"),
            ("zajm a", "zajma"), ("poduzim anje m jera", "poduzimanje mjera"), ("TV slanica", "TV stanica"),
            ("jedinicam a", "jedinicama"), ("\nI) donosi", "\nl) donosi"), ("M eđusobni", "Međusobni"),
            ("M inistarstva", "Ministarstva"), ("zajedno naseljeno", "za jedno naseljeno"), ("utem eljuje", "utemeljuje"),
            ("m jesne", "mjesne", 3), ("računao vrsti", "računa o vrsti"), ("V ijeće", "Vijeće"),
            ("samodoprinosa:", "samodoprinosa;"), ("prodaje imovine.\n", "prodaje imovine,\n"),
            ("zakonskim propisima.\n", "zakonskim propisima,\n"), ("( 1)", "(1)"), ("statutom.\nOdluka", "statutom. Odluka"),
            ("ti jela", "tijela"), ("aktivnostim a", "aktivnostima"), ("N adzor nad prim jenom", "Nadzor nad primjenom"),
            ("šest\n(6)", "šest (6)"), ("(■‘", "(“"), ("broj:\n2/99", "broj: 2/99"),
        ],
        "notes": [
            "Not an official consolidated text (none was found): the law of Narodne novine ŽZH 3/09 (3. 3. 2009, item 56, pp. 70-78; adopted at the "
            "continuation of the 22nd session on 27. 2. 2009, Broj 01-XXII-117/09; in force on the eighth day after publication, čl. 74, 11. 3. 2009) with "
            "the amending laws 18/11 (29. 12. 2011, item 368, p. 430; Broj 01-02-1-XI-1084/11; in force 6. 1. 2012) and 11/17 (10. 8. 2017, item 279, pp. "
            "374-375; Broj 01-02-1-XXVI-855/17; in force 18. 8. 2017) applied by scripts/corpus/amend.py from scripts/corpus/amendments/canton-zapadnohercegovacki-"
            "zakon-o-lokalnoj-samoupravi-zupanije-zapadnohercegovacke.json; every word inserted is in an amending law. Čl. 73 ended the law 2/99, 9/00, 5/03 and 10/04 (not ingested). "
            + FRAMEWORK + ".",
            "Source: the Ministry of Justice and Administration's file of the gazette pages (13022023-zakon-011.pdf in its list of laws), a scan with a "
            "recognised text layer. All its pages of the three laws were rendered and read against the text layer; the misread words are corrected in "
            "scripts/corpus/cantonal_local_self_government_notes.py (fixes).",
            "Amendment check (2026-12-24, MH-1360): the Ministry's list gives the law with 3/09, 18/11 and 11/17 and no other issue. The gazette's issues after 11/17 were not searched for it.",
            "Applying the amendments: 18/11 čl. 2 deletes čl. 26 st. (3), the financing until a new budget is adopted, and čl. 3 adds čl. 26a on the same matter, with seven unnumbered paragraphs, whose "
            "'stavka 1. ovog članka' is the first. 11/17 čl. 1 changes 'jedinica' to 'jedinice' and 'može' to 'mogu' in čl. 15: read as the subject and its "
            "verb, not the genitive plural 'jedinica' at the end. 11/17 čl. 2 adds a st. (2) to čl. 16 'iza stavka (1)'; the first paragraph carries no number. 11/17 čl. 4 adds its words after 'samouprave' in čl. 19 st. (2) tač. b), before the semicolon.",
            "Kept as published: 'samostalno upravljaju' with a singular subject (čl. 5 st. (2)), 'po jedincu lokalne samouprave' (čl. 29 st. (1)), 'stvaranju uvjete' (čl. 36 tač. e)), 'Članaka 37.' "
            "and 'Članaka 38.', 'u skupni' (čl. 39 st. (3)), no full stop at the end of čl. 41 and 56, 'drugih pitanja iz tijela jedinica' (čl. 58), 'do 31. 12 tekuće godine' and "
            "'prohodi i primici' (čl. 26a). The enacting clauses and the signatures are left out.",
        ],
    },
    "ks": {
        "slug": "zakon-o-lokalnoj-samoupravi",
        "jurisdiction": "canton-sarajevo",
        "title": "Zakon o lokalnoj samoupravi",
        "gazette": "Službene novine Kantona Sarajevo 22/00 – prečišćeni tekst (19/97, 14/00)",
        "url": "https://www.centar.ba/upload/modules/documents/2023/b657e1d509a6da8e5172cf95d010e7e4.pdf",
        "source_urls": ["https://www.centar.ba/upload/modules/documents/2023/b657e1d509a6da8e5172cf95d010e7e4.pdf"],
        "file": "centar-zakon-o-lokalnoj-samoupravi.pdf",
        "sha256": "351ffa1cb58192315f03e659249ac32f5253786a6ad33dbe6824bbbac2cb9c7a",
        "first": "I - OSNOVNE ODREDBE",
        "last": "Broj 01-05-315/00",
        "titles": False,
        "base_articles": 57,
        "paragraphs_by_position": True,
        "consolidation": {
            "status": "official",
            "by": "Assembly of Kanton Sarajevo (its Legislative Commission, Zakonodavno-pravna komisija)",
            "by_bs": "Zakonodavno-pravna komisija Skupštine Kantona Sarajevo",
            "label": "(Prečišćeni tekst)",
            "evidence": "Zakonodavno-pravna komisija Skupštine Kantona Sarajevo, na sjednici od 24. oktobra 2000. godine, utvrdila je prečišćeni tekst Zakona o lokalnoj samoupravi",
        },
        "published": {"issue": "19/97", "date": "1997-10-21",
                      "source": "the act list of the issue on sluzbenilist.ba (scripts/corpus/gazette_toc.py --gazette ks)"},
        "fixes": [
            ("(u daljem tekstu:\nGrad)", "(u daljem tekstu: Grad)"), ("Fede- raciji", "Federaciji"), ("refe-rendumom", "referendumom"),
            ("pita- njima", "pitanjima"), ("ombudsme- nima", "ombudsmenima"), ("općina, prihodi od prodaje", "općina,\nprihodi od prodaje"),
        ],
        "notes": [
            "Official consolidated text '(Prečišćeni tekst)', Broj 01-05-315/00: 'Zakonodavno-pravna komisija Skupštine Kantona Sarajevo, na sjednici od 24. oktobra 2000. godine, utvrdila je prečišćeni "
            "tekst Zakona o lokalnoj samoupravi' under čl. 12 of the amending law 14/00. It covers the law 19/97 (21. 10. 1997) and the amending law 14/00 (10. 7. 2000), which it names. Published in Službene "
            "novine KS 22/00 (24. 10. 2000 in the act list): the number is the one the canton's bills of 2013 and 2017 and the FBiH association of municipalities' analysis of 12. 10. 2022 cite; the copy read does not print it.",
            "Source: the copy posted by Općina Centar Sarajevo (centar.ba, documents of 2023; 12 pages, text layer), not the gazette page. Its fonts draw 'č', 'Č' and 'đ' as 'ĉ', 'Ĉ' and 'Ċ', mapped back here; four words carrying a line-end hyphen "
            "of the gazette ('Fede- raciji', 'refe-rendumom', 'pita- njima', 'ombudsme- nima' in the act) are joined.",
            FRAMEWORK + ". The law of 1997 was not brought into line: the Constitutional Court of the FBiH found in U-14/09 and U-21/09 that the canton had not adopted a law in line with 49/06, "
            "and the bills of 2013 and 2017 that would have replaced it were not adopted. So a provision contrary to 49/06 ended with that law's entry into force (čl. 58 st. 4), "
            "although the text here still prints it.",
            "Amendment check (2026-12-24, MH-1360): the act lists of Službene novine KS 1997 to 2026 (sluzbenilist.ba, free) name 19/97, an authentic interpretation of čl. 27 st. 2 in 22/97 (12. 12. 1997; not read) and "
            "14/00, and no later amendment, repeal or new law. The list for 22/00 names only a correction and not this text. Issues whose list is empty and could not be checked: among others 6/00, 25/01, 9/03, 21/03, 12/05, 15/06, 14/13, 26/14 to 53/14, 8/19, 3/21.",
            "Norms ended by 49/06 (read in MH-1378; the extraction covers the whole printed text, and the norms concerned say so in their conditions). Read as contrary and ended on 7."
            " 9. 2006 by its čl. 58 st. 4: the threshold of ten percent of voters for a citizens' initiative (čl. 16 st. 2; 49/06 čl. 45 st. 3: at most 5%) and the two-thirds majority"
            " for the budget (čl. 25 st. 2; 49/06 čl. 18 st. 1: a majority of all councillors). Possibly contrary, not settled: čl. 29 items 12 and 14, čl. 31 st. 3 and čl. 43 st. 4. "
            "No `validity` is recorded: its provision groups take the act's end and cannot end single provisions, and the consolidated text does not print when 19/97 entered into "
            "force.",
            "Kept as printed in the copy: 'odluživanja' (čl. 13), 'nadzoronog' (čl. 50), 'izgubljenje zarade' (čl. 27), two parts numbered X (čl. 54 and čl. 55 to 57) and none numbered IX. "
            "Čl. 42 st. 3 lists the revenues on lines without labels. Paragraphs are not numbered and are cited by position. The preamble and the signature are left out.",
        ],
    },
    "zdk": {
        "slug": "zakon-o-lokalnoj-samoupravi",
        "jurisdiction": "canton-zenicko-dobojski",
        "title": "Zakon o lokalnoj samoupravi",
        "gazette": "Službene novine Zeničko-dobojskog kantona 13/98, 8/00, 2/05",
        "source_urls": [ZDK_SITE + n for n in ("6885", "6927", "7028")],
        "base": "13/98",
        "issues": {
            "13/98": {"url": ZDK_SITE + "6885", "file": "slzdk-13-1998-bs-hr.pdf",
                      "sha256": "1a12ca8521d168d896e0a1aedb39ccf33213f11e47047b622d015c76725567a5"},
            "8/00": {"url": ZDK_SITE + "6927", "file": "slzdk-08-2000-bs-hr.pdf",
                     "sha256": "af1b05cdcc92a112448b2a89f497b6ca098cc2e7fbeaa2d5720f839acbebf483"},
            "2/05": {"url": ZDK_SITE + "7028", "file": "slzdk-02-2005-bs.pdf",
                     "sha256": "e66e7d4d2eb102fb3ac2106ff94cabe59d7d86a7c1f279a58bc971ad87b15081"},
        },
        "first": "I - OSNOVNE ODREDBE",
        "last": "Broj: 01-207/98",
        "titles": False,
        "base_articles": 59,
        "paragraphs_by_position": True,
        "published": {"issue": "13/98", "date": "1998-08-28", "source": "the issue's masthead ('Godina III - Broj 13 ZENICA, Petak, 28. 08. 1998.g')"},
        "repealed": {
            "čl. 21": {"by": "2/05 čl. 2", "footnote": "Član 21. se briše."},
            "čl. 52": {"by": "8/00 čl. 3", "footnote": "Članovi 52. i 53. brišu se."},
            "čl. 53": {"by": "8/00 čl. 3", "footnote": "Članovi 52. i 53. brišu se."},
        },
        "fixes": [],
        "notes": [
            "Original text: Službene novine ZDK 13/98 (28. 8. 1998, item 257, pp. 415-420; adopted by the Assembly at its 22nd session on 5. 8. 1998, Broj: 01-207/98); in force on the eighth day after publication "
            "(čl. 59). No official consolidated text was found: the amending laws 8/00 (15. 5. 2000, item 63, p. 343; 19. 4. 2000, Broj 01-43/2000) and 2/05 (18. 3. 2005, item 30, p. 38; 28. 1. 2005, Broj: 01-02-1991/05), each in "
            "force on the eighth day after publication, are applied here. " + FRAMEWORK + ". No law bringing this one into line was found, so a provision contrary to 49/06 ended with that law's entry into force, although the text here still prints it.",
            "Source: the whole issues in the gazette archive on the Government's site (https://zdk.ba/preuzimanja/sluzbene-novine): 13/98 fileId=6885, 8/00 fileId=6927, 2/05 fileId=7028. Scans with one JBIG2 image per page and "
            "no text layer, rendered by scripts/corpus/jbig2.py and transcribed by hand (scripts/corpus/transcribed/canton-zenicko-dobojski-zakon-o-lokalnoj-samoupravi-13-98.txt, -8-00.txt, -2-05.txt): the Bosnian text, compared with the "
            "Croatian text of the same issues (2/05: the Croatian edition, fileId=7029), which has the same articles, paragraphs and items. The bar of 'đ' is lost at the scan's resolution and is restored; words divided at a line end are joined, "
            "also 'stano-vnika', divided inside a line (čl. 13). Pen or dirt marks cover a few letters of čl. 5 st. 1 ('čiji', 'općine') and čl. 39 tač. 3 ('prihoda', 'skladu', 'zajednice', 'općine'), read with the Croatian text.",
            "The act numbers no paragraph and cites them by position ('stava 2. ovog člana'). The last sentence of čl. 42 is printed at the indent of the list above it in the Bosnian text and as a paragraph of its own in the Croatian one: read as st. 3.",
            "Applying 8/00: čl. 1 (new čl. 10a), čl. 2 (čl. 51 st. 2 and 3 replaced, st. 4 deleted), čl. 3 (čl. 52 and 53, the dissolution of the municipal council and the commissioner, deleted; no renumbering: empty entries under 'repealed'). Applying 2/05: "
            "čl. 1 (čl. 9 new st. 3), čl. 2 (čl. 21, election of the mayor by the council, deleted; empty entry under 'repealed'), čl. 3 (čl. 22 tač. 4: 'načelnika' deleted, with the comma after it; new tač. 14, the former 14 is 15), čl. 4 (čl. 23 st. 2 "
            "tač. 5: 'za prekršaje'; new tač. 9, the former 9 is 10), čl. 5 (čl. 26 replaced), čl. 6 (čl. 51 st. 1: it names 'predsjednika Kantona i predsjednika Vlade Kantona' and 'premijer Kantona', put in the dative, 'premijeru Kantona'; st. 2 and 3: "
            "'premijer'). Where the quoted new text ends before the closing quotation mark without a full stop, none is added (čl. 9 st. 3, 10a, 26, 51 st. 3).",
            "Amendment check (2026-12-24): the gazette's chronological registers of 1999 to 2005 (scans, rendered; the lists of the Assembly's laws read, MH-1379) hold 8/00 and 2/05 and nothing else on this law; the text of the issues of 2006 to 2026 was "
            "searched in MH-1360: no amendment, repeal or new law, and 4/16 still cites 'kantonalni Zakon iz 1998'. Not checked: the register of 1998 after 13/98 (the file is cut short), the issues of 2006 (scans, and no register for that year). "
            "The FBiH association of municipalities' analysis of 12. 10. 2022 names the law with 13/98.",
            "Kept as printed: 'samopravnog' (čl. 8), 'druga akta' (čl. 1), the comma ending čl. 9 tač. 3, 'ombdusmenima' (čl. 23 tač. 6), 'utvrđenim' and 'cijeni' as they stand, 'odlučuje' with 'građana' (čl. 55 tač. 1), 'Podnosi' with a capital in čl. 22 "
            "tač. 14. A space is added in 'SR BiH\",broj' (čl. 58). Left inconsistent by the amendments: čl. 23 st. 1 (the mayor answers to the council) beside the deleted čl. 21. The enacting clause and the signature are left out.",
        ],
    },
    "hbz": {
        "slug": "zakon-o-lokalnoj-samoupravi",
        "jurisdiction": "canton-10",
        "title": "Zakon o lokalnoj samoupravi",
        "gazette": "Narodne novine Hercegbosanske županije 4/98, 13/00, 10/05",
        "source_urls": ["https://vstv.pravosudje.ba/vstvfo/H/10/article/162224"] + [HBZ_COURT + n for n in ("160771", "160770", "160769")]
        + ["https://www.vladahbz.com/sadrzaj/slike/objave/2023/07/Zakon-o-lokalnoj-samoupravi.pdf"],
        "base": "4/98",
        "issues": {
            "4/98": {"url": HBZ_COURT + "160771", "file": "nn-hbz-4-98-str-89-95.pdf",
                     "sha256": "d425be90148a0ff469db80ececed262a36b766ae425db2be64bc93393aff4596"},
            "13/00": {"url": HBZ_COURT + "160770", "file": "nn-hbz-13-00-str-242-243.pdf",
                      "sha256": "b20c3050cc62f77751fd74ccba840a0e1c061567af99b3683f5d7dd415844d37"},
            "10/05": {"url": HBZ_COURT + "160769", "file": "nn-hbz-10-05-str-307.pdf",
                      "sha256": "ef72e047aaefd129b8af89b62ed3613642b84b2fb0783d0a0733a400650d0028"},
        },
        "first": "I. OSNOVNE ODREDBE",
        "last": "Bosna i Hercegovina",
        "titles": False,
        "base_articles": 50,
        "paragraphs_by_position": True,
        "published": {"issue": "4/98", "date": "1998-03-27", "source": "the page headers of the issue ('27. ožujka 1998.', 'Str. 89 - Broj 4')"},
        "fixes": [],
        "notes": [
            "Original text: Narodne novine Hercegbosanske županije 4/98 (27. 3. 1998, items 49 and 50, pp. 89-95; adopted by the Assembly on 11. 3. 1998, Broj: 01-4-12/98); in force on the eighth day after publication (čl. 50), 4. 4. 1998. "
            "No official consolidated text was found, although 13/00 čl. 10 charges the Assembly's Zakonodavno-pravna komisija with one: the amending laws 13/00 (pp. 242-243; 25. 10. 2000, Broj: 01-02-91/2000; in force on the eighth day after publication, "
            "čl. 11) and 10/05 (20. 11. 2005, item 200, p. 307; 12. 10. 2005, Broj: 01-02-66.2/05; in force on publication, čl. 2) are applied here. 13/00 is dated 31. 10. 2000 in its page headers but prints the proclamation of the law signed on 2. 11. 2000, "
            "so its day of publication, and the entry into force counted from it (8. 11. 2000), are not certain. " + FRAMEWORK + ". No law bringing this one into line was found, so a provision contrary to 49/06 ended with that law's entry into force, although the text here still prints it.",
            "Source: the three laws' gazette pages posted by the Cantonal Court in Livno (https://vstv.pravosudje.ba/vstvfo/H/10/article/162224; files 160771, 160770, 160769), transcribed in "
            "scripts/corpus/transcribed/canton-10-zakon-o-lokalnoj-samoupravi-4-98.txt, -13-00.txt and -10-05.txt. 4/98 is a CCITT scan with a faulty recognised text layer: the retyped text of the canton's Ministry of Justice (Zakon-o-lokalnoj-samoupravi.pdf, "
            "SHA-256 664e10a4..., read from the Wayback Machine's copy of 4. 8. 2024) was compared word by word with a machine reading of the scan and read against every page image, and corrected to the page in 24 places. 13/00 is a scan without a text layer, transcribed by hand. "
            "10/05 has a text layer.",
            "The act numbers no paragraph and cites them by position ('stavka 2. ovog članka').",
            "Applying 13/00: čl. 1 (čl. 9 st. 1, new items 15 to 17), čl. 2 (čl. 20, new st. 2), čl. 3 (new čl. 24a), čl. 4 (čl. 35 st. 3, new eighth item before 'i drugi prihodi'), čl. 5 (čl. 41 st. 2 replaced: an appeal is now allowed), čl. 6 (čl. 44 st. 2 replaced, "
            "new st. 3 and 4, the former st. 3 is st. 5 and cites 'stavka 4.'), čl. 7 (čl. 45 st. 1, first item replaced; new st. 2), čl. 8 (new čl. 47a). Its čl. 9 gave the municipal councils 90 days to adapt their statutes and general acts. "
            "Applying 10/05 čl. 1: 'Župan' (printed 'župan' inside a sentence) is 'Predsjedatelj Skupštine' in čl. 44 st. 2, 3 and 4 and in čl. 45 st. 1, first item. The printed forms are kept: the new items end with full stops inside their lists, "
            "čl. 41 st. 2 ends without one, and čl. 45 st. 2 begins with a small letter.",
            "Left inconsistent by the amendments, and kept: čl. 44 st. 1 still sends the acts to the 'Župan' and st. 5 still names the 'Župan', whom 10/05 does not replace there; the first item of čl. 45 st. 1 cites 'stavka 2. i 3. prethodnog članka' for a suspension that čl. 44 st. 4 provides.",
            "Kept as printed in 4/98: 'samourpave' (čl. 1), 'obavijanju' and 'općanama' (čl. 7), 'odluživanju' (čl. 8), 'humanitamih', 'uspostavija' and 'snabdjevanje' (čl. 9), 'obavija' (čl. 17), 'načeinik' and 'smjenjen' (čl. 21), 'načeinika' (čl. 22), 'naćelnik' (čl. 23), "
            "'zemijišta' (čl. 26), 'tražii' (čl. 28), 'i imovinsko-pravnim' for 'u' (čl. 34), 'obavijanje' (čl. 35), 'utvrđenim' (čl. 43 st. 3); in 13/00 'prenesne' (čl. 35). Čl. 44 st. 1 abbreviates 'Hercegbosanske županije' as 'Županija' although čl. 1 has done so. "
            "The space the page sets after an opening quotation mark is left out. The enacting clauses, the proclamations and the signatures are left out.",
            "Amendment check (2026-12-25): the text layers of the canton's free gazette issues of 1996 to 2025 (300 files, copies of MH-1190) were searched for the law: the register of 2000 lists 13/00 (p. 242) and the issue 10/05 the law of p. 307; no other amendment, correction, "
            "consolidated text or repeal was found. Not searched: 16 or 17 issues without a text layer (among them 13 to 15/99 and 1 to 3/01) and the issues of 2026, which need a subscription. The Ministry of Justice's list names '4/98, 13/00, 10/05', and the Court posts the same three.",
        ],
    },
}
