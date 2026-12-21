# MH-225: Kanton Sarajevo, internal affairs — candidate search

Acts (ingested and extracted in MH-224): `corpus/canton-sarajevo/zakon-o-unutrasnjim-poslovima-kantona-sarajevo` (ZUP,
Službene novine Kantona Sarajevo 1/16 with 26/19, 31/19, 39/20 and 18/26 applied; 100 entries, čl. 16a inserted) and
`corpus/canton-sarajevo/zakon-o-policijskim-sluzbenicima-kantona-sarajevo` (ZPS, 38/18 with 26/19, 39/20 and 18/26 applied;
138 entries, čl. 2a, 73a, 75a inserted, čl. 130a repealed). Every paragraph and item of both is linked to a norm or a
review record (coverage: nothing unread or ambiguous). The ZUP's 18/26 provisions from čl. 8 tač. b of the amending law
on (ZUP čl. 27 tač. b, 34 st. 8, 35 tač. c and the deletion of tač. h, 43 st. 2, 44 st. 3, 61 st. 7, 64 st. 4 tač. b, 71)
were read in the Government's proposal, as MH-224 applied them (meta.json; MH-819 looks for the gazette page).

The ZUP is the 2015–2016 model the BPK (6/15), ZDK (13/18) and USK (13/16) interior laws follow; the ZPS is the
2018 model close to BPK 13/19 and Tuzlanski 7/22. Their findings (MH-153/500, MH-162, MH-171, MH-180, MH-189, MH-198,
MH-207, MH-216) were read as controls and each counterpart checked in the Kanton Sarajevo text.

Federal law read where it binds the canton (all in `corpus/fbih/`): Zakon o unutrašnjim poslovima FBiH 81/14 čl. 1–9,
102, 103; Zakon o upravnom postupku čl. 1, 2, 222, 227 (through BIH-0381/0396/0809); Zakon o penzijskom i invalidskom
osiguranju čl. 2, 36–38, 40, 45, 46 (through BIH-0807/0808); Zakon o ministarskim, vladinim i drugim imenovanjima (which
ZUP čl. 29 st. 5, 70 st. 2 and ZPS čl. 121 st. 8 apply); Zakon o radu čl. 1 (applied by ZPS čl. 93, 96 st. 2). No state law
in `corpus/` governs the matters of the two acts (the state laws on classified information, personal data, identity cards,
travel documents and personal names that the acts touch are not ingested).

## What was read

Every entry of both acts in order: scope and definitions first (ZUP čl. 1–5, 71; ZPS čl. 1–4, 2a, 34 st. 1, 37, 122 st. 1),
the transitional and final articles (ZUP čl. 92–99; ZPS čl. 126–134), then every chapter: the Ministry's competences, budget
and organisation (ZUP čl. 6–20), the minister and the commissioner (čl. 21–24), the Independent Board and the selection,
evaluation and dismissal of the commissioner (čl. 25–50), his disciplinary liability (čl. 51–58), Assembly oversight and the
Public Complaints Board (čl. 59–70), staff, training and awards (čl. 71–77), cooperation (čl. 78–91); police powers and force
(ZPS čl. 5–40), duties and rights (čl. 41–47), entry, selection and training (čl. 48–68), the commissioner and mandates in
other bodies (čl. 69–71), transfers, schooling and surplus (čl. 72–77), ranks, promotion and evaluation (čl. 78–91), pay
(čl. 92, referred to a separate law), working time and leave (čl. 93–100), discipline and suspension (čl. 101–114), damages
(čl. 115–117), end of employment (čl. 118–119), the police board (čl. 120–121) and pension (čl. 122–123). The amendment
history was read from the edit lists (`scripts/corpus/amendments/canton-sarajevo-*.json`) and meta.json; the 1/16 and 38/18
wording of the provisions an amending law replaced was read in the gazette pages the Ministry posts
(`scripts/corpus/ks_internal_affairs.py --lines 38/18`) where a finding turns on it (ZPS čl. 121, 126, 129).

## Tool searches

- `scripts/discovery/schedules/ks-zps-97.json` (ZPS čl. 97 st. 2 tač. b–i, leave by years of service): fresh Lean search,
  overlaps at 5, 7, 10, 12, 15 and 20 years (shared ends on the inclusive reading of 'od … do'), no gap from 3 years; all
  genuine. Reread: BIH-0853. Tač. a ('od šest mjeseci do tri godine') counts months and is in `outside`; its shared end at
  3 years was read by hand and named in BIH-0853.
- `scripts/discovery/schedules/ks-zup-22.json` (ZUP čl. 22, the minister's substitute by the length of the absence, 'do
  30 dana' / 'duže od 30 dana'): no overlap, no gap.
- `scripts/discovery/schedules/ks-zup-34.json` (ZUP čl. 34 st. 8–9, the Independent Board's majorities, four votes and five
  for decisions on the commissioner, with the a contrario rules): no overlap, no gap with st. 9 read as the special rule;
  the `noexc` variant collides at four votes on a decision on the commissioner (proved `apart_…` with the exception), as
  BPK (bpk-zup-34): settled by specialis, not recorded.
- `scripts/corpus/definitions.py` on both acts: 6 definitions (two headings, ZUP čl. 65 st. 2, ZPS čl. 37 st. 1, 67 st. 1,
  101 st. 2), 20 aliases, no circle, no pair of one term in one scope.

## Candidates added (9)

Certify batches: MH-824 (BIH-0853, 0854, 0857), MH-825 (BIH-0855, 0856, 0858), MH-826 (BIH-0859, 0860, 0861).

| Id | Provisions | Kind | Note |
|---|---|---|---|
| BIH-0853 | ZPS čl. 97 st. 2 tač. b vs c (and the other shared ends) | duty_conflict | leave rows share 3, 5, 7, 10, 12, 15, 20 years; from ks-zps-97; counterpart of BIH-0804/0759/0742/0710/0601/0685 |
| BIH-0854 | ZPS čl. 31 st. 2 vs čl. 28 st. 2 | permission_conflict | firearm against a fleeing vessel vs no firearm only to prevent escape (KS adds escapes of persons deprived of liberty and convicts to the exceptions); counterpart of BIH-0806/0761/0743/0712/0603/0687 |
| BIH-0855 | ZPS čl. 122 st. 2 vs FBiH ZPIO čl. 45 st. 1, 46 st. 1 | duty_conflict | best five years vs average of all years; counterpart of BIH-0807/0762/0744/0713/0688/0604 |
| BIH-0856 | ZPS čl. 123 vs FBiH ZPIO čl. 37, 38 st. 1 | duty_conflict | special service counted as insurance service; counterpart of BIH-0808/0763/0745/0714/0689/0605 |
| BIH-0857 | ZPS čl. 67 st. 3 tač. b vs FBiH ZUP čl. 227 st. 1 | duty_conflict | eight vs 15 days after a negative probation grade; disciplinary and suspension appeals have 15 days (čl. 109 st. 1, 110 st. 8), so recorded as BIH-0809/0764/0715/0690 were, the other eight-day appeals named |
| BIH-0858 | ZPS čl. 108 st. 6 vs st. 3 tač. d (with čl. 103 st. 2 tač. d) | duty_conflict | new: breaches l) and m) carry 20 points, whose row caps the sanction at a fine, while st. 6 makes termination mandatory for l)–hh) with intent and no mitigation; the other cantons' mandatory cases all lie in the top row |
| BIH-0859 | ZPS čl. 108 st. 7 vs st. 3 tač. a | duty_conflict | new: termination mandatory at 60 points over five years, while the rows count the current breach's points only (st. 5) and cap 5–24 points at fines |
| BIH-0860 | ZPS čl. 129 st. 2 (as replaced by 26/19) | impossible_duty | the board to be appointed under the 26/19 conditions 'u roku od tri mjeseca od dana stupanja na snagu ovog zakona' (21. 12. 2018), half a year before 26/19 wrote them (in force 5. 7. 2019); the 38/18 st. 2 had no period and a different board (read in the gazette) |
| BIH-0861 | ZUP čl. 94 st. 1 tač. f (added by 39/20) | impossible_duty | the regulation of čl. 20 tač. c (legal basis written by 39/20, in force 9. 10. 2020) due three months from 1/16's entry into force (15. 4. 2016); BIH-0812 shape; doubt: 39/20 čl. 12 (not in corpus/) sets nine months for bylaws (meta.json) |

## Pairs read and dropped

| Lead | Disposition | Reason |
|---|---|---|
| ZUP čl. 11 vs FBiH Zakon o unutrašnjim poslovima čl. 6 | no collision | the same rule (Constitutional Court decides, the federal minister's interim decision applies until then); the KS text adds conflicts with another canton's ministry, which the federal article does not govern; the BIH-0780/0803 clash does not arise |
| ZUP čl. 4, 26 st. 4, 64 st. 3; ZPS čl. 4 st. 1, 121 st. 9 (1991 census) vs Ustav FBiH | no collision | the 1991 census in every provision; the BIH-0390/0748 split does not arise |
| ZUP čl. 25 st. 2, 29, 64, 69, 70 (Independent Board, Public Complaints Board) and ZPS čl. 120–121 (police board) vs the appointments law | no collision | ZUP čl. 29 st. 5, 70 st. 2 and ZPS čl. 121 st. 2, 8 apply the appointments law and a public competition; the BIH-0401–0403 and BIH-0810/0747/0691 pairs do not arise |
| ZUP čl. 44 st. 3 (18/26: the commissioner stays to the end of his mandate if he meets the retirement conditions) vs ZPS čl. 118 st. 1 tač. d (employment ends by law at 65 + 15, 20 of pension service, or 40 of insurance) and ZUP čl. 48 tač. h | settled | ZUP čl. 44 st. 3 is both later (18/26) and special (the commissioner) |
| ZUP čl. 44 st. 2 (the minister decides the commissioner's employment-status rights) vs čl. 23 st. 3 tač. e and ZPS čl. 118 st. 3 (the commissioner decides on the police officers' employment) | no collision | ZPS čl. 69 refers the commissioner's appointment and dismissal to the ZUP; čl. 44 st. 2 is the special rule for the commissioner, and nothing makes him decide on himself |
| ZUP čl. 41 st. 1 (the minister forwards the Board's proposal 'sa imenima dva predložena kandidata') vs čl. 40 ('najmanje dva kandidata') | no collision | the minister forwards the Board's proposal; the Board can propose two; the wording describes the usual case, no duty clashes |
| ZUP čl. 46 st. 4 (the commissioner's objection to the Government within eight days) vs FBiH ZUP čl. 227 | no collision | a prigovor to the body that decided (the Government, whose first-instance decisions are not appealed under the federal ZUP), not a žalba; čl. 227 does not govern it |
| ZUP čl. 22 st. 1–2, 24 st. 1–2 (substitutes by the length of absence) | no gap | complementary thresholds (ks-zup-22; čl. 24: 'do 60 dana' / 'dužeg od roka iz stava (1)' and the causes of st. 2 read by hand) |
| ZUP čl. 26 st. 2–3, 27 tač. b, i (Board members) and čl. 64 st. 4 tač. b vs 70 st. 1 (Public Complaints Board) | no collision | cumulative conditions that can all be met; čl. 27 tač. b counts the five years 'nakon sticanja visoke školske spreme sa najmanje 240 ECTS', which on its words leaves out pre-Bologna graduates the same item admits: a drafting question, not a rule that can never apply (Bologna graduates qualify) |
| ZUP čl. 36 st. 2, 37 st. 2, 40, 41, 42, 43 (selection time limits) | no impossible duty | successive periods (15 days of applications, 15 days to the proposal, eight to the minister, 30 to the Government) that can all be met; čl. 42 st. 4 fixes the day of direct submission |
| ZUP čl. 94 st. 2 (internal-organisation rulebook within six months, rewritten by 39/20) | not recorded | the 1/16 text already had the duty, which could be met in 2016 (as BIH-0812 left out the rulebooks the earlier text had) |
| ZPS čl. 126 (26/19 lengthened the period from six to nine months, which ended on 21. 6. 2019, before 26/19 entered into force on 5. 7. 2019) | not recorded | an ineffective extension, but every item was a duty of 38/18 that could be met within the original six months; no impossible duty |
| ZPS čl. 128 tač. a ('(član 5. stav (5))', renumbered by 39/20) | not recorded | the subject (special tasks in civilian clothes) was in 38/18 čl. 5 st. 3; the duty could be met in 2018 |
| ZPS čl. 84 st. 1 tač. b (two years) vs tač. c (three years for the officers of čl. 83 st. 5) | no collision | minimum times ('najkraće vrijeme'): three years meets both; tač. c is also the special rule |
| ZPS čl. 83 st. 2 tač. a ('zakonom propisano vrijeme u prethodnom činu') for a promotion into mlađi inspektor under čl. 83 st. 5, for which čl. 84 sets no time | no gap | čl. 82 st. 5 excludes tač. a for that promotion, and under čl. 83 st. 5 the ten years of insurance service in the police take its place; with no time prescribed the condition is met, an outcome |
| ZPS čl. 75a st. 3 (rank of mlađi inspektor for officers who finish 240 ECTS schooling) vs čl. 82 st. 5, 83 | settled | čl. 75a is the special rule for officers the police body sends to school (18/26, later) |
| ZPS čl. 102 tač. d (one day of unjustified absence in a month), čl. 103 st. 1 tač. c (at least two days in a month), tač. t (three consecutive or five in a year) | no gap; settled | disjoint counts for tač. d and c; tač. c and t overlap at three consecutive days, settled by čl. 108 st. 5 (one sanction by the breach with the most points) |
| ZPS čl. 102 tač. h, i (without serious consequences) vs čl. 103 st. 1 tač. a, i (the same conduct) | settled | the lighter items are the narrower rules ('bez težih posljedica', 'ukoliko nije nastupila teža posljedica') |
| ZPS čl. 103 st. 2 (point groups a–c, d–g, h–k, l–m, n–u, v–hh) | no gap | the groups cover every item of st. 1 once, also hh) added by 39/20 (the BIH-0749 slip does not arise) |
| ZPS čl. 108 st. 3 rows (5–9, 10–14, 15–19, 20–24, 25+) | no gap | points come only in 5, 10, 15, 20, 25, 30 (no fraction of past points is added, unlike BIH-0602/0686/0811) |
| ZPS čl. 104 st. 4–5, 107, 112, 113 (internal and disciplinary time limits, limitation) | no collision | ceilings on nested stretches that can all be met by deciding earlier; zastara interrupted under the FBiH Criminal Code (čl. 113 st. 4), not running during a criminal procedure (st. 5) |
| ZPS čl. 97 st. 2 (no row below six months of service) | no gap | the FBiH Zakon o radu applies where the ZPS is silent (čl. 93) and gives the outcome |
| ZPS čl. 100 (12 months count as 16) vs FBiH ZPIO | no collision | as MH-198 and MH-216: ZPIO lets cantonal laws set posts with increased duration |
| ZPS čl. 94 st. 3, 96 st. 2 (overtime) vs FBiH Zakon o radu | no collision | čl. 96 st. 2 applies the Zakon o radu to the duration of overtime |
| ZPS čl. 121 st. 1 (one member an active police officer) vs čl. 44 st. 1 tač. a, st. 2, 118 st. 1 tač. l (no executive function on appointment) | no collision | the police board is a review body, not an 'izvršna funkcija'; whether it is one is not settled by the text, so nothing is recorded |
| ZPS čl. 2a st. 6 (the law applies to the auxiliary police) vs čl. 45 tač. a (right to permanent employment) | settled | čl. 45 tač. a yields 'ako nije drugačije regulisano ovim zakonom'; čl. 2a st. 3 engages them for a fixed time |
| ZPS čl. 52 st. 1 tač. b (age 18–27 and up to 35) | not compared | the state Zakon o zabrani diskriminacije is not in corpus/ |
| ZPS čl. 92, 95 st. 2, 133 st. 2 (pay referred to the Zakon o plaćama i naknadama policijskih službenika KS); ZUP čl. 71 st. 4–5, 72, 96 (civil servants and employees) | deferred (MH-823, after MH-822) | the pay law and the KS Zakon o državnoj službi are not in corpus/; the FBiH Zakon o namještenicima is MH-792 |
| ZUP čl. 8 tač. k–s, 18 st. 1 tač. a–h (identity cards, travel documents, vehicles, driving licences, residence, personal names, citizenship) vs state and FBiH laws | deferred (MH-823) | not in corpus/; a competence question, candidate only (cf. BIH-0400) |
| ZPS čl. 128 tač. b ('(član 41. stav (8))' for the ethics code of čl. 41 st. 7), čl. 131 st. 4 ('tačke b) člana 52.', the age condition, perhaps meant for another item), ZUP čl. 35 (items from g) to i), 18/26 left no h)), ZPS čl. 126, 127 (items after deleted a) and e) not relettered) | not recorded | slips of reference or numbering (mechanical, for the lint) |

## Single-provision techniques

- dead_rule: every joined condition and in-text reference read. ZPS čl. 31 st. 2 ('na plovnim putevima') can hold; čl. 122
  st. 1 (15 years of uninterrupted insurance service as an officer and the status at retirement) can hold; čl. 86 st. 1 (top
  grade for three years, half the time in rank) can hold; čl. 131 (UN/IPTF certification) is spent in practice but its
  conditions can hold; ZUP čl. 95 (transitional mandates) held once. No rule whose own conditions can never hold.
- impossible_duty: every time limit dated to the act that wrote it. Found: BIH-0860 (ZPS čl. 129 st. 2, 26/19) and BIH-0861
  (ZUP čl. 94 st. 1 tač. f, 39/20). The other bylaw periods (ZUP čl. 92–94, 97; ZPS čl. 126–128) run from the act for duties
  of the act; 18/26 added the auxiliary police and helicopter bylaws (ZUP čl. 16a, 18 st. 2; ZPS čl. 2a, 75a) without
  items under those lead-ins. Duties with periods (ZUP čl. 31 st. 4, 34 st. 1, 46, 49 st. 2, 50 st. 4–5, 62 st. 2, 66 st. 2,
  68; ZPS čl. 32, 58, 59, 71, 85, 104, 107, 109, 119) can be met.
- gap: express domains read (ZUP čl. 1; ZPS čl. 1, 97 st. 2, 103 st. 2, 108 st. 3). Nothing found: the substitutions of the
  minister and the commissioner, the Board's majorities, the point groups and the sanction rows cover their cases; the
  leave below six months is governed by the Zakon o radu.
- definition_defect: definitions.py as above; by hand also ZUP čl. 28 st. 2 (sukob interesa), 71 st. 2–5 (policijski,
  državni službenici, namještenici, pomoćna policija); ZPS čl. 2 st. 2, 2a st. 1, 34 st. 1, 122 st. 1 (the person
  defined by ZPIO čl. 2, which refers back to the special law: one meaning). 'Policijski službenik' and 'pripadnik pomoćne
  policije' are defined in each act, consistently (two acts). No unsatisfiable or indeterminate definition.
- temporal_scope: both acts govern together today. ZUP: 1/16 (in force 15. 1. 2016), 26/19 (5. 7. 2019), 31/19
  (2. 8. 2019), 39/20 (9. 10. 2020), 18/26 (15. 5. 2026); ZPS: 38/18 (21. 9. 2018), 26/19 (5. 7. 2019), 39/20 (9. 10. 2020),
  18/26 (15. 5. 2026). 38/18 čl. 133 repealed the ZPS 25/06, 4/08 except its pay chapter until the pay law; ZUP čl. 98 the
  ZUP 22/00. Every candidate's norms govern together today; BIH-0860 and BIH-0861 rest on dates and are recorded under
  impossible_duty.
- joint_compliance: composition rules ZUP čl. 26 (seven members, one lawyer, 1991 composition, gender), 53 st. 3, 54 st. 2,
  55 st. 2 (commissions of three and five deputies with one or two lawyers), 64 st. 1, 3; ZPS čl. 54 st. 1, 85 st. 3 (five:
  three officers, one with the union's consent, a civil servant, an expert), 106 st. 2 (three and deputies, two officers of
  viši inspektor or higher, a civil servant, two lawyers), 121 st. 1, 3–4, 9 (five: union, active and retired officer, two
  citizens; all legal experts; 1991 composition). No Collective/Shares module was written; read: each body's rules can be
  met together.
