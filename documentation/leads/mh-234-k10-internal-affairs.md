# MH-234: Kanton 10 (Hercegbosanska županija), internal affairs — candidate search

Acts (ingested and extracted in MH-233): `corpus/canton-10/zakon-o-unutarnjim-poslovima-kantona-10` (ZUP, Narodne novine
Hercegbosanske županije 11/23 as published; 89 entries, čl. 22 ¶2 printed '(.2)') and
`corpus/canton-10/zakon-o-policijskim-sluzbenicima-kantona-10` (ZPS, 11/23 as published; 136 entries). No amending act was
found to 10/25 (meta.json). Every paragraph and item of both is linked to a norm or a review record (coverage: nothing
unread or ambiguous). Both laws replaced older laws not in `corpus/` (ZUP čl. 88: 3/02 … 7/18; ZPS čl. 134: 4/07, 8/08,
7/18) and entered into force on 30. 12. 2023.

The ZUP follows the 2015–2016 model of the BPK, ZDK, USK and Sarajevo interior laws (Independent Board, Office for public
complaints, the commissioner's disciplinary liability before the Board); the ZPS follows the 2018 model of Sarajevo
(38/18), BPK 13/19 and Tuzlanski 7/22 (point groups of čl. 109 st. 2, the sanction table of čl. 114 st. 3, mandatory
termination in st. 6 and 7), in Croatian. Their findings (MH-153/500, MH-162, MH-171, MH-180, MH-189, MH-198, MH-207,
MH-216, MH-225) were read as controls and each counterpart checked in the Kanton 10 text.

Federal law read where it binds the canton (all in `corpus/fbih/`): Zakon o unutrašnjim poslovima FBiH 81/14 čl. 6; Zakon o
upravnom postupku čl. 1, 2, 222, 227; Zakon o penzijskom i invalidskom osiguranju čl. 2, 45, 46 (through BIH-0604/0855 for
the rest); Zakon o ministarskim, vladinim i drugim imenovanjima čl. 1, 2, 3, 6, 8, 9, 12. No state law in `corpus/` governs
the matters of the two acts (the state laws on classified information, personal data, identity cards, travel documents,
personal identification numbers and citizenship that the acts touch are not ingested; deferred to MH-832). The cantonal
Zakon o plaćama i naknadama policijskih službenika Kantona 10 (8/22, 1/24), the HBŽ civil service law (both MH-828) and a
'Zakon o radu Hercegbosanske županije' (ZPS čl. 97, 100 st. 2) are not in `corpus/`; their pairs are deferred to MH-832.

## What was read

Every entry of both acts in order: scope and definitions first (ZUP čl. 1–2, 9, 64; ZPS čl. 1–4, 35 st. 1, 38, 48 st. 3,
105 st. 1), the transitional and final articles (ZUP čl. 85–89; ZPS čl. 129–136), then every chapter: the Ministry's
budget, internal affairs and assistance (ZUP čl. 1–18), organisation, the minister and the commissioner (čl. 19–26), the
Independent Board, the selection, evaluation and dismissal of the commissioner (čl. 27–47), his disciplinary liability
(čl. 48–55), the Office for public complaints (čl. 56–63), staff, cadets and awards (čl. 64–70), cooperation (čl. 71–83),
review and bylaws (čl. 84–86); police powers and force (ZPS čl. 5–45), duties and rights (čl. 46–52), vacancies, selection
and training (čl. 53–69), placement, probation, the commissioner's rank and mandates elsewhere, transfers and surplus (čl.
70–80), ranks, promotion and evaluation (čl. 81–94), pay (čl. 95–96, referred to the pay law), working time and leave
(čl. 97–103), insurance service and pension (čl. 104–106), discipline and suspension (čl. 107–120), damages (čl. 121–123),
end of employment (čl. 124–125), the police board (čl. 126–127) and supervision (čl. 128). Each act was compared within
itself, the two with each other (the commissioner's appointment, conditions, rank, disciplinary liability and employment
status; the personnel powers of the minister and the commissioner) and both with the federal provisions above.

## Tool searches

- `scripts/discovery/schedules/k10-zps-101.json` (ZPS čl. 101 st. 2, leave by years of service, rows 'od 2 do 4 godine' to
  'preko 25 godina'): fresh Lean search, overlaps at 4, 6, 8, 10, 12, 15, 18, 20 and 23 years (shared ends on the inclusive
  reading of 'od … do'), no gap from 2 years; all genuine (one provision, crossing conditions). Reread: BIH-0890. The text
  layer gives the table as one run of cells, which `run.py` could not cite by row (MH-216 reads rows printed as lines of
  cells joined by ' | '); `run.py` now takes the rows a schedule declares in `table_rows` and checks that header and rows
  make up the run exactly (test `Mh234`, with negative controls; `docs/method/discovery.md`). The first row ('od 6 mjeseci do
  2 godine') counts months and is in `outside`; its shared end at 2 years was read by hand and named in BIH-0890.
- `scripts/discovery/schedules/k10-zup-22.json` (ZUP čl. 22, the minister's substitute, 'do 30 dana' / 'duže od 30 dana'):
  no overlap, no gap (as ks-zup-22).
- `scripts/discovery/schedules/k10-zup-36.json` (ZUP čl. 36 st. 8–9, the Independent Board's majorities, four votes and five
  for decisions on the commissioner, with the a contrario rules): no overlap, no gap with st. 9 read as the special rule;
  the `noexc` variant collides at four votes on a decision on the commissioner (proved `apart_…` with the exception), as
  ks-zup-34 and bpk-zup-34: settled by specialis, not recorded.
- `scripts/corpus/definitions.py` on both acts: 4 definitions (ZUP čl. 60 st. 3; ZPS čl. 35 st. 1, 38 st. 1, 107 st. 3, the
  last a sentence the tool takes for one), 18 aliases, no circle, no pair of one term in one scope.

## Candidates added (7)

Certify batches: MH-833 (BIH-0890, 0891, 0893, 0894), MH-834 (BIH-0892, 0895, 0896).

| Id | Provisions | Kind | Note |
|---|---|---|---|
| BIH-0890 | ZPS čl. 101 st. 2 (table) | duty_conflict | leave rows share 2, 4, 6, 8, 10, 12, 15, 18, 20, 23 years; from k10-zps-101; counterpart of BIH-0853/0804/0759/0742/0710/0601/0685 |
| BIH-0891 | ZPS čl. 32 st. 2 vs čl. 29 st. 2 | permission_conflict | firearm against a fleeing vessel vs no firearm only to prevent escape; counterpart of BIH-0854/0806/0761/0743/0712/0603/0687; čl. 28 st. 2 (escape among the purposes of coercion) yields 'Ukoliko nije drugačije određeno' |
| BIH-0892 | ZPS čl. 105 st. 2 vs FBiH ZPIO čl. 45 st. 1, 46 st. 1 | duty_conflict | best five years vs average of all years; counterpart of BIH-0855/0807/0762/0744/0713/0688/0604 |
| BIH-0893 | ZPS čl. 71 st. 4 vs FBiH ZUP čl. 227 st. 1 | duty_conflict | eight vs 15 days after a negative probation grade; disciplinary and suspension appeals have 15 days (čl. 115 st. 1, 116 st. 8), so recorded once as BIH-0857/0809/0764/0715/0690 were, the other eight-day appeals named |
| BIH-0894 | ZPS čl. 127 st. 3 vs appointments law čl. 3 st. 1, 6 st. 1, 8 st. 1, 12 st. 3 | duty_conflict | police board appointed from the proposed candidates only; counterpart of BIH-0716/0765/0747/0691/0607/0399 (Sarajevo's law applies the appointments law, Kanton 10's does not) |
| BIH-0895 | ZPS čl. 114 st. 6 vs st. 3 (rows 15–19 and 20–24) | duty_conflict | termination mandatory for breaches 'i), do hh).' with intent and no mitigation, while the 15- and 20-point rows cap the sanction at fines; counterpart of BIH-0858; if 'i)' misprints 'l)' (the model's letter), confined to l) and m) |
| BIH-0896 | ZPS čl. 114 st. 7 vs st. 3 (row 5–9) | duty_conflict | termination mandatory at 60 points over five years, while the rows count the current breach's points only (st. 5); counterpart of BIH-0859 |

## Pairs read and dropped

| Lead | Disposition | Reason |
|---|---|---|
| ZUP čl. 15 vs FBiH Zakon o unutrašnjim poslovima čl. 6 | no collision | as BIH-0404 (USK): the same rule (Constitutional Court decides, the federal minister's interim decision applies until then) where both govern; the K10 text adds conflicts with another canton's ministry, which the federal article does not govern; the BIH-0780/0803 clash (Government vs Court) does not arise |
| ZUP čl. 3, 28 st. 4, 58 st. 3; ZPS čl. 4 (1991 census) | no collision | the 1991 census in every provision; the BIH-0390/0748 split does not arise |
| ZUP čl. 27 st. 2, 31, 33 (Independent Board appointed by the Assembly on its Commission's proposal) and čl. 56 st. 2, 62–63 (Office members appointed by the minister) vs the appointments law | no collision | as BIH-0401–0403 (USK): the acts say who proposes and appoints and are silent on the competition; the appointing body honours both by advertising and appointing the first-ranked; only the police board (ZPS čl. 127 st. 3) restricts the choice to proposed candidates (BIH-0894) |
| ZUP čl. 21 st. 4 tač. d (the minister decides on the employment of civil servants and employees, 'za … koje je nadležan policijski komesar, u suradnji s njim') vs čl. 25 st. 3 tač. g (the commissioner decides on those in the Police Administration 'u suradnji sa ministrom') | no collision | both provisions make it a decision taken in cooperation; a decision the minister and the commissioner take jointly honours both; which of them signs is a drafting question, not two incompatible duties (the substance against the HBŽ civil service law is deferred to MH-832) |
| ZUP čl. 43 st. 3 (the minister decides the commissioner's employment-status rights) vs čl. 25 st. 3 tač. g, ZPS čl. 124 st. 3 (the commissioner decides on police officers' employment) | no collision | čl. 43 st. 3 is the special rule for the commissioner (ZPS čl. 72 refers his appointment and dismissal to the ZUP); nothing makes him decide on himself |
| ZUP čl. 48–54 (the commissioner's breaches, procedure before the Board, fine 15–40% or termination) vs ZPS čl. 107–115 (police officers' discipline) | settled | the commissioner holds the rank of generalni inspektor (ZPS čl. 83 st. 1) and is a police officer, but the ZUP chapter is the special rule for him (one date, 11/23) |
| ZUP čl. 50 st. 1–3 (initiative of the Board 'i/ili' the minister; the minister or, on his initiative, the Prime Minister opens the procedure) and čl. 51 st. 1–2 (the Board conducts it, or a special commission on the Board's initiative) | no collision | st. 3 and čl. 51 st. 2 are exceptions ('Iznimno od stavka …') that cover the joint initiative too; every case has one body |
| ZUP čl. 37 tač. d ('najmanje čin glavnog inspektora ili viši čin') vs ZPS čl. 83 st. 1 (generalni inspektor only for the glavni inspektor appointed commissioner) | no collision | consistent: a candidate is a glavni inspektor (or a commissioner of another body, ZUP čl. 43 st. 4, ZPS čl. 83 st. 3) |
| ZUP čl. 21 st. 5, 25 st. 4 (objection within eight days against the decisions on commissions, 'osim ako drugim zakonom nije drugačije određeno'), 45 st. 6 (the commissioner's objection to the Government within eight days) vs FBiH ZUP čl. 227 | no collision | a prigovor to the body that decided, not a žalba; the Government's first-instance decisions are not appealed under the federal ZUP (čl. 222 st. 5); čl. 227 does not govern them |
| ZUP čl. 22, 26 (substitutes of the minister and the commissioner) | no gap | complementary thresholds (k10-zup-22); čl. 26 st. 1–2 cover every cause and the case where the substitute is prevented too |
| ZUP čl. 31 st. 3–4, 38, 41–43, 46 st. 4, 47 st. 4–6 (selection and dismissal time limits) | no impossible duty | successive periods (applications 15 days, proposal 30, minister eight, direct submission seven, Government 30) that can all be met; čl. 41 st. 3 gives the Board its own route when the minister does not forward |
| ZUP čl. 85, 86; ZPS čl. 129–131 (bylaws within one, three or six months of 30. 12. 2023) | no impossible duty | one version: every period runs from the act that created the duty and could be met (the BIH-0812/0860/0861 shape needs a later act writing a duty under an earlier period); the reference slips (ZUP čl. 85 tač. c 'članak 53.' for 54, čl. 11 st. 4 'stavka (2)', čl. 25 st. 4 'točka 1)', čl. 33 st. 6 'člankom 29.'; ZPS čl. 58 st. 2 'točke 1)', 89 st. 1 'stavaka (3), (4) i (5) ovog članka', 89 st. 6 'članka 85. stavak', 80 st. 2 'članku 75. i') are mechanical, for the lint |
| ZPS čl. 87 st. 1 tač. b (four years with VI stupanj, three with 180 ECTS, two with VII stupanj or 240 ECTS) | settled | 240 ECTS is also 'najmanje 180 ECTS': two minimum times for one officer, the 240-ECTS rule being the narrower one (specialis); no gap (unlike BIH-0692, 180 ECTS is named) |
| ZPS čl. 85 st. 5, 86 st. 3–5 (promotion into mlađi inspektor) | no collision | st. 5 is an express exception to st. 3 ('Iznimno od stavka (3)'); čl. 85 st. 5 leaves out the time in rank (čl. 86 st. 2 tač. a) |
| ZPS čl. 108 tač. d (one day of absence in a month), 109 st. 1 tač. c (at least two in a month), tač. t (three consecutive or five in a year), čl. 124 st. 1 tač. a (five consecutive days: resignation) | no gap; settled | disjoint counts for tač. d and c; tač. c and t overlap at three consecutive days, settled by čl. 114 st. 5 (one sanction by the breach with the most points); tač. a of čl. 124 ends the employment by law, after which no sanction is due (as MH-216 read the ŽZH pair) |
| ZPS čl. 108 tač. g, h (without serious consequences) vs čl. 109 st. 1 tač. a, i | settled | the lighter items are the narrower rules ('bez težih posljedica', 'ukoliko nije nastupila teža posljedica') |
| ZPS čl. 109 st. 2 (point groups a–c, d–g, h–k, l–m, n–u, v–hh) and čl. 114 st. 3 rows (5–9, 10–14, 15–19, 20–24, 25+) | no gap | the groups cover every item of st. 1 once (Croatian lettering: p, r, s, t, u, v, z, aa …); points come only in 5, 10, 15, 20, 25, 30 and no fraction of past points is added (unlike BIH-0602/0686/0811) |
| ZPS čl. 110 st. 4–5, 113, 118, 119 (internal and disciplinary time limits, limitation) | no collision | ceilings on nested stretches that can all be met by deciding earlier (30 days within three months for minor breaches; three plus two months, seven and 30 days, 90 days within one year for severe ones); limitation interrupted by procedural acts (čl. 119 st. 3), not running during a criminal investigation (st. 4) |
| ZPS čl. 101 st. 2 (no row below six months of service) | no gap | the labour laws apply where the ZPS is silent (čl. 97); the FBiH Zakon o radu gives the outcome |
| ZPS čl. 102 st. 1 (paid leave up to 30 working days a year; up to 7, 2, 7, 5, 5, 3 days and a day per donation) | no collision | ceilings on entitlements: the total cap and the item caps can all be honoured |
| ZPS čl. 104 (12 months count as 16) vs FBiH ZPIO | no collision | ZPIO čl. 2 tač. e leaves the posts with increased duration to special regulations (as MH-198, MH-216, MH-225 read it) |
| ZPS čl. 48 st. 1 tač. a (no executive function on appointment) vs čl. 127 (police officers on the police board), ZUP čl. 26 st. 2 (an officer appointed acting commissioner) | no collision | the board is a review body, not an 'izvršna funkcija' on any settled reading, so nothing is recorded (as MH-225); the acting commissioner falls under the exception for heads of police bodies |
| ZPS čl. 58 st. 1 tač. b (age 18–27 and up to 35) | not compared | the state Zakon o zabrani diskriminacije is not in corpus/ |
| ZPS čl. 133 (UN/IPTF certification) | no dead rule | st. 1–2 govern persons decertified and employed before 30. 12. 2023, st. 3–6 those employed after; both sets can be non-empty in law, however rare in fact |
| ZPS čl. 95–96, 98 st. 3, 117 (pay) and ZUP čl. 21 st. 4 tač. d, 25 st. 3 tač. g, 64 st. 3, 66, 69 st. 1 (civil servants) and ZPS čl. 97, 100 st. 2 (Zakon o radu HBŽ) | deferred (MH-832, after MH-828) | the pay law, the HBŽ civil service law and the cantonal labour law are not in corpus/ |
| ZUP čl. 6 st. 3, 12 tač. m–v, 20 tač. a–k; ZPS čl. 34–39, 47 (identity documents, citizenship, personal names, classified information, personal data) vs state laws | deferred (MH-832) | not in corpus/; a competence question, candidate only (cf. BIH-0400) |

## Single-provision techniques

- dead_rule: every joined condition and in-text reference read. ZPS čl. 32 st. 2 ('na plovnim putovima') can hold; čl. 105
  st. 1 (15 years of uninterrupted insurance service as an officer and the status at retirement) can hold; čl. 89 st. 1
  (the top grade for three years, half the time in rank) can hold; čl. 86 st. 5 (ten years of service on 30. 12. 2023)
  held on that day; čl. 133 as above; ZUP čl. 87 (transitional mandates) held once. No rule whose own conditions can never
  hold.
- impossible_duty: every time limit read. One version of each act, so the bylaw periods (ZUP čl. 85–86; ZPS čl. 129–131)
  run from the act for duties of the act and could be met; the duties with periods (ZUP čl. 31 st. 3, 33 st. 4, 36 st. 1,
  38, 41–43, 45 st. 1, 4, 7, 46 st. 4, 47 st. 4, 6, 49 tač. p, 57 st. 2, 61; ZPS čl. 33, 60 st. 4 tač. f, 63 st. 1, 74, 88
  st. 2, 5, 98 st. 3, 101 st. 4, 110 st. 3–5, 113, 115 st. 2, 118, 125 st. 1, 126 st. 4–5) can be met. Nothing found.
- gap: express domains read (ZUP čl. 1, 22, 26, 36; ZPS čl. 1, 71 st. 3, 92 st. 1, 101 st. 2, 109 st. 2, 114 st. 3). The
  substitutions of the minister and the commissioner, the Board's majorities, the probation grades, the point groups and
  the sanction rows cover their cases; leave below six months is governed by the labour law.
- definition_defect: definitions.py as above; by hand also ZUP čl. 30 st. 2 (sukob interesa), 64 st. 1–2 (policijski
  službenici); ZPS čl. 2 st. 2, 35 st. 1, 38 st. 1, 48 st. 3 (članovi uže obitelji), 105 st. 1 (the person defined by ZPIO
  čl. 2, which refers back to the special law: one meaning). 'Policijski službenik' is defined in each act, consistently
  (two acts, two scopes). No unsatisfiable or indeterminate definition.
- temporal_scope: both acts as published in 11/23, in force 30. 12. 2023; they repealed the earlier laws (ZUP čl. 88, ZPS
  čl. 134), keep earlier bylaws in force until the new ones (ZUP čl. 88 st. 2, ZPS čl. 134 st. 2) and pending procedures
  under the old law (ZPS čl. 135), and keep the mandates of the commissioner, the Board and the Office (ZUP čl. 87). The
  federal partners (ZUP FBiH 2/98 … 61/22, ZPIO 13/18 … 6/26, the appointments law 12/03 … 65/13) govern together with them
  today. No pair that cannot govern at the same time.
- joint_compliance: composition rules ZUP čl. 28 (seven members, at least two lawyers, 1991 composition, gender and
  territory), 51 st. 2 and 52 st. 2 (commissions of three, two lawyers), 58–59 (three: one Ministry civil servant and two
  citizens, the chair a lawyer, 1991 composition and gender); ZPS čl. 60 st. 1 (five: three officers of samostalni
  inspektor or higher, one with the union's consent, two civil servants), 88 st. 3 (three officers, viši inspektor or
  higher, one with the union's consent), 112 st. 2 (chair and two members with deputies: two officers of viši inspektor or
  higher, a civil servant, at least one law graduate), 127 st. 1–2 (two officers, one civil servant, at least one lawyer).
  No Collective/Shares module was written; read: each body's rules can be met together.
