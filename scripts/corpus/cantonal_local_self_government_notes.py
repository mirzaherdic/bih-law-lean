"""Data of the four acts of cantonal_local_self_government.py (MH-1360): sources, notes, and the corrections of the text layers."""
import zp_education as zp

FRAMEWORK = (
    "Framework law: the FBiH Zakon o principima lokalne samouprave u Federaciji BiH 49/06 "
    "(corpus/fbih/zakon-o-principima-lokalne-samouprave-u-federaciji-bosne-i-hercegovine), whose čl. 58 st. 2 told the cantons "
    "to bring their laws into line within six months and whose st. 4 ended the provisions of cantonal laws on local "
    "self-government contrary to it")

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
            "Kept as printed in the copy: 'odluživanja' (čl. 13), 'nadzoronog' (čl. 50), 'izgubljenje zarade' (čl. 27), two parts numbered X (čl. 54 and čl. 55 to 57) and none numbered IX. "
            "Čl. 42 st. 3 lists the revenues on lines without labels. Paragraphs are not numbered and are cited by position. The preamble and the signature are left out.",
        ],
    },
}
