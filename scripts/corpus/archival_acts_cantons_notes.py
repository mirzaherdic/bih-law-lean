"""Notes and text repairs of the acts archival_acts_cantons.py builds (MH-2113). Python 3 standard library only."""

# lines the page's layout breaks inside one paragraph or title
POSAVINA_CHANGES = [
    ("DIO DRUGI - ZAŠTITA REGISTRATURNOG\nMATERIJALA I", "DIO DRUGI - ZAŠTITA REGISTRATURNOG MATERIJALA I"),
    ("DIO ČETVRTI - NADZOR NAD PROVEDBOM\nZAKONA", "DIO ČETVRTI - NADZOR NAD PROVEDBOM ZAKONA"),
    ("PRIJELAZNE I ZAVRS'NE\nODREDBE", "PRIJELAZNE I ZAVRS'NE ODREDBE"),
    ("(u daljnjem tekstu:\nLista kategorija)", "(u daljnjem tekstu: Lista kategorija)"),
    ("kulturnopovijesnog", "kulturno-povijesnog"),
]

ZAPADNA_HERCEGOVINA = [
    "Law of the Assembly of Županija Zapadnohercegovačka, Broj: 01-02-2-XXVI-666/26 of 10. 6. 2026, item 521 of issue 14/26, pp. 852-861; in force on the eighth day after publication (čl. 54), 18. 6. 2026. "
    "It ended the Zakon o arhivskoj građi 18/99 and 9/06 (čl. 53).",
    "No earlier day of application: čl. 54 names none. The words 'a primjenjivati će se od 1. lipnja 2026.godine' on p. 852 belong to the act printed before it (its čl. 37, the police pay law).",
    "Text: the gazette's pages on the site of the canton's Ministry of Justice (mpiuzzh.gov.ba, 'Zakoni'), drawn as vector outlines with almost no text layer. Rendered (render_outlines.py) and transcribed by hand "
    "(scripts/corpus/transcribed/zzh-zakon-o-arhivskoj-djelatnosti-14-26.txt). The number of glyphs in each of the law's printed lines was compared with the transcription: they agree line by line to within two, "
    "with nothing left over. That finds a missing or added word, not a misread letter. The title of chapter V is in the text layer only.",
    "Kept as printed: 'registratorsku' (čl. 8), 'tijelo koji' (čl. 12, 40), 'obvezni su da … odabrati' (čl. 13), 'evidencije koju' (čl. 15), 's zakonom' (čl. 17), 'će bit određen' (čl. 24), 'i traži' (čl. 32), 'mora ima' (čl. 42), "
    "'odgovorna osoba stvaratelj i imatelj' (čl. 44 st. 2), the unclosed '(članak 11. stavak (3);' (čl. 47 st. 2 c)), the unclosed quotation marks of čl. 48 g) and 53.",
    "čl. 2 a) has sub-items 1) to 4). čl. 39 st. 2 cites 'članka 37. stavak (1)', though čl. 37 numbers no paragraph.",
    "Form of the archive: čl. 34 st. 2 makes the Arhiv 'samostalna upravna organizacija, koju osniva Županija', although čl. 2 b) defines an archive as a 'pravna osoba'.",
    "Amendment check (2026-12-26): the Ministry's list of the canton's laws gives the law with 14/26 alone. The gazette's issues of the last 365 days are for subscribers and were not read.",
]

POSAVINA = [
    "Law of the Assembly of Županija Posavska, Broj: 01-11-65/22 of 20. 6. 2022, issue 9/22 of 21. 6. 2022; in force on the day after publication (čl. 48), 22. 6. 2022. It names no earlier law.",
    "Text: the text layer of the whole issue ('2022/Narodne novine ŽP br. 9_ .pdf' in the Government's Proton Drive share of the gazette). Its font mapping gives 'ţ', 'ĉ', 'Ċ' for 'ž', 'č', 'đ', put right; article titles, "
    "which the layer runs into the text, are set apart; lines the page breaks inside a title or item are joined.",
    "Kept as the layer has them: 'i1i posjedu' (čl. 6), 'ih' for 'ili' (čl. 7 st. 2 and 3), 'Registaturni' (čl. 8), 'registratumi' (čl. 32), 'pa prethodno' (čl. 29), 'ce' (čl. 45), 'ZAVRS'NE', and čl. 34 st. 1, which begins without its 'O'.",
    "čl. 29 has a second, unnumbered paragraph. čl. 16 is headed 'Član'. čl. 44 to 46 have no titles.",
    "Form of the archive: the law names none. Ch. III (čl. 32 to 42) lists the tasks of the Županijski arhiv; čl. 37 speaks of its 'službenik', čl. 47 of its 'ravnatelj'; no article founds it.",
    "Amendment check (2026-12-26): the gazette's registers of 2022 to 2025 name no act amending or repealing the law, and the text of issues 1/26 to 15/26 only cites it with 9/22. Issues after 15/26 were not in the share.",
    "Bylaws the register of 2023 names, not ingested: rulebooks on the selection of archival material, on its handover between administration bodies and the Županijski arhiv, and on keeping periods and conditions outside it.",
]

KANTON_10 = [
    "Law of the Assembly of Hercegbosanska županija, Broj: 01-02-32.2/26 of 7. 8. 2026, issue 10/26 of 18. 8. 2026, pp. 1057-1065; in force on the eighth day after publication (čl. 52), 26. 8. 2026. It names no earlier law.",
    "Text: the gazette's pages posted by the Cantonal Court in Livno, page images with no text layer (662 x 936 pixels a page). The transcription (scripts/corpus/transcribed/hbz-zakon-o-arhivskoj-gradji-10-26.txt) was "
    "made from the text of the Government's draft of May 2026 (vladahbz.com), set by hand to what each page prints: the law adds čl. 4, čl. 17 st. 3, čl. 32 st. 2, items in čl. 34, 36 and 48 and parts of čl. 50 and 51, and numbers the articles after čl. 3 one higher.",
    "Kept as printed: 'e- dokumente', 'e- dokumenta' (čl. 3, 4), 'ih' for 'ili' (čl. 8), 'Registaturni' (čl. 9), 'gradonačelnik' (čl. 10), 'čijim.je' (čl. 24), 'pa prethodno' (čl. 30), item 'đ)' after 'c)' (čl. 36), "
    "'pređa' (čl. 48 l)), 'stavak (l)' with the letter l (čl. 48 h)), '28' without a stop (čl. 50), no stop at the end of čl. 52.",
    "Form of the archive: čl. 35 st. 1 lets the Arhiv begin work 'kao županijska uprava'; its seat is Livno (čl. 33 st. 2). čl. 51 st. 2 puts its staff rulebook under the civil service law.",
    "Amendment check (2026-12-26): the court's list of the canton's laws, whose newest entry is of 5. 10. 2026, names no act amending the law. The gazette's 2026 issues are for subscribers and were not read.",
]
