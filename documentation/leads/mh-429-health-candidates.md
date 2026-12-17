# Candidates, health insurance part 3 (MH-429): leads weighed and pairs dropped

Follow-up of MH-127 (`mh-127-health-candidates.md`) and MH-426 (`mh-426-health-candidates.md`). MH-425 ingested the third RS
rulebook under the Zakon o obaveznom zdravstvenom osiguranju ("ZZO", 93/22 with 132/22 and 67/26): the **Правилник о поступку
одобравања лијечења изван Републике Српске и начину остваривања здравствене заштите у иностранству** (106/23, the Minister's,
under ZZO čl. 57 st. 4; it repealed 51/23, čl. 28, and keeps 51/23 for procedures begun under it, čl. 27). Its five leads came
as a comment on MH-429.

Read first: the rulebook in full (29 articles; Прилог 1–3 not ingested). In the ZZO: čl. 1, 3, 12, 14–15, 27–28, 43, 57–70, 101
and 115, with the amendment record for čl. 55–71 (`scripts/corpus/amendments/rs-zakon-o-obaveznom-zdravstvenom-osiguranju.json`).
67/26 replaced čl. 62 and čl. 69 whole (its čl. 27 and 29) and inserted čl. 64 st. 3–4 (its čl. 28). It did not touch čl. 57–61,
63, 65–68 or 70. In the RS Zakon o zdravstvenoj zaštiti: čl. 59–60 (levels, consilia at the secondary level).

**The 93/22 wording.** The rulebook (November 2023) was written against 93/22 with 132/22. To see what 67/26 changed, the
93/22 text of čl. 62–69 was read in the Assembly's adopted DOCX (the first `source_urls` entry of the ZZO's `meta.json`, the
source the corpus act is built from). It is not in corpus as a separate version. In 93/22:
- čl. 62 st. 1 allowed treatment outside RS in an institution with which the Fund has a contract under the Serbia agreement
  (60/07), with no exhaustion test; st. 2 allowed other states only by way of exception;
- čl. 69 was a list of documents for treatment in a non-contracted institution, 'na prijedlog zdravstvene ustanove izvan
  Republike iz člana 62.'.

The rulebook's čl. 3 st. 1–3 already had the exhaustion-then-Serbia-then-anywhere order that 67/26 put into the law. Its
čl. 15 st. 1 follows the old čl. 69 list.

**Прилог 1 (the List).** It is not in corpus. To see whether it reaches medical rehabilitation (for BIH-0153), gazette pages
19–29 were rendered with `scripts/corpus/render_outlines.py` and their group headings read. Those headings are surgical,
diagnostic and specialist services (transplantation, radiotherapy, cardiovascular and neurosurgery, paediatrics and others,
nuclear medicine, microbiology). There is no group for rehabilitation or physical medicine. This was not transcribed or checked
against an ingested text.

## Recorded

| Finding | Pair | Severity |
|---|---|---|
| BIH-0184 | 106/23 čl. 21 st. 1, 7 (care abroad on an official trip, in schooling or on a private stay only for persons found free of diseases needing longer or permanent treatment; the form refused when health is 'unstable') vs ZZO čl. 58 st. 1 tač. 3, čl. 59 st. 1, čl. 3 st. 2 | medium |
| BIH-0185 | 106/23 čl. 14 st. 1–2 (a **secondary**- or tertiary-level consilium may refer in an emergency outside RS) vs ZZO čl. 68 st. 1 and čl. 63 st. 1 (tertiary only) | medium |
| BIH-0186 | 106/23 čl. 14 st. 4 (the referring institution bears the costs if its proposal is later than three days) vs ZZO čl. 68 st. 4 (costs shift only for an unjustified referral; compare čl. 66 st. 4) | medium |
| BIH-0153 (updated) | 106/23 čl. 3 st. 1 and čl. 8 st. 1 added as norms. The rulebook restates ZZO čl. 62 st. 1–3 and 63 st. 1, never mentions rehabilitation, and its List seems to have none. The clash with ZZO čl. 62 st. 1 dates from 67/26. Still a candidate. | medium |

## Leads weighed (MH-425 comment)

| Lead | Verdict | Reason |
|---|---|---|
| 1. Pre-departure health check, čl. 21 st. 1, 7 vs ZZO čl. 58–59 | **candidate** BIH-0184 | The law names who has the right and adds only the notification condition (čl. 60). The delegation (čl. 57 st. 5, 'način, sadržaj i obim') does not cover excluding a class of insured persons ('obim' is quantities, čl. 28 st. 1). The lead's own witness (a *stable* chronic disease) is weak because st. 6 issues the form when the state is stable. The finding uses an 'unstable' assessment (st. 7) and keeps the literal reading of st. 1 as a second witness. Doubt: the treaties (čl. 59 st. 1, čl. 57 st. 5 'u skladu sa zaključenim ugovorom') are not in corpus. |
| 2. Private stay capped at 60 days a year, čl. 23 st. 1 tač. 5 | dropped | A period is a quantity, so it falls within 'obim', which čl. 57 st. 5 delegates and čl. 28 st. 1 defines as 'veličine kojima se može izraziti sadržaj prava'. 'Privremeni boravak' is not defined by the law, and the cap reads as its measure. The 30 days for an official trip (tač. 3) and the school year (tač. 4) are the same kind of rule. The treaties may set periods too (not in corpus). |
| 3. Emergency referral by a secondary-level consilium, čl. 14 st. 1 vs ZZO čl. 68 st. 1, 63 st. 1 | **candidate** BIH-0185 | Both law articles name the tertiary level, and čl. 68 is the only exception to prior approval. Secondary-level consilia exist (ZZZ čl. 59 st. 2 t. 2). The bylaw is narrower on the kind of emergency ('витална угроженост'), so the scopes cross. Doubts are in the finding: the law says no 'only', and bylaw st. 2 sends the proposal 'у складу са чланом 8. став 1.' (a tertiary consilium). |
| 4. Costs for a late proposal, čl. 14 st. 4 vs ZZO čl. 68 st. 4 | **candidate** BIH-0186 | The law sets the three days (st. 2) but shifts costs only for an unjustified referral (st. 4). Where the legislature wanted a cost consequence for lateness, it wrote one (čl. 66 st. 4, extensions). The bylaw's second case ('није било оправдано и у складу са чланом 3.') adds little, because čl. 3 restates ZZO čl. 62. |
| 5. Treatment in a non-contracted institution, čl. 15 vs ZZO čl. 69 st. 1 (67/26) | dropped | Since 67/26 the law has two routes: a proposal by the contracted Serbian institution, **or** approval 'kada Fond posjeduje potvrdu' that the Serbian institution cannot treat. Bylaw čl. 15 st. 1 has the insured person file with the Serbian institution's opinion, discharge letter or confirmation that the approved treatment was not possible (item 3). That document is such a confirmation, so the law's second route covers the case. Bylaw čl. 15 st. 2 (the Fund holds a confirmation) adds a proposal of an RS consilium as a document attached to the request ('уз захтјев осигурано лице прилаже: 1) приједлог конзилијума'). That is documentation, which čl. 69 st. 2 delegates to the bylaw, and it narrows the law's permission rather than contradicting it. The bylaw has no route on a Serbian institution's own proposal, but silence collides with nothing, and the law applies directly. Whether čl. 63 st. 1 (tertiary consilium) also governs čl. 69 cases, against the bylaw's 'конзилијума здравствене установе у Републици' at any level, is unclear. Čl. 69 st. 1 now asks for no RS proposal at all, so requiring one at any level does not go beyond it. |
| First follow-up examination (ZZO čl. 67 st. 1; bylaw čl. 13) | dropped | Agreed with MH-425: the bylaw covers only later follow-ups and is silent on the first one. |
| Not starting treatment within six months (ZZO čl. 65 st. 2; bylaw čl. 10 st. 2–3) | dropped | Alternative routes. St. 3 keeps the new request of the law open. |
| ZZO čl. 62 st. 4 and čl. 64 st. 3–4 (67/26) with no counterpart in the bylaw | dropped | These were added after the bylaw and apply directly. The silence collides with nothing, and the ZZO names no domain of the bylaw that would make it a `gap`. |
| ZZO čl. 64 st. 6 'rješenje iz stava 3.' | already noted | A stale reference after 67/26's renumbering (MH-127, cluster A, mechanical slips). |
| Bylaw čl. 15 st. 4 omits the duration of treatment | dropped | An internal difference in what the commission sets, with no collision: ZZO čl. 64 st. 2 has the commission set the duration in every case, and nothing forbids it under čl. 15. |
| Bylaw čl. 19–20, 22 | dropped | Procedure the law leaves to the bylaw (who applies, five days before departure, the foreign pensioner's copy of registration 'ако међународним уговором није другачије одређено'). |

## For BIH-0153 (rehabilitation in Serbia)

Unchanged as a candidate, with these points added to its norms and explanation.
- The rulebook does not mention medical rehabilitation. Its scope (čl. 1) uses the law's words 'лијечење и/или спровођење
  дијагностичког поступка'.
- Its List seems to have no rehabilitation services (above, unverified). Čl. 4 st. 2 and čl. 8 st. 5 still allow conditions off
  the List.
- The clash with ZZO čl. 62 st. 1 exists only since 67/26. Under 93/22, contracted Serbian institutions were the first route with
  no exhaustion test, and the rehabilitation bylaw (69/24, 53/26) follows that.
- Against 106/23 čl. 3 st. 1, the rehabilitation bylaw prevails as the later and more special RS bylaw, so the bylaw-against-bylaw
  pair is not recorded.
- The question the finding turns on is still whether 'liječenje' in ZZO čl. 62–64 includes medical rehabilitation. The rulebook
  does not answer it.

## Own pairs considered and dropped

- **Bylaw čl. 14 st. 2** ('у складу са чланом 8. став 1.', a proposal by a tertiary consilium, from an institution that under
  st. 1 may be secondary-level). This is internal friction, written into BIH-0185 as a doubt, not recorded separately.
- **Bylaw čl. 16 st. 2** ('само у здравственим установама које су у систему јавног здравства') vs ZZO čl. 57 st. 2 ('može
  koristiti … u javnim zdravstvenim ustanovama'). Same rule; the bylaw's 'only' makes explicit what the law implies.
- **Bylaw čl. 19 st. 2 t. 3, čl. 20 st. 2** (a certificate of fitness for the work abroad, for posted workers and diplomatic
  staff). This is a document about fitness for the job the person is sent to do, not a health condition on the right like čl. 21.
  Dropped. It could be weighed together with BIH-0184 if that finding is certified.
- **Bylaw čl. 21 st. 1 'ради приватног посла'** narrows ZZO čl. 58 st. 1 tač. 5 ('na privremenom boravku', any purpose). Bylaw
  čl. 17 st. 1 tač. 5 repeats the law's wider words, so čl. 21 and 23 may only describe the usual case. Noted inside BIH-0184's
  scope, not recorded.
- **Bylaw čl. 5** (emergency treatment elsewhere in BiH 'према одредбама Споразума …') vs ZZO čl. 62 st. 6–7. The 93/22 čl. 62
  st. 4 had the same words. 67/26 moved the agreement into a separate st. 7 ('mogu zaključiti sporazum'). No collision.
- **Bylaw čl. 6** (co-payment, or exemption from it, for every person under čl. 3) vs ZZO čl. 62 st. 5 (co-payment in the
  cases of st. 2 and 3). The bylaw defers to the law and the co-payment rules ('у складу са законом'). MH-127 weighed the
  co-payment rulebook's 10 % (cluster B).
- **Bylaw čl. 4 st. 2, čl. 8 st. 5** (conditions not on the List 'у одређеним околностима'). ZZO čl. 57 st. 5 leaves the kinds
  of disease to the bylaw, and the law's own test (čl. 57 st. 3, čl. 62 st. 1) still applies through bylaw čl. 9 st. 2. No
  collision.
- **Bylaw čl. 24, 25, 26** restate ZZO čl. 60 and 61 (notification and its excuse, refund, a later or new form).
- **Bylaw čl. 7** restates ZZO čl. 62 st. 8 (persons under 18). The List nevertheless has paediatric groups (pp. 24–25, 27), which
  may serve persons over 18 with conditions treated by paediatric services, or the children's rules may refer to it. Not a
  collision of norms. A later session could weigh it if the children's rules are ingested (not in corpus).
