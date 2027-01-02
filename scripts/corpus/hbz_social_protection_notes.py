"""The meta.json notes of scripts/corpus/hbz_social_protection.py (MH-3053), read on the gazette's pages."""

CHECK = (
    "Amendment check (MH-3053, 2026-12-29): the text layers of the free issues to 10/25 in the Government's gazette archive and the "
    "ministry's page (read to 12/2026) were searched for acts amending, correcting or repealing this one: {found}. 17 "
    "issues have no text layer and were not searched (1, 13, 14, 15/1999; 1, 2, 3, 10-13/2001; 7/2002; 15/2003; 5/2005; 2/2006; 3 and "
    "8/2010), nor were the issues of 2026 the ministry does not post (subscription) and the announcement supplements ('oglasni dio'). "
    "Decisions of the Constitutional Court of the Federation were not searched. Repeated in MH-3512 (2027-01-02) over all issues of 2024 "
    "and 2025 (1/24 to 10/25) and the announcement supplements the archive has for them: lists of contents and text layers.")

LAYER = "Slips of the gazette's own text, the same in the ministry's file and in the archive's whole issue, are kept"

NOTES = {
    "zakon-o-socijalnoj-skrbi": [
        "Original text: Narodne novine Hercegbosanske županije 5/98 of 28. 3. 1998 (item 59, pp. 130-158; proclaimed by the act of item "
        "58, p. 129; Assembly session of 11. 3. 1998, 'Broj 01-4-18/98'); in force on the eighth day after publication, applied from "
        "1. 6. 1998 (čl. 242). Amended by the Zakon o izmjenama i dopunama 6/23 of 25. 7. 2023 (pp. 479-485; Assembly session of 12. 6. "
        "2023, 'Broj: 01-02-9.4/23'; in force on the eighth day after publication, its čl. 51). No official consolidated text: 6/23 is "
        "applied here (scripts/corpus/amend.py, edit list scripts/corpus/amendments/canton-10-zakon-o-socijalnoj-skrbi.json).",
        "How 6/23 was applied: 'iza riječi „samac“' (its čl. 2, for čl. 14 st. 1) is applied at both places where the paragraph has the "
        "word. Its čl. 1, 36 and 39 quote 'Zakon o općem upravnom postupku' and its čl. 27 'upisnik' in one case form: the words are "
        "replaced in the form each article needs. Words it deletes from a list are deleted with their comma (čl. 16, 46, 230). Its čl. 43 "
        "quotes '5.000,00 do 20.000,00 kuna' where 5/98 prints '5.000.00 do 20.000.00 kuna'. 'Alineja 6.' of čl. 231 and 'točka 4.' of "
        "čl. 28 are counted among the bullets. In čl. 69 it prints '2) Pravo na školovanje …' in the line of the last item of st. 1: "
        "read as the second paragraph. The articles it deletes are kept without text (meta.json 'repealed').",
        "Provisions of 6/23 that are not part of the act: čl. 49, proceedings begun before its entry into force end under the amended "
        "text; čl. 50, institutions align their acts within three months.",
        "Paragraph numbers: 5/98 prints none and cites paragraphs by position; the articles 6/23 rewrites have printed numbers. In čl. 20 "
        "6/23 prints them as (3) to (6), though the article has four paragraphs and its own text cites 'stavka 1.' and 'stavka 2.' of the "
        "article: cite these paragraphs by position (st. 1 to 4).",
        "Left standing by 6/23: čl. 231 st. 2 still fines the responsible person in kuna while st. 1 is in KM; čl. 231 st. 3 orders the "
        "seizure of gain for 'stavak 1. točka 6.' (the sixth bullet; the paragraph has no numbered points), as čl. 155 st. 2 cites 'točka "
        "2.' of three bullets; čl. 31 st. 2 still speaks of 'stručne komisije'. Čl. 231 prints 'članak 303. do 206.' although the law has "
        "243 articles. Two chapters are numbered XIV.",
        f"{LAYER}: in the articles of 6/23 'nadležnoministarstvo' (čl. 31), 'ćese' (čl. 37), '(l)Jednokratna' (čl. 48), 'daje dijete' "
        "for 'da je' (čl. 69), 'upotrebljavan]u' (čl. 70), 'intematskog' (čl. 71), 'završenVII' (čl. 109), 'UdomiteIjstvo', "
        "'propisanimZakonom' (čl. 133), 'prvo stupanj sko', 'Upostupku', 'daje … izveden' (čl. 174a), 'u-iznosu' (čl. 20); in čl. 24 st. "
        "2 the final full stop stands after the closing quotation mark and is not part of the text. 5/98 has its own misspellings, "
        "transcribed as printed (among them 'KORISICI', 'PROFSIONALNE', 'uvijeti', 'zahtjevaju', 'ministarsvo', 'žvota', 'Čanak 221.').",
        CHECK.format(found="only 6/23 amends it; 5/22 mentions the draft of that law"),
    ],
    "zakon-o-posredovanju-pri-uposljavanju-i-socijalnoj-sigurnosti-neuposlenih-osoba-hercegbosanske-zupanije": [
        "Original text: Narodne novine Hercegbosanske županije 1/13 of 14. 1. 2013 (pp. 3-9; adopted on 21. 12. 2012, 'Broj: "
        "01-02-79.2/12'); in force on the eighth day after publication (čl. 55); it repeals the law of the same name of 11/99 (čl. 54), "
        "whose recipients keep their benefit under this law (čl. 53).",
        "Printed as published: čl. 5 st. 2 cites 'toč. c) i 1)', where the list has an item l) and no item 1); čl. 51 prints two "
        "paragraphs without a break between them. The paragraphs carry no numbers and are set flush: a line that opens with a capital "
        "after a full stop or a colon starts one.",
        "Federal law of the same subject: Zakon o posredovanju u zapošljavanju i socijalnoj sigurnosti nezaposlenih osoba FBiH (Službene "
        "novine FBiH 41/01, 22/05, 9/08). The two were not compared here.",
        CHECK.format(found="none found"),
    ],
    "naputak-za-primjenu-zakona-o-socijalnoj-skrbi": [
        "Original text: Narodne novine Hercegbosanske županije 3/21 of 22. 4. 2021 (pp. 197-199; the minister, 'Broj: 09-04-02-2/21' of "
        "12. 4. 2021); in force on the eighth day after publication (čl. 6). Amended by the Naputak o izmjeni 8/21 of 6. 12. 2021 (p. "
        "603; in force on the day after publication), which deletes words from čl. 3 st. (1) item 9), applied here with the comma after "
        "them. No official consolidated text.",
        "The instruction was written for the law of 5/98 before the amendments of 6/23 and was not found adapted to them. Printed as "
        "published: čl. 2 numbers two paragraphs '(1)'; 'i si.' for 'i sl.' (čl. 3).",
        CHECK.format(found="only 8/21 amends it"),
    ],
    "naputak-o-utvrdjivanju-prava-na-obvezno-zdravstveno-osiguranje-osoba-koje-nisu-osigurane-po-drugoj-osnovi": [
        "Original text: Narodne novine Hercegbosanske županije 10/25 of 26. 11. 2025 (pp. 1333-1338; the minister, 'Broj: "
        "09-01-02-15/25' of 27. 10. 2025); in force on the day after publication; it repeals the instruction of 6/18 (čl. 18). Corrected "
        "by the Ispravka 2/26 of 22. 1. 2026 (pp. 334-335), which moves čl. 8 st. (3) to (8) to čl. 12 and prints both articles anew: "
        "applied here. No official consolidated text.",
        "Not ingested: the forms (Obrazac Z1 to Z6, PŽ, 1 to 3; pp. 1339-1348), which are images without a text layer.",
        f"{LAYER}: 'Zl' for Z1 (čl. 3), 'C1PS', 'kojaje', 'daje poništen' (čl. 16), 'tijela., i pokrenuti' (čl. 17). Čl. 12 st. (7) as "
        "corrected speaks of the persons of st. (2) of the article who do not report a death.",
        CHECK.format(found="only 2/26 changes it"),
    ],
    "odluka-o-pravu-na-naknadu-umjesto-place-zeni-majci": [
        "Original text: Narodne novine Hercegbosanske županije 1/13 of 14. 1. 2013 (pp. 40-42; Assembly, 'Broj: 01-02-80.2/12'); in force "
        "on publication (točka IX). Amended by 6/15 of 13. 10. 2015 (pp. 564-565; 'Broj: 01-02-32.3/15' of 27. 8. 2015; točke III, VI, "
        "VIII) and by 10/26 of 18. 8. 2026 (pp. 1250-1251; 'Broj: 01-02-42.3/26'; točke II, III, VI), each in force 8 days after "
        "publication. No official consolidated text: both are applied here. The ministry posts an unofficial one ('informativni "
        "karakter'): same text but for spelling, and compared with this one.",
        "How 10/26 was read: its točka II replaces točka III st. 1 with a sentence and a further one ('Ako žena- majka …') on a line of its "
        "own, and then adds 'novi stavak 4.' after the former st. 2 and 3: the two sentences are kept as one paragraph, so that the "
        "numbers it gives fit. The ministry's text counts them as two paragraphs.",
        "References that do not fit after 10/26: točka VI st. 4 cites 'točke II. stavka 2.' for the father or adopter, whose paragraph "
        "10/26 renumbered 3; točka III st. 4 says 'ovog članka' in an act of 'točke'. The last sentences 10/26 inserts in II st. 2 and "
        "III st. 4 have no full stop inside the quotation marks. Printed as published: 'žena- majka', 'porodiljinog', 'prethodio odlasku' "
        "(6/15), 'prije odlasku' (10/26). 10/26 names the 'Odluka o pravu na novčanu pomoć nezaposlenoj porodilji'; the decision in "
        "force is titled '… neuposlenoj rodilji' (6/23).",
        CHECK.format(found="only 6/15 and 10/26 amend it"),
    ],
    "odluka-o-pravu-na-novcanu-pomoc-neuposlenoj-rodilji": [
        "Original text: Narodne novine Hercegbosanske županije 6/23 of 25. 7. 2023 (pp. 487-488; Assembly, 'Broj: 01-02-1.2/23'); in force "
        "8 days after publication (čl. 12); it ends the application of the Odluka o pravu na novčanu naknadu neuposlenim majkama of 6/15 "
        "(čl. 11).",
        f"{LAYER}: 'bjovoga' for 'b) ovoga' (čl. 3), 'doznačavan je' (title of čl. 9).",
        CHECK.format(found="none found"),
    ],
    "odluka-o-djecjem-doplatku": [
        "Original text: Narodne novine Hercegbosanske županije 10/26 of 18. 8. 2026 (pp. 1246-1250; Assembly, 'Broj: "
        "01-02-41.2/26' of 7. 8. 2026); in force on publication; it repeals the Odluka o doplatku za djecu of 2/18 (čl. 15).",
        "The amount: the Odluka o visini iznosa doplatka za djecu 3/18, 4/24 (canton-10/odluka-o-visini-iznosa-doplatka-za-djecu) was "
        "adopted under the repealed 2/18. No decision replacing it was found.",
        "Čl. 12 st. (2) prints its three items without a mark of their own.",
        CHECK.format(found="none found"),
    ],
    "odluka-o-visini-iznosa-doplatka-za-djecu": [
        "Original text: Narodne novine Hercegbosanske županije 3/18 of 28. 3. 2018 (the Government, 'Broj: 01-02-51-1/18'); in force on "
        "adoption (čl. 3). Amended by 4/24 of 3. 5. 2024 ('Broj: 01-02-24-1/23'; in force on adoption, applied from 1. 3. 2024): 50,00 KM "
        "in place of 30,00 KM. No official consolidated text: 4/24 is applied here.",
        "Whether it still applies is open: it was adopted under the Odluka o doplatku za djecu of 2/18, which the Odluka o dječjem "
        "doplatku 10/26 repeals from 18. 8. 2026 without naming this decision; no later decision on the amount was found.",
        CHECK.format(found="only 4/24 amends it"),
    ],
    "odluka-o-visini-osnovice-pomoci-za-uzdrzavanje": [
        "Original text: Narodne novine Hercegbosanske županije 8/25 of 26. 9. 2025 (item 389, p. 957; the Government, 'Broj: "
        "01-02-29-2/25'); in force on adoption, 21. 7. 2025 (točka IV). It sets the base of čl. 20 of the Zakon o socijalnoj skrbi: 160 KM.",
        "Earlier decisions of the same title, read on the gazette pages and not kept here: 10/23 of 5. 12. 2023 (p. 1055; 01-02-354-1/23 of "
        "12. 10. 2023: 130 KM), repealed by 3/25 of 14. 2. 2025 (item 67, p. 437; 01-02-29-1/24 of 27. 1. 2025: 145 KM), repealed by this "
        "one. Each was in force on the day of its adoption. Točka III cites the decision of 3/25 as '01-02-29-1/25', where 3/25 prints "
        "'01-02-29-1/24'; the date and the issue fit. 11/23 (item 503, p. 1086) has in its text layer only the preamble and the title of the decision of 12. 10. 2023 again.",
        CHECK.format(found="none found; MH-3053 had missed 3/25 and 8/25"),
    ],
    "uredba-o-novcanoj-potpori-roditeljima-u-prvoj-godini-zivota-djeteta": [
        "Original text: Narodne novine Hercegbosanske županije 5/26 of 9. 4. 2026 (pp. 307-311; the Government, 'Broj: 01-02-130-1/26' of "
        "12. 3. 2026); in force on publication, applied from 1. 5. 2026 (čl. 12).",
        "References that do not fit: čl. 6 st. (9) allows an objection 'u slučaju iz stavka (7)', the paragraph on requests that are "
        "granted, where (8) refuses them; st. (11) cites st. (8) for the documents an objection must attach, which st. (9) asks for.",
        CHECK.format(found="none found"),
    ],
}
