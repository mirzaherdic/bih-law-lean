# MH-2714: RS Zakon o zemljišnim knjigama: semantic reading

Record: `documentation/screening/mh-2714.json`. ZZK = the act (67/03, 46/04, 109/05, 119/08); ZSP = Zakon o stvarnim pravima; ZPK = Zakon o premjeru i katastru Republike Srpske (6/12 …).
**Result: no new candidate.** Every collision found is settled by a later, narrower or express rule.

## Earlier work

- **MH-139 had read this act** with its rulebook (`documentation/leads/mh-139-property-candidates.md`, "Cluster C notes"; leads from MH-137 and MH-138). It found BIH-0240 (rejected) and dropped the other pairs. It is older than
  the screening records, so the ledger kept `semantic` pending and `docs/releases/v1.0-readiness.md` counts the act as having no recorded reading. It weighed no pair of ZZK with ZSP, ZPK or the court procedure laws for RS.
- MH-533 and MH-543 read leads for four other techniques (`documentation/bulk/mh-509/steps/reading-mh533.jsonl`, `reading-mh543.jsonl`).
- MH-139's notes were seen before this reading was finished: it is a check of them, not an independent one. Its results are kept.

## What still applies

ZPK čl. 198 (in force 3 February 2012) ended ZZK 'osim odredaba … koje se odnose na korišćenje i održavanje evidencija'; čl. 190 and 191 gave the registers to the Uprava, which applies only those provisions, until the cadastre of real
property is established (čl. 187, 192). As in BIH-0240, čl. 63–72 (establishing a register) are read as no longer applying. Which other provisions are 'on use and maintenance' is nowhere listed; no result below depends on it alone.

## Read

- **ZZK**: čl. 1–95, every paragraph, each compared with the others on the same step (request, order, consent, decision, delivery, rank, correction, deletion, division, closing, appeal, transition).
- **Compared with it**, at the articles named:

| RS act | Articles |
|---|---|
| ZSP | 1, 14, 23, 24, 43, 52–59, 81, 84, 85, 105–107, 142, 149, 151, 152, 156, 168, 172, 173, 180–185, 190, 196, 197, 204, 205, 218, 251, 252, 259, 260, 263, 268, 269, 278, 286, 287, 290–296, 298–302, 324, 325, 329, 330, 334, 335, 344–347, 355–357 |
| ZPK | 3, 5–9, 53–68, 74, 95–99, 102–105, 119–140, 185–201; the other paragraphs that name the land register or an appeal, by search |
| Zakon o izvršnom postupku | 72, 73, 102, 103, 113; the other paragraphs that name the land register, an entry or a deletion, by search |
| Zakon o vanparničnom postupku | 1–27; the paragraphs that name the land register, by search |
| Zakon o stečaju | 61, 103, 106, 114, 122; the other paragraphs that name public registers, by search |
| Zakon o opštem upravnom postupku | 1–5, 213, 214, 216; the paragraphs on appeal periods, by search |
| Zakon o obligacionim odnosima | 368; the paragraphs that name public books, by search |
| Zakon o parničnom postupku, Porodični zakon, Zakon o nasljeđivanju, Zakon o uređenju prostora i građenju, Zakon o krivičnom postupku, Zakon o sudovima | the paragraphs that name public registers or books, by search |
| Pravilnik o postupanju u zemljišnoknjižnim stvarima | 1–20; the rest was weighed by MH-139 |

## Looked at and dropped

### Within the act

| Pair | Why nothing is recorded |
|---|---|
| čl. 41 st. 4 (correction without consent if the error is proved) vs čl. 60 st. 4 (only on consent or a court decision) | St. 4 of čl. 41 is the narrower rule: correction, with proof. The FBiH twin was dropped by MH-139 for the same reason |
| čl. 41 st. 5 (heir's consent within a year of the death) vs čl. 62 st. 1 (deletion on the owner's request with a deed) | The first is narrower: rights limited to a life |
| čl. 41 st. 1 (consent) vs čl. 62 st. 1, 2, 4 | Rules for rights that ended and for old mortgages, narrower |
| čl. 45 st. 2, 53 st. 1 (rank by order of entry) vs čl. 53 st. 2 (same rank on one day in different sections) | The second is narrower |
| čl. 37 st. 1 (urgent handling) vs st. 2 (no change of order), čl. 36 | Speed can be given without passing an earlier request on the same right |
| čl. 37 st. 2 (the agency's decision binds) vs čl. 14 st. 4 (officers decide independently) | Čl. 14 st. 4 says 'u skladu sa ovim zakonom'; čl. 37 is narrower |
| čl. 40 st. 1 (time to cure a defect) vs čl. 43 st. 2 (refusal) | Curable defects are the special case; the others are refused |
| čl. 3 st. 1, 31 (entry on request) vs čl. 30 st. 7, 63, 74 (ex officio) | Special cases |
| čl. 67 st. 3 vs čl. 71 st. 1 (30 or 60 days) | No longer applies (BIH-0240); the FBiH twin is settled (BIH-0218) |

### With ZSP (124/08, later than every text of ZZK)

ZSP čl. 344 st. 1 yields to a special law. As decided in MH-2443 (`docs/method/conflicts.md`), a strictly narrower older rule is that law; any other older rule gives way to the later ZSP.

| Pair | Why nothing is recorded |
|---|---|
| ZZK čl. 5 st. 1, 89 st. 2 (rights arise only by entry, save inheritance) vs ZSP čl. 23, 24, 52, 58, 197 (by law, decision or prescription, without entry) | Not narrower: ZSP prevails. The FBiH twin has the same result (MH-139) |
| ZZK čl. 9 st. 2, 4 (good faith at the request) vs ZSP čl. 55 st. 2 (also at the contract) | ZSP prevails |
| ZZK čl. 45, 53, 82 st. 2 (rank and effect by entry) vs ZSP čl. 53 st. 4 (effect from the request) | ZSP prevails; for mortgages its čl. 142 st. 4 leaves the rank to the land register rules |
| ZZK čl. 62 st. 2 (mortgage without an entry for 30 years: deemed deleted) vs ZSP čl. 168 (creditor's right), 180 (ends only by deletion) | ZSP čl. 180 and 344 st. 1 make room for it, and it is narrower. BIH-0244 decided the same on ZPK čl. 84 st. 2 |
| The same vs ZSP čl. 184 (amortization after 30 years, only if nothing was paid or claimed) | Čl. 184 lets the owner ask for a court procedure. It does not say that a mortgage outside its conditions keeps its effect; only a limit read a contrario would collide |
| ZZK čl. 62 st. 4 (deletion on request five years after the debt fell due) vs ZSP čl. 168, 173, 183, 184 | As the two rows above |
| ZZK čl. 62 st. 2, 4 vs Zakon o obligacionim odnosima čl. 368 (a time-barred claim is still satisfied from the mortgage) | Čl. 368 requires that the right 'je upisano u javnoj knjizi'; the ZZK rules end the entry |
| ZZK čl. 30 st. 1 (building folio: joint ownership of the unit owners) vs ZSP čl. 84 st. 4, 334 st. 2 (a fixed co-ownership share) | Same cases: ZSP prevails. The nearest to a candidate: 119/08 and 124/08 are nine days apart |
| ZZK čl. 30 st. 3, 4 (deeds and plan for a unit) vs ZSP čl. 85 | An applicant can meet both; ZSP prevails on what is enough |
| ZZK čl. 26, 29, 90 (right of use) vs ZSP čl. 286–302 (right to build), 330 (unity of land and building) | ZSP prevails; existing rights are kept (čl. 347) |
| ZZK čl. 20, 28 (land debt) vs ZSP čl. 1 st. 2 (list of real rights without it) | Čl. 28 says what may be entered, not that it can be created |
| ZZK čl. 58 st. 1 (burdens copied to all parts on division) vs ZSP čl. 204, 263 st. 2 | ZSP is later and narrower (servitudes) |
| ZZK čl. 62 st. 1 (deletion on request) vs ZSP čl. 329 (old mortgages, ex officio) | ZSP is later and narrower |

### With the other acts

| Pair | Why nothing is recorded |
|---|---|
| ZZK čl. 76 (appeal to the court, 15 days) vs ZPK čl. 136 st. 1 (appeal to the Uprava, 8 days), for an entry made by the Uprava's officer | ZPK čl. 191 st. 2 sends the officer to the rules of ZZK, and čl. 102 st. 4 extends to the land register only the rules of čl. 102. If čl. 76 is not a rule 'on maintenance', čl. 198 ended it. Either way one rule is left. **Which one is open** |
| ZZK čl. 76 vs Zakon o opštem upravnom postupku čl. 213, 215 | That law yields to a special one (čl. 2, 3, 215). Same open question |
| ZZK čl. 76 vs Zakon o vanparničnom postupku čl. 17 (8 days) | 'Ako zakonom nije drugačije određeno' |
| ZZK čl. 41 st. 1 (consent of the person entered) vs ZPK čl. 102 st. 2–4 (entry on a chain of deeds; first entry of a building; also in the land register) | ZPK is later and names the land register |
| ZZK čl. 11–14, 27 st. 1 (courts keep the registers) vs ZPK čl. 190–193 | ZPK is later and express |
| ZZK čl. 45 st. 2, 53 vs Zakon o izvršnom postupku čl. 72 st. 5 (effect from the newspaper notice) | ZZK čl. 45 st. 2 lets another rank be entered. The case needs a folio newly established under ZZK chapter VIII, which has ended |
| ZZK čl. 41 vs Zakon o izvršnom postupku čl. 72 st. 1, 74 st. 2, 157 st. 2; Zakon o stečaju čl. 61, 103; Zakon o parničnom postupku čl. 281 st. 4 | Entries by court order: čl. 41 st. 3 |
| ZZK čl. 9 vs Zakon o stečaju čl. 106 st. 1, 114 st. 2 | Both articles save acquisitions made in reliance on the register |
| ZZK čl. 41 vs Porodični zakon čl. 305 st. 1 (the other spouse's consent) | A limit on the spouse who disposes; it adds to čl. 41 |

## Noticed, not findings

- **Čl. 41 st. 5** says 'уколико нису укључени заостаци чинидби' where the FBiH twin has 'nisu isključeni': the condition is turned round. Probably a slip. The act states no purpose that the rule defeats, so it is no `inverted_rule`.
- **ZSP čl. 204 st. 1, 2 vs čl. 263 st. 2** (servient land divided: the servitude stays on all parts until ended on request, or only where it was exercised): a pair within ZSP, not weighed here. MH-2713 reads that act.
- Zakon o izvršnom postupku čl. 113 st. 4 still sends to ZZK chapter VIII: a stale reference since 2012.
- Wrong references already in `meta.json` or noted by MH-139: čl. 41 st. 6, čl. 67 st. 4, čl. 5 st. 1.

## Limits

- **Not in `corpus/`, so not compared:** the RS laws on notaries, court fees, administrative fees, expropriation and land consolidation, the Zakon o katastru 60/11, the 105/03 rulebook on electronic registers.
- The text of ZZK is the project's own consolidation. Constitutional Court decisions on it were not searched for (`meta.json`). The original čl. 30 of 67/03 is not in `corpus/`.
- The constitutions, the treaties and the state data protection law were not compared in this reading.
