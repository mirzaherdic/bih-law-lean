"""Reading notes on the FBiH Zakon o policijskim službenicima for its meta.json (fbih_police_officers.py, MH-977)."""

NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 27/05 (4. 5. 2005; in force the day after, čl. 137: "
    "5. 5. 2005), with 70/08 (5. 11. 2008; in force on the eighth day, 13. 11. 2008), 44/11 (20. 7. 2011; in force the day after, "
    "21. 7. 2011) and 13/18 (21. 2. 2018; in force on the eighth day, 1. 3. 2018). It applies to the police officers of the Federal Police "
    "Administration (čl. 2 st. 1) and, as far as their own laws say so, of other federal bodies (čl. 2 st. 2); each canton has its own law.",
    "Not consolidated: no official consolidated text found. The base is 27/05 with the three amending laws applied by "
    "scripts/corpus/amend.py. The Croatian edition of 27/05 (17hrv.pdf) was read where the Bosnian one left a doubt.",
    "Amendment check (gazette_toc.py --match 'POLICIJSKIH? SLUZBENI' --match 'POLICIJSKIM SLUZBENI', act lists of Službene novine "
    "Federacije BiH 2005–2026 on sluzbenilist.ba, read 2026-12-23): the four laws above and the pay law 45/10, no later amending act. Six "
    "issues list no act (72/12, 90/18, 59/19, 61/19, 4/22, 5/22). The register of laws of 2005–2018 lists the same four.",
    "Pay: 44/11 čl. 6 deletes čl. 84–88 and 91–96 ('(brisano)'); čl. 89 (paid leave) and čl. 90 (overtime) stay. Pay is governed by the "
    "Zakon o plaćama i naknadama policijskih službenika FBiH 45/10 (in the corpus), whose čl. 40 ended the pay provisions of this law "
    "that it regulates differently: weigh it before relying on čl. 89, 90, 99 st. 5, 112 or 127 here. čl. 130 still calls for a "
    "regulation under the deleted čl. 95.",
    "70/08 čl. 8 replaces 'Odjel za unutrašnju kontrolu' by 'Jedinica za profesionalne standarde' in čl. 32, 108 and 111 (čl. 2 of 70/08 in čl. 9 "
    "st. 3) only: čl. 116 st. 1 and 2 and čl. 136 st. 2 keep the old name.",
    "References the amendments left behind, kept as printed. 70/08 čl. 13 inserts čl. 75 st. 2 and renumbers the rest, but čl. 74 st. 3 still "
    "cites 'člana 75. stav 2. tačke 2. i 3.' and čl. 76 st. 1 'člana 75. stav 2. tačka 1.' (now st. 3), and čl. 131 'član 75. stav 5.' (now st. 7). "
    "70/08 čl. 24 inserts čl. 114 st. 2 (discretionary suspension), while st. 3, 4 and 6 still cite st. 1 only. 44/11 čl. 2 rewrites čl. 33; "
    "čl. 132 still cites its st. 2 for the rules on processing data (now st. 3).",
    "Kept as printed: čl. 68 st. 4 'iz stava 3. ovog člana ovog Zakona' (44/11 čl. 4 only raised the number; the organs meant are listed in čl. 2 "
    "st. 2); čl. 66 st. 2 'Upućivanje … moguć' (70/08 changed the noun only); čl. 131 'član 128°. stav 5.' (čl. 128a; the Croatian edition "
    "prints 128a), a full stop inside its list; the opening quotation mark of čl. 128a st. 1; 'odostavljanju', 'opravomoćnim' (čl. 33b), "
    "'Obrda' (heading of čl. 33d), 'mišljenu' (čl. 105), 'organizicione' (čl. 2); both 'suspendovan' and 'suspendiran'.",
    "Paragraph numbers: 70/08 čl. 18 adds st. 2 to čl. 90, whose first paragraph stays unnumbered; new paragraphs printed without a number in the "
    "amending act carry the number their place gives them. 44/11 čl. 7 writes čl. 128a anew without a title; 'ovog zakona' in its st. 1 and 5 "
    "is the amending law 44/11, so its six months ended on 21. 1. 2012. 'Ovog Zakona' in čl. 133 st. 3 stands in a text written by 70/08 čl. 28.",
]
