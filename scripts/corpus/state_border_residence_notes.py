"""Notes (meta.json) on the acts of state_border_residence.py (MH-878)."""
UNREAD = (
    "2000/025, 2007/017, 025, 2013/016, 2014/091, 2015/015, 047, 049, 064, 066, 2016/027, 050, 073, 2017/031, 061, 063, 065, 2018/073, "
    "2019/018, 031, 047, 049, 051, 057, 058, 067, 071, 2020/003, 005, 009, 011, 019, 037, 042, 050, 2021/037, 055, 072, 2022/002, "
    "007, 009, 020, 032, 034, 036, 048, 052, 058, 061, 063, 088, 2023/033, 067, 069, 073, 089, 2024/001, 030, 045, 076, 2025/019, "
    "027, 055, 061, 080, 2026/001, 005")


def lists(found: str) -> str:
    return (f"The act lists of Službeni glasnik BiH 2000–2026 on sluzbenilist.ba (gazette_toc.py --gazette bih, read 2026-12-22, "
            f"MH-878) {found} Issues whose page lists no act and whose PDF was not conclusive are not covered: {UNREAD}.")


KONTROLA = [
    "Law of the Parliamentary Assembly of BiH, Službeni glasnik BiH 7/25 (14. 2. 2025), in force on the eighth day after publication "
    "(čl. 85). It replaced the Zakon o graničnoj kontroli 53/09, 54/10, 47/14 (čl. 83); the bylaws of that law apply until new ones "
    "are issued. Text of the act page on sluzbenilist.ba.",
    lists("list no act amending 7/25."),
    "References that do not fit, kept as printed: čl. 79 st. 2 takes 'drugi lični podaci … propisani odredbom člana 80. stav (1)', "
    "but čl. 80 is the penal article (čl. 79 st. 1 lists personal data); čl. 76 st. 3 and 4 cite 'članu 78. tač. a) i b)' "
    "without the paragraph; čl. 80 st. 2 tač. a) cites čl. 9 st. (4) for the duty to report that st. (5) sets; čl. 81 st. 1 tač. o) "
    "cites čl. 36 st. (5) for the ban that čl. 33 st. 8 sets; čl. 82 st. 4 tač. a) cites čl. 9 st. (6) for the regulation that "
    "st. (7) orders.",
    "čl. 82 repeats the duties to issue bylaws of čl. 9 to 78; its time limits agree with theirs.",
    "The page mixes Cyrillic letters into Latin words ('daljnјem' in čl. 2, 'Provjerа' in the heading of čl. 33); kept as printed.",
]
POLICIJA = [
    "Law of the Parliamentary Assembly of BiH, Službeni glasnik BiH 50/04 (9. 11. 2004, as the Zakon o Državnoj graničnoj službi), "
    "amended by 27/07 (10. 4. 2007, which renamed the service and the law) and 59/09 (28. 7. 2009).",
    "The text is the Parliamentary Assembly's 'Neslužbeni prečišćeni tekst (april 2021.)' (parlament.ba, law 1181), an unofficial text "
    "for internal use. It was compared word by word with 50/04, 27/07 and 59/09 in the copies of the Prosecutor's Office of BiH "
    "(tuzilastvobih.gov.ba): it differs from 50/04 only by the two amending laws.",
    lists("list no later amending act."),
    "čl. 17 and 23, deleted by 59/09, are left out of the consolidated text; they are kept here as '(brisano)'.",
    "čl. 11 st. 3 and 4 say the same: 59/09 replaced st. 3 and left st. 4.",
    "References the amendments left behind, kept as printed: čl. 16 st. 2 has a new director appointed 'u skladu s odredbama člana 12.', "
    "since 59/09 the article on the deputy director (appointment is in čl. 14); čl. 22 st. 3 excepts from 'člana 14. stav 3.' a "
    "condition of three years in the rank of chief inspector that the paragraph no longer has; čl. 9 st. 3 cites the article it stands in.",
    "čl. 7 and 15 name laws replaced since: the Zakon o nadzoru i kontroli prelaska državne granice (now the Zakon o graničnoj "
    "kontroli 7/25) and the Zakon o kretanju i boravku stranaca i azilu (now the Zakon o strancima 88/15 and the Zakon o azilu 11/16).",
    "čl. 22a and 23a are transitional provisions of 59/09: 'ovaj zakon' in them is 59/09.",
    "Kept as printed: 'Hecegovini' (čl. 7 tačka 3), 'njegov zahtjev,pružiti' (čl. 18 st. 1).",
]
PREBIVALISTE = [
    "Law of the Parliamentary Assembly of BiH, Službeni glasnik BiH 32/01 (28. 12. 2001), in force 30 days after publication (čl. 38), "
    "with the amending laws 56/08 (14. 7. 2008) and 58/15 (21. 7. 2015) applied.",
    "No consolidated text was found. 32/01 and 56/08 are the PDFs of the Agency for Identification Documents, Registers and Data "
    "Exchange (IDDEEA, 'Zakoni vezani za rad Agencije'), its copies and not gazette pages; 58/15 is the act page on sluzbenilist.ba.",
    lists("list no later amending act. Bylaws seen and not ingested: 39/02, 2/09, 10/26 among others."),
    "56/08 čl. 11 replaces the former name and abbreviation of the ministry in the whole law: 'MCPK' is read 'MCP' wherever it stands, "
    "although the law never prints the quoted phrase in one piece.",
    "References the amendments left behind, kept as printed: čl. 4 st. 2 excepts the cases of 'člana 9. stav 4.', but since 58/15 the "
    "person who need not deregister is in čl. 9 st. 5; čl. 8 st. 10 speaks of 'lice ili organ iz stava 8.', named in st. 9; "
    "čl. 7a st. 2 (58/15) refuses 'zahtjev za izdavanje uvjerenja' in an article on registration.",
    "čl. 8a st. 1: the five years for checking every registered residence run from the entry into force of 58/15.",
    "čl. 32 st. 3: item c) ends with a full stop and d) (58/15) follows. čl. 37 reads 'pitanja vezana za Prebivalište - boravište' "
    "where 32/01 had the personal number.",
    "Paragraphs are printed without numbers and cited by position, as the law itself does. Items are '1.' in čl. 3, 6, 30, 31 and 32 "
    "st. 1 and letters elsewhere.",
    "Kept as printed: 'Dražavljaninom' (čl. 3), 'zdrastvene' (čl. 8a st. 3), 'namenute' (čl. 32 st. 1). Two closing quotation marks of "
    "the amending acts, not part of the inserted text, were left out.",
]
STRANCI = [
    "Law of the Parliamentary Assembly of BiH, Službeni glasnik BiH 88/15 (17. 11. 2015), amended by 34/21 (4. 6. 2021, čl. 106 and "
    "109) and 63/23 (15. 9. 2023, 69 articles). It replaced the Zakon o kretanju i boravku stranaca i azilu 36/08, 87/12, except its "
    "asylum chapter, which stayed in force until the Zakon o azilu (čl. 145).",
    "The text is the Parliamentary Assembly's 'Neslužbeni prečišćeni tekst (novembar 2023.)' (parlament.ba, law 1210), an unofficial "
    "text for internal use. The PDF prints the words the amending laws deleted STRUCK THROUGH; they are left out (27 lines; list them "
    "with python3 scripts/corpus/struck_text.py corpus/state/zakon-o-strancima/raw/source.pdf).",
    "Compared word by word with the act page of 88/15, and every passage 34/21 and 63/23 insert was looked for in it: the text differs "
    "from 88/15 only by the amending laws. 63/23 čl. 54 and 56 replaced the provisions 34/21 had amended.",
    "The PDF draws the first lines of page 6 (the end of čl. 6) after the rest of the page; read in the order of their place on it.",
    "Two slips of the PDF corrected from 63/23: 'takvih poslovaili' (čl. 78 tač. d; the act replaces the full stop by 'ili') and "
    "'Zahtjev Zahtjev za odobrenje' (čl. 84 st. 7; the act has the word once). 'o o izuzetnom' (čl. 119 st. 8) is so in 88/15.",
    lists("list no later amending act."),
    "No norms yet: about 216,000 characters; their extraction is a follow-up issue of MH-878.",
]
