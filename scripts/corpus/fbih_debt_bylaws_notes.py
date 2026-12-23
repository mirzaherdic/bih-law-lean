"""Notes of meta.json for fbih_debt_bylaws.py (MH-1091)."""

LAW = "the Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine (45/25, MH-1081)"
CHECKED = ("The act lists of Službene novine FBiH 2025 and 2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, 100 and 99 issues, matches DUGU, "
           "ZADUŽIV, GARANCIJ, GARANT, JAMSTV, VANJSKOG DUGA, SAGLASNOSTI ZA and ISPRAV, read 2026-12-23, MH-1091) list no amendment and no correction.")
PDF = "Text: the gazette pages the Federal Ministry of Finance posts (fmf.gov.ba/Content/Read/zakoni), their own text layer"
OUTLINES = ("the PDF draws its letters as outlines and has no text layer, so the text was transcribed from renderings of the pages "
            "(scripts/corpus/transcribed/, MH-1091)")


def issued(issue: str, date: str, basis: str, more: str = "") -> str:
    return f"Issued under {basis} of {LAW}; Službene novine Federacije BiH {issue} ({date}), in force on the day after publication.{more}"


NOTES = {
    "consents": [
        issued("74/25", "26. 9. 2025", "čl. 15 st. 5", " It ended two rulebooks of 14/08 on the documents for consents (čl. 6), not ingested."),
        PDF + ", Bosnian. The paragraphs are printed '1)', '2)' and cited as st. 1, st. 2; the lists of čl. 3 and 4 have dashes, so one norm per "
        "dash names the paragraph. Forms S-1 and S-2 are not ingested.",
        CHECKED,
    ],
    "records": [
        issued("92/25", "3. 12. 2025", "čl. 70", " It ended the two rulebooks of 14/08 on the records of external and internal debt (čl. 11), not ingested."),
        "Text: the gazette pages the Federal Ministry of Finance posts, Bosnian; " + OUTLINES + ". Read against the Croatian and the Serbian text in "
        "the same file: numbers, dates and references agree. Forms E1–E3 and I1–I6 are not ingested.",
        "Kept as published: 'uspostavljanju i vode evidencije' (čl. 3 st. 1).",
        CHECKED,
    ],
    "reports": [
        issued("97/25", "19. 12. 2025", "čl. 72"),
        "Text: the gazette pages the Federal Ministry of Finance posts, Bosnian; " + OUTLINES + ". čl. 4 st. 3 to čl. 9 read against the Serbian text "
        "and čl. 4 st. 4 to čl. 9 also against the Croatian one in the same file: numbers, dates and references agree; čl. 1 to 4 st. 2 were not compared "
        "with another edition. The forms are not ingested.",
        CHECKED,
    ],
    "review": [
        issued("97/25", "19. 12. 2025", "čl. 56 st. 3"),
        PDF + ". The file has only the Croatian text, whose title is Pravilnik o godišnjem pregledu jamstava; the act list calls the act "
        "'Pravilnik o godišnjem pregledu garancija'. The Bosnian text was not read. Form POG is not ingested.",
        "Kept as published: čl. 7 numbers its three paragraphs (4), (5) and (6); čl. 6 st. 1 says the name of the Ministry twice; čl. 10 st. 1 b) says "
        "'srednjim' for the category čl. 7 st. 5 calls 'Umjeren'; 'garancija' and 'jamstvo' are both used. The table of čl. 7 st. 5 is written one row "
        "per line.",
        CHECKED,
    ],
    "external": [
        issued("98/25", "24. 12. 2025", "čl. 25 st. 12"),
        "Text: the Word file of the rulebook the Federal Ministry of Finance posts (dated 17. 12. 2025, no tracked changes), with Word's own paragraph and "
        "item numbers written in. It is not a page of the gazette, and the published text was not read. Prilozi 1–4 (forms) and the explanation at the "
        "end of the file are not ingested.",
        "Kept as in the file: 'subjekte koje pokreću' (čl. 3 st. 1); 'jedinici za implementaciji' (čl. 6 st. 2 e)); lists that end with a semicolon.",
        CHECKED,
    ],
    "guarantees": [
        issued("98/25", "24. 12. 2025", "čl. 44", " It ended the rulebook 14/08, 45/18 on the documents, premium and commission of guarantees (čl. 14), "
               "not ingested."),
        PDF + ", Bosnian. Prilog 2 (the methodology of the risk premium, with its own čl. 1–4) is ingested as one entry; its tables are written one row "
        "per line and hold the same characters as the text layer. Prilog 1 (the application form, page images) is not ingested.",
        "Kept as published: čl. 10 st. 10 cites 'članom 4. stav (3)', and čl. 4 has two paragraphs; čl. 4 st. 1 has a second sentence on a line of its own. "
        "In Prilog 2: čl. 2 st. 3 cites itself for the premium set in st. 2; čl. 3 has three unnumbered paragraphs, then (1) to (5), and its st. 3 cites "
        "the classification of 'stava (4)', which is the limit in time; the row Loša (1,8 ≤ Z < 2,7) covers the row Granična (2,4 ≤ Z < 2,7), and the "
        "matrix has no row for Granična; that matrix is headed 'Broj zadovoljenih limita' over classes of creditworthiness.",
        CHECKED,
    ],
    "claims": [
        issued("98/25", "24. 12. 2025", "čl. 59 st. 5"),
        PDF + ", Bosnian. The table of čl. 7 st. 2 is written one row per line. Forms RNPR and GIRN are not ingested.",
        "Kept as published: 'uz najavu aktiviranju mjera' (čl. 7 st. 2, phase II); 'stava (3) ovog član' (čl. 9 st. 4).",
        CHECKED,
    ],
    "fund": [
        issued("3/26", "16. 1. 2026", "čl. 51 st. 1", " Decision of the Government, 65th session, 14. 1. 2026. It ended the decision 96/18 of the same title "
               "(point X), not ingested."),
        PDF + ", Bosnian. The decision has points I to XI, cited as čl. I to čl. XI.",
        "Kept as published: point X is headed '(Stupanje na snagu)' and ends the earlier decision, point XI '(Objavljivanje)' and sets the entry into "
        "force; 'X te ranije_utvrđeni_procenat_premije_rizika' (point VIII st. 4).",
        CHECKED,
    ],
}
