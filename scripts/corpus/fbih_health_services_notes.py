"""Notes of the acts ingested by fbih_health_services.py (MH-3095): legal basis, dates, version of the text, amendments, slips kept."""

GAZETTE = "Službene novine Federacije BiH"
LAW = "Zakon o zdravstvenoj zaštiti (46/10, fbih/zakon-o-zdravstvenoj-zastiti)"
KS = "the Ministry of Health of Kanton Sarajevo (mz.ks.gov.ba)"
UIP = "the institute for public health of West Herzegovina (uip-zzh.com)"
KOM = "the Ljekarska/Liječnička komora Federacije BiH (fmcbih.ba)"
FMOH = "the Federal Ministry of Health (fmoh.gov.ba)"
POSITION = "Paragraphs are not numbered and are cited by position; list items ('–') are cited as 'alineja'."


def act_lists(found: str) -> str:
    return (f"Amendments: {found} in the act lists of Službene novine FBiH 2010–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, "
            "matched by title words, read 2026-12-29, MH-3095). Not conclusive: 2012/072, 2018/090, 2019/059, 061, 2022/004, 005. The "
            "lists give titles only, so a repeal inside another act would not show.")


def compared(other: str = "Croatian", where: str = UIP) -> str:
    return (f"Text: gazette pages with a text layer posted by {KS}, the Bosnian version. The script checks on every run that the {other} "
            f"version (file of {where}) has the same paragraphs, list items and numbers in every article.")


NOTES = {
    "emergency": [
        f"Rulebook of the Federal Minister of Health under čl. 90 st. 4 with čl. 236 st. 1 alineja 14 of the {LAW}, no. 01-37-6768/13, "
        f"{GAZETTE} 98/13 of 11. 12. 2013, in force on the eighth day after publication (čl. 59), 19. 12. 2013.",
        compared(),
        "Amendments applied by amend.py, each in force on the eighth day after publication: 82/14 (8. 10. 2014, no. 01-37-6461/14), čl. 37; "
        "51/17 (7. 7. 2017, no. 01-37-3244/17), čl. 40, 46, 50, 53, 54 and 56; 22/19 (5. 4. 2019, no. 01-37-1889-1/19), čl. 35 st. 2 and "
        "čl. 55. The deadlines of čl. 54 (1. 1. 2019) and čl. 56 (1. 6. 2020) are those of 51/17.",
        f"The Bosnian text of 51/17 and 22/19 is drawn as outlines on the pages of {KS}: it was typed from their rendering "
        "(render_outlines.py --text) into scripts/corpus/transcribed/fbih-hitna-medicinska-pomoc-51-17-22-19.txt, and the numbers of every "
        f"line are compared with the Croatian text layer of {UIP}. Compare the wording of an amended article with the page before a finding quotes it.",
        "Not ingested: Prilog 1 to 9 (forms, vehicles and equipment, drugs, education programmes), page images in 98/13, although the "
        "articles make them part of the rulebook.",
        act_lists("no other act"),
        "Kept as printed: 'Uvjerenje iz stava (2)' in čl. 50 st. 2 (51/17), 'obavlja se skladu' (čl. 45), 'prijavno dojavne', '12m2'. Hyphens "
        "lost at line ends are restored; a section title over two printed lines is joined with a dash.",
    ],
    "extra": [
        f"Rulebook of the Federal Minister of Health under čl. 184 st. 7 with čl. 236 st. 1 alineja 36 of the {LAW}, no. 01-37-4342/12, "
        f"{GAZETTE} 60/12 of 13. 7. 2012, in force on the eighth day after publication, 21. 7. 2012. Čl. 16 repeals the rulebook 2/00, "
        "23/01, 38/03, 11/04.",
        "Text: the **Croatian version** ('članak', 'stavak', 'djelatnik'), because the amendment 45/26 was found in Croatian only. The script "
        f"checks on every run that the Bosnian version of 60/12 (file of {KS}) has the same paragraphs, list items and numbers in every article.",
        "Amendment applied by amend.py: 45/26 (17. 6. 2026, no. 02-02-3192-1/26 of 10. 6. 2026, in force 25. 6. 2026), from the copy of the "
        "gazette page posted by the chamber of doctors of Tuzla Canton (ljktk.ba). It has two provisions of its own that are not in this "
        "text: čl. 6, approvals given without a time limit are reviewed within six months; čl. 7, the chambers adapt their acts within 30 days.",
        "**Paragraphs of čl. 3**: 45/26 čl. 2 adds paragraphs numbered (3) and (4) and does not say what happens to the old third "
        "paragraph, which therefore follows them and nearly repeats the new (4). The clause for čl. 5 numbers its new paragraphs (3) to (5) "
        "in an article without numbers. Look at the wording, not the number, when citing them.",
        "The Chamber of doctors has its own rulebook on the same matter for doctors "
        "(fbih/pravilnik-o-organiziranju-i-obavljanju-dopunskog-rada-ljekara, 15/26).",
        act_lists("no other act amending this rulebook"),
    ],
    "extra_doctors": [
        f"Rulebook of {KOM}, a public authority given to it by the {LAW}, {GAZETTE} 15/26 of 25. 2. 2026; in force on the eighth day after "
        "publication in the gazette and on the Chamber's web page (čl. 18), about 5. 3. 2026. The copy has no number or date.",
        "**Not a gazette page**: the text is the Chamber's own copy, one language version ('ljekar/liječnik'). Compare with the gazette page "
        "before a finding quotes it.",
        "**Amendment adopted, not applied**: 'Pravilnik o izmjenama i dopunama …' no. 01-119/26 of 28. 11. 2026, posted on fmcbih.ba on "
        "28. 12. 2026, is to enter into force after publication on the web page and in the gazette; the 2026 act lists do not have it. It "
        "changes the preamble and čl. 3 (three years become five), 5, 7, 11, 13, 14 and 18 and adds čl. 14a. Check it before citing any of them.",
        "Until then čl. 3 asks for three years as a specialist, while the Minister's rulebook "
        "(fbih/pravilnik-o-organiziranju-i-obavljanju-dopunskog-rada-zdravstvenih-djelatnika čl. 3) asks for five since 45/26.",
        act_lists("no act amending this rulebook"),
        "Repaired: 'od-nosno', a line-end hyphen left in the copy.",
    ],
    "internship": [
        f"Rulebook of the Federal Minister of Health under čl. 150 of the {LAW}, no. 05-02-5373/21 of 24. 11. 2021, {GAZETTE} 99/21 of "
        "8. 12. 2021, in force on the eighth day after publication, 16. 12. 2021. Čl. 33 repeals the rulebook 6/11 with 10/11, 41/11, 81/12, "
        "58/15, 51/17 and 96/17.",
        f"Text: gazette pages with a text layer posted by {UIP}, the Bosnian version. One version was read; no comparison with another.",
        "Amendment applied by amend.py: 12/22 (16. 2. 2022, no. 05-02-0022-2/22, in force 24. 2. 2022), čl. 8 st. 1 tač. b). It also adds "
        "point 1.6 to Prilog 1.",
        "Not ingested: Prilog 1 to 6 (plan and programme of the internship for each profession, examination programmes, forms), although čl. 3 "
        f"st. 4 makes them part of the rulebook; the programmes are posted by {FMOH}, /stranica/16.",
        act_lists("no other act"),
        "Kept as printed: 'Privitku 2.', 'Rok za imenovanje listi', a second 'i' in the list of čl. 8.",
    ],
    "foreign": [
        f"Rulebook of the Federal Minister of Health under čl. 146 st. 5 with čl. 236 st. 1 alineja 24 of the {LAW}, no. 01-37-4843/12 of "
        f"15. 8. 2012, {GAZETTE} 70/12 of 22. 8. 2012, in force on the eighth day after publication, 30. 8. 2012.",
        f"Text: gazette pages with a text layer posted by {KS}, the Bosnian version. One version was read; no comparison with another.",
        "Čl. 4 measures a foreign internship against the programme of the rulebook 6/11, which 99/21 čl. 33 repealed "
        "(fbih/pravilnik-o-pripravnickom-stazu-i-strucnom-ispitu-zdravstvenih-radnika).",
        "The rulebook on recognising specialist training done abroad, in the same gazette, is another act and is replaced by 106/21, not in the corpus.",
        act_lists("no act amending this rulebook"),
        POSITION + " Kept as printed: 'stava 4.' cited inside čl. 11 st. 4.",
    ],
    "criteria": [
        f"Rulebook of {KOM}, a public authority given to it by the {LAW}, {GAZETTE} 15/26 of 25. 2. 2026; in force on the eighth day after "
        "publication (čl. 47 st. 3), about 5. 3. 2026. It repeals the Chamber's earlier acts (01-95/14 to 01-68/25, čl. 47).",
        "**Not a gazette page**: the text is the Chamber's own copy, one language version ('ljekar/liječnik'). Compare with the gazette page "
        "before a finding quotes it.",
        "**Amendment adopted, not applied**: 'Pravilnik o izmjenama i dopunama …' of 28. 11. 2026, posted on fmcbih.ba on 24. 12. 2026, "
        "enters into force on the eighth day after publication on the web page (its čl. 9), about 1. 1. 2027. It deletes čl. 5 st. 7, changes "
        "čl. 10 st. 4, 15 st. 2 and 5, 16b st. 1, 18 st. 2 (language level C1 becomes B2), adds čl. 16 st. 6 and a new čl. 41 and renumbers "
        "41 to 47 as 42 to 48, although this text already has a čl. 48. Apply it before citing any of them.",
        act_lists("no act amending this rulebook"),
        "Kept as in the copy: 'Ljekarska komora a' (čl. 44 item 1), 'Univerzitetskokliničke bolnice' (čl. 20a), a closing quotation mark at "
        "the end of čl. 47. The definitions of čl. 3a are paragraphs. Spaces around the slash in 'ljekar/liječnik' are closed.",
    ],
    "licence": [
        f"Rulebook of the Federal Minister of Health under čl. 148 st. 3 with čl. 236 st. 1 alineja 25 of the {LAW}, no. 01-37-5563/13 of "
        f"10. 10. 2013, {GAZETTE} 82/13 of 23. 10. 2013, in force on the eighth day after publication, 31. 10. 2013. It applies to all health "
        "workers; the criteria of the Chamber for doctors are in fbih/pravilnik-o-zajednickim-kriterijima-za-licenciranje-clanova-ljekarskih-komora.",
        compared(),
        "Not ingested: Prilog 1, the form of the licence (page image).",
        act_lists("no act amending this rulebook"),
        "Repaired: a Cyrillic 'и' in 'original'. Kept: čl. 5 st. 4 cites the data protection law 32/01, čl. 1 st. 2 'stava 1. ovog pravilnika'.",
    ],
    "directors": [
        f"Rulebook of the Federal Minister of Health under čl. 66 st. 7 of the {LAW}, no. 06-37-5323/17 of 25. 9. 2017, {GAZETTE} 77/17 of "
        "11. 10. 2017, in force on the eighth day after publication, 19. 10. 2017. It repeals the rulebook 10/12 with 15/13, 90/13, 83/15 "
        "and 22/16.",
        "Text: the **Croatian version** ('ravnatelj', 'članak'), the one with a text layer. The Bosnian title is 'Pravilnik o uvjetima u pogledu "
        f"vrste završenog fakulteta … za direktora zdravstvene ustanove'; its pages at {KS} are drawn as outlines and were looked at, not compared by script.",
        "Amendment applied by amend.py: 61/21 (4. 8. 2021, no. 05-02-3942-1/21, in force 12. 8. 2021) adds 'infektologije' to the "
        "specialisations of čl. 5. The similar list of čl. 7 was not changed.",
        act_lists("no other act"),
    ],
    "home": [
        f"Rulebook of the Federal Minister of Health under čl. 91 st. 3 with čl. 236 st. 1 alineja 15 of the {LAW}, no. 01-37-4361/12 of "
        f"9. 7. 2012, {GAZETTE} 60/12 of 13. 7. 2012, in force on the eighth day after publication, 21. 7. 2012.",
        f"Text: gazette pages with a text layer posted by {KS}, the Bosnian version. One version was read; no comparison with another.",
        act_lists("no act amending this rulebook"),
        POSITION + " Kept as printed: 'odgovorajuće površine' (čl. 3).",
    ],
    "alternative": [
        f"Rulebook of the Federal Minister of Health under čl. 47 st. 3 with čl. 236 st. 1 alineja 8 of the {LAW}, no. 01-37-5341/13 of "
        f"2. 10. 2013, {GAZETTE} 79/13 of 11. 10. 2013, in force on the eighth day after publication, 19. 10. 2013.",
        compared(),
        act_lists("no act amending this rulebook"),
    ],
    "technologies": [
        f"Rulebook of the Federal Minister of Health under čl. 130 st. 8 with čl. 236 st. 1 alineja 20 of the {LAW}, no. 01-37-6574/14 of "
        f"8. 10. 2014, {GAZETTE} 84/14 of 15. 10. 2014, in force on the eighth day after publication, 23. 10. 2014.",
        compared(),
        "Prilog 1 (the list of documents) is an entry of its own, taken from the page of the Croatian version; its Obrazac 1, the "
        "application form, is not ingested.",
        act_lists("no act amending this rulebook"),
    ],
    "university": [
        f"Rulebook of the Federal Minister of Health, with the consent of the Federal Minister of Education and Science, under čl. 105 st. 1 "
        f"and čl. 236 st. 1 alineja 17 of the {LAW}, no. 01-37-6010/12 of 27. 9. 2012, {GAZETTE} 85/12 of 5. 10. 2012, in force on the eighth "
        "day after publication, 13. 10. 2012.",
        f"**Not the text in force since 24. 12. 2022**: the addition ('dopuna') to this rulebook, {GAZETTE} 100/22 of 16. 12. 2022, was found "
        f"by title only: not on the pages of {FMOH}, {KS} or {UIP}, nor by web search (2026-12-29, MH-3095). Which article it adds to is not "
        "known. Check it before citing any article.",
        f"Text: gazette pages with a text layer posted by {KS}, the Bosnian version. One version was read; no comparison with another.",
        act_lists("100/22, no other act"),
        POSITION,
    ],
}
