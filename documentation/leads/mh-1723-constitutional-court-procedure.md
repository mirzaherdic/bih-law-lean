# MH-1723: FBiH law on proceedings before the Constitutional Court (6/95, 37/03): candidate search

## 1. Read

- **Whole:** Zakon o postupku pred Ustavnim sudom Federacije BiH ("ZPUS", paragraphs by position); Zakon o imunitetu ("ZIm", 19/03).
- **In the articles that meet it:** Ustav Federacije čl. I.6, IV.A.17a to 18a, IV.A.20, IV.B.3, IV.B.7, IV.C.1 to IV.C.17, V.7 to V.7b, VI.C with Amendments CXVI to CXIX, CXXI, CXXIII, CXXIV (79/22); the decision of 31/23
  (nothing on the Court); Zakon o krivičnom postupku ("ZKP") čl. 24, 25, 333 to 337; Zakon o sudovima čl. 30; Zakon o organizaciji organa uprave čl. 97. Found by search for 'ustavni sud' in the FBiH laws.
- **Not in the corpus:** the Court's Poslovnik (40/10 and changes; its text of 2010 was read, see 4); the FBiH Zakon o parničnom postupku (MH-85, MH-89); a federal law on seals.

## 2. Candidates

| Finding | Provisions | In short |
|---|---|---|
| BIH-2289 | ZPUS čl. 42 st. 2 vs Amendment CXVII | The two Houses elect the judges of the vital-interest Council; since 2022 the Court does |
| BIH-2290 | ZPUS čl. 28 st. 1, 42 st. 1 vs Amendment CXVIII st. 8 | A majority of all judges vs two votes for a vital interest |
| BIH-2291 | ZPUS čl. 45 to 47 vs Ustav čl. IV.B.3 st. 1 | Removal of the President on the request of one house vs of two thirds of each |
| BIH-2292 | ZPUS čl. 36 (Ustav čl. IV.C.10 st. 2 a) | The seal of an applicant that is a group of deputies (`impossible_duty`) |
| BIH-2293 | Zakon o organizaciji organa uprave čl. 97 vs Ustav čl. IV.C.10 st. 2 | Review of legality. Kind `competence`: no certify batch |

## 3. Compared and dropped

| Provisions | Reason |
|---|---|
| Parties to an appeal on immunity: ZPUS čl. 49 st. 1 vs čl. 9 | Čl. 9 names the appellant and the body or person on the other side; the court whose ruling is attacked is that body, and čl. 49 is the special rule |
| ZPUS čl. 49 st. 1 (the court is a party) vs ZKP | In the ZKP the court that ruled is no party to the appeal; ZIm čl. 6 st. 3 takes this appeal out of the ZKP and ZPUS čl. 49 is special to it. Settled |
| Time for the appeal: ZIm čl. 6 st. 3, 7 st. 2; ZPUS čl. 26 st. 1, čl. 48 (deleted) | No provision sets another time than ZKP čl. 335 st. 2 (three days), to which ZIm čl. 5 and ZPUS čl. 5 st. 1 lead. No gap in criminal cases; civil cases wait for MH-89 |
| ZPUS čl. 49 st. 2 ('may' invite the parties to a session) vs čl. 18, 20 st. 2 (hearing, parties summoned) | Čl. 18 yields where the law provides for a session; čl. 49 is special |
| Whom the appeal goes to: ZKP čl. 335 st. 1, 337 vs ZIm čl. 6 st. 3 | Settled by ZIm čl. 5 |
| ZPUS čl. 40 st. 3 (transitional solutions up to six months) vs čl. 41 (implementing regulation not applied from publication) | Čl. 41 says 'ni': the bylaw shares the fate of the law. Where the Court keeps the law in force for a time, the ground of čl. 41 is missing |
| ZPUS čl. 40 vs Ustav čl. IV.C.12 b) | Same content; six months in both. The law names no city: čl. IV.C.12 applies |
| ZPUS čl. 31, 33, 39 (no city, no association of municipalities) vs Ustav čl. IV.C.10 st. 1, 3 | The law does not exclude them; silence, filled by čl. 5. Not a gap |
| ZPUS čl. 35, 39 'čl. IV.C.10 (3)' | An outdated number, as in the Constitution's own čl. IV.C.11 to 13. No two duties |
| ZPUS čl. 42a (notification by the chair or a deputy chair) vs Amendment CXVIII st. 6 ('prosljeđuje se') | The Constitution does not say who sends the question |
| ZPUS čl. 42a, 42b (Amendment XL, deleted in 2022) | The reference reads on to the text that replaced it; for cantons čl. V.7b st. 3 has the same outdated reference |
| ZPUS čl. 42 st. 2, first sentence, vs Ustav čl. IV.C.9, IV.A.17b | Two judges from each people and one of the Others can be drawn from nine judges composed so |
| ZPUS čl. 19 st. 2 (summons seven days before) vs one week for admissibility, a month for the merits (Amendment CXVIII st. 7) | Admissibility is decided without a hearing (čl. 26); the month leaves room for a hearing |
| ZPUS čl. 3 st. 2 (closed for secrets set by 'other regulations') vs Ustav čl. IV.C.4 item 5 (exceptions by law) | The exception itself stands in a law |
| ZPUS čl. 4 vs Ustav čl. I.6 | Same languages and scripts since 37/03 |
| ZPUS čl. 46 read literally with 37/03 čl. 8 (the President no party) | A slip of the amending law (`meta.json`); čl. 9 makes the President a party anyway |

## 4. The rules of procedure (not ingested here; done in MH-1735, `mh-1735-constitutional-court-rules.md`)

The Poslovnik of 24. 6. 2010, čl. 39 st. 3, has the Court decide on the removal of the President and on immunity by a ruling (rješenje); ZPUS čl. 47 says 'presudom', čl. 29 st. 2 a judgment whenever it decides on
the merits. The later changes were not read. Left to the issue that ingests it (screening record, `semantic`, deferred).

## 5. Tools

- `definitions.py`: one definition (čl. 9, party), no circle. Čl. 33, 39, 46 and 49 name the parties of single proceedings within it.
- `triage.py`: one group (čl. 40, period), not eligible: one provision.

## 6. Certification (MH-1736)

- BIH-2289 proved; BIH-2290 and BIH-2291 rejected with a theorem; BIH-2292 stays a candidate.
- **Federal law on seals** (Zakon o pečatu Federacije BiH, 2/94; amended by 21/96 and in 2007, number not settled: other acts cite 46/07, search results 34/07 and 47/07). Found: only the 1996 amendment,
  `http://www.fbihvlada.gov.ba/bosanski/zakoni/1996/zakoni/id%20o%20pecatu.htm`, Internet Archive's copy of 23. 11. 2003; it touches the seal's design and the ministries' names (čl. 4, 7, 9, 11, 19), not who has a seal. The text of
  2/94 was not found (two web searches; the Archive answered 'Temporarily Offline' for the Government's and Parliament's older pages on 2026-12-25).
