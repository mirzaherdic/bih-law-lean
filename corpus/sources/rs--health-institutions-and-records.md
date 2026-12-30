# Sources: Republika Srpska: bylaws on health institutions, health workers, health records, public health and medicines

Part of `corpus/sources/rs.md`, which names the other parts.

## Bylaws on health institutions, health workers, IZIS and services (MH-3100)

Built by `scripts/corpus/rs_health_bylaws.py` (`--offline` rebuilds from `raw/`; `--check` prints lines a page may have broken). Read on 2026-12-29 and 30. The exact addresses, with archive timestamps, are in `scripts/corpus/rs_health_bylaws.json`.

| Text | Source |
|---|---|
| Conditions for starting work 53/17, 97/18, 99/19, 79/21, correction 85/21 | the Ministry's folder `vladars.rs/…/MZSZ/dokumenti/Documents/`, archived 30 April 2026; second copies: another file in the folder, and the dental chamber's consolidated text to 99/19 (`komorastomatologa.com`) |
| Nomenclature 81/25, 103/25; register of health workers 106/25; community care 6/24; laboratory samples 71/24; title of primarius 24/23 | the same folder, gazette pages with a text layer |
| Standards 27/26; certification 72/26 | `askva.org/fileadmin/Sertifikacija/`, page images, transcribed by eye in `scripts/corpus/transcribed/` |
| IZIS: decree 30/17; access 69/24; registers 69/24; architecture 89/24 | the Fund's old site `zdravstvo-srpske.org/files/` and `/images/`, archived 2023 to 2025 |

- **Hosts that did not answer directly**: vladars.rs, vladars.net, zdravstvo-srpske.org, narodnaskupstinars.net, kmstrs.org. web.archive.org answered at one request every few seconds, then returned 429 and blocked the requests as suspected bot traffic.
- **The correction 85/21** is not in the inventory's list; the Ministry's folder has it.
- **53/17 exists in the Ministry's typing only.** The dental chamber's text is better proofread (405 small differences, in the specification) and may follow the gazette page. The gazette page was not found.

### Do the bylaws of 2017 to 2021 still apply beside the law of 2022?

- **Conditions for starting work 53/17: yes, so far as they are not contrary to the law.** Health care law 57/22 čl. 226 st. 1 t. 3 orders a new rulebook, čl. 227 keeps the old bylaws until then, and the act lists to 2026 show no new one.
- **Decree on IZIS 30/17: no.** Its čl. 21 says it applies until a new health care law and a new health insurance law are adopted; they are 57/22 and 93/22. No act repeals it by name. The savings clauses (57/22 čl. 227; documentation law 57/22 čl. 56) cover only the subjects they list, and IZIS is not left to a decree. Do not cite it as law in force.

### Not found

- **72/23 (15 August 2023), uniform methodological principles of IZIS: found, not read.** The Fund's PDF is in the archive (`zdravstvo-srpske.org/files/dokumenti/Pravilnik-jed-met-princip-funkcionisanja_IZISa.pdf`, capture 20250804121905, 7 MB), but the archive blocked further requests before it could be downloaded whole (MH-3381).
- **Medical documentation 55/26 and patient satisfaction 15/26**: no copy found.
- **New health technologies 106/25**: only the last lines of its annexes, on the first page of the Ministry's file of the register rulebook.

Searched: web search by title and number in both scripts, the archive's listing of the Ministry's folder (its last captures are of April and May 2026), the Fund's listings, `askva.org`, `komorastomatologa.com`, `komoradoktorars.org`, `fkrs.org`, `porodicnamedicina.com`, `phi.rs.ba`.

### Bylaws seen in the act lists, not ingested

Quality indicators 59/19; certification standards 40/12; accreditation 102/23; continuing education 15/23; training programme 22/24; air transport 67/24; internship and professional examination 106/25 (the Ministry's folder has it: `Pravilnik pripravnicki staz strucni ispit.pdf`, archived 30 April 2026); specialisations 02/14 with later changes.

## Bylaws on public health, medicines, assisted reproduction and mental health (MH-3101)

Read on 2026-12-30. One of the listed texts could be ingested.

| Text | Source |
|---|---|
| Risk assessment in mental health 55/21 | whole gazette issue, PDF with a text layer, `ssrepublikesrpske.org/files/broj_55_21.pdf` (chess federation of Republika Srpska); built by `scripts/corpus/rs_health_bylaws.py` |

- **Hosts that did not answer**: vladars.rs, vladars.net (timeout), zdravstvo-srpske.org, narodnaskupstinars.net, rzsm.org (connection refused). web.archive.org answered 429 to every request and named suspected bot traffic; the few requests made were not repeated in a loop.
- **Act lists** of Službeni glasnik Republike Srpske 2009 to 2026 (`gazette_toc.py`), read by title: they confirm the numbers and titles in MH-3382 and MH-3383.

### Located in the Ministry's folder, not opened

Web search shows files of the Ministry under `vladars.rs/sr-SP-Cyrl/Vlada/Ministarstva/MZSZ/`. The addresses are in the bodies of MH-3382 and MH-3383. Nothing is stated here about their content.

- **MH-3382**: immunisation 104/22 (the file may be the earlier 2/19), reporting 103/18, hospital infections 118/18, medical waste 74/22, prescribing 116/12 with 51/13, 88/17, 93/17, retail fees 27/13, 96/22, 77/25.
- **MH-3383**: assisted reproduction 36/21 (two) and 74/23, ethics committee for abortion 105/19, brain death 65/10, discharge planning 120/20.

### Copies found and not used

Immunisation 104/22 on `domzdravljaprijedor.ba` and medical waste 74/22 on `komorastomatologa.com` are prints of a commercial database (citation "Sl. glasnik RS", br. 104/2022, and the line "Prilog u PDF formatu možete preuzeti ovdje"), which `corpus/SOURCES.md` excludes. podaci.net shows the prescribing rulebook 116/12 and is commercial too. `phi.rs.ba/pdf/uputstva/pravilnik_zarazne_bolesti.pdf` is the gazette issue 77/14 with the rulebook on reporting issued under the infectious diseases law 14/10; it is not 103/18.

### No copy found

Health supervision 38/18, reference laboratory 15/18, autopsy 11/13 (and 65/10), information on donor consent 108/23, distribution of donated tissue 22/24, blood donors 105/15, abortion commissions 101/09 and counselling 24/10, the transplantation bylaws of 2010 and 2011 other than brain death.

Searched: web search by title and number (both scripts for most), the media lists of `komorastomatologa.com` and `fkrs.org`, `komoradoktorars.org`, `phi.rs.ba`, `domzdravljaprijedor.ba`, FAOLEX files that the searches returned.
