# MH-598: USK Zakon o prostornom uređenju i građenju — the amending laws dated, the deadlines checked

Follow-up of MH-155 (candidate search, USK spatial planning), which deferred two checks because the laws that the
consolidated text 8/25 consolidates were not read: `impossible_duty` for periods counted 'od dana stupanja na snagu
ovog Zakona' in text an amending law wrote (the BIH-0409 / BIH-0440 shape), and `temporal_scope` (the dates of the
2011 law and of each amending law). Act: `corpus/canton-unsko-sanski/zakon-o-prostornom-uredjenju-i-gradjenju`
(8/25 – Novi prečišćeni tekst, with 8/26 applied, MH-154).

## Sources read

Whole issues of Službeni glasnik Unsko-sanskog kantona, from the gazette archive (`do.php?form=download&id=N`; the
archive's issue lists need a login since December 2026, but the download links work without one). Each issue's text
layer was read with `usk_education.joined_lines`; `scripts/corpus/usk_spatial_history.py` fetches them again, checks
the masthead date, the law's title, its Assembly number and its final article in the text, and writes
`amending_acts.jsonl`. Read 2026-12-18.

| Issue | Archive id | Published (masthead) | Law | Adopted | Final article | In force |
|---|---|---|---|---|---|---|
| 10/11 | 124 | 27. 6. 2011 | Zakon o prostornom uređenju i građenju (item 249) | 15. 6. 2011 | čl. 195: eighth day after publication | 5. 7. 2011 |
| 13/11 | 127 | 25. 7. 2011 | Zakon o izmjenama i dopunama (item 327) | 14. 7. 2011 | čl. 12: eighth day | 2. 8. 2011 |
| 19/11 | 133 | 15. 11. 2011 | Zakon o dopunama (item 618) | 20. 10. 2011 | čl. 2: eighth day | 23. 11. 2011 |
| 8/13 | 64 | 20. 5. 2013 | Zakon o izmjenama i dopunama (item 340) | 23. 4. 2013 | čl. 29: eighth day | 28. 5. 2013 |
| 12/13 | 68 | 5. 7. 2013 | Prečišćeni tekst (item 531; of 10/11, 13/11, 19/11 and 8/13) | 13. 6. 2013 (Assembly, Poslovnik čl. 160) | čl. 195: 'se primjenjuje od dana objave' | — (changes no provision) |
| 3/16 | 10 | 10. 2. 2016 | Zakon o izmjenama i dopunama (item 84) | 25. 1. 2016 | čl. 19: eighth day | 18. 2. 2016 |
| 15/20 | 509 | 9. 6. 2020 | Zakon o izmjeni (item 513) | 28. 5. 2020 | čl. 2: the day after publication | 10. 6. 2020 |
| 10/22 | 574 | 15. 4. 2022 | Zakon o izmjenama i dopunama (item 482) | 29. 3. 2022 | čl. 6: eighth day | 23. 4. 2022 |
| 23/23 | 631 | 27. 10. 2023 | Zakon o izmjeni (item 1221) | 9. 10. 2023 | čl. 3: eighth day | 4. 11. 2023 |
| 7/24 | 645 | 7. 3. 2024 | Zakon o izmjenama (item 270) | 21. 2. 2024 | čl. 6: eighth day | 15. 3. 2024 |
| 13/24 | 651 | 26. 4. 2024 | Zakon o izmjenama i dopunama (item 469) | 2. 4. 2024 | čl. 9: eighth day | 4. 5. 2024 |
| 1/25 | 680 | 9. 1. 2025 | Zakon o izmjenama (item 3) | 26. 12. 2024 | čl. 3: eighth day | 17. 1. 2025 |
| 8/25 | 687 | 3. 4. 2025 | Novi prečišćeni tekst (item 435) | 6. 3. 2025 (legislative commission) | none | — (changes no provision) |
| 8/26 | 718 | 14. 4. 2026 | Zakon o izmjenama i dopunama (item 346; MH-154) | 24. 3. 2026 | čl. 5: eighth day | 22. 4. 2026 |

The issue named the amending laws of 8/25 čl. 195 (3/16 to 1/25). That list starts from the consolidated text 12/13,
so it leaves out the 2011–2013 laws: 13/11 and 19/11 (named by 12/13 and by the issues of 2011–2012) and **8/13**,
which only the list in 12/13 names. In that list 12/13 calls 13/11 'Zakon o dopuni', which is a mistake: 13/11's
title is 'Zakon o izmjenama i dopunama'. Every one of these laws was read. The dates are in `meta.json` `validity`
(`enacted_by: 10/11`; one group per amending law whose wording a paragraph still has) and in
`BihLaw/Validity/Generated/CantonUnskoSanskiZakonOProstornomUredjenjuIGradjenju.lean`.

## What each law changed (articles of the act as numbered then; current numbers in brackets where they differ)

| Law | Edits |
|---|---|
| 13/11 | čl. 4 st. (1) tač. ss) 'ili fizička' added; čl. 91 st. (2) 'i fizičkoj' deleted; čl. 92 new st. (2), the former st. (2) becomes (3); čl. 94 new st. (2); čl. 97 replaced; čl. 98 st. (6) replaced; čl. 105 replaced; čl. 131 st. (6) words; čl. 173 st. (4) deleted; čl. 184 'člana 98. stav (6)' → 'člana 97.', 'člana 105.' added; čl. 190 'Pravilnika' → 'Uredbe' |
| 19/11 | čl. 70a inserted (later replaced by 8/13) |
| 8/13 | čl. 25 replaced (eight paragraphs, st. (8) the contracts 'do dana stupanja na snagu ovog Zakona'); čl. 27 st. (6) [7] '5' → '10'; čl. 35 new st. (2); čl. 41 st. (1) words deleted; čl. 49 st. (1) replaced, st. (2)–(3) deleted, st. (4) becomes (2); čl. 60 st. (4) deleted; čl. 61 st. (1) tač. d) 'ostali'; čl. 64 new st. (7), st. (7) becomes (8) and is replaced, st. (8)–(9) [9–10] words, st. (10) [11]; čl. 70 new st. (3)–(4); čl. 70a replaced (st. (1)–(2)); čl. 71 st. (4) [6] replaced, st. (5)–(6) [7–8] words, st. (7) deleted; čl. 71a inserted (st. (1)–(9)); čl. 93 st. (2)–(3) words; čl. 94 st. (2) '150' → '200'; čl. 107 st. (1) tač. i), st. (2) words; čl. 108 st. (3) deleted; čl. 109 st. (2) replaced, new st. (3); čl. 110 st. (3) period; čl. 111 new st. (2); čl. 112 replaced; čl. 122 replaced; čl. 124 st. (1) tač. j); čl. 126 st. (1) 'do dana stupanja na snagu ovog Zakona' deleted, st. (4) the 6 months from the municipal decision → 'je do 31.12.2016. godine'; čl. 130 st. (2) replaced, new st. (3) (buildings 'izgrađeni do dana stupanja na snagu ovog Zakona'); čl. 132 st. (2) replaced; čl. 138 new st. (2); čl. 140 new st. (2)–(3), st. (2) becomes (4) and is replaced; čl. 163 replaced |
| 3/16 | čl. 23 st. (1) replaced; čl. 25 replaced (the same eight paragraphs, st. (8) as 8/13's); čl. 46 st. (5) word, st. (6) replaced, new st. (7)–(8); čl. 49 st. (1) end replaced; čl. 5 strikes 'član 5.' of the bill ('U Prijedlogu Zakona …', printed in the law); čl. 68 replaced; čl. 70a new st. (3); čl. 71a st. (2) deleted; čl. 92 new st. (4); čl. 94 st. (2) areas; čl. 109 st. (2) tač. c) and st. (3) replaced; čl. 112 deleted; čl. 115 st. (1) replaced, st. (5) tač. b) cut; čl. 120 new st. (4)–(5); čl. 125 new st. (3); **čl. 126 st. (3), (4), (5) replaced**: (3) the Assembly may adopt a special regulation on unlawful building, (4) 'Do donošenja propisa iz stava (3) ovog člana općine/grad će svojom odlukom … regulisati … u roku od 6 mjeseci od dana stupanja na snagu ovog Zakona', (5) requests until 31. 12. 2019; čl. 130 st. (2) tač. b)–c); čl. 162 st. (5) words, st. (6) replaced, st. (7) deleted. No transitional article of its own. |
| 15/20 | čl. 126 st. (5) '31. 12. 2019.' → '31. 12. 2021.' (adopted 28. 5. 2020, after the earlier day had passed) |
| 10/22 | čl. 11 st. (2) new tač. g); čl. 27 new st. (6) and (8), the others renumbered; čl. 107 st. (1) tač. f), new tač. p)–r), new st. (2); čl. 117 new st. (7); čl. 126 st. (5) '31. 12. 2021.' → '31. 12. 2023.' (after the earlier day had passed) |
| 23/23 | čl. 109 st. (2) tač. c) replaced; čl. 125 'osnovnog teksta' new st. (3) (3/16 had already added one) |
| 7/24 | čl. 107 st. (1) tač. p)–r) deleted, st. (2) replaced; čl. 109 st. (2) tač. c) replaced; čl. 125 replaced; čl. 126 st. (5) '31.12.2023.' → '31.12.2024.' (after the earlier day had passed); čl. 151 st. (1) words |
| 13/24 | Odjeljak Aa and čl. 62a–62d inserted; 'u papirnoj i/ili elektronskoj formi' in čl. 64 st. (2), 71 st. (2), 74 st. (2), 109 st. (2), 114 st. (1), 118 st. (7), 130 st. (2), 139 st. (1), 142 st. (3), 144 st. (3), 146 st. (1); čl. 64 st. (7)–(8) '10' → '8'; čl. 71 st. (4) [6] '20' → '10'; čl. 110 st. (3) '20' → '10'; čl. 125 replaced |
| 1/25 | čl. 107 st. (2) tač. c) replaced; čl. 126 st. (5) replaced: the municipal decisions of st. (4) stay in force until the special regulation of st. (3) |
| 8/26 | čl. 71, 91 st. (5), 107 (MH-154, applied in corpus/) |

## The deadlines 'od dana stupanja na snagu ovog Zakona'

Inside the act, 'ovaj Zakon' is the Zakon o prostornom uređenju i građenju, in force from 5. 7. 2011 (10/11 čl. 195,
the eighth day after 27. 6. 2011). Months are counted to the day of the same number.

| Provision | Whose text | Period on the literal reading | Decision |
|---|---|---|---|
| čl. 25 st. (8) | 8/13 (čl. 25 replaced), written again by 3/16 | none: contracts concluded and not carried out 'do dana stupanja na snagu ovog Zakona' stay in force | Dropped: no duty and no time limit. Read in the act, the day is 5. 7. 2011, not 28. 5. 2013 or 18. 2. 2016; that only decides which contracts are kept. |
| čl. 64 st. (6) | 10/11 (8/13 inserted st. (7) after it; no change) | six months, to 5. 1. 2012 | Dropped: the period ran while the text was in force (the Government's regulation appeared only in 3/16; lateness is a breach, not an impossibility). |
| čl. 82 st. (3) | 10/11 | five years, to 5. 7. 2016 | Dropped: the 2011 text, period ran with it. |
| **čl. 126 st. (4)** | **3/16** (in force 18. 2. 2016) | six months, to **5. 1. 2012** | **Candidate BIH-0569** (`impossible_duty`): the duty exists from 18. 2. 2016, four years after its period ended. The 2011 st. (3) had a similar duty, but 3/16 wrote a new one, conditioned on the cantonal regulation not yet adopted and 'u skladu sa ovim Zakonom', which now includes 3/16's own st. (5). A municipality whose decision departs from a provision as 3/16 wrote it cannot comply. Control: counted from 3/16's entry into force, the period runs to 18. 8. 2016 and can be met. |
| čl. 126 st. (5) | 1/25 | none ('ostaju na snazi do donošenja posebnog propisa') | Dropped: no time limit. Its earlier wordings set the last day for requests (8/13: 31. 12. 2016 in st. (4); 3/16: 31. 12. 2019; 15/20: 2021; 10/22: 2023; 7/24: 2024). 15/20, 10/22 and 7/24 each set a new day after the old one had passed, so requests had no open period from 1. 1. 2020 to 9. 6. 2020, from 1. 1. 2022 to 22. 4. 2022, from 1. 1. 2024 to 14. 3. 2024 and from 1. 1. 2025 to 16. 1. 2025. Since 1/25 there is no last day. That bars requests for a while; it is not a duty no one can meet. |
| čl. 128 | 10/11 | six months, to 5. 1. 2012 | Dropped: the 2011 text, period ran with it. Aligning with the legalisation rules 3/16 wrote is what the new čl. 126 st. (4) asks (BIH-0569), not čl. 128. |
| čl. 130 st. (3) | 8/13 | none: an exception for buildings 'izgrađeni do dana stupanja na snagu ovog Zakona' (5. 7. 2011 read in the act, 28. 5. 2013 read as 8/13's) | Dropped: a condition of an exception to what a request for a use permit must enclose, not a duty with a time limit. A request is not a duty, and the ban on using a building without a permit can be met by not using it (MH-155 on čl. 130 st. (2) tač. d)). |
| čl. 182, 183, 185 | 10/11 | one, one, two and three years from 5. 7. 2011 | Dropped: the 2011 text, periods ran with it. |
| čl. 184 | 10/11, words of 13/11 (in force 2. 8. 2011) | six months, to 5. 1. 2012 | Dropped: 13/11 added the regulations of čl. 97 and 105 (which 13/11 itself introduced) while 5 months and 3 days of the period were left (2. 8. 2011 to 5. 1. 2012), so the duty could be met. Its 'člana … 70. stav (4)' points to the paragraph 8/13 renumbered (6); that is a mechanical reference (MH-154 notes), not a finding. |
| čl. 189 | 10/11 | three months, to 5. 10. 2011 | Dropped: the 2011 text. |
| čl. 190 | 10/11, word of 13/11 | six months from the Uredba of čl. 98 st. (6) | Dropped: counted from the regulation's entry into force, not the act's. |
| čl. 192 | 10/11 | none: procedures pending 'do dana stupanja na snagu ovog Zakona' continue under it | Dropped: a transitional rule for procedures, not a duty. |

The other provisions the amending laws wrote were read for periods counted from the act's entry into force and for
other time limits. They have none of the first kind. Their own time limits run from a request, a decision or a
service (13/24's shorter periods in čl. 64, 71, 110; 3/16 čl. 120 st. (5); 7/24/13/24 čl. 125), and MH-155 read
those.

## Temporal scope

All provisions of the text in corpus/ have governed together since 22. 4. 2026 (8/26). Each provision's own start is
in `validity` (from 5. 7. 2011 for the 2011 text; the groups give the later starts). The six MH-155 candidates
(BIH-0545 to BIH-0550) all cite provisions of the text in corpus/, so they share at least the window from
22. 4. 2026. No pair is across a handover, and none is to be rejected by `not_genuine_of_endsBefore`. 8/26 čl. 4
keeps the earlier rules only for procedures begun before 22. 4. 2026, as MH-155 recorded. The gaps in čl. 126
st. (5) (above) and the 'ovog Zakona' readings of čl. 25 st. (8) and 130 st. (3) do not set two norms against each
other.
