"""Notes of the law on obligations as applied in RS and Brčko (rs_brcko_obligations.py, MH-2320)."""

RS_EXCERPT = ("The whole law without the articles RS deleted or worded otherwise than the copy read and those in which the copies disagree. "
              "Čl. 5-9, 180 and 1099-1103 are deleted in RS as the comparison texts say; every other missing article is a gap of the sources, not of the law.")
BRCKO_EXCERPT = ("The SFRJ law without the articles SRJ 31/93 reworded (the only copy found has the later words) and those in which the copies "
                 "disagree. A missing article here is a gap of the sources, never of the law.")

COPY = ("Text: not a gazette page and not a text of a BiH body, none was found. The base is the PDF of the Serbian Government's Anti-Corruption Council, "
        "the SFRJ law in its ekavian edition ('hartija od vrednosti', 'poverilac'), as amended to 57/89 and by SRJ 31/93. "
        "Quote this text as it is and say so; a finding that turns on one word needs the gazette.")
SLIPS = ("Slips of this copy, kept as printed: čl. 80 st. 2 'tržiti', čl. 570 st. 4 'O upotrebi opravke' (the sentence requires 'potrebi'), čl. 752 st. 2 'naknado', "
         "čl. 877 'ugovra', čl. 896 'ugostitetelju', čl. 1079 st. 1 'dokumentari', the title of Glava VII Odeljak 4 Odsek 1 'Isplata cena'. The PDF's fonts map č, đ and ž wrongly "
         "('ĉ', 'Ċ', 'ţ'); corrected.")

RS = [
    "Zakon o obligacionim odnosima, Službeni list SFRJ 29/78 (26. 5. 1978), 39/85, 45/89 (decision of the Constitutional Court of Yugoslavia: čl. 24), 57/89; "
    "amended in RS by Službeni glasnik Republike Srpske 17/93 (22. 9. 1993), 3/96 (27. 2. 1996), 39/03 (3. 6. 2003) and 74/04 (18. 8. 2004).",
    COPY,
    "Why a text with SRJ 31/93 stands for the RS law: the notes of a lawyer's annotated edition (advokat-prnjavorac.com, to 3/96) quote what each article of RS 17/93 "
    "changed, and at every article they name this copy has the resulting words. A second unofficial text, of the RS law to 74/04 (anwalt-bih.de), was compared word by word: outside the "
    "articles left out it differs from this copy only in typing and synonyms. Both were used for comparison only; no wording was taken from them.",
    "Left out (meta.json 'excerpt'): čl. 3-9 (17/93 čl. 4 deleted čl. 5-9; čl. 3 and 4, on social property, stand in both comparison texts, but this copy has them as deleted); "
    "čl. 180 (damage from acts of terror and demonstrations; deleted by 3/96 čl. 1 as the annotated edition quotes it); čl. 437 and 438 (accessory rights and "
    "notice to the debtor of an assigned claim: the text to 74/04 has other words, which fit 39/03, whose text was not found); čl. 1099-1103 "
    "(deleted by 17/93 čl. 55) and 1105 (reworded for RS by 17/93 čl. 56); čl. 233, 864 and 983 (one clause or word differs between the copies and nothing found shows which is right).",
    "Small differences left in ingested articles: čl. 170 st. 2 'radnika' (the text to 74/04 'zaposlenog'; the quoted 17/93 čl. 25 changes st. 1 only), čl. 210 st. 1 'nekom pravnom poslu' "
    "(the annotated edition quotes 17/93 with 'njenom'), čl. 277 st. 2 (the annotated edition adds 'iz prethodnog stava ovog člana'), čl. 399 st. 3 'fizičkih lica' "
    "(the text to 74/04 'pojedinaca'; the quoted 17/93 čl. 38 supports this copy), čl. 939 'radnik' ('zaposleni').",
    "74/04 čl. 1 adds st. 3 to čl. 40; its words are those of the National Assembly's page of adopted laws (ijekavian). That page cites the law as 'Službeni list SFRJ', broj 27/78 (it is 29/78).",
    "Some lists of the RS law's amendments also name 37/01 as another law ('dr. zakon'): its act list has the Zakon o zaštiti od klevete and no amendment of this law. Read that law before relying on the articles on damage to honour (čl. 198-200).",
    SLIPS,
]

BRCKO = [
    "Zakon o obligacionim odnosima, Službeni list SFRJ 29/78 (26. 5. 1978), 39/85, 45/89 (decision of the Constitutional Court of Yugoslavia: čl. 24), 57/89, as applied in Brčko District. "
    "The Assembly's register has no law on obligations.",
    "Why the SFRJ text without entity amendments: the Supervisory Order of 4 August 2006 ended the effect of all laws of the Federation and RS in the District (par. 1), took over as District laws "
    "only the entity laws in its Annex, where this law does not stand (par. 2), and left open the status of laws of the SFRJ in force in the District (par. 5(a)). "
    "Decisions of the courts of the District, as collected on advokat-prnjavorac.com, cite the law by 'Službeni list SFRJ' 29/78, 39/85, 45/89 and 57/89 alone, and an article in Anali Pravnog fakulteta Univerziteta u "
    "Zenici 38 (2026) says that it is applied in line with that order. No act that says so in terms was found.",
    COPY,
    "Left out (meta.json 'excerpt'): every article SRJ 31/93 reworded, since this copy no longer has the SFRJ words. They are known from the notes of a lawyer's annotated edition on RS 17/93, which made "
    "the same changes, and from the comparison of the FBiH law (corpus/fbih/zakon-o-obligacionim-odnosima). Čl. 25 and 374, kept there, are left out here: 31/93 changed them too. "
    "Čl. 233, 864 and 983 are left out because one clause or word differs between the copies. The comparison texts were not used as a source of wording.",
    "What the comparison texts say of the left-out articles (leads, not a source): the general limitation period of čl. 371 is five years in the SFRJ text, ten in RS and in this copy.",
    "Čl. 277 st. 2: the annotated edition adds 'iz prethodnog stava ovog člana'; the sense is the same. Čl. 437 and 438 have the SFRJ words, not those of FBiH 29/03 or RS 39/03. "
    "Titles 31/93 reworded are kept as numbers alone (Deo prvi, Deo treći, Glava VII Odeljak 7 Odsek 5, section VIII before čl. 142).",
    SLIPS.replace("čl. 80 st. 2 'tržiti', ", ""),
]
