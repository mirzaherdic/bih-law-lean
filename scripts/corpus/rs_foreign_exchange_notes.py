"""Notes of meta.json for the acts built by rs_foreign_exchange.py (MH-3147)."""

# Passages in quotation marks in the amending laws that do not stand in the present text, each for a known reason.
SUPERSEDED = [
    "107-24.zip: i kredita koje rezidenti odobravaju",            # words čl. 11 deletes
    "107-24.zip: VI - ", "107-24.zip: Inspektorat",               # the chapter title is in 'part'; a word čl. 19 replaces
    "Službenom glasniku Republike Srpske",                        # the entry into force of the amending laws
    "20-18.zip: 1. ovog člana i obezbjeđenja", "20-18.zip: 8. ovog zakona shodno",   # čl. 19d, replaced by 107/24 čl. 12
    "20-18.zip: i član 41a",                                      # čl. 60a tač. 24, deleted by 107/24 čl. 28
    "20-18.zip: 19. stav 8)", "20-18.zip: 2. ako ne izvještava", "20-18.zip: 1. i 4)",   # čl. 60b st. 1, 107/24 čl. 29
    "20-14.zip: 3. ovog člana mogu se vršiti",                    # čl. 7 st. 4, 107/24 čl. 4
    "20-14.zip: Plaćanje i prenos sredstava radi sticanja",       # čl. 15 st. 1, 107/24 čl. 7
    "20-14.zip: Plaćanje i naplaćivanje po kreditnim", "20-14.zip: 5. ovog člana, finansijski krediti",   # čl. 19, 107/24 čl. 11
    "20-14.zip: 3) izjavu rezidenta",                             # čl. 33a, replaced by 107/24 čl. 14
    "20-14.zip: 6. ako rezidenti, odnosno nerezidenti",           # čl. 60 tač. 6, 107/24 čl. 27
    "20-14.zip: (član 54.)", "20-14.zip: 41. stav 1.)",           # places named, in points deleted since
    "20-14.zip: Novčanom kaznom od 3.000 KM",                     # čl. 60b st. 1, 20/18 čl. 7
]

EXCERPT = ("Not a choice of chapters: the base text of 2003 (96/03) is on no reachable official site. Ingested are the articles whose "
           "present wording an official text gives whole. An article left out is a gap of the source, not of the law.")

LAW = [
    "INCOMPLETE TEXT. Zakon o deviznom poslovanju 96/03 (24. 11. 2003), as amended by 123/06, 92/09, 20/14, 20/18 and 107/24. No "
    "official copy of the law of 2003 was found (corpus/sources/rs--banking.md, MH-3147, says what was searched). Here are the articles "
    "whose wording in force an official text gives whole; čl. 1, 5, 6, 8, 12, 17, 20–23, 25–32, 34–39, 42, 43, 47, 49, 52, 55, 56 and "
    "61–66 are not in articles.jsonl (meta.json 'excerpt' 'left_out'). A missing article is a gap of the source, never an omission of "
    "the law: do not record a defect ('no rule on …') or a broken reference from it.",
    "Text of čl. 2, 3, 4, 7, 14, 15, 16, 18, 18a, 19, 19d, 24, 33, 33a, 33b, 33v, 40, 41, 44, 45, 46, 48, 50, 51, 59, 60, 60a, 60b, 66v and "
    "66g: the annex of the Government's bill that became 107/24 ('Prilog – Zakon o deviznom poslovanju (Tekst predloženih izmjena i "
    "dopuna ugrađen u tekst Zakona)'), on the National Assembly's site. It is a working text of the proposer, not a gazette page: "
    "scripts/corpus/rs_foreign_exchange.py checks that every passage 107/24, 20/18 and 20/14 inserted, and nothing later changed, stands in it, "
    "and čl. 7, 15, 19, 24, 59, 60, 60a and 60b were compared word by word with the amending laws that wrote them. Paragraphs of 2003 that no "
    "amending law repeats (most of čl. 2, čl. 3, 4, 14 st. 1, 16, 18, 40, 41 st. 1 and 2, 44, 48 st. 1, 50 st. 2 and 3) rest on the annex "
    "alone.",
    "Text of čl. 7a, 19a, 19b, 19v, 19g, 53, 53a, 57, 60v, 66a and 66b: 92/09; of čl. 9: 20/14; of čl. 41a: 20/18 (the laws as "
    "adopted, on the National Assembly's site). Čl. 57 has 20/14 čl. 10 applied. The web page of 92/09 lost the numbers of list items: "
    "those of čl. 7a and 60v were put back by order, in the form 60 and 60a have in the annex ('1.') and the form the act uses "
    "elsewhere ('1)').",
    "Deleted, kept as '(brisano)': čl. 10, 11 and 54 (107/24), 13 (20/14), 58 (20/18).",
    "Where the annex differs from the laws as adopted, the adopted law is followed: čl. 24 st. 6 'način otvaranja' (annex: 'način za "
    "otvaranje'); čl. 60 st. 1 tač. 22 'stav 2.' (annex: 'st. 2. i 3.', which no amending law says).",
    "As printed: čl. 41 st. 1 'u vrijednosti prelazi iznose' (a word is missing, probably 'koja'); čl. 60 st. 1 has no tač. 38 (107/24 čl. 27 "
    "announces 34 to 43 and prints none); čl. 59 and 60 end some points without a mark.",
    "In force: 107/24 (12. 12. 2024) from 20 December 2024, but čl. 19d, 33, 33a and 33b in this wording one year after publication, 12 "
    "December 2025 (107/24 čl. 31). Until the by-laws under čl. 19d and 33a apply, the earlier ones apply as far as they do not "
    "contradict the law (čl. 66v st. 3).",
    "The act numbers no paragraphs and cites them by position. Čl. 2 is one paragraph: it lists defined terms as points 1 to 17, and "
    "other articles cite it as 'član 2. tačka 12. podtačka c)'.",
    "Titles ('part', 'section') stand only on the article the annex prints them above; those of the articles between are not known from "
    "the texts found.",
    "Known of the missing articles: 123/06 deleted čl. 29 st. 2; 92/09 added to čl. 27 st. 1 'kao i izvršenja platnih transakcija u skladu sa "
    "ovim zakonom' and in čl. 61 replaced 60 by 60v. The penal provisions show the subject of some: čl. 8 (bringing in foreign currency "
    "earned abroad), 17 (short-term securities), 20 and 21 (insurance premiums), 22 (personal and physical transfers), 23 and 25 (holding "
    "foreign currency), 26 (transfer after all obligations are settled), 27 (secrecy), 30 (foreign exchange market), 35 and 36 (rates), 38 and "
    "39 (taking KM and foreign cash out), 42 (reporting).",
]

CASH = [
    "Broj 04/1-012-2-760/26 of 26 February 2026, the Government of RS, under Zakon o deviznom poslovanju čl. 22 st. 2, 38, 39 st. 2 and 41a; "
    "published 10 March 2026 (item 390), in force on the eighth day after publication, 18 March 2026. It repealed the decree of 2005 on "
    "carrying cash, 16/05, 15/07, 46/17 (čl. 14), which is not ingested.",
    "Text: the gazette page with its text layer, on the site of the RS Tax Administration (poreskaupravars.org, 'Прописи о девизном "
    "пословању'). The gazette's masthead, which the layer puts inside čl. 5 st. 2, is cut out; two lines broken inside a sentence (čl. 6 "
    "st. 1 tač. 5, čl. 7 st. 4) are joined; a Latin 'e' in 'евра' (čl. 10) is made Cyrillic.",
    "The forms (Прилог 1–4: declaration of accompanied and of unaccompanied cash, each with an additional sheet), an integral part of the "
    "decree (čl. 13 st. 1), are not ingested: their text layer does not keep the order of the fields. What they must contain is in čl. 13. "
    "Printed on them besides: a declaration that is wrong or incomplete, or cash not made available for control, counts as no "
    "declaration.",
]

ACCOUNTS = [
    "Broj 04/1-012-2-2407/15 of 29 October 2015, the Government of RS, under Zakon o deviznom poslovanju čl. 24 st. 2 and 6; published 10 "
    "November 2015 (item 1635), in force on the eighth day after publication. It repealed the decree of the same title 63/06, 31/12 "
    "(čl. 11).",
    "Not an official consolidated text. Applied: 66/16 (9. 8. 2016, in force on the eighth day after publication), 29/21 (5. 4. 2021, likewise) "
    "and 25/22 (24. 3. 2022, in force on the day after publication).",
    "29/21 prints tač. 13 of čl. 2 st. 1 on the line of tač. 12; here it has its own line. Čl. 7 st. 2 and 3 still name the Republički devizni "
    "inspektorat, whose control the law gave to the Poreska uprava (107/24).",
]

PAYMENTS = [
    "Broj 04/1-012-2-1136/15 of 4 June 2015, the Government of RS, under Zakon o deviznom poslovanju čl. 3 st. 2 and čl. 4 st. 4; published 12 "
    "June 2015 (item 756), in force on the eighth day after publication. It repealed the decision of 2004 on the same subject, 50/04, 16/07 "
    "(tač. XVII).",
    "The decision has points, not articles ('tačka III podtačka 1. ove odluke'): point III is 'čl. III', its podtačke are the paragraphs.",
    "Tač. XV still names the Republički devizni inspektorat, whose control the law gave to the Poreska uprava (107/24).",
]

REPORTS = [
    "Broj 06/1.01/0304-020-7/2025 of 25 December 2025, the director of the Tax Administration with the consent of the minister of finance, "
    "under Zakon o deviznom poslovanju čl. 19d st. 3; published 22 January 2026, in force on the day after publication. It repealed the "
    "rulebook 84/14, 42/18 (čl. 12).",
    "The two forms of čl. 6 (Образац 1 on borrowing, Образац 2 on lending abroad) and their instructions on pages 11–13 of the issue are not "
    "ingested: tables and rules for filling in their columns.",
]
