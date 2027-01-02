"""Notes of the acts that usk_education_bylaws.py ingests (MH-3210); the recipe adds the notes on the text."""

CHECK = (
    "Amendment check (2027-01-02): the contents (first page and last four pages) of every file of the gazette archive with a text layer, ids 1 to 742 (to 29/26, 23. 12. 2026), were "
    "searched for titles that amend, correct or replace this act; {found}. Files without a text layer (mostly 1995 to 2001, and 4/18) say nothing; the ids are in corpus/sources/canton-unsko-sanski--education.md.")
NONE = CHECK.format(found="none was found")

SECONDARY = (
    "**Validity.** Issued under the Zakon o srednjem obrazovanju 17/12 ({basis}), which the law of 29/25 ended (čl. 197) from 1. 1. 2026. The new law orders all bylaws to be issued within "
    "twelve months (čl. 194 st. (1)), so by 1. 1. 2027; until then the rules in force at its adoption apply to procedures already begun, where not contrary to it (st. (3)). It has no clause "
    "that keeps the older bylaws in force in general, and no new rulebook on this subject was found up to 29/26. {now}")
PRIMARY = (
    "**Validity.** Issued under the Zakon o osnovnom i općem srednjem odgoju i obrazovanju 5/04 and its amendments ({basis}), which the law of 19/23 ended (čl. 169). That law orders the bylaws "
    "within six months (čl. 165 st. (1)) and keeps the older rules only for procedures already begun, where not contrary to it (st. (3)). It has no clause that keeps the older bylaws in force in "
    "general, and no new act on this subject was found up to 29/26. {now}")
ADULT = (
    "One of nine rulebooks on adult education published together in 25/22 (items 1084 to 1092); čl. 70 of the Zakon o obrazovanju odraslih 15/21 orders them. Issued on 8. 7. 2022, with the "
    "consent of the Government of 29. 6. 2022, under {basis}; in force from the day it was adopted ({art}), before publication on 25. 8. 2022. The tenth act that čl. 70 names, on examinations "
    "and the certification of prior learning, was not found in the gazette.")
FORMS = "Left out: {what}, printed after the signature."
AS_PRINTED = "Kept as printed: {what}."

NOTES = {
    "pravilnik-o-pracenju-napredovanju-i-ocjenjivanju-znanja-ucenika-osnovne-i-srednje-skole": [
        "Issued on 20. 4. 2005 (Broj 10-02-5946-1/05); in force from the day of publication, 9. 5. 2005 (čl. 31).",
        PRIMARY.format(basis="čl. 104", now="Its subject is now ordered by čl. 85 st. (5) of that law (primary schools) and čl. 106 st. (3) of the Zakon o srednjem obrazovanju 29/25."),
        "Paragraphs carry no numbers: st. N is the N-th printed paragraph. The issue's font is broken ('uèenik' for 'učenik'); è, æ, ð were read as č, ć, đ.", NONE],
    "pravilnik-o-ocjenjivanju-ucenika-srednjih-strucnih-i-tehnickih-skola-po-modularnim-nastavnim-planovima-i-programima": [
        "Issued on 15. 4. 2009 (Broj 10-02-3999-1/09); in force from the day of publication, 6. 5. 2009 (čl. 24). čl. 23 ended the rulebook of the same subject in 18/06, which was therefore not ingested.",
        "**Validity.** Issued under the Zakon o srednjoj školi 3/97, which was followed by the Zakon o srednjem obrazovanju 17/12 and that by the law of 29/25, whose čl. 106 st. (3) orders a new rulebook on "
        "assessment. Neither was found to keep this rulebook in force or to end it; no successor was found up to 29/26.",
        "The issue prints the paragraph numbers '1.', '2.' … in the margin, so that the text layer gives them after the first line of the paragraph; here they stand before it. In čl. 22 the layer runs the margin's 2 and the "
        "'1.' of 'stava 1. ovog člana' together; read as st. 2 referring to st. 1.",
        AS_PRINTED.format(what="čl. 5 st. 3 'iz stava 3. ovog člana' (itself); 'Stupanjen'; 'izrečena' with a small letter at the start of čl. 22 st. 3"), NONE],
    "pravilnik-o-sadrzaju-i-nacinu-polaganja-mature-u-srednjim-tehnickim-i-srodnim-skolama-i-zavrsnog-ispita-u-srednjim-strucnim-skolama": [
        "Issued on 1. 6. 2020 (Broj 10-02-5751-1/20); in force from the day it was adopted (čl. 51), before publication on 29. 6. 2020.",
        SECONDARY.format(basis="čl. 65 st. (3) and (4)", now="Its čl. 78 st. (4) orders a rulebook on the external matura."),
        FORMS.format(what="the twelve forms (obrazac 1 to 12) that čl. 50 makes part of the rulebook"), NONE],
    "pravilnik-o-sadrzaju-i-nacinu-polaganja-mature-u-gimnaziji": [
        "Issued on 1. 6. 2020 (Broj 10-02-5750-1/20); in force from the day it was adopted (čl. 32), before publication on 29. 6. 2020.",
        SECONDARY.format(basis="čl. 60 st. (2) and (3)", now="Its čl. 78 st. (4) orders a rulebook on the external matura."),
        "The two forms that čl. 31 makes part of the rulebook are not printed with it; čl. 31 calls both 'obrazac 1'.", NONE],
    "pravilnik-o-vodjenju-evidencije-o-neprihvatljivim-oblicima-ponasanja-i-zastiti-ucenika": [
        "Issued on 16. 4. 2021 (Broj 10-02-4155-1/21); in force on the eighth day after publication (čl. 13), reckoned 19. 5. 2021.",
        PRIMARY.format(basis="čl. 152 st. (1) tač. d)", now="For secondary schools the Zakon o srednjem obrazovanju 29/25 čl. 194 st. (1) orders rules on the same records."),
        "The two annexes follow the signature. `Prilog 1` is the list of 20 kinds of behaviour on the record sheet (the blanks of the form are left out); `Prilog 2` describes them, one paragraph "
        "for each behaviour. These entry names are ours; the annexes print no number. The lines of the table in Prilog 2 were put in the order of its rows.",
        AS_PRINTED.format(what="'samopovijeđivanju', 'konzumiradrogu', 'ponšanja', 'smatra daje' in the annexes"), NONE],
    "pravilnik-o-nacinu-i-obliku-provodjenja-odgojno-obrazovne-podrske-i-strucnog-tretmana": [
        "Issued on 4. 6. 2021 (Broj 10-02-6275-1/21); in force from the day it was adopted (čl. 37), before publication on 6. 7. 2021.",
        PRIMARY.format(basis="čl. 6, 7 and 51", now="The educational measures of the new law are to be compared with čl. 3, 34 and 35."), NONE],
    "pravilnik-o-procjeni-pracenju-i-upucivanju-djece-s-teskocama-ili-invaliditetom": [
        "Issued on 29. 4. 2025 (Broj 10-34-5911-1/25) under čl. 23 st. (8) to (10) of the Zakon o osnovnom odgoju i obrazovanju 19/23, 20/24; in force on the day after publication (čl. 32), 27. 5. 2025. "
        "The Ministry's site has the same title without a gazette number (MH-3011); the text here is the gazette's.",
        FORMS.format(what="the request, the initiative and the forms 1 to 6 that čl. 28 makes part of the rulebook"),
        "The documents of čl. 29 st. (1) (guidelines, criteria, handbook, protocol, scheme), which st. (2) makes part of the rulebook, are not printed in the issue and are not in the corpus.",
        AS_PRINTED.format(what="two chapters numbered VI; čl. 28 st. (7) 'iz stava od (1) do (10)' though the article has eight paragraphs; čl. 29 st. (2) 'iz stava (1), (2), (3), (4) i (5)' for the items 1 to 5; "
                               "čl. 30 and čl. 24 with a st. (1) alone") + " The link in čl. 29 was joined where the column broke it.", NONE],
    "pravilnik-o-organizovanju-i-izvodjenju-prakticne-nastave-u-skolama-srednjeg-strucnog-obrazovanja-i-kod-poslovnih-subjekata": [
        "Issued on 1. 6. 2021 (Broj 10-02-5996-1/21); in force on the eighth day after publication (čl. 40), reckoned 6. 7. 2021.",
        SECONDARY.format(basis="čl. 67 st. (3)", now="Its čl. 55 st. (4) orders a rulebook on practical teaching."),
        FORMS.format(what="the model contracts and forms (Prilog 1 and following)"),
        AS_PRINTED.format(what="the definitions of čl. 2 without letters; čl. 33 st. (1) tač. l) names čl. 21 for the award, which is in čl. 22 (čl. 21 is on supervision); čl. 13 tač. i) 'iz stava (h)'")
        + " The bullet signs of čl. 22 st. (2), which the text layer gives as a symbol-font code, are '•'.", NONE],
    "pravilnik-o-izvodjenju-ferijalne-prakse-ucenika-srednjih-skola-kod-poslovnih-subjekata": [
        "Issued on 9. 7. 2021 (Broj 10-02-7515-1/21); in force from the day it was adopted, before publication on 22. 7. 2021; čl. 18 st. (2) has it apply from the school year 2020/2021, which was then ending.",
        SECONDARY.format(basis="čl. 68 st. (3)", now="Its čl. 56 st. (3) orders a rulebook on holiday practice."),
        FORMS.format(what="the practice diary and the other forms (OBFP)"),
        "Two lines with another minister's signature, which the text layer puts inside čl. 2 tač. a), were left out. čl. 8 prints its last paragraph '4)'; read as st. (4).", NONE],
    "pravilnik-o-odobravanju-radnih-sveski-dnevnika-rada-i-radnih-listova-i-nastavnih-sredstava-za-osnovne-i-srednje-skole": [
        "Issued on 26. 8. 2009 (Broj 10-02-8338/2009); in force from the day it was signed (čl. 25), before publication on 15. 9. 2009.",
        PRIMARY.format(basis="čl. 71; for secondary schools the Zakon o srednjoj školi 3/97, 11/98 čl. 45, followed by the laws of 17/12 and 29/25", now="čl. 10 orders the standards for reviewers, the next item of the same issue, also in the corpus."),
        "The text layer reads the figure 1 as a small l ('(l)', 'stava l.') and a capital I in 'Izdavač', 'Izdavanje' as a small l; corrected. " + AS_PRINTED.format(what="chapter numbers as in the issue (V is missing: IV is followed by VI)"), NONE],
    "standardi-i-kriteriji-za-strucnu-procjenu-rukopisa-radne-sveske-dnevnika-rada-i-radnih-listova": [
        "Issued under čl. 10 of the rulebook on approval of workbooks, item 356 of the same issue. **The issue prints neither a date nor a signature nor an article on entry into force.**",
        "It has no articles: the introduction is the entry `Uvod`; the three chapters are `čl. I` to `čl. III` with their titles as headings. The numbers are the chapters' own, the word 'čl.' is ours. "
        "Chapters I and III number no paragraphs: there st. N is the N-th printed paragraph.",
        "**Validity**: shares the fate of the rulebook (see its notes).",
        "The text layer reads '(1)' as '(l)'; corrected. " + AS_PRINTED.format(what="'stručni ocjenu', 'Analiza ocjene i rukopisa', 'refundiranosti', 'smisaone', 'pomatranje', 'znaja'"), NONE],
    "kriteriji-za-finansiranje-osnovnih-skola": [
        "Adopted by the Government of the Canton on 12. 11. 2021 (Broj 03-017-3710/2021); in force on the day after publication (čl. 32), 20. 11. 2021.",
        PRIMARY.format(basis="čl. 37", now="čl. 37 st. (3) of the new law again has the Government adopt such criteria. The pedagogical standards they rest on (12/12 …20/21) were replaced by 20/24."),
        "čl. 12 and 13 name a rulebook on the education of children with difficulties (15/15, 19/17) that is not in the corpus.", AS_PRINTED.format(what="čl. 18 ends with a comma"), NONE],
    "kriteriji-za-finansiranje-srednjih-skola": [
        "Adopted by the Government of the Canton on 12. 11. 2021 (Broj 03-017-3711/2021); in force on the day after publication (čl. 31), 20. 11. 2021.",
        SECONDARY.format(basis="čl. 175", now="The pedagogical standards they rest on (14/04 …20/21) were replaced by 2/23."), NONE],
    "standardi-i-normativi-za-obavljanje-djelatnosti-visokog-obrazovanja": [
        "**Not an official consolidated text**: the act of 21/22 (adopted by the Government on 17. 6. 2022, in force from that day) with the three amending acts applied: 33/22 (adopted 4. 11. 2022), 12/23 "
        "(9. 6. 2023) and 21/24 (15. 7. 2024), each in force from the day it was adopted.",
        "**Validity.** Issued under the Zakon o visokom obrazovanju 24/17, which the law of 26/24 ended; čl. 144 st. (2) of that law keeps the bylaws in force until new ones are issued. None was found up to 29/26.",
        "33/22 deletes čl. 20 and renumbers čl. 21 to 42 as 20 to 41. **No amending act renumbers the references inside the act**; they stay as printed: čl. 25 st. (1) says 'člana 25.' and means the "
        "present čl. 24; čl. 39 st. (1) says 'člana 26.' and means the present čl. 25.",
        "How the amendments were read: 33/22 čl. 5 quotes čl. 19 st. (8), and 33/22 čl. 9 the first paragraph of old čl. 32, without the paragraph number, which was added; so was the '(4)' of čl. 11 (12/23 čl. 2). In "
        "čl. 19 st. (12) the deletion leaves a comma before the full stop. 21/24 čl. 2 uses the new numbering: the added st. (9) fits only čl. 21 (old 22), which has eight paragraphs.",
        "Tables are written one row to a line, cells in the order of the columns; 'I godina studija I ciklus' and 'II ciklus' are the two columns of čl. 11.",
        FORMS.format(what="the two forms of Prilog (reports on research and on the work done)"),
        "21/22 čl. 41 ended the standards of 12/12; 4/22 (item 318) amends only those. " + CHECK.format(found="only the three named here")],
    "pravilnik-o-akreditaciji-visokoskolskih-ustanova-i-studijskih-programa": [
        "Issued on 26. 2. 2025 (Broj 10-02-3390-1/25) under čl. 47 st. (3) of the Zakon o visokom obrazovanju 26/24; in force from the day it was adopted (čl. 42 st. (1)), before publication on 2. 4. 2025. It ends the "
        "rulebook of 6/20, which was therefore not ingested.",
        "The costs of the procedure (čl. 9 st. (4)) are fixed by a decision of the Government, 16/25 (item 782, 18. 6. 2025), not ingested.", NONE],
    "pravilnik-o-postupku-osnivanja-visokoskolskih-ustanova-i-vodjenju-registra": [
        "Issued on 12. 5. 2026 (Broj 10-02-6436-1/26) under čl. 36 st. (5) of the Zakon o visokom obrazovanju; in force on the eighth day after publication (čl. 51), reckoned 8. 8. 2026.",
        "The preamble cites the law as 27/24 and it was published in 26/24; the title and the article cited leave no doubt which law is meant.",
        FORMS.format(what="the forms of Prilog I to 5"), AS_PRINTED.format(what="čl. 42 st. (3) tač. c) ends with a colon; 'nadleżnog' with a Polish ż"), NONE],
    "pravilnik-o-koristenju-akademskih-titula-i-sticanju-naucnih-i-strucnih-zvanja": [
        "**Not an official consolidated text**: the rulebook of 7/19 (issued 15. 3. 2019, in force from that day) with čl. 1 of the Pravilnik o izmjenama i dopunama 29/26 (23. 12. 2026) applied to čl. 9.",
        "**The list of titles (Spisak akademskih titula …, čl. 10 and 12) is not here.** It fills ten pages of 7/19 (23 to 32) that are images without text. 16/21 (item 486) adds three "
        "bachelor titles of the programme 'Visoka poslovna škola 3+0' to it, and 29/26 čl. 2 replaces or adds entries of the Islamic pedagogical, the pedagogical and the technical faculty. Whoever needs the list must read those three issues.",
        "**Validity.** Issued under the Zakon o visokom obrazovanju 24/17; čl. 144 st. (2) of the law of 26/24 keeps the bylaws in force until new ones are issued, and 29/26 amended this one under that law.",
        "29/26 čl. 1 st. (2) describes the change of the mark for the doctorate in words: the letter i goes, a full stop follows c, the full stop after the quotation mark goes; the result is \"dr.sc.“. "
        "29/26 replaces 'Mr' in tač. c) only; tač. d) keeps „Mr. ing.“.",
        "čl. 7 and čl. 9 tač. f) refer to other articles than their content suggests ('člana 3. i 4.', 'članom 6. stav (2)'), as printed. čl. 11 ended the rulebook of 15/10, 18/10, 21/13.",
        CHECK.format(found="only 16/21 and 29/26")],
    "pravilnik-o-vodjenju-baze-podataka-o-obrazovanju-odraslih": [ADULT.format(basis="čl. 28 and 29", art="čl. 8"), NONE],
    "pravilnik-o-evidenciji-o-odrzanoj-nastavi-i-provodjenju-ispita-u-obrazovanju-odraslih": [ADULT.format(basis="čl. 40 st. (8)", art="čl. 12"), NONE],
    "pravilnik-o-uslovima-i-nacinu-obuke-odraslih-u-cilju-odgovora-na-hitne-potrebe-trzista-rada": [ADULT.format(basis="čl. 41", art="čl. 11"), NONE],
    "pravilnik-o-sadrzaju-i-nacinu-vodjenja-registra-poslodavaca-kod-kojih-se-obavlja-praktican-rad": [ADULT.format(basis="čl. 42 st. (3)", art="čl. 14"), NONE],
    "pravilnik-o-standardima-i-normativima-za-osnivanje-organizatora-obrazovanja-odraslih": [
        ADULT.format(basis="čl. 16 st. (5)", art="čl. 37"), NONE],
    "pravilnik-o-registru-organizatora-obrazovanja-odraslih": [
        ADULT.format(basis="čl. 26 st. (5)", art="čl. 14"), FORMS.format(what="the forms (ANEKS 1 and following)"),
        AS_PRINTED.format(what="čl. 3, where the sentence of st. (2) is broken by the number (3)"), NONE],
    "pravilnik-o-andragoskoj-dokumentaciji-i-evidenciji-i-izdavanju-javnih-isprava": [
        ADULT.format(basis="čl. 28 st. (5)", art="čl. 34"), FORMS.format(what="the forms (Obrazac OO1 and following)"), NONE],
    "pravilnik-o-provjeri-ispunjenosti-uslova-za-rad-i-realizaciju-novih-programa-obrazovanja-odraslih": [ADULT.format(basis="čl. 38 st. (4)", art="čl. 9"), NONE],
    "pravilnik-o-formi-i-sadrzaju-javnih-isprava-u-obrazovanju-odraslih": [
        ADULT.format(basis="čl. 57 st. (6)", art="čl. 18"), "The text layer gives a Cyrillic ј for j in 37 places; replaced by the Latin letter.",
        "The forms that the articles name ('IO-1' and following) are not in the text layer after the signature.", NONE],
}
