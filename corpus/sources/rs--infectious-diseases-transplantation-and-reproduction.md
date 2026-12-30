# Sources: Republika Srpska: infectious diseases, infertility, transplantation, transfusion, abortion

Part of `corpus/sources/rs.md`, which names the other parts.

## Infectious diseases, infertility treatment, transplantation, transfusion and abortion (MH-3098)

Six laws built by `scripts/corpus/rs_medical_laws.py` (`--offline` rebuilds from `raw/`). Read on 2026-12-30. The exact addresses, with archive timestamps, are in `scripts/corpus/rs_medical_laws.json`.

| Act | Source | Second copy |
|---|---|---|
| Infectious diseases 90/17 | text adopted by the National Assembly, Cyrillic Word file (archived) | the Assembly's Latin file: no word differs |
| – decree with the force of law 42/20 | whole gazette issue, edition in the language of the Bosniak people, `vukosavlje.gov.ba/ba/images/Uredba_sa_zakonskom_snagom.pdf` | two provisions quoted in Serbian: Constitutional Court of Republika Srpska (`ustavnisud.org/OdlukeTxt.aspx?id=4385`), bill for 63/22 |
| – 98/20, 63/22 | texts adopted by the National Assembly (archived) | none |
| Infertility treatment 68/20 | text adopted by the National Assembly, Cyrillic (archived) | the Assembly's Latin file: no word differs; čl. 1 to 3 also on a gazette page in `nosbih.ba/files/2020/07/20200713-cyr-Zakon-o-elektricnoj-energiji-RS.pdf` |
| Transplantation of organs 14/10; of tissues and cells 14/10 | texts adopted by the National Assembly (archived) | the Ministry's PDF copies (archived): identical |
| Transfusion activity 44/15 | gazette pages, `spu.ba/wp-content/uploads/2018/02/1.d_Zakon_o_izmjeni_zakona_o-visokom_obrazovanju_44.2015.pdf` (named after another law of the issue) | the Government's proposal of May 2015 (archived); differences are listed in the script's specification |
| Abortion 34/08 | text adopted by the National Assembly (archived) | the Ministry's PDF copy (archived): identical |

- **Hosts that did not answer directly**: narodnaskupstinars.net, zdravstvo-srpske.org, vladars.rs, vladars.net. Their files were read through web.archive.org, which answers a few dozen requests and then returns 429.
- **Act lists** of Službeni glasnik Republike Srpske 2008 to 2026 (`gazette_toc.py`), read by title: no amendment besides those applied. Issues without a readable list are named in each `meta.json`.

### Not found

- **Correction of the infertility law, 85/20** (25 August 2020). The act list and later rulebooks name it; its text was not found by web search in both scripts, and the gazette posts only contents pages. The ingested text is the one the Assembly adopted. **What the correction changes is not known**: say so when a finding depends on the exact words of this law.
- **Decree 42/20 in Serbian.** Searched in both scripts; only the Bosniak-language edition was found. The words it added are that edition's words put in Cyrillic, except čl. 43 st. 2 t. 10 and čl. 50 st. 3. Do not quote the others as the Serbian text.

### Bylaws seen, not ingested

The Ministry's folder `vladars.rs/sr-SP-Cyrl/Vlada/Ministarstva/MZSZ/Documents/` (archived on 2026-04-30) holds rulebooks under these laws. None was read for its content: transplantation and transfusion (107/09, 111/09, 33/10, 64/10, 65/10, 109/10, 08/11), infertility treatment (2021), stem cells, and the ethics committee for abortion (2019, `prekid trudnoce.pdf`).
