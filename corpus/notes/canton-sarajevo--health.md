# Notes on single acts: Kanton Sarajevo, health care and health insurance

Part of `corpus/notes/canton-sarajevo.md`. Sources: `corpus/sources/canton-sarajevo--health.md`; norm conventions:
`corpus/conventions/health.md`.

## Decree on medical devices 22/20 to 39/26 (MH-3391)

`canton-sarajevo/uredba-o-obimu-uslovima-i-nacinu-ostvarivanja-prava-osiguranih-lica-kantona-sarajevo-na-medicinska-sredstva`,
350 norms. How they are to be read:

- **The List has its own norms to come** (MH-3612). It is the entries `Lista A` to `Lista F` (MH-3390), which joined the corpus while the articles
  were being extracted: a norm whose words cite the List carries the condition "the List of medical devices (Lista A to Lista F of this act)
  decides …" and repeats no amount, period or indication from it.
- **Dates.** A norm whose paragraph an amending decree wrote or changed carries "as written by N/NN" and `applies_from`. The final
  articles of 30/21 (čl. 15), 42/22 (čl. 8), 21/23 (čl. 4) and 1/24 (čl. 10) were read in the institute's copies: each enters into force on the
  eighth day after publication, so 6. 8. 2021, 28. 10. 2022, 19. 5. 2023 and 19. 1. 2024. 39/26 applies from 1. 11. 2026. 48/22
  changed only čl. 54 st. (2), which 21/23 replaced. The decree itself is in force since 19. 6. 2020. The date is that of the latest change
  of the paragraph; what stood before is in the gazettes only.
- **Ages.** 'do 26 godina' and 'do navršenih 26 godina' are both `age_years_max`, with the words quoted in a condition; 'starijem od',
  'iznad' and 'preko' are `age_years_above`. Whether a person aged exactly 18 or 26 falls under 'do' is not settled by the text.
- **Who acts.** Where a passive sentence names no body, a condition says so.

Leads, searched in MH-3393 with the outcome in `documentation/leads/mh-3393-ks-health-insurance.md`; not findings:

- čl. 7 st. (2) gives the final decision to the director on the Commission's proposal; čl. 63a st. (2) (42/22) gives it to 'Komisija iz
  člana 7. stav (2)'.
- čl. 9 st. (2) lengthens the period of use by one quarter after any repair; čl. 22 st. (3) allows a repair after the period has expired
  only if the device can be used for at least one quarter more.
- čl. 9 st. (3) and čl. 22 st. (3) cap the share in a repair at 25%; čl. 9 st. (12) calls a device worn out only above 50%. Between the
  two the decree does not say who pays the rest.
- čl. 12 st. (3) and čl. 30 st. (1) regulate the same sanction; only the second says 'privremeno ili trajno'.
- čl. 27 st. (1) makes return the rule; st. (3) requires it only where the Zavod's share was 100%; st. (6) attaches the 50% compensation to
  the duty in the List.
- čl. 28 st. (3) (1/24): the two conditions joined by 'i' (no contract with the supplier; the device does not meet čl. 4) also govern the refund, so the words
  refund a device that does not meet čl. 4 and say nothing of one that does.
- čl. 32 st. (1) was not changed when 42/22 and 39/26 added čl. 63a and 69a and the TAVI valve of čl. 66: its groups do not name the
  prothrombin device, the testicular prosthesis or the valve, which the List has as E 10, F 5a and F 2a.
- čl. 35 st. (3) keeps a list with the single item a) after 30/21 deleted b).
- čl. 49 st. (3) cites the specialist 'iz stava (2)'; the specialist is in the unnumbered paragraph after st. (1).
- čl. 50 st. (5) allows one type of catheter and condom; čl. 51 allows aids, condoms and catheters included, in combination.
- čl. 54 st. (2) a) sets the number of strips only for persons over 18; for younger ones only st. (1) and the List remain.
- čl. 54 st. (4) and čl. 57 st. (5) state the same exclusion.
- čl. 58 st. (1) places the insured person who plans a pregnancy in a sentence that opens with the age limit of 26, while st. (2) has a
  council for persons over 18 without an upper limit.
- čl. 58 st. (2): the council 'Pedijatrijske klinike' for persons up to 18 has three internists and two paediatricians.
- čl. 18 st. (5) b) cites 58/12 by the title of the rulebook on adverse reactions to medicines; the state rulebook on adverse events
  with medical devices (`state/pravilnik-o-pracenju-nezeljenih-pojava-vezanih-za-medicinska-sredstva`) is also in 58/12.
- čl. 71 cites 13/04, 38/07, 29/08 and 40/14 for the earlier decree, čl. 72 and 73 only the last three.

## Rulebooks on sick pay, rehabilitation, waiting lists and control of devices, decision on treatment elsewhere: norms (MH-3392)

Written by `scripts/corpus/ks_health_rulebooks_norms.py` from `ks_health_rulebooks_norms.txt`. How they are to be read:

- **Control of devices 53/18 is not the current text.** 41/19 amended it and has no free copy, so every norm carries a condition that says so. A finding
  that rests on it needs 41/19. It covers devices for disabled war veterans only. Čl. 7 is cited by its printed numbers, st. 4 to 9.
- **Sick pay 25/20 is partial** (`norms_partial`): only what differs from 42/24 or is not in it. Every norm carries its repeal from 1. 11. 2024
  and the cases it still governs (42/24 čl. 13).
- **Waiting lists 36/22.** Čl. 4 st. (5), čl. 5 and čl. 8 st. (5) are the wording of 40/22, from 7. 10. 2022. `Prilog 1` is cited by point (`Prilog 1 tač. 1.1`), its
  point 4 as `Prilog 1`. In tač. 1.4 the limit 'MR dijagnostika do 24 sata' is printed inside the first item under 'odmah' and is read as the heading of the next items.

Leads, searched in MH-3393 with the outcome in `documentation/leads/mh-3393-ks-health-insurance.md`; not findings. 'The Law' is the FBiH Zakon o zdravstvenom osiguranju (`fbih/zakon-o-zdravstvenom-osiguranju`):

- Waiting lists, Prilog 1 tač. 3.1 allows nuclear medicine 'najduže do 45 dana'; čl. 1, čl. 3 st. (1) and the annex's title set 30 days.
- Waiting lists, čl. 4 st. (3) and čl. 5 refund services of an institution without a contract; the Law čl. 40 lets the institute pay such institutions only for emergencies.
  Čl. 4 st. (5) treats the services as urgent.
- Sick pay 42/24 čl. 6 st. (1) caps the refund at 80% without naming the 100% cases of čl. 5 st. (3); the Law čl. 47 st. 2 sets 100% for them and čl. 56 st. 3 and 4 charges the
  compensation after 42 days to the institute. The Law čl. 47 st. 3 lets the institute's board set the highest amount.
- Sick pay 42/24 čl. 8 makes the refund depend on paid contributions; the Law čl. 56 st. 4 obliges the institute to refund within 45 days and names no such condition.
- Sick pay 42/24 čl. 11 counts the 45 days from a claim that is in order ('urednog zahtjeva'), the Law čl. 56 st. 4 from receipt of the claim.
- Sick pay 42/24 čl. 5 st. (1) and čl. 7 st. (1): the minimum pay is a floor for the employer, while the institute refunds no more than what was paid the month before.
- Sick pay 25/20 čl. 8 st. 2 and 4 cap compensation at the lowest pay or the lowest pension; the Law čl. 47 st. 1 sets 80% and the minimum pay as the floor. Čl. 8 st. 3 refers to itself.
- Rehabilitation čl. 2 st. (3) says rehabilitation is inpatient; čl. 3 regulates outpatient rehabilitation. Čl. 3 st. (3) is an exception from itself.
- Rehabilitation čl. 9 brings the rulebook into force eight days after adoption (24. 12. 2020), long before its publication (12. 8. 2021); sick pay 25/20 čl. 16 st. 1 does the same.
- Decision 52/24 čl. 4 st. (1) only permits the institution to notify within five days, but čl. 4 st. (3) and čl. 5 st. (4) make payment depend on the consent that the notice is to obtain.
- Decision 52/24 čl. 5 names no time limit for payment.
- Control 53/18 čl. 22 st. (3): item p has repairs in the warranty period done within 15 days at the supplier's expense, item q allows repairs only after it expires.
- Control 53/18 čl. 9 st. (9) counts the 30 days for delivery from the order, čl. 22 st. (3) item n from receipt of the certified certificate.
- Control 53/18 čl. 16 st. (2) obliges the ministry to terminate after a repeated breach, čl. 16 st. (6) gives it a right to terminate, čl. 25 st. (1) grades the measures.
- Control 53/18 čl. 15 st. (6) item b cites st. (5) item a, which does not exist.
