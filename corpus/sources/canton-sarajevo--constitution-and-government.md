# Sources: Kanton Sarajevo: Constitution, Government and administration

Part of `corpus/sources/canton-sarajevo.md`, which names the other parts.

## Kanton Sarajevo: Constitution and law on the Government (MH-2054)

Gap found in MH-2042. Recipe: `scripts/corpus/ks_constitution_government.py` (sources and notes: `ks_constitution_government_notes.py`, with the SHA-256 of each file); edit lists
`scripts/corpus/amendments/canton-sarajevo-ustav-kantona-sarajevo.json` and `canton-sarajevo-zakon-o-vladi-kantona-sarajevo.json`. Read on 2026-12-25.

| Act | Gazette (Službene novine KS) | Status |
|---|---|---|
| Ustav Kantona Sarajevo | 1/96 (11. 3. 1996); corrections 2/96 (20. 5. 1996), 3/96 (14. 6. 1996); Amendments I–XIII 16/97, XIV–XV 14/00, XVI–XVIII 4/01, XIX–XLII 28/04 (proclaimed in 31/04), XLIII–XLIX 6/13 (the proclamation also in 5/13), L–LVII 31/17 | **Ingested**, amendments applied; 67 articles |
| Zakon o Vladi Kantona Sarajevo, novi prečišćeni tekst | 36/14 (11. 9. 2014), correction 37/14 (18. 9. 2014) | **Ingested**, official consolidated text, correction applied; 38 articles |
| The law's earlier texts | 7/96, 10/96, 20/98, 4/01, 16/03, 18/03 (correction), 24/03 (consolidated), 38/13 | Not read; in 36/14 |

Files used (three lists: `https://skupstina.ks.gov.ba/node/1083565`, `https://mup.ks.gov.ba/propisi_svi`, `https://mpu.ks.gov.ba/propisi`):

| File | Kind | Use |
|---|---|---|
| Assembly, `/sites/default/files/2024-08/Ustavkantona_0.pdf` | Retyped, Unicode, 'ž' partly as '‘'; 1/96, the corrections and Amendments I–XLII one after another | Text of 1996, Amendments XIV–XLII |
| Ministry of the Interior, `/sites/default/files/2023-05/amandmani_na_ustav_ks_16_1997.pdf`, `ispravka_ustava_ks_2_1996.pdf`, `ispravka_ustava_ks_3_1996.pdf` | Gazette pages, YU font | Amendments I–XIII; the corrections (they concern provisions replaced since) |
| Ministry of Justice, `/sites/mpu.ks.gov.ba/files/2023-10/Ustav%2520Kantona%2520Sarajevo%2520za%2520amandmanima.pdf` (the address has `%25`) | The Assembly's file, then the gazette pages of 6/13 in the YU font | Amendments XLIII–XLIX |
| Ministry of the Interior, `amandmani_l-lvii_za_web.pdf` | Gazette pages of 31/17, YU font | Amendments L–LVII |
| Ministry of the Interior, `zakon_o_vladi_kantona_sarajevo.pdf` | Gazette pages of 36/14 (3) and 37/14 (1), YU font | The law and its correction |

- **Not used**: the Ministry of the Interior's `ustavkantona_0.pdf` and `kamerniteatar55.ba/docs/_Ustav-Kantona-Sarajevo.pdf` (the Assembly's file, byte for byte); its `ustav_ks_14-00.pdf`, `ustav_ks_4-01.pdf` (retyped, the same words); the Assembly's
  `AmandmaniUstav.pdf` and `31-17.pdf` (the texts as adopted; 31-17 compared word by word with the gazette: the same words, only punctuation differs).
- **Reading the YU pages**: `ks_internal_affairs.lines_of` with word gaps from 0.08 em; with the default gap whole lines run together.
- **Consolidated text of the Constitution**: none on the three lists; paragraf.ba has one of its own (a commercial edition, not opened).
- **Not seen**: the gazette pages of 1/96, 14/00, 4/01 and 28/04.
- **Amendment check**: act lists 1996 to 2026 (`gazette_toc.py --gazette ks`; USTAV, AMANDMAN, O VLADI KANTONA, ISPRAVK); the issues that could not be checked are named in each `meta.json`.
- **Norms**: none yet; what a reader has to know is in `corpus/notes/canton-sarajevo.md`.
