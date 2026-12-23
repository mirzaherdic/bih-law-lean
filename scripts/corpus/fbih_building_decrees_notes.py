"""meta.json notes of the two building decrees (fbih_building_decrees.py, MH-912)."""
SOURCE = ("Text of the gazette pages the Federal Ministry of Spatial Planning posts as PDFs (fmpu.gov.ba, Legislativa, Uredbe), Bosnian version; "
          "the amending acts applied with amend.py. The Ministry's unofficial consolidation was compared (--compare) and not used as a source.")

SITE_NOTES: list[str] = [
    SOURCE,
    "Not ingested: Obrazac 1 (građevinska knjiga), 2 (građevinski dnevnik), 3 (designer's authorisation) and 4 (contractor's authorisation), "
    "parts of the decree. The gazette PDF has them as JPEG2000 page images, which could not be decoded on the runner; nobody has read them for "
    "this corpus. The Ministry's consolidation has 3 and 4 as text and 1 and 2 as pictures.",
    "Entry into force on the eighth day after publication: 25a/22 on 8. 4. 2022, 42/22 on 9. 6. 2022, 93/22 on 1. 12. 2022, 33/24 on "
    "16. 5. 2024, 59/25 on 14. 8. 2025.",
    "Hyphens lost at line ends restored ('investiciono-tehničk…', 'urbanističko-tehničkim'); 'stu pa' read 'stupa'; 'nostrifika-ciji' of 33/24 "
    "čl. 20 joined. Two chapters are numbered VII in the gazette. Other misprints are kept.",
    "Readings of the amendments: 93/22 changes the cycle of studies from II. to I. in five places. The heading '(Stručni odbor)' of čl. 73 is kept "
    "though 33/24 čl. 19 prints the new article without one. The second paragraph '(2)' of čl. 49 is the one replaced as st. (3). The amending "
    "acts' deletion of 'privredni subjekat' is applied where 25a/22 misprints 'privedni'. 59/25 čl. 3 leaves '3) energetika.' with a full stop "
    "before the new '4) KGH tehnika,'. 59/25 čl. 4 prints an unclosed quotation: the comma after čl. 49 st. 2 tač. c) is supplied. The comma "
    "in čl. 64 tač. a) is supplied and the full stops inside the quotations of 59/25 čl. 5 and 8 are dropped.",
    "Differences left in the Ministry's consolidation, where the gazette text is followed here: it keeps čl. 50 st. 7, deleted by 59/25 čl. 5; "
    "čl. 65 reads 'dvije osobe' for the gazette's 'dva lica'; čl. 47, 48, 57, 62 and 64 differ in single words, punctuation or a paragraph number.",
]
TECHNICAL_NOTES: list[str] = [
    SOURCE,
    "All three acts are in one PDF. 29/07 prints Croatian, Serbian and Bosnian in YU fonts; the text layer of 99/14 has five wrong letter codes, "
    "which the recipe maps.",
    "Entry into force on the eighth day after publication: 29/07 on 5. 5. 2007, 51/08 on 28. 8. 2008, 99/14 on 13. 12. 2014.",
    "51/08 čl. 6 replaces 'stav 2.' of čl. 13, in all three language versions, and is applied as printed. Its sentence has the content of st. 3, so "
    "st. 2 and st. 3 now say nearly the same, and the duty of the earlier st. 2 is gone. A slip for 'stav 3.' is possible.",
    "99/14 čl. 1 replaces the title of chapter V by 'KAZNENE ODREDBE' (the number is kept). '5.000.00' and '3.000.00 KM' are printed so in "
    "99/14. The leading dash of 51/08 čl. 5 is dropped; the misprints 'sigurnsot', 'kretane' and 'sposobnoistima' are kept.",
    "Differences left in the Ministry's consolidation, where the gazette text is followed here: the upper fine of čl. 19 st. 3 is 5.000 KM there and "
    "3.000 KM in 99/14; čl. 12, 13 and 14 differ in single words or punctuation.",
]
