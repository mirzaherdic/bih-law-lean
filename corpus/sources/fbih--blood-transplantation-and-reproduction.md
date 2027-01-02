# Sources: Federation of BiH: blood, transplantation, assisted reproduction

Part of `corpus/sources/fbih.md`, which names the other parts.

## FBiH laws on blood, on transplantation and on assisted reproduction (MH-3092)

Built by `scripts/corpus/fbih_blood_transplantation.py` on 2026-12-29. FMOH is `https://fmoh.gov.ba/uploads/files/`; KS is `https://mz.ks.gov.ba/sites/mz.ks.gov.ba/files/2023-08/`, with a page per act at `https://mz.ks.gov.ba/node/N`.

| Act | Text used | Compared with |
|---|---|---|
| Zakon o krvi i krvnim sastojcima, 9/10 | FMOH `zakon_o_krvi_i_krvnim_sastojcima_09-10.pdf`, typed | KS copy, typed: five words differ |
| Pravilnik on premises, equipment and staff for transfusion, 29/11 | KS, node 7609, `22%2520broj%252029%2520od%252011%2520-%2520prostor%2520za%2520transfuz.pdf`: gazette pages, old Yugoslav font, word gaps of 0.12 | nothing: no second text |
| Zakon o transplantaciji, 75/09 | FMOH `Zakon_o_transplantaciji_organa_i_tkiva_u_svrhu_lijecenja_-_75-09.pdf`, typed | KS gazette pages: two misprints differ |
| its amendments 95/17, 53/24 | FMOH `Zakon%20o%20izmjenama%20i%20dopunama%20-TRANSPLANTACIJA-95_17.pdf`, `Zakon-53_24.pdf`: gazette pages | node 7623 has 95/17 as drawn letters, no text |
| Zakon o liječenju neplodnosti BMPO, 59/18 and its amendment 44/22 | FMOH `Zakon_o_BMPO_59_18.pdf`, `Zakon%20o%20izmjenama%20BMPO.pdf`: gazette pages | the Croatian and Serbian texts of 59/18 |

**Act lists** of Službene novine FBiH 2009–2026 (`gazette_toc.py`): no other amendment of the four acts; not conclusive 2012/072, 2018/090, 2019/059, 061, 2022/004, 005.

### Bylaws not ingested, with a free text

The four rulebooks on blood that stood here are ingested (next section, MH-3342).

| Act | Gazette | Where |
|---|---|---|
| Assisted reproduction: conditions for institutions | 3/20 | `https://fmoh.gov.ba/stranica/31/lijecenje-neplodnosti-biomedicinski-pomognutom-oplodnjom` links it and the next three rows |
| Consent form, destruction record, register, adverse events | 11/20 (four) | same page |
| Reporting (replaces the 11/20 form) | 4/23 | same page |
| Scope of rights to assisted reproduction | 73/24 | ingested (MH-3096): [`fbih--health-insurance.md`](fbih--health-insurance.md) |

### Not found in free sources

Searched on 2026-12-29: fmoh.gov.ba (laws, rulebooks, its `LISTA PROPISA` files), mz.ks.gov.ba, uip-zzh.com and the web. The Internet Archive refused automated requests (429) and was not used.

- Transplantation: 3/14 (four rulebooks), 9/14 (two), 15/14 (two), 25/10 (commission), 35/18 (testing criteria, amendment), 21/18 (form of the statement against donation), 9/19 (serious adverse events), 42/19 (brain death, amendment).
- Blood: 99/21 (education of nurses, amendment). Stem cells: 88/26 of 11. 11. 2026.

## FBiH bylaws on blood (MH-3342)

Read on 2. 1. 2027. Recipe: `scripts/corpus/fbih_blood_bylaws.py`; the facts on each text are in the acts' `meta.json`.

| Act | Gazette | File, under `https://mz.ks.gov.ba/sites/mz.ks.gov.ba/files/2023-08/` |
|---|---|---|
| Quality and safety of blood | 78/11 | `broj%252078%2520od%252011%2520sigurnost%2520krvi.pdf` (node 7594) |
| Special technical requirements | 78/11; 79/14 | `broj%252078%2520od%252011%2520zahtjevi%2520krvi.pdf`; `izmjena_pravilnika_o_krvi.pdf` (node 7595) |
| Tracking of blood, adverse events | 78/11 | `broj%252078%2520od%252011%2520sistem%2520pra%25C4%2587enja.pdf` (node 7593) |
| Education of nurses in transfusion | 29/11 | `23%2520broj%252029%2520od%252011.pdf` (node 7608) |

- **The files** are gazette pages in the old "YU" font. Their annexes are pictures, stored upside down in the PDF; they were
  transcribed by hand from renderings (`scripts/corpus/transcribed/`).
- **Amendments.** The act lists of Službene novine FBiH 2011–2026 name only 79/14 (26. 9. 2014, technical requirements) and
  99/21 (8. 12. 2021, education). Issues 2012/072, 2018/090, 2019/059, 061, 2022/004 and 005 are not conclusive. The lists are
  not complete: the one of 78/11 leaves out the three rulebooks it published.
- **Second source.** The Federal Ministry's lists of health regulations, of 17. 2. 2023
  (`https://fmoh.gov.ba/uploads/files/17022023-LISTA PROPISA -ZDRAVSTVO.pdf`) and updated on 20. 7. 2023
  (`https://fmoh.gov.ba/uploads/files/LISTA PROPISA - za WEB -azurirana 20072023.pdf`), give the same amendments, and none for
  the rulebook on premises of transfusion centres (29/11).
- **Not found: 99/21**, the amendment of the rulebook on education. Searched: two web searches by title and issue, the Federal
  Ministry's site, the health ministry of Kanton Sarajevo (node 7608 has only 29/11) and the main and legislation pages of
  uip-zzh.com. The act holds the text of 2011, which says so in its `meta.json`; nothing may be concluded from it
  for the time after 8. 12. 2021.

## FBiH bylaws on transplantation, tissue banks and stem cells (MH-3343)

Read on 2. 1. 2027. Recipe: `scripts/corpus/fbih_transplantation_bylaws.py`; the facts on each text are in the acts' `meta.json`, the full addresses in `source_urls`. All files are on mz.ks.gov.ba, with a page per act at `https://mz.ks.gov.ba/node/N`.

| Act | Gazette | Node | Compared with |
|---|---|---|---|
| Premises, equipment and staff for transplantation | 21/14; 22/16 applied | 7550 | the Croatian version: one line break differs |
| Establishing brain death | 59/13 | 7602 | the Croatian version, čl. 1–9 |
| Premises of tissue banks, explantation and transplantation of tissue | 69/12 | 7613 | nothing: one version in the file |
| Work and supervision of tissue banks | 90/12 | 7590 | the Croatian version, čl. 1–5 |
| Cooperation in the exchange of organs | 101/13 | 7557 | nothing: one version in the file |
| Stem cells of peripheral blood | 69/12; 37/18 applied | 7615 | the Croatian version, čl. 1–9 |

- **Drawn letters.** 22/16 and 37/18 have their letters as outlines; they were rendered (`render_outlines.py`) and typed. The
  annexes of 69/12 (tissue) and 101/13 are page images, typed from renderings (`scripts/corpus/transcribed/`).
- **Amendments.** The act lists of Službene novine FBiH 2012–2026 name 22/16, 42/19 (19. 6. 2019), 37/18 and 88/26 (11. 11. 2026),
  and none of 69/12 (tissue), 90/12 and 101/13. Issues 2012/072, 2018/090, 2019/059, 061, 2022/004 and 005 are not conclusive.
  The Federal Ministry's list of health regulations of 20. 7. 2023 agrees for 22/16, 42/19 and 37/18.
- **Not found: 42/19** (brain death) **and 88/26** (stem cells). Searched on 2. 1. 2027: fmoh.gov.ba (the law's page, the page of the
  transplantation centre, the lists of regulations), mz.ks.gov.ba nodes 7540–7625, uip-zzh.com documents 1–10, and web search by
  title and issue. So the brain death act is the text before June 2019, and the stem cells act the text before November 2026.
- **Not in the file:** the form of 59/13 (Obrazac broj 1, record of brain death).
- **Not found: 65/10**, the rulebook on stem cells from cord blood, to which 69/12 čl. 1 refers.
- A quick look on the same pages showed no text of 3/14, 9/14, 15/14, 25/10, 35/18, 21/18 or 9/19 either.
