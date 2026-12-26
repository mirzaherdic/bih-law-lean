# Sources: Federation of BiH: rulebooks on report forms and documentation in health care; persons with mental disorders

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
