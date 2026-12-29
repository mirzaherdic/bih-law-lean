# Sources: Brčko District: the Statute, elections, political parties, deputies and immunity

Part of `corpus/sources/brcko.md`, which names the other parts; moved here word for word.

## Statute, Amendment I (MH-1153)

| Legal order | Act | Source | Status |
|---|---|---|---|
| brcko | Amandman I na Statut Brčko distrikta Bosne i Hercegovine (No. 01-02-1735-K/26, 16 December 2026; Službeni glasnik Brčko distrikta BiH 40/26) | Assembly, Važni dokumenti: `/images/dokumenti/ba/1735._Amandman_I_na_Statut_Brcko_distrikta_Bosne_i_Hercegovine_BOS.pdf` (Bosnian, one page, text layer, file of 18 December 2026); Croatian `/images/dokumenti/hr/…_H.pdf`, read to compare. `amandman1.pdf` on the same page is listed under the Constitution of BiH (its Amendment I; not opened) | **Applied** to čl. 41 st. 2 (`scripts/corpus/constitutions.py`). The gazette number is the page's label ('40-26'); the issue itself and its day were not read (bdcentral.net: connection timed out, 2026-12-24) |

The Assembly's server refused some connections on 2026-12-24: fetch one file at a time and retry after a few seconds.

## Elections, political organisations, party financing, immunity, deputies (MH-2869)

Built by `scripts/corpus/brcko_elections.py` from the Assembly's register (`skupstinabd.ba/3-zakon/ba/`, addresses in `meta.json`). Read on 2026-12-29.

| Act, gazette | File in the register | SHA-256 | Use |
|---|---|---|---|
| Izborni zakon Brčko distrikta BiH, 17/08 | folder 'Izborni zakon Brc--ko Distrikta', '001 17-08 …' | `30f9dcbd6436dd29775d0bef03dc20a9947d72a1834f2f6b16714951c17036b5` | the text |
| 43/08 | the same folder, '002 43-08 …' | `e7d6b6cfd165a5790b73dbf77525ee07a5881be84af6b31ae1ead7bb2bc4b7b5` | applied |
| 49/18 | the same folder, '003 49-18 …' | `e6aebcc47345d11ffbc064edb2250c76a2ffb1f8d0f31492cd9edabc54227944` | applied |
| Zakon o političkim organizacijama, 12/02 | folder of that name, '000 12-02 …' | `9208c1fb11cca0f4aad09796cfc077a69316b6bebc0458ee6c8d897149af54f1` | the text |
| 19/07 | the same folder, '000 19-07 …' | `cb29373b9ac8b4caf1ce55bbd17c01485a4815b9fc08b28dfb8cfa5372d829cd` | applied |
| 2/08 | the same folder, '000 02-08 …' | `b2b09f0167f205b1c1eef5b03fe0cae38465133c32b294de20ee54841a0520ba` | applied |
| Zakon o finansiranju političkih stranaka iz budžeta, 29/04 | folder 'Zakon o finansiranju politic--kih stranaka', '000 29-04 …' | `7a2f5d08ecf8c6add76e43a23c02c20afb83e8a34170af08beb891e612486924` | the text |
| 14/07 | the same folder, '000 14-07 …' | `4f50fbe5ab1729a5eb7c332aa853a8c4d835543832df45371d8f9b3a9523daec` | applied |
| 19/07 | the same folder, '000 19-07 …' | `d76242a9e90d74cd273f1953926604c125582d8a7d28d5e8701e24e50bf9c6f0` | applied |
| Zakon o imunitetu, 2/03 | folder of that name, '000 02-03 …' | `b2f54494a23165969317f7362349a81829876a4a73a23c96b0a95f1db030373a` | the text |
| Zakon o poslanicima Skupštine, 6/18 (official consolidated text) | folder 'Zakon o zastupnicima Skups--tine Brc--ko distrikta BiH', '008 06-18 …' | `41aac382d19d170fd3da9fe4ec88757eb7908c9d0f10e75df03d2fbe867d9414` | the text |
| 8/19 | the same folder, '009 08-19 …' | `e42af4cfecf7b45e0404c6e1dff0531cdb76765f395cf82fe4fcdf21e968d687` | applied |
| 10/19 | the same folder, '010 10-19 …' | `3d0da3989b939c44cd4cd8ceb732f58e2b99c881eb8368fe01ea53b01e0ce605` | applied |
| 21/22 | the same folder, '011  21-22 …' | `7098ca8a9778f2cfe5ef4d847ff62e5ed19dabcf93ae13a8498bd53d28b4ac07` | applied |

- **Second copies** (izbori.ba, `?Lang=3&CategoryId=40&Tag=98`, folder `/Documents/documents/ZAKONI/`), scans without a text layer, read as images: `IZ_BRCKO_DISTRIKT-BOS.PDF` (17/08, gazette pages 561-565, 13 May 2008),
  `BD/Izmjene_Izbornog_zakona_Brcko_distrikta-bos.pdf` (49/18, pages 1-2, 1 November 2018) and `DOC010_IzBrC.pdf` (43/08, the annex of the Supervisor's order of 24 October 2008, not the gazette page).
- **Amendment check**: the Bosnian, Croatian and Serbian folders name no other gazette number (the Croatian folder on political organisations lacks 19/07). The folders on political organisations and deputies also hold the
  Assembly's unofficial consolidated versions; compared word for word with the texts built here, they differ only in misprints and in the last article, where they give the days of entry into force.
  `gazette_toc.py` does not cover the District's gazette.
- **Numbers**: 21/22 calls the second amendment of 2019 '9/19'; the file name and the unofficial version have 10/19. For the other acts than the election law the gazette pages were not read.
- **Files**: 12/02, 29/04 and 2/03 are Win2PDF files (`win2pdf.py`); the general reader drops article headings at the top of a page as running headers there and in 17/08, so the recipe protects them.
  17/08 has č, ć, đ, Č in three subset fonts without an encoding.
- **Access**: the server stopped answering for a while during a series of page requests four seconds apart. A failed request then leaves the previous file in place: delete the output first.
- **Not ingested**: the election law 20/03, repealed by 17/08 čl. 10.1; the single acts consolidated in 6/18; the Assembly's Poslovnik (17/08, 20/10, 4/13, 31/13), which 14/07 čl. 3 leaves the sharing of party money to.
