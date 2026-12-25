"""Notes for state_veterinary.py (MH-1637)."""
GAPS = ("; issues 2007: 17, 25; 2013: 16; 2014: 91; 2015: 15, 47, 49, 64, 66; 2016: 27, 50, 73; 2017: 31, 61, 63, 65; "
        "2018: 73; 2019: 18, 31, 47, 49, 51, 57, 58, 67, 71; 2020: 3, 5, 9, 11, 19, 37, 42, 50; 2021: 37, 55, 72; 2022:"
        " 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88; 2023: 33, 67, 69, 73, 89; 2024: 1, 30, 45, 76; 2025: 19, 27,"
        " 55, 61, 80; 2026: 1, 5 show no list and were not conclusive")
CHECKED = ("Later amendments looked for by title in the act lists of Službeni glasnik BiH on sluzbenilist.ba, 2001 to 2026 "
           "(gazette_toc.py, 2026-12-25" + GAPS + "): ")
YU = ("Text from the gazette pages (Bosnian edition, Latin YU font, yu_font.decode) posted by the Administration of BiH for Plant "
      "Health Protection (uzzb.gov.ba), read in the Internet Archive's copy because the Administration's site shows automated "
      "readers a browser check. ")
OFFICE = "Text retyped by the State Veterinary Office (vet.gov.ba, Bosnian text). "
TITLES = ("Chapter and section titles, the article titles printed without parentheses and lines broken inside a sentence were put "
          "in order by the recipe (state_veterinary.py --repairs lists each line joined or split). ")
NOTES = {
    "welfare": [
        OFFICE + "Not compared with the gazette pages; the copy of the Federal Ministry of Agriculture (fmpvs.gov.ba) is in "
        "Croatian and was not compared word by word.",
        CHECKED + "9/18 (6. 2. 2018) alone. Its act page on sluzbenilist.ba is free; the page says the act was not entered in "
        "Bosnian and shows a text that reads as Bosnian.",
        "The ban on raising animals for fur (čl. 4 t. bb) starts, by čl. 43 st. (5), in 2028 (9/18 čl. 2; 2018 before). "
        "The old čl. 9 st. (6) is st. (7) since 9/18 čl. 1.",
        "Printed as here: čl. 7, 17 and 19 have no title; 'amputacije član (12. stav (1) …' in čl. 41 t. h; čl. 41 lists "
        "'n)' last."],
    "veterinary": [
        OFFICE + "Compared word by word with the gazette pages posted by the Federal Ministry of Agriculture (fmpvs.gov.ba, "
        "vet-zak3402.pdf, Latin YU font), čl. 1 to 103: one word differed ('šema' for 'shema' in čl. 3 t. 40) and follows the "
        "gazette. Prilog 1 compared row by row with the same pages in MH-1663: codes, asterisks and names agree.",
        CHECKED + "none to 34/02.",
        TITLES + "The number of čl. 86 t. 12, printed 'l2)' with the letter l, is written 12). Six words hyphenated "
        "in the middle of a line were joined.",
        "Prilog 1, the lists A, B and C of diseases, is one entry: a paragraph for each row (code | Bosnian name | English name) "
        "and for each list title. The last paragraph is the gazette's footnote to the asterisks (page 1292), which the retyped text "
        "leaves out; it is taken from the gazette pages (MH-1663).",
        "Effect on entity law: čl. 99 gives the entities one year to bring the FBiH Zakon o veterinarstvu 46/00 and the RS law "
        "11/95, 10/97, 52/01 into line with it; čl. 98 st. 2 keeps their bylaws in use where not contrary to it. It repeals "
        "only the laws of čl. 102 (2/92, 13/94; 14/78)."],
    "plant": [
        YU + "Compared word by word with the same pages posted by the Federal Ministry of Agriculture (fmpvs.gov.ba): no "
        "difference.",
        CHECKED + "none to 23/03.",
        TITLES + "The definitions of čl. 3 are items of one paragraph; čl. 8 numbers its paragraphs '1)', '2)' and lists '1.', "
        "'2.' under e) and f). 'ListaV.Akojasadrži' is printed without spaces, which were put in. The section title above čl. 19 "
        "ends with a full stop.",
        "The gazette prints 'Članak 84.' in the Bosnian text. čl. 92 ends the entity rules on plant health that are contrary to it."],
    "products": [
        YU,
        CHECKED + "none to 49/04; the lists of permitted active substances of čl. 29 are published there as separate acts.",
        TITLES + "Words the tight setting breaks ('or gan', 'pe riod', 'poljo pri vred - ne') were joined (WORDS in the recipe).",
        "The gazette skips numbers, in the Bosnian and the Croatian text alike, so nothing was lost here: čl. 15 has no st. 2, "
        "čl. 28 st. 2 goes from f) to j), čl. 59 st. 2 has no d). čl. 18 numbers the parts of one sentence a) to j).",
        "čl. 66 keeps the existing rules in use until new ones are issued, where not contrary to it."],
}
