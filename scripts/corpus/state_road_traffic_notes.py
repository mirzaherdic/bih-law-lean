"""Notes on the consolidated Zakon o osnovama sigurnosti saobraćaja na putevima u BiH (state_road_traffic.py, MH-870)."""

NOTES = [
    "Law of the Parliamentary Assembly of BiH, Službeni glasnik BiH 6/06 (31. 1. 2006); in force eight days after "
    "publication and applied six months after that (čl. 256). Corrected in 75/06 and amended by 44/07, 84/09, 48/10, "
    "18/13, 8/17, 89/17, 9/18, 46/23 (two laws in one issue), 88/23 and 35/26 (19. 5. 2026: čl. 9, 42a, "
    "224, 234a, 234b, 235 and 235a, mostly on reckless driving).",
    "Text: the Parliamentary Assembly's own consolidation, 'Neslužbeni prečišćeni tekst (juli 2026.)' "
    "(parlament.ba, lawId=1235, posted 16. 7. 2026), an unofficial text for internal use. It covers all the acts above.",
    "The consolidation prints the words the later amendments delete STRUCK THROUGH, so a plain extraction reads them as "
    "law. They are found by the strokes drawn over them (state_road_traffic.py, --struck lists them) and left out: 133 "
    "stretches, among them all of čl. 199, 200 and 202 with the title '6. Trajanje upravljanja motornim vozilom' and "
    "čl. 221 (8/17), and items of čl. 74, 232–239. Each was read against the text of 8/17, 9/18, 48/10 or 35/26. The "
    "rest was compared with 6/06 article by article: the unamended articles differ only by the replacements of words 48/10 "
    "čl. 1 orders and by spelling, and the inserted texts of 48/10, 8/17 and 35/26 were found in it.",
    "Deleted articles are kept as '(brisano)': čl. 181, 201 and 229 (48/10, left out by the consolidation), čl. 199, "
    "200, 202 and 221 (8/17, struck through).",
    "The act lists of Službeni glasnik BiH 2006–2026 on sluzbenilist.ba (gazette_toc.py --gazette bih, read "
    "2026-12-22, MH-870) list no other amending act. "
    "Issues whose page lists no act and whose PDF was not conclusive are not covered: 2007/017, 025, 2013/016, "
    "2014/091, 2015/015, 047, 049, 064, 066, 2016/027, 050, 073, 2017/031, 061, 063, 065, 2018/073, 2019/018, "
    "031, 047, 049, 051, 057, 058, 067, 071, 2020/003, 005, 009, 011, 019, 037, 042, 050, 2021/037, 055, 072, "
    "2022/002, 007, 009, 020, 032, 034, 036, 048, 052, 058, 061, 063, 088, 2023/033, 067, 069, 073, 089, "
    "2024/001, 030, 045, 076, 2025/019, 027, 055, 061, 080, 2026/001, 005.",
    "References the amendments left behind, kept as printed: čl. 227 cites čl. 45, 222 st. (1), 223 and 225 st. (1) and "
    "(3) for the driving ban, the seizure and the retention of the licence, which čl. 222–224 and the penal articles "
    "govern; čl. 186 st. (11) cites 'stava (9)', which 48/10 deleted (the sign is in st. (10)); čl. 235 st. (3) excepts the "
    "driver 'iz stava (1) tačke 27)' and čl. 246 st. (1) cites tač. 33) of čl. 235, both deleted; čl. 236 tač. 25 fines "
    "giving a vehicle to a person 'iz člana 172. stav (3)', the candidate who may drive with an instructor (st. (5) is "
    "meant); čl. 252 tač. 18 empowers the minister to regulate driving time under čl. 202, which is deleted; čl. 236 and "
    "238 cite 'člana 118. stav (1)' of an article without numbered paragraphs.",
    "Numbering kept as printed: čl. 9 has no tač. 17 and 82, čl. 186 no st. (9), čl. 233 no st. (3), and the lists of "
    "the penal articles have gaps where items were deleted. čl. 184 and 195 number items '1.' (čl. 195 'tač. 2' as '2)'). "
    "Kept as published: 'je je' (čl. 9 tač. 32), 'sabraćaju' (čl. 33a, 236), 'poduslovom' (čl. 126 st. (1)), "
    "'registracji' (čl. 212), '7. 500 kg' (čl. 185 st. (6)), '11, 5 t' (čl. 16 st. (3)).",
]
