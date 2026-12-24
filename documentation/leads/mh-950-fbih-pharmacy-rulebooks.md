# MH-950: FBiH pharmacy rulebooks (44/12 … 36/19; 41/12) — leads

Acts read in full, definitions, scope and transitional articles first:

- **P** = `corpus/fbih/pravilnik-o-blizim-uvjetima-u-pogledu-prostora-opreme-i-kadra-kriterijima-za-osnivanje-i-obavljanje-apotekarske-djelatnosti`
  (44/12, 23/13, 27/14, 36/19; 62 articles, 369 norms, with `amending_acts.jsonl`);
- **M** = `corpus/fbih/pravilnik-o-blizim-uvjetima-prostora-opreme-i-kadra-za-specijalizirane-trgovine-za-promet-medicinskim-sredstvima-na-malo`
  (41/12; 23 articles, 83 norms).

Compared with: FBiH Zakon o apotekarskoj djelatnosti (**A**) čl. 1–64, 70–74; Zakon o zdravstvenoj zaštiti FBiH (**Z**) čl. 33, 46, 53–61, 92, 134–137,
162, 163, 165–177, 222, 243, 247; Zakon o upravnom postupku FBiH čl. 11, 12, 216, 221, 224, 225, 227; Zakon o upravnim sporovima FBiH čl. 1, 5, 7–12, 25;
state Zakon o lijekovima i medicinskim sredstvima (**S**) čl. 34, 62, 63, 66, 68, 70, 90, 99, 101, 103, 107, 110–112, 140 and every paragraph on retail, import or
pharmacies; state Pravilnik o medicinskim sredstvima čl. 27, 28, 64 and Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava čl. 13–15 (paragraphs on import);
FBiH Pravilnik 5/20 with 1/26 čl. 1–3, 215–218; ŽZH Zakon o ljekarničkoj djelatnosti čl. 1–3, 5, 11–17, 20–24, 27, 37, 40, 41, 49–53, 66, 67 (the rest: MH-803). It is the only cantonal
pharmacy law in `corpus/`; in the health care laws of Kanton 10, ŽP, TK and ŽZH only the
paragraphs that name pharmacies were read (`show.py search`).

Not in `corpus/`, so not compared: the laws on narcotics, notaries and institutions' registration the rulebooks cite, the waste rulebook 23/11, a cantonal rulebook under ŽZH čl. 12 st. 4.

## Candidates added (8)

| Id | Pair | Weakest point |
|---|---|---|
| BIH-1671 | Ruling ending a pharmacy's work: appeal (P 47 st. 4) / administrative dispute (Z 60 st. 4) | Z does not say 'konačno' |
| BIH-1672 | Public health institute's opinion only for public pharmacies (P 41 st. 2) / for every founder (Z 56 st. 1–2) | may st. 2 only name who is authorised? |
| BIH-1673 | 'Pozitivno mišljenje' (P 41 st. 2, 46 st. 1) / an opinion, conditions of the law (Z 56, 57; A 12) | as BIH-0415, left open by MH-646, MH-667 |
| BIH-1674 | Records in a depot (P 38 st. 1, 2 st. 2 / A 50 st. 2) | 'u skladu sa obimom svog rada' |
| BIH-1675 | New holder of a private pharmacy without procedure (P 47 st. 3) / personal conditions (A 20, 21) | may the ministry check while amending? |
| BIH-1676 | Lease of part of the premises (A 54) / no other purposes (P 12 st. 4) | is a leased part still 'prostorije apoteke'? |
| BIH-1677 | Doctor as owner of a pharmacy (A 11) / banned (M 3 with 21) | 'shodno' |
| BIH-1678 | Unregistered device for a given patient (M 4 st. 2) / only registered (S 111 st. 1) | the state import rulebook 71/12 čl. 13–14 |

## Points the issue named

- **International pharmacy** (P 39a, 39b, 41a) against P 38, 45–48: 27/14 čl. 3 applies them 'shodno'; the file of čl. 41a replaces that of čl. 41, the rest fits. No conflict.
  The exemption from čl. 3 and 4 (39a st. 4) leaves the ban of čl. 6 st. 4 (no pharmacy without prior consent to its location) in place: a pharmacy founded as an international one still needs
  the verification of čl. 41 or meets both. A 12 st. 1 tač. 6 asks for the criteria to be met, but A 12 st. 4 leaves the criteria, and so their exceptions, to the rulebook.
- **Distance and population** (P 3, 4) and exceptions (5, 39a st. 4, 47a–47c, 51 st. 2): each exception is express and for its own case. Čl. 3 st. 2 ('jedne apoteke … na 3.000') read as a rate
  gives two pharmacies at 6.000 inhabitants where st. 3 gives one; st. 3 is the special rule for places above 3.000 and fixes the scale. 47b needs no new consent, since the branch had one (42a).
- **Scales in čl. 29 st. 1 alineja 4**: the exception ('za ogranak … preciznu vagu sa tačnošću 0,01 g do 1000 g)') has no verb. Read as 'only this scale' it would empty the rule in an article that is about branches alone (but čl. 30 applies the article to private
  pharmacies, where the first sentence keeps its use). A drafting defect; both scales meet either reading.
- P 27 st. 2 repeats A 17 st. 5. The wrong references of čl. 41, 42, 43, 46 are mechanical.

## Leads dropped

| Lead | Reason |
|---|---|
| P 39a st. 3 (purchase abroad for a patient) / A 25 alineja 10, S 70 st. 2 (only from a licensed producer or wholesaler) | Closest miss. The purchase is 'u skladu sa Zakonom o lijekovima i medicinskim sredstvima', so through a licensed importer with the approval of S 66 st. 3. |
| M 10 st. 3 (exam only for staff of a health profession) / A 24 st. 1 alineja 3 (staff 'sa položenim stručnim ispitom u svom stručnom zvanju') | Two lists of conditions that add up; the rulebook does not say the others need none (as BIH-0922). |
| P 47 st. 2 (minister closes) / Z 176 st. 2 (may close a private practice) | A 22 st. 1 lets the bylaws depart from the health regulations here. For institutions Z 60 says the same as P. |
| P 47a (new founder without re-verification) / Z 56–58 | The law regulates founding and change of activity, not change of founder. |
| P 46 st. 1 (ministry decides) / Z 57 st. 3 (minister) | One body under its head; P 47 st. 2 itself says minister. |
| P 46 st. 2, 47a st. 4, M 17 st. 2, 18 st. 4 (15 days, Federal Ministry) / ZUP 224 st. 4, 227; Z 177 | The same. |
| P 47a st. 3 (7 days) / ZUP 216 | 'ako posebnim propisom nije određen kraći rok'. |
| P 14 st. 2, 41 ('u pravilu' proof of registration of equipment) / S 111, 112 | 'u pravilu' states no permission; the state rule is about devices in trade. Cf. BIH-0413. |
| P 17 st. 3, 29 st. 2 (branch without laboratory) / P 31 st. 2 | St. 2 only says that contracting out the tests does not free anyone from the laboratory; the branch is freed by its founder's laboratory. |
| P 25 (contracted quality control) / P 22 st. 2, 24 st. 5 | Express exception. |
| P 13 st. 2, 28 (metal safe) / P 16 alineja 8 (room or metal cabinet) | All can be met. |
| P 26 / A 17 st. 2; P 37 / A 16 st. 3; P 35 / A 49; M 7, 9 / A 24 | The rulebook repeats or adds. |
| P 51 (six months) / A 71 (16 months from 22. 7. 2010) | Two adjustments, to two acts; both spent. |
| P, M / ŽZH law | The cantonal text is the federal one in these matters; the hospital pharmacy's size (ŽZH 17 st. 4) can be set within P 26, which leaves size to the volume of work. BIH-1671–1677 arise the same way against its čl. 11, 13, 20, 21, 49, 52. |
| ŽP health law čl. 54 st. 4 (cantonal minister sets the conditions of pharmacies, branches, depots) / P, A 12 st. 4 | Two ministers' rulebooks can both be kept, as the rejected BIH-0923. |
| Pravilnik 5/20 as amended by 1/26 čl. 218 st. 3 (appeal, from 1. 1. 2027) / Z 60 st. 4 | The shape of BIH-1671 for all health institutions; not added here (another act), named in the certify issue. |

## Other techniques

- **finite_case.** M 10 st. 2 sorts device classes (I, IIa / IIb, III, active implantable 'in vitro') into two levels of education. A schedule was written and refused by `run.py` ('two rules with one citation': dash items have no citation of
  their own), so it was not searched by the tool; by hand the classes are disjoint.
- **threshold_grid.** `triage.py`: one group (39b, period), not eligible. P 3 (a count computed from the population), 47c (a distance compared with another distance): not of a shape the grid takes. Areas, lux, temperatures, days: one rule each.
- **dead_rule.** P 47b st. 3 and 47c st. 3 apply 'rokovi utvrđeni za izdavanje rješenja … članom 46', which sets none: the words are empty in part, the rest (appeal) works, ZUP 216 fills the hole. P 47 st. 4 'st. 1': st. 2 remains. P 30 applies to private pharmacies
  items of čl. 29 that depend on a founder pharmacy: only those items have no case.
- **impossible_duty.** P 6 st. 1, 15, 41 st. 3–4, 41a st. 2, 42 st. 2 alineja 7 (announcement of leaving a job is enough), 47, 49–51; M 12 st. 3, 15, 19: all can be met.
- **definition_defect.** `definitions.py`: no definition in P or M, no same-term pair with A. By hand: 'apoteka' (P 2 st. 2), one meaning.
- **gap.** M 10 st. 2 names no level for in vitro devices that are not implantable (closest miss: the garbled 'aktivnih implatabilnih "in vitro"' may have lost a comma, and A 24 st. 1 alineja 3 gives a rule for all staff). A place below 3.000 inhabitants: no pharmacy, a depot (5, 19). No gap.
- **temporal_scope.** Insertions of 2013, 2014, 2019 are in force together with the rest; transitional rules (P 49–52, M 19–20, 23/13 čl. 2) are spent. The laws compared are older than the rulebooks and in force.
- **joint_compliance.** No quota or share. Minimum rooms add up to less than the 150 m² of 39b; M 7: the 20 m² is a minimum that its rooms (10 + 5 + 5 m² and the sanitary rooms) exceed.
