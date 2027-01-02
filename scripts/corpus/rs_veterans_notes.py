"""The meta.json records of the acts rs_veterans.py ingests (MH-3040)."""
VETERANS = "zakon-o-pravima-boraca-vojnih-invalida-i-porodica-poginulih-boraca-odbrambeno-otadzbinskog-rata-republike-srpske"
VICTIMS = "zakon-o-zastiti-civilnih-zrtava-rata"
TORTURE = "zakon-o-zastiti-zrtava-ratne-torture"

LISTS = "act list of Službeni glasnik Republike Srpske {} on online.slglasnik.org (gazette_toc.py, MH-3040)"
MINISTRY = ("the gazette pages posted by the RS Ministry of Labour and Veterans' and Disabled Persons' Protection (vladars.net, read in the "
            "Wayback Machine)")
UNREAD = ("The act lists the scan could not read or check (2010: 45, 48, 51, 130; 2012: 50, 80, 108; 2014: 39, 105; 2016: 75, 99; 2018: 55, 110; "
          "2020: 113; 2021: 3; 2022: 116; 2024: 74, 104) would not show an act; neither would a law of another title.")

META = {
    VETERANS: {
        "title": "Закон о правима бораца, војних инвалида и породица погинулих бораца Одбрамбено-отаџбинског рата Републике Српске",
        "gazette": "Službeni glasnik Republike Srpske 134/11, 9/12, 40/12, 18/15, 13/24, 31/25, 49/26, 67/26",
        "published": {"issue": "134/11", "date": "2011-12-31", "source": LISTS.format("134/11")},
        "consolidated": False,
        "norms_partial": "MH-3256: norms extracted for čl. 1 to 78 (with 31a, 31b, 34a, 37a and 67a), every "
                         "paragraph and item; čl. 79 to 134 follow in MH-3257.",
        "notes": [
            "Not an official consolidated text: none was found. The text is the law of 134/11 (31 December 2011, in force the next day, čl. 134) "
            "with the correction 9/12, the amending laws 40/12 (10 May 2012), 31/25 (4 April 2025), 49/26 (2 June 2026) and 67/26 (21 July 2026), "
            "each in force on the eighth day after publication, and the decisions of the Constitutional Court of Republika Srpska U-3/14 (18/15) and "
            "U-19/23 (13/24), applied by hand-written edits (MH-3040).",
            f"Sources. 134/11 and 40/12: {MINISTRY}; their text layer spaces words into syllables, which pdf_text.py rejoins. 31/25, 49/26 and "
            "67/26: the National Assembly's adopted texts, from the ZIPs of the RS Council of Peoples (vijecenarodars.net); 67/26 was found in Latin "
            "only and is transliterated. Their gazette pages were not found, so a difference between the adopted and the published text would not show. "
            "Every inserted text was looked up in the amending law by script. The Latin copy of 134/11 on udas.rs.ba differs from the gazette in about "
            "25 words (inflections and slips of the copy); the gazette was followed.",
            "The correction 9/12 was NOT read: the Ministry posts only the first page of that issue, which does not hold it. Its effect is deduced: a "
            "private Latin copy headed '134/11, 9/12, 40/12' (advokatvukajlovic.ba) differs from the gazette page of 134/11 in substance, apart from "
            "40/12, in one place, čl. 102 st. 3, 'člana 40. stav 3.' for 'члана 40. став 4.'. Čl. 40 st. 3 is the paragraph on illness, and čl. 130 st. 2 "
            "cites it for the same matter. Read the correction before relying on čl. 102 st. 3.",
            "Čl. 128 has two paragraphs '(4)'. 31/25 čl. 4 adds 'нови став 4' after st. 3 and neither renumbers nor deletes the old st. 4 ('Изјаве странке "
            "и свједока не сматрају се довољним доказним средствима'); 49/26 changed st. 2 only. Both are kept as the laws leave them. The Constitutional "
            "Court of BiH had found the old st. 4 incompatible with the Constitution (U-6/20, Službeni glasnik BiH 25/21).",
            "Čl. 122 st. 2 (U-3/14) and čl. 16 st. 4 (U-19/23) were removed as unconstitutional; 31/25 and 49/26 later replaced both articles.",
            "How the amendments were read. 49/26 čl. 4 and 6 quote 'СФРЈ односно Републике Српске' for čl. 17 and čl. 26 st. 1, which print 'СФРЈ, односно "
            "Републике Српске,': the printed words were deleted with their commas. Čl. 105 was deleted without renumbering and reads '(брисано)'.",
            "Kept as published: 'самопуправе' (čl. 124 st. 3), 'члана 2. став. 1.' (čl. 91 st. 2), 'из става 1. овог члана тачка б) овог члана' (čl. 31а st. 3). "
            "Čl. 131 and 131а still cite čl. 31 st. 4, which 49/26 left out of the new čl. 31. 'Овог закона' in čl. 15 st. 3 and in čl. 62, 126, 130а and "
            "131б, as inserted by 49/26, does not say which law it means. Latin letters typed inside Cyrillic words, and lines a column breaks inside a "
            "sentence, were repaired.",
            f"Amendment check: the act lists 2011 to 2026 show no other act on this law, and 67/26 čl. 1 cites the same chain. {UNREAD}",
            "Not in corpus/: the decree and rulebooks under this law, which the Ministry's page lists (among them 52/13, 53/14, 6/19, 26/19, 77/20, 100/12, "
            "116/12, 32/14, 46/12, 66/12, 81/12, 48/24, 86/21); they were not read.",
        ],
    },
    VICTIMS: {
        "title": "Закон о заштити цивилних жртава рата",
        "gazette": "Službeni glasnik Republike Srpske 24/10 – prečišćeni tekst (25/93, 32/94, 37/07, 60/07, 111/09, 118/09)",
        "published": {"issue": "25/93", "date": "1993-12-30", "source": LISTS.format("25/93")},
        "consolidated": True,
        "consolidation": {
            "status": "official",
            "by": "Legislative Committee of the National Assembly of Republika Srpska",
            "by_bs": "Zakonodavni odbor Narodne skupštine Republike Srpske",
            "label": "(Пречишћени текст)",
            "evidence": "Законодавни одбор Народне скупштине Републике Српске, на сједници одржаној 15. марта 2010. године, утврдио је пречишћени "
                        "текст Закона о заштити цивилних жртава рата"},
        "paragraphs_by_position": True,
        "notes": [
            "Text: the official consolidated text, headed '(Пречишћени текст)', Službeni glasnik Republike Srpske 24/10 (23 March 2010), broj 02/4.3-409/10. "
            "The statement above the title: 'Законодавни одбор Народне скупштине Републике Српске, на сједници одржаној 15. марта 2010. године, утврдио је "
            "пречишћени текст Закона о заштити цивилних жртава рата' (25/93, 32/94, 37/07, 60/07, 111/09 and 118/09); it is left out of the articles.",
            f"Source: {MINISTRY}; the text layer spaces words into syllables, which pdf_text.py rejoins. The Latin copy on udas.rs.ba differs in about 20 "
            "words (inflections and slips of the copy); the gazette was followed.",
            "The act numbers no paragraph and cites them by position. The groups I to VI in čl. 9 st. 2 are printed one after another and stand on their own "
            "lines here. The issue's masthead inside čl. 8 and the running header after čl. 33 were left out.",
            "Čl. 39 states the days on which the law and its amendments entered into force. Čl. 28 names the Zakon o opštem upravnom postupku of 13/02. "
            "Kept as published: 'смилу' (čl. 13), 'дужни су' (čl. 22).",
            f"Amendment check: the act lists 1993 to 2026 show no act on this law after 24/10. {UNREAD}",
            "Related: the victims of war torture have their own law, rs/zakon-o-zastiti-zrtava-ratne-torture, which measures their monthly payment by the "
            "groups of čl. 9 of this law. Bylaws of this law were not read.",
        ],
    },
    TORTURE: {
        "title": "Закон о заштити жртава ратне тортуре",
        "gazette": "Službeni glasnik Republike Srpske 90/18",
        "published": {"issue": "90/18", "date": "2018-09-27", "source": LISTS.format("90/18")},
        "consolidated": False,
        "notes": [
            f"Text: the law as published in 90/18 (27 September 2018), broj 02/1-021-675/18, in force on the eighth day after publication (čl. 41). Source: "
            f"{MINISTRY}. The issue's masthead inside čl. 4 was left out.",
            f"Still applies: the act lists 2018 to 2026 show no amendment, repeal or court decision on it. {UNREAD} The period for applications is five years "
            "from entry into force (čl. 38 st. 1), with an exception for later final criminal judgments (st. 2); the statuses and payments already "
            "recognised do not end with it.",
            "Kept as published: 'Мјесечно новчано примање … исплаћују се' (čl. 26 st. 1).",
            "Not in corpus/: the rulebook on the records of beneficiaries (čl. 23 st. 2, čl. 40); not read.",
        ],
    },
}
