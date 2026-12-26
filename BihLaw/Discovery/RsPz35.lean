import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsPz35

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-pz-35.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Porodični zakon čl. 35: age for marriage, with and without the court's permission.

* act: Porodični zakon, Službeni glasnik Republike Srpske 17/23, 27/24, 59/24, 20/25, 61/25; jurisdiction `rs`, rank `law`;
  version: the text in force after 61/25.
* situation: A person who wants to marry, by completed years of age and by whether a court has given the permission of čl. 35 st. 2.
* measures: completed years of age (godina; čl. 35 st. 1: "Brak ne može zaključiti lice koje nije navršilo 18 godina života.").
* feature `permitted` (yes/no): a court has permitted the marriage (st. 2, with its reasons) (čl. 35 st. 2: "sud može u vanparničnom postupku dozvoliti zaključenje braka").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: st. 1 and 2 say only who may not marry and whom the court may permit to; that a person of 18 may marry follows from the other conditions for a marriage, not from this article.
* exception read: čl. 35 st. 1 does not apply where permitted = true (čl. 35 st. 2: "Iz opravdanih razloga sud može u vanparničnom postupku dozvoliti zaključenje braka maloljetniku"): st. 2 lets the court permit the marriage of a minor, whom st. 1 bars
* reading: The feature stands for the permission itself; what the court must find is inside it.
* reading: A permission given to a person of 16 or less would be unlawful under st. 2; st. 1 still bars that marriage, so the missing rule is no gap.
* not modelled (unsupported): čl. 51 st. 3, "u roku od godinu dana od dana punoljetnosti": a time limit counted from a date, not an age condition for the marriage.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsPz35

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Porodični zakon (Službeni glasnik Republike Srpske 17/23, 27/24, 59/24, 20/25, 61/25). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Porodični zakon",
    gazette := "Službeni glasnik Republike Srpske 17/23, 27/24, 59/24, 20/25, 61/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- a court has permitted the marriage (st. 2, with its reasons) (čl. 35 st. 2: "sud može u vanparničnom postupku dozvoliti zaključenje braka") -/
  permitted : Bool
  deriving DecidableEq, Repr

/-- permitted = false -/
def a0 : Features := ⟨false⟩
/-- permitted = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- whether the person may marry. -/
inductive Outcome where
  /-- ne može zaključiti -/
  | barred
  /-- dozvoliti zaključenje braka -/
  | allowed
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "completed years of age", unit := "godina" }]

/-- čl. 35 st. 1, its own conditions: "Brak ne može zaključiti lice koje nije navršilo 18 godina života." -/
def c35_1 : FRule Features Outcome :=
  ⟨"čl. 35 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .lt 18 "godina"))⟩], Outcome.barred⟩
/-- čl. 35 st. 1 as the grid takes it, minus its exceptions (čl. 35 st. 2: "Iz opravdanih razloga sud može u vanparničnom postupku dozvoliti zaključenje braka maloljetniku"). -/
def g35_1 : FRule Features Outcome := c35_1.minus [(fun f => decide (f.permitted = true))]
/-- čl. 35 st. 2, its own conditions: "Iz opravdanih razloga sud može u vanparničnom postupku dozvoliti zaključenje braka maloljetniku starijem od 16 godina, ako utvrdi da je to lice tjelesno i duševno sposobno za vršenje prava i dužnosti koje proizlaze iz braka." -/
def c35_2 : FRule Features Outcome :=
  ⟨"čl. 35 st. 2", [⟨fun f => decide (f.permitted = true), (.atom (.cmp 0 .gt 16 "godina"))⟩], Outcome.allowed⟩
def g35_2 : FRule Features Outcome := c35_2

def rules : List (FRule Features Outcome) :=
  [g35_1, g35_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := [{ name := "completed years of age", unit := "godina" }]

/-- čl. 35 st. 1, its own conditions: "Brak ne može zaključiti lice koje nije navršilo 18 godina života." -/
def c35_1 : FRule Features Outcome :=
  ⟨"čl. 35 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .lt 18 "godina"))⟩], Outcome.barred⟩
def g35_1 : FRule Features Outcome := c35_1
/-- čl. 35 st. 2, its own conditions: "Iz opravdanih razloga sud može u vanparničnom postupku dozvoliti zaključenje braka maloljetniku starijem od 16 godina, ako utvrdi da je to lice tjelesno i duševno sposobno za vršenje prava i dužnosti koje proizlaze iz braka." -/
def c35_2 : FRule Features Outcome :=
  ⟨"čl. 35 st. 2", [⟨fun f => decide (f.permitted = true), (.atom (.cmp 0 .gt 16 "godina"))⟩], Outcome.allowed⟩
def g35_2 : FRule Features Outcome := c35_2

def rules : List (FRule Features Outcome) :=
  [g35_1, g35_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c35_1 : Text.g35_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g35_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c35_2 : Text.g35_2.Holds a1 (Logic.vecFun [17]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g35_2.cond a1) = .found [[17]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([17], "čl. 35 st. 1", "čl. 35 st. 2"),
      ([17], "čl. 35 st. 2", "čl. 35 st. 1")] := by decide

theorem noexc_reach_c35_1 : Noexc.g35_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g35_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c35_2 : Noexc.g35_2.Holds a1 (Logic.vecFun [17]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g35_2.cond a1) = .found [[17]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A person who wants to marry, by completed years of age and by whether a court has given the permission of čl. 35 st. 2. -/
structure MarriageAge where
  /-- a court has permitted the marriage (st. 2, with its reasons) -/
  permitted : Bool
  /-- completed years of age, in godina -/
  age : Nat
  deriving DecidableEq, Repr

/-- The measures of a `MarriageAge`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading MarriageAge where
  measures := Text.measures
  read s _ := s.age
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `MarriageAge`. -/
def feat (s : MarriageAge) : Features := ⟨s.permitted⟩

/-- čl. 35 st. 1, a duty with its exceptions čl. 35 st. 2. -/
abbrev n_c35_1 : Norm MarriageAge Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 35 st. 1") Text.c35_1 [(src "čl. 35 st. 2", fun f => decide (f.permitted = true))]

/-- čl. 35 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c35_2 : Norm MarriageAge Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 35 st. 2") Text.c35_2 []

/-- Without the exceptions čl. 35 st. 1 and čl. 35 st. 2 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c35_1_c35_2 : ∀ s, ¬ Collide n_c35_1 n_c35_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.RsPz35
