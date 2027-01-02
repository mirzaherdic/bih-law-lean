"""Notes for the meta.json files that ks_health.py writes (MH-3104, MH-3390)."""

CHECK = ("Amendment check (2026-12-30, MH-3104): the act lists of Službene novine Kantona Sarajevo on sluzbenilist.ba for 2018 to 2026 were "
         "read by title (not listed there: 2018 nos. 28 and 43, 2019 no. 8, 2021 no. 3); {found}")

NOTES = {
    "uredba-o-obimu-uslovima-i-nacinu-ostvarivanja-prava-osiguranih-lica-kantona-sarajevo-na-medicinska-sredstva": [
        "Službene novine Kantona Sarajevo 22/20 (11 June 2020), adopted by the Government on 28. 5. 2020, Broj 02-04-13850-5/20; in force "
        "on the eighth day after publication. Čl. 73 ended the decree 31/18 and the earlier 38/07, 29/08 and 40/14.",
        "Amended by 30/21 (29 July 2021), 42/22 (20 October 2022), 48/22 (1 December 2022, Broj 02-04-46633-4/22), 21/23 (11 May 2023, "
        "Broj 02-04-15280-26/23), 1/24 (11 January 2024) and 39/26 (1 October 2026, Broj 02-04-39724-5/26 of 24. 9. 2026). No official "
        "consolidated text was found: the six are applied here (74 edits to the articles, 85 to the List).",
        "39/26 is in force on the eighth day after publication and applies from 1. 11. 2026; its transitional čl. 6 (not in this text) pays for "
        "TAVI in 2026 from the budget line for medical devices, with separate tracking.",
        "The List of medical devices (Lista medicinskih sredstava, 22/20 pp. 13 to 55), which the decree makes its part, is the entries Lista A "
        "to Lista F (MH-3390). It is printed as images and was typed by hand; no consolidated List was found as text. A row is one paragraph, "
        "its cells joined by ' | '; the table head stands above the rows, 'Rok korištenja medicinskog sredstva' before its first age group. Row "
        "numbers start again in every group. Left out: a column with no title and 'Mjesto isporuke' (empty but for a stray comma, p. 21, and an 'A', "
        "E 5 row 8), and the empty 'Učešće Zavoda' (pp. 13 to 16). The List sets NO amounts in KM: the institute's board decides them (čl. 28), "
        "last in 35/26, which is not in the corpus.",
        "The List's edits: 30/21 čl. 13, 42/22 čl. 6 and 7, 48/22 čl. 2, 21/23 čl. 3, 1/24 čl. 6 to 9, 39/26 čl. 5 "
        "(85 in scripts/corpus/ks_health_list.json). Read so where the amending act does not match the print: 30/21 quotes '4. blaga nestabilnost "
        "koljena' (A 2.2 row 3, printed 'Blage nestabilnosti'), 'jednokratni kateter' (E 3 row 17, 'jednokratne katetere') and 'gornjoj i donjoj' "
        "(D row 2, 'gornje i donje'); it calls group B 2 '1.'; 'Umjesto 24 mj, u svim dobnim skupinama' (A 4.2) is read as 12 mj in all three "
        "columns of rows 1 to 4; its A 3 change is applied to the columns that had a period. Row 2a of B 1 is a sentence, put in the name column. "
        "A 1.2 row 7 has no quantity and A 1.3 rows 1a to 5a no period in 30/21.",
        "Printed so in the List (not corrected, among others): 'Medicnsko', 'Specijalsita', 'sresdtva', 'Matal', 'Origalni', 'ludrofilnim'; A 4 row 1 "
        "'48' and row 4 '36' without a unit; E 4 row 3 'ili ml po Rothwllu' with the number missing; 42/22 prints the ICD codes I34 and I35 as "
        "'134' and '135' and 'Od 7 od 18 godina'; 1/24 's 81' for G81; 30/21 '36 m.'. The tables of 39/26 čl. 5 are a poor scan.",
        CHECK.format(found="only these six amend it."),
        "Copies: 22/20, 30/21 and 21/23 are gazette pages; 42/22, 48/22, 1/24 and 39/26 are the health insurance institute's copies "
        "(42/22, 1/24 and 39/26 print the gazette's act page). 48/22 and 39/26 are scans typed by hand.",
        "Paragraphs the act leaves unnumbered (in čl. 15, 28 and 49) are separate entries.",
        "Printed so in the sources (not corrected): 22/20 'individulano', 'učeše', 'specfikaciju', 'lnearni', 'obezbjeduju', 'prelaznom "
        "period'; 42/22 '(2) prigovoru' (for 'O prigovoru', čl. 21) and 'ustanova:'; 1/24 'provedenom javnog poziva'; 39/26 'valvulamih', "
        "'daje intervencija', 'kadaje', 'prostome', 'fmansijskoj', 'fmansijskog', 'Testikulama', 'testikulame'. No final stop in "
        "čl. 1 st. 1, čl. 10 st. 6 and the unnumbered paragraph of čl. 15."],
    "pravilnik-o-naknadi-place-za-vrijeme-privremene-sprijecenosti-za-rad-na-teret-sredstava-zavoda-zdravstvenog-osiguranja": [
        "Službene novine Kantona Sarajevo 42/24 (24 October 2024), corrected by 45/24 (14 November 2024; Broj 01/2-02-2-36745-2/24 of "
        "6. 11. 2024): 42/24 misnumbered the articles (6 to 16 for 5 to 15). In force on 1. 11. 2024 (čl. 15).",
        "Text: the health insurance institute's scan of the rulebook with the corrected numbering (Broj 01/2-02-2-36745-2a/24, 6. 11. 2024), "
        "typed by hand; not compared with the gazette page of 42/24.",
        "Čl. 14 repeals the rulebook 25/20 (in the corpus with the suffix -25-20); cases begun before finish under it (čl. 13).",
        CHECK.format(found="nothing after 45/24 amends it."),
        "Printed so in the source: 'POGLVALJE', 'osgiuranja', 'nakande', 'o dana podnošenja', 'spiječenosti', 'Pravlinka'."],
    "pravilnik-o-naknadi-place-za-vrijeme-privremene-sprijecenosti-za-rad-na-teret-sredstava-zavoda-zdravstvenog-osiguranja-25-20": [
        "Službene novine Kantona Sarajevo 25/20 (2 July 2020), Broj 01/2-02-2-7613-4/20 of 28. 5. 2020. REPEALED on 1. 11. 2024 by 42/24 "
        "čl. 14; it still governs cases begun before (42/24 čl. 13).",
        "Text: the health insurance institute's scan, typed by hand.",
        "It repealed the decision 6/04 and 25/09.",
        CHECK.format(found="nothing amended it before its repeal."),
        "Printed so in the source: čl. 8 st. (3) refers to st. (3), itself; čl. 13 refers to čl. 13; čl. 7 has no final stop."],
    "pravilnik-o-utvrdjivanju-prava-osiguranih-osoba-na-medicinsku-rehabilitaciju-uslovima-i-postupku-za-ostvarivanje-tog-prava": [
        "Službene novine Kantona Sarajevo 32/21 (12 August 2021). Text: the health insurance institute's scan of the rulebook its management "
        "board adopted on 24. 12. 2020 (Broj 01/2-02-2-18723-11.1/20), typed by hand.",
        "The gazette page of 32/21 has no free copy, so the scan was NOT compared with it. 32/21 is the only act with this title in the "
        "gazette's lists for 2018 to 2026, and it is taken to be this text.",
        "It repeals the institute's rulebook of 2017 (UO/06-12-37715/17) and its supplement of 2018 (UO/06-12.1-34580/18); by čl. 9 it is in "
        "force eight days after adoption.",
        CHECK.format(found="nothing amends it."),
        "Printed so in the source: 'multiplaskleroze', 'obrazloženo ovlaštenog', 'nakog'; čl. 3 st. (3) refers to st. (3), itself; čl. 6 "
        "st. (3) has no final stop."],
    "pravilnik-o-zdravstvenim-uslugama-za-koje-se-ne-moze-formirati-lista-cekanja-na-podrucju-kantona-sarajevo": [
        "Službene novine Kantona Sarajevo 36/22 (8 September 2022, pp. 52 to 56), issued by the minister on 31. 8. 2022, Broj "
        "10-33-32390/22; in force on the eighth day after publication. With Prilog 1.",
        "Amended by 40/22 (6 October 2022, pp. 20 and 21; 19. 9. 2022, Broj 10-33-32390-3/22; in force the next day): adds čl. 4 st. (5), "
        "replaces čl. 5 and čl. 8 st. (5). No official consolidated text: 40/22 is applied here (3 edits).",
        CHECK.format(found="only 40/22 amends it."),
        "Both were typed by hand from the gazette pages; 36/22 was then compared letter by letter with the drawings of its type.",
        "Printed so in the source: 'osiguraniih', 'okolonosti', 'prethodoj', 'partireoidnih', 'abdomilani', 'nuklernu'."],
    "odluka-o-nacinu-i-postupku-koristenja-zdravstvene-zastite-osiguranih-osoba-na-teritoriji-drugog-entiteta-odnosno-distrikta-brcko": [
        "Službene novine Kantona Sarajevo 52/24 (31 December 2024), Broj 01/2-02-2-43196-2d/24 of 30. 12. 2024; in force the day after "
        "publication and applied from 1. 1. 2025.",
        "It follows the unilateral termination (Izjava 01/004-3780-1/24 of 23. 9. 2024) of the agreement on using health care across the "
        "entities and the Brčko District.",
        "Text: the health insurance institute's scan, typed by hand.",
        CHECK.format(found="nothing amends it."),
        "Printed so in the source: čl. 3 and 4 refer to 'člana 2. stav (1)', but čl. 2 numbers no paragraph."],
    "pravilnik-o-kontroli-propisivanja-izrade-isporuke-preuzimanja-i-koristenja-medicinskih-sredstava": [
        "Službene novine Kantona Sarajevo 53/18 (27 December 2018, pp. 29 to 34), issued by the minister on 24. 12. 2018, Broj "
        "10-02-40483/18; in force on the eighth day after publication.",
        "NOT the current text: 41/19 (17 October 2019, Pravilnik o izmjeni) changes it, but no free copy of 41/19 was found, so what it "
        "changes is unknown. Do not rely on a single article without saying so.",
        "It covers devices for war invalids under the decision 13/04, 11/06, 16/11 and 38/18, not those of the insured in general; it cites "
        "the decree 31/18, since replaced by 22/20.",
        "Prilog 1 (a form) is not in the copy: its page is blank.",
        CHECK.format(found="only 41/19 amends it."),
        "Typed by hand from the gazette pages, then compared letter by letter with the drawings of its type. The paragraphs of čl. 7 are "
        "printed (4) to (9)."],
}
