"""Notes for meta.json of the Zapadnohercegovački kanton Zakon o proračunima (MH-1038); used by zzh_budgets.py."""

NOTES: list[str] = [
    "Original text: 30/20 of 23. 12. 2020 (item 561, pp. 808-823; adopted at the Assembly's 20th session on the same "
    "day, Broj: 01-02-1-XX-1266/20); in force on the eighth day after publication (čl. 104: 31. 12. 2020); it ended the "
    "earlier law (3/07 – prilog, 3/09, 22/14). Amended by 41/23 of 28. 12. 2023 (item 900, pp. 1407-1414; 13th session, "
    "Broj: 01-02-1-XIII-1660/23; in force 1. 1. 2024), 12/25 of 3. 6. 2025 (item 448, p. 694; 21st session, Broj: "
    "01-02-1-XXI-590-1/25; in force 11. 6. 2025) and 8/26 of 9. 4. 2026 (item 396, pp. 562-563; 25th session, Broj: "
    "01-02-1-XXV-358/26; in force 17. 4. 2026). No official consolidated text was found: the three are applied here "
    "(scripts/corpus/amend.py; every inserted word found in the amending law).",
    "Source: the gazette's pages with a text layer, posted by the canton's inspection administration (uip-zzh.com, "
    "'Legislativa'). Text as read (scripts/corpus/zzh_budgets.py): printed lines joined, the contents list on the first "
    "page of 30/20 left out, Cyrillic letters that look like Latin ones in čl. 29 st. (2) written as Latin.",
    "How 41/23 was read: its čl. 17 inserts st. (2) to (4) in čl. 24 and does not renumber the old (2) and (3), so čl. 24 "
    "prints both numbers twice; norms on the old two sit on the article. Its čl. 9 deletes item k) of čl. 15 and l) becomes "
    "k). Its čl. 29 replaces čl. 79 without giving a title; the old title is kept. Its čl. 2, 8 and 19 rename chapters III "
    "and IV and division D. ('ODJELJAK D.' kept). Closing quotation marks missing in the amending law were supplied to find "
    "the end of the inserted text, not written into the articles.",
    "Not in the articles: 41/23 čl. 34 (the minister's rulebook of čl. 24 within 30 days, the budget users' own acts within "
    "90 days of the rulebook), čl. 35 (the decree of 23/19, 13/21 and 20/21 applies until then) and čl. 36, and the final "
    "articles of 12/25 and 8/26 (entry into force).",
    "References and time limits left behind: čl. 30 st. (3) still has the draft and the programme sent to the federal "
    "ministry by 1 June and 5 October, though st. (1) d) and h) now allow 15 June and 25 October for them; čl. 22 st. (1) "
    "cites čl. 20 st. (3) f), now the plan of multi-year capital investments; čl. 36 st. (4) 'odlukom iz stavka (2)' (the "
    "decision is in st. (1)); čl. 27 st. (5) keeps 15 October while (6) and (7) were replaced; čl. 101 c) cites no article "
    "(the rule is čl. 55 st. (1)); čl. 103b applies from the budget cycle for 2023, before 41/23 was in force. Kept as "
    "printed.",
    "Wording: the reserve is 'tekuća rezerva' in čl. 26 st. (4) and 'tekuća zaliha' in čl. 58, 3% in both; čl. 2 item nnn) "
    "ends with a full stop before ooo); slips kept as printed: 'Pravilniku stavka (1)', 'planiranje rad', 'pojednih'.",
    "Programme budgeting (čl. 103a) applies from the budget cycle for 2028 (12/25 changed 2027) and, like the rules on "
    "multi-year capital investments (čl. 103b), not to cities and municipalities.",
    "Amendment check (2026-12-23, MH-1038): the inspection administration lists 30/20, 41/23, 12/25 and 8/26, and the 2026 "
    "budget execution law as amended by 14/26 (10. 6. 2026) cites the same four. No later amendment was seen on the "
    "Assembly's pages that opened; some did not. The gazette's own lists need a login and were not read.",
]
