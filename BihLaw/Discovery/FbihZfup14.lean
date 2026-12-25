import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZfup14

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zfup-14.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o federalnim upravnim pristojbama čl. 14 st. 1 and 3: how a federal administrative fee is paid (stamps or account), by its amount.

* act: Zakon o federalnim upravnim pristojbama i Tarifi federalnih upravnih pristojbi, Službene novine Federacije BiH 6/98, 8/00, 45/10, 43/13, 98/17; jurisdiction `fbih`, rank `law`;
  version: 6/98 with 8/00 and 43/13 applied (corpus/, MH-1395; not an official consolidated text).
* situation: One federal administrative fee to be paid, by its amount and by whether direct payment to the account is prescribed whatever the amount.
* measures: iznos pristojbe (fening; čl. 14 st. 1: "Pristojbe se plaćaju u federalnim biljezima do iznosa takse do 30 KM.").
* feature `direct` (yes/no): propisano je da se pristojba uplaćuje direktno bez obzira na iznos (čl. 14 st. 3: "ako je propisano da se pristojba uplaćuje direktno na propisani račun bez obzira na iznos pristojbe").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every federal administrative fee: čl. 1 says the law governs the payment of the fees (čl. 1: "Ovim zakonom uređuje se plaćanje upravnih pristojbi").
* exception read: čl. 14 st. 1 does not apply where direct = true (čl. 14 st. 3: "Izuzetno od stava 1. ovog člana"): st. 3 opens with 'Izuzetno od stava 1. ovog člana'; its second indent sends the fee to the account whatever its amount
* reading: 'do 30 KM' includes 30 KM, as st. 3 begins 'više od 30 KM'. Counted in fening.
* not modelled (unsupported): čl. 5 st. 2, "iznos u KM do 0,50 ne uzima u obzir, a iznad 0,50 zaokružuje na 1,00 KM": a computed value (rounding of a percentage of the subject's value).
* not modelled (unsupported): čl. 12 st. 4, "U svakom slučaju zastarijevanje nastupa nakon isteka pet godina od dana nastanka obaveze.": date arithmetic against čl. 12 st. 1; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZfup14

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o federalnim upravnim pristojbama i Tarifi federalnih upravnih pristojbi (Službene novine Federacije BiH 6/98, 8/00, 45/10, 43/13, 98/17). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o federalnim upravnim pristojbama i Tarifi federalnih upravnih pristojbi",
    gazette := "Službene novine Federacije BiH 6/98, 8/00, 45/10, 43/13, 98/17", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- propisano je da se pristojba uplaćuje direktno bez obzira na iznos (čl. 14 st. 3: "ako je propisano da se pristojba uplaćuje direktno na propisani račun bez obzira na iznos pristojbe") -/
  direct : Bool
  deriving DecidableEq, Repr

/-- direct = false -/
def a0 : Features := ⟨false⟩
/-- direct = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the means of payment. -/
inductive Outcome where
  /-- u federalnim biljezima -/
  | stamps
  /-- direktno na propisani račun -/
  | account
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "iznos pristojbe", unit := "fening" }]

/-- čl. 14 st. 1, its own conditions: "Pristojbe se plaćaju u federalnim biljezima do iznosa takse do 30 KM." -/
def c14_1 : FRule Features Outcome :=
  ⟨"čl. 14 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 3000 "fening"))⟩], Outcome.stamps⟩
/-- čl. 14 st. 1 as the grid takes it, minus its exceptions (čl. 14 st. 3: "Izuzetno od stava 1. ovog člana"). -/
def g14_1 : FRule Features Outcome := c14_1.minus [(fun f => decide (f.direct = true))]
/-- čl. 14 st. 3, its own conditions: "pristojba se uplaćuje direktno na propisani račun:
- ako pristojba iznosi više od 30 KM," | "- ako je propisano da se pristojba uplaćuje direktno na propisani račun bez obzira na iznos pristojbe." -/
def c14_3 : FRule Features Outcome :=
  ⟨"čl. 14 st. 3", [⟨fun _ => true, (.atom (.cmp 0 .gt 3000 "fening"))⟩, ⟨fun f => decide (f.direct = true), .always⟩], Outcome.account⟩
def g14_3 : FRule Features Outcome := c14_3

def rules : List (FRule Features Outcome) :=
  [g14_1, g14_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every federal administrative fee: čl. 1 says the law governs the payment of the fees. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := [{ name := "iznos pristojbe", unit := "fening" }]

/-- čl. 14 st. 1, its own conditions: "Pristojbe se plaćaju u federalnim biljezima do iznosa takse do 30 KM." -/
def c14_1 : FRule Features Outcome :=
  ⟨"čl. 14 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 3000 "fening"))⟩], Outcome.stamps⟩
def g14_1 : FRule Features Outcome := c14_1
/-- čl. 14 st. 3, its own conditions: "pristojba se uplaćuje direktno na propisani račun:
- ako pristojba iznosi više od 30 KM," | "- ako je propisano da se pristojba uplaćuje direktno na propisani račun bez obzira na iznos pristojbe." -/
def c14_3 : FRule Features Outcome :=
  ⟨"čl. 14 st. 3", [⟨fun _ => true, (.atom (.cmp 0 .gt 3000 "fening"))⟩, ⟨fun f => decide (f.direct = true), .always⟩], Outcome.account⟩
def g14_3 : FRule Features Outcome := c14_3

def rules : List (FRule Features Outcome) :=
  [g14_1, g14_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every federal administrative fee: čl. 1 says the law governs the payment of the fees. -/
def domain : Condition := .always

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c14_1 : Text.g14_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c14_3 : Text.g14_3.Holds a0 (Logic.vecFun [3001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_3.cond a0) = .found [[3001]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([0], "čl. 14 st. 1", "čl. 14 st. 3"),
      ([0], "čl. 14 st. 3", "čl. 14 st. 1")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c14_1 : Noexc.g14_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g14_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c14_3 : Noexc.g14_3.Holds a0 (Logic.vecFun [3001]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g14_3.cond a0) = .found [[3001]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One federal administrative fee to be paid, by its amount and by whether direct payment to the account is prescribed whatever the amount. -/
structure Fee where
  /-- propisano je da se pristojba uplaćuje direktno bez obzira na iznos -/
  direct : Bool
  /-- iznos pristojbe, in fening -/
  amount : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Fee`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Fee where
  measures := Text.measures
  read s _ := s.amount
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Fee`. -/
def feat (s : Fee) : Features := ⟨s.direct⟩

/-- čl. 14 st. 1, a duty with its exceptions čl. 14 st. 3. -/
abbrev n_c14_1 : Norm Fee Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 14 st. 1") Text.c14_1 [(src "čl. 14 st. 3", fun f => decide (f.direct = true))]

/-- čl. 14 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c14_3 : Norm Fee Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 14 st. 3") Text.c14_3 []

/-- Without the exceptions čl. 14 st. 1 and čl. 14 st. 3 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c14_1_c14_3 : ∀ s, ¬ Collide n_c14_1 n_c14_3 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.FbihZfup14
