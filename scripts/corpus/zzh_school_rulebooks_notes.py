"""Notes for the meta.json of the acts of zzh_school_rulebooks.py (MH-3188)."""

SOURCE = ("Source: whole issues of Narodne novine Županije Zapadnohercegovačke from the Assembly's archive (open to guests for issues older "
          "than 365 days), text layer, read with zzh_gazette.py. Enacting clause and signature left out.")
A, B, C = (
    "pravilnik-o-nacinu-pracenja-i-ocjenjivanja-ucenika-u-osnovnoj-i-srednjoj-skoli",
    "pravilnik-o-strucno-pedagoskom-nadzoru",
    "pravilnik-o-utvrdjivanju-uvjeta-za-izbor-i-imenovanje-clanova-skolskih-odbora-osnovnih-i-srednjih-skola",
)
NOTES = {
    A: [
        "No consolidated text: the rulebook as the minister adopted it on 30. 7. 2018 (15/18, item 321, pp. 947–959, Broj: 07-06-02-08-7/18) with "
        "the Pravilnik o izmjenama i dopunama 24/26 of 23. 11. 2026 (item 849, pp. 2164–2166, Broj: 07-06-02-35-3/26, 9. 11. 2026) applied by amend.py.",
        SOURCE + " 24/26 is the Ministry's file, gazette pages traced to filled paths: read glyph by glyph (zzh_reader.py) and read a second time on "
        "renderings of the pages. The Ministry's own copy of 15/18 has the same text layer as the issue.",
        "Dates: 15/18 is in force from the eighth day after publication (21. 8. 2018) and applied from the start of the school year 2018/2019 (čl. 55); "
        "čl. 54 ends the earlier rulebook 10/14. 24/26 is in force from the eighth day after publication, 1. 12. 2026 (its čl. 7). Its čl. 6, not part of this "
        "text: schools align their house rules on mobile phones within 30 days of its entry into force.",
        "24/26: čl. 1 inserts čl. 38a and 38b; čl. 2 and 3 put a comma after each item of čl. 42 st. (1) and čl. 43 st. (1), add items g) to m) and g) to k), and "
        "čl. 42 st. (2) and (3); čl. 4 and 5 replace čl. 44 and 45 with their headings. The commas follow the amending act to the letter, so item e) of both "
        "articles ends 'ili,'. In the new čl. 44 st. (1) the label of item i) is printed twice ('i) i) dovođenja'): written once.",
        "**čl. 46 and 47 keep the old names** 'strogi ukor/opomena pred isključenje' and 'premještaj …/ isključenje iz škole', which 24/26 did not change.",
        "čl. 49 and 50 hold tables: written one row per line, cells joined by ' | ', the period repeated in each row, and compared with the cells of the page. The "
        "rows '15', '17' and '21' print a bare number, with no 'i više'.",
        "Printed so: 'ženskirod' (čl. 1), 'Provjeravanjeje' (čl. 2), 'odgojno -obrazovanom' (čl. 12), 'predmeta.Višeminutne' and the closing comma (čl. 16 st. (9)), "
        "'znaju' (čl. 19), 'utvrđenu' (čl. 20), 'obrazloženaza' (čl. 33), 'mjere,izuzev' (čl. 38), 'na brojne opravdanih izostanaka' in čl. 49, whose title and table speak of "
        "'neopravdani izostanci' (čl. 50: 'na broj neopravdanih izostanaka'), 'DOBAR' beside 'dobro', 'PREDISKLJUČENJE' (čl. 50), 'o d r e d b e' (čl. 53). The heading 'Članak 39..' is read as čl. 39.",
        "Amendment check: 24/26 cites the base as 15/18 alone, so no act amended it between 2018 and 23. 11. 2026. Later issues need a subscription; the "
        "Ministry's media library lists nothing later (1. 1. 2027).",
    ],
    B: [
        "As published in 15/18 of 21. 8. 2018 (item 322, pp. 959–962). Adopted on 28. 6. 2018 by the provisional Governing Board of the Javna ustanova Zavod za odgoj i "
        "obrazovanje (Broj: 27-1/18), not by the minister.",
        SOURCE,
        "**It governs two cantons**: čl. 3 covers schools in Županija Zapadnohercegovačka and Hercegbosanska županija (Kanton 10), and čl. 22 asks for the "
        "consent of both ministries and for publication in both gazettes. The corpus keeps it under this canton; its publication in Narodne novine "
        "Hercegbosanske županije was not looked for.",
        "Entry into force (čl. 22): after the consent of both ministries, on the day it is posted on the Zavod's notice board. Neither date is in the gazette, so the day is unknown.",
        "Printed so: 'odgojno obrazovnog' (čl. 2), 'odgojno- obrazovnog' (čl. 15), 'kuture' (čl. 22); čl. 17 st. (2) ends with a comma; čl. 22 has a paragraph (1) and no other.",
        "Amendment check: no amending act in the gazette's yearly indexes of 2018 and 2019 nor in the lists of contents of the issues of 2023 to 2025 (all but 1/23); "
        "for 2020 to 2022 this rests on the sweep of MH-3012, which lists none. Issues of 2026 need a subscription and were not read.",
    ],
    C: [
        "No consolidated text: the rulebook of 12. 6. 2018 (12/18 of 18. 6. 2018, item 239, pp. 878–879, Broj: 07-06-02-04-4/18) with the Pravilnik o izmjeni 13/18 of "
        "3. 7. 2018 (item 262, p. 900, Broj: 07-06-02-04-6/18, 19. 6. 2018) applied by amend.py.",
        SOURCE,
        "In force from the day of adoption, 12. 6. 2018, before its publication (čl. 4); 13/18 likewise from 19. 6. 2018 (its čl. 2).",
        "13/18 čl. 1 deletes item d) of čl. 2 (the candidate is not an elected official, holder of public office or adviser under the federal conflict of interest law 70/08) "
        "and renames e) and f) to d) and e). That item governed from 12. 6. to 19. 6. 2018.",
        "Printed so: 'Županiji zapadnohercegovačkoj' (čl. 1).",
        "Amendment check: the Ministry's public notice of July 2026 for members of school boards cites the rulebook as '12/18 i 13/18'.",
    ],
}
