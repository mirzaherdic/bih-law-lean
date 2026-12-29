# Sources: Federation of BiH: medicines, tobacco, accreditation and financial consolidation of health institutions

Part of `corpus/sources/fbih.md`.

## Medicines, accreditation, tobacco, financial consolidation (MH-3093)

Ten acts, built by `scripts/corpus/fbih_medicines_tobacco_consolidation.py` (quirks: each act's `meta.json` notes). Probed on 2026-12-29.
`B` = `https://fmoh.gov.ba/uploads/files/` (Federal Ministry of Health, gazette pages unless noted); the exact file names are in `source_urls`.

| Act | Text taken | Compared with |
|---|---|---|
| Zakon o lijekovima 109/12 | B, text layer, three languages | old register `fbihvlada.gov.ba/bosanski/zakoni/2012/zakoni/34bos.html` (listed there under 110/12), word for word |
| Accreditation law 59/05 | B, a retyped copy | gazette pages of 59/05 at `mz.ks.gov.ba/sites/mz.ks.gov.ba/files/2023-08/broj-59_akaz.pdf` (outlines: `render_outlines.py FILE PAGE OUT.png`), read by eye: a paragraph break of čl. 33 and a hyphen corrected |
| its amendments 52/11, 6/17 | B; 52/11 in a YU font (`yu_font.decode`) | also `…/2011/zakoni/21bos.html` in the old register |
| Tobacco law 38/22 | B | Government's register `fbihvlada.gov.ba/bs/24-zakon-o-kontroli-i-ogranicenoj-upotrebi-duhana-…`, word for word |
| Tobacco rulebooks 41/24 (smoking rooms; signs) | B, three languages; the signs as drawings only | each other's language versions |
| Financial consolidation 34/22 | B | Government's register `fbihvlada.gov.ba/bs/23-zakon-o-finansijskoj-konsolidaciji-…`, word for word |
| its correction 77/22, not named in the issue | the Parliament's page `parlamentfbih.gov.ba/v2/bs/propis.php?id=811` | gazette page not read |
| Rulebooks 52/22 (documents; programme) | B, one language each (Croatian; Bosnian) | none found |
| Rulebooks 101/22 (commission; quarterly reports) | B; the second a scan, Croatian text transcribed | the first: its language versions |

- **Act lists** 2003 to 101/26 (`gazette_toc.py --gazette fbih`, matches LIJEK, DUHAN, AKREDITAC, KONSOLIDACIJ, PUSENJ, ISPRAVK): no other amendment. Not conclusive: 2012/072, 2018/090, 2019/059, 061, 2022/004, 005.
- **Seen in the lists, not ingested**: on the Agency, 68/05 (start of work), 94/07, 96/14, 31/16 (statute), 57/11, 79/13, 19/17, 28/18 (its board); labelling of tobacco packages 57/11 (still applied, 38/22 čl. 42 st. 2);
  medicines 104/13 (import), 36/11, 60/12, 82/14, 55/13, 98/14 (lists of the solidarity fund and their criteria), the lists in force 91/26 (three decisions); decisions on single hospitals and the commission 87/22, 88/22, 90/22, 99/22, 30/23, 16/26.

### Medicine bylaws: found, left to the next ingest issue

`K` = `https://mz.ks.gov.ba/sites/mz.ks.gov.ba/files/2023-08/` (Ministry of Health of Canton Sarajevo; the `%25` is part of the names).

| Bylaw | File |
|---|---|
| Prescribing and dispensing 42/11 (13. 7. 2011) | K`Pravilnik%2520o%2520uvjetima%2520za%2520propisivanje%2520i%2520izdavanje%2520lijekova%2520na%2520malo%2520SLn%2520FBiH%252042-11.pdf`: page images, legible, no text layer |
| 64/11 (3. 10. 2011) | K`Izmjene%2520i%2520dopune%2520pravilnika%2520za%2520izdavanje%2520lijekova%2520na%2520malo.pdf`: image strips |
| 82/11 (7. 12. 2011) | K`broj%252082%2520od%252011%2520propisivanje%2520lijekova.pdf`: YU font |
| Lists of medicines, criteria 45/13 (12. 6. 2013) | K`34%2520broj%252045%2520od%252013.pdf`: Unicode text layer |
| 7/19 (6. 2. 2019) | K`izmjena_pravilnika_o_llmicrosoft_word_-_broj007.pdf`: Type 3 fonts without Unicode (`type3_text.py`, `fbih_pharmacy_rulebooks.py`) |
| Medicines in health institutions 28/18 (13. 4. 2018) | K`lijekovi_u_zu_microsoft_word_-_broj028.pdf`: Type 3 fonts. `primjena_lijekova_u_zu_pravilnik.pdf` is only a circular letter |
| Lists of medicines, amendment **72/22** (9. 9. 2022) | **not found**: fmoh.gov.ba pages, mz.ks.gov.ba lists and nodes 7540–7730, uip-zzh.com lists, Wayback CDX of fmoh.gov.ba uploads, three web searches |
