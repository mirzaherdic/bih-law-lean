"""Notes of the state civil service law's meta.json (MH-1516), kept apart from the recipe for their length."""

NOTES = [
    "**Not an official consolidated text.** Base: the consolidated text the Parliamentary Assembly publishes (parlament.ba, "
    "lawId=1207, September 2023, marked unofficial), which ends with 93/17. The project applied the later law 18/24 (15. 3. 2024) "
    "itself, from its act page on sluzbenilist.ba.",
    "History: the High Representative imposed the law (12/02, 6. 6. 2002); the Parliamentary Assembly adopted it (19/02, 25. 7. "
    "2002). Amended by the High Representative's decision 8/03 (3. 4. 2003), whose changes 35/03 (12. 11. 2003) adopted, by the "
    "High Representative's law 17/04 (10. 5. 2004), which 32/07 (30. 4. 2007) adopted, and by the laws 4/04, 26/04, 37/04, 48/05, "
    "2/06, 43/09, 8/10, 40/12, 93/17 and 18/24.",
    "Deleted text: the consolidation prints čl. 36 to 44 with 42a, čl. 63 st. 4 item e), čl. 68 and čl. 69 struck through "
    "(struck_text.py). 43/09 čl. 33 deletes exactly these, and čl. 35 st. 2, which the consolidation already leaves out. The "
    "deleted articles stand here as '(brisano)'.",
    "Compared before 18/24 was applied: every line was looked up in the gazette pages of 12/02, 19/02 and the amending laws that "
    "the Agency for Civil Service had posted, and in the Agency's own integral text. Lines found in none of them have words an "
    "amending law changed; they are counted per article in EDITED (scripts/corpus/state_civil_service.py) and were read by hand "
    "against those laws. Limits: the copy of 19/02 lacks its last page, so čl. 63 st. 4 item d) 2) to čl. 70 were compared with "
    "12/02 and the integral text; 43/09 was read in the Croatian edition, its Bosnian wording compared only with the integral "
    "text; the text of 8/03 was not read.",
    "Corrected against the amending laws: čl. 18 st. 1 b) (the consolidation adds 'i savjetnika'; 37/04 čl. 4 does not); čl. 22 "
    "st. 1 f) (a leftover 'u' after words 43/09 čl. 7 deletes); 'diplomatskokonzularnu' to 'diplomatsko-konzularnu' (48/05 čl. 3).",
    "Kept as printed: čl. 4a 'st.l.' (the letter l for the figure 1, also in 18/24 čl. 1); two paragraphs numbered 4 in čl. 6 "
    "(4/04 and 26/04); 'zadatake' (čl. 14 st. 1); 'Sekretara domova' (čl. 18 st. 4); 'navršilo', 'ostvarilo' (čl. 22 st. 1 e)); "
    "'eniteta' (čl. 32a). 18/24 čl. 5 prints a full stop inside the sentence it writes; it is left out.",
    "References that later renumbering left behind, kept as printed: čl. 19 st. 1 and 2 cite čl. 32 st. 4 (the Agency's rulebook "
    "on transfers), which is st. 3 since 43/09; čl. 29 st. 5 cites the reserve list of 'čl. 28 st. 3', which is st. 5; čl. 63a st. "
    "9 a) cites 'čl. 28 st. 8' for annulling an advertisement, which čl. 21a governs; čl. 63a st. 10 c) cites čl. 28a for "
    "trainees, though čl. 28a governs fixed-term employment.",
    "čl. 62a st. 8 (18/24 čl. 18): the register of employees is due within two years of the entry into force 'of this law', that "
    "is, of the amending law 18/24. Not in the articles: 43/09 čl. 34 (bylaws within six months).",
    "Amendment check (2026-12-24): act lists of Službeni glasnik BiH 2002 to 2026 (gazette_toc.py --gazette bih, 'DRŽAVNOJ SLUŽBI' "
    "and 'DRŽAVNIM SLUŽBENICIMA'): no amending act after 18/24. Issues whose list names no act and whose PDF was not conclusive: "
    "2007/17, 25; 2013/16; 2014/91; 2015/15, 47, 49, 64, 66; 2016/27, 50, 73; 2017/31, 61, 63, 65; 2018/73; 2019/18, 31, 47, 49, "
    "51, 57, 58, 67, 71; 2020/3, 5, 9, 11, 19, 37, 42, 50; 2021/37, 55, 72; 2022/2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88; "
    "2023/33, 67, 69, 73, 89; 2024/1, 30, 45, 76; 2025/19, 27, 55, 61, 80; 2026/1, 5.",
    "Not searched: decisions of the Constitutional Court of BiH on this law.",
]
