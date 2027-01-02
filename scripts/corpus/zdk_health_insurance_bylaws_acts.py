"""The files, acts and notes of zdk_health_insurance_bylaws.py (MH-3398)."""


def _issue(ident, name, date, masthead, sha256):
    return {"id": ident, "name": f"slzdk-{name}-bs", "date": date, "masthead": masthead, "sha256": sha256}


ISSUES = {
    "4/05": _issue(7032, "04-2005", "2005-04-14", "Godina X - Broj 4 ZENICA, Četvrtak 14. 04. 2005.", "d79f38407bbd542161b39fd19a8ebb8c695ba5c94bdac16eb622708b5fe446cd"),
    "13/08": _issue(7149, "13-2008", "2008-11-24", "Godina XIII - Broj 13 ZENICA, ponedjeljak, 24.11.2008.", "0d15f0cbe3e078ca62adae414657aef30a2ada49da2cb57d52186c09bb63e05f"),
    "13/17": _issue(7443, "13-2017", "2017-11-30", "Godina XXII - Broj 13 ZENICA, četvrtak, 30.11.2017.god.", "a47ac6b01b994f12d1e1c517bb1bd193bd16793f29198a8e74542a1b7d14b1ce"),
    "8/18": _issue(7465, "08-2018", "2018-06-07", "Godina XXIII - Broj 8 ZENICA, četvrtak, 07.06.2018.god.", "7bb7dabbb55bc1bd208915754e66e8ddb0bb103d9ab0423c86e0a4d466f9823d"),
    "4/19": _issue(7495, "04-2019", "2019-04-30", "Godina XXIV - Broj 4 ZENICA, utorak, 30.04.2019.god.", "4d557ecc69c19411bb63657f5d632ce563e2dc6a79a331ce2b7175120da8d4e2"),
    "15/22": _issue(7657, "15-2022", "2022-08-12", "Godina XXVII - Broj 15 ZENICA, petak, 12.08.2022.god.", "3a6a59e25909795e82646ede8b0147c5686852ba07451c5d50e6021d5cf1cdc3"),
    "16/22": _issue(7659, "16-2022", "2022-08-26", "Godina XXVII - Broj 16 ZENICA, petak, 26.08.2022.god.", "edf6ea42f258eb739b6081c47e11f036739e6f1c70da06352282edc049cac72a"),
    "16/23": _issue(7713, "16-2023", "2023-10-25", "Godina XXVIII - Broj 16 ZENICA, srijeda, 25.10.2023.god.", "5c08e28ea8a48523ccc0cb6082971f98e7a1672fd58c58bf3c3bc6564dd63477"),
    "1/25": _issue(7779, "01-2025", "2025-01-20", "Godina XXX - Broj 1 ZENICA, ponedjeljak, 20.01.2025.god.", "d1e6433163424d5cb2add30284d9fddfd600cc2fd886688304885a790aaee7f0"),
    "4/25": _issue(7785, "04-2025", "2025-03-24", "Godina XXX - Broj 4 ZENICA, ponedjeljak, 24.03.2025.god.", "f69728c2117345866b88c7c4167fb5e4dc2a0eb115f23c177cc234e56966441f"),
    "1/26": _issue(7832, "01-2026", "2026-01-09", "Godina XXXI - Broj 1 ZENICA, petak, 09.01.2026.god.", "a6b3ccb8dadbd31cbdc9ff89476fa3841e42483e6ca31a7f764e5b23219db6d6"),
    "7/26": _issue(7846, "07-2026", "2026-03-18", "Godina XXXI - Broj 7 ZENICA, srijeda, 18.03.2026.god.", "4cb1778121ec559d29f7d6cbe4dafb225a67156c1d6948da639a56902be55d7c"),
}
SITE_FILES = {   # the sick-pay rulebook: number -> path on the institute's site, SHA-256
    "01-100-23-189/25": ("images/ZZOZEDOdocuments/Pravilnik o refundaciji naknade plate za vrijeme privremene sprijecenosti za rad na teret sredstava Zavoda zdravstvenog osiguranja Zenicko-dobojskog kantona.pdf",
        "0ffb92e75cf2f32d445b4227360ce65231f492c80fe10305c8a54f357b8c62e7"),
    "01-100-24-202/25": ("images/ZZOZEDOdocuments/Odluka o izmjeni Pravilnika o refundaciji naknade plate za vrijeme privremene sprijecenosti za rad na teret sredstava Zavoda zdravstvenog osiguranja Zenicko-dobojskog kantona.pdf",
        "82c29acad47839dedda90f95ea269514b8e7e69d3e687fa7f35e314f1c9e8cca"),
    "01-100-45-354/25": ("images/ZZOZEDOdocuments/Odluka o izmjeni i dopuni Pravilnika o refundaciji naknade plate za vrijeme privremene sprijecenosti za rad.PDF",
        "a74a787de09958d3dc6c59e9cd7c64b03e2db4a3b036a306edc9e996ebdc977a"),
    "01-100-64-564/26": ("images/ZZOZEDOdocuments/Odluka o izmjeni Pravilnika o ref naknade plate za vrijeme privremene sprijecenosti za rad 01 100 64 564 26.PDF",
        "b071603ecf24d057b53e24944cc5e97781faeda1a6fff3ccf00e6065aa5e2082"),
    "01-100-65-576/26": ("images/ZZOZEDOdocuments/Odluka o izmjeni Pravilnika o refundaciji naknade plate 1.pdf",
        "353a21499f3f9308da1dea6fa0ccf2a8179776e5db1d6b82396d1d9703fa6dce"),
    "01-100-73-617/26": ("images/ZZOZEDOdocuments/Pravilnik o refundaciji 01 100 73 61726.PDF",
        "e1a4e0f387287bf94a68345eda35856dc7d1b0668d1f5434fb2fa7e736e7d43f"),
    "01-100-81-669/26": ("images/ZZOZEDOdocuments/Odluka Upravnog odbora refundacije plata nova 20261712.pdf",
        "eb3e409123bfbbfa099ee49b9248e47495ddbaa30fa1abe70b55047d7dbe3a38"),
}
CHECK = ("Amendment check (MH-3398, 2027-01-02): the text of the Bosnian issues of 2007 to 30/26, the last on zdk.ba, was searched for acts that amend, correct, "
         "interpret or repeal this one; only those named here were found. Not read: ten issues of 2007 (1-5, 7-10 and 14), which are scans.")
ACTS = {}


def _act(slug, title, count, pages, notes, **more):
    """`pages`: issue -> first and last PDF page; the first issue is the act's own."""
    ACTS[slug] = {"title": title, "count": count, "pages": pages, "notes": notes, **({"issue": next(iter(pages))} if pages else {}), **more}


_act("odluka-o-neposrednom-ucescu-osiguranih-lica-u-troskovima-koriscenja-zdravstvene-zastite",
     "Odluka o neposrednom učešću osiguranih lica u troškovima korišćenja zdravstvene zaštite", 24,
     {"4/05": (34, 39), "13/08": (34, 34), "13/17": (138, 139)},
     ["Original text: 4/05 (14. 4. 2005), item 61, pp. 102-107. Adopted by the Assembly at its 27th session on 4. 3. 2005 (Broj: 01-37-6241/05 of 10. 3. 2005) under čl. 37 st. 1 "
      "tač. f) of the canton's Constitution and čl. 80 st. 1 tač. 13 of the FBiH law on health insurance. In force on the eighth day after publication.",
      "No official consolidated text. Applied here: 13/08 (24. 11. 2008, item 461, p. 516; Assembly, 16. 10. 2008, Broj: 01-37-32461/08) and 13/17 (30. 11. 2017, item 452, pp. 1860-1861; "
      "Assembly, 29. 11. 2017, Broj: 01-37-16349/17), both in force on the eighth day after publication.",
      "13/08 quotes the words replaced in čl. 6 st. 1 tač. 14 with a capital ('Certifikatom'); the decision prints 'certifikatom'. It prints '40 %' in three places and '40%' in čl. 7 tač. 12. "
      "In čl. 7 tač. 5 and čl. 8 st. 1 tač. 4 the '60 %' replaced is that of civilian war victims, the only 60% there; military invalids had 40% already.",
      "Articles 1a to 1d (13/17) number their paragraphs; the other articles do not and the decision cites them by position. Čl. 1d st. (2) cites the premium 'iz člana 2. ove Odluke', though čl. 1a to 1c "
      "regulate the premium; čl. 1a st. (1) cites 'usluge iz stava 3. ovog člana'.",
      "Kept as printed: 'očiju' without 'ultrazvuk' (čl. 2 tač. 7; the Croatian text has 'ultrazvuk očiju'), 'konstrastom' (tač. 29), 'implatanata' (tač. 46), 'propisa o liječenju o inostranstvu' (tač. 50), "
      "the semicolon after the heading of tač. 18; čl. 3 tač. 22 ends with a full stop, though tač. 23 and 24 follow.",
      "The institute's programmes of work of 2010-2014 planned a new decision; none was found, and acts of 2026 (21/26, 28/26) still cite this one."],
     scan=True, by_position=True)

_act("pravilnik-o-refundaciji-naknade-plate-za-vrijeme-privremene-sprijecenosti-za-rad",
     "Pravilnik o refundaciji naknade plate za vrijeme privremene spriječenosti za rad na teret sredstava Zavoda zdravstvenog osiguranja Zeničko-dobojskog kantona", 18, {},
     ["Base: the consolidated text of the institute's governing board, broj 01-100-23-189/25 of 8. 1. 2025 (čl. 17 lists the rulebook 01-100-16-171/20 of 23. 3. 2020 and its nine changes). "
      "Not in the gazette: no issue of 2007 to 30/26 prints the rulebook, the consolidated text or any change; the text comes from the scans on the institute's site.",
      "Changes applied, all by the governing board: 01-100-45-354/25 of 11. 11. 2025; 01-100-64-564/26 of 13. 5. 2026; 01-100-73-617/26 of 2. 9. 2026; 01-100-81-669/26 of 11. 12. 2026 "
      "(in force on adoption, applied from 1. 1. 2027). Two more change no article: 01-100-24-202/25 of 20. 1. 2025 (deletes 'stav (2)' in the preamble) and 01-100-65-576/26 of 25. 5. 2026 "
      "(the change of 13. 5. 2026 applies from 1. 7. 2026).",
      "The paragraph numbers of čl. 6 st. (1) and čl. 10 st. (5) are added from the introductory words of the changes, which quote the text without them.",
      "The FBiH Constitutional Court found čl. 4, 5, 7-10 and 16 of the rulebook as it stood in 2020 constitutional (judgment of 15. 9. 2022, 19/22, item 595, p. 1651).",
      "After the changes: čl. 7 and čl. 8 st. (2) cap the refund at 1.400 KM, where the text of 2025 had the canton's average net pay; čl. 4 st. (5) still refers to a separate decision on the adjustment of the base. "
      "Čl. 7 st. (3) cites 'stava (2) ovog člana'. The limitation rule of čl. 12 st. (2) and the rule on debts paid later (čl. 6 st. (5) and (6)) are deleted. "
      "Čl. 10 st. (1) cites 'članom (4) stav (4)'.",
      "Kept as printed: 'odnosono' (čl. 1), 'lica koja samostalnu obavljaju' (čl. 2), 'Pravilnik o postupku' for the instrumental (čl. 3 st. (1)), 'Upravni odbora' (čl. 4 st. (5)), 'posljednih' (čl. 7, as changed), "
      "'osposobljvanje' (čl. 13 st. (2)), 'knatona' (čl. 17)."],
     scan=True, changes="izmjene-2025-2026", site=list(SITE_FILES),
     gazette="broj 01-100-23-189/25 od 8. 1. 2025 (prečišćeni tekst), 01-100-24-202/25, 01-100-45-354/25, 01-100-64-564/26, 01-100-65-576/26, 01-100-73-617/26, 01-100-81-669/26 "
             "(Upravni odbor Zavoda zdravstvenog osiguranja ZDK; objava u Službenim novinama nije nađena)")

_act("odluka-o-obimu-prava-na-koristenje-ortopedskih-i-drugih-pomagala-i-stomatolosko-protetske-pomoci",
     "Odluka o obimu prava na korištenje ortopedskih i drugih pomagala, stomatološko-protetske pomoći i stomatološko-protetskih nadomjestaka", 25,
     {"15/22": (12, 15)},
     ["15/22 (12. 8. 2022), item 431, pp. 1270-1273. Adopted by the Assembly at its 47th session on 29. 7. 2022 (Broj: 01-33-11744/22); repeals the decision of 10/18.",
      "Without the annex: the 'Jedinstvena lista' of devices (Aneks, from p. 1274), part of the decision, is **not ingested**. Every later change concerns only that list: 19/22 (item 643, p. 1739), "
      "1/24 (item 72, p. 68), 1/25 (item 51, p. 105) and 1/26 (item 83, p. 114; in force 1. 2. 2026), all by the institute's governing board. What may be claimed, for which diagnosis and how often must not be cited from here.",
      "12/26 (item 477) is a separate decision on a wider scope of devices for war invalids, not a change of this one.",
      "Čl. 23 cites 'člana 5. stav (3)', but čl. 5 has two paragraphs. Kept as printed: '( Predmet Odluke)' (čl. 1), 'regulištu', 'popravaku', the gazette's name without a closing quotation mark (čl. 2 st. (3))."])

_act("pravilnik-o-visini-kriterijima-i-nacinu-refundacije-naknade-putnih-troskova-u-vezi-sa-koristenjem-zdravstvene-zastite",
     "Pravilnik o visini, kriterijima i načinu refundacije naknade putnih troškova u vezi sa korištenjem zdravstvene zaštite", 8,
     {"16/23": (78, 80)},
     ["16/23 (25. 10. 2023), item 589, pp. 1192-1194. Adopted by the institute's governing board at its 6th session on 27. 9. 2023 (Broj: 01-100-6-40/23). In force on publication.",
      "Aneks 1 is printed as a table; its cells are joined with ' | ', and the cell Olovo / Olovo Aquaterm is empty. Compared with the copy on the institute's site: the same.",
      "The last paragraph of čl. 5 has no number. Kept as printed: 'člana1.' and other missing spaces, 'Komsije' (čl. 4), 'smijera' (čl. 5), 'nakanade' (čl. 7)."])

_act("odluka-o-utvrdjivanju-kriterija-za-upucivanje-na-banjsko-klimatsko-lijecenje",
     "Odluka o utvrđivanju Kriterija za upućivanje osiguranih lica Zeničko-dobojskog kantona na banjsko-klimatsko liječenje", 14,
     {"1/26": (117, 121)},
     ["1/26 (9. 1. 2026), item 84, pp. 117-121. Adopted by the institute's governing board at its 48th session on 26. 12. 2025 (Broj: 01-100-48-389/25). In force on adoption, applied from 1. 1. 2026; "
      "repeals the decision 01-100-43-335/25 of 14. 10. 2025 (point XIII).",
      "2/26 (16. 1. 2026, item 169, pp. 200-204) printed the decision again. The correction in 3/26 (11. 2. 2026, item 210, p. 283; Secretariat for Legislation, Broj: 03-02-73-4/26 of 5. 2. 2026) says that "
      "the printing in 2/26 is void and that of 1/26 is valid.",
      "Divided into points I to XIV, here 'čl. I' to 'čl. XIV'; paragraphs are cited by position ('stava 1. ove tačke'). The bullets of point XII are written as dashes.",
      "Kept as printed: 'liječenje liječenje' (XI), 'tertmana' (XI), 'od datum otpusta', 'oridinarijusa' (VIII), 'za ugrađenim pejs-mejkerom', 'dekomepenzacije', 'žuče kese', 'reumatke' (XII); the third paragraph of IX "
      "ends without a full stop."],
     by_position=True)

_act("uputstvo-o-ostvarivanju-prava-na-obavezno-zdravstveno-osiguranje-licnim-sredstvima",
     "Uputstvo o ostvarivanju prava na obavezno zdravstveno osiguranje ličnim sredstvima", 18,
     {"1/25": (113, 116), "7/26": (89, 89)},
     ["Original text: 1/25 (20. 1. 2025), item 52, pp. 113-116. Adopted by the institute's governing board at its 21st session on 20. 12. 2024 (Broj: 01-100-21-181/24). In force on adoption.",
      "Applied here: 7/26 (18. 3. 2026), item 335, p. 719 (23. 2. 2026, Broj: 01-100-55-495/26; in force on adoption). The new point c) of čl. 4 st. (1) ends with a full stop, though point d) follows.",
      "The application form is 'sastavni dio' of the instruction (čl. 3 st. (2)) but is not printed in the gazette; the institute's site has it as 'Obrazac 17'.",
      "Čl. 13 st. (6) and čl. 14 cite 'člana 14. stav (4)', where čl. 13 st. (4) seems meant: čl. 14 st. (4) is about the form JS3110. Kept as printed."])

_act("pravilnik-o-sadrzaju-i-nacinu-vodjenja-registra-verificiranih-apoteka",
     "Pravilnik o sadržaju i načinu vođenja Registra verificiranih apoteka zdravstvenih ustanova i apoteka u privatnoj praksi za područje Zeničko-dobojskog kantona", 5,
     {"4/25": (210, 211)},
     ["4/25 (24. 3. 2025), item 196, pp. 682-683. Adopted by the minister of health (Broj: 11-02-3392/25 of 26. 2. 2025) under čl. 23 st. 2 of the FBiH law on pharmacies (40/10). "
      "In force on the eighth day after publication.",
      "Prilog 1 is a form; its dotted lines are written '___'."])

_act("odluka-o-utvrdjivanju-organizacije-i-rada-mrtvozornicke-sluzbe",
     "Odluka o utvrđivanju organizacije i rada mrtvozorničke službe kojom se osigurava pregled, utvrđivanje vremena i uzroka smrti osoba umrlih izvan zdravstvene ustanove na području Zeničko-dobojskog kantona", 17,
     {"8/18": (76, 78), "4/19": (36, 36)},
     ["Original text: 8/18 (7. 6. 2018), item 228, pp. 720-722. Adopted by the Ministry of Health (Broj: 11-37-7831/18 of 15. 5. 2018) under čl. 3 of the FBiH rulebook on the examination of the dead (79/13, 9/14). "
      "In force on adoption, applied from 1. 6. 2018.",
      "Applied here: 4/19 (30. 4. 2019), item 103, pp. 464-466 (Broj: 11-37-7831-3/18 of 25. 4. 2019; in force on adoption): čl. 2a, the words in čl. 6 st. (1) and the two forms, which 8/18 did not print.",
      "The forms' blanks are written '___'; Obrazac 2 leaves the article of the decision and the number of its change open ('člana ___', '__/19').",
      "Čl. 15 st. (2) cites 'stava (1) ove Odluke' for its own st. (1). Kept as printed: 'skadu' (čl. 2, čl. 9), 'mrtvozorstvo' beside 'mrtvozorništvo', 'zdravsta' (čl. 8)."],
     forms={"Obrazac 1": (37, 37), "Obrazac 2": (38, 38)})

_act("odluka-o-visini-naknade-i-troskova-prevoza-mrtvozornika",
     "Odluka o visini naknade i troškova prevoza mrtvozornika za obavljanje pregleda, utvrđivanje vremena i uzroka smrti osoba umrlih izvan zdravstvene ustanove na području Zeničko-dobojskog kantona", 5,
     {"8/18": (79, 79), "16/22": (35, 35)},
     ["Original text: 8/18 (7. 6. 2018), item 229, p. 723. Adopted by the minister of health (Broj: 11-37-7831-1/18 of 15. 5. 2018) under čl. 8 of the decision on the organisation of the service. "
      "In force on adoption, applied from 1. 6. 2018; repeals the decision of 7/15.",
      "Applied here: 16/22 (26. 8. 2022), item 483, p. 1415 (Broj: 11-37-7831-1-1/18 of 4. 8. 2022): 70,00 KM net per examination instead of 50,00 KM, applied from 1. 9. 2022.",
      "Čl. 2 st. (2) cites 'stava (1) ove Odluke' for st. (1) of the same article. Kept as printed: 'zdravstevne' (čl. 4)."])
