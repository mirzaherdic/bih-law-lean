"""Notes for the meta.json of the acts of state_witnesses.py (MH-2821)."""
CHECKED = ("Amendment check (MH-2821, 2026-12-29): the act lists of Službeni glasnik BiH 2003–2026 (gazette_toc.py, titles with 'SVJEDOK', "
           "'SVEDOK', 'USTUPANJU PREDMETA') show {}. Issues whose page lists no act and whose PDF edition is not conclusive stay unchecked; "
           "corpus/sources/state--criminal-law.md names them. ")
COPY = "Copies of the Prosecutor's Office of BiH (tuzilastvobih.gov.ba, 'Zakoni'), retyped or pasted, not gazette pages. "

WITNESSES_NOTES = [
    COPY + "Not an official consolidated text: 21/03, the law of the Parliamentary Assembly, with 61/04 and its correction 55/05 applied. "
    "61/04 čl. 1 amends the text of 21/03.",
    "3/03 is the same law as enacted by the High Representative's decision 102/03 'na privremenoj osnovi, sve dok' the Parliamentary Assembly "
    "adopts it. Compared word for word (state_witnesses.py --compare): 21/03 changes only capital letters ('tužitelj', 'zakon'), 'čl.' for "
    "'člana' and single words ('saglasnost' for 'suglasnost'), no rule. 21/03 was published on 24. 7. 2003 and keeps čl. 27 of 3/03: the law "
    "enters into force on 1. 3. 2003, before its own publication.",
    "Compared word for word with the Prosecutor's unofficial consolidated text ('PREČIŠĆENI, NEZVANIČNI TEKST', 3/03, 21/03, 61/04, 55/05), "
    "which stands on 3/03. Apart from those words of 3/03, commas and slips it differs in one place: čl. 19 st. 3 (below).",
    "Readings of 61/04. Čl. 9 st. 2 replaces the words 'uvijek imati na umu' of čl. 12 st. 8, which the text does not have ('uvijek voditi "
    "računa'): read as 'voditi računa' without 'uvijek', as the unofficial text does. Čl. 15 st. 3 puts words before 'neće se lično "
    "pojaviti'; the text has 'se neće lično pojaviti', and the words stand after 'se', as in the unofficial text. Čl. 15 st. 5 replaces 'vijeće' in "
    "čl. 19 st. 3: applied to both places where the word stands; the unofficial text keeps the second ('koje vijeće smatra neophodnim'). "
    "Čl. 16 st. 1 and čl. 17 st. 2 are applied to the word in its case form ('vijeća', 'Sudiji odnosno vijeću'). Čl. 13 st. 3 cites 'vijeće' in a small "
    "letter: 'Nadležno vijeće'. Čl. 11 st. 2 leaves 'Prijedlog mora', the capital letter added.",
    "Not changed by 61/04, though the panel is gone elsewhere: čl. 16 st. 2 tač. b ('dostavljena vijeću'). Čl. 19 of 61/04 replaces čl. 23 "
    "without a title; the title of 21/03 is kept, as in the unofficial text. The new čl. 5a and 24a have none; 61/04 places čl. 5a in "
    "GLAVA II, before čl. 6.",
    "Kept as printed: 'Utvrđivanje potrebe saslušanjem' (title of čl. 16), 'optužnom' (čl. 10 st. 2; 61/04 cites 'Optuženom'), 'bez "
    "odagađanja' (čl. 16 st. 3), 'Sud osigura' (čl. 20 st. 4, left by the deletion of 'preduzima mjere da se'). 'sta tus' in 61/04 is read "
    "as 'status'.",
    CHECKED.format("3/03, 21/03, 61/04 (amendment) and 55/05 (correction), and no later act on this law"),
]
PROGRAMME_NOTES = [
    "The text of parlament.ba (law 651), the same word for word as the gazette page 36/14 of 12. 5. 2014 (Bosnian edition) that the "
    "Prosecutor's Office of BiH posts; the build stops if they differ. No amendment.",
    "There is no čl. 26: the law goes from čl. 25 to čl. 27 in both texts. Čl. 16 st. 2 cites 'člana 2. st. (1), (2) i (3)', but čl. 2 is a list a) to g) "
    "without paragraphs; the paragraphs meant are probably those of čl. 3. Both kept as published.",
    "Čl. 27 repeals the earlier Zakon o programu zaštite svjedoka u Bosni i Hercegovini (29/04), which is not ingested: "
    "it no longer applies, and its text was not looked for.",
    CHECKED.format("29/04 (the repealed law), 36/14, and no amendment; the Council of Ministers still changed the Commission's members under "
                   "this law in 56/26 (7. 8. 2026)"),
]
TRANSFER_NOTES = [
    COPY + "Not an official consolidated text: 61/04 with 46/06 and 53/06 applied. 46/06 is the law enacted by the High Representative's "
    "decision 16/06; 76/06 is the Parliamentary Assembly's law adopting it without changes, so it has no edit.",
    "The result agrees word for word with the Prosecutor's unofficial consolidated text (61/04, 46/06, 53/06, 76/06), apart from one "
    "missing space and the name of the gazette in čl. 10.",
    "53/06 calls the law 'Zakon o ustupanju predmeta od Međunarodnog krivičnog suda …', without 'strane'; it cites 61/04 and means this law. "
    "The folder's name shortens the title. Kept as printed: 'pravosnažnom odlukama' (title of čl. 4), 'Pravilom 71. Statuta i Pravilnika' (čl. 5 st. 1).",
    CHECKED.format("61/04, 46/06, 53/06 and 76/06, and no later act on this law"),
]
