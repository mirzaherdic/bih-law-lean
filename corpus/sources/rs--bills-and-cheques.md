# Sources: Republika Srpska: bills of exchange and cheques

Part of `corpus/sources/rs.md`, which names the other parts.

## Bills of exchange and cheques (MH-3155)

Recipe: `scripts/corpus/rs_bills_cheques.py` (`--offline` rebuilds from `raw/`, `--only SLUG` one act). The Ministry of Finance of RS lists the acts on its page for
payments (`/sr-SP-Cyrl/Vlada/Ministarstva/mf/PAO/Pages/default.aspx` on vladars.net; snapshot `http://web.archive.org/web/20240424184312/`), each as a PDF of the gazette
pages under `/sr-SP-Cyrl/Vlada/Ministarstva/mf/Documents/`. The live site refuses connections from here, so all were read in the Wayback Machine.

| Act | Gazette | File, snapshot | SHA-256 | Use |
|---|---|---|---|---|
| Закон о меници | 32/01 (14. 7. 2001), pp. 720–730, No. 846 | `Закон о мјеници СГ РС 32_01.pdf`, 20220120110353 | `af30d620ca35dfa72c1501aee75c02edb6f86ffd7f408c51a71f76f809345eb2` | **Ingested** (116 articles): a scan, transcribed |
| Закон о чеку | 32/01 (14. 7. 2001), pp. 718–720, No. 845 | `Закон о чеку СГ РС 32_01.pdf`, 20220120112232 | `a20baae3f47a6372c7f6d70b8f336b7411a9605510c3c01c1010a954580d8f1f` | **Ingested** (30 articles): a scan, transcribed |
| Правилник о обрасцу менице и накнади за посредовање | 55/01 (2. 11. 2001), pp. 1129–1130, No. 1341 | `Правилник о обрасцу … 55_01.pdf`, 20221208083141 | `07f9749f290c9020a60757217fefebd45dea5de73ee06a249e42b5953d826607` | **Ingested** (10 articles): a scan, transcribed |
| | 87/05 (30. 9. 2005) | `Правилник о измјени … 87_05.pdf`, the snapshot nearest 2024 | `d9a367f42073dbca70282561ce31db036d8c24c14cd708e9c8231071e5972092` | applied: čl. 2 |
| | 116/08 (11. 12. 2008) | `… 116_08.pdf`, vladars.rs, 20251123182007 | `22d7c4a382656a9691009cd9b5314b1c6bd9d6ce01e009c563a118a5c9dcde9f` | applied: čl. 4, 6, 7 |
| | 33/09 (28. 4. 2009) | `… 33_09.pdf`, 20221208204251 | `d3248809e0c07c2f07af2982a5441f9adf15fb3c643c383b94ad934dd5af46e4` | applied: čl. 3, 9 |

- **Snapshots cut at 1 MiB**: the snapshots of the two laws of 2019 and of December 2022 hold only the first 1,048,576 bytes. The ones in the table are
  whole (4,809,279 and 1,284,497 bytes).
- **Reading**: the scans have no text layer. Each transcription (`scripts/corpus/transcribed/`) was compared word by word with the FBiH law on the same
  subject, and the differences looked at on the page. Slips of the print are kept and listed in `meta.json`. The three amending acts have a text layer in the
  YU font `CirTimes` (`yu_font.cyrillic_paragraphs`), which drops the quotation marks.
- **Amendments**: `gazette_toc.py --gazette rs`, 1992 to 2026, by the titles МЕНИЦ, МЈЕНИЦ, ЧЕК; the same words in every issue page, also
  of issues with no readable list. They name the acts above, and no amendment or repeal of either law. Other acts with "чек" are decrees and instructions of
  1995 and 1998 on cheques of citizens and the decree on carrying cash and cheques over the border (16/05, 15/07, 46/17), not ingested. The Assembly's
  list of laws (from December 2003) has none; the Ministry's page lists both laws with 32/01 alone.
- **Issues not conclusive** (no act listed): 1992: 002, 003, 004, 005, 006, 007, 008, 009, 010, 011, 012, 013, 014, 015, 016, 021; 1993: 005, 009, 013, 015, 017, 018, 024, 027; 1994: 003, 007, 008, 010, 011, 012, 018, 019, 020, 024, 028, 032; 1995: 008, 010, 011, 017, 026; 1996: 002, 005, 006, 012, 013, 015, 022, 030; 1997: 002, 003, 004, 010, 014, 017, 021, 022, 024, 031, 032, 034, 036; 1998: 003, 008, 010, 012, 015, 019, 022, 023, 024, 032, 034, 036, 037, 039; 1999: 001, 004, 006, 017, 018, 019, 025, 026, 027, 029, 030, 033, 035, 036, 040; 2000: 004, 006, 013, 020, 025, 027, 030, 033, 038, 044; 2001: 002, 003, 007, 012, 013, 016, 018, 020, 022, 023, 027, 030, 031, 032, 033, 034, 036, 038, 039, 040, 041, 043, 046, 049, 050, 051, 052, 053, 057, 058, 059, 060, 065, 066, 067, 069, 070; 2002: 001, 021, 029; 2003: 004, 025, 046, 072; 2004: 079; 2006: 048, 055, 080, 089, 096, 114; 2007: 021, 025, 033; 2008: 050, 058, 082, 109, 119; 2010: 045, 048, 051, 130; 2012: 050, 080, 108; 2014: 039, 105; 2016: 075, 099; 2018: 055, 110; 2020: 113; 2021: 003; 2022: 116; 2024: 074, 104.
- Commercial and law-office copies (paragraf.ba, podaci.net, advokat-prnjavorac.com) were seen in search results and not used.
