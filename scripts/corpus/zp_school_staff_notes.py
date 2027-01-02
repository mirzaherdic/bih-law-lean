"""Notes written into the meta.json of the acts built by zp_school_staff.py (MH-3198)."""
from zp_school_staff_acts import ASSESSMENT, EXAM, NORM, PRIMARY, SECONDARY, SUPERVISION

_SOURCE = (
    "Source: whole issues of Narodne novine Županije Posavske in the Government's Proton Drive share, read 2027-01-01 (names and SHA-256 in "
    "source_files). The issues of 1999 to 2007 are Word files, the later ones PDFs with a text layer. Text layer and Word text only, no page "
    "images compared."
)
_CHECK = (
    "Amendment check (2027-01-01): the yearly registers in the share (1998 to 2010, 2015, 2018 to 2025) and the text of every issue from 1/22 to "
    "15/26, the last in the share, were searched for the act's title; for the years without a register (2011 to 2014, 2016, 2017) the search of "
    "every issue made in MH-3011 (2026-12-29) is relied on. Nothing beyond the issues named here. Judgments published only in Službene novine "
    "FBiH were not searched."
)
_EDITS = "Applied by scripts/corpus/amendments/canton-posavski-<slug>.json; no consolidated text holds them."
_POSITION = "The act numbers no paragraph and cites them by position ('stavak 2.'); points ('točka 1.') and dashes ('alineja 1.') are joined to their paragraph."
_SLASH = "The Word file types 'đ' as '/' (and a few other letters by an old font table); it is read as 'đ'. No slash between letters is printed otherwise."

NOTES = {
    PRIMARY: [
        _SOURCE,
        "Base: the consolidated text made by the Ministry, 18/22 of 8. 12. 2022 (from p. 1488; Broj: 06-02-1034-4/22), applied from its publication "
        "(čl. 12), which takes in 4/10 to 17/22 (čl. 11). Later acts applied: 10/23 (p. 523, adopted 17. 7. 2023), 5/24 (p. 294, 17. 4. 2024), 12/24 "
        "(p. 752, 10. 9. 2024), 14/24 (p. 924, a correction of 12/24), 16/24 (p. 1070, 29. 11. 2024), 4/25 (p. 217, 20. 3. 2025), 9/25 (p. 610, "
        "15. 7. 2025) and 10/26 (p. 701, 5. 8. 2026). Each is in force from the day of its adoption, before its publication. " + _EDITS,
        _CHECK,
        _POSITION,
        "14/24 is no amending rulebook but a correction ('U PRAVILNIKU … naslov: „4. Violina“ zamjenjuje se naslovom: „5. Violina“'), without an article of its own.",
        "10/26 cites the rulebook without 9/25 in its list of amendments. It replaces point 26, which 9/25 does not touch.",
        "As printed: čl. 11 opens with the title of the secondary school rulebook; čl. 3a 'vrstu stručne spreme koja je propisan'; čl. 2a 'ETCS'; in "
        "čl. 2 st. 4, point 26 '19. 20.' without a comma and point 23 'rehabiilitator'. Čl. 9 and 10 are those of the rulebook of 2010.",
    ],
    SECONDARY: [
        _SOURCE,
        "Base: the consolidated text made by the Ministry, 19/22 of 23. 12. 2022 (from p. 1533; Broj: 06-02-1035-4/22), applied from its publication "
        "(čl. 21), which takes in 9/10 to 18/22 (čl. 20). Later acts applied: 9/23 (p. 468; in force 14. 7. 2023, on publication), 11/24 (p. 677; "
        "in force 2. 9. 2024, on publication), 9/25 (pp. 609-610; in force on adoption, 7. 7. 2025) and 10/26 (pp. 701-702; in force on adoption, "
        "31. 8. 2026). " + _EDITS,
        _CHECK,
        _POSITION + " Lines beginning 'Moduli:' belong to the point above them.",
        "9/23 čl. 1 and 11/24 čl. 3 both add occupations after 'poljoprivredni tehničar' in čl. 11, so the later ones stand before 'i pomoćni cvjećar'. "
        "9/25 čl. 3 both says a comma is put and quotes one; it is written once.",
        "10/26 čl. 1: in points 11 and 12 of the new čl. 6 one qualification each is printed without its dash; it is kept as a line of its own, without one. "
        "The new čl. 6 no longer has the paragraph on the associate in teaching.",
        "As printed: čl. 7 st. 1 gives the subjects after point 31 (Kemija prehrane, Industrijska proizvodnja lijekova, Prirodna ljekovita sredstva, "
        "Instrumentalne metode) dashes instead of the numbers 32 to 35; čl. 3 point 46 closes a quotation it does not open; čl. 4 st. 5 still names "
        "points of the numbering before 9/25, which did not change them. Čl. 18 and 19 are those of the rulebook of 2010.",
    ],
    ASSESSMENT: [
        _SOURCE,
        "Base: 16/22 of 21. 10. 2022 (from p. 1309; Broj: 06-34-252-7/22; in force on adoption, 3. 10. 2022). Applied: 4/24 (pp. 234-235; Broj: "
        "06-02-127-4/24; in force on adoption, 6. 3. 2024). 1/26 (p. 37; in force on adoption, 28. 1. 2026) replaces only the forms Prilog 1 and Prilog 2 "
        "and changes no article. " + _EDITS,
        _CHECK,
        "4/24 čl. 6 and 14 delete čl. 8 and 9 and renumber čl. 10 to 32 as čl. 8 to 30. **It does not adapt the references inside the text**: they still give "
        "the numbers of 16/22. So 'članak 13.' and 'članak 14.' (marks) are now čl. 11 and 12, 'članak 15.' (the commission) is čl. 13, 'članak 19.' and "
        "'članak 20.' (mentor, savjetnik) are čl. 17 and 18, 'članak 21.' is čl. 19, 'članaka 5. do 11.' is čl. 5 to 9. They are kept as printed.",
        "Scoring lists (MH-3558, scripts/corpus/zp_assessment_lists.py): Prilog 1 and 2 as printed after 1/26 (pp. 39-50), Prilog 3 to 6 as printed after 4/24 "
        "(pp. 249-268, in the order 5, 6, 3, 4). Each is a form: one paragraph per printed line or table row, cells joined by ' | ', empty cells at a row's end "
        "left out, rows divided by a page break joined. The points of a group of extracurricular activities ('Bod') stand in one cell over all its rows, here in "
        "the first: 1 for 1.1. to 1.16., 2 for 2.1. to 2.14., 3, 4, 5 and 6 for the groups after them; 'f' is the column for how often. The letters were "
        "compared with the pages' text layer. The versions of Prilog 1 and 2 in 4/24 and of Prilog 1 to 3 in 16/22 are replaced and not kept.",
        "Points against the marks of čl. 11 and 12 (MH-3558): Prilog 1 has 25 indicators in a) to e) (4, 4, 9, 4, 4) of 1 to 5 points, so 25 to 125 points; "
        "the marks need 120, 100 and 50. Prilog 2 to 6 have 11 indicators each in a) and b) (6 and 5; Prilog 3: 7 and 4), so 11 to 55 points; the marks "
        "need 50, 38 and 22. Every mark can be reached in every list. This reads the degrees 'Stalno' to 'Nikad' of Prilog 1, printed without figures, as the "
        "5 to 1 of čl. 5 st. (2), and the points of čl. 11 st. (2) to (4) and čl. 12 st. (2) to (4) without those for extracurricular work, as st. (6) and the "
        "lists' subtotals do.",
        "Seen in the lists: čl. 8 st. (2) gives the elements of extracurricular work one to six points, while row 4.1. of every list allows 'max. 8 bodova' "
        "(4 points, more than once); rows 1.9. to 1.11. name no maximum. 4/24 čl. 15 replaces 'Prilog 1', 'Prilog 2' and 'Prilog 3' by three new ones, while "
        "the new čl. 6 st. (2) names six, and six are printed after it.",
        "As printed in the lists: 'REHANILITATORA', 'portofoliio', 'Porofolio', 'potofolija', 'mjestao', 'sugestije roditelje', 'predloženih mjerama', '1.13' "
        "without its full stop in Prilog 1 and 2. 'Nika d', 'Rijetk o', 'Poneka d' in narrow header cells are read as one word.",
        "As printed: words run together in 16/22 ('svaprava uvrijeme', 'radastručnog', 'natemelju', 'sukladnoovom'); čl. 11 st. (1) 'nezadovoljava' beside "
        "'ne zadovoljava'; čl. 12 st. (6) names points a) and b) of čl. 6, which 4/24 gave to other elements; the last article of 1/26 is numbered 16.",
    ],
    EXAM: [
        _SOURCE,
        "Base: 2/05 of 7. 3. 2005 (from p. 70; Broj: 06-02-52-3/05; in force on the eighth day after publication). Applied: 3/07 (adopted 16. 4. 2007), "
        "2/10 (p. 223; in force on the eighth day after publication, 31. 3. 2010), 6/16 (p. 577; adopted 14. 7. 2016), 7/17 (p. 690; adopted 18. 8. 2017) and "
        "3/23 (pp. 81-82; adopted 8. 3. 2023); all but 2/10 in force on adoption. " + _EDITS,
        _CHECK,
        _POSITION,
        "The forms (SI-1 to SI-7, SI-1a) are left out: blank forms. 7/17 čl. 1 to 3 and 3/23 čl. 13, 15 and 16 replace forms only, so they change no text "
        "here. 3/23 čl. 2 adds the form SI-1a to čl. 4 st. 5, but the list of forms in čl. 39 does not name it.",
        "6/16 čl. 1 puts two paragraphs into čl. 13 and 3/23 čl. 10 one into čl. 24; references to their later paragraphs were not adapted.",
        "3/23 čl. 11 deletes 'mentor-sustručnjak' in čl. 29 st. 1 and leaves the comma before it: 'ispitivač metodike, i učitelj hrvatskog jezika'. "
        "St. 2 of the same article keeps the mentor at the lesson. 3/23 čl. 9 closes item b) of čl. 19 with a full stop inside the list.",
        "Lines the Word file breaks inside a sentence are joined (čl. 26 st. 5, čl. 28, čl. 35 st. 2; in čl. 28 each half has a dash of its own in the file).",
        "As printed: čl. 25 letters its three terms g), h), i); čl. 11 and 28 end their lists with a comma; čl. 5 jumps from p) to r).",
    ],
    NORM: [
        _SOURCE,
        "Base: 7/99 of 30. 11. 1999 (from p. 547; Broj: 09-38-348/99, adopted 29. 11. 1999; in force on the eighth day after publication). Applied: 2/06 "
        "(p. 111; Broj: 06-38-103/06; in force on the eighth day after its adoption of 3. 3. 2006). " + _EDITS,
        _CHECK,
        _SLASH,
        _POSITION,
        "Čl. 10: the two tables are written as rows, cells divided by ' | '. In the first, the six columns are the groups of teachers of čl. 4 st. 1 in their "
        "order. In the second (2/06, st. 4 item b), minutes per member of the commission) the nine figures stand under: reading of a fourth-grade paper, of a "
        "third-grade paper, its defence, Croatian written and oral, mathematics or German written and oral, oral in the elective subject, oral in the vocational subjects.",
        "As printed: 'l' typed for 1 ('Članak l.', read as čl. 1; 'stav l.' and 'l sat' kept) and '1o5' for 105 in čl. 18; čl. 2 point 1 lacks its opening quotation mark.",
    ],
    SUPERVISION: [
        _SOURCE,
        "5/99 of 22. 9. 1999 (from p. 441; Broj: 09-38-255/99, adopted 21. 9. 1999; in force on the eighth day after publication), as published.",
        _CHECK,
        _SLASH,
        _POSITION,
        "It gives the supervision to Zavod za školstvo. Whether that body still does it was not looked into.",
    ],
}
