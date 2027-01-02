"""Notes written into the meta.json of the acts built by zp_school_pupils.py (MH-3199)."""
from zp_school_pupils_acts import (
    ADULT_CONDITIONS, ADULT_DOCUMENTS, ADULT_EXAMS, ADULT_PROGRAMMES, ADULT_RECORDS, ADULT_REGISTER, ADULT_STANDARDS, ASSESSMENT, DIFFICULTIES,
    DISCRIMINATION, DOCS_PRESCHOOL, DOCS_PRIMARY, DOCS_SECONDARY, ENROLMENT, GIFTED, GIFTED_PRIMARY, MATURA, MODULAR, REGISTER_PRESCHOOL, VIOLENCE)

_SOURCE = (
    "Source: whole issues of Narodne novine Županije Posavske in the Government's Proton Drive share, read 2027-01-02 (names and SHA-256 in "
    "source_files). The issues of 1998 and 1999 are Word files, the later ones PDFs with a text layer. Text layer and Word text only, no page "
    "images compared."
)
_CHECK = (
    "Amendment check (2027-01-02): the yearly registers in the share (1998 to 2010 and later) and the text of every issue from 1/10 to 15/26, "
    "the last in the share, were searched for the act's title. Nothing beyond the issues named here. Judgments published only in Službene novine "
    "FBiH were not searched."
)
_EDITS = "Applied by scripts/corpus/amendments/canton-posavski-<slug>.json; no consolidated text holds them."
_POSITION = "The act numbers no paragraph and cites them by position ('stavak 2.'); points and dashes are joined to their paragraph."
_SLASH = "The Word file of 5/99 types 'đ' as '/' and 'Đ' as '\\'; they are read as 'đ' and 'Đ'. The act prints no slash between letters otherwise."
_SPACES = "Words the text layer runs together are kept ({})."


def _forms(what: str) -> str:
    return f"The blank forms printed after the act ({what}) are not in articles.jsonl."


NOTES = {
    ASSESSMENT: [
        _SOURCE,
        "Base: 5/99 (Broj: 09-38-255/99, 21. 9. 1999; in force on the eighth day after publication). Applied: 16/19 (pp. 977-978; 28. 11. 2019; in "
        "force on the eighth day after publication), 4/20 (p. 163; in force on adoption, 2. 4. 2020) and 7/26 (p. 366; in force on adoption, "
        "20. 5. 2026, applied from the school year 2026/2027). " + _EDITS,
        _CHECK,
        _POSITION,
        _SLASH,
        "16/19 replaces 'U prvom polugodištu prvog' in čl. 10 by 'U prvom razredu i prvom polugodištu drugog razreda.'; the sentence goes on with "
        "'razreda osnovne škole', so the last word and the full stop of the quotation are not written twice.",
        "7/26 deletes from čl. 6 the words 'najmanje dva puta u jednom polugodištu'. The article printed 'u pojedinom polugodištu'; the words are "
        "deleted all the same, since nothing else in it fits. The second article of 7/26 is numbered 5.",
        "4/20 takes teaching at a distance out of the rulebook; the Ministry's instruction (Naputak) it refers to is not in corpus/.",
        "As printed: 'podrazumjeva', 'upisiju', 'polugodiđta' (čl. 21), 'stupanja usvojenost' (čl. 19). Čl. 24 and 25 cite čl. 52 and 54 of the school "
        "laws of their time. Full stops standing alone on a line after čl. 16 and čl. 24 are joined to the line before.",
    ],
    MODULAR: [
        _SOURCE,
        "Base: 18/23 of 1. 12. 2023 (pp. 985-987; Broj: 06-02-978-3/23; in force on adoption, 20. 11. 2023). It replaced the rulebook of 6/08 with its "
        "amendments to 17/22 (čl. 15).",
        _CHECK,
        "As printed: čl. 2 st. (3) 'nastavnih samostalno' (for nastavnik), čl. 11 st. (8) 'zanja', čl. 15 'Danom stupanjem'.",
    ],
    MATURA: [
        _SOURCE,
        "Base: 2/25 of 21. 2. 2025 (pp. 79-82; Broj: 06-02-38-3/25; in force on adoption, 31. 1. 2025). It replaced two rulebooks of 5/99 (čl. 20). "
        "Applied: 2/26 (p. 119; in force on adoption, 23. 1. 2026). " + _EDITS,
        _CHECK,
        "Čl. 6 st. (3) and (4) give form 12 to three-year and 12A to four-year occupations; čl. 11 st. (6) gives 12A to three-year and 12 to four-year "
        "ones. Kept as printed. The rulebook on documentation in secondary schools (čl. 21, after 5/25) agrees with čl. 6.",
        "2/26 čl. 3 adds ', PZ' after '19A' in čl. 19, so the list reads '19A, PZ i 19B'.",
    ],
    ENROLMENT: [
        _SOURCE,
        "Base: 18/22 of 8. 12. 2022 (pp. 1476-1482; Broj: 06-02-899-4/22; in force on adoption, 17. 11. 2022). It replaced the rulebook of 4/98 and 2/07 "
        "(čl. 16).",
        _CHECK,
        "Prilog 1 is Obrazac 2 of the rulebook, the orientation list of illnesses čl. 7 st. (2) refers to; each title and illness is a paragraph. "
        + _forms("Obrazac 1, 3, 4 and 5"),
        "As printed: čl. 2 st. (3) 'Komisiju … čine ga'; in Prilog 1 'Uvietisi', 'Razvojnii drugi', 'hiposkopije (cijenoze)', 'u studiju dekompenzacije'.",
    ],
    DIFFICULTIES: [
        _SOURCE,
        "Base: 4/98 (Broj: 09-682/98, 3. 7. 1998; in force on publication). Applied: 8/17 (pp. 727-728; adopted 2. 10. 2017, in force the day after) and "
        "16/19 (pp. 977-978; 28. 11. 2019; in force on the eighth day after publication). " + _EDITS,
        _CHECK,
        _POSITION,
        "Prilog 1 is the orientation list of kinds and degrees of difficulties (čl. 1 st. 2), printed after the signature; each line is a paragraph. Its "
        "list names seven kinds, its text describes eight (autism is the seventh). The Word file types the visual acuities '6đ60' and '5đ60', where '/' is meant; kept.",
        "As printed: 'sasatavni' (čl. 6), 'mantalnom' (čl. 8), 'Utjecanje teškoće' (čl. 12), 'metalna retardacija' (Prilog 1).",
        "The rulebook speaks of schooling in Federation terms of 1998 ('općinski organ uprave'); čl. 11 and 16 refer to the rulebook on enrolment, "
        "since replaced by that of 18/22, under which the centre for social work decides.",
    ],
    GIFTED: [
        _SOURCE,
        "Base: 1/26 of 30. 1. 2026 (pp. 34-37; Broj: 06-02-477-3/25, 31. 12. 2025; in force from publication). It replaced the rulebook on gifted "
        "secondary pupils of 5/99 (čl. 20).",
        _CHECK,
        "As printed: čl. 11 st. (1) 'iz stavka (1) ovoga članka' points at itself (the centres are set up by čl. 10); čl. 8 st. (2) 'iz djela programa'.",
    ],
    GIFTED_PRIMARY: [
        _SOURCE,
        "Base: 5/99 (Broj: 09-38-252/99; in force on the eighth day after publication). No amendment. 1/26, which replaced the rulebook on gifted secondary "
        "pupils of the same issue, does not touch this one.",
        _CHECK,
        _POSITION,
        _SLASH,
        "Čl. 9 speaks of classes I to VIII: the rulebook was not among those 16/19 adapted to the nine-year school. Čl. 6, 12 and 13 cite čl. 32, 81 and "
        "14 of the Law on primary schools of its time.",
    ],
    VIOLENCE: [
        _SOURCE,
        "Base: 1/25 of 31. 1. 2025 (pp. 35-40; Broj: 06-02-1489-3/25; in force on adoption, 15. 1. 2025).",
        _CHECK,
        "The gazette numbers no čl. 4: čl. 5 follows čl. 3.",
        "In the text layer čl. 1 st. (3) ('načinima'), čl. 8 point 12, čl. 11 point 5, čl. 12 point 5 and čl. 13 point 4 ('događaju') lack their first "
        "word, evidently 'O'; kept as the text layer has them.",
        _forms("Obrazac 1 to 3"),
    ],
    DISCRIMINATION: [
        _SOURCE,
        "Base: 8/25 of 27. 6. 2025 (pp. 553-558; Broj: 06-02-610-3/25; in force on adoption, 25. 6. 2025).",
        _CHECK,
        "As printed: čl. 15 st. (11) 's učenikom koje je diskriminacijski postupilo'; the list of grounds in čl. 4 st. (1) has disability and age, that "
        "of st. (2) has not.",
        _forms("Obrazac 1"),
    ],
    DOCS_PRIMARY: [
        _SOURCE,
        "Base: 5/22 of 14. 4. 2022 (to p. 306; Broj: 06-34-166-4/22; in force on adoption, 21. 3. 2022). Applied: 7/22 (p. 688; 10. 5. 2022), 14/22 (p. 1201; "
        "30. 8. 2022) and 7/23 (pp. 328-329; 12. 6. 2023), each in force on adoption. 15/22 (p. 1257) prints the amending rulebook of 14/22 again, with the "
        "same number and the form Obrazac 8A; it is applied once. " + _EDITS,
        _CHECK,
        "7/22 also changes the forms themselves (Obrazac 6, Obrazac 14); the articles naming them read the same.",
        "14/22 čl. 3 deletes point 1 of čl. 31 (the pupil's booklet, Obrazac 16) and renumbers points 2 and 3, but čl. 35 st. (2) still names 'članak 31. "
        "stavak 1. točka 2.', which was the certificate of a finished class and is now the transfer certificate. Obrazac 16 is since 7/23 a form of certificate (čl. 32).",
        "7/23 čl. 2 puts three paragraphs before the old st. (2) of čl. 19, whose 'rok iz prethodnog stavka' was that of st. (1).",
        "7/23 čl. 4 prints the new čl. 32 without a title; the title of 5/22 is kept.",
        _forms("Obrazac 1 to 18, eduID, PIS, O, OO and others"),
        _SPACES.format("'prijavaza', 'učenikai', 'priškolama', 'ovladanju'"),
    ],
    DOCS_SECONDARY: [
        _SOURCE,
        "Base: 5/22 of 14. 4. 2022 (pp. 471-477; Broj: 06-34-167-4/22; in force on adoption, 30. 3. 2022). Applied: 6/23 (pp. 194-195; 11. 5. 2023), 5/25 "
        "(p. 271; 9. 4. 2025) and 2/26 (p. 119; 23. 1. 2026), each in force on adoption. 7/22 (p. 691; 12. 5. 2022) replaces forms only; no article reads otherwise. "
        + _EDITS,
        _CHECK,
        "5/25 čl. 1 replaces 'Obrazac 12 i Obrazac 12A' in čl. 21 st. (4) and (5) by 'Obrazac 12A i Obrazac 12': four-year occupations now have 12A, three-year "
        "ones 12. Čl. 11 st. (6) of the rulebook on the matura still has them the other way round.",
        "6/23 čl. 2 puts three paragraphs before the old st. (2) of čl. 13, whose 'rok iz prethodnog stavka' was that of st. (1).",
        "6/23 adds point 17 in čl. 3 after a point that ends with a full stop. Čl. 17a st. (1) gives the short name 'Ministarstvo' a second time.",
        "As printed: čl. 17a st. (1) 'prvi (I.) razredu', st. (4) 'dodijelit'; čl. 25 st. (2) names čl. 25 itself. "
        + _SPACES.format("'izavršnom', 'matureipolaganje', 'polaganjuzavršnog', 'apodaci'"),
        _forms("Obrazac 1A to 21, PZ and eduID"),
    ],
    DOCS_PRESCHOOL: [
        _SOURCE,
        "Base: 4/15 of 18. 6. 2015 (pp. 191-193; Broj: 06-38-526/15, 6. 5. 2015; in force on the eighth day after publication). 6/15 (p. 431; 1. 9. 2015), a "
        "'rulebook of addition', only publishes form DV 2, used from the year 2015/2016; no article changes.",
        _CHECK,
        _POSITION,
        _forms("DV 1 to DV 3"),
    ],
    REGISTER_PRESCHOOL: [
        _SOURCE,
        "Base: 12/21 of 26. 8. 2021 (pp. 720-721; Broj: 06-34-714-4/21, 16. 8. 2021; in force the day after publication).",
        _CHECK,
        "As printed: čl. 5 st. (3) and čl. 10 st. (2) speak of the 'organizator obrazovanja odraslih', carried over from the rulebook on the register of adult "
        "education; čl. 5 st. (4) 'onivač', čl. 10 st. (1) 'preškolskih'.",
        _forms("Obrazac 1. RPU and the requests"),
    ],
    ADULT_REGISTER: [
        _SOURCE,
        "Base: 6/21 of 30. 4. 2021 (pp. 190-191; Broj: 06-02-677-3/20, 14. 4. 2021; in force the day after publication).",
        _CHECK,
        _forms("Obrazac 1. OO"),
    ],
    ADULT_CONDITIONS: [
        _SOURCE,
        "Base: 6/21 of 30. 4. 2021 (pp. 194-196; Broj: 06-34-678-3/20, 13. 4. 2021; in force the day after publication).",
        _CHECK,
        "Čl. 2 cites the Federation Law on administrative procedure as 2/98 and 48/99. In čl. 5 st. (2) points 3 and 6 are the same.",
        "Čl. 9 st. (7) sets a fee of 500 KM, charged once; the rulebook on approving programmes sets 150 KM per programme (its čl. 9 st. (4)).",
    ],
    ADULT_PROGRAMMES: [
        _SOURCE,
        "Base: 6/21 of 30. 4. 2021 (pp. 196-198; Broj: 06-34-679-3/20, 13. 4. 2021; in force the day after publication).",
        _CHECK,
        "The gazette prints only one division title, 'I. OPĆE ODREDBE', over all articles.",
        "As printed: čl. 13 st. (3) 'skladno zakonima', čl. 9 point h) 'dokaz u uplati'.",
    ],
    ADULT_RECORDS: [
        _SOURCE,
        "Base: 7/21 of 21. 5. 2021 (pp. 249-253; Broj: 06-34-680-3/20, 22. 4. 2021; in force the day after publication).",
        _CHECK,
        _forms("EOO1 to EOO4, PU OO, PI OO, ZI OO and others"),
        "As printed: čl. 14 st. (3), on the matura, speaks of the final exam. " + _SPACES.format("'sudužni', 'Pravilnikao', 'vodena', 'asadrži'"),
    ],
    ADULT_STANDARDS: [
        _SOURCE,
        "Base: 7/21 of 21. 5. 2021 (pp. 278-282; Broj: 06-34-1021-3/20; adopted 11. 5. 2021, in force on the eighth day from adoption).",
        _CHECK,
        "The gazette prints the title in the accusative ('donosi STANDARDE I NORMATIVE …'); the title here is in the nominative. Čl. 18 has no title.",
        "Čl. 15, 24, 25 and 26 set shares of the forms of teaching (at least 50 %, at most 40 % and 10 %).",
        _SPACES.format("'uŽupaniji', 'Zakonutako', 'iliZakonu', 'sportaŽupanije', 'obavljaprosvjetna'"),
    ],
    ADULT_DOCUMENTS: [
        _SOURCE,
        "Base: 11/21 of 23. 7. 2021 (pp. 664-667; Broj: 06-34-627-3/21, 7. 7. 2021; in force the day after publication).",
        _CHECK,
        "Čl. 3 and 6 name the rulebooks on documentation in primary (8/16, 4/18) and secondary schools (4/17, 4/18), both since replaced by those of 5/22.",
        _SPACES.format("'propisanPravilnikomo', 'SREDNJEOBRAZOVANJE', 'USAVRŠAVANJEPO'"),
    ],
    ADULT_EXAMS: [
        _SOURCE,
        "Base: 12/21 of 26. 8. 2021 (pp. 724-725; Broj: 06-02-667-3/21, 19. 8. 2021; in force the day after publication).",
        _CHECK,
        "Čl. 5 st. (2) names 'Povjerenstvom iz članka 3. (2)'; the examination board is set up by čl. 3 st. (1) and (3). Čl. 5 to 8 stand under the division title "
        "on postponement, as printed.",
    ],
}
