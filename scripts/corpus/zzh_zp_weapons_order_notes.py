"""The notes that zzh_zp_weapons_order.py writes into meta.json (MH-1648)."""

ZP, ZZH = "canton-posavski", "canton-zapadnohercegovacki"
WEAPONS, ORDER_ZP, ORDER_ZZH = ("zakon-o-oruzju-i-streljivu", "zakon-o-prekrsajima-protiv-javnog-reda-i-mira",
                                "zakon-o-javnom-redu-i-miru")

ZP_SOURCE = ("Source: whole issues of Narodne novine Županije Posavske from the share the Government of the canton links "
             "from its site (source_files gives folder, name and SHA-256). No consolidated text was found.")
ZP_TEXT = ("Text read from the issue's text layer with the layout functions of scripts/corpus/zp_education.py. Left out: "
           "the enacting clause and the signature. Misprints of the gazette are kept.")
ZZH_SOURCE = ("Source: the gazette pages the canton's Ministry of Internal Affairs posts under 'Zakoni i propisi' "
              "(source_files gives name and SHA-256). No consolidated text was found.")
ZZH_TEXT = ("Text read with scripts/corpus/zzh_gazette.py; its {words} words are all in the articles. Citations carried to "
            "the start of a line, which the reader took for labels, put back: {carried}. Paragraph breaks set by the "
            "reader: {breaks}. Hyphens at line ends kept: {hyphens}. Left out: the enacting clause and the signature. "
            "Misprints of the gazette are kept.")
TRANSCRIPTION = ("The pages are a scan without a text layer, transcribed by hand in scripts/corpus/transcribed/"
                 "canton-zapadnohercegovacki-zakon-o-javnom-redu-i-miru-4-09.txt and split into articles by script, which "
                 "checks that the articles give back every word of the transcription. Pages 187 and 188 (čl. 8 to 19, with "
                 "all the fines) were read against the scan a second time; the other three pages once.")

NOTES = {
    (ZP, WEAPONS): [
        "Broj: 01-02-56/18; in force 18 July 2018, the eighth day after publication (čl. 73); čl. 72 ended the Zakon o "
        "oružju (7/09, 7/10, 9/14). 11/22 (13 July 2022, Broj: 01-02-73/22) is in force since 21 July 2022, 8/25 (27 June "
        "2025, Broj: 01-02-26-3/25) since 5 July 2025. Not part of this text: 11/22 čl. 31 and 33 and 8/25 čl. 16 and 17 "
        "(alignment of by-laws within three months, entry into force).",
        "čl. 7 tač. a) podtač. 1): 8/25 čl. 3 replaces 'minsko-eksplozivna sredstva i dijelovi' by a text on semi-automatic "
        "weapons nearly the same as tač. b) podtač. 9), which stays. Applied as printed; mines and explosives are therefore "
        "no longer named in category A.",
        "čl. 24: 4/18 prints a second '(5)' for the last paragraph; 11/22 čl. 12 makes it (8).",
        "čl. 18 st. 6: 11/22 čl. 9 prints '6)', set here as '(6)'.",
        "čl. 64 st. 1 and čl. 66: the time limits, 'od dana stupanja na snagu ovog Zakona', were changed by 11/22 čl. 28 "
        "and 30 (two years) and 8/25 čl. 14 and 15 (one year). The amending laws do not say from which law's entry into "
        "force they run.",
        "11/22 čl. 32 replaces 'komesar' and 'Komisija' in the articles it lists by 'ravnatelj policije' and "
        "'Povjerenstvo' in the fitting case. The words around them stay as printed, so 'Povjerenstvo … imenovana' (čl. 10 "
        "st. 2) and 'Povjerenstvo … koja' (čl. 18 st. 4) do not agree.",
    ],
    (ZP, ORDER_ZP): [
        "Broj: 01-02-16/16; in force 27 April 2016, the eighth day after publication. čl. 15 ended the earlier law of 5/00. "
        "18/21 (23 December 2021, Broj: 01-02-87/21) adds words to čl. 4 and is in force since 31 December 2021.",
        "As printed: čl. 6 is headed 'Član 6.', and čl. 10 st. 5 opens with '5. (5)'. Paragraphs are printed '1.' and cited "
        "as '(1)'.",
    ],
    (ZZH, WEAPONS): [
        "Broj: 01-02-1-XXIII-405/17; in force the eighth day after publication (čl. 94). čl. 93 ended the Zakon o oružju "
        "(4/01, 5/08). Amended by 16/18 (5 September 2018, Broj: 01-02-1-XXXIV-889/18), 9/19 (7 May 2019, Broj: "
        "01-02-1-VII-477/19) and 2/21 (12 February 2021, Broj: 01-02-1-XXI-149/21), each in force the eighth day after "
        "publication. Not part of this text: 16/18 čl. 8 to 10, 9/19 čl. 3 and 2/21 čl. 19 to 21 (by-laws, pending "
        "proceedings, entry into force).",
        "čl. 23: 16/18 čl. 4 adds st. (2) to a text printed without a paragraph number; the first paragraph stays "
        "unnumbered.",
        "čl. 35 st. (2) and čl. 88 st. (5) are texts of 16/18 and 2/21: 'ovog Zakona' in their time limits is the wording of "
        "the amending laws.",
        "čl. 72 st. (4): 5/17 prints 'Ministarstu', which 2/21 čl. 13 cites as 'Ministarstvu' and replaces.",
        "čl. 85 st. (3) still sends the appeal to the Ministry: 2/21 replaced 'Ministarstvu' by 'Upravi policije' in seven "
        "other articles and not here.",
        "čl. 82 st. (1): items are labelled l), lj), m), n), nj) as printed. čl. 91 tač. e) cites čl. 62 st. (9), which "
        "has eight paragraphs, as printed.",
    ],
    (ZZH, ORDER_ZZH): [
        "Item 73 of 4/09, pp. 185 to 189, Broj: 01-XXIII-171/09; in force 26 March 2009, the eighth day after publication. "
        "čl. 27 ended the earlier law of 11/05.",
        "Articles with one unnumbered paragraph are cited in the law itself as 'stavka (1)' (čl. 9 to 12, cited in čl. 15 to "
        "21), as printed.",
    ],
}

_ZP_CHECK = ("Amendment check, December 2026: the chronological registers of Narodne novine Županije Posavske for {registers} "
             "and every issue of 2016, 2017 and 2026 (1 to 15) in the share were searched; no {later} was found.")
_ZZH_CHECK = ("Amendment check, 25 December 2026: the Ministry's page 'Zakoni i propisi' lists {listed}. The gazette's own "
              "issues need a login and were not read. ")
AMENDMENT_CHECK = {
    (ZP, WEAPONS): _ZP_CHECK.format(registers="2018 to 2025", later="other amendment")
    + " 2/26, 3/26, 4/26 and 6/26 cite the law as '4/18, 11/22 i 8/25'.",
    (ZP, ORDER_ZP): _ZP_CHECK.format(registers="2000 to 2009, 2015 and 2018 to 2025", later="amendment but 18/21"),
    (ZZH, WEAPONS): _ZZH_CHECK.format(listed="no amendment after 2/21")
    + "A new law is being prepared: the Assembly approved its draft (nacrt) for public debate at the 25th session on 9 April "
    "2026. The Assembly's agenda of the 26th session (10 June 2026) and its communiqués of the 2nd and 3rd sessions of the "
    "new term (30 November and 23 December 2026) do not name it, so 5/17 is taken to be in force.",
    (ZZH, ORDER_ZZH): _ZZH_CHECK.format(listed="4/09 and no amendment")
    + "The laws on public events and on peaceful assembly of 17/24 were searched and do not amend or end it.",
}
