# Sources: Brčko District: criminal code, criminal procedure, execution of sanctions, juveniles, pardon, witnesses, their bylaws

Part of `corpus/sources/brcko.md`, which names the other parts; moved here word for word.

## Criminal procedure and execution of sanctions (MH-92)

- **Zakon o krivičnom postupku Brčko distrikta BiH**, 33/13 (official consolidated text), 27/14, 3/19, 16/20. **Ingested** from the Assembly's
  register of laws (its file name says 34/13), compared with the Prosecutor's Office of BiH's copies (`tuzilastvobih.gov.ba/files/docs/Zakon_o_krivicnom_postupku_BDBiH_precisceni_tekst_33_13_bos.pdf` and others).
- **Zakon o izvršenju krivičnih sankcija, pritvora i drugih mjera u Brčko distriktu BiH**, 31/11. **Ingested** from the Assembly's register; no second copy found.
- **Amendments**: the register lists no others (read 2026-12-25). The gazette itself (bdcentral.net) was not reachable.
- Recipe: `scripts/corpus/criminal_procedure_laws.py`. The bylaws under both laws were not looked for.

## Criminal code and juvenile justice law (MH-2315)

Built by `scripts/corpus/brcko_criminal.py` from the Assembly's register (`skupstinabd.ba/3-zakon/ba/`, addresses in `meta.json`). Read on 2026-12-26.

| Act, gazette | File in the register | Use |
|---|---|---|
| Krivični zakon, consolidated text 19/20 (10/03, 6/05, 21/10, 9/13, 26/16, 13/17, 50/18) | folder `Krivic--ni zakon Brc--ko Distrikta BiH`, '05B19-20 …' | the text; PDF with a text layer |
| Zakon o dopuni 3/24; Zakon o izmjenama i dopunama 14/24 | the same folder, '06B3-24 …', '07B14-24 …' | applied: 83 edits, `scripts/corpus/amendments/brcko-krivicni-zakon-brcko-distrikta-bosne-i-hercegovine.json` |
| Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku, 44/11 | folder `Zakon o zas--titi i postupanju sa djecom …`, '000 44-11 …' | the text; the only file in the folder |

- **Comparison**: 44/11 has the same words as the copy on the courts' portal (`portalfo1.pravosudje.ba/vijest/download/22227`). The criminal code was not compared with a second copy.
- **Not read**: the gazette pages; the District's gazette has no free act lists, so days of publication are not known and an act the register lacks cannot be excluded.
- **Also in the register**: 10/03 and its amendments to 50/18, all in the consolidated text. Not ingested.

## Witness protection, confiscation, pardon, amnesty, register of convicted persons (MH-2827)

Built by `scripts/corpus/brcko_criminal_special.py` from the Assembly's register (`skupstinabd.ba/3-zakon/ba/`, addresses in `meta.json`). Read on 2026-12-29.

| Act, gazette | File in the register | SHA-256 | Use |
|---|---|---|---|
| Zakon o zaštiti svjedoka pod prijetnjom i ugroženih svjedoka, 10/03 | folder 'Zakon o zas--titi svjedoka', '000 10-03 …' | `009d8ed8752632b0ff234b1d77ca513ba28683a78c34fa1033ad213ee4f34c3c` | the text |
| 8/07 | the same folder, '000 08-07 …' | `1a4f2892379691964f53409b2f642e6d1fd6956b65bcf9686cb3eb6ab323c014` | applied |
| 19/07 | the same folder, '000 19-07 …' | `5e0e3fbe74ca6f4744ac6b75d06306cdede3d5f84f48e76bc0da889e814ce7e0` | applied |
| Zakon o oduzimanju nezakonito stečene imovine, 29/16 | folder 'Zakon o oduzimanju nezakonito stec--ene imovine', '001 29-16 …' | `263492028f825038fde115e70c87e89629745726c10ba1f70512be1d1665513d` | the text |
| 13/19 | the same folder, '002 13-19 …' | `fe730cf7027a0011760c4df54c653f47d7b89ced3be653f6c9ecc01531608b99` | applied |
| Zakon o posebnom registru lica pravosnažno osuđenih …, 39/25 | folder 'Zakon o posebnom registru lica …', '01B39-25 …' | `bdd4f5598ad21f4462a9eddba4df3c3e8f733ed691b65e3a4aa7368b07c4a976` | the text |
| Zakon o pomilovanju, 13/07 | folder 'Zakon o pomilovanju Brc--ko Distrikta BiH', '000 13-07 …' | `78a7ee0fc877c1b27c562afef90392d1b2f188909e58a44bc683ee7420952b9f` | the text |
| Zakon o amnestiji, 10/01 | folder 'Zakon o amnestiji Brc--ko Distrikta BiH', '000 10-01 …' | `fcde951e2d2690821303785fee60d2a77230544c4cf4a6d9caa003e44e379948` | the text |
| ispravka 16/01 | the same folder, '000 16-01 …' | `c7ec3f04b01144a871be3da088e624efef37d893aa8010ff93d08a49a08d1f5c` | read; the text of 10/01 already has the corrected word |
| 19/07 | the same folder, '000 19-07 …' | `afaa1a13ead2e1bead93fa2e6fac17beed4b9e21c12337236dfb15ffb613a0ef` | applied |

- **Amendment check**: the Bosnian folders hold nothing else. The Croatian folders ('Zakon o oprostu …' for the amnesty law) list the same gazette numbers and no further correction; the Croatian 8/07 agrees with the Bosnian one in čl. 15 and 16. The Serbian folders list the same numbers too.
- **Not read**: the gazette pages, so the days of publication are not known; `gazette_toc.py` does not cover the District's gazette. The numbers above are those of the file names; those of the
  amended acts are also cited in the amending acts, and the pardon law's file name is the only source for 13/07, as 39/25 for the register law.
- **Pardon law**: a Ghostscript PDF whose Type 1 fonts name no encoding for č, ć, đ, š, ž; `pdf_text.py` leaves these letters out. The recipe reads them from the fonts' `/CharSet`.
- **Access**: the server refuses connections for some minutes after about fifteen quick requests (2026-12-29); leave several seconds between them.
- **Not ingested**: the earlier pardon law 8/00, 1/01, repealed by 13/07 čl. 21; the bylaws under the confiscation law.

## Bylaws of the Judicial Commission: work for the common good, juveniles (MH-2911)

Built by `scripts/corpus/brcko_judicial_commission_bylaws.py`; read on 2026-12-29. Files: `https://pravosudje.ba/vstvfo-api/vijest/download/<id>` (the hosts `portalfo1.pravosudje.ba` and `pkbd.pravosudje.ba` serve the same ids).

| Act | Gazette | File |
|---|---|---|
| Work for the common good at liberty | 4/12 (15. 2. 2012), act no. 23 | 138003, gazette pages, posted 4. 12. 2024 |
| Commissioners for that work: choice, work, records | 1/13 (23. 1. 2013), act no. 23 | 138020, gazette pages 18 to 20. Not in the issue's list; ingested because the first rulebook (čl. 19, 34) calls for it and the file has it whole |
| Special obligations of juveniles | **not established** (SuPK-1266/12) | 79513 (Latin), 79514 (Cyrillic) |
| Educational recommendations | 1/13 | 79515 (Latin), 79516 (Cyrillic); from inside čl. 44 st. 1 also on 138020 |
| Discipline of juveniles | 1/13, act no. 24 | 79518 (Latin), 79519 (Cyrillic) |

- **Compared by program**: each Cyrillic copy has the same words as the Latin one. The gazette page of the recommendations differs from the Commission's copy in language edits and two corrected slips, not in a rule.
- **Amendments: none found, none excluded.** Searched: the Commission's list of rulebooks (category 117828, no amendment of these acts; it names both gazette files as current), its category on juveniles (117830, shown empty), the portal's downloads 137985 to 138040
  (about half answer with an error), two web searches. The Assembly's register (skupstinabd.ba) has laws, resolutions and decisions, no bylaws of the Commission. The gazette's site (sg.skupstinabd.ba) asks for a login; bdcentral.net did not answer.
- **Not found**: the instruction on the register and personal file of convicts (rulebook 4/12, čl. 27, 34); the other pages of 1/13.
- **Left out**: the commissioners' pay (1/13, act no. 22, in 138020): money between the Commission and its helpers, no right of the convict.

## First texts of the code and the procedure law, to date two articles (MH-3528)

Read on 2027-01-02, not ingested. Both laws of 10/03 entered into force on 1 July 2003 (code čl. 395 of the consolidated text; procedure law čl. 434).

- **Code 10/03 and its amendments** 6/05, 21/10, 9/13, 26/16, 13/17, 50/18: the Assembly's register, same folder as the consolidated text ('000 10-03 …', '0000 6-05 …', '0001 21-10 …', '0002 9-13 …', '001 26-16 …', '003 13-17 …', '004 50-18 …').
  The file of 10/03 has the first articles of the procedure law at its end. 45/04 (High Representative, čl. 123) and the correction 52/11: the Prosecutor's Office of BiH.
- **Procedure law 10/03 and its amendments** 48/04, 6/05 (two), 12/07, 14/07, 21/07: `tuzilastvobih.gov.ba/files/docs/zakoni/ZKP_BD/` (`ZKP_BD_10_03_bos.pdf`, `ZKP_BD_izmjene_i_dopune_48_04_bos.pdf` and so on), listed at
  `?opcija=sadrzaj&kat=4&id=37` to `45`. **Not found there or in the register**: 19/07, 2/08, 17/09, 9/13.
- **Code čl. 13 and procedure law čl. 210** have had the same rules since 10/03 (BIH-3998); only the wording of čl. 210 was edited by 33/13.
- **Access**: the Prosecutor's Office refuses a bare `Mozilla/5.0` with 406; the `USER_AGENT` of `fetch_act.py` works.
