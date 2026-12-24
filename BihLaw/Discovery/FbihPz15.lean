import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihPz15

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-pz-15.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Porodični zakon čl. 15: age for marriage, with and without the court's permission.

* act: Porodični zakon Federacije Bosne i Hercegovine, Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH); jurisdiction `fbih`, rank `law`;
  version: 35/05 with 31/14 and the judgment U-22/16 (32/19) applied here; the correction 41/05 was not read.
* situation: A person who wants to marry, by completed years of age and by whether a court has given the permission of čl. 15 st. 2.
* measures: completed years of age (godina; čl. 15 st. 1: "Brak ne može sklopiti osoba koja nije navršila 18 godina života.").
* feature `permitted` (yes/no): a court has permitted the marriage (st. 2, with its reasons) (čl. 15 st. 2: "sud može u vanparničnom postupku dozvoliti sklapanje braka").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: st. 1 and 2 say only who may not marry and whom the court may permit to; that a person of 18 may marry follows from čl. 8 and 10 to 14, not from this article.
* exception read: čl. 15 st. 1 does not apply where permitted = true (čl. 15 st. 2: "Izuzetno, sud može u vanparničnom postupku dozvoliti sklapanje braka"): st. 2 opens with 'Izuzetno' and lets the court permit the marriage st. 1 bars
* reading: The feature stands for the permission itself; the reasons the court must find (justified reasons, bodily and mental fitness, the person's interest) are inside it.
* reading: A permission given to a person under 16 would be unlawful under st. 2; the grid has no rule for it, and that is not a gap: st. 1 still bars that marriage, because the exception reaches only persons of 16.
* not modelled (unsupported): čl. 39 st. 3, "u roku od jedne godine od punoljetnosti": a time limit counted from a date, not an age condition for the marriage.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihPz15

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Porodični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Porodični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- a court has permitted the marriage (st. 2, with its reasons) (čl. 15 st. 2: "sud može u vanparničnom postupku dozvoliti sklapanje braka") -/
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
  /-- ne može sklopiti -/
  | barred
  /-- dozvoliti sklapanje braka -/
  | allowed
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "completed years of age", unit := "godina" }]

/-- čl. 15 st. 1, its own conditions: "Brak ne može sklopiti osoba koja nije navršila 18 godina života." -/
def c15_1 : FRule Features Outcome :=
  ⟨"čl. 15 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .lt 18 "godina"))⟩], Outcome.barred⟩
/-- čl. 15 st. 1 as the grid takes it, minus its exceptions (čl. 15 st. 2: "Izuzetno, sud može u vanparničnom postupku dozvoliti sklapanje braka"). -/
def g15_1 : FRule Features Outcome := c15_1.minus [(fun f => decide (f.permitted = true))]
/-- čl. 15 st. 2, its own conditions: "Izuzetno, sud može u vanparničnom postupku dozvoliti sklapanje braka osobi koja je navršila 16 godina života ako utvrdi da postoje opravdani razlozi da je ta osoba tjelesno i duševno sposobna za vršenje prava i dužnosti koje proizlaze iz braka i da je brak u njenom interesu." -/
def c15_2 : FRule Features Outcome :=
  ⟨"čl. 15 st. 2", [⟨fun f => decide (f.permitted = true), (.atom (.cmp 0 .ge 16 "godina"))⟩], Outcome.allowed⟩
def g15_2 : FRule Features Outcome := c15_2

def rules : List (FRule Features Outcome) :=
  [g15_1, g15_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := [{ name := "completed years of age", unit := "godina" }]

/-- čl. 15 st. 1, its own conditions: "Brak ne može sklopiti osoba koja nije navršila 18 godina života." -/
def c15_1 : FRule Features Outcome :=
  ⟨"čl. 15 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .lt 18 "godina"))⟩], Outcome.barred⟩
def g15_1 : FRule Features Outcome := c15_1
/-- čl. 15 st. 2, its own conditions: "Izuzetno, sud može u vanparničnom postupku dozvoliti sklapanje braka osobi koja je navršila 16 godina života ako utvrdi da postoje opravdani razlozi da je ta osoba tjelesno i duševno sposobna za vršenje prava i dužnosti koje proizlaze iz braka i da je brak u njenom interesu." -/
def c15_2 : FRule Features Outcome :=
  ⟨"čl. 15 st. 2", [⟨fun f => decide (f.permitted = true), (.atom (.cmp 0 .ge 16 "godina"))⟩], Outcome.allowed⟩
def g15_2 : FRule Features Outcome := c15_2

def rules : List (FRule Features Outcome) :=
  [g15_1, g15_2]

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

theorem text_reach_c15_1 : Text.g15_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g15_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c15_2 : Text.g15_2.Holds a1 (Logic.vecFun [16]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g15_2.cond a1) = .found [[16]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([16], "čl. 15 st. 1", "čl. 15 st. 2"),
      ([16], "čl. 15 st. 2", "čl. 15 st. 1")] := by decide

theorem noexc_reach_c15_1 : Noexc.g15_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g15_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c15_2 : Noexc.g15_2.Holds a1 (Logic.vecFun [16]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g15_2.cond a1) = .found [[16]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A person who wants to marry, by completed years of age and by whether a court has given the permission of čl. 15 st. 2. -/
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

/-- čl. 15 st. 1, a duty with its exceptions čl. 15 st. 2. -/
abbrev n_c15_1 : Norm MarriageAge Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 15 st. 1") Text.c15_1 [(src "čl. 15 st. 2", fun f => decide (f.permitted = true))]

/-- čl. 15 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c15_2 : Norm MarriageAge Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 15 st. 2") Text.c15_2 []

/-- Without the exceptions čl. 15 st. 1 and čl. 15 st. 2 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c15_1_c15_2 : ∀ s, ¬ Collide n_c15_1 n_c15_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.FbihPz15
