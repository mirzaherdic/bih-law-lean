# Sources: Federation of BiH: rulebooks on report forms and documentation in health care; persons with mental disorders; patients' rights, doctors, nurses and midwives; public health bylaws; bylaws on health services and health workers

Part of `corpus/sources/fbih.md`, which names the other parts; moved here word for word.

## FBiH rulebook on individual report forms in health care (MH-2176)

`corpus/fbih/pravilnik-o-obliku-sadrzaju-i-nacinu-vodjenja-individualnih-izvjestajnih-obrazaca-i-drugih-pomocnih-obrazaca-za-vodjenje-evidencija`, Službene novine FBiH 61/18, 72/22, built by `scripts/corpus/fbih_health_report_forms.py`. Probed on 2026-12-26.

| Text | Where | Use |
|---|---|---|
| 61/18 (3. 8. 2018), acts 1173 (basic medical documentation), 1174 (this rulebook), 1175 (collective report forms): gazette pp. 11–96, 86 pages | Institute of Public Health of FBiH, `https://www.zzjzfbih.ba/wp-content/uploads/2018/10/FMZ-Pravilnici-medicinska-dokumentacija-sl-N-61-18-ilovepdf-compressed.pdf` (SHA-256 `302b21a2711e…`) | 1174 used: articles pp. 64–69 (Unicode text layer, three language versions), Prilog 1 pp. 70–91 (page images, form 10-I-PP on pp. 75–76), Prilog 2 p. 92 |
| 72/22 (9. 9. 2022), act 1604: pp. 69–75 | same site, `…/2022/11/2-Pravilnik-o-izmj.idop_.Pravilnika-o-obliku-sadrzaju-i-nacinu-vodjenja-individualnih-izvj.obrazaca_Sl.n.FBiH-br.-72-12.pdf` (named '72-12'; SHA-256 `56a6a6a2a943…`); also on zzjzks.ba under the same path | applied; the text layer lacks č, ć, š, ž, đ and the Cyrillic, read on the page |
| 61/18 pp. 64–66 | mup.ks.gov.ba, Wayback snapshot 20220806171440 of `/sites/mup.ks.gov.ba/files/fmz-pravilnik-o-obliku-i-nacinu-vodenja-obrazaca-sl-n-61-18-.pdf` (the live address answers 404) | compared: the same Bosnian text |

- **Basic medical documentation (act 1173)**, from the same file: MH-2180, below.
- **Collective report forms (act 1175)**, not ingested: same file from p. 92; its amendment 72/22: `…/2022/11/3-Pravilnik-o-izmj.-i-dop.-Pravilnika-o-nacinu-i-rokovima-dost.-i-obliku-i-formi-zbirnih-izvjest.-obrazaca_Sl.n.FBiH-br.-72-22.pdf`.
- **Act lists** 2018–2026: no other amendment; not conclusive 2018/090, 2019/059, 061, 2022/004, 005.

## FBiH rulebook on the basic medical documentation (MH-2180)

`corpus/fbih/pravilnik-o-obliku-i-sadrzaju-osnovne-medicinske-dokumentacije`, Službene novine FBiH 61/18, 72/22, built by `scripts/corpus/fbih_medical_documentation.py`. Probed on 2026-12-26.

| Text | Where | Use |
|---|---|---|
| 61/18, act 1173: pp. 11–64 | the Institute's file of the three rulebooks above (SHA-256 `302b21a2711e…`) | articles pp. 11–15 (three language versions), Prilog 1 pp. 15–64 (Bosnian only): text on pp. 15–17, 19–21, 27–29, 64, the rest page images |
| 72/22, act 1603: pp. 49–69, 21 pages | `https://www.zzjzfbih.ba/wp-content/uploads/2022/11/1-Pravilnik-o-dopuni-Prav.-o-obliku-i-sadrzaju-osnovne-med.dok_Sl.n.FBiH-br.-72-22.pdf` (SHA-256 `7c5128207024…`); the copy on zzjzks.ba under the same path (`f6673d721ce4…`) has the same pages | applied; the text layer lacks č, ć, š, ž, đ and the Cyrillic, read on the page; forms pp. 50–68 are page images |

- **Gazette p. 48 not found** (Bosnian title, čl. 1 st. 1 with items 1 to 3, the whole Serbian text): not in either copy, nor by two web searches; the Wayback Machine's copy of the zzjzks.ba file (27. 6. 2024) is the same file, its copies of zzjzfbih.ba were not checked. The
  three items stand in Bosnian on the contents page of the annex (p. 50) and in Croatian on p. 49, and are taken from there. The title is in the act list ('PRAVILNIK O DOPUNAMA PRAVILNIKA …').
- **Instruction of čl. 9 st. 2**: seen, not read: `https://www.zzjzfbih.ba/wp-content/uploads/2020/01/Instruckija-na-Pravilnik-o-obl.-i-sadr.-osnove-medicinske-dokumentacije.pdf`.
- **Act lists** 2018–2026: no other amendment; the same issues not conclusive (2018/090, 2019/059, 061, 2022/004, 005).

## Law on persons with mental disorders (MH-2456)

`corpus/fbih/zakon-o-zastiti-osoba-sa-dusevnim-smetnjama`, built by `scripts/corpus/mental_disorders.py`. Read on 2026-12-26.

| Text | Where | Use |
|---|---|---|
| 37/01 (15. 8. 2001) | Federal Ministry of Health, `https://fmoh.gov.ba/uploads/files/Zakon_o_zastiti_osoba_s_dusevnim_smetnjama__37-01.pdf` (SHA-256 `4abc9b7d2095…`), a retyped copy | **base text**, slips repaired where the register confirms them |
| 37/01 | Government register, `https://fbihvlada.gov.ba/bosanski/zakoni/2001/zakoni/19%20bos.htm` and `19%20hrv.htm` | compared by word: 42 small differences (`meta.json`); gave back the sentence of čl. 37 the ministry's copy lacks |
| 40/02 (21. 8. 2002) | register `2002/zakoni/38_bos.htm`; the ministry's Croatian copy `…__40-02.pdf` (`1270b01b93fe…`) | applied from the register |
| 52/11 (12. 8. 2011), 14/13 (20. 2. 2013) | register `2011/zakoni/22bos.html`, `2013/zakoni/8.html`; gazette pages `Izmjene_zastita_osoba_sa_dusevnim_smetnjama_52_11.pdf` (`f45d5d138292…`, YU font), `Izmjene_Zakon_Dus_bolesnici_14_13.pdf` (`0bf273ac1b96…`) | applied from the register; each inserted text found on the gazette page |

- **Not found**: gazette pages of 37/01 and 40/02; the consolidated text 14/13 čl. 7 orders.
- **Not ingested**: the instruction on forms under this law, 53/01 (the ministry's `Uputstvo_o_sadrzaju_obrazaca…__53-01.pdf`), changed by 77/19; the rulebook on the federal commission, 44/13.
- **Act lists** 1998–2026: no other amendment; not conclusive 2012/072, 2018/090, 2019/059, 061, 2022/004, 005.

## FBiH laws on patients' rights, doctors, nursing and midwifery; rulebook on consent forms (MH-3091)

`corpus/fbih/zakon-o-pravima-obavezama-i-odgovornostima-pacijenata` (40/10), `zakon-o-lijecnistvu` (56/13), `zakon-o-sestrinstvu-i-primaljstvu` (43/13) and
`pravilnik-o-obrascu-saglasnosti-odnosno-pristanka-pacijenta-na-predlozenu-medicinsku-mjeru` (95/13), built by `scripts/corpus/fbih_health_workers.py`. Probed on 2026-12-29.

| Issue | Text used | SHA-256 |
|---|---|---|
| 40/10 (14. 7. 2010) | `https://uip-zzh.com/files/zakoni/2305/40-10.pdf`, the whole issue (YU font; the text layer loses word spaces), Bosnian text | `3ef22ace7c04…` |
| 40/10, word spaces | `https://mz.ks.gov.ba/node/7698`, retyped Bosnian copy without list dashes; otherwise the same letter for letter | `fc0946ae67f8…` |
| 56/13 (19. 7. 2013) | `https://fmoh.gov.ba/uploads/files/Zakon_o_lijecnistvu_56_13.pdf`, gazette pages, three language versions | `dcffba590867…` |
| 43/13 (5. 6. 2013) | `https://fmoh.gov.ba/uploads/files/Zakon_o_sestrinstvu_i_primaljstvu_43_13.pdf`, gazette pages, three language versions | `6f1f806be833…` |
| 95/13 (29. 11. 2013) | `https://mz.ks.gov.ba/node/7564`, `…/files/2023-08/PRISTANAK%2520PAC%252095-13.pdf`, gazette pp. 51–55: Bosnian articles with a text layer, the two forms as pictures | `a8b815cf6519…` |

- **Not used**: `https://fmoh.gov.ba/uploads/files/Zakon_o_pravima_obavezama_i_odg_pacijenata_40-10.pdf` is the Serbian version in Latin letters (as its copy of the pharmacy law of the
  same issue); `https://mz.ks.gov.ba/node/7620` has pages of 43/13, not needed. The Ministry's pages of the three laws link nothing but the law.
- **Amendments**: none in the act lists 2010–2026 (`gazette_toc.py --gazette fbih --match PACIJEN --match LIJEČNI --match LJEKAR --match SESTRIN --match PRIMALJ --match PRISTAN`;
  the six usual issues not conclusive). Four ranges of years in parallel over a full cache take under two minutes.
- **Bylaws of these laws seen there**: 55/13 (17. 7. 2013), the rulebook on the medical consilium (patients' law čl. 20 st. 3): ingested in MH-3329 (next section);
  11/20, consent forms for assisted reproduction (law 59/18); 15/26, two rulebooks of the chambers of doctors (MH-3095). No rulebook on the tasks of nurses and midwives (43/13 čl. 11 st. 6,
  čl. 51), on their further training (čl. 28 st. 4) or on their documentation (čl. 42 st. 3) shows under these words.

## FBiH rulebook on the medical consilium (MH-3329)

`corpus/fbih/pravilnik-o-postupku-i-nacinu-rada-lijecnickog-konzilija` (55/13 of 17. 7. 2013), built by `scripts/corpus/fbih_health_workers.py`. Probed on 2027-01-02.

- **Text**: `https://mz.ks.gov.ba/node/7640`, file `https://mz.ks.gov.ba/sites/mz.ks.gov.ba/files/2023-08/lijecnicki%2520konzilij%252055-13.pdf` (the `%25` is part of the name), SHA-256 `c318896e41d6…`: gazette pp. 29–30, Unicode
  text layer. The Bosnian text is whole; the Serbian one starts at the end of čl. 7 (čl. 8–14 compared); the Croatian one is not in the file. The same pages hold a rulebook amending the one on specialisations (6/11), not used.
- **Amendments**: none found in the act lists of Službene novine FBiH 2013–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match KONZILIJ --match LIJEČNI --match LJEKAR --match PACIJEN; read 2027-01-02, MH-3329; issues 2018/090, 2019/059, 061, 2022/004, 005 not conclusive). A full cache of the lists, with the year list of 2026 read anew, takes under two minutes.
- **Not looked for**: the rulebook it replaced, 41/99 (act lists before 2001 are not free).

## FBiH bylaws on public health (MH-3094)

Six acts under `corpus/fbih/`, built by `scripts/corpus/fbih_public_health_bylaws.py` (addresses in its `SOURCES`). Read on 2026-12-29. KS = Ministry of Health of Kanton Sarajevo, `https://mz.ks.gov.ba/propisi/propisi-ministarstva`; UIP = institute for public health of West Herzegovina, `https://uip-zzh.com/zakoni-detaljno?id=5`; FMOH = Federal Ministry of Health, `https://fmoh.gov.ba/zakoni/9/zakon-o-zastiti-stanovnistva-od-zaraznih-bolesti`.

| Text | Where (SHA-256) | Use |
|---|---|---|
| Compulsory immunisation, 23/25 (28. 3. 2025) | FMOH `…23-25.pdf` (`21d59cea7675…`), 28 pages | used: Croatian čl. 1–64; the Serbian text stops in čl. 5; forms 1–15 are page images |
| its amendment 53/25 (16. 7. 2025) | FMOH `Izmjena-Pravilnika-imunizacija.pdf` (`3b2e3832827c…`) | applied (čl. 34a, 58a) |
| Programme for 2026, 5/26 (23. 1. 2026) | FMOH `Naredba-imunizacija.pdf` (`87c45012cd91…`) | used: Bosnian; annexes transcribed from the page images |
| Reporting of communicable diseases, 101/12 (28. 11. 2012) | KS `Zarazne…101-2012.pdf` (`e496eed33a9a…`) | used: Bosnian; forms 1–10 are page images |
| Health supervision, 20/08 (17. 4. 2008) | KS `…20-08_.pdf` (`fa6dc84ad64b…`), a retyped copy | used, one version only; the form of the sanitary card is an image |
| its amendment 39/14 (21. 5. 2014), act 1139 | KS `osobe_pod_zdr_nadzorom.pdf` (`2ea2632fec20…`) | applied: čl. 10 deleted |
| Hospital infections, 84/10 (15. 12. 2010) | KS `…Bolnicke…84-10.pdf` (`aa7ce76bb3c3…`), a retyped copy | used, one version only; forms 1–4 are images |
| Extent of public health work, 69/12 (17. 8. 2012) | KS `19 broj 69 od 2012…` (`326cbf3bb2db…`) and UIP `…69-12.pdf` (`fb8000f3c6ac…`) | used: Bosnian from KS, compared with the Croatian from UIP |
| its amendments 39/14, act 1138, and 22/16 (23. 3. 2016), act 613 | KS `ne_privatna.pdf` (`a22a83b5325e…`), UIP `…22-16.pdf` (`4a2cc9c991d0…`) | applied: čl. 7 alineja 5 replaced, then deleted |

Not found, so not ingested. Searched for each: the rules pages of the Federal Ministry of Health (`fmoh.gov.ba/zakoni/1` to `/45`), the lists of KS (15 pages) and UIP, web searches by title and number, and the Government's file server `eservisiappi.fbih.gov.ba`, which has no open index. The Wayback Machine refused the requests (429), so its copies were not checked.

- **Treatment of persons who committed family violence, 23/08** (30. 4. 2008): not found, and no longer the current one. The act lists have a later rulebook on it in 99/15 (25. 12. 2015) and one in 96/25 (17. 12. 2025), 'Pravilnik o načinu i mjestu provođenja zaštitne mjere obaveznog liječenja od ovisnosti počinitelja nasilja u porodici i nasilja prema ženama'. Only the act lists were read, so whether each repeals the one before is not confirmed.
  - 99/15: seen, not read: KS `nasilje_u_porodici_microsoft_word_-_broj-99.pdf` (`8dfaffc6e1e2…`), four page images without text.
  - 96/25: not found.
- **Commission on patients with mental disorders, 44/13** (7. 6. 2013), and **the change of the instruction on forms, 77/19** (18. 10. 2019): not found; both stand in the act lists. The earlier acts of 53/01 are posted: the instruction by the Ministry (section on mental disorders above, `511e9381777c…`), the rulebook on commissions at `http://eservisiappi.fbih.gov.ba/Content/FileValidRegulations/693782BE-7ADF-483D-9537-45E5163033C4.pdf`.
- **Act lists** 2003–2026: no further amendment of the six acts; not conclusive 2012/072, 2018/090, 2019/059, 061, 2022/004, 005.

## FBiH bylaws on health services and health workers (MH-3095)

Twelve acts under `corpus/fbih/`, built by `scripts/corpus/fbih_health_services.py` (addresses in its `SOURCES`, legal basis and dates in each `meta.json`). Read on 2026-12-29. KS, UIP and FMOH as in the section above; KOM = Chamber of doctors of FBiH, `https://fmcbih.ba/`.

| Text | Where (SHA-256) | Use |
|---|---|---|
| Emergency care, 98/13 (11. 12. 2013) | KS `HITNA 98-13.pdf` (`cf7f5ef7b1b7…`), UIP (`3ead79e622fd…`) | used: Bosnian from KS, compared with the Croatian from UIP; Prilog 1–9 are 31 page images |
| its amendments 82/14, 51/17, 22/19 | KS (`f845e02919c8…`, `a55a98271390…`, `48695951abf7…`), UIP 51/17 (`21ad635d4f73…`), 22/19 (`1f0509d756db…`) | applied; the Bosnian 51/17 (outlines) and 22/19 (Type 3 fonts) were rendered (`render_outlines.py --text`) and transcribed, `scripts/corpus/transcribed/fbih-hitna-medicinska-pomoc-51-17-22-19.txt` |
| Additional work, 60/12 (13. 7. 2012) | UIP (`88f89b96f3ed…`), KS (`9a7e8048ca09…`) | used: Croatian, compared with the Bosnian |
| its amendment 45/26 (17. 6. 2026) | chamber of doctors of Tuzla Canton, ljktk.ba (`1c29fd6aad70…`) | applied; Croatian only |
| Additional work of doctors and licensing criteria, 15/26 (25. 2. 2026) | KOM (`b921bcd6d2b2…`, `f652b0be0908…`), the Chamber's own copies | used, one version only |
| their amendments of 28. 11. 2026 | KOM, posted 28. 12. and 24. 12. 2026 | read, not applied: not in force on 2026-12-29 |
| Internship and professional exam, 99/21 (8. 12. 2021), 12/22 (16. 2. 2022) | UIP (`8f27c1af8b7c…`), FMOH (`9339da53fe60…`) | used: Bosnian; programmes at FMOH `/stranica/16` |
| Internship and exam done abroad, 70/12 (22. 8. 2012) | KS (`6abaa1f88999…`) | used, one version only |
| Licences, 82/13 (23. 10. 2013), not named in the inventory | KS (`3865e33aea66…`), UIP (`9251a6d65776…`) | used: Bosnian, compared with the Croatian |
| Directors, 77/17 (11. 10. 2017), 61/21 (4. 8. 2021) | UIP (`8b4bacd86548…`, `8578c13b0ea5…`) | used: Croatian; the Bosnian 77/17 at KS is drawn in Type 3 fonts |
| Home care, 60/12 (13. 7. 2012) | KS (`f6ad79a2159d…`) | used, one version only |
| Alternative medicine, 79/13 (11. 10. 2013) | KS (`ec98323a7fe9…`), UIP (`7295e9ec6142…`) | used: Bosnian, compared with the Croatian |
| New technologies, 84/14 (15. 10. 2014) | KS (`b9618d3f4e1e…`), UIP (`99add39bc565…`) | used: Bosnian, compared with the Croatian |
| University hospital, 85/12 (5. 10. 2012) | KS (`694ea97c5d53…`) | used, one version only |

- **Dialysis, not ingested** (MH-3359): 89/11 at KS `Pravilnik%2520prostor%2520kadar%2520i%2520oprema%2520za%2520dijalizu%2520slnfbih%252089-11.pdf` and FMOH `Pravilnik_uvjeti_za_dijalizne_centre.pdf` (old font: `pdf_text.page_lines(raw, 0.15)`, `yu_font.decode`); 1/18 in the HNK health ministry's `2018/Pravilnik%20o%20djelatnosti%20dijalize%201-18.pdf`. Its amendments 101/14 (12. 12. 2014), 21/22 (18. 3. 2022) and 24/25 (2. 4. 2025) were **not found**.
- **Not found**: 100/22 (16. 12. 2022, addition to the university hospital rulebook); 24/19 (12. 4. 2019, health care in social institutions); 106/21 (31. 12. 2021, recognition of specialist training done abroad), which replaced the rulebook in 70/12.
- **Searched**: FMOH `/zakoni/1` to `/45` and `/stranica/13, 14, 16, 20, 22, 36`; all 17 pages of the KS list; the UIP list; the ministry of HNK; the list of the institute of Tuzla Canton (zjztk.ba, 2024); the Ministry's list of 17. 2. 2023; web search, standard and extended. The Wayback Machine refused requests; propisi.ks.gov.ba gave nothing.
- **Act lists** 2010–2026: no further amendment of the twelve acts; not conclusive 2012/072, 2018/090, 2019/059, 061, 2022/004, 005.
