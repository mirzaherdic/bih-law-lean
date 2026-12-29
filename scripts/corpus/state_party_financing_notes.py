"""Notes for meta.json of the acts built by state_party_financing.py (MH-2867)."""
UNCHECKED = ("issues that list no act and whose PDF was not conclusive: 2013: 016; 2014: 091; 2015: 015 047 049 064 066; 2016: 027 050 "
             "073; 2017: 031 061 063 065; 2018: 073; 2019: 018 031 047 049 051 057 058 067 071; 2020: 003 005 009 011 019 037 042 050; "
             "2021: 037 055 072; 2022: 002 007 009 020 032 034 036 048 052 058 061 063 088; 2023: 033 067 069 073 089; 2024: 001 030 045 "
             "076; 2025: 019 027 055 061 080; 2026: 001 005")
SEARCH = ("Act lists of Službeni glasnik BiH 2008–2026 (gazette_toc.py, titles with 'političkih stranaka', 'političke stranke', "
          "'finansijskih izvještaja', 'izborne kampanje', 'nezavisnih kandidata', 'finansiranj', read 2026-12-29): {} (" + UNCHECKED + ").")
GAZETTE = "Text: the act page of Službeni glasnik BiH {} on sluzbenilist.ba (free HTML, Bosnian edition)."
CHECKED = ("Compared word for word, in both directions, with the Bosnian text in the free PDF of the issue ({}) on sluzbenilist.ba "
           "(2026-12-29): {}.")
CYRILLIC = "Kept as published: single Cyrillic letters inside the Latin text ({})."
FORMS = "The printed forms ({}) are images after the signature; they are not ingested."

LAW = [
    "Law of the Parliamentary Assembly of BiH (Broj 01,02-1-28/12, 16. novembra 2012.); čl. 21 ended the law of the same title "
    "22/00, 102/09, 54/10. Not an official consolidated text.",
    GAZETTE.format("95/12") + " Its amending law 41/16 (act page, the same site) is applied by hand.",
    CHECKED.format("95/12, 41/16", "nothing differs in either law"),
    "41/16 read so: in čl. 3 st. 1 tač. g is deleted and item f) keeps its comma; čl. 11, 19 and 20 print their first paragraph without "
    "a number, 41/16 calls it 'stav (1)' and adds a paragraph '(2)'; in čl. 9 st. 2 and čl. 19 tač. c 41/16 deletes the words on banks with "
    "more than 25% of state capital, so the ban on loans covers every bank.",
    "41/16 čl. 1 replaces 'članom 10.' by 'članom 7.' in čl. 3 st. 1 tač. e.",
    "Kept as published: čl. 7 st. 4 'iz stava 3. ovog člana' and 'Centralnoj izbornoj komisiji Bosne i Hercegovini'; čl. 10 st. 1 "
    "'Služba ze reviziju'; čl. 8 st. 2 and 3 'iz stava (1) tačke a)', 'tačke i)'.",
    SEARCH.format("no act amending the law but 41/16"),
]
REPORTS = [
    "Rulebook of the Central Election Commission of BiH (17. sjednica, 26. 2. 2026; Broj 03-02-2-333-1/26) under čl. 12 st. 4 of the Zakon o "
    "finansiranju političkih stranaka and čl. 15.2 st. 1 of the Izborni zakon; in force on the day it was adopted (čl. 40), before it "
    "was published. It replaced the rulebooks 96/13, 89/16, 5/22, 31/24 (annual reports) and 31/24 (election reports) (čl. 39).",
    GAZETTE.format("19/26"),
    "The page leaves out the line 'Član 14.' above the title '(Teritorijalna organizacija političke stranke)'; supplied from the "
    "Commission's own copy (izbori.ba, a scan, p. 7), which prints it.",
    "The lists of forms in čl. 5, 9 and 10 are printed as tables of two columns; each row is one line, its cells joined by ' | '. "
    "The act page puts 'Obrazac 2' and 'Obrazac 2.1.' one row too high in čl. 5 and 9; corrected from the PDF of the issue (accounts: Obrazac 2, cash "
    "desk: Obrazac 2.1., as in čl. 15 and 16).",
    CHECKED.format("19/26", "nothing else differs"),
    CYRILLIC.format("the item 'а)' of čl. 5 and 9, 'о prometu' in čl. 7 and 36, 'Članarinе' in čl. 17"),
    "Kept as published: 'Rashodi političke strane' (čl. 5, 9); 'lice koja je odgovorno' (čl. 12 st. 1).",
    FORMS.format("Obrazac 1 to 5.2"),
    SEARCH.format("no act amending it"),
]
CANDIDATES = [
    "Rulebook of the Central Election Commission of BiH (29. sjednica, 6. 5. 2026; Broj 05-01-02-2-714-1/26) under čl. 15.2 st. 1 of the "
    "Izborni zakon; in force on the day it was adopted (čl. 31), a day before it was published. It replaced the rulebook 31/24 (čl. 30).",
    GAZETTE.format("32/26"),
    CHECKED.format("32/26", "the page leaves out the line 'ukupan iznos … u KM' under items b) to f) of čl. 13 st. 1 and prints 'FBiH' for "
                   "'Federacije BiH' in čl. 31; both corrected from the PDF; nothing else differs"),
    CYRILLIC.format("'о prometu' in čl. 3 and 28"),
    "Kept as published: čl. 7 st. 1 tač. e, where the form's name stands inside the item ('koje nezavisni kandidat, Obrazac N3.3. nije imao "
    "obavezu platiti'); 'Obrascu 3.6.' for N3.6 (čl. 13).",
    FORMS.format("Obrazac N1 to N5.2"),
    SEARCH.format("no act amending it"),
]
ACCOUNT = [
    "Instruction of the Central Election Commission of BiH: 'Prečišćeni tekst' established ('utvrdila') by the Central Election Commission of BiH "
    "(29. sjednica, 6. 5. 2026; Broj 05-1-02-2-726-1/26) from the Uputstvo 31/24 and its amendment 05-1-02-2-725-1/26, both named in čl. 7.",
    GAZETTE.format("32/26"),
    "The amendment (its own act page, 32/26) was compared with this text: čl. 5 st. 4 and 5 and čl. 6 st. 2 to 4 carry its changes. It "
    "entered into force on the day it was adopted, 6. 5. 2026 (its čl. 3); the consolidated text has no such article.",
    CHECKED.format("32/26", "nothing differs"),
    CYRILLIC.format("'о prometu' in čl. 5 st. 3"),
    "Kept as published: čl. 4 'pojedini kandidat političke stranke' in an article on lists of independent candidates.",
    SEARCH.format("the earlier instruction 5/22 with 27/22, then 31/24 and 32/26; nothing later"),
]
PROGRAMME = [
    "Instruction of the Central Election Commission of BiH (29. sjednica, 6. 5. 2026; Broj 05-1-02-2-724-1/26) under čl. 2.9 st. 1 tač. 2 of the "
    "Izborni zakon and čl. 4 st. 1 of the Zakon o finansiranju političkih stranaka; in force on the day it was adopted (čl. 8), a day before "
    "it was published. It replaced the Uputstvo 5/22 (čl. 7).",
    GAZETTE.format("32/26"),
    CHECKED.format("32/26", "nothing differs"),
    SEARCH.format("no act amending it"),
]
AUDIT = [
    "Rulebook of the Central Election Commission of BiH (80. sjednica, 13. 11. 2008; Broj 01-07-6-3561/08), in force on the day it was adopted "
    "(čl. 22). Not an official consolidated text.",
    "Text: the Commission's own copy on izbori.ba (PDF with a text layer), which its list of by-laws gives as 103/08. The gazette page of "
    "103/08 was not read (sluzbenilist.ba lists the title only). The amending rulebooks 5/22 and 39/25 are read from their act "
    "pages on sluzbenilist.ba and applied by hand.",
    CHECKED.format("5/22, 39/25", "nothing differs in the amending rulebooks"),
    "Checked: the changes of 5/22 to čl. 2 to 5a, 11, 12, 18 and 19 against the Commission's unofficial consolidated text of 2022 (izbori.ba, a scan "
    "'za internu upotrebu', read from renderings); the same reading.",
    "5/22 and the text: it quotes 'stav (1)' of čl. 2, which has one unnumbered paragraph; it quotes 'Zakona o finansiranju političkih "
    "stranaka' where čl. 12 st. 5 and čl. 18 st. 5 print 'finasiranju političkih stanaka', and its wording is used; its full stop inside "
    "the quoted words is not doubled. The chapter it adds is titled 'IIa', without 'POGLAVLJE'. Čl. 15 is deleted.",
    "Čl. 19 st. 1 (čl. 15 st. 1 of the law) and čl. 20 st. 2 (čl. 13 st. 5) cite the law of 2012; the gazette lists show no change of "
    "čl. 3 st. 1, which still names the rulebooks replaced by 19/26.",
    "Kept as published: 'POGLAVLJE V.' twice; 'političke stranake', 'stanaka', 'predhodni', 'strandardi', 'Obavjest'; čl. 5a st. 4 'istog člana'.",
    SEARCH.format("5/22 and 39/25 as its only amendments"),
]
