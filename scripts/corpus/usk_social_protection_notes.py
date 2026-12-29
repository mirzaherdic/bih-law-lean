"""Notes of the acts that usk_social_protection.py ingests (MH-3045); the recipe adds the notes on the text."""

CHECK = (
    "Amendment check (2026-12-29): the extracted text of the canton's gazette from 31/20 to 29/26 (23. 12. 2026; ids 526 to 739 of the download "
    "register, no later id has a file) was searched for the law's title; only the acts named here change it. No text for the ids 567, 568 and 591 to 597 (no file: the "
    "issue numbers before and after them follow each other) and 669 to 672 (scans of 1995 uploaded again); 1/24 (id 639) and 14/26 (id 724) are scanned plans, whose contents pages list nothing else.")

NOTES = {
    "ss": [
        "**Not an official consolidated text**: the official consolidated text (prečišćeni tekst) of 9/26 (item 395, 15. 4. 2026), established by the "
        "Assembly's commission on 9. 4. 2026 from 5/00, 7/01, 11/14, 23/18, 15/20, 10/23 and 15/25 with the articles renumbered, with the Zakon o izmjenama i dopunama 13/26 "
        "(item 589, 22. 5. 2026) applied.",
        "**13/26 applies only from 1. 9. 2026** (its čl. 8), though it entered into force on the eighth day after publication (30. 5. 2026, reckoned). Until 31. 8. 2026 the text of 9/26 "
        "applied: other percentages in čl. 12, no allowance for the third and further child (čl. 90 b), 101a to 101d), the fine of čl. 129, the commission of čl. 9 st. 2.",
        "Dates of the versions, reckoned from each act's final article and the masthead: 15/25 (item 766, 12. 6. 2025) from 20. 6. 2025; the consolidated text of 9/26 changes nothing "
        "of its own. The law was first published in 5/00 (7. 8. 2000), so periods 'od dana stupanja na snagu ovog Zakona' in the closing articles run from 2000 unless they came with a "
        "later amendment. The consolidated text prints three independent articles of 7/01 after its čl. 138 under their own numbers 41, 42 and 43: **these numbers occur twice**, the "
        "second time with the section 'Zakon o izmjenama …'. The independent articles of 11/14, 23/18, 15/20, 10/23 and 15/25 are only partly in it.",
        "Compared by hand with 10/23 (item 429) and 15/25: the quoted amendments are in 9/26, with small differences of wording and spelling and another number for a paragraph of čl. 3. "
        "5/00, 7/01, 11/14, 23/18 and 15/20 were **not** compared with it: 5/00 is drawn in outlines without a text layer.",
        "How 13/26 was read: čl. 123 'alineja 12.' is the line on the work of medical and other expert commissions; it is the twelfth only because 9/26 prints '- porođaja i njege djeteta' as a line of "
        "its own (the end of the line before). čl. 5 inserts the sub-title b) and čl. 101a to 101d and makes the sub-titles b) to g) of čl. 102 to 107 into c) to h). čl. 129 is "
        "deleted without renumbering. The new čl. 3 st. 5 is printed without a full stop inside the quotation. Paragraphs have no numbers in this act: st. N is the N-th printed paragraph.",
        "References the amendments left behind, as printed: čl. 25 and 115 name the commission of čl. 9, whose st. 2 13/26 deleted; čl. 127 and 128 fine breaches by article numbers that the renumbering may have moved.",
        "To compare in a candidate search: čl. 123, which finances the allowance for women not in employment, with čl. 90, which does not list it; čl. 93, 98, 99 and 107 on maternity pay; "
        "čl. 101c st. 1 (at least 10% of the average wage) with st. 2 (the Government sets the amount within planned funds).",
        CHECK,
    ],
    "vb": [
        "**Not an official consolidated text**: the law of 31/20 (item 1099, 23. 12. 2020) with the amending laws 9/23 (item 385), 27/23 (item 1454), 15/25 (item 765) and 13/26 (item 588) "
        "applied. 27/23 čl. 25, 15/25 čl. 20 and 13/26 čl. 9 order a consolidated text; none was found.",
        "Versions, reckoned from each act's final article ('osmog dana od dana objavljivanja') and the masthead: 31/20 (23. 12. 2020) from 31. 12. 2020; 9/23 (17. 5. 2023) from 25. 5. 2023; 27/23 "
        "(8. 12. 2023) from 16. 12. 2023; 15/25 (12. 6. 2025) from 20. 6. 2025; 13/26 (22. 5. 2026) from 30. 5. 2026. čl. 60 ended the law of 2005 (3/05, 1/09, 29/12, 24/18, 17/19).",
        "Independent provisions of the amending laws, not in the text: 15/25 čl. 21: '(1) Provedbeni propisi koji su bili na snazi do dana stupanja na snagu ovog zakona primjenjivat će se i dalje ako "
        "njihove odredbe nisu u suprotnosti sa ovim Zakonom. (2) Rok za donošenje provedbenih propisa, propisanih ovim Zakonom je 60 dana od dana stupanja na snagu ovog Zakona. (3) Postupci započeti prije stupanja "
        "na snagu ovog zakona, bit će okončani u skladu sa odredbama propisa koji je bio na snazi prije stupanja na snagu ovog Zakona.'",
        "Changes of 27/23 not applied one by one because 15/25 replaced the whole text they changed: those to čl. 4, 5 st. (3), 8, 9 st. (5), 22 and 37 (27/23 čl. 2, 3, 5, 6, 8, 15).",
        "How the amendments were read: 27/23 čl. 11 and 13 print the new čl. 27 and 33 without a title, so the old titles are dropped; 13/26 čl. 3 says that čl. 17 st. (4) 'mijenja se', but "
        "makes the former (4) and (5) into (5) and (6), so its text is **inserted** as st. (4); the title it replaces is quoted in the wording before 15/25. 15/25 čl. 5 "
        "('prioritet' to 'prednost' in ODJELJAK A) is applied to the part's title (čl. 9 to 18). 15/25 čl. 17 adds 'podtačka 1) i 2)' after čl. 40 st. (10) c): two lines of that "
        "paragraph. 27/23 čl. 4 adds to čl. 7 s) without closing the quotation; a comma ends the item as before. čl. 3 has an unnumbered first paragraph, which is st. (1).",
        "References the renumbering left behind, as printed: čl. 22 st. (9) names the 'obaveze iz stava (7)', which is now the Government's decision (the duty is st. (8)); čl. 42 st. (4) "
        "names st. (1) and (3), the numbers from before 27/23 made (4) into (3) and (5) into (4).",
        "As printed: 'nadgobnog' (čl. 7 r), 'gerentološke' (čl. 17), 'regulište' (čl. 22 st. (10)), 'Javna ustanova' for the genitive (čl. 38b st. (2)).",
        CHECK,
    ],
}
REPEALED = {"ss": {"čl. 129": {"by": "13/26 čl. 7", "footnote": "Član 129. se briše."}}}
PUBLISHED = {"ss": {"issue": "5/00", "date": "2000-08-07",
                    "source": "the issue's masthead ('Godina IV - Broj 5 … 7. august 2000.'), id 327 of the gazette's downloads, read as an image; the text is the consolidated text of 9/26 (15. 4. 2026)"}}
