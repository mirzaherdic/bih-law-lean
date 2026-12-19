import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihUplata96

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-uplata-96.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o načinu uplate tač. 9.6.4 and 9.6.5: the kind of revenue an own public revenue of tač. 9.6.3 is paid on, by the day of payment.

* act: Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26; jurisdiction `fbih`, rank `bylaw`;
  version: the Tax Administration of FBiH's unofficial consolidation to 84/26 (corpus/; tač. 9.6 as consolidated, not compared with the amending act that inserted 9.6.4 and 9.6.5).
* situation: A payment of an own public revenue (vlastiti javni prihod) of tač. 9.6.3 to a public revenue account of the budget of the Federation, a canton, a local self-government unit or an extra-budgetary fund, by the day of payment.
* measures: dan uplate (dan od 1.1.2020; čl. 9.6 st. 4: "Uplata prihoda iz tačke 9.6.3. ovog pravilnika vršit će se do 31.12.2023. godine").
* gap domain: every payment of a revenue of tač. 9.6.3, whatever its day: tač. 9.6.4 and 9.6.5 sort the payments of these revenues by the day of payment (čl. 9.6 st. 3: "Prihodi iz tačke 9.6.2. ovog pravilnika utvrđuju se u skladu sa Pravilnikom o vrstama vlastitih javnih prihoda u Federaciji Bosne i Hercegovine").
* reading: A date is a measure in days from 1.1.2020 (31.12.2023 is day 1460, 01.01.2024 day 1461), as docs/method/search-tools.md requires; 'do' and 'od' are read inclusively, as the words say.
* reading: The two kinds are alternative values of one field of one payment order (field 11, tač. 10.2: 'Vrsta javnih prihoda propisana ovim pravilnikom'): a payment is made on kind 722631 or on one of the kinds 722641-722659, not both (Outcomes.exact).
* reading: Both points name the same accounts ('na račune javnih prihoda budžeta Federacije, kantona, jedinica lokalne samouprave i vanbudžetskih fondova'); only the kind of revenue depends on the day.
* not modelled (unsupported): čl. 9.6 st. 6, "obavezno se u platni nalog u polje 15 (Budžetska organizacija) unosi oznaka organizacione klasifikacije budžetskog korisnika": a duty on another field (field 15) with no threshold; read under semantic.
* not modelled (unsupported): čl. 3.3 st. 12, "počevši od 01.01.2025. godine, obveznik je dužan navesti tačan porezni period": a one-sided date of application of a duty on another field (fields 12 and 13); no rule of the rulebook gives another outcome before that day, so the grid has no pair to compare (read under temporal_scope).
* not modelled (unsupported): čl. 6.1 st. 9, "počevši od 01.01.2025. godine, obveznik je dužan navesti tačan porezni period": as čl. 3.3 st. 12, for contributions.
* not modelled (unsupported): čl. 6.1 st. 7, "od 01.01.2021. godine u platni nalog se obavezno unosi budžetska organizacija": a one-sided date of application of a duty on field 15 (read under temporal_scope).
* not modelled (unsupported): čl. 13 st. 1, "primjenjivat će se od 01.01.2021. godine": a one-sided date of application of mark 4 of field 10 (read under temporal_scope).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihUplata96

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the kind of revenue (field 11 of the payment order, tač. 10.2) the payment is made on: the single kind 722631 or the thirteen kinds 722641-722659 of tač. 9.6.2. -/
inductive Outcome where
  /-- rbr. 14. -/
  | rbr14
  /-- rbr. 1. do 13. -/
  | rbr1do13
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "dan uplate", unit := "dan od 1.1.2020" }]

/-- čl. 9.6 st. 4, its own conditions: "Uplata prihoda iz tačke 9.6.3. ovog pravilnika vršit će se do 31.12.2023. godine na vrstu prihoda iz tač. 9.6.2. rbr. 14. ovog pravilnika" -/
def c9d6_4 : FRule Features Outcome :=
  ⟨"čl. 9.6 st. 4", [⟨fun _ => true, (.atom (.cmp 0 .le 1460 "dan od 1.1.2020"))⟩], Outcome.rbr14⟩
def g9d6_4 : FRule Features Outcome := c9d6_4
/-- čl. 9.6 st. 5, its own conditions: "Uplata prihoda iz tačke 9.6.3. ovog pravilnika vršit će se od 01.01.2024. godine na vrste prihoda iz tač. 9.6.2. rbr. 1. do 13. ovog pravilnika" -/
def c9d6_5 : FRule Features Outcome :=
  ⟨"čl. 9.6 st. 5", [⟨fun _ => true, (.atom (.cmp 0 .ge 1461 "dan od 1.1.2020"))⟩], Outcome.rbr1do13⟩
def g9d6_5 : FRule Features Outcome := c9d6_5

def rules : List (FRule Features Outcome) :=
  [g9d6_4, g9d6_5]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every payment of a revenue of tač. 9.6.3, whatever its day: tač. 9.6.4 and 9.6.5 sort the payments of these revenues by the day of payment. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c9d6_4 : Text.g9d6_4.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g9d6_4.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c9d6_5 : Text.g9d6_5.Holds a0 (Logic.vecFun [1461]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g9d6_5.cond a0) = .found [[1461]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihUplata96
